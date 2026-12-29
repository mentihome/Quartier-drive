extends "res://tests/obstacles.gd"
var practice
var market
var tick:=0
var finger:=Vector2(161,476)

func wait_for(seconds:float,yaw:float):
	for i in roundi(seconds*30):
		w.heading=lerp_angle(w.heading,yaw,.092)
		await physics_frame
		tick+=1

func touch_down(down:bool):
	var press:=InputEventScreenTouch.new()
	press.position=finger
	press.pressed=down
	press.index=4
	root.push_input(press,true)

func visit(to:Vector2,yaw:float,pace:=.87):
	touch_down(true)
	for i in 420:
		var offset:=to-pos()
		if offset.length()<.12:
			touch_down(false)
			print("VISIT ",to," ",pos()," ",tick," ",practice.phase)
			return
		w.heading=lerp_angle(w.heading,yaw,.08)
		var drag:=InputEventScreenDrag.new()
		drag.index=4
		drag.position=finger+offset.normalized().rotated(w.heading)*83.*minf(pace,offset.length()*2.)
		root.push_input(drag,true)
		await physics_frame
		tick+=1
	push_error("Blocked at %s heading to %s"%[pos(),to])
	quit(1)

func act():
	if practice.button.disabled:
		push_error("Not in range "+str(pos())+" "+practice.phase)
		quit(1)
	var rect:Rect2=practice.button.get_global_rect()
	assert(root.get_visible_rect().encloses(rect))
	if practice.count%2==1 or practice.phase=="carry":
		for down in [true,false]:
			var click:=InputEventMouseButton.new()
			click.button_index=MOUSE_BUTTON_LEFT
			click.position=rect.get_center()
			click.pressed=down
			root.push_input(click,true)
	else:
		keyboard(KEY_H,true)
		keyboard(KEY_H,false)
	assert(practice.time>0.)

func run():
	assert("--market-zone" in OS.get_cmdline_user_args())
	assert(not FileAccess.file_exists("res://world/private_profiles.json"))
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	await wait_for(.6,-1.8)
	practice=w.get_node("MarketPractice")
	market=w.detail.market
	assert(Saves.benchmark and not Saves.scripted() and w.playing)
	var wallet:Variant=w.life.summer.state.wallet.duplicate()
	w.pitch=-.18
	await visit(Vector2(-4.6,-53.74),-2.44,.57)
	await wait_for(1.1,-2.68)
	for i in 6:
		act()
		await wait_for(1.13,-2.72+.18*i)
		assert(practice.count==i+1)
	act()
	await wait_for(1.4,-1.42)
	assert(practice.phase=="carry")
	await visit(Vector2(-8.6,-55.4),.66)
	await visit(Vector2(-9.7,-59.5),.07)
	await visit(Vector2(-9.6,-66),.06)
	await visit(Vector2(-11.5,-68.9),.92)
	await visit(Vector2(-13.1,-71.3),1.26)
	await visit(Vector2(-14.39,-72.46),1.52,.56)
	await wait_for(.6,1.12)
	act()
	await wait_for(1.5,.82)
	assert(practice.phase=="done")
	assert(practice.anchor("basket").global_position.is_equal_approx(market.anchors["market/apple/table"].position))
	await visit(Vector2(-13,-73.1),1.52,.54)
	await visit(Vector2(-13.9,-76),1.34,.42)
	await wait_for(1.48,1.82)
	await visit(Vector2(-13.9,-79.15),.83,.58)
	await wait_for(.82,1.4)
	await visit(Vector2(-11.2,-79.9),-.72,.68)
	await visit(Vector2(-7.1,-80),-1.36,.68)
	await wait_for(1.6,-.55)
	assert(wallet==w.life.summer.state.wallet and not FileAccess.file_exists(Saves.PATH))
	print("MARKET WALK PASS ",tick," physics steps")
	w.ambience.stop()
	w.ambience.stream=null
	w.queue_free()
	for frame in 5: await process_frame
	quit()
