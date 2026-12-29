extends CharacterBody3D

const ROOMS := ["Living room", "Kitchen", "Bedroom", "Guest bedroom", "Study"]
const UPPER_FLOOR_HEIGHT := 3.15
var camera: Camera3D
var ray: RayCast3D
var overlay: Control
var location: Label
var progress: Label
var prompt: Label
var crosshair: Label
var visited: Dictionary = {}

func _ready() -> void:
	floor_snap_length = .24
	safe_margin = .004
	var capsule := CapsuleShape3D.new()
	capsule.radius = .27
	capsule.height = 1.72
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = .86
	add_child(collision)

	camera = Camera3D.new()
	camera.position.y = 1.55
	camera.fov = 73
	camera.current = true
	add_child(camera)
	ray = RayCast3D.new()
	ray.target_position = Vector3(0, 0, -2.65)
	ray.add_exception(self)
	camera.add_child(ray)
	build_ui()
	set_capture(false)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE:
			set_capture(false)
		elif event.physical_keycode == KEY_ENTER and overlay.visible:
			set_capture(true)
		elif event.physical_keycode == KEY_E and not overlay.visible:
			ray.force_raycast_update()
			var target := ray.get_collider()
			if target and target.has_method("toggle"):
				target.toggle(global_position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and overlay.visible:
		set_capture(true)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotation.y -= event.relative.x * .0026
		camera.rotation.x = clampf(camera.rotation.x - event.relative.y * .0026, -1.44, 1.44)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(overlay):
		set_capture(false)

func _physics_process(delta: float) -> void:
	var direction := Vector2.ZERO
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		direction.x = float(key(KEY_D, KEY_RIGHT)) - float(key(KEY_A, KEY_LEFT))
		direction.y = float(key(KEY_S, KEY_DOWN)) - float(key(KEY_W, KEY_UP))
	var speed := 4.85 if Input.is_physical_key_pressed(KEY_SHIFT) else 3.05
	var walk := transform.basis * Vector3(direction.x, 0, direction.y).limit_length(1) * speed
	velocity.x = walk.x
	velocity.z = walk.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - 18.0 * delta
	move_and_slide()

	if overlay.visible:
		return
	var area := room_at(global_position)
	if ROOMS.has(area):
		visited[area] = true
	location.text = area
	progress.text = "House explored" if visited.size() == ROOMS.size() else "%d / %d rooms explored" % [visited.size(), ROOMS.size()]
	var target := ray.get_collider()
	prompt.get_parent().visible = target != null and target.has_method("toggle")
	if prompt.get_parent().visible:
		prompt.text = "E    Close door" if target.is_open else "E    Open door"

func room_at(point: Vector3) -> String:
	if absf(point.x) > 7 or absf(point.z) > 6:
		return "Back yard" if point.z > 6 else "Garden"
	if point.y >= UPPER_FLOOR_HEIGHT - .05:
		if absf(point.x) < 1.54:
			return "Upstairs landing"
		if point.x < 0:
			return "Guest bedroom"
		return "Study" if point.z < .65 else "Stair hall"
	if absf(point.x) < 1.54:
		return "Hallway"
	if point.x > 0 and point.z > 0:
		return "Stair hall"
	if point.x < 0 and point.z > 0:
		return "Bedroom"
	return "Kitchen" if point.x > 0 else "Living room"

func key(primary: int, alternate: int) -> bool:
	return Input.is_physical_key_pressed(primary) or Input.is_physical_key_pressed(alternate)

func set_capture(captured: bool) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE
	overlay.visible = not captured
	crosshair.visible = captured
	if not captured:
		prompt.get_parent().hide()

func build_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var status := panel(root, Vector2(230, 76), Vector2(22, 22), Vector2.ZERO)
	location = label(status, "Garden", Vector2(15, 8), 22, Color("#fff1d7"))
	progress = label(status, "0 / %d rooms explored" % ROOMS.size(), Vector2(15, 39), 15, Color("#c8dfd5"))
	var help := panel(root, Vector2(104, 35), Vector2(-126, -57), Vector2.ONE)
	label(help, "Esc  Pause", Vector2(12, 6), 15, Color("#c8dfd5"))
	var interaction := panel(root, Vector2(156, 38), Vector2(-78, 24), Vector2(.5, .5))
	prompt = label(interaction, "", Vector2(13, 6), 17, Color("#fff1d7"))
	crosshair = label(root, "·", Vector2(-5, -18), 29, Color.WHITE)
	crosshair.anchor_left = .5
	crosshair.anchor_top = .5
	crosshair.anchor_right = .5
	crosshair.anchor_bottom = .5
	crosshair.position = root.size * .5 + Vector2(-5, -18)

	overlay = panel(root, Vector2(492, 243), Vector2(-246, -121.5), Vector2(.5, .5))
	label(overlay, "House Explorer", Vector2(26, 20), 38, Color("#fff1d7"))
	label(overlay, "Explore both floors and discover five rooms.", Vector2(27, 77), 19, Color.WHITE)
	label(overlay, "WASD or arrows to walk  ·  Mouse to look  ·  E for doors", Vector2(27, 118), 16, Color("#c8dfd5"))
	label(overlay, "Shift to move faster  ·  Esc to pause", Vector2(27, 145), 16, Color("#c8dfd5"))
	label(overlay, "Click or press Enter to explore", Vector2(27, 191), 20, Color("#f3c77c"))

func panel(parent: Control, dimensions: Vector2, offset: Vector2, anchor: Vector2) -> Panel:
	var widget := Panel.new()
	widget.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(widget)
	widget.anchor_left = anchor.x
	widget.anchor_top = anchor.y
	widget.anchor_right = anchor.x
	widget.anchor_bottom = anchor.y
	widget.offset_left = offset.x
	widget.offset_top = offset.y
	widget.offset_right = offset.x + dimensions.x
	widget.offset_bottom = offset.y + dimensions.y
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#172925ef")
	style.set_corner_radius_all(10)
	widget.add_theme_stylebox_override("panel", style)
	return widget

func label(parent: Control, caption: String, offset: Vector2, font_size: int, color: Color) -> Label:
	var widget := Label.new()
	widget.text = caption
	widget.position = offset
	widget.mouse_filter = Control.MOUSE_FILTER_IGNORE
	widget.add_theme_font_size_override("font_size", font_size)
	widget.add_theme_color_override("font_color", color)
	parent.add_child(widget)
	return widget
