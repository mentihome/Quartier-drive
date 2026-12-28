extends SceneTree
const Route=preload("res://scripts/pc_route.gd")
func _initialize():
	assert(Route.stats([]).is_empty())
	var values:=range(100,0,-1)
	var result:=Route.stats(values)
	assert(result.frames==100 and values.front()==100)
	assert(result.p50_ms==50 and result.p95_ms==95 and result.p99_ms==99)
	assert(result.over_50ms==50 and result.over_100ms==0 and result.max_ms==100)
	assert(Route.stats([110.5]).over_100ms==1)
	var meter=preload("res://scripts/frame_sample.gd").new()
	meter.start_us=0
	assert(not meter.take(4_999_999) and meter.samples.is_empty())
	assert(not meter.take(5_010_000))
	for tick in range(1,401):
		assert(meter.take(5_010_000+tick*50_000)==(tick==400))
	assert("20.0 FPS" in meter.summary(meter.samples) and meter.samples.size()==400)
	meter.stop()
	assert(meter.start_us<0 and meter.samples.is_empty())
	meter.free()
	print("ROUTE STATS PASS")
	quit()
