extends CharacterBody2D

enum State {
	Patrol,
	Attack,
	Cooldown,
	Recover
}

var current_state = State.Patrol
var direction: int = -1
var is_dead = false
@export var enemy_HP: int = 1
@export var score_value: int = 50
@export var speed: float  = 200.0
@export var acceleration := 400.0
@export var max_speed := 500.0
@export var chase_range: float = 250.0
var patrol_height: float
@export var rise_speed: float = 100.0

@onready var player: Node2D = $"../Player"
@onready var wall_checker: RayCast2D = $WallChecker
@onready var hit_sfx: AudioStreamPlayer2D = $Sounds/HitSFX
@onready var dead_sfx: AudioStreamPlayer2D = $Sounds/DeadSFX
@onready var dive_sfx: AudioStreamPlayer2D = $Sounds/DiveSFX

func _physics_process(delta: float) -> void:
	var distance_to_player := global_position.distance_to(player.global_position)
	if current_state == State.Patrol:
		$AnimatedSprite2D.play("default")
		if wall_checker.is_colliding() or is_on_wall():
			flip()
			$Timer.start()
		# Move the enemy
		velocity.x = direction * speed
		move_and_slide()
		
		if distance_to_player <= chase_range:
			patrol_height = global_position.y
			current_state = State.Attack
			return
	

	#if distance_to_player <= chase_range:
		#current_state = State.Attack
	#else:
		#current_state = State.Patrol
	
	if current_state == State.Attack:
		$AnimatedSprite2D.play("Dive")
		dive_sfx.play()
		#TODO: Fix the dive sfx playing every frame
		var player_direction = (player.global_position - global_position).normalized()
		velocity = (velocity + player_direction * acceleration * delta).limit_length(max_speed)
		move_and_slide()
		#current_state = State.Recover
	
	if current_state == State.Recover:
		$AnimatedSprite2D.play("Rise")
		var height_left := patrol_height - global_position.y

		if absf(height_left) <= 2.0:
			velocity = Vector2.ZERO
			current_state = State.Cooldown
			$AnimatedSprite2D.play("default")
			$AttackCooldown.start()
			return

		velocity = Vector2(0.0, clampf(height_left / delta, -rise_speed, rise_speed))
		move_and_slide()

func flip() -> void:
	direction *= -1
	
	#Flip the sprite
	$AnimatedSprite2D.flip_h = (direction == 1)
	
	# Move the raycast to the other side of the enemy
	wall_checker.position.x = abs(wall_checker.position.x) * direction
	wall_checker.rotation_degrees = -90.0 * direction

func _on_timer_timeout() -> void:
	flip()

func die():
	if is_dead == true:
		return
	is_dead = true
	call_deferred("_disabled_collisions")
	velocity = Vector2.ZERO
	set_physics_process(false)
	set_process(false)
	Global.add_score(score_value)
	$AnimatedSprite2D.play("dead")
	dead_sfx.play()
	$Timer.stop()
	$AttackCooldown.stop()
	#wait for animation to finish
	await $AnimatedSprite2D.animation_finished
	queue_free()

func _disabled_collisions():
	for child in get_children():
		if child is CollisionShape2D:
			child.disabled = true


func _on_area_2d_area_entered(area: Area2D) -> void:
	if is_dead or not area.is_in_group("PBullets") or area.is_queued_for_deletion():
		return

	area.queue_free()
	if enemy_HP <= 1:
		die()
	else:
		enemy_HP -= 1
		hit_sfx.play()
		#Make flashing animation here
		$AnimatedSprite2D/AnimationPlayer.play("hurting")


func _on_attack_cooldown_timeout() -> void:
	if not is_dead and current_state == State.Cooldown:
		current_state = State.Patrol

func on_player_damaged() -> void:
	if not is_dead and current_state == State.Attack:
		velocity = Vector2.ZERO
		current_state = State.Recover
