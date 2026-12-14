extends CharacterBody2D

signal run_ended(won: bool)

@export var SPEED = 300.0
@export var JUMP_VELOCITY = -850.0
@export var fire_rate: float = 0.3

@onready var hurt_anim: AnimationPlayer = $AnimationPlayerHurt
@onready var camera: Camera2D = $Camera2D
@onready var hazard_detector: Area2D = $HazardDetector

@onready var jump_sfx: AudioStreamPlayer2D = $Sounds/Jump
@onready var die_sfx: AudioStreamPlayer2D = $Sounds/Die
@onready var shoot_sfx: AudioStreamPlayer2D = $Sounds/Shoot
@onready var hurt_sfx: AudioStreamPlayer2D = $Sounds/Hurt_SFX


var hurting = false
var in_enemy = false
var endGame = false
var can_shoot = true
var is_shooting = false

func _ready() -> void:
	Global.starting_position = global_position
	respawn()
	# TileMapLayer physics bodies trigger body_entered on Area2D
	hazard_detector.body_entered.connect(_on_hazard_entered)

func _physics_process(delta: float) -> void:
	if Global.game_over != true:
		#Add animations
		if velocity.x > 1 or velocity.x < -1:
			$AnimatedSprite2D.play("walk")
		else:
			$AnimatedSprite2D.play("idle")
		
		# Add the gravity.
		if not is_on_floor():
			velocity += get_gravity() * delta
			$AnimatedSprite2D.play("jump")

		# Handle jump.
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY
			jump_sfx.play()

		# Get the input direction and handle the movement/deceleration.
		# As good practice, you should replace UI actions with custom gameplay actions.
		var direction := Input.get_axis("left", "right")
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)

		move_and_slide()
	
		if direction == 1.0:
			$AnimatedSprite2D.flip_h = false
		elif direction == -1.0:
			$AnimatedSprite2D.flip_h = true
		
		if Input.is_action_just_pressed("shoot"):
			shoot()
			
		if Global.game_win == true:
			#endGame = true
			game_end()
			return
	

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("down") and is_on_floor():
		position.y += 1

func _process(delta: float) -> void:
	if Global.health <= 0:
		#die_sfx.play()
		game_end()
		#await get_tree().create_timer(1.0).timeout
		#Global.reset_values()
		#get_tree().reload_current_scene()
		return
	
	if not hurting and not endGame:
		for body in $Hitbox.get_overlapping_bodies():
			if body.is_in_group("Enemies"):
				player_hit(body)
				break
			#if body.is_in_group("BBullets"):
				#player_hit(body)
				#break
	
	#if in_enemy == true and hurting == false:
		#player_hit()
		

func shoot():
	if can_shoot == true:
		can_shoot = false
		is_shooting = true
		
		#var projectile = preload("res://player_bullet.tscn").instantiate()
		#projectile.position = $Marker2D.global_position
		#projectile.direction = -1 if $AnimatedSprite2D.flip_h else 1
		#get_parent().add_child(projectile)
		
		# Flip the Marker2D's X offset to match the sprite's facing direction
		var dir = -1 if $AnimatedSprite2D.flip_h else 1
		$Marker2D.position.x = abs($Marker2D.position.x) * dir
		
		var projectile = preload("res://player_bullet.tscn").instantiate()
		projectile.direction = dir
		get_parent().add_child(projectile)
		projectile.global_position = $Marker2D.global_position
		shoot_sfx.play()
		await get_tree().create_timer(fire_rate).timeout
		can_shoot = true
		is_shooting = false

#func player_hit():
	#hurting = true
	#hurt_anim.play("hurting")
	##$Camera2D.shake()
	#$HurtTimer.start()
	#Global.health -= 1
	#Global.health_changed.emit()

func player_hit(enemy: Node2D) -> void:
	if hurting or endGame or Global.health <= 0:
		return

	hurting = true
	hurt_anim.play("hurting")
	hurt_sfx.play()
	$HurtTimer.start()
	Global.health -= 1

	if enemy.has_method("on_player_damaged"):
		enemy.on_player_damaged()

	Global.health_changed.emit()

func game_end():
	Global.game_over = true
	hurt_anim.play("idle")
	if endGame == false:
		call_deferred("_disabled_collisions")
		# Prevent multiple triggers during the same frame
		hazard_detector.set_deferred("monitoring", false)
		endGame = true
		if Global.game_win != true:
			$AnimatedSprite2D.play("dead")
			die_sfx.play()
			await die_sfx.finished
		$GameEndEffect/AnimationPlayer.play("end")
		#await $GameEndEffect/AnimationPlayer.animation_finished
		#endGame = true
		run_ended.emit(Global.game_win)
	#await get_tree().create_timer(1.0).timeout
	return
	
#TODO: death sound doesn't fully play when killed by enemies

func _disabled_collisions():
	$CollisionShape2D.disabled = true
	$Hitbox/CollisionShape2D.disabled = true


func _on_hitbox_body_entered(body: Node2D):
	if body.is_in_group("Enemies"):
		player_hit(body)
		#in_enemy = true
		#if hurting == false and endGame == false:
			#player_hit(body)
	#if body.is_in_group("BBullets"):
		#player_hit(body)

func _on_hitbox_area_entered(area: Area2D):
	if area.is_in_group("Boss"):
		Global.in_boss_fight = true
		area.queue_free()
	if area.is_in_group("LeaveFight"):
		area.queue_free()
	if area.is_in_group("win"):
		Global.add_score($"../Goal".score_value)
		Global.game_win = true
	if area.is_in_group("BBullets"):
		player_hit(area)

func _on_hurt_timer_timeout():
	hurting = false
	hurt_anim.play("idle")

#Disconnect and remove?
#func _on_hitbox_body_exited(body: Node2D):
	#if body.is_in_group("Enemies"):
		#in_enemy = false

func respawn() -> void:
	global_position = Global.get_respawn_position()

func _on_hazard_entered(_body: Node2D) -> void:
	game_end()
