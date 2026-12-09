extends Node2D

var units: Array[Unit] = []
var decision: DecisionLayer
var log_label: RichTextLabel

func _ready():
	decision = DecisionLayer.new()
	add_child(decision)
	decision.log_message.connect(_on_log)
	_build_placeholder_map()
	_spawn_units()
	decision.setup(
		units.filter(func(u): return u.team == "blue"),
		units.filter(func(u): return u.team == "red")
	)
	_build_ui()

func _build_placeholder_map():
	var ground = ColorRect.new()
	ground.size = Vector2(2000, 1200)
	ground.color = Color(0.15, 0.25, 0.1)
	ground.position = Vector2(-400, -200)
	add_child(ground)
	
	var water = ColorRect.new()
	water.size = Vector2(600, 200)
	water.color = Color(0.1, 0.3, 0.5, 0.7)
	water.position = Vector2(200, 300)
	add_child(water)

func _spawn_units():
	_add_unit("TL", Vector2(100, 200), "blue", "TL")
	_add_unit("ATL", Vector2(140, 240), "blue", "ATL")
	_add_unit("Medic", Vector2(80, 260), "blue", "medic")
	_add_unit("Enemy1", Vector2(500, 180), "red", "soldier")
	_add_unit("Enemy2", Vector2(540, 220), "red", "soldier")

func _add_unit(name: String, pos: Vector2, team: String, role: String):
	var u = Unit.new()
	u.unit_name = name
	u.team = team
	u.role = role
	u.position = pos
	add_child(u)
	units.append(u)

func _build_ui():
	var canvas = CanvasLayer.new()
	add_child(canvas)
	log_label = RichTextLabel.new()
	log_label.position = Vector2(20, 400)
	log_label.size = Vector2(400, 200)
	log_label.bbcode_enabled = true
	canvas.add_child(log_label)
	log_label.text = "Pre-plan ready. Mission start pending."

func _on_log(msg: String):
	log_label.text += "\n" + msg

func _process(_delta):
	if decision:
		decision.process_tick()
