extends Node3D

const PLAYER = preload("res://player.gd")
const DOOR = preload("res://door.gd")
const CREAM := Color("#e8dfcc")
const TRIM := Color("#f8ebd4")
const CEDAR := Color("#a86641")
const OAK := Color("#ba855b")
const INK := Color("#292e30")
const MOSS := Color("#566e51")
const SAGE := Color("#899a80")
const RUST := Color("#aa5e49")
const GOLD := Color("#d8ab59")
const BLUE := Color("#527b87")
var section: Node3D
var materials: Dictionary = {}

func _ready() -> void:
	lighting()
	garden()
	shell()
	living_room()
	kitchen()
	bedroom()
	study()
	var player := CharacterBody3D.new()
	player.name = "Explorer"
	player.position = Vector3(0, 0.05, -9.2)
	player.rotation.y = PI
	player.set_script(PLAYER)
	add_child(player)

func group(label: String) -> void:
	section = Node3D.new()
	section.name = label
	add_child(section)

func box(label: String, center: Vector3, size: Vector3, color: Color, solid := true, parent: Node3D = null) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var piece := MeshInstance3D.new()
	piece.name = label
	piece.mesh = mesh
	piece.position = center
	piece.material_override = material(color)
	(parent if parent else section).add_child(piece)
	if solid:
		var shape := BoxShape3D.new()
		shape.size = size
		var collision := CollisionShape3D.new()
		collision.shape = shape
		if parent is AnimatableBody3D:
			collision.position = center
			parent.add_child(collision)
		else:
			var body := StaticBody3D.new()
			piece.add_child(body)
			body.add_child(collision)
	return piece

func sphere(label: String, center: Vector3, size: Vector3, color: Color) -> void:
	var piece := MeshInstance3D.new()
	piece.name = label
	piece.mesh = SphereMesh.new()
	piece.scale = size
	piece.position = center
	piece.material_override = material(color)
	section.add_child(piece)

func material(color: Color) -> StandardMaterial3D:
	if not materials.has(color):
		var surface := StandardMaterial3D.new()
		surface.albedo_color = color
		surface.roughness = 0.87
		materials[color] = surface
	return materials[color]

func lighting() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_SKY
	world.environment.sky = Sky.new()
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("#7bacc5")
	sky.sky_horizon_color = Color("#d4e5df")
	world.environment.sky.sky_material = sky
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("#f0e8dc")
	world.environment.ambient_light_energy = 0.58
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-36, -35, 0)
	sun.light_color = Color("#ffdfb5")
	sun.light_energy = 1.26
	sun.shadow_enabled = true
	add_child(sun)

func lamp(x: float, z: float) -> void:
	box("Pendant cord", Vector3(x, 2.83, z), Vector3(.035, .32, .035), INK, false)
	box("Pendant shade", Vector3(x, 2.65, z), Vector3(.47, .17, .47), TRIM, false)
	var light := OmniLight3D.new()
	light.position = Vector3(x, 2.48, z)
	light.light_color = Color("#ffe6be")
	light.light_energy = 0.72
	light.omni_range = 4.6
	section.add_child(light)

func garden() -> void:
	group("Garden")
	box("Lawn", Vector3(0, -.16, 0), Vector3(40, .32, 38), MOSS)
	box("Porch", Vector3(0, .015, -6.8), Vector3(5, .03, 1.75), CREAM)
	for i in range(8):
		box("Path stone", Vector3(0, .008, -7.95 - i * .62), Vector3(1.48, .016, .51), TRIM, false)
	for side in [-1, 1]:
		box("Side hedge", Vector3(side * 10, .55, -1), Vector3(.75, 1.1, 23), SAGE)
		for z in [-8.2, -1.5, 6.0]:
			var x: float = side * 8.7
			box("Trunk", Vector3(x, 1.15, z), Vector3(.23, 2.3, .23), CEDAR)
			sphere("Canopy", Vector3(x, 2.85, z), Vector3(2.4, 2.75, 2.4), MOSS)
			sphere("Canopy", Vector3(x + .5, 3.14, z + .28), Vector3(1.7, 1.9, 1.7), SAGE)
	box("Rear hedge", Vector3(0, .55, 10.3), Vector3(20, 1.1, .8), SAGE)
	box("Front picket rail", Vector3(0, .47, -12.4), Vector3(20, .15, .13), CEDAR)
	box("Front fence boundary", Vector3(0, .5, -12.48), Vector3(20, 1, .12), CEDAR).hide()
	for i in range(-16, 17):
		box("Picket", Vector3(i * .6, .5, -12.4), Vector3(.46, 1, .09), CEDAR, false)
	plant(-1.8, 0, -6.9)
	plant(1.8, 0, -6.9)

