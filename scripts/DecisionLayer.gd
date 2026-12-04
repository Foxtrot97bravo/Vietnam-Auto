extends Node
class_name DecisionLayer

signal talk_line(text: String)

var team_units: Array[Unit] = []
var enemy_units: Array[Unit] = []
var presence_known: bool = false
var mulling: bool = false
var mull_timer: float = 0.0

func setup(blue: Array[Unit], red: Array[Unit]):
	team_units = blue
	enemy_units = red

func process(delta: float, main: Node):
	if mulling:
		mull_timer -= delta
		if mull_timer <= 0:
			_resolve_mull(main)
		elif presence_known and randf() < 0.02:
			_enemy_react(main)

func try_start_mull(main: Node):
	if mulling: return
	mulling = true
	mull_timer = randf_range(2.5, 5.0)
	presence_known = true
	talk_line.emit("TL: Two threats. Holding while I sort it.")
	for u in team_units:
		if u.is_alive():
			u.set_loose_security(true)
	main.add_log("Team on loose security (TL mulling)")

func _resolve_mull(main: Node):
	mulling = false
	talk_line.emit("TL: Flank left. Suppress the gun.")
	for u in team_units:
		if u.is_alive():
			u.set_loose_security(false)
	main.add_log("TL resolved — team executes")

func _enemy_react(main: Node):
	talk_line.emit("Enemy: Moving up on the building.")
	main.add_log("Enemies reacting (presence known)")
	for e in enemy_units:
		if e.is_alive():
			e.position += Vector2(randf_range(-15, 15), randf_range(-10, 10))
			break
