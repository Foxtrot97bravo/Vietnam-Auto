extends Node3D

var units: Array[Unit] = []
var cam: Camera3D
var charge_node: MeshInstance3D
var charge_t: float = 5.5
var boom_done: bool = false

func _ready():
	_world()
	_cam()
	_units()
	_charge()

func _world():
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-60, 45, 0)
	sun.light_energy = 2.0
	sun.shadow_enabled = true
	add_child(sun)
	var g = MeshInstance3D.new()
	var pm = PlaneMesh.new()
	pm.size = Vector2(180, 180)
	g.mesh = pm
	var gm = StandardMaterial3D.new()
	gm.albedo_color = Color(0.32, 0.42, 0.22)
	g.material_override = gm
	add_child(g)
	var w = MeshInstance3D.new()
	var wm = PlaneMesh.new()
	wm.size = Vector2(70, 45)
	w.mesh = wm
	var wmat = StandardMaterial3D.new()
	wmat.albedo_color = Color(0.18, 0.5, 0.8, 0.65)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	w.material_override = wmat
	w.position = Vector3(32, 0.15, 38)
	add_child(w)
	var h = MeshInstance3D.new()
	var bx = BoxMesh.new()
	bx.size = Vector3(9, 5.5, 10)
	h.mesh = bx
	var hm = StandardMaterial3D.new()
	hm.albedo_color = Color(0.65, 0.48, 0.32)
	h.material_override = hm
	h.position = Vector3(20, 2.7, -18)
	add_child(h)

func _cam():
	cam = Camera3D.new()
	cam.position = Vector3(8, 50, 45)
	cam.rotation_degrees = Vector3(-35, 0, 0)
	cam.current = true
	add_child(cam)

func _units():
	_u("TL", Vector3(-25, 1.6, -8), "blue", "TL")
	_u("ATL", Vector3(-20, 1.6, -2), "blue", "ATL")
	_u("Med", Vector3(-28, 1.6, 0), "blue", "medic")
	_u("A1", Vector3(-18, 1.6, -12), "blue", "assaulter")
	_u("A2", Vector3(-22, 1.6, -15), "blue", "assaulter")
	_u("R1", Vector3(6, 1.6, -8), "red", "soldier")
	_u("Gun", Vector3(2, 1.6, -3), "red", "gunner")
	_u("R2", Vector3(10, 1.6, 0), "red", "soldier")

func _u(n, p, t, r):
	var body = CharacterBody3D.new()
	body.set_script(load("res://scripts/Unit.gd"))
	body.unit_name = n
	body.team = t
	body.role = r
	body.position = p
	var mi = MeshInstance3D.new()
	mi.name = "Mesh"
	var cap = CapsuleMesh.new()
	cap.radius = 1.0
	cap.height = 3.0
	mi.mesh = cap
	body.add_child(mi)
	var col = CollisionShape3D.new()
	var sh = CapsuleShape3D.new()
	sh.radius = 1.0
	sh.height = 3.0
	col.shape = sh
	body.add_child(col)
	add_child(body)
	units.append(body)

func _charge():
	charge_node = MeshInstance3D.new()
	var s = SphereMesh.new()
	s.radius = 0.7
	charge_node.mesh = s
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.9, 0.15, 0.1)
	charge_node.material_override = mat
	charge_node.position = Vector3(14, 0.8, 6)
	add_child(charge_node)

func _process(delta):
	if charge_t > 0:
		charge_t -= delta
		if charge_t <= 0 and not boom_done:
			boom_done = true
			var exp = MeshInstance3D.new()
			var es = SphereMesh.new()
			es.radius = 6
			exp.mesh = es
			var em = StandardMaterial3D.new()
			em.albedo_color = Color(1, 0.7, 0.2, 0.5)
			em.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			exp.material_override = em
			exp.position = charge_node.position
			add_child(exp)
			charge_node.queue_free()
			for u in units:
				if u.team == "red" and u.global_position.distance_to(exp.position) < 10:
					u.hurt(70)
			for u in units:
				if u.team == "red" and u.hp > 0:
					u.go(u.global_position + Vector3(randf_range(-8, 8), 0, randf_range(-8, 8)))
	var blues = units.filter(func(x): return x.team == "blue" and x.hp > 0)
	var reds = units.filter(func(x): return x.team == "red" and x.hp > 0)
	for b in blues:
		var nearest = null
		var nd = 999.0
		for r in reds:
			var d = b.global_position.distance_to(r.global_position)
			if r.role == "gunner": d *= 0.5
			if d < nd:
				nd = d
				nearest = r
		if nearest:
			if nd > 14:
				b.go(nearest.global_position)
			elif b.ready_shoot():
				b.shoot()
				nearest.hurt(22)
				nearest.detected = true
		else:
			if b.unit_name == "A1":
				b.go(Vector3(15, 1, 10))
			elif b.unit_name == "A2":
				b.go(Vector3(25, 1, 30))
			else:
				b.go(Vector3(0, 1, 0))
	for r in reds:
		if r.state == "idle" and randf() < 0.008:
			r.go(r.global_position + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)))
