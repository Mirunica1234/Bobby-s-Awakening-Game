extends CharacterBody2D

var max_hp = 120
var current_hp = 120
var target: Node2D 
var speed = 50
var direction = Vector2.ZERO
var death_position: Vector2
var is_dead = false

@onready var health_bar: ProgressBar = $HealthBar
@onready var sprite = $Sprite2D

func set_target(t):
	target = t

func _ready():
	health_bar.value = current_hp
	health_bar.max_value = max_hp
	sprite.play("default")

func _process(delta):
	health_bar.value = current_hp

func take_damage(amount):
	if is_dead:
		return

	current_hp -= amount
	current_hp = clamp(current_hp, 0, max_hp)

	if current_hp <= 0:
		is_dead = true
		death_position = global_position  
		die()
		return

	
	modulate = Color(1, 0.5, 0.5)
	await get_tree().create_timer(0.1).timeout
	modulate = Color(1, 1, 1)

func attack_bobby():
	var uwu = preload("res://Uwu.tscn").instantiate()
	get_parent().add_child(uwu)
	uwu.launch($UwuSpawnPoint.global_position, target.global_position)

func _on_attack_timer_timeout():
	if target and is_instance_valid(target):
		attack_bobby()

func _physics_process(delta):
	if target and is_instance_valid(target):
		var direction = (target.global_position - global_position).normalized()
		position += direction * speed * delta

func die():

	death_position = global_position

	velocity = Vector2.ZERO
	set_physics_process(false)
	$AttackTimer.stop()
	$Sprite2D.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	$HealthBar.visible = false
	$HPbAR.visible = false


	var dead_sprite = preload("res://femeimoarta-removebg-preview.png")
	var sprite = Sprite2D.new()
	sprite.texture = dead_sprite
	sprite.global_position = death_position  
	get_parent().add_child(sprite)  
	sprite.z_index = 1

	for i in range(3 + randi() % 3):
		var coin = preload("res://Coin.tscn").instantiate()
		coin.global_position = death_position
		get_tree().current_scene.call_deferred("add_child", coin)

	
	var potions = [
		preload("res://damage_boost.tscn"),
		preload("res://slow_boost.tscn"),
		preload("res://poison_boost.tscn")
	]
	var random_potion_scene = potions[randi() % potions.size()]
	var potion = random_potion_scene.instantiate()
	potion.global_position = death_position
	get_tree().current_scene.call_deferred("add_child", potion)

	await get_tree().create_timer(10.0).timeout
	queue_free()
