extends AnimatableBody3D

var is_open := false
var motion: Tween
var closed_angle: float
var closed_position: Vector3
var sound: AudioStreamPlayer3D

func _ready() -> void:
	closed_angle = rotation.y
	closed_position = position
	sound = AudioStreamPlayer3D.new()
	add_child(sound)
	sound.position.y = 1.0
	sound.volume_db = -6
	sound.max_distance = 10

func toggle(player_position: Vector3) -> void:
	var doorway: Vector3 = get_parent().global_position
	var offset := player_position - doorway
	offset.y = 0
	if is_open and Vector2(offset.x, offset.z).length() < 0.8:
		return
	is_open = not is_open
	sound.stream = preload("res://audio/door.wav") if is_open else preload("res://audio/latch.wav")
	sound.play()
	if motion:
		motion.kill()
	var angle := closed_angle + deg_to_rad(-100.0 if is_open else 0.0)
	motion = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	if has_meta("travel"):
		var travel: Vector3 = get_meta("travel")
		var destination := closed_position + travel if is_open else closed_position
		motion.tween_property(self, "position", destination, .85).set_trans(Tween.TRANS_SINE)
	else:
		motion.tween_property(self, "rotation:y", angle, 0.38).set_trans(Tween.TRANS_SINE)
