extends Node
class_name DecisionLayer

signal log_message(text: String)

var allies: Array[Unit] = []
var enemies: Array[Unit] = []
var tilts = {"prefer_quiet": true, "prioritize_gunners": true, "short_break": true}

func setup(a: Array[Unit], e: Array[Unit]):
	allies = a
	enemies = e
	for u in allies + enemies:
		u.fired.connect(_on_fired)
		u.died.connect(_on_died)

func process_tick(delta: float):
	_detections()
	_combat()
	_movement_decisions()

func _detections():
	for enemy in enemies:
		if not enemy.is_alive(): continue
		var was = enemy.detected
		for ally in allies:
			if ally.is_alive() and ally.global_position.distance_to(enemy.global_position) < 200:
				enemy.detected = true
				if not was:
					log_message.emit("%s detected %s" % [ally.unit_name, enemy.unit_name])
				break

func _combat():
	for ally in allies:
		if not ally.is_alive() or not ally.can_shoot(): continue
		var target = _best_target(ally)
		if target and ally.global_position.distance_to(target.global_position) < 220:
			ally.shoot(target)
			target.take_damage(28)
			log_message.emit("%s fired on %s" % [ally.unit_name, target.unit_name])

func _movement_decisions():
	for ally in allies:
		if not ally.is_alive(): continue
		var target = _best_target(ally)
		if target and ally.global_position.distance_to(target.global_position) > 140:
			ally.set_move_target(target.global_position)
		elif tilts.short_break and ally.state == "firing" and target:
			var away = (ally.global_position - target.global_position).normalized() * 50
			ally.set_move_target(ally.global_position + away)

func _best_target(from: Unit) -> Unit:
	var best: Unit = null
	var best_score = -999
	for e in enemies:
		if not e.is_alive() or not e.detected: continue
		var score = 80 - from.global_position.distance_to(e.global_position) * 0.15
		if tilts.prioritize_gunners and e.role == "gunner":
			score += 50
		if score > best_score:
			best_score = score
			best = e
	return best

func _on_fired(_at): pass
func _on_died(unit: Unit):
	log_message.emit("%s is down" % unit.unit_name)
