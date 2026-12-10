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
	decision.setup(units.filter(func(u): return u.team == "blue"), units.filter(func(u): return u.team == "red"))
	_build_ui()
	_on_log("Slice active: detection, movement, prioritized fire, short breaks.")

func _build_map():
	var ground = ColorRect.new()
	ground.size = Vector2(2600, 1600)
	ground.color = Color(0.1, 0.2, 0.08)
	ground.position = Vector2(-700, -400)
	add_child(ground)
	var water = ColorRect.new()
	water.size = Vector2(900, 300)
	water.color = Color(0.08, 0.32, 0.5, 0.8)
	water.position = Vector2(80, 450)
	add_child(water)
	var building = ColorRect.new()
	building.size = Vector2(100, 70)
	building.color = Color(0.35, 0.28, 0.18)
	building.position = Vector2(420, 120)
	add_child(building)

func _spawn_units():
	for data in [["TL", Vector2(60,200), "blue", "TL"], ["ATL", Vector2(100,250), "blue", "ATL"], ["Medic", Vector2(40,270), "blue", "medic"], ["A1", Vector2(140,180), "blue", "assaulter"], ["A2", Vector2(160,230), "blue", "assaulter"], ["Rifle", Vector2(500,140), "red", "soldier"], ["Gunner", Vector2(460,190), "red", "gunner"], ["Rifle2", Vector2(540,220), "red", "soldier"]]:
		var u = Unit.new()
		u.unit_name = data[0]
		u.team = data[2]
		u.role = data[3]
		u.position = data[1]
		add_child(u)
		units.append(u)

func _build_ui():
	var canvas = CanvasLayer.new()
	add_child(canvas)
	log_label = RichTextLabel.new()
	log_label.position = Vector2(15, 510)
	log_label.size = Vector2(560, 190)
	log_label.bbcode_enabled = true
	log_label.scroll_following = true
	canvas.add_child(log_label)

func _on_log(msg: String):
	log_label.append_text(msg + "\n")

func _process(delta):
	decision.process_tick(delta)
