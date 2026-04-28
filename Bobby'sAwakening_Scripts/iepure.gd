extends Node2D

@onready var bobby = get_parent().get_node("Bobby")
var label: Label
var offset = Vector2(-40, -40)
var last_x = 0.0
var message_timer := 0.0
var message_duration := 2.0

func _ready():
	label = Label.new()
	label.name = "Label"
	label.text = ""
	label.position = Vector2(0, -50)
	label.z_index = 1
	add_child(label)
	

func say_message(text: String):
	if label:
		label.text = text
		message_timer = message_duration

func _process(delta):
	position = bobby.position + offset

	var dir = bobby.position.x - last_x

	if dir < 0:
		scale.x = -1            
		label.scale.x = -1      
	elif dir > 0:
		scale.x = 1             
		label.scale.x = 1       

	last_x = bobby.position.x

	if message_timer > 0:
		message_timer -= delta
		if message_timer <= 0:
			label.text = ""
