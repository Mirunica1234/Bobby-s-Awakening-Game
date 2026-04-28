extends Area2D

@export var speed := 300
var direction := Vector2.ZERO

func _ready():
	pass

func _physics_process(delta):
	position += direction * speed * delta

func launch(start_position: Vector2, target_position: Vector2):
	global_position = start_position
	direction = (target_position - start_position).normalized()

func _on_body_entered(body):
	if body.has_method("take_damage"):
		var damage = 10 * Global.defense_multiplier
		body.take_damage(damage)  
	queue_free()
