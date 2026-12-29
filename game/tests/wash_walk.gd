extends "res://tests/ice_walk.gd"
## Visit the sign on foot. Halfway through, close and restart the game.
var job
var vehicle
var held_point:=Vector2.ZERO
var car_test:=OS.get_environment("WASH_STAGE")

func show(tag:String):
	if DisplayServer.get_name()=="headless" or OS.get_environment("WASH_FRAMES").is_empty():return
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	assert(image.save_jpg(OS.get_environment("WASH_FRAMES")+"/"+tag+".jpg",.93)==OK)

func pick_cell(index:int)->Vector2:
	var x:=.48*(float(index%8)+.5)-1.92
	var best:=Vector2.ZERO
	var sum:=Vector2.ZERO
	var samples:=0
	for y in range(38,126,2):
		var screen:Vector2=w.camera.unproject_position(vehicle.to_global(Vector3(x,.01*y,.87)))
		if vehicle.zone(vehicle.hit(screen))==index:
			sum+=screen
			samples+=1
	assert(samples>0)
	best=sum/samples
	assert(vehicle.zone(vehicle.hit(best))==index and root.get_visible_rect().has_point(best))
	return best

func stream(down:bool,where:Vector2,touch:bool):
	if touch:
		var event:=InputEventScreenTouch.new()
		event.pressed=down
		event.position=where
		event.index=3
		root.push_input(event,true)
	else:
		var event:=InputEventMouseButton.new()
		event.pressed=down
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=where
		root.push_input(event,true)
	held_point=where

func drag(where:Vector2,touch:bool):
	if touch:
		var event:=InputEventScreenDrag.new()
		event.position=where
		event.relative=where-held_point
		event.index=3
		root.push_input(event,true)
	else:
		var event:=InputEventMouseMotion.new()
		event.position=where
		event.relative=where-held_point
		root.push_input(event,true)
	held_point=where

func rinse_row(row:int,touch:bool,reverse:=false):
	stream(true,Vector2(32,290),touch)
	await wait_for(.27,0.)
	var start:=8*(1-row if reverse else row)
	assert(job.progress()==start)
	for col in 8:
		var index:=row*8+(7-col if reverse else col)
		var cell:=pick_cell(index)
		drag(cell,touch)
		await wait_for(.4,0.)
		print("WASH CELL ",index," ",cell," ",job.progress())
		assert(job.progress()==start+col+1 and (int(job.Order.read(g).clean)&(1<<index))!=0)
		if job.holding:
			assert(w.avatar.grip.contacts.has(".R"))
			var hand:Vector3=w.avatar.grip.contacts[".R"]
			var gap:float=hand.distance_to(job.lance.nozzle.position)
			print("WAND GAP ",index," ",gap)
			assert(gap<.025)
		if col==3:
			assert(job.lance.mist.emitting and job.lance.stream.visible and job.lance.sound.playing)
			await show("jet"+str(row))
	stream(false,held_point,touch)

func take():
	await wait_for(.35,0.)
	print("TAKE ",pos()," ",job.tool()," ",job.control.visible," ",g.hint.text)
	assert(job.control.visible)
	tap(job.control)
	await wait_for(1.,0.)
	assert(job.holding and job.lance.pieces==3 and w.avatar.grip.weight>.95)
	assert(not g.sprint_button.visible and not g.journal_button.visible)