func shell() -> void:
	group("Architecture")
	box("Slab", Vector3(0, -.09, 0), Vector3(14.2, .18, 12.2), OAK)
	for i in range(35):
		box("Floorboard", Vector3(-6.8 + i * .4, .004, 0), Vector3(.397, .008, 12), OAK.lerp(CEDAR, (i % 5) * .12), false)

	wall_run(0, 6, 0, 14, [])
	wall_run(-7, 0, 90, 12, [-3.0, 3.0])
	wall_run(7, 0, 90, 12, [-3.0, 3.0])
	wall_run(0, -6, 0, 14, [-4.3, 0.0, 4.3], true)
	door(0, -6, 0, 1.55, 2.4, MOSS)

	for side in [-1, 1]:
		var x: float = side * 1.45
		var frame := wall_frame(x, 0, 90)
		span(frame, -6, -3.67, 0, 3)
		span(frame, -3.67, -2.33, 2.25, 3)
		span(frame, -2.33, 2.33, 0, 3)
		span(frame, 2.33, 3.67, 2.25, 3)
		span(frame, 3.67, 6, 0, 3)
		door(x, -3, side * 90, 1.34, 2.25, CEDAR)
		door(x, 3, side * 90, 1.34, 2.25, CEDAR)
		box("Room divider", Vector3(side * 4.22, 1.5, 0), Vector3(5.56, 3, .18), CREAM)
		var names := ["Living room", "Bedroom"] if side < 0 else ["Kitchen", "Study"]
		sign_label(names[0], Vector3(x - side * .116, 2.53, -3), -side * 90, .006, INK)
		sign_label(names[1], Vector3(x - side * .116, 2.53, 3), -side * 90, .006, INK)

	box("Ceiling", Vector3(0, 3.08, 0), Vector3(14.5, .16, 12.5), TRIM)
	box("Roof", Vector3(0, 3.24, 0), Vector3(14.9, .20, 12.85), INK)
	box("Roof cap", Vector3(0, 3.39, 0), Vector3(14.4, .1, 12.3), INK)
	box("Porch canopy", Vector3(0, 2.87, -6.75), Vector3(5.1, .18, 1.85), INK)
	for x in [-2.35, 2.35]:
		box("Porch post", Vector3(x, 1.4, -7.55), Vector3(.16, 2.8, .16), TRIM)
	sign_label("HOUSE EXPLORER", Vector3(0, 2.63, -6.115), 180, .007, INK)
	rug(0, 0, 1.65, 8.2, BLUE)
	plant(-.91, 0, 5.4)
	art(0, 5.88, 180, 1.05, GOLD)
	lamp(0, -3.8)
	lamp(0, 3.8)

func wall_frame(x: float, z: float, yaw: float) -> Node3D:
	var frame := Node3D.new()
	frame.position = Vector3(x, 0, z)
	frame.rotation_degrees.y = yaw
	section.add_child(frame)
	return frame

func span(frame: Node3D, left: float, right: float, bottom: float, top: float) -> void:
	var x := (left + right) / 2.0
	box("Plaster", Vector3(x, (top + bottom) / 2, 0), Vector3(right - left, top - bottom, .2), CREAM, true, frame)
	if bottom == 0:
		box("Baseboard", Vector3(x, .072, 0), Vector3(right - left, .144, .235), TRIM, false, frame)

