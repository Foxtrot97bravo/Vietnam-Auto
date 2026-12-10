extends Node3D

var units: Array[Unit] = []
var decision: DecisionLayer
var preplan: PrePlan
var mission_state: MissionState
var aar: AAR
var log_label: RichTextLabel
var camera: Camera3D
var charge_timer: float = 8.0

func _ready():
	mission_state = MissionState.new()
	add_child(mission_state)
	preplan = PrePlan.new()
	add_child(preplan)
	preplan.log_line.connect(_add_log)
	decision = DecisionLayer.new()
	add_child(decision)
	decision.log_message.connect(_add_log)
	_setup_environment()
	_setup_camera()
	_setup_units()
	_setup_ui()
	decision.setup(units.filter(func(u): return u.team == "blue"), units.filter(func(u): return u.team == "red"))
	preplan.propose("Watch ridge then charge cache", true)
	preplan.propose("Prioritize gunners", false)
	preplan.lock_plan()
	_add_log("Pre-plan done. Mission live.")

func _setup_environment():
	var light = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, 40, 0)
	light.light_energy = 1.6
	add_child(light)
	var env_node = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.45, 0.5, 0.55)
	env.ambient_light_energy = 0.9
	env_node.environment = env
	add_child(env_node)
	var ground = MeshInstance3D.new()
	var p = PlaneMesh.new()
	p.size = Vector2(140, 140)
	ground.mesh = p
	var gm = StandardMaterial3D.new()
	gm.albedo_color = Color(0.28, 0.38, 0.18)
	ground.material_override = gm
	add_child(ground)
	var water = MeshInstance3D.new()
	var wm = PlaneMesh.new()
	wm.size = Vector2(55, 35)
	water.mesh = wm
	var wmat = StandardMaterial3D.new()
	wmat.albedo_color = Color(0.2, 0.5, 0.75, 0.75)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.material_override = wmat
	water.position = Vector3(25, 0.1, 30)
	add_child(water)
	var bld = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(7, 4.5, 8)
	bld.mesh = box
	var bm = StandardMaterial3D.new()
	bm.albedo_color = Color(0.55, 0.42, 0.28)
	bld.material_override = bm
	bld.position = Vector3(15, 2.2, -12)
	add_child(bld)

func _setup_camera():
	camera = Camera3D.new()
	camera.position = Vector3(5, 40, 35)
	camera.rotation_degrees = Vector3(-40, 0, 0)
	camera.current = true
	add_child(camera)

func _setup_units():
	_create_unit("TL", Vector3(-15, 1.2, 0), "blue", "TL")
	_create_unit("ATL", Vector3(-12, 1.2, 4), "blue", "ATL")
	_create_unit("Medic", Vector3(-18, 1.2, 2), "blue", "medic")
	_create_unit("A1", Vector3(-10, 1.2, -4), "blue", "assaulter")
	_create_unit("A2", Vector3(-14, 1.2, -3), "blue", "assaulter")
	_create_unit("Rifle", Vector3(5, 1.2, -3), "red", "soldier")
	_create_unit("Gunner", Vector3(3, 1.2, 1), "red", "gunner")
	_create_unit("Rifle2", Vector3(8, 1.2, 2), "red", "soldier")

func _create_unit(n: String, pos: Vector3, team: String, role: String):
	var body = CharacterBody3D.new()
	body.set_script(load("res://scripts/Unit.gd"))
	body.unit_name = n
	body.team = team
	body.role = role
	body.position = pos
	var mi = MeshInstance3D.new()
	mi.name = "MeshInstance3D"
	var cap = CapsuleMesh.new()
	cap.radius = 0.8
	cap.height = 2.6
	mi.mesh = cap
	body.add_child(mi)
	var cs = CollisionShape3D.new()
	var sh = CapsuleShape3D.new()
	sh.radius = 0.8
	sh.height = 2.6
	cs.shape = sh
	body.add_child(cs)
	add_child(body)
	units.append(body)

func _setup_ui():
	var canvas = CanvasLayer.new()
	add_child(canvas)
	log_label = RichTextLabel.new()
	log_label.position = Vector2(15, 480)
	log_label.size = Vector2(700, 220)
	log_label.bbcode_enabled = true
	log_label.scroll_following = true
	canvas.add_child(log_label)
	aar = AAR.new()
	aar.position = Vector2(750, 80)
	canvas.add_child(aar)
	aar.thumbs_up.connect(func(d): _add_log("Up: " + d))
	aar.thumbs_down.connect(func(d): _add_log("Down: " + d))

func _add_log(msg: String):
	if log_label:
		log_label.append_text(msg + "\n")
	if aar and ("fires" in msg or "spotted" in msg or "Holding" in msg):
		aar.add_decision(msg)

func _process(delta):
	if charge_timer > 0:
		charge_timer -= delta
		if charge_timer <= 0:
			_add_log("Cache charge detonated.")
			mission_state.record_secondary("fuel", true)
	decision.process(delta, self)
	var alive = 0
	for u in units:
		if u.team == "blue" and u.is_alive():
			alive += 1
	if alive <= 1 and not mission_state.extracted:
		mission_state.extracted = true
		_add_log("Extract. " + mission_state.to_text())

func add_log(msg: String):
	_add_log(msg)
