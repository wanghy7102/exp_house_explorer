extends CharacterBody3D

const ROOMS := ["Living room", "Kitchen", "Dining", "Guest bedroom", "Primary suite",
	"Bedroom 2", "Bedroom 3", "Family lounge"]
const FOOT := 0.3048
const UPPER_FLOOR_HEIGHT := 11 * FOOT
var camera: Camera3D
var ray: RayCast3D
var overlay: Control
var location: Label
var progress: Label
var prompt: Label
var crosshair: Label
var visited: Dictionary = {}
@onready var home = get_parent()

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
			if target:
				home.use(target, global_position)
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
	var action: String = home.action(target) if target else ""
	prompt.get_parent().visible = not action.is_empty()
	var read_only := "No power" in action or "Water shut off" in action or "Powered" in action or action.begins_with("Condenser")
	prompt.text = action if read_only else "E    " + action

func room_at(point: Vector3) -> String:
	# Plan coordinates are in feet from the back left corner.
	var x := point.x / FOOT + 25
	var z := point.z / FOOT + 25
	if point.y >= UPPER_FLOOR_HEIGHT - .05:
		if z < 10:
			return "Balcony"
		if z < 24:
			if x > 39:
				return "Primary bath"
			if x > 30 and z < 20.5:
				return "Walk-in closet"
			return "Primary suite"
		if z < 32 and x < 24:
			return "Family lounge"
		if z > 32 and x < 24:
			return "Ensuite 2" if z < 39 and x < 18 else "Bedroom 2"
		if z > 32 and x > 38:
			return "Ensuite 3" if z < 39 and x > 42 else "Bedroom 3"
		return "Reading nook" if z > 43 else "Upper hall"
	if point.y > .1:
		return "Staircase"
	if z < 0:
		return "Covered patio" if z > -12 and 15 < x and x < 35 else "Backyard"
	if x < 0 or x > 50 or z > 50:
		return "Front yard"
	if z < 18:
		if x < 16:
			return "Kitchen"
		return "Dining" if x < 32 else "Living room"
	if x < 24:
		if z > 26:
			return "Garage"
		if x < 10:
			return "Laundry"
		return "Mudroom" if x < 18 else "Pantry"
	if x > 36 and z > 34:
		return "Guest bedroom"
	if x > 40 and z > 26:
		return "Shared bath"
	if x > 36 and x < 40 and z > 20 and z < 26:
		return "Mechanical closet"
	return "Foyer" if z > 34 else "Hallway"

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
	var interaction := panel(root, Vector2(348, 38), Vector2(-174, 24), Vector2(.5, .5))
	prompt = label(interaction, "", Vector2(13, 6), 17, Color("#fff1d7"))
	crosshair = label(root, "·", Vector2(-5, -18), 29, Color.WHITE)
	crosshair.anchor_left = .5
	crosshair.anchor_top = .5
	crosshair.anchor_right = .5
	crosshair.anchor_bottom = .5
	crosshair.position = root.size * .5 + Vector2(-5, -18)

	overlay = panel(root, Vector2(492, 243), Vector2(-246, -121.5), Vector2(.5, .5))
	label(overlay, "House Explorer", Vector2(26, 20), 38, Color("#fff1d7"))
	label(overlay, "Explore both floors and discover eight rooms.", Vector2(27, 77), 19, Color.WHITE)
	label(overlay, "WASD or arrows to walk  ·  Mouse to look  ·  E to interact", Vector2(27, 118), 16, Color("#c8dfd5"))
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
