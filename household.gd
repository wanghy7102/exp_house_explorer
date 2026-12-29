extends Node3D

const CLICK := preload("res://audio/switch.wav")
const WATER := preload("res://audio/water.wav")
const MODES := ["Off", "Heat", "Cool", "Fan"]
const SUPPLIES := ["Kitchen", "Laundry", "Downstairs", "Upstairs", "Garage", "Outdoor", "HVAC", "Water heater"]
var power := {}
var water_on := true
var heater_on := true
var temperature := 21.0
var mode := 0
var devices: Array[Node] = []
var garage: AnimatableBody3D
var climate_time := 0.0
var motors: Array[Node3D] = []

func _ready() -> void:
	for circuit in SUPPLIES:
		power[circuit] = true
	for node in find_children("*", "Node3D", true, false):
		if node.has_meta("device"):
			devices.append(node)
		if node is AnimatableBody3D and node.get_parent().name == "Garage door":
			garage = node
	refresh()

func powered(node: Node) -> bool:
	return power.get(node.get_meta("circuit", ""), true)

func running(node: Node) -> bool:
	if not powered(node) or (node.get_meta("wet", false) and not water_on):
		return false
	return node.get_meta("enabled", false)

func action(target: Node) -> String:
	if target is AnimatableBody3D:
		if target == garage and not power.Garage:
			return "Garage motor  ·  No power"
		return ("Close " if target.is_open else "Open ") + str(target.get_parent().name)
	if not target is StaticBody3D:
		return ""
	var node := target.get_parent()
	if not node.has_meta("device"):
		return ""
	var title: String = node.get_meta("title")
	var kind: String = node.get_meta("device")
	if kind == "breaker":
		return title + ("  ·  On" if power[title] else "  ·  Off")
	if not powered(node):
		return title + "  ·  No power"
	if node.get_meta("wet", false) and not water_on:
		return title + "  ·  Water shut off"
	match kind:
		"valve": return "Water main  ·  " + ("Open" if water_on else "Closed")
		"heater": return "Water heater  ·  " + ("On" if heater_on else "Off")
		"tap":
			var water := "Warm" if heater_on and power["Water heater"] else "Cold"
			return title + "  ·  " + (water if running(node) else "Off")
		"thermostat": return "Thermostat  ·  %s  ·  %.1f °C" % [MODES[mode], temperature]
		"garage": return "Close garage" if garage.is_open else "Open garage"
		"vent": return "Condenser  ·  " + MODES[mode]
		"outlet": return title + "  ·  Powered"
		"flush": return "Flush toilet"
		"appliance":
			if node.get_meta("wet", false) and running(node):
				return title + ("  ·  Warm wash" if heater_on and power["Water heater"] else "  ·  Cold wash")
		"storage": return ("Close " if running(node) else "Open ") + title
	return title + ("  ·  On" if running(node) else "  ·  Off")

func use(target: Node, visitor: Vector3) -> void:
	if target is AnimatableBody3D:
		if target != garage or power.Garage:
			target.toggle(visitor)
		return
	if action(target).is_empty():
		return
	var node := target.get_parent() as Node3D
	var kind: String = node.get_meta("device")
	var title: String = node.get_meta("title")
	if not powered(node) or (node.get_meta("wet", false) and not water_on):
		return
	match kind:
		"breaker": power[title] = not power[title]
		"valve": water_on = not water_on
		"heater": heater_on = not heater_on
		"thermostat": mode = (mode + 1) % MODES.size()
		"garage": garage.toggle(visitor)
		"outlet", "vent": return
		"flush":
			if running(node):
				return
			node.set_meta("enabled", true)
			get_tree().create_timer(1.7).timeout.connect(func():
				node.set_meta("enabled", false)
				refresh())
		"storage":
			if node.has_meta("moving"):
				return
			node.set_meta("enabled", not running(node))
			var slide := node.create_tween()
			node.set_meta("moving", true)
			var travel: Vector3 = node.get_meta("slide")
			slide.tween_property(node, "position", node.position + (travel if running(node) else -travel), .28)
			slide.finished.connect(func(): node.remove_meta("moving"))
		_: node.set_meta("enabled", not running(node))
	var sound := AudioStreamPlayer3D.new()
	node.add_child(sound)
	sound.stream = CLICK
	sound.volume_db = -9
	sound.finished.connect(sound.queue_free)
	sound.play()
	refresh()

func refresh() -> void:
	motors.clear()
	for node in devices:
		var active := running(node)
		match node.get_meta("device"):
			"breaker": active = power[node.get_meta("title")]
			"valve": active = water_on
			"heater": active = heater_on and powered(node) and water_on
			"thermostat", "vent": active = mode != 0 and power.HVAC
			"outlet": active = powered(node)
			"light": get_node(node.get_meta("lamp")).visible = active
			"tap", "flush":
				var flow := node.get_node_or_null("Flow") as AudioStreamPlayer3D
				if active and not flow:
					flow = AudioStreamPlayer3D.new()
					flow.name = "Flow"
					flow.stream = WATER
					flow.max_distance = 7
					flow.volume_db = -12
					node.add_child(flow)
				if flow and flow.playing != active:
					flow.playing = active
		if active and node.has_node("Drum"):
			motors.append(node.get_node("Drum"))
		if active and node.has_node("Active/Fan"):
			motors.append(node.get_node("Active/Fan"))
		var indicator := node.get_node_or_null("Active") as Node3D
		if indicator:
			indicator.visible = active

func _process(delta: float) -> void:
	for motor in motors:
		if motor.name == "Drum":
			motor.rotate_z(delta * 3.0)
		else:
			motor.rotate_y(delta * 8.0)
	climate_time += delta
	if climate_time < 1:
		return
	var target := 21.0
	if power.HVAC:
		if mode == 1:
			target = 24.0
		elif mode == 2:
			target = 18.0
	temperature = move_toward(temperature, target, climate_time * .12)
	climate_time = 0
