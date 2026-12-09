extends Node
class_name DecisionLayer

signal log_message(text: String)

var allies: Array[Unit] = []
var enemies: Array[Unit] = []

func setup(a: Array[Unit], e: Array[Unit]):
	allies = a
	enemies = e

func process_tick():
	for enemy in enemies:
		if not enemy.is_alive():
			continue
		for ally in allies:
			if ally.global_position.distance_to(enemy.global_position) < 150:
				enemy.detected = true
				enemy.queue_redraw()
				log_message.emit("%s detected contact" % ally.unit_name)
				break
