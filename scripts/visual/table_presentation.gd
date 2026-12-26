class_name TablePresentation
extends Node

var room: CasinoEnvironment
var dealer_cards: Array[CardVisual]=[]
var player_cards: Array[CardVisual]=[]
var physical_organ: OrganVisual
var wager_chips: Node3D
var displayed_stake: int=0
var _round: int=-1
var _state: int=-1
var _retired: bool=false
var _organ_key: String=""
var _resolved_round: int=-1
var _peek_key: String=""
var _collection: Tween
var _chip_motion: Tween
var sounds: Dictionary={}
var sound_enabled: bool=true
var _audio_visible: bool = true
var _ambience_volume: float = 1.0
var _effects_volume: float = 1.0
var _room_audio: AudioStreamPlayer
var sequences: OrganSequencePlayer
var _resolution_unit: OrganInstance
var dealer_display: HandDisplay
var player_display: HandDisplay
var reserve_display: HandDisplay
var _run_dealer_key: String = ""
var _audio_mapping_path:String="res://resources/casino_01/audio_events.json"
var _ambient_environment:StringName=&"operating_room"

func configure(value: CasinoEnvironment) -> void:
	room=value
	wager_chips=Node3D.new()
	wager_chips.name="CommittedChips"
	room.wager_root.add_child(wager_chips)
	physical_organ=OrganVisual.new()
	room.eye_tray.add_child(physical_organ)
	physical_organ.hide()
	for id: String in ["card","chip","relay","servo"]:
		var voice:=AudioStreamPlayer.new()
		voice.stream=load("res://assets/audio/"+id+".wav")
		voice.volume_db=-9
		add_child(voice)
		sounds[id]=voice
	_room_audio=AudioStreamPlayer.new()
	var hum: AudioStreamWAV=(load("res://assets/audio/room.wav") as AudioStreamWAV).duplicate()
	hum.loop_mode=AudioStreamWAV.LOOP_FORWARD
	hum.loop_end=int(hum.get_length()*hum.mix_rate)
	_room_audio.stream=hum
	_room_audio.volume_db=-19
	add_child(_room_audio)
	if DisplayServer.get_name()!="headless":_room_audio.play()
	# Reserves are physical decoration, never a second balance.
	for j: int in range(3):
		for k: int in range(5-j):
			_chip(room.table_root,Vector3(-1.52+j*.18,1.07+k*.035,.47+j*.15),j)
	SurgicalMesh.bake_static(room.table_root,[physical_organ])
	dealer_display=HandDisplay.new()
	dealer_display.caption="CRUPIER"
	room.add_child(dealer_display)
	dealer_display.position=Vector3(0,1.08,-.46)
	dealer_display.rotation.x=-.85
	dealer_display.scale=Vector3.ONE*1.2
	player_display=HandDisplay.new()
	player_display.caption="JUGADOR"
	room.add_child(player_display)
	player_display.position=Vector3(0,1.00,2.10)
	player_display.rotation.x=-.85
	player_display.scale.y=.75
	reserve_display=HandDisplay.new()
	reserve_display.name="DealerReserve"
	reserve_display.caption="RESERVA · FICHAS"
	room.add_child(reserve_display)
	reserve_display.position=Vector3(1.17,1.10,-.43)
	reserve_display.rotation.x=-.85
	reserve_display.scale=Vector3.ONE*.95
	reserve_display.hide()

func render_run(run: RunSession) -> void:
	room.dealer.reduced_motion=room.camera.reduced_motion
	reserve_display.visible=run!=null and run.config!=null
	if not reserve_display.visible:return
	room.apply_environment(run.config)
	var mapping_path:=run.config.audio_path if not run.config.audio_path.is_empty() else "res://resources/casino_01/audio_events.json"
	if mapping_path!=_audio_mapping_path:
		_audio_mapping_path=mapping_path
		if sounds.has("casino_events"):
			sounds.casino_events.queue_free();sounds.erase("casino_events")
	if _ambient_environment!=run.config.environment_id:
		_ambient_environment=run.config.environment_id
		var path:="res://assets/audio/room.wav" if _ambient_environment==&"operating_room" else "res://assets/audio/world_expansion/%s.wav"%_ambient_environment
		var loop:AudioStreamWAV=(load(path) as AudioStreamWAV).duplicate()
		loop.loop_mode=AudioStreamWAV.LOOP_FORWARD;loop.loop_end=int(loop.get_length()*loop.mix_rate)
		_room_audio.stream=loop
		if sound_enabled and DisplayServer.get_name()!="headless":_room_audio.play()
		set_sound(sound_enabled)
	reserve_display.set_reading(RunEconomy.format_chips(run.engine.economy.reserve))
	var definition:=run.config.dealers[run.dealer_index]
	var key: String="%d/%s/%d" % [run.serial,definition.dealer_id,definition.visual_variant]
	if key!=_run_dealer_key:
		_run_dealer_key=key
		room.dealer.apply_variant(definition)
	if run.encounter!=null:
		CasinoDealerStyle.sync_components(room.dealer,run.encounter.objective)
		WorldExpansionDealerStyle.sync_components(room.dealer,run.encounter.objective)