func wall_run(x: float, z: float, yaw: float, length: float, openings: Array, front := false) -> void:
	var frame := wall_frame(x, z, yaw)
	var start := -length / 2.0
	for offset: float in openings:
		var entrance := front and offset == 0
		var width := 1.55 if entrance else 2.1
		var left := offset - width / 2
		span(frame, start, left, 0, 3)
		span(frame, left, left + width, 2.4 if entrance else 2.45, 3)
		if not entrance:
			span(frame, left, left + width, 0, 1.05)
			window_frame(frame, offset)
		start = left + width
	span(frame, start, length / 2, 0, 3)

func window_frame(frame: Node3D, x: float) -> void:
	box("Sill", Vector3(x, 1.06, 0), Vector3(2.25, .105, .35), TRIM, false, frame)
	box("Window head", Vector3(x, 2.45, 0), Vector3(2.22, .08, .24), TRIM, false, frame)
	for offset in [-1.04, 0.0, 1.04]:
		box("Mullion", Vector3(x + offset, 1.75, 0), Vector3(.07, 1.4, .2), TRIM, false, frame)
	box("Window rail", Vector3(x, 1.75, 0), Vector3(2.1, .07, .2), TRIM, false, frame)
	box("Window pane", Vector3(x, 1.75, 0), Vector3(2.1, 1.4, .035), TRIM, true, frame).hide()

func door(x: float, z: float, yaw: float, width: float, height: float, color: Color) -> void:
	var frame := wall_frame(x, z, yaw)
	for side in [-1, 1]:
		box("Casing", Vector3(side * width / 2, height / 2, 0), Vector3(.11, height, .27), TRIM, false, frame)
	box("Header", Vector3(0, height, 0), Vector3(width + .11, .1, .27), TRIM, false, frame)
	var leaf := AnimatableBody3D.new()
	leaf.position.x = -width / 2 + .05
	leaf.set_script(DOOR)
	frame.add_child(leaf)
	leaf.set_meta("doorway", frame.global_position)
	var leaf_width := width - .1
	box("Door leaf", Vector3(leaf_width / 2, height / 2, 0), Vector3(leaf_width, height - .09, .07), color, true, leaf)
	for side in [-1, 1]:
		box("Recessed panel", Vector3(leaf_width / 2, height * .62, side * .038), Vector3(leaf_width * .76, height * .59, .014), color.lightened(.13), false, leaf)
		box("Brass lever", Vector3(leaf_width - .16, 1.05, side * .069), Vector3(.16, .05, .065), GOLD, false, leaf)

func sign_label(caption: String, at: Vector3, yaw: float, pixel_size: float, color: Color) -> void:
	var label := Label3D.new()
	label.text = caption
	label.position = at
	label.rotation_degrees.y = yaw
	label.font_size = 27
	label.pixel_size = pixel_size
	label.outline_size = 0
	label.modulate = color
	section.add_child(label)

func rug(x: float, z: float, width: float, length: float, color: Color) -> void:
	box("Woven rug", Vector3(x, .015, z), Vector3(width, .021, length), color, false)
	for side in [-1, 1]:
		box("Rug border", Vector3(x + side * (width / 2 - .1), .028, z), Vector3(.035, .004, length - .08), TRIM, false)
		for i in range(3):
			box("Rug stripe", Vector3(x, .028, z + side * (length / 2 - .13 - i * .09)), Vector3(width - .14, .004, .034), TRIM, false)

func plant(x: float, y: float, z: float) -> void:
	box("Terracotta pot", Vector3(x, y + .19, z), Vector3(.35, .38, .35), RUST)
	box("Soil", Vector3(x, y + .385, z), Vector3(.28, .03, .28), INK, false)
	for i in range(5):
		var direction := i * TAU / 5
		sphere("Leaf", Vector3(x + cos(direction) * .13, y + .52 + i * .035, z + sin(direction) * .13), Vector3(.21, .39, .18), MOSS.lerp(SAGE, i * .2))

