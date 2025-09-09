extends CharacterBody2D

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_sfx: AudioStreamPlayer2D = $attack_sfx

const SPEED = 100.0
var current_dir := "none"


var enemy_in_range = false
var enemy_attack_power = 10
var enemy_attack_cooldown = true
var health = 100
var player_alive = true

var attacking = false

func _ready():
	anim.play("front_idle")

func _physics_process(_delta: float) -> void:
	if attack_sfx.is_playing() == false:
		player_movement()
	enemy_attack()
	attack()
	update_healthbar()
	
	if health <= 0:
		player_alive = false
		health = 0
		print("player has been killed")
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	
func player_movement():
	if Input.is_action_pressed("right"):
		current_dir = "right"
		play_anim(1)
		velocity.x = SPEED
		velocity.y = 0
	elif Input.is_action_pressed("left"):
		current_dir = "left"
		play_anim(1)
		velocity.x = -SPEED
		velocity.y = 0
	elif Input.is_action_pressed("down"):
		current_dir = "down"
		play_anim(1)
		velocity.x = 0
		velocity.y = SPEED
	elif Input.is_action_pressed("up"):
		current_dir = "up"
		play_anim(1)
		velocity.x = 0
		velocity.y = -SPEED
	else:
		play_anim(0)
		velocity.x = 0
		velocity.y = 0
		
	move_and_slide()
	
func play_anim(movement):
	var dir := current_dir
	
	if dir == "right":
		anim.flip_h = false
		if movement == 1:
			anim.play("side_walk")
		elif movement == 0:
			if attacking == false:
				anim.play("side_idle")
				
	elif dir == "left":
		anim.flip_h = true
		if movement == 1:
			anim.play("side_walk")
		elif movement == 0:
			if attacking == false:
				anim.play("side_idle")
				
	elif dir == "down":
		anim.flip_h = false
		if movement == 1:
			anim.play("front_walk")
		elif movement == 0:
			if attacking == false:
				anim.play("front_idle")
				
	elif dir == "up":
		anim.flip_h = false
		if movement == 1:
			anim.play("back_walk")
		elif movement == 0:
			if attacking == false:
				anim.play("back_idle")


func player():
	pass

func _on_player_hitbox_body_entered(body: Node2D) -> void:
	if body.has_method("enemy"):
		enemy_in_range = true


func _on_player_hitbox_body_exited(body: Node2D) -> void:
	if body.has_method("enemy"):
		enemy_in_range = false
		
func enemy_attack():
	if enemy_in_range and enemy_attack_cooldown:
		health -= enemy_attack_power
		enemy_attack_cooldown = false
		$attack_cooldown.start()
		print(health)


func _on_attack_cooldown_timeout() -> void:
	enemy_attack_cooldown = true
	
func attack():
	var dir = current_dir
	
	if Input.is_action_just_pressed("attack"):
		Global.player_current_attack = true
		attacking = true
		if attack_sfx.is_playing() == false:
			attack_sfx.play()
		if dir == "right":
			anim.flip_h = false
			anim.play("side_attack")
			$deal_attack_timer.start()
			
		elif dir == "left":
			anim.flip_h = true
			anim.play("side_attack")
			$deal_attack_timer.start()
			
		elif dir == "down":
			anim.play("front_attack")
			$deal_attack_timer.start()
		
		elif dir == "up":
			anim.play("back_attack")
			$deal_attack_timer.start()


func _on_deal_attack_timer_timeout() -> void:
	$deal_attack_timer.stop()
	Global.player_current_attack = false
	attacking = false


func update_healthbar():
	var healthbar = $healthbar
	healthbar.value = health
	
	if health >= 100:
		healthbar.visible = false
	else:
		healthbar.visible = true
		

func _on_regen_timer_timeout() -> void:
	if health < 100:
		health += 20
		if health > 100:
			health = 100
	elif health <= 0:
		health = 0