func casino_event(category: StringName) -> void:
	if not sounds.has("casino_events"):
		var mapping:Variant=JSON.parse_string(FileAccess.get_file_as_string(_audio_mapping_path))
		if not mapping is Dictionary: return
		var voice:=AudioStreamPlayer.new()
		voice.volume_db=-14 + linear_to_db(maxf(_effects_volume, 0.0001))
		add_child(voice)
		sounds["casino_events"]=voice
		voice.set_meta("mapping",mapping)
	var voice:AudioStreamPlayer=sounds["casino_events"]
	var mapping:Dictionary=voice.get_meta("mapping")
	var path:String=str(mapping.get(String(category),""))
	if sound_enabled and _audio_visible and _effects_volume > 0 and not path.is_empty() and DisplayServer.get_name()!="headless":
		voice.stream=load(path)
		voice.play()
	if category in [&"phase",&"ability",&"pressure",&"defeated",&"final"]:
		room.dealer.react(-1 if category==&"pressure" else 1)

func set_sound(enabled: bool) -> void:
	sound_enabled=enabled
	_room_audio.stream_paused=not enabled or not _audio_visible or _ambience_volume <= 0
	if not enabled:
		for voice: AudioStreamPlayer in sounds.values(): voice.stop()

func set_mix(ambience: float, effects: float) -> void:
	_ambience_volume = clampf(ambience, 0, 1)
	_effects_volume = clampf(effects, 0, 1)
	_room_audio.volume_db = -19 + linear_to_db(maxf(_ambience_volume, 0.0001))
	for key: String in sounds:
		var voice: AudioStreamPlayer = sounds[key]
		voice.volume_db = (-14 if key == "casino_events" else -9) + linear_to_db(maxf(_effects_volume, 0.0001))
		if _effects_volume <= 0: voice.stop()
	set_sound(sound_enabled)

func set_audio_visible(value: bool) -> void:
	_audio_visible = value
	set_sound(sound_enabled)
	if not value:
		for voice: AudioStreamPlayer in sounds.values(): voice.stop()

func sound(id: String) -> void:
	if sound_enabled and _audio_visible and _effects_volume > 0 and sounds.has(id) and DisplayServer.get_name()!="headless": sounds[id].play()

func _exit_tree() -> void:
	for voice: AudioStreamPlayer in sounds.values():
		voice.stop()
		voice.stream=null
	if _room_audio!=null:
		_room_audio.stop()
		_room_audio.stream=null

func render(engine: BlackjackEngine) -> void:
	if room==null: return
	if _round!=engine.round_number:
		clear_cards()
		_round=engine.round_number
		_retired=false
		_resolved_round=-1
	var cleared_state: bool=engine.state in [BlackjackEngine.State.BETTING,BlackjackEngine.State.GAME_OVER]
	if cleared_state:
		if not dealer_cards.is_empty() or not player_cards.is_empty(): clear_cards()
		_retired=engine.round_number>0
		if engine.committed_bet==0 and physical_organ.state in [OrganInstance.State.LOST,OrganInstance.State.COOLDOWN]: physical_organ.hide()
	else:
		if not _retired:
			_hand(engine.dealer_hand,not engine.dealer_revealed,dealer_cards,.10)
			_hand(engine.player_hand,false,player_cards,1.25)
	if _state!=engine.state:
		if engine.state==BlackjackEngine.State.DEALING:
			room.camera.cue(SurgicalCamera.Pose.DEAL)
		elif engine.state==BlackjackEngine.State.DEALER_TURN:
			room.camera.cue(SurgicalCamera.Pose.REVEAL)
		_state=engine.state
	var stake: int=engine.committed_bet
	if stake!=displayed_stake and engine.state!=BlackjackEngine.State.RESOLUTION:
		_set_stake(stake)

func _hand(hand: Hand, hidden: bool, cards: Array[CardVisual], z: float) -> void:
	for i: int in range(hand.count()):
		var added: bool=i>=cards.size()
		if added:
			var card:=CardVisual.new()
			room.add_child(card)
			cards.append(card)
		cards[i].set_card(hand.card_at(i),hidden and i==1)
		var count_in_row: int=mini(6,hand.count()-(i/6)*6)
		var extent: float=.72 if hand.count()>6 else minf(1.0,4.8/maxi(1,hand.count()))
		var spacing: float=.47*extent
		var target:=Vector3((float(i%6)-float(count_in_row-1)*.5)*spacing,
			.956+float(i)*.0015,z+(-.23 if hand.count()>6 else 0.0)+(i/6)*.48)
		if added:
			cards[i].scale=Vector3.ONE*extent
			cards[i].arrive(target,float(i%3-1)*.022,true)
			room.dealer.deal()
			sound("card")
		else:
			cards[i].arrange(target,extent)

