extends Node

# Optional on-device sample of rendered frames. No timer based on game delta,
# file access, network, screenshots or signal connection during normal play.
const Route=preload("res://scripts/pc_route.gd")
const PRESETS:=["Niedrig","Mittel","Hoch"]
const WARMUP_US:=5_000_000
const WINDOW_US:=20_000_000
var start_us:=-1
var last_us:=-1
var samples:Array[float]=[]
var result:=""
var profile:=""
var level:=-1
var life

func describe()->String:
	var root:=get_viewport()
	var size:Vector2=(root.get_visible_rect().size*root.get_stretch_transform().get_scale()).round()
	return "%s · %s · %s · %s · Stufe %d · %s"%[
		OS.get_name(),RenderingServer.get_video_adapter_name(),RenderingServer.get_current_rendering_method(),
		RenderingServer.get_current_rendering_driver_name(),life.world.detail.weather.preset,
		str(Vector2i(size*root.scaling_3d_scale))]

func display():
	var buttons:Array=[]
	var info:=describe()
	if result.begins_with(info+"\n"):info=""
	if start_us>=0:
		info+="\nDie Messung läuft. Zum Spielen den Dialog schliessen."
		buttons.append(["Messung abbrechen",cancel])
	else:
		info+="\nNach 5 s Aufwärmen werden 20 s Spielzeit gemessen."
		if OS.get_name()!="Web" and Engine.get_write_movie_path()=="" and DisplayServer.get_name()!="headless":
			buttons.append(["Messung starten",begin])
		var next_level:int=(life.world.detail.weather.preset+1)%PRESETS.size()
		buttons.append(["Grafik umstellen für diese Sitzung → "+PRESETS[next_level],cycle_quality])
	if not result.is_empty():info+="\n\n"+result
	life._open_dialog("Bildrate im Spiel",info.strip_edges(),buttons)

# The renderer, device default and progress file stay untouched. Expose
# the same three presets as F7 to players using touch controls.
func cycle_quality():
	if start_us>=0:return
	var weather=life.world.detail.weather
	weather.set_quality((weather.preset+1)%PRESETS.size())
	result=""
	display()

func begin():
	life.close_dialog()
	profile=describe()
	level=life.world.detail.weather.preset
	last_us=-1
	start_us=Time.get_ticks_usec()
	samples.clear()
	RenderingServer.frame_post_draw.connect(frame)
	life.notify("Aufwärmen · Spiele weiter. Ergebnis in 25 s unter Aufträge.")

func frame():
	if not life.world.playing or life.world.detail.weather.preset!=level:
		if life.world.playing:life.notify("Grafikstufe geändert · Messung verworfen")
		stop()
		return
	if take(Time.get_ticks_usec()):
		if profile==describe():
			result=profile+"\n"+summary(samples)
			life.notify("Messung beendet · Ergebnis unter Aufträge")
		else:life.notify("Grafikprofil geändert · Messung verworfen")
		stop()

func take(now:int)->bool:
	if now-start_us<WARMUP_US:return false
	if last_us<0:
		start_us=now-WARMUP_US
		last_us=now
		return false
	samples.append((now-last_us)*.001)
	last_us=now
	return now-start_us>=WARMUP_US+WINDOW_US

static func summary(values:Array)->String:
	var s:=Route.stats(values)
	var duration:float=values.reduce(func(total,value):return total+value,0.)
	if duration<=0:return ""
	return "%.1f FPS · %d Bilder · %.1f s\np50 %.1f ms · p95 %.1f ms · p99 %.1f ms\n%d über 50 ms · %d über 100 ms"%[
		s.frames*1000./duration,s.frames,duration/1000.,s.p50_ms,s.p95_ms,s.p99_ms,s.over_50ms,s.over_100ms]

func cancel():
	stop()
	life.close_dialog()

func stop():
	if RenderingServer.frame_post_draw.is_connected(frame):
		RenderingServer.frame_post_draw.disconnect(frame)
	start_us=-1
	samples.clear()

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_EXIT_TREE] and start_us>=0:
		stop()
