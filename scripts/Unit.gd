extends CharacterBody3D
class_name Unit

@export var unit_name: String = "Unit"
@export var team: String = "blue"
@export var role: String = "assaulter"

var hp: float = 100.0
var detected: bool = false
var target: Vector3
var in_water: bool = false
var cd: float = 0.0
var state: String = "idle"

@onready var mesh: MeshInstance3D = $Mesh

func _ready():
	target = global_position
	detected = team == "blue"
	_vis()

func _physics_process(delta):
	if hp <= 0: return
	cd = max(0, cd - delta)
	var spd = 1.8 if in_water else 5.0
	if global_position.distance_to(target) > 0.8:
		velocity = (target - global_position).normalized() * spd
		move_and_slide()
		state = "moving"
	else:
		velocity = Vector3.ZERO
		state = "idle"
	in_water = global_position.distance_to(Vector3(28, 0, 32)) < 18
	_vis()

func _vis():
	if not mesh: return
	var m = StandardMaterial3D.new()
	if hp <= 0:
		m.albedo_color = Color(0.4, 0.4, 0.4)
	elif team == "blue":
		m.albedo_color = Color(0.25, 0.55, 1) if not in_water else Color(0.1, 0.35, 0.9)
	else:
		m.albedo_color = Color(1, 0.35, 0.3)
	mesh.material_override = m
	mesh.visible = detected or team == "blue" or hp <= 0

func hurt(a: float):
	hp -= a
	detected = true
	if hp <= 0:
		_vis()

func go(p: Vector3):
	target = p

func ready_shoot() -> bool:
	return cd <= 0 and hp > 0

func shoot():
	cd = 1.1
