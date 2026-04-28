extends Area2D


@export var pulse_speed: float = 3.0  
@export var pulse_amount: float = 0.1 

var base_scale: Vector2
var time_passed = 0.0

func _ready():
	base_scale = $Sprite2D.scale  

func _process(delta):
	time_passed += delta
	var scale_variation = sin(time_passed * pulse_speed) * pulse_amount
	$Sprite2D.scale = base_scale + Vector2(scale_variation, scale_variation)


func _on_body_entered(body):
	if body.name == "Bobby":  
		get_tree().change_scene_to_file("res://Level_3.tscn")
