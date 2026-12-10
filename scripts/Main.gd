extends Node3D

var units: Array[Unit] = []
var log_label: RichTextLabel
var camera: Camera3D

func _ready():
	_setup_environment()
	_setup_camera()
	_setup_units()
	_setup_ui()
	_add_log("3D slice stable. Fight active.")

func _setup_environment():
	var light = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45, 30, 0)
	light.light_energy = 1.4
	light.shadow_enabled = true
	add_child(light)
	var ambient = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.4, 0.45, 0.5)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.6, 0.65)
	env.ambient_light_energy = 0.8
	ambient.environment = env
	add_child(ambient)
	var ground = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(120, 120)
	ground.mesh = plane
	var gmat = StandardMaterial3D.new()
	gmat.albedo_color = Color(0.25, 0.35, 0.15)
	ground.material_override = gmat
	add_child(ground)
	var water = MeshInstance3D.new()
	var wmesh = PlaneMesh.new()
	wmesh.size = Vector2(50, 30)
	water.mesh = wmesh
	var wmat = StandardMaterial3D.new()
	wmat.albedo_color = Color(0.15, 0.45, 0.7, 0.8)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.material_override = wmat
	water.position = Vector3(20, 0.1, 25)
	add_child(water)
	var building = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(6, 4, 7)
	building.mesh = box
	var bmat = StandardMaterial3D.new()
	bmat.albedo_color = Color(0.5, 0.4, 0.25)
	building.material_override = bmat
	building.position = Vector3(12, 2, -10)
	add_child(building)

func _setup_camera():
	camera = Camera3D.new()
	camera.position = Vector3(0, 35, 30)
	camera.rotation_degrees = Vector3(-42, 0, 0)
	camera.current = true
	add_child(camera)

func _setup_units():
	_create_unit("TL", Vector3(-12, 1, 0), "blue", "TL")
	_create_unit("ATL", Vector3(-9, 1, 3), "blue", "ATL")
	_create_unit("Medic", Vector3(-14, 1, 2), "blue", "medic")
	_create_unit("A1", Vector3(-8, 1, -3), "blue", "assaulter")
	_create_unit("A2", Vector3(-11, 1, -2), "blue", "assaulter")
	_create_unit("Rifle", Vector3(8, 1, -2), "red", "soldier")
	_create_unit("Gunner", Vector3(6, 1, 1), "red", "gunner")
	_create_unit("Rifle2", Vector3(10, 1, 2), "red", "soldier")

func _create_unit(n: String, pos: Vector3, team: String, role: String):
	var body = CharacterBody3D.new()
	body.set_script(load("res://scripts/Unit.gd"))
	body.unit_name = n
	body.team = team
	body.role = role
	body.position = pos
	var mesh_inst = MeshInstance3D.new()
	mesh_inst.name = "MeshInstance3D"
	var cap = CapsuleMesh.new()
	cap.radius = 0.7
	cap.height = 2.4
	mesh_inst.mesh = cap
	body.add_child(mesh_inst)
	var colshape = CollisionShape3D.new()
	var shape = CapsuleShape3D.new()
	shape.radius = 0.7
	shape.height = 2.4
	colshape.shape = shape
	body.add_child(colshape)
	add_child(body)
	units.append(body)

func _setup_ui():
	var canvas = CanvasLayer.new()
	add_child(canvas)
	log_label = RichTextLabel.new()
	log_label.position = Vector2(20, 520)
	log_label.size = Vector2(640, 180)
	log_label.bbcode_enabled = true
	log_label.scroll_following = true
	canvas.add_child(log_label)

func _add_log(msg: String):
	if log_label:
		log_label.append_text(msg + "\n")

func _process(delta):
	for unit in units:
		if not is_instance_valid(unit) or not unit.is_alive():
			continue
		if unit.team == "blue" and unit.state == "idle":
			unit.set_move_target(Vector3(10, 1, 0))
		if unit.team == "red":
			for ally in units:
				if ally.team == "blue" and ally.is_alive() and ally.global_position.distance_to(unit.global_position) < 25.0:
					if not unit.detected:
						unit.detected = true
						unit._update_visual()
						_add_log("%s spotted %s" % [ally.unit_name, unit.unit_name])
					break
		if unit.team == "blue" and unit.can_shoot():
			var target = _find_target(unit)
			if target:
				var dist = unit.global_position.distance_to(target.global_position)
				if dist < 28.0:
					unit.shoot(target)
					target.take_damage(32.0)
					_add_log("%s hit %s" % [unit.unit_name, target.unit_name])
				else:
					unit.set_move_target(target.global_position)
			else:
				if unit.global_position.distance_to(Vector3(15, 1, 0)) > 5:
					unit.set_move_target(Vector3(15, 1, 0))

func _find_target(from: Unit) -> Unit:
	var best: Unit = null
	var best_score = 9999.0
	for u in units:
		if u.team == "red" and u.is_alive() and u.detected:
			var d = from.global_position.distance_to(u.global_position)
			if u.role == "gunner":
				d *= 0.55
			if d < best_score:
				best_score = d
				best = u
	return best
