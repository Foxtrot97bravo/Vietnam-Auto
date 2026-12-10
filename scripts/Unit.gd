extends Node2D
class_name Unit

signal died

@export var unit_name: String = "Operator"
@export var team: String = "blue"
@export var role: String = "assaulter"

var hp: float = 100.0
var max_hp: float = 100.0
var detected: bool = false
var target_position: Vector2 = Vector2.ZERO
var state: String = "idle"

func _ready():
	target_position = global_position
	queue_redraw()

func _process(delta):
	if not is_alive():
		return
	if global_position.distance_to(target_position) > 8:
		var dir = (target_position - global_position).normalized()
		global_position += dir * 60 * delta
		queue_redraw()

func _draw():
	if team == "red" and not detected:
		return
	var color = Color(0.2, 0.45, 0.85) if team == "blue" else Color(0.75, 0.25, 0.2)
	if hp < max_hp * 0.5:
		color = color.darkened(0.4)
	draw_circle(Vector2.ZERO, 14, color)
	draw_line(Vector2(8, -4), Vector2(22, -2), Color(0.15, 0.15, 0.15), 4)

func is_alive() -> bool:
	return hp > 0

func take_damage(amount: float):
	hp -= amount
	if team == "red":
		detected = true
	queue_redraw()
	if hp <= 0:
		died.emit()

func set_move_target(pos: Vector2):
	target_position = pos
	state = "moving"
