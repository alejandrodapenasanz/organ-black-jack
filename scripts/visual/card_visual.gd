class_name CardVisual
extends Node3D

var card_id: int = -1
var face_down: bool = false
var _motion: Tween
var _initialized: bool = false
var resting_position: Vector3
var _layout_motion: Tween

func set_card(value: PlayingCard, hidden: bool) -> void:
	if not _initialized:
		_initialized=true
		card_id=value.id()
		var edge:=SurgicalMesh.box(self,Vector3.ZERO,Vector3(.43,.014,.62),SurgicalMesh.material(2))
		edge.name="PaperEdges"
		for back: bool in [false,true]:
			var mat:=StandardMaterial3D.new()
			mat.albedo_texture=load("res://assets/cards/card_%02d.png" % (52 if back else card_id))
			mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
			mat.roughness=1.0
			var plane:=PlaneMesh.new()
			plane.size=Vector2(.43,.62)
			var side:=SurgicalMesh.mesh(self,plane,Vector3(0,-.009 if back else .009,0),mat,"Back" if back else "Face")
			if back: side.rotation.x=PI
		face_down=hidden
		rotation.z=PI if hidden else 0.0
	elif face_down != hidden:
		face_down=hidden
		_stop()
		_motion=create_tween()
		_motion.tween_property(self,"position:y",resting_position.y+.24,.10)
		_motion.tween_property(self,"rotation:z",PI if hidden else 0.0,.18).set_trans(Tween.TRANS_SINE)
		_motion.tween_property(self,"position:y",resting_position.y,.10)

func arrive(target: Vector3, angle: float, animate: bool) -> void:
	_stop()
	resting_position=target
	rotation.y=angle
	if not animate:
		position=target
		return
	position=Vector3(.55,1.15,-.74)
	_motion=create_tween()
	_motion.tween_property(self,"position",target,.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func arrange(target: Vector3, extent: float) -> void:
	scale=Vector3.ONE*extent
	if resting_position.is_equal_approx(target):return
	resting_position=target
	_stop()
	if _layout_motion!=null and _layout_motion.is_valid():_layout_motion.kill()
	_layout_motion=create_tween()
	_layout_motion.tween_property(self,"position",target,.15).set_trans(Tween.TRANS_SINE)

func fade(amount: float) -> void:
	for surface: Node in get_children():
		if surface is MeshInstance3D:surface.transparency=amount

func _stop() -> void:
	if _motion != null and _motion.is_valid(): _motion.kill()

func retire() -> void:
	_stop()
	if _layout_motion!=null and _layout_motion.is_valid():_layout_motion.kill()