func run():
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	w._start_play()
	g=w.life
	practice=g.orchard
	job=g.wash
	vehicle=job.car
	if g.summer.film.scene_id!="":g.summer.film.finish()
	await wait_for(.3,0.)
	var s=g.summer
	var data:Dictionary=s.state
	match car_test:
		"first":
			assert(job.Order.read(g).is_empty() and vehicle.visible and vehicle.collision_layer==1)
			await visit(Vector2(-10.4,-74.7),.4)
			await visit(job.BOARD,.55)
			await wait_for(.4,1.7)
			assert(job.control.visible)
			await show("sign")
			press(KEY_V)
			await wait_for(2.45,0.)
			assert(job.arriving and vehicle.visible and vehicle.left>0. and vehicle.left<vehicle.LANE)
			assert(vehicle.tyres.playing)
			await show("inbound")
			await wait_for(4.7,0.)
			assert(not job.arriving and job.guest.actor and data.wallet[0]==100)
			assert(not job.Order.settle(g,1) and job.Order.valid(data))
			await visit(Vector2(-8.15,-79.48),-1.5)
			await visit(job.tool(),-.83,.62)
			await take()
			await show("dirty")
			await rinse_row(0,true)
			assert(job.holding and data.wallet[0]==100)
			w._open_menu()
			assert(not job.holding and not job.lance.stream.visible)
			assert(g.Saves.restore().summer.car_wash.clean==255)
		"finish":
			assert(job.progress()==8 and data.wallet[0]==100 and vehicle.visible)
			await take()
			await show("half")
			await rinse_row(1,false)
			assert(not job.holding and data.wallet[0]==100)
			await show("clean")
			await visit(Vector2(-9.,-79.53),1.53)
			await visit(job.BOARD,1.75)
			for i in 210:
				if job.guest.ready_to_serve() and job.guest.path.size()==5:break
				await physics_frame
			await wait_for(.84,2.06)
			assert(job.control.visible)
			var slot:int=w.session_slot
			w.session_slot=-1
			tap(job.control)
			assert(data.wallet[0]==100 and not data.car_wash.paid and not job.guest.departing)
			w.session_slot=slot
			press(KEY_V)
			await wait_for(.7,2.1)
			assert(data.wallet[0]==112 and job.guest.departing)
			await show("paid")
			assert(not job.Order.settle(g,1) and job.Order.valid(data))
			await wait_for(2.5,2.3)
			assert(g.Saves.restore().summer.wallet[0]==112)
		"check":
			assert(data.car_wash.paid and data.wallet[0]==112)
			assert(not job.Order.due(g) and not job.Order.settle(g,1))
			var copy:Dictionary=data.duplicate(true)
			copy.car_wash.clean=0
			assert(not job.Order.valid(copy))
			s.time_jump()
			assert(s.dark() and not job.Order.accept(g))
			s.time_jump()
			assert(job.Order.due(g) and data.wallet[0]==112)
		"second":
			assert(data.day==2 and data.wallet[0]==112 and data.car_wash.paid)
			assert(data.car_wash.number==1 and data.car_wash.worker==0 and job.Order.due(g))
			w._open_menu()
			w._select(1)
			w._start_play()
			await wait_for(.75,1.7)
			assert(w.selected==1 and job.control.visible)
			press(KEY_V)
			await wait_for(7.,0.)
			assert(not job.arriving and data.car_wash.number==2 and job.progress()==0)
			await visit(Vector2(-8.15,-79.48),-1.5)
			await visit(job.tool(),-.83,.62)
			await take()
			await rinse_row(1,true,true)
			await rinse_row(0,false,true)
			assert(job.progress()==16 and not job.holding)
			await visit(Vector2(-9.,-79.53),1.53)
			await visit(job.BOARD,1.75)
			await wait_for(1.5,2.06)
			assert(job.control.visible and data.wallet[1]==100)
			tap(job.control)
			await wait_for(.7,2.1)
			assert(data.car_wash.paid and data.wallet[0]==112 and data.wallet[1]==112)
			assert(job.Order.valid(data))
			print("SECOND CUSTOMER PASS ",data.wallet)
		"restore":
			assert(data.day==2 and data.wallet[0]==112 and data.car_wash.paid)
			assert(data.car_wash.number==2)
			assert(w.selected==1 and data.car_wash.worker==1 and data.wallet[1]==112)
			assert(not job.Order.due(g) and not job.Order.settle(g,1) and not job.Order.settle(g,2))
			assert(job.Order.valid(data))
			for role in range(2,6):assert(data.wallet[role]==100)
			print("SECOND COLD PASS ",data.wallet)
		_:
			quit(2)
			return
	print("CAR WASH PASS ",car_test," ",data.car_wash," ",data.wallet," ",Engine.get_process_frames())
	await finish_wash()

func finish_wash():
	# Like the ice cart, the water and tyre loops use a real-time mixer.
	# Even 24 fixed-rate frames can finish before the next mix on CI.
	var wash=w.life.wash
	var channels:=[w.ambience,wash.car.tyres]
	if wash.lance:channels.append(wash.lance.sound)
	for sound in channels:
		sound.stop()
		sound.stream=null
	w.queue_free()
	for frame in 24:
		await process_frame
		OS.delay_msec(10)
	quit()
