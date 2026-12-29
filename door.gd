extends AnimatableBody3D

var is_open := false
var motion: Tween

func toggle(doorway_position: Vector3, player_position: Vector3) -> void:
	if is_open and doorway_position.distance_to(Vector3(player_position.x, 0.0, player_position.z)) < 0.8:
		return
	is_open = not is_open
	if motion:
		motion.kill()
	motion = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	motion.tween_property(self, "rotation:y", deg_to_rad(-100.0 if is_open else 0.0), 0.38).set_trans(Tween.TRANS_SINE)
