extends "res://tests/wash_walk.gd"
## Keep the original wash test, physics ticks and camera. Skip drawing between proofs.
func run():
	assert(not OS.get_environment("WASH_FRAMES").is_empty())
	RenderingServer.render_loop_enabled=false
	await super.run()

func show(tag:String):
	RenderingServer.render_loop_enabled=true
	await super.show(tag)
	RenderingServer.render_loop_enabled=false