func art(x: float, z: float, yaw: float, width: float, accent: Color) -> void:
	var frame := wall_frame(x, z, yaw)
	box("Picture frame", Vector3(0, 1.78, 0), Vector3(width, .73, .055), CEDAR, false, frame)
	box("Print", Vector3(0, 1.78, .034), Vector3(width - .1, .63, .018), TRIM, false, frame)
	box("Color block", Vector3(-width * .15, 1.78, .048), Vector3(width * .3, .34, .017), accent, false, frame)
	box("Color block", Vector3(width * .15, 1.7, .049), Vector3(width * .14, .22, .017), BLUE, false, frame)

func table(x: float, z: float, width: float, depth: float, height: float, color: Color) -> void:
	box("Tabletop", Vector3(x, height, z), Vector3(width, .1, depth), color)
	for a in [-1, 1]:
		for b in [-1, 1]:
			box("Table leg", Vector3(x + a * (width / 2 - .09), height / 2, z + b * (depth / 2 - .09)), Vector3(.085, height, .085), CEDAR)

func books(x: float, y: float, z: float, count: int) -> void:
	var colors := [RUST, BLUE, GOLD, MOSS, TRIM]
	for i in range(count):
		var height := .21 + (i % 4) * .035
		box("Book", Vector3(x + i * .104, y + height / 2, z), Vector3(.092, height, .24), colors[i % colors.size()], false)

func bookcase(x: float, z: float, width: float, count: int) -> void:
	box("Bookcase backing", Vector3(x, 1.08, z + .16), Vector3(width, 2.04, .09), CEDAR)
	for side in [-1, 1]:
		box("Bookcase side", Vector3(x + side * width / 2, 1.08, z), Vector3(.09, 2.04, .38), OAK)
	for i in range(5):
		var y := .13 + i * .48
		box("Shelf", Vector3(x, y, z), Vector3(width, .075, .38), OAK)
		if i < 4:
			books(x - width / 2 + .18, y + .04, z, count - i % 3)

func living_room() -> void:
	group("Living room")
	rug(-4.45, -2.8, 3.45, 3.7, RUST)
	box("Sofa base", Vector3(-4.7, .28, -5.0), Vector3(2.65, .52, .95), MOSS)
	box("Sofa back", Vector3(-4.7, .71, -5.36), Vector3(2.65, .65, .23), MOSS)
	for i in range(3):
		box("Sofa cushion", Vector3(-5.43 + i * .73, .55, -4.93), Vector3(.7, .14, .63), SAGE, false)
	for x in [-5.91, -3.49]:
		box("Sofa arm", Vector3(x, .63, -4.97), Vector3(.23, .35, .91), MOSS)
	box("Throw pillow", Vector3(-5.53, .75, -5.15), Vector3(.38, .36, .18), GOLD, false).rotation.z = -.23
	box("Throw pillow", Vector3(-3.91, .76, -5.15), Vector3(.38, .36, .18), RUST, false).rotation.z = .18
	table(-4.65, -3.26, 1.32, .66, .43, OAK)
	box("Magazine", Vector3(-4.8, .495, -3.19), Vector3(.28, .025, .21), TRIM, false)
	bookcase(-4.8, -.37, 2.25, 17)
	plant(-6.39, 0, -1.17)
	lamp(-4.25, -2.75)

