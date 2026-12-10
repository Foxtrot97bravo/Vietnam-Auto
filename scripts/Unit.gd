extends CharacterBody3D
class_name Unit

signal died(unit: Unit)
signal fired(at: Unit)

@export var unit_name: String = "Operator"
@export var team: String = "blue"
@export var role: String = "assaulter"

var hp: float = 100.0
var max_hp: float = 100.0
var detected: bool = false
var target_position: Vector3 = Vector3.ZERO
var state: String = "idle"
var shoot_cooldown: float = 0.0

@onready var mesh: MeshInstance3D = get_node_or_null("MeshInstance3D")

func _ready():
	target_position = global_position
	_update_visual()

func _physics_process(delta):
	if not is_alive():
		return
	shoot_cooldown = max(0.0, shoot_cooldown - delta)
	if global_position.distance_to(target_position) > 1.2:
		var dir = (target_position - global_position).normalized()
		velocity = dir * 3.5
		move_and_slide()
	else:
		velocity = Vector3.ZERO

func _update_visual():
	if mesh == null:
		return
	if team == "red" and not detected:
		mesh.visible = false
	else:
		mesh.visible = true
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.45, 0.85) if team == "blue" else Color(0.75, 0.28, 0.22)
	if hp < 50.0:
		mat.albedo_color = mat.albedo_color.darkened(0.45)
	mesh.material_override = mat

func is_alive() -> bool:
	return hp > 0.0

func take_damage(amount: float):
	if not is_alive():
		return
	hp = max(0.0, hp - amount)
	if team == "red":
		detected = true
	_update_visual()
	if hp <= 0.0:
		died.emit(self)
		if mesh:
			mesh.visible = false

func set_move_target(pos: Vector3):
	target_position = pos
	state = "moving"

func can_shoot() -> bool:
	return shoot_cooldown <= 0.0 and is_alive()

func shoot(at: Unit):
	shoot_cooldown = 1.5
	fired.emit(at)
	state = "firing"
