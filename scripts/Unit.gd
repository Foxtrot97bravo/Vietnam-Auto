extends Node2D
class_name Unit

@export var unit_name: String = "Operator"
@export var team: String = "blue"
@export var role: String = "assaulter"

var hp: float = 100.0
var detected: bool = false

func _ready():
	queue_redraw()

func _draw():
	var color = Color(0.2, 0.4, 0.8) if team == "blue" else Color(0.8, 0.2, 0.2)
	if not detected and team == "red":
		return
	draw_circle(Vector2.ZERO, 12, color)
	draw_line(Vector2.ZERO, Vector2(18, 0), Color(0.1, 0.1, 0.1), 3)

func is_alive() -> bool:
	return hp > 0
