extends SceneTree

var checks: int=0
var failures: int=0
var capture: bool=false
var review: Node
var controller: GameController

func _initialize() -> void:
	capture="--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"
	_run.call_deferred()

func _run() -> void:
	root.content_scale_size=Vector2i(1080,1920)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size=Vector2i(450,800)
	review=(load("res://tests/visual_review.tscn") as PackedScene).instantiate()
	review.review_directory="res://.godot/h5-face-%d"%Time.get_ticks_usec()
	root.add_child(review)
	controller=review.controller
	await create_timer(.3).timeout
	var room: CasinoEnvironment=controller._table.presentation.room
	var dealer: DealerVisual=room.dealer
	var camera: SurgicalCamera=room.camera
	var before:=JSON.stringify(SaveCodec.encode(controller.profile,controller.engine,controller.organs,controller.ability))
	var triangles: Array[Vector3]=[]
	_collect_triangles(dealer.facial_mask,dealer.head,triangles)
	_check(triangles.size()>0,"mask retains real geometry after static batching")
	_check(dealer.cyber_lens.mesh!=null and dealer.cyber_lens.is_visible_in_tree(),"cybernetic lens is visible and not lost in static batching")
	_check(dealer.facial_mask.get_parent()==dealer.head,"mask follows the animated head without a second pivot")
	_check((dealer.sculpted_face.material_override as StandardMaterial3D).albedo_texture==null,"face uses sculpted geometry, not a projected photograph")
	var arrays: Array=dealer.sculpted_face.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	var outside: bool=true
	for i: int in range(0,vertices.size(),3):
		var geometric: Vector3=(vertices[i+1]-vertices[i]).cross(vertices[i+2]-vertices[i]).normalized()
		if geometric.length_squared()>.1 and geometric.dot(normals[i])>-.9:outside=false
	_check(outside,"sculpt uses Godot clockwise faces with outward lighting normals")
	for arm: Node3D in [dealer.human_hand,dealer.prosthesis]:
		var palm: MeshInstance3D=arm.get_node("ContinuousArmPalm")
		var digits: Node3D=arm.get_node("AttachedDigits")
		var count: int=0
		for digit: Node in digits.get_children():
			if not digit.has_meta("root_center"):continue
			count+=1
			_check(_inside_mesh(palm.mesh,digit.get_meta("root_center")),"each digit starts inside the continuous arm/palm: "+String(digit.name))
		_check(count==5,"five attached digits per hand")
	var shoulder: Vector3=dealer.prosthesis.global_position
	dealer.deal()
	await create_timer(.10).timeout
	_check(dealer.prosthesis.global_position.is_equal_approx(shoulder),"dealing pivots at shoulder without pulling arm out of sleeve")
	await _shot("dealing")
	await create_timer(.25).timeout
	_check(is_zero_approx(dealer.prosthesis.rotation.x),"arm returns after dealing")
	for dimensions: Vector2i in [Vector2i(360,640),Vector2i(390,844),Vector2i(450,800),Vector2i(768,1024),Vector2i(1280,720)]:
		root.size=dimensions
		await _frames()
		_check_sightlines(dealer,camera,triangles,"general "+str(dimensions))
		await _shot("table-%dx%d"%[dimensions.x,dimensions.y])
	root.size=Vector2i(450,800)
	await _frames()
	# The mask must remain clear of both eyes while the head reacts and the
	# real camera moves, not only in a static authoring pose.
	for pose: SurgicalCamera.Pose in [SurgicalCamera.Pose.DEAL,SurgicalCamera.Pose.ORGAN,SurgicalCamera.Pose.REVEAL,SurgicalCamera.Pose.RESULT]:
		camera.cue(pose)
		dealer.react(-20 if pose==SurgicalCamera.Pose.RESULT else 20)
		await create_timer(.23).timeout
		_check_sightlines(dealer,camera,triangles,"animated "+str(pose))
	await create_timer(.85).timeout
	_check(camera.position.is_equal_approx(camera.base_position),"camera returns after facial visibility checks")
	_check(absf(dealer.head.rotation.x)<.001,"head reaction returns to neutral")
	_check(JSON.stringify(SaveCodec.encode(controller.profile,controller.engine,controller.organs,controller.ability))==before,"face presentation never changes gameplay, deck, inventory or save data")
	# A close-up is evidence of actual Godot geometry, not a replacement camera
	# or a promotional image used in production.
	if capture:
		dealer.set_process(false)
		camera.set_process(false)
		camera.position=dealer.head.global_position+Vector3(0,.20,2.7)
		camera.look_at(dealer.head.global_position+Vector3(0,.05,.1))
		await _frames()
		await _shot("face-detail")
		camera.position=dealer.head.global_position+Vector3(-1.1,.22,2.5)
		camera.look_at(dealer.head.global_position+Vector3(0,.05,.1))
		await _frames()
		await _shot("face-three-quarter")
		for side: float in [-1,1]:
			var target: Vector3=dealer.to_global(Vector3(side*.48,.29,.78))
			camera.position=target+Vector3(side*.12,.75,1.18)
			camera.look_at(target)
			await _frames()
			await _shot("hand-"+("human" if side<0 else "mechanical"))
		camera.set_process(true)
		camera.reset()
		dealer.set_process(true)
	review.queue_free()
	await _frames()
	print("H5 FACE RESULT: %d checks, %d failures"%[checks,failures])
	quit(0 if failures==0 else 1)

