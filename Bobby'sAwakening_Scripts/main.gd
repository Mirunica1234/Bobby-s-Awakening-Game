extends Node2D


@onready var bobby = $Bobby
@export var bullet_scene: PackedScene


var jump_height = 6.0       
var jump_speed = 3.0         
var original_y = 0.0         





func _ready():
	var screen_size = get_viewport_rect().size
	$Bobby.position = screen_size / 2
	bobby.modulate = Color(1, 0, 0)  
	await get_tree().create_timer(0.2).timeout
	bobby.modulate = Color(1, 1, 1)  
	var enemy = preload("res://enemy_woman.tscn").instantiate()
	enemy.global_position = Vector2(1958, 595)  
	enemy.set_target($Bobby)
	add_child(enemy)

	
	