func kitchen() -> void:
	group("Kitchen")
	for i in range(4):
		var x := 3.75 + i * .76
		box("Cabinet", Vector3(x, .45, -.55), Vector3(.73, .9, .77), SAGE)
		box("Cabinet front", Vector3(x, .49, -.95), Vector3(.63, .65, .046), MOSS, false)
		box("Cabinet pull", Vector3(x, .69, -1), Vector3(.22, .035, .05), GOLD, false)
	box("Stone worktop", Vector3(4.89, .94, -.55), Vector3(3.08, .08, .85), TRIM)
	box("Sink", Vector3(4.55, .991, -.53), Vector3(.51, .021, .49), BLUE, false)
	box("Faucet", Vector3(4.55, 1.12, -.26), Vector3(.05, .29, .05), INK, false)
	box("Hob", Vector3(6.02, .991, -.54), Vector3(.62, .022, .54), INK, false)
	for a in [-1, 1]:
		for b in [-1, 1]:
			sphere("Burner", Vector3(6.02 + a * .15, 1.005, -.54 + b * .13), Vector3(.18, .019, .18), CREAM)
	box("Fridge", Vector3(6.42, .96, -4.65), Vector3(.86, 1.91, .86), TRIM)
	box("Fridge handle", Vector3(5.96, 1.12, -4.44), Vector3(.09, .38, .07), GOLD, false)
	rug(4.63, -3.57, 2.75, 2.6, GOLD)
	table(4.57, -3.57, 1.5, .87, .79, OAK)
	for z in [-4.41, -2.73]:
		table(4.57, z, .48, .46, .48, CEDAR)
	sphere("Fruit bowl", Vector3(4.57, .87, -3.57), Vector3(.38, .11, .32), BLUE)
	for i in range(3):
		sphere("Fruit", Vector3(4.48 + i * .09, .94, -3.57), Vector3(.106, .113, .11), RUST.lerp(GOLD, i * .4))
	lamp(4.45, -3.0)

func bedroom() -> void:
	group("Bedroom")
	rug(-4.45, 4.04, 3.45, 2.88, BLUE)
	box("Bed frame", Vector3(-4.62, .26, 4.27), Vector3(2.0, .42, 2.43), CEDAR)
	box("Headboard", Vector3(-4.62, .69, 5.48), Vector3(2.14, 1.22, .16), CEDAR)
	box("Mattress", Vector3(-4.62, .51, 4.25), Vector3(1.98, .24, 2.34), TRIM)
	box("Duvet", Vector3(-4.62, .65, 3.98), Vector3(2.02, .17, 1.72), BLUE)
	box("Folded blanket", Vector3(-4.62, .75, 3.47), Vector3(2.05, .06, .62), GOLD, false)
	for x in [-5.1, -4.14]:
		box("Pillow", Vector3(x, .71, 5.06), Vector3(.74, .17, .49), CREAM, false)
	table(-6.12, 4.95, .58, .6, .58, OAK)
	box("Night lamp base", Vector3(-6.12, .75, 4.95), Vector3(.09, .3, .09), GOLD, false)
	sphere("Night lamp shade", Vector3(-6.12, .96, 4.95), Vector3(.32, .27, .32), TRIM)
	box("Wardrobe", Vector3(-5.85, .99, .63), Vector3(1.73, 1.98, .82), OAK)
	for x in [-6.27, -5.42]:
		box("Wardrobe panel", Vector3(x, 1.03, 1.06), Vector3(.78, 1.79, .055), CEDAR, false)
		box("Wardrobe handle", Vector3(x + (.24 if x < -6 else -.24), 1.05, 1.11), Vector3(.054, .22, .064), GOLD, false)
	art(-4.62, 5.88, 180, 1.55, RUST)
	lamp(-4.22, 2.75)

func study() -> void:
	group("Study")
	rug(4.47, 3.55, 3.4, 3.22, MOSS)
	bookcase(4.86, 5.68, 3.32, 25)
	table(5.2, 2.75, 1.79, .76, .78, OAK)
	table(5.15, 3.55, .49, .46, .46, CEDAR)
	box("Chair back", Vector3(5.15, .72, 3.75), Vector3(.48, .55, .075), CEDAR)
	box("Notebook", Vector3(5.02, .844, 2.76), Vector3(.34, .026, .26), TRIM, false)
	box("Pencil", Vector3(5.06, .865, 2.77), Vector3(.18, .016, .017), RUST, false).rotation.y = .4
	box("Desk lamp stem", Vector3(5.83, 1.04, 2.58), Vector3(.046, .43, .046), INK, false)
	sphere("Desk lamp shade", Vector3(5.83, 1.26, 2.63), Vector3(.33, .21, .33), GOLD)
	plant(6.4, 0, 1.25)
	art(4.34, .112, 0, 1.6, SAGE)
	lamp(4.35, 3.14)
