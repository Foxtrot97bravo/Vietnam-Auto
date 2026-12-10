extends CharacterBody3D
class_name Unit

@export var unit_name: String = "Op"
@export var team: String = "blue"
@export var role: String = "assaulter"

var hp: float = 100.0
var detected: bool = true
var target_pos: Vector3
var in_water: bool = false
var shoot_cd: float = 0.0

@onready var mesh = $MeshInstance3D

func _ready():
	target_pos = global_position
	_update_color()

func _physics_process(delta):
	if hp <= 0: return
	shoot_cd = max(0, shoot_cd - delta)
	var speed = 2.2 if in_water else 4.5
	if global_position.distance_to(target_pos) > 1.0:
		velocity = (target_pos - global_position).normalized() * speed
		move_and_slide()
	else:
		velocity = Vector3.ZERO
	in_water = global_position.z > 20 and global_position.x > 10
	_update_color()

func _update_color():
	if mesh == null: return
	var mat = StandardMaterial3D.new()
	if hp <= 0:
		mat.albedo_color = Color(0.3, 0.3, 0.3)
	elif team == "blue":
		mat.albedo_color = Color(0.2, 0.5, 1.0) if not in_water else Color(0.1, 0.3, 0.8)
	else:
		mat.albedo_color = Color(1.0, 0.3, 0.25)
	mesh.material_override = mat
	mesh.visible = detected or team == "blue"

func take_damage(amt: float):
	hp -= amt
	if team == "red": detected = true
	if hp <= 0:
		mesh.visible = true
		_update_color()

func move_to(pos: Vector3):
	target_pos = pos

func can_shoot() -> bool:
	return shoot_cd <= 0 and hp > 0

func do_shoot():
	shoot_cd = 1.3
