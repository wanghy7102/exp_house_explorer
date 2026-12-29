extends AnimatableBody3D

var is_open := false
var motion: Tween
var closed_angle: float

func _ready() -> void:
	closed_angle = rotation.y

func toggle(player_position: Vector3) -> void:
	var doorway: Vector3 = get_parent().global_position
	var offset := player_position - doorway
	if is_open and Vector2(offset.x, offset.z).length() < 0.8:
		return
	is_open = not is_open
	if motion:
		motion.kill()
	var angle := closed_angle + deg_to_rad(-100.0 if is_open else 0.0)
	motion = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	motion.tween_property(self, "rotation:y", angle, 0.38).set_trans(Tween.TRANS_SINE)
