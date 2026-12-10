extends Control
class_name AAR

signal thumbs_up(decision: String)
signal thumbs_down(decision: String)

func add_decision(text: String):
	var h = HBoxContainer.new()
	var label = Label.new()
	label.text = text
	h.add_child(label)
	var up = Button.new()
	up.text = "Up"
	up.pressed.connect(func(): thumbs_up.emit(text))
	h.add_child(up)
	var down = Button.new()
	down.text = "Down"
	down.pressed.connect(func(): thumbs_down.emit(text))
	h.add_child(down)
	add_child(h)
