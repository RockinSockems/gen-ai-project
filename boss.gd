extends CharacterBody2D

signal defeated

enum State {
	INACTIVE,
	DEFEND,
	JUMPSHOT,
	RECOVER
}

var current_state: State = State.INACTIVE
@onready var defend_timer: Timer = $DefendTimer
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var player: Node2D = $"../Player"
@onready var land_timer: Timer = $LandTimer

@export var jump_distance_threshold: float = 300.0
@export var speed: float = 300.0
var direction: int = 1
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
@export var short_jump: float = -350.0
@export var high_jump: float = -600.0
@export var jump_speed: float = 100.0
var is_dead = false
var can_jump = false
@export var enemy_HP: int = 15
@export var score_value: int = 1000
@onready var alert_sfx: AudioStreamPlayer2D = $Sounds/AlertSFX
@onready var jump_sfx: AudioStreamPlayer2D = $Sounds/JumpSFX
@onready var shoot_sfx: AudioStreamPlayer2D = $Sounds/ShootSFX
@onready var dead_sfx: AudioStreamPlayer2D = $Sounds/DeadSFX
@onready var hit_sfx: AudioStreamPlayer2D = $Sounds/HitSFX


func _ready() -> void:
	sprite.play("default")
	#defend_timer.timeout.connect(_on_defend_timer_timeout)
	#land_timer.timeout.connect(_on_land_timer_timeout)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity.y += gravity * delta
	
	sprite.flip_h = player.global_position.x < global_position.x
	
	match current_state:
		State.INACTIVE:
			velocity.x = 0
		State.DEFEND:
			sprite.play("default")
			velocity.x = 0
		State.JUMPSHOT:
			jump_and_shoot()
			#move_and_slide()
		State.RECOVER:
			recover_state()
			#if is_on_floor():
				#sprite.play("land")
				#velocity.x = 0
				#land_timer.start()
	
	move_and_slide()

func jump_and_shoot():
	#shooting part:
	# Flip the Marker2D's X offset to match the sprite's facing direction
	var dir = -1 if sprite.flip_h else 1
	$Marker2D.position.x = abs($Marker2D.position.x) * dir
	
	var projectile = preload("res://boss_bullet.tscn").instantiate()
	projectile.direction = dir
	get_parent().add_child(projectile)
	projectile.global_position = $Marker2D.global_position
	shoot_sfx.play()
	
	#jumping
	var dx: float = player.global_position.x - global_position.x
	var dir_x: float = sign(dx)
	if dir_x == 0.0:
		dir_x = 1.0
	#velocity.y = high_jump
	#velocity.x = dir_x * jump_speed
	
	var distance = abs(player.global_position.x - global_position.x)
	var high_jump_chance: float
	if distance > jump_distance_threshold:
		high_jump_chance = 0.2
	else:
		high_jump_chance = 0.8

	if randf() < high_jump_chance:
		velocity.y = high_jump
	else:
		velocity.y = short_jump
	velocity.x = dir_x * jump_speed
	sprite.play("jump")
	jump_sfx.play()
	#can_jump = false

	current_state = State.RECOVER

func recover_state():
	if is_on_floor() and land_timer.is_stopped():
		sprite.play("land")
		#land_timer.timeout.connect(_on_land_timer_timeout)
		velocity.x = 0
		land_timer.start()

func die():
	if is_dead == true:
		return
	is_dead = true
	call_deferred("_disabled_collisions")
	velocity = Vector2.ZERO
	set_physics_process(false)
	set_process(false)
	Global.add_score(score_value)
	sprite.play("dead")
	dead_sfx.play()
	#wait for animation to finish
	await sprite.animation_finished
	defeated.emit()
	queue_free()
	

func _disabled_collisions():
	for child in get_children():
		if child is CollisionShape2D:
			child.disabled = true

func _on_defend_timer_timeout() -> void:
	if current_state == State.DEFEND and not Global.game_over:
		current_state = State.JUMPSHOT
		#can_jump = true
		print("Boss would jump now")


func _on_boss_trigger_body_entered(body: Node2D) -> void:
	if current_state != State.INACTIVE or not body.is_in_group("Player"):
		return
	alert_sfx.play()
	current_state = State.DEFEND
	## Assumes your default sprite artwork faces RIGHT
	#$AnimatedSprite2D.flip_h = player.global_position.x < global_position.x
	defend_timer.start()
	print("Boss activated")


func _on_area_2d_area_entered(area: Area2D) -> void:
	if is_dead or not area.is_in_group("PBullets") or area.is_queued_for_deletion():
		return
	area.queue_free()
	print("Boss detected bullet in ", State.keys()[current_state], " | HP before hit: ", enemy_HP)
	if current_state == State.DEFEND:
		defend_timer.start()
		print("Timer reset!")
		return
	elif current_state == State.JUMPSHOT or current_state == State.RECOVER:
		if enemy_HP <= 1:
			die()
		else:
			enemy_HP -= 1
			hit_sfx.play()
			#Make flashing animation here
			$AnimatedSprite2D/AnimationPlayer.play("hurting")


func _on_land_timer_timeout() -> void:
	if current_state != State.RECOVER or is_dead or Global.game_over:
		return

	current_state = State.DEFEND
	sprite.play("default")
	defend_timer.start()
	print("LandTimer finished. Boss is defending again.")
