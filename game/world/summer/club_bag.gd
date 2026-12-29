extends Node3D

# The bag is only a story prop. It never enters held items, the shop or the
# saved inventory. Both temporary actors use the same grip on the right arm.
const GRIP:=Vector3.UP*.318
const PALM:=Vector3.DOWN*.367
var carrier
var handle:Node3D

func _ready():
	handle=preload("res://world/summer/ClubBag.glb").instantiate()
	add_child(handle)
	handle.position=GRIP

func carry(actor,moving:=false):
	if carrier!=actor:
		release()
		carrier=actor
		# The bag includes the closed glove. Hide only the temporary
		# spherical palm, leaving the sleeve and all rigged roles intact.
		carrier.arms[1].get_child(1).hide()
	actor.rotation.y=PI
	var arm:Node3D=actor.arms[1]
	var stride:=sin(actor.phase) if moving else 0.
	arm.rotation=Vector3(-.18*stride,0.,.54)
	# The loaded arm swings less than the free arm. Let the bag lag slightly
	# behind the wrist, rotating about the grip rather than the mesh centre.
	rotation=Vector3(.1*sin(actor.phase-.64) if moving else 0.,-PI*.5,0.)
	global_position=arm.to_global(PALM)-basis*GRIP
	show()

func release():
	if carrier:
		carrier.arms[1].get_child(1).show()
		carrier.arms[1].rotation=Vector3.ZERO
		carrier=null
	hide()

func insert_angles(player:Vector3)->Array[Vector3]:
	# Approach from the outer side of the arm. Prefer the side opposite
	# the player so a nearby shoulder does not cover the badge.
	var away:=1. if player.z<global_position.z else -1.
	return [Vector3(-1.08,.21,.48*away),Vector3(-1.21,.24,0.),Vector3(-1.08,.22,-.48*away)]
