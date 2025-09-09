extends CharacterBody2D

const SPEED = 50
var chase = false
var player = null
var direction = 0

var health = 100
var player_attack_power = 20
var player_in_range = false
var can_take_damage = true

func _physics_process(delta: float) -> void:
	var anim = $AnimatedSprite2D
	
	deal_with_damage()
	update_healthbar()
	
	if chase:
		if abs(player.position.x - position.x) > 10 or abs(player.position.y - position.y) > 10:
			direction = (player.position - position).normalized()
			position += direction * SPEED * delta
			
			if abs(player.position.x - position.x) > abs(player.position.y - position.y):
				if anim.animation != "side_walk":
					anim.play("side_walk")
				anim.flip_h = player.position.x < position.x
				
			else:
				if player.position.y - position.y < 0:
					anim.play("back_walk")
				else:
					anim.play("front_walk")
		else:
			anim.play("idle")
	else:
		anim.play("idle")


func _on_detection_area_body_entered(body: Node2D) -> void:
	player = body
	chase = true

func _on_detection_area_body_exited(_body: Node2D) -> void:
	player = null
	chase = false
	
func enemy():
	pass


func _on_enemy_hitbox_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_range = true


func _on_enemy_hitbox_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_range = false
		
func deal_with_damage():
	if player_in_range and Global.player_current_attack:
		if can_take_damage:
			health -= player_attack_power
			$take_damage_cooldown.start()
			can_take_damage = false
			print("slime health equals ", health)
			if health <= 0:
				self.queue_free()


func _on_take_damage_cooldown_timeout() -> void:
	can_take_damage = true


func update_healthbar():
	var healthbar = $healthbar
	healthbar.value = health
	
	if health >= 100:
		healthbar.visible = false
	else:
		healthbar.visible = true