func _collect_triangles(node: Node3D, head: Node3D, output: Array[Vector3]) -> void:
	for child: Node in node.get_children():
		if child is MeshInstance3D and child.mesh!=null:
			var mesh: Mesh=child.mesh
			var transform: Transform3D=head.global_transform.affine_inverse()*child.global_transform
			for face: Vector3 in mesh.get_faces():output.append(transform*face)
		if child is Node3D:_collect_triangles(child,head,output)

func _check_sightlines(dealer: DealerVisual, camera: Camera3D, triangles: Array[Vector3], label: String) -> void:
	var eyes: Array[Vector3]=[Vector3(-.10,.10,.19),Vector3(.135,.12,.281)]
	for eye: Vector3 in eyes:
		var target: Vector3=dealer.head.to_global(eye)
		var direction: Vector3=(target-camera.global_position).normalized()
		var blocked: bool=false
		for i: int in range(0,triangles.size(),3):
			var hit: Variant=Geometry3D.ray_intersects_triangle(camera.global_position,direction,dealer.head.to_global(triangles[i]),dealer.head.to_global(triangles[i+1]),dealer.head.to_global(triangles[i+2]))
			if hit!=null and camera.global_position.distance_to(hit)<camera.global_position.distance_to(target):
				blocked=true
				break
		_check(not blocked,"mask never obscures eye from "+label)
		_check(Rect2(Vector2.ZERO,Vector2(camera.get_viewport().size)).has_point(camera.unproject_position(target)),"eye remains framed in "+label)

func _frames() -> void:
	for i: int in range(6):await process_frame

func _shot(label: String) -> void:
	if not capture:return
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png("res://.godot/h5-model-"+label+".png")==OK,"capture "+label)

func _inside_mesh(mesh: Mesh, point: Vector3) -> bool:
	var faces: PackedVector3Array=mesh.get_faces()
	var distances: Array[float]=[]
	for i: int in range(0,faces.size(),3):
		var hit: Variant=Geometry3D.ray_intersects_triangle(point,Vector3(.031,.113,.991).normalized(),faces[i],faces[i+1],faces[i+2])
		if hit==null:continue
		var distance: float=point.distance_to(hit)
		var duplicate: bool=false
		for previous: float in distances:
			if absf(previous-distance)<.00001:duplicate=true
		if not duplicate:distances.append(distance)
	return distances.size()%2==1

func _check(ok: bool, label: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