func sync_organ(wager: OrganWagerSystem, unit: OrganInstance) -> void:
	if room==null: return
	_resolution_unit=wager.last_organ if _state==BlackjackEngine.State.RESOLUTION else null
	if sequences!=null and sequences.active:return
	var shown: bool=unit!=null and (wager.selected_id==unit.instance_id or wager.committed==unit or (_state==BlackjackEngine.State.RESOLUTION and wager.last_organ==unit))
	if not shown:
		physical_organ.hide()
		_organ_key=""
		return
	var key: String="%s/%d/%s" % [unit.instance_id,unit.state,wager.selected_id]
	if key==_organ_key:return
	_organ_key=key
	physical_organ.bind_unit(unit)
	physical_organ.position=Vector3(0,.20,0)
	physical_organ.show()
	if sequences!=null:sequences.blood.show()

func play_organ_resolution() -> void:
	if sequences==null or _resolution_unit==null:return
	sequences.play(&"loss" if _resolution_unit.state==OrganInstance.State.LOST else &"keep",_resolution_unit)
	while is_instance_valid(sequences) and sequences.active:await get_tree().process_frame

func result(engine: BlackjackEngine) -> void:
	if _resolved_round==engine.round_number:return
	_resolved_round=engine.round_number
	var net: int=engine.last_return-engine.last_bet
	room.dealer.react(net)
	room.camera.cue(SurgicalCamera.Pose.RESULT)
	if _chip_motion!=null and _chip_motion.is_valid():_chip_motion.kill()
	_chip_motion=create_tween()
	_chip_motion.tween_property(wager_chips,"position:z",.45 if net>=0 else -.7,.35).set_trans(Tween.TRANS_CUBIC)
	sound("chip")

func sync_ability(ability: OrganAbilitySystem) -> void:
	if ability.revealed_card==null:return
	var key: String="%d/%d" % [ability.used_hand_id,ability.revealed_card.id()]
	if key==_peek_key:return
	_peek_key=key
	physical_organ.pulse()
	sound("servo")

func collect_cards(seconds: float, fade: float) -> Tween:
	if _collection!=null and _collection.is_valid():_collection.kill()
	_retired=true
	_collection=create_tween().set_parallel(true)
	var all_cards: Array[CardVisual]=[]
	all_cards.append_array(dealer_cards)
	all_cards.append_array(player_cards)
	for i: int in range(all_cards.size()):
		var card: CardVisual=all_cards[i]
		card.retire()
		_collection.tween_property(card,"position",Vector3(.62,1.03+i*.004,-.83),seconds).set_delay(minf(i*.025,.12)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		_collection.tween_property(card,"rotation",Vector3.ZERO,seconds)
	_collection.chain().tween_interval(.08)
	for card: CardVisual in all_cards:
		_collection.parallel().tween_method(card.fade,0.0,1.0,fade)
	_collection.chain().tween_callback(clear_cards)
	return _collection

func clear_cards() -> void:
	if dealer_display!=null:dealer_display.set_reading("—")
	if player_display!=null:player_display.set_reading("—")
	for cards: Array[CardVisual] in [dealer_cards,player_cards]:
		for card: CardVisual in cards:
			card.retire()
			card.queue_free()
		cards.clear()

func _set_stake(value: int) -> void:
	displayed_stake=value
	for child: Node in wager_chips.get_children():
		wager_chips.remove_child(child);child.queue_free()
	if _chip_motion!=null and _chip_motion.is_valid():_chip_motion.kill()
	wager_chips.position=Vector3.ZERO
	if value<=0:return
	for j: int in range(mini(8,maxi(1,int(ceil(value/5.0))))):
		_chip(wager_chips,Vector3(-.95,1.00+j*.035,-.02),1)
	SurgicalMesh.bake_static(wager_chips)
	wager_chips.position.z=.3
	_chip_motion=create_tween()
	_chip_motion.tween_property(wager_chips,"position:z",0.0,.22)
	sound("chip")

func _chip(parent: Node3D, at: Vector3, kind: int) -> void:
	var mat:=SurgicalMesh.material(10 if kind%2==0 else 3)
	var chip:=SurgicalMesh.cylinder(parent,at,.084,.031,mat,16)
	for j: int in range(6):
		var a: float=TAU*j/6
		var mark:=SurgicalMesh.box(chip,Vector3(cos(a)*.065,.017,sin(a)*.065),Vector3(.024,.004,.025),SurgicalMesh.material(2))
		mark.rotation.y=-a
	SurgicalMesh.cylinder(chip,Vector3(0,.018,0),.035,.003,SurgicalMesh.material(7),12)

