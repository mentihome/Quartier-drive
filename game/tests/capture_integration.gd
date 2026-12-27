extends "res://tests/chapter_one.gd"

var folder:=OS.get_environment("NEIGHBORS_FRAMES")
var done:={}
var pending:=""

func run():
	if folder.is_empty() or DisplayServer.get_name()=="headless" or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	RenderingServer.render_loop_enabled=false
	process_frame.connect(check)
	RenderingServer.frame_post_draw.connect(capture)
	# Use the parent coroutine directly so it can release its world before exit.
	super.run()

func check():
	if not is_instance_valid(w) or not w.playing: return
	if s.film.scene_id=="C00":
		if s.film.elapsed>15: schedule("03-ball")
		elif s.film.elapsed>8: schedule("02-morning")
		elif s.film.elapsed>3: schedule("01-street")
	elif s.film.scene_id=="C03" and s.film.elapsed>3: schedule("07-goals")
	elif g.zone=="room4" and g.held==6: schedule("05-kit")
	elif g.held==6 and g.zone=="outside": schedule("06-outside")
	elif g.dialog_open and s.state.step==1: schedule("04-dialog")
	elif g.football.active and g.football.ball_velocity.length()>2: schedule("08-pass")

func schedule(key:String):
	if done.has(key): return
	pending=key
	RenderingServer.render_loop_enabled=true

func capture():
	if pending=="": return
	assert(root.get_texture().get_image().save_jpg(folder.path_join(pending+".jpg"),.95)==OK)
	done[pending]=true
	print("shot ",pending)
	pending=""
	RenderingServer.render_loop_enabled=false
