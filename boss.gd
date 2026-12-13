extends CharacterBody2D

enum State {
	INACTIVE,
	DEFEND,
	JUMPSHOT,
	RECOVER
}

var current_state: State = State.INACTIVE
@onready var defend_timer: Timer = $DefendTimer
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

@export var speed: float = 300.0
var direction: int = 1
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
@export var jump_velocity = -400.0
var is_dead = false
@export var enemy_HP: int = 15
@export var score_value: int = 1000

func _ready() -> void:
	sprite.play("default")
	defend_timer.timeout.connect(_on_defend_timer_timeout)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	move_and_slide()

func flip() -> void:
	direction *= -1
	
	#Flip the sprite
	$AnimatedSprite2D.flip_h = (direction == -1)

func die():
	if is_dead == true:
		return
	is_dead = true
	call_deferred("_disabled_collisions")
	velocity = Vector2.ZERO
	set_physics_process(false)
	set_process(false)
	Global.add_score(score_value)
	#$AnimatedSprite2D.play("dead")
	#$Timer.stop()
	#wait for animation to finish
	await $AnimatedSprite2D.animation_finished
	queue_free()
	

func _disabled_collisions():
	for child in get_children():
		if child is CollisionShape2D:
			child.disabled = true

func _on_defend_timer_timeout() -> void:
	if current_state == State.DEFEND and not Global.game_over:
		print("Boss would jump now")


func _on_boss_trigger_body_entered(body: Node2D) -> void:
	if current_state != State.INACTIVE or not body.is_in_group("Player"):
		return

	current_state = State.DEFEND
	defend_timer.start()
	print("Boss activated")


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("PBullets"):
		if enemy_HP <= 1:
			die()
		else:
			enemy_HP -= 1
			#Make flashing animation here
			$AnimatedSprite2D/AnimationPlayer.play("hurting")
