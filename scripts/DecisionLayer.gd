extends Node
class_name DecisionLayer

signal log_message(text: String)

var allies: Array[Unit] = []
var enemies: Array[Unit] = []

func setup(a: Array[Unit], e: Array[Unit]):
	allies = a
	enemies = e

func process_tick(delta: float):
	_update_detections()
	_ally_decisions()
	_enemy_reactions()

func _update_detections():
	for enemy in enemies:
		if not enemy.is_alive():
			continue
		var was = enemy.detected
		for ally in allies:
			if not ally.is_alive():
				continue
			if ally.global_position.distance_to(enemy.global_position) < 180:
				enemy.detected = true
				if not was:
					log_message.emit("%s spotted %s" % [ally.unit_name, enemy.unit_name])
				break

func _ally_decisions():
	for ally in allies:
		if not ally.is_alive() or ally.state == "moving":
			continue
		var nearest = _nearest_enemy(ally)
		if nearest and nearest.detected and ally.global_position.distance_to(nearest.global_position) > 100:
			ally.set_move_target(nearest.global_position)
			log_message.emit("%s moving on contact" % ally.unit_name)

func _enemy_reactions():
	for enemy in enemies:
		if not enemy.is_alive() or not enemy.detected:
			continue
		if randf() < 0.008:
			var offset = Vector2(randf_range(-50, 50), randf_range(-50, 50))
			enemy.set_move_target(enemy.global_position + offset)
			log_message.emit("%s shifting" % enemy.unit_name)

func _nearest_enemy(from: Unit) -> Unit:
	var best: Unit = null
	var best_dist = 9999.0
	for e in enemies:
		if not e.is_alive():
			continue
		var d = from.global_position.distance_to(e.global_position)
		if d < best_dist:
			best_dist = d
			best = e
	return best
