extends Node
class_name PrePlan

signal plan_locked(tilts: Dictionary)
signal log_line(text: String)

func propose(text: String, personality_pushback: bool):
	log_line.emit("Player: " + text)
	if personality_pushback and randf() < 0.4:
		log_line.emit("ATL: That exposes the medic. Modify.")
	else:
		log_line.emit("TL: Accepted.")

func lock_plan() -> Dictionary:
	var tilts = {"prefer_quiet": true, "prioritize_gunners": true}
	plan_locked.emit(tilts)
	log_line.emit("Plan locked.")
	return tilts
