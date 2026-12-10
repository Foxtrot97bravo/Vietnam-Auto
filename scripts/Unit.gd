extends Node2D
class_name Unit

signal died(unit: Unit)
signal fired(at: Unit)

@export var unit_name: String = "Operator"
@export var team: String = "blue"
@export var role: String = "assaulter"

var hp: float = 100.0
var max_hp: float = 100.0
var detected: bool = false
var target_position: Vector2 = Vector2.ZERO
var state: String = "idle"
var last_shot_time: float = 0.0

func _ready():
	target_position = global_position
	queue_redraw()

func _process(delta):
	if not is_alive():
		return
	last_shot_time += delta
	if global_position.distance_to(target_position) > 6:
		var dir = (target_position - global_position).normalized()
		global_position += dir * 55 * delta
		queue_redraw()

func _draw():
	if team == "red" and not detected:
		return
	var col = Color(0.25, 0.5, 0.9) if team == "blue" else Color(0.8, 0.3, 0.25)
	if hp < 50:
		col = col.darkened(0.5)
	draw_circle(Vector2.ZERO, 13, col)
	draw_line(Vector2(6, -3), Vector2(20, -1), Color(0.1, 0.1, 0.1), 3.5)

func is_alive() -> bool:
	return hp > 0

func take_damage(amount: float, source: Unit = null):
	hp = max(0, hp - amount)
	if team == "red":
		detected = true
	queue_redraw()
	if hp <= 0:
		died.emit(self)

func set_move_target(pos: Vector2):
	target_position = pos
	state = "moving"

func can_shoot() -> bool:
	return last_shot_time > 1.2 and is_alive()

func shoot(at: Unit):
	last_shot_time = 0.0
	fired.emit(at)
	state = "firing"
