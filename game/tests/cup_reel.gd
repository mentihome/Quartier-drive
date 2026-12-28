extends "res://tests/campaign_walk.gd"

# M25, two wins in three group games. Only the pre-match profile is seeded.
# Play the match using touch input, including the pass to the wing.
var folder:=OS.get_environment("NEIGHBORS_FRAMES")
var frame:=0

func record():
	assert(root.get_texture().get_image().save_jpg(folder.path_join("%04d.jpg"%frame),.95)==OK)
	frame+=1

func run():
	await start()
	w.ambience.stop()
	w.ambience.stream=null
	s.film.finish()
	s.state.step=44
	s.state.rounds=3
	s.state.wins=2
	s.state.minutes=1080
	s.state.strip="Blau"
	s.state.team=[1,2,3]
	s.refresh()
	w.player.position=w._ground_point(-10,-62,.9)
	w.heading=PI
	for i in 9:await physics_frame
	assert(s.current()[0]=="M25")
	if not folder.is_empty():
		assert(DisplayServer.get_name()!="headless" and folder.is_absolute_path())
		RenderingServer.frame_post_draw.connect(record)
	w._do_action()
	assert(g.dialog_open)
	for i in 23:await physics_frame
	g.dialog_box.get_child(2).pressed.emit()
	assert(g.football.active and g.football.tournament and g.football.squad)
	await score_three()
	assert(not g.football.active and g.dialog_open and s.state.champion)
	assert(g.Saves.restore().summer.step==45)
	assert(s.state.choices["cup-prize"]==120 and g.trophies==1)
	for i in 38:await physics_frame
	if not folder.is_empty(): RenderingServer.frame_post_draw.disconnect(record)
	print("CUP REEL PASS ",frame)
	w.queue_free()
	for i in 3:await process_frame
	quit()
