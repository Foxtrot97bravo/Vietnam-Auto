extends Node2D

var units: Array[Unit] = []
var decision: DecisionLayer
var log_label: RichTextLabel

func _ready():
	decision = DecisionLayer.new()
	add_child(decision)
	decision.log_message.connect(_on_log)
	_build_map()
	_spawn_units()
	decision.setup(
		units.filter(func(u): return u.team == "blue"),
		units.filter(func(u): return u.team == "red")
	)
	_build_ui()
	_on_log("Mission start.")

func _build_map():
	var ground = ColorRect.new()
	ground.size = Vector2(2400, 1400)
	ground.color = Color(0.12, 0.22, 0.1)
	ground.position = Vector2(-600, -300)
	add_child(ground)
	var water = ColorRect.new()
	water.size = Vector2(800, 280)
	water.color = Color(0.1, 0.35, 0.55, 0.75)
	water.position = Vector2(100, 400)
	add_child(water)
	var structure = ColorRect.new()
	structure.size = Vector2(80, 60)
	structure.color = Color(0.3, 0.25, 0.15)
	structure.position = Vector2(450, 150)
	add_child(structure)

func _spawn_units():
	_add_unit("TL", Vector2(80, 220), "blue", "TL")
	_add_unit("ATL", Vector2(120, 260), "blue", "ATL")
	_add_unit("Medic", Vector2(60, 280), "blue", "medic")
	_add_unit("Assaulter", Vector2(150, 200), "blue", "assaulter")
	_add_unit("Enemy Rifle", Vector2(520, 160), "red", "soldier")
	_add_unit("Enemy Gunner", Vector2(480, 200), "red", "gunner")
	_add_unit("Enemy", Vector2(560, 240), "red", "soldier")

func _add_unit(n: String, pos: Vector2, team: String, role: String):
	var u = Unit.new()
	u.unit_name = n
	u.team = team
	u.role = role
	u.position = pos
	add_child(u)
	units.append(u)

func _build_ui():
	var canvas = CanvasLayer.new()
	add_child(canvas)
	log_label = RichTextLabel.new()
	log_label.position = Vector2(20, 480)
	log_label.size = Vector2(520, 210)
	log_label.bbcode_enabled = true
	log_label.scroll_following = true
	canvas.add_child(log_label)

func _on_log(msg: String):
	log_label.append_text(msg + "\n")

func _process(delta):
	if decision:
		decision.process_tick(delta)
