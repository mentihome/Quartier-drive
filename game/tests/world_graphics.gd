extends SceneTree
# Exercise the production scene and time/mission hooks in a clean test profile.
func _initialize():
	if FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		push_error("Use an empty XDG_DATA_HOME")
		quit(2)
		return
	call_deferred("run")

func run():
	var w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	w._start_play()
	await process_frame
	var detail=w.detail
	var summer=w.life.summer
	var weather=detail.weather
	var kit=detail.kit
	assert(kit.batches.size()>0 and not summer.built)
	var ground:ShaderMaterial=kit.material("gravel",Color("#686562"))
	var contacts:Texture2D=ground.get_shader_parameter("contacts")
	assert(contacts!=null and contacts.get_size()==Vector2(448,576))
	for shape in ["shrub","parkOak","parkBark","laneOak","laneBark","edge","fir","RockA","RockB","RockC","louvre","grove","pantiles"]:
		assert(kit.meshes[shape].get_surface_count()==1)
	var tables:=0
	var trees:=0
	var forest:=0
	for batch in kit.batches:
		var instances:MultiMesh=batch[0].multimesh
		if batch[2]=="PicnicFir":
			assert(instances.mesh==kit.meshes.PicnicFir)
			tables+=instances.instance_count
		if batch[2]=="parkOak":
			trees+=instances.instance_count
			# The dummy rendering server does not retain MultiMesh transforms.
			if DisplayServer.get_name()!="headless":
				var foot:=instances.get_instance_transform(0).origin
				assert(Vector2(foot.x,foot.z).distance_to(w.terrace.TREE)<.01)
		if batch[2]=="edge": forest+=instances.instance_count
	assert(trees==1 and forest==111)
	assert(kit.meshes.fir.surface_get_array_len(0)==18)
	for variant in ["pine","spire"]:
		assert(kit.tree_materials[variant].get_shader_parameter("silhouette").get_width()==512)
	for channel in ["quartz","relief"]:
		assert(kit.tree_materials.fieldstone.get_shader_parameter(channel).get_width()==1024)
	assert(kit.material("meadow").get_shader_parameter("sward").get_width()==1024)
	const Row = preload("res://world/homes/row.gd")
	for i in 4:
		assert(Row.section_prefix(i,false)==["","","Tall",""][i])
		assert(Row.section_prefix(i,true)==["Rear","Rear","Rear","Upper"][i])
	var sections:={"EmmeRender":0,"EmmeTallPanel":0,"EmmeRearRender":0,"EmmeUpperMasonry":0,"EmmeBedRail":0,"EmmeBedPane":0,"GardenWire":0}
	var street:={"EmmeTallSteel":0,"EmmeTallBars":0,"EmmeTallFloor":0,"EmmeLaneArch":0,"EmmeLaneGrate":0,"EmmeLaneRim":0}
	var skylights:=0
	var pitched:=0
	var rocks:=0
	var glazed:=0
	var asphalt:=0
	for batch in kit.batches:
		var count:int=batch[0].multimesh.instance_count
		var shape:String=batch[2]
		if shape.begins_with("Emme") and shape.ends_with("Skylight"):
			skylights+=count
			assert(batch[0].material_override==kit.material("reflective"))
		if street.has(shape):street[shape]+=count
		if shape=="EmmeClay": pitched+=count
		if shape=="EmmeTallPanel":
			assert(batch[0].material_override==kit.tree_materials.facade_panel)
		if sections.has(shape):
			sections[shape]+=count
			if shape.ends_with("Masonry"):
				assert(batch[0].material_override==kit.material("lime"))
		if shape in ["RockA","RockB","RockC"]: rocks+=count
		if shape.ends_with("Canopy") and batch[0].material_override==kit.tree_materials.porch_glass: glazed+=count
		if batch[0].material_override==kit.material("gravel_lane"): asphalt+=count
	assert(pitched==7 and skylights==7 and asphalt>20 and rocks>60 and glazed==1)
	for key in street:assert(street[key]==1)
	var balcony:AABB=kit.meshes.EmmeTallFloor.get_aabb()
	assert(balcony.position.y>3.1 and balcony.end.x<5.1 and balcony.size.z>1.3)
	assert(kit.meshes.EmmeTallBars.get_aabb().end.y>4.2)
	assert(Row.PALETTES[1].Render=="#ada1dd" and Row.PALETTES[3].Render=="#ffe29d")
	assert(sections.EmmeRender==3 and sections.EmmeRearRender==3)
	assert(sections.EmmeTallPanel==1 and sections.EmmeUpperMasonry==1)
	assert(sections.EmmeBedRail==2 and sections.EmmeBedPane==2 and sections.GardenWire==6)
	assert(kit.meshes.EmmeUpperGlass.get_aabb().end.y<6.03)
	assert(kit.meshes.EmmeRearGlass.get_aabb().end.y>5.4)
	assert(kit.meshes.EmmeGlass.get_aabb().end.y<5.6)
	assert(kit.meshes.EmmeTallGlass.get_aabb().end.y<5.8)
	assert(kit.meshes.EmmeTallTrim.get_aabb().end.y<6.3)
	assert(kit.meshes.EmmeTallPanel.get_aabb().position.y>3.2)
	assert(not kit.meshes.has("EmmeTallSkylight"))
	var roof:Mesh=kit.meshes.EmmeClay
	assert(roof.get_aabb().end.z>10. and roof.get_aabb().position.z> -1.)
	var fittings:=["SeatCane","SeatWeave","FireCoal","FireLog","CartGlass","CartTyre","CartEnamel","FireRim","JumpNet","JumpPad"]
	for batch in kit.batches:
		if batch[2] in fittings:
			assert(batch[0].multimesh.instance_count==1)
			fittings.erase(batch[2])
	assert(fittings.is_empty())
	assert(kit.meshes.CartEnamel.get_aabb().size.x>1.8)
	assert(not kit.has_node("StageFlowers"))
	assert(not kit.has_node("Backline"))
	for batch in kit.batches:
		assert(batch[2] not in ["StageOak","ShowLacquer","ShowNet"])
	assert(get_nodes_in_group("valley_windows").size()>0)
	var chassis:StaticBody3D=w.get_node("GlaceChassis")
	assert(chassis.position.is_equal_approx(w._ground_point(-1,10,.55)))
	assert(chassis.get_child(0).shape.size.is_equal_approx(Vector3(1.8,1.1,.8)))
	var original=kit.batches.size()
	# The new lawn must be free of old shell colliders, including in the approach.
	if not "survey-layout" in OS.get_cmdline_user_args():
		for b in w.map_data.buildings:
			var center:=Vector2.ZERO
			for v in b.points: center+=Vector2(v[0],v[1])
			center/=b.points.size()
			for site in preload("res://world/summer/layout.gd").MEADOW: assert(center.distance_to(site)>.02)
	var markers={}
	for destination in w.life.destinations:
		markers[destination.id]=destination.pos
	assert(markers.has("pitch") and markers.has("fest") and markers.has("stage"))
	summer.state.step=28
	summer.state.choices["M12-build"]="Kleine Bühne"
	summer.refresh()
	assert(summer.built and kit.batches.size()>original)
	var trusses:=0
	for batch in kit.batches:
		if batch[2]=="StageOak": trusses+=batch[0].multimesh.instance_count
	assert(trusses==1)
	check_dusk(w)
	check_studies(w)
	var counts:={}
	for batch in kit.batches:
		var part:String=batch[2]
		if not part.begins_with("Show") and part not in ["Limbs","Flush"]:continue
		var mesh:Mesh=batch[0].multimesh.mesh
		assert(mesh.get_surface_count()==1 and mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]!=null)
		counts[part]=counts.get(part,0)+batch[0].multimesh.instance_count
	for name in ["Limbs","Flush","ShowChrome","ShowLacquer","ShowRubber","ShowBrass","ShowGraphite","ShowVellum"]:
		assert(counts[name]==1)
	for name in ["ShowEnamel","ShowNet","ShowCollar"]:assert(counts[name]==2)
	var net:AABB=kit.meshes.ShowNet.get_aabb()
	assert(absf(net.size.x-2.*w.terrace.GOAL)<.02 and net.position.z>-.01 and net.end.z<1.12)
	var canopy:AABB=kit.meshes.Flush.get_aabb()
	assert(canopy.position.y>2.7 and canopy.position.y<3.6 and canopy.end.y>7.)
	assert(kit.meshes.Limbs.get_aabb().end.y>7.)
	assert(kit.get_node("Backline").get_child_count()==3)
	assert(kit.tree_materials.ShowDeck.get_shader_parameter("origin").is_equal_approx(detail.stage_stairs.base))
	await physics_frame
	await physics_frame
	var space=w.get_world_3d().direct_space_state
	for offset in [detail.LEFT_SPEAKER,Vector3(1.97,1.083,-1.37),Vector3(0,1.11,1.05)]:
		var centre:Vector3=detail.stage_stairs.base+offset
		var ray:=PhysicsRayQueryParameters3D.create(centre+Vector3.UP,centre)
		assert(space.intersect_ray(ray).get("collider")==kit.get_node("Backline"))
	# Collision remains on the source footprint, with a clear final approach.
	for index in 4:
		var corner:Vector2=preload("res://world/homes/row.gd").SITES[index]
		var threshold:Vector3=w._ground_point(corner.x+2.,corner.y-.62,1.15)
		var normal:=Vector3(.298,0,.955)
		var start:Vector3=w.life.doors[index].pos+Vector3.UP*1.15
		var front:=threshold-normal*.42
		var walk:=PhysicsRayQueryParameters3D.create(start,front)
		assert(space.intersect_ray(walk).is_empty())
		var wall:=PhysicsRayQueryParameters3D.create(front,threshold+normal*.44)
		var hit:Dictionary=space.intersect_ray(wall)
		assert(not hit.is_empty() and hit.position.distance_to(threshold)<.06)
	# The two parked vehicles must block movement, while M01 stays accessible.
	for z in [-82.425,-75.325,-71.775]:
		var center:Vector3=w._ground_point(-3.87,z,.75)
		var probe:=PhysicsRayQueryParameters3D.create(center-Vector3.RIGHT*2.7,center+Vector3.RIGHT*2.7)
		assert(space.intersect_ray(probe).is_empty()==(z== -71.775))
	var lo:=INF
	var hi:=-INF
	var error:=0.
	for i in 29:
		for j in 45:
			var x:float=-52.+i*.5
			var z:float=-21.+j*.5
			var raw:float=w._source_height(x,z)
			lo=minf(lo,raw)
			hi=maxf(hi,raw)
			var spot:Vector3=w._ground_point(x,z)
			var ray:=PhysicsRayQueryParameters3D.create(spot+Vector3.UP*.35,spot-Vector3.UP*.35)
			var contact:Dictionary=space.intersect_ray(ray)
			assert(not contact.is_empty())
			var at:Vector3=contact.position
			error=maxf(error,absf(at.y-spot.y))
			assert(absf(spot.y-w.terrace.LEVEL)<.001)
	assert(error<.002)
	print("14 x 22 m, original min/max ",lo," / ",hi," flat ",w.terrace.LEVEL," collision delta ",error)
	var count=kit.batches.size()
	summer.refresh()
	assert(kit.batches.size()==count)
	var crown:ShaderMaterial=kit.tree_materials.crown
	var texture=crown.get_shader_parameter("leaves")
	assert(tables==3 and tables==detail.corridor.PICNIC.size())
	weather.set_quality(0)
	assert(crown.shader==preload("res://world/oak/canopy_mobile.gdshader") and crown.get_shader_parameter("leaves")==texture)
	assert(not weather.sun.shadow_enabled)
	for batch in kit.batches:
		if batch[2] in ["Flush","EmmeTiles","EmmeUpperSlats","CartFlute","PendantCane","Rivet"]: assert(not batch[0].visible)
		if batch[2]=="EmmeClay": assert(batch[0].cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	for item in kit.batches:
		if item[2]=="bough": assert(item[0].visibility_range_end<=17.)
		if item[2]=="bloom": assert(item[0].visibility_range_end<=12.)
	weather.set_quality(2)
	assert(crown.shader==preload("res://world/oak/canopy.gdshader") and crown.get_shader_parameter("leaves")==texture)
	assert(weather.sun.shadow_enabled)
	for batch in kit.batches:
		if batch[2] in ["Flush","Rivet"]: assert(batch[0].visible)
		if batch[2]=="EmmeClay": assert(batch[0].cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED)
	weather.mode=2
	weather.update_sky(900,1)
	assert(kit.material("gravel_pavers").get_shader_parameter("wet")>0)
	assert(weather.wet and kit.material("gravel").get_shader_parameter("wet")>0)
	weather.mode=1
	weather.update_sky(1260,1)
	assert(not weather.wet and kit.lights.front().visible)
	assert(kit.material("glass").get_shader_parameter("glow")>.5)
	assert(not weather.sun.shadow_enabled and is_zero_approx(weather.sun.shadow_opacity))
	weather._process(.1)
	summer.state.minutes=1260
	weather._process(.1)
	assert(weather.transition>0 and weather.minute<1200)
	weather._process(5.)
	assert(weather.minute==1260)
	summer.state.minutes=480
	weather._process(.1)
	assert(weather.minute<360 and summer.state.minutes==480)
	weather._process(5.)
	assert(weather.minute==480)
	for tournament in [false,true]:
		w.life.football.start(tournament,0)
		await process_frame
		await process_frame
		var f=w.life.football
		if tournament:
			assert(detail.score.is_inside_tree() and f.CENTER==f.AWAY)
		else:
			assert(detail.field_score.is_inside_tree() and f.CENTER==w._ground_point(-45,-10))
			assert(not is_instance_valid(detail.arena_visuals))
			assert(f.ball.global_position.distance_to(f.CENTER)<.25)
			assert(w.player.is_on_floor() or w.player.position.y<f.CENTER.y+1.)
		w.life.football.abandon()
		await process_frame
		assert(not is_instance_valid(detail.score))
	w.queue_free()
	await process_frame
	print("WORLD GRAPHICS PASS")
	quit()

func check_dusk(w):
	var detail=w.detail
	var kit=detail.kit
	var route=detail.corridor
	var weather=detail.weather
	var counts:={}
	for batch in kit.batches:
		var key:String=batch[2]
		if not key.begins_with("Dusk"):continue
		var mm:MultiMesh=batch[0].multimesh
		counts[key]=counts.get(key,0)+mm.instance_count
		var arrays:=mm.mesh.surface_get_arrays(0)
		assert(arrays[Mesh.ARRAY_TEX_UV]!=null)
		if key!="DuskCloth":assert(arrays[Mesh.ARRAY_COLOR]!=null)
	for part in ["DuskCedar","DuskGeranium"]:assert(counts[part]==1)
	for part in ["DuskBrass","DuskWax","DuskPane","DuskFlame"]:assert(counts[part]==2)
	assert(counts.DuskLens==4 and counts.DuskHousing==4)
	assert(counts.DuskVerge>80 and counts.DuskOxeye>10 and counts.DuskCloth>30)
	var box:StaticBody3D=kit.get_node("StageFlowers")
	assert(box.position.x-box.get_child(0).shape.size.x*.5>detail.stage_stairs.base.x+1.1)
	for point in [route.STAGE_FORK,w.terrace.LANDING,Vector2(-18,-10)]:
		assert(route.edge_distance(point)<-.89)
	assert(route.edge_distance(Vector2(-17,-11.15))>.2)
	var lights:=0
	for light in kit.lights:
		if light is SpotLight3D:
			lights+=1
			var beam:Vector3=-light.global_basis.z
			assert(beam.y<-.3)
			var hit:Vector3=light.position+beam*((w.terrace.LEVEL-light.position.y)/beam.y)
			var offset:Vector2=(Vector2(hit.x,hit.z)-w.terrace.CENTER).abs()
			assert(offset.x<w.terrace.HALF.x and offset.y<w.terrace.HALF.y)
	assert(lights==4)
	var flame:StandardMaterial3D=kit.tree_materials.DuskFlame
	for crossing in [360,1200]:
		for offset in [-1,0,1]:
			weather.update_sky(crossing+offset,1)
			assert(weather.sun.light_energy<.03 and weather.sun.shadow_opacity<.03)
	weather.update_sky(780,1)
	assert(is_equal_approx(weather.sun.shadow_opacity,1.))
	assert(is_zero_approx(flame.emission_energy_multiplier))
	assert(is_zero_approx(kit.tree_materials.ShowDeck.get_shader_parameter("dusk")))
	weather.update_sky(1140,1)
	assert(flame.emission_energy_multiplier>0. and kit.tree_materials.DuskLens.emission_energy_multiplier>0.)
	assert(kit.tree_materials.ShowDeck.get_shader_parameter("dusk")>0.)
	var head:Mesh=kit.meshes.Mophead
	assert(head.get_surface_count()==1 and head.get_aabb().size.y>.28)
	var bands:PackedVector2Array=head.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
	var regions:={}
	for uv in bands:regions[roundi((uv.x-.5)/2.)]=true
	assert(regions.size()==3)
	for level in [0,2]:
		weather.set_quality(level)
		var blooms:=0
		var roots:=0
		# Dummy rendering returns zero origins for all MultiMesh transforms.
		var read_positions:=DisplayServer.get_name()!="headless"
		for batch in kit.batches:
			if batch[2]=="Mophead":
				var plant:MultiMeshInstance3D=batch[0]
				blooms+=plant.multimesh.instance_count
				assert(plant.multimesh.mesh==(kit.meshes.Hydrangea if level==0 else head))
				assert(plant.material_override==(kit.material("leaf") if level==0 else kit.tree_materials.Mophead))
			if batch[2]=="DuskPane":assert(batch[0].visible==(level>0))
			if batch[2]=="DuskVerge":
				var mm:MultiMesh=batch[0].multimesh
				assert(mm.visible_instance_count==ceili(mm.instance_count*(.44 if level==0 else 1.)))
				if not read_positions:continue
				for index in mm.visible_instance_count:
					var p:=mm.get_instance_transform(index).origin
					if Vector2(p.x,p.z).distance_to(w.terrace.TREE)<1.4:roots+=1
		assert(blooms>0)
		print("FLOWERS ",level," ",blooms)
		if read_positions:
			print("ROOTS ",level," ",roots)
			assert(roots>=8)
	print("DUSK PASS ",counts)

func check_studies(w):
	var kit=w.detail.kit
	var market=w.detail.market
	var previous:int=kit.quality
	var at_market:bool=market.cart_at_market
	var totals:={}
	var movable:=[]
	for batch in kit.batches:
		var key:String=batch[2]
		if key not in ["Sage","CartTrim","CartRose","Linen","Porch"]:continue
		var item:MultiMeshInstance3D=batch[0]
		var mesh:=item.multimesh.mesh
		assert(mesh.get_surface_count()==1)
		var arrays:=mesh.surface_get_arrays(0)
		assert(arrays[Mesh.ARRAY_TEX_UV]!=null and arrays[Mesh.ARRAY_COLOR]!=null)
		totals[key]=totals.get(key,0)+item.multimesh.instance_count
		if key.begins_with("Cart"):
			assert(item in market.cart_parts)
			movable.append([item,item.transform])
	assert(totals=={"Sage":24,"CartRose":1,"CartTrim":1,"Linen":1,"Porch":2})
	market.dock_cart(not at_market)
	for entry in movable:assert(not entry[0].transform.is_equal_approx(entry[1]))
	market.dock_cart(at_market)
	for entry in movable:assert(entry[0].transform.origin.distance_to(entry[1].origin)<.001)
	for quality in [2,0,1]:
		kit.set_quality(quality)
		for batch in kit.batches:
			if batch[2] in ["SeatOchre","SeatLinen"]:assert(batch[0].visible==(quality==0))
			if batch[2] in ["Linen","Sage","CartRose"]:assert(batch[0].visible==(quality>0))
	kit.set_quality(previous)
	print("CRAFT PASS ",totals)
