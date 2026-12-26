extends SceneTree

var checks: int=0
var failures: int=0
var directory: String
var capture: bool
var review: Node

func _initialize() -> void:
	directory="res://.godot/h5-check-%d" % Time.get_ticks_usec()
	capture="--capture" in OS.get_cmdline_user_args()
	_run.call_deferred()

func _run() -> void:
	root.content_scale_size=Vector2i(1080,1920)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
	root.size=Vector2i(450,800)
	_check_static_batch()
	await _camera_layout_and_cards()
	for index: int in range(9):await _round(index)
	print("H5 VISUAL RESULT: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)

func _check_static_batch() -> void:
	var fixture:=Node3D.new()
	root.add_child(fixture)
	var material:=SurgicalMesh.material(5)
	var profile:=SurgicalMesh.profile(fixture,[Vector4(0,.4,.04,0),Vector4(1,.4,.04,0)],12,Vector3.ZERO,material)
	var cylinder:=SurgicalMesh.cylinder(fixture,Vector3(0,2,0),.15,.1,material)
	var expected: int=profile.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()+cylinder.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()
	SurgicalMesh.bake_static(fixture)
	var vertices: int=0
	for child: Node in fixture.get_children():
		if child is MeshInstance3D and child.mesh!=null:
			vertices+=child.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()
	_check(vertices==expected,"batch preserves indexed cuffs and unindexed apron triangles")
	fixture.queue_free()

func _open(index: int, resume: bool=false) -> GameController:
	review=(load("res://tests/visual_review.tscn") as PackedScene).instantiate()
	review.scenario=index
	review.review_directory=directory
	review.resume_saved=resume
	root.add_child(review)
	return review.controller

func _close() -> void:
	review.queue_free()
	await process_frame
	await process_frame

func _camera_layout_and_cards() -> void:
	var c:=_open(0)
	await create_timer(.3).timeout
	var ui: TableUI=c._table
	var view: TablePresentation=ui.presentation
	var camera: SurgicalCamera=view.room.camera
	var initial:=JSON.stringify(SaveCodec.encode(c.profile,c.engine,c.organs,c.ability))
	for pose: SurgicalCamera.Pose in [SurgicalCamera.Pose.DEAL,SurgicalCamera.Pose.ORGAN,SurgicalCamera.Pose.REVEAL,SurgicalCamera.Pose.RESULT,SurgicalCamera.Pose.WORKSHOP]:
		camera.cue(pose)
		await create_timer(.05).timeout
		_check(camera.position.distance_to(camera.base_position)<.3,"bounded camera travel")
	await create_timer(.85).timeout
	_check(camera.pose==SurgicalCamera.Pose.GENERAL and camera.position.is_equal_approx(camera.base_position),"interrupted cues return to seated pose")
	camera.set_reduced(true)
	camera.cue(SurgicalCamera.Pose.ORGAN)
	await create_timer(.25).timeout
	_check(camera.position.is_equal_approx(camera.base_position),"reduced camera stays still")
	camera.set_reduced(false)
	view.set_sound(false)
	view.sound("chip")
	_check(not (view.sounds.chip as AudioStreamPlayer).playing and (view._room_audio.stream_paused or not view._room_audio.playing),"mute silences events and loop")
	ui._save_presentation_options(true,false)
	_check(FileAccess.file_exists(c.save_path+".presentation.cfg"),"presentation preferences saved separately")
	_check(JSON.stringify(SaveCodec.encode(c.profile,c.engine,c.organs,c.ability))==initial,"camera sound and settings never mutate profile deck or money")
	for dimensions: Vector2i in [Vector2i(360,640),Vector2i(390,844),Vector2i(450,800),Vector2i(768,1024),Vector2i(1280,720)]:
		root.size=dimensions
		await _frames()
		_check(ui.get_global_rect().encloses(ui._world_view.get_global_rect()),"world fits "+str(dimensions))
		_check(absf(ui._world_view.get_global_rect().get_center().x-ui._world_area.get_global_rect().get_center().x)<1.0,"world stays centered after parent margins change "+str(dimensions))
		_check(ui._world_view.size.x>250 and ui._world_view.size.y>350,"world retains meaningful resolution")
		for name: String in ["%PrimaryAction","%IncreaseBet","%InventoryAction"]:
			var control: Control=ui.get_node(name)
			_check(ui.get_global_rect().encloses(control.get_global_rect()),"touch control fits "+name)
		await _shot("betting-%dx%d" % [dimensions.x,dimensions.y])
	root.size=Vector2i(450,800)
	await _frames()
	# Reach the long hand through real transitions in an isolated engine. Rendering
	# cards over BETTING would leave its selector on top and misrepresent gameplay.
	var order: Array[int]=[0,12,13,7,26,39,1,14,27,40,2,15,28]
	var cards: Array[PlayingCard]=[]
	for id: int in range(52):
		if id not in order:order.append(id)
	for id: int in order:cards.append(SaveCodec._card(id))
	var fixture:=BlackjackEngine.new(Deck.new(cards))
	fixture.select_bet(20)
	fixture.begin_hand()
	for i: int in range(4):fixture.deal_next_card()
	while fixture.state==BlackjackEngine.State.PLAYER_TURN:fixture.hit()
	var hand:=fixture.player_hand
	ui.render(fixture,true)
	ui.render_organs(fixture,c.organs,c.ability,c.profile.equipment.unit_at(&"eye"),true,false)
	ui.render_inventory(c.profile,false,true)
	_check(fixture.state==BlackjackEngine.State.DEALER_TURN and not ui._bet_panel.visible,"long hand reaches dealer turn with betting overlay hidden")
	await create_timer(.35).timeout
	_check(view.player_cards.size()==11,"eleven legal cards represented")
	for i: int in range(view.player_cards.size()):
		var card: CardVisual=view.player_cards[i]
		_check(card.card_id==hand.card_at(i).id(),"3D face preserves card identity")
		var rect:=Rect2(Vector2(card.position.x,card.position.z)-Vector2(.43,.62)*card.scale.x*.5,Vector2(.43,.62)*card.scale.x)
		var projected:=PackedVector2Array()
		for offset: Vector3 in [Vector3(-.215,.01,-.31),Vector3(.215,.01,-.31),Vector3(-.215,.01,.31),Vector3(.215,.01,.31)]:
			var point:=camera.unproject_position(card.position+offset*card.scale.x)
			projected.append(ui._world_view.global_position+point*ui._world_view.size/Vector2(camera.get_viewport().size))
		var screen_bounds:=Rect2(projected[0],Vector2.ZERO)
		for point: Vector2 in projected:screen_bounds=screen_bounds.expand(point)
		_check(not screen_bounds.intersects(ui._stake_hud.get_global_rect()),"stake plate never hides a long-hand card")
		for device: HandDisplay in [view.player_display,view.dealer_display]:
			var face_bounds:=Rect2()
			for corner: Vector3 in [Vector3(-.47,-.20,.03),Vector3(.47,-.20,.03),Vector3(-.47,.20,.03),Vector3(.47,.20,.03)]:
				var point:=camera.unproject_position(device.to_global(corner))
				point=ui._world_view.global_position+point*ui._world_view.size/Vector2(camera.get_viewport().size)
				face_bounds=Rect2(point,Vector2.ZERO) if face_bounds==Rect2() else face_bounds.expand(point)
			_check(not screen_bounds.intersects(face_bounds),"physical meter never hides a long-hand card")
		for j: int in range(i):
			var other: CardVisual=view.player_cards[j]
			var other_rect:=Rect2(Vector2(other.position.x,other.position.z)-Vector2(.43,.62)*other.scale.x*.5,Vector2(.43,.62)*other.scale.x)
			_check(not rect.intersects(other_rect),"long hand has no overlapping physical cards")
		for corner: Vector3 in [card.position+Vector3(-.215,.01,-.31)*card.scale.x,card.position+Vector3(.215,.01,.31)*card.scale.x]:
			var screen:=camera.unproject_position(corner)
			_check(Rect2(Vector2.ZERO,Vector2(camera.get_viewport().size)).has_point(screen),"long hand inside camera")
	await _shot("eleven-cards")
	await view.collect_cards(.15,.10).finished
	_check(view.player_cards.is_empty() and view.dealer_cards.is_empty(),"physical collection clears both arrays")
	await _close()
	print("H5 camera/layout/long-hand complete")
	c=_open(0,true)
	await _frames()
	_check(c._table.presentation.room.camera.reduced_motion and not c._table.presentation.sound_enabled,"presentation options resume")
	_check(JSON.stringify(SaveCodec.encode(c.profile,c.engine,c.organs,c.ability))==initial,"preferences reopen leaves profile identical")
	if capture and DisplayServer.get_name()!="headless":
		await create_timer(.5).timeout
		var began: int=Time.get_ticks_usec()
		for i: int in range(90):await process_frame
		print("H5 STEADY WINDOW 450x800: mean_frame_ms=%.2f draws=%d primitives=%d" % [(Time.get_ticks_usec()-began)/90000.0,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
	await _close()

func _round(index: int) -> void:
	var c:=_open(index)
	await _frames()
	var ui: TableUI=c._table
	var view: TablePresentation=ui.presentation
	var starting: int=c.engine.balance+c.engine.committed_bet
	if c.engine.state==BlackjackEngine.State.BETTING:
		if index==7:
			c.request_organ_selection(true)
			await _until(func() -> bool:return not c.busy)
		c.request_deal()
		await _until(func() -> bool:return c.engine.state!=BlackjackEngine.State.DEALING)
	if c.engine.state==BlackjackEngine.State.PLAYER_TURN:
		await _until(func() -> bool:return not c.busy)
		_check(view.dealer_cards.size()==2 and view.dealer_cards[1].face_down,"hole card stays physically hidden")
		if index not in [1,6,8]:
			c.request_organ_selection(true)
			await _until(func() -> bool:return not c.busy)
			c.request_organ_ability()
			await _until(func() -> bool:return not c.busy)
		await create_timer(.35).timeout
		if c.organs.committed!=null:
			_check(view.physical_organ.visible and view.physical_organ.instance_id==c.organs.committed.instance_id,"physical wager follows real instance")
			_check(view.physical_organ.body.get_child(0).mesh!=null,"organ remains independently animated after static batching")
		await _shot("case-%d-turn" % index)
		if index==2:
			c.request_hit()
			await _until(func() -> bool:return not c.busy)
		if c.engine.state==BlackjackEngine.State.PLAYER_TURN:c.request_stand()
	await _until(func() -> bool:return ui.resolution_phase==TableUI.ResolutionPhase.RESULT)
	_check(not view.dealer_cards[1].face_down,"dealer face revealed for result")
	_check(view.player_cards.size()==c.engine.player_hand.count(),"cards remain during result pause")
	var snapshot:=JSON.stringify(SaveCodec.encode(c.profile,c.engine,c.organs,c.ability))
	var expected: int=starting+c.engine.last_return-c.engine.last_bet
	for i: int in range(3):
		view.render(c.engine)
		view.result(c.engine)
		c.request_deal()
	_check(JSON.stringify(SaveCodec.encode(c.profile,c.engine,c.organs,c.ability))==snapshot,"visual refresh/input cannot settle twice")
	await create_timer(.40).timeout
	await _shot("case-%d-result" % index)
	await _until(func() -> bool:return not c.busy)
	_check(c.engine.balance==expected,"physical animation preserves net settlement")
	_check(view.player_cards.is_empty() and view.dealer_cards.is_empty(),"table empty after result")
	_check(c.engine.state==BlackjackEngine.State.GAME_OVER if index==5 else c.engine.state==BlackjackEngine.State.BETTING,"manual deal or game over after collection")
	if c.organs.last_result in [OrganWagerSystem.Result.LOST,OrganWagerSystem.Result.PUSH_LOST]:
		_check(not view.physical_organ.visible and c.profile.inventory.find(view.physical_organ.instance_id)==null,"lost physical organ and ownership removed")
	await _shot("case-%d-cleared" % index)
	if capture and DisplayServer.get_name()!="headless":
		print("H5 RENDER: objects=%d primitives=%d draws=%d frame_ms=%.2f" % [Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.TIME_PROCESS)*1000])
	await _close()
	c=_open(index,true)
	await _frames()
	_check(c._table.presentation.player_cards.is_empty() and c.engine.balance==expected,"reopening settled game restores no old cards or payment")
	await _close()
	print("H5 physical round %d complete" % index)

func _frames() -> void:
	for i: int in range(6):await process_frame

func _until(condition: Callable) -> void:
	var deadline: int=Time.get_ticks_msec()+12000
	while not condition.call() and Time.get_ticks_msec()<deadline:await process_frame
	_check(condition.call(),"animation/state completes before deadline")

func _shot(label: String) -> void:
	if not capture or DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png("res://.godot/h5-"+label+".png")==OK,"capture "+label)

func _check(ok: bool, label: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
