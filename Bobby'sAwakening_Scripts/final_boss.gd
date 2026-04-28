extends CharacterBody2D

var max_hp = 300
var current_hp = 300
var target: Node2D 
var speed = 50
var direction = Vector2.ZERO
var death_position: Vector2
var is_dead = false

@onready var health_bar: ProgressBar = $HealthBar
@onready var audio_player = $AudioStreamPlayer2D
@onready var dialogue_label = $Label


var dialogue_sound = preload("res://andrew_voice.wav")
var dialogue_text = ""

var is_talking = false

func _on_attack_timer_timeout():
	if target and is_instance_valid(target):
		attack_bobby()

func _ready():
	health_bar.max_value = max_hp
	health_bar.value = current_hp


	if get_tree().current_scene.has_node("Bobby"):
		target = get_tree().current_scene.get_node("Bobby")
	
	if has_node("AttackTimer"):
		$AttackTimer.timeout.connect(_on_attack_timer_timeout)

		$AttackTimer.start()

	start_dialogue()

var full_dialogue_text = "i m tired of seeing useless gamers insted of going to the gym or learning how to fight like a real man should, Bobby you're a dead man, or should I say you're a dead little boy, what are you now? goin' to crying to your mama? "  
var current_text = ""
var char_index = 0


func start_dialogue():
	is_talking = true

	audio_player.stream = dialogue_sound
	audio_player.play()

	full_dialogue_text = "i m tired of seeing useless gamers insted of going to the gym or learning how to fight like a real man should, Bobby you're a dead man, or should I say you're a dead little boy, what are you now? goin' to crying to your mama? "   
	current_text = "i m tired of seeing useless gamers insted of going to the gym or learning how to fight like a real man should, Bobby you're a dead man, or should I say you're a dead little boy, what are you now? goin' to crying to your mama?"
	char_index = 0

	dialogue_label.text = ""
	$DialogTimer.start()
func _on_DialogueTimer_timeout():
	if char_index < full_dialogue_text.length():
		current_text += full_dialogue_text[char_index]
		dialogue_label.text = current_text
		char_index += 1
	else:
		$DialogTimer.stop()

func _on_audio_stream_player_finished():
	if is_talking:
		is_talking = false
		dialogue_label.text = "" 

func _process(delta):
	health_bar.value = current_hp

func set_target(t):
	target = t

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
	var trabuc = preload("res://trabuc.tscn").instantiate()
	get_tree().current_scene.add_child(trabuc)
	
	var spawn_pos = $TrabucSpawnPoint.global_position
	trabuc.global_position = spawn_pos
	
	trabuc.launch(spawn_pos, target.global_position)

func die():
	velocity = Vector2.ZERO
	set_physics_process(false)

	if has_node("Enemy"):
		$Enemy.visible = false

	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)

	if has_node("HealthBar"):
		$HealthBar.visible = false

	if has_node("HPbAR"):
		$HPbAR.visible = false

	if has_node("AttackTimer"):
		$AttackTimer.stop()

	var final_sequence = get_tree().current_scene.get_node_or_null("FinalSequence")
	if final_sequence:
		final_sequence.allow_input()

	queue_free()

func _on_Hitbox_area_entered(area: Area2D) -> void:
	if area.name == "Arrow":
		if has_node("HealthBar"):
			var hpbar = get_node("HealthBar")
			if hpbar and hpbar.has_method("take_damage"):
				var bobby = get_tree().get_root().get_node("Bobby")
				var multiplier = 1.0
				if bobby and bobby.has_method("get_damage_multiplier"):
					multiplier = bobby.get_damage_multiplier()
				take_damage(50 * multiplier)
				area.queue_free()
