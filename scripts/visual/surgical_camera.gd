class_name SurgicalCamera
extends Camera3D

enum Pose { GENERAL, DEAL, ORGAN, REVEAL, RESULT, WORKSHOP }
var reduced_motion: bool = false
var pose: Pose = Pose.GENERAL
var _motion: Tween
var base_position := Vector3(0,3.3,4.45)
var base_target := Vector3(0,1.36,-.20)
var _target: Vector3 = base_target

func _ready() -> void:
	fov=49
	near=.05
	far=30
	position=base_position
	look_at(base_target)

func set_reduced(value: bool) -> void:
	reduced_motion=value
	reset()

func reset() -> void:
	if _motion != null and _motion.is_valid():
		_motion.kill()
	pose=Pose.GENERAL
	position=base_position
	_target=base_target
	look_at(_target)

func cue(next: Pose) -> void:
	if reduced_motion:
		reset()
		return
	if _motion != null and _motion.is_valid():
		_motion.kill()
	pose=next
	var offset := Vector3.ZERO
	var focus := Vector3.ZERO
	match next:
		Pose.DEAL: offset=Vector3(0,-.025,-.09)
		Pose.ORGAN: offset=Vector3(.09,-.04,-.05); focus=Vector3(.07,-.02,.02)
		Pose.REVEAL: offset=Vector3(0,.03,-.08); focus=Vector3(0,.06,-.04)
		Pose.RESULT: offset=Vector3(0,.015,.045)
		Pose.WORKSHOP: offset=Vector3(-.10,-.02,0); focus=Vector3(-.08,-.03,0)
	_motion=create_tween().set_parallel(true)
	_motion.tween_property(self,"position",base_position+offset,.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_motion.tween_property(self,"_target",base_target+focus,.22)
	_motion.chain().tween_interval(.18)
	_motion.chain().tween_property(self,"position",base_position,.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_motion.parallel().tween_property(self,"_target",base_target,.32)
	_motion.chain().tween_callback(func() -> void: pose=Pose.GENERAL)

func _process(_delta: float) -> void:
	look_at(_target)

