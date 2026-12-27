extends Node3D

var actor: Node3D
var kind := ""
var item: MeshInstance3D
var hand: BoneAttachment3D
var time := 0.0

func clear() -> void:
	if hand:hand.queue_free()
	elif item:item.queue_free()
	kind=""

func play(model: Node3D, clip: String) -> void:
	clear()
	if clip not in ["Football","Garden","Craft"]:return
	actor=model
	kind=clip
	time=0.0
	item=MeshInstance3D.new()
	var material:=StandardMaterial3D.new()
	if clip=="Football":
		add_child(item)
		var ball:=SphereMesh.new()
		ball.radius=0.113
		ball.height=0.226
		item.mesh=ball
		material.albedo_color=Color("efcc70")
	else:
		var rig: Skeleton3D=model.find_children("*","Skeleton3D",true,false)[0]
		hand=BoneAttachment3D.new()
		rig.add_child(hand)
		hand.bone_name="finger3-1.R"
		hand.add_child(item)
		var wood:=CylinderMesh.new()
		wood.height=1.3 if kind=="Garden" else 0.34
		wood.top_radius=0.017
		wood.bottom_radius=0.017
		item.mesh=wood
		item.rotation.x=PI/2
		material.albedo_color=Color("ad6b37")
		var head:=MeshInstance3D.new()
		var metal:=BoxMesh.new()
		metal.size=Vector3(0.24,0.14,0.035) if kind=="Garden" else Vector3(0.14,0.052,0.06)
		head.mesh=metal
		head.position.y=wood.height/2
		item.add_child(head)
	item.material_override=material

func _process(delta: float) -> void:
	if kind!="Football" or not is_instance_valid(item):return
	time+=delta
	var t:=maxf(0,fmod(time,1.75)-0.51)
	item.global_position=actor.to_global(Vector3(-0.17,0.115+absf(sin(t*7.0))*maxf(0,0.46-t*0.32),0.49+t*2.5))
