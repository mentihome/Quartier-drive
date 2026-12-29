extends "res://tests/chapter_one.gd"

# Measure the deformed public skin while Godot still has the modifiers
# applied. Reading bone poses later would only measure the source clips.
const SkinTest = preload("res://tests/grill_contact.gd")
var minimum := INF
var maximum := 0.
var samples := 0
var per_hand := [0, 0]

func contact(sk: Skeleton3D, hand, post: Transform3D, slot: int):
	var radius := INF
	for p in hand.sample_skin(sk, post):
		if absf(p.y) < .074:
			radius = minf(radius, p.x*p.x + p.z*p.z)
	radius = sqrt(radius)
	minimum = minf(minimum, radius)
	maximum = maxf(maximum, radius)
	samples += 1
	per_hand[slot] += 1

func sample_pair(f, lead: int):
	s.finale.lead = lead
	s.finale.partner = (lead + 1) % 6
	f.elapsed = 11.51
	f._sample()
	var callbacks := []
	per_hand.fill(0)
	for side in [-1, 1]:
		var role: int = lead if side == -1 else s.finale.partner
		var actor = f.actors["adult"+str(role)]
		var sk: Skeleton3D = actor.skeleton
		var hand := SkinTest.Hand.new(sk, actor.model.find_child("Henley", true, false))
		var post: Vector3 = w.detail.dressing.mic_base(w._ground_point(-31,1), side)
		var cb := contact.bind(sk, hand, Transform3D(Basis.IDENTITY, post + Vector3.UP * 1.22), callbacks.size())
		sk.skeleton_updated.connect(cb)
		callbacks.append([sk, cb])
	while f.elapsed < 21.:
		await process_frame
	for pair in callbacks:
		pair[0].skeleton_updated.disconnect(pair[1])
	assert(per_hand.min() >= 130)

func continuity(f, lead: int, partner: int):
	s.finale.lead = lead
	s.finale.partner = partner
	var positions := {}
	for at in [12., 16., 19., 21.]:
		f.elapsed = at
		f._sample()
		for i in 6:
			var actor = f.actors["adult"+str(i)]
			var performing := i == lead or i == partner
			if performing or at == 21. or (at > 12. and i in [2, 4]):
				assert(actor.visible)
				assert(actor.grip.mic_post.is_finite() == performing)
				if i in positions:
					assert(actor.position.is_equal_approx(positions[i]))
				positions[i] = actor.position
		if at == 16. or at == 19.:
			var speaker = f.actors.adult2 if at == 16. else f.actors.adult4
			var other = f.actors.adult4 if at == 16. else f.actors.adult2
			assert(speaker.staged_partner == other.skeleton and other.staged_partner == speaker.skeleton)
			assert(speaker.staged_clip == "Talk" and other.staged_clip == "Idle")
			assert(f.camera.is_position_in_frustum(speaker.position + Vector3.UP * .61))
			assert(s.finale.spoken == ("C16.space" if at == 16. else "C16.no"))

func run():
	await start()
	var f = s.film
	f.finish()
	s.state.step = 46
	s.state.choices = {"M12-build":"Grosse Bühne"}
	s.refresh()
	f.play("C09")
	f.elapsed = 6.
	f._sample()
	for i in 3: await process_frame
	for side in [-1, 1]:
		var role: int = w.selected if side == -1 else (w.selected + 1) % 6
		var actor = f.actors["adult"+str(role)]
		var base: Vector3 = w.detail.dressing.mic_base(w._ground_point(-31,1), side)
		assert(actor.grip.contacts[".R"].distance_to(base + Vector3.UP * 1.22) < .045)
	f.finish()
	f.play("C16")
	for lead in 6:
		await sample_pair(f, lead)
	print("MICROPHONE skin ", samples, " radii mm ", minimum * 1000., " .. ", maximum * 1000.)
	# tools/model_show.py gives the cylinder a 16 mm outer radius.
	assert(minimum >= .013 and maximum <= .019)
	for lead in 6:
		for partner in range(-1, 6):
			if partner != lead:
				continuity(f, lead, partner)
	f.finish()
	for i in 6:
		var actor = f.actors["adult"+str(i)]
		assert(not actor.grip.mic_post.is_finite() and actor.grip.weight == 0.)
		assert(actor.staged_partner == null)
	assert(w.camera.current and w.is_physics_processing())
	print("MICROPHONE PASS 12 grips, 30 duets, 6 solos, handoff")
	w.queue_free()
	await process_frame
	quit()
