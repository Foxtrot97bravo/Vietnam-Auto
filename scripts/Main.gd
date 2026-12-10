extends Node3D

var units: Array[Unit] = []
var camera: Camera3D
var charge: MeshInstance3D
var charge_time: float = 6.0
var charge_pos: Vector3 = Vector3(12, 0.5, 8)

func _ready():
	_make_world()
	_make_camera()
	_make_units()
	_make_charge()

func _make_world():
	var light = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, 35, 0)
	light.light_energy = 1.8
	add_child(light)
	var ground = MeshInstance3D.new()
	var pm = PlaneMesh.new()
	pm.size = Vector2(160, 160)
	ground.mesh = pm
	var gm = StandardMaterial3D.new()
	gm.albedo_color = Color(0.3, 0.4, 0.2)
	ground.material_override = gm
	add_child(ground)
	var water = MeshInstance3D.new()
	var wm = PlaneMesh.new()
	wm.size = Vector2(60, 40)
	water.mesh = wm
	var wmat = StandardMaterial3D.new()
	wmat.albedo_color = Color(0.15, 0.45, 0.75, 0.7)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.material_override = wmat
	water.position = Vector3(30, 0.2, 35)
	add_child(water)
	var house = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(8, 5, 9)
	house.mesh = box
	var hm = StandardMaterial3D.new()
	hm.albedo_color = Color(0.6, 0.45, 0.3)
	house.material_override = hm
	house.position = Vector3(18, 2.5, -15)
	add_child(house)

func _make_camera():
	camera = Camera3D.new()
	camera.position = Vector3(0, 45, 40)
	camera.rotation_degrees = Vector3(-38, 0, 0)
	camera.current = true
	add_child(camera)

func _make_units():
	_unit("TL", Vector3(-20, 1.5, -5), "blue", "TL")
	_unit("ATL", Vector3(-16, 1.5, 0), "blue", "ATL")
	_unit("Med", Vector3(-22, 1.5, 2), "blue", "medic")
	_unit("A1", Vector3(-14, 1.5, -8), "blue", "assaulter")
	_unit("A2", Vector3(-18, 1.5, -10), "blue", "assaulter")
	_unit("R1", Vector3(8, 1.5, -6), "red", "soldier")
	_unit("Gun", Vector3(5, 1.5, -2), "red", "gunner")
	_unit("R2", Vector3(12, 1.5, 1), "red", "soldier")

func _unit(n: String, p: Vector3, t: String, r: String):
	var b = CharacterBody3D.new()
	b.set_script(load("res://scripts/Unit.gd"))
	b.unit_name = n
	b.team = t
	b.role = r
	b.position = p
	var m = MeshInstance3D.new()
	m.name = "MeshInstance3D"
	var c = CapsuleMesh.new()
	c.radius = 0.9
	c.height = 2.8
	m.mesh = c
	b.add_child(m)
	var cs = CollisionShape3D.new()
	var s = CapsuleShape3D.new()
	s.radius = 0.9
	s.height = 2.8
	cs.shape = s
	b.add_child(cs)
	add_child(b)
	units.append(b)

func _make_charge():
	charge = MeshInstance3D.new()
	var sphere = SphereMesh.new()
	sphere.radius = 0.6
	charge.mesh = sphere
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.8, 0.2, 0.1)
	charge.material_override = mat
	charge.position = charge_pos
	add_child(charge)

func _process(delta):
	if charge_time > 0:
		charge_time -= delta
		if charge_time <= 0 and charge:
			var boom = MeshInstance3D.new()
			var sm = SphereMesh.new()
			sm.radius = 4.0
			boom.mesh = sm
			var bm = StandardMaterial3D.new()
			bm.albedo_color = Color(1, 0.6, 0.1, 0.6)
			bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			boom.material_override = bm
			boom.position = charge_pos
			add_child(boom)
			charge.queue_free()
			for u in units:
				if u.team == "red" and u.global_position.distance_to(charge_pos) < 8:
					u.take_damage(60)
	for u in units:
		if u.team != "blue" or u.hp <= 0: continue
		var tgt = _nearest_red(u)
		if tgt and u.global_position.distance_to(tgt.global_position) < 30:
			if u.global_position.distance_to(tgt.global_position) > 12:
				u.move_to(tgt.global_position)
			elif u.can_shoot():
				u.do_shoot()
				tgt.take_damage(25)
				tgt.detected = true
		else:
			if u.unit_name == "A1" or u.unit_name == "A2":
				u.move_to(Vector3(25, 1, 28))
			else:
				u.move_to(Vector3(0, 1, 0))

func _nearest_red(from: Unit) -> Unit:
	var best: Unit = null
	var d = 999.0
	for u in units:
		if u.team == "red" and u.hp > 0:
			var dist = from.global_position.distance_to(u.global_position)
			if u.role == "gunner": dist *= 0.6
			if dist < d:
				d = dist
				best = u
	return best
