extends AudioStreamPlayer
# Local, optional speech. No game state, names or file paths in the save.
const DATA := "res://world/dialogue.json"
const ROOT := "user://speech/"
enum Caption { DIALECT, STANDARD, OFF }
var mode:int = Caption.DIALECT
var enabled := true
var lines := {}
var cue := ""
var actor:Node3D
var subtitle := ""
var _output_latency := 0.
var _jaw:VoiceJaw
var _next:Callable
var _envelope := PackedFloat32Array()

# A separate modifier leaves the look-at and blink tracks intact. The
# neutral pose comes from the import, not from the previous syllable.
class VoiceJaw extends SkeletonModifier3D:
	var opening := 0.
	func _process_modification() -> void:
		var sk := get_skeleton()
		var index := sk.find_bone("Jaw")
		if index < 0: return
		var head := sk.get_bone_parent(index)
		if head < 0 or head != sk.find_bone("head"): return
		var down := sk.get_bone_global_rest(head).basis.inverse() * Vector3.DOWN
		sk.set_bone_pose_position(index, sk.get_bone_rest(index).origin + down * (.010 * opening))

func _ready() -> void:
	var parser := JSON.new()
	if FileAccess.file_exists(DATA) and parser.parse(FileAccess.get_file_as_string(DATA)) == OK:
		lines = catalog(parser.data)
	finished.connect(_ended)
	set_process(false)

static func catalog(data:Variant) -> Dictionary:
	if not data is Dictionary or data.get("schema") != 1 or not data.get("lines") is Array: return {}
	var result := {}
	for line in data.lines:
		if not line is Dictionary: return {}
		for field in ["id","role","gsw","de"]:
			if not line.get(field) is String or line[field].strip_edges().is_empty(): return {}
		var key:String = line.id
		for part in key.split("."):
			if not part.is_valid_ascii_identifier(): return {}
		if key.length() > 64 or result.has(key) or line.role not in preload("res://scripts/characters.gd").IDS: return {}
		if key.begins_with("M01.") and key.get_slice(".",2) != line.role: return {}
		result[key] = line
	return result

# Restrict decoding to local uncompressed mono PCM16 WAV, no looping or
# remotes. Reject invalid sizes before allocating an audio stream.
static func pcm(bytes:PackedByteArray) -> AudioStreamWAV:
	if bytes.size() < 46 or bytes.decode_u32(0) != 0x46464952 or bytes.decode_u32(8) != 0x45564157: return null
	if bytes.decode_u32(4) != bytes.size()-8: return null
	var rate := 0
	var pos := 12
	while pos+8 <= bytes.size():
		var tag := bytes.decode_u32(pos)
		var count := bytes.decode_u32(pos+4)
		pos += 8
		if count > bytes.size()-pos: return null
		if tag == 0x20746d66: # fmt
			if count < 16 or rate != 0 or bytes.decode_u32(pos) != 0x00010001: return null
			rate = bytes.decode_u32(pos+4)
			if rate < 16000 or rate > 48000 or bytes.decode_u32(pos+8) != rate*2 or bytes.decode_u32(pos+12) != 0x00100002: return null
		elif tag == 0x61746164: # data
			if not rate or count < 2 or count % 2 or count > rate*2*12: return null
			var wav := AudioStreamWAV.new()
			wav.format = AudioStreamWAV.FORMAT_16_BITS
			wav.mix_rate = rate
			wav.data = bytes.slice(pos,pos+count)
			return wav
		pos += count + count%2
	return null

func recording(key:String) -> AudioStreamWAV:
	if not enabled or not lines.has(key) or preload("res://scripts/save_service.gd").benchmark: return null
	if AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Stimmen")):return null
	var file := FileAccess.open(ROOT+key+".wav",FileAccess.READ)
	if not file or file.get_length() > 1200000: return null
	return pcm(file.get_buffer(file.get_length()))

static func envelope(wav:AudioStreamWAV) -> PackedFloat32Array:
	var samples := wav.data
	var values := PackedFloat32Array()
	var width := roundi(wav.mix_rate*.02)*2
	for offset in range(0,samples.size(),width):
		var power := 0.
		var end := mini(offset+width,samples.size())
		for i in range(offset,end,8):
			var value := samples.decode_s16(i)/32768.
			power += value*value
		var rms := sqrt(power/ceil((end-offset)/8.))
		values.append(smoothstep(.008,.18,rms))
	return values

func _process(_dt:float) -> void:
	if not is_instance_valid(_jaw) or stream_paused or not playing: return
	var clock := maxf(0.,get_playback_position()+AudioServer.get_time_since_last_mix()-_output_latency)
	var index := int(clock*50.)
	_jaw.opening = _envelope[index] if index < _envelope.size() else 0.

func _ended() -> void:
	# Keep the last cue so re-sampling a film never restarts a short take.
	var callback := _next
	_release()
	if callback.is_valid(): callback.call()

func _release() -> void:
	set_process(false)
	_next = Callable()
	if is_instance_valid(_jaw):
		_jaw.active = false
		_jaw.queue_free()
	_jaw = null
	actor = null
	stream_paused = false
	stream = null
	_envelope.clear()

func cancel() -> void:
	stop()
	_release()
	cue = ""
	subtitle = ""

func show_line(key:String, speaker:Node3D, target:Label, fallback:String, after:=Callable()) -> bool:
	cancel()
	var line:Dictionary = lines.get(key,{})
	target.text = fallback
	if line.is_empty() or (fallback != "" and line.gsw != fallback):
		# A local Dot rewrite takes precedence over the public voice and subtitles.
		return false
	cue = key
	subtitle = line.de if mode == Caption.STANDARD else line.gsw
	target.text = subtitle
	var wav := recording(key)
	if not wav: return false
	if mode == Caption.OFF:
		subtitle = ""
		target.text = ""
	_next = after
	actor = speaker
	if speaker and speaker.skeleton and speaker.skeleton.find_bone("Jaw") >= 0:
		_jaw = VoiceJaw.new()
		speaker.skeleton.add_child(_jaw)
		_output_latency = AudioServer.get_output_latency()
		_envelope = envelope(wav)
		set_process(true)
	stream = wav
	play()
	return true
