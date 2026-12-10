extends Node
class_name DecisionLayer

signal log_message(text: String)

var allies: Array[Unit] = []
var enemies: Array[Unit] = []
var mull_timer: float = 0.0
var is_mulling: bool = false

func setup(a: Array[Unit], e: Array[Unit]):
	allies = a
	enemies = e

func process(delta: float, main: Node):
	if is_mulling:
		mull_timer -= delta
		if mull_timer <= 0:
			_resolve_mull(main)
		return
	_check_for_mull(main)
	_basic_engage(main)

func _check_for_mull(main: Node):
	var contacts = 0
	for e in enemies:
		if e.detected and e.is_alive():
			contacts += 1
	if contacts >= 2 and not is_mulling and randf() < 0.25:
		is_mulling = true
		mull_timer = 2.8
		log_message.emit("TL: Multiple contacts. Holding to assess.")
		main.add_log("Team loose security")

func _resolve_mull(main: Node):
	is_mulling = false
	log_message.emit("TL: Gunner first. Advance.")
	main.add_log("Mull ended")

func _basic_engage(main: Node):
	for ally in allies:
		if not ally.is_alive(): continue
		var target = _best_target(ally)
		if target:
			var dist = ally.global_position.distance_to(target.global_position)
			if dist < 26 and ally.can_shoot():
				ally.shoot(target)
				target.take_damage(28)
				log_message.emit("%s fires on %s" % [ally.unit_name, target.unit_name])
			elif dist > 8:
				ally.set_move_target(target.global_position)

func _best_target(from: Unit) -> Unit:
	var best: Unit = null
	var sc = 9999.0
	for e in enemies:
		if e.is_alive() and e.detected:
			var d = from.global_position.distance_to(e.global_position)
			if e.role == "gunner": d *= 0.5
			if d < sc:
				sc = d
				best = e
	return best
