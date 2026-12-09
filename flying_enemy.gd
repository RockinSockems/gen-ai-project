extends CharacterBody2D

enum State {
	Patrol,
	Attack,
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

@onready var player: Node2D = $"../Player"

func _physics_process(delta: float) -> void:
	
	if current_state == State.Patrol:
		# Move the enemy
		velocity.x = direction * speed
		move_and_slide()
	
	if current_state == State.Attack:
		var player_direction = (player.global_position - global_position).normalized()
		velocity = (velocity + player_direction * acceleration * delta).limit_length(max_speed)
		move_and_slide()

func flip() -> void:
	direction *= -1
	
	#Flip the sprite
	$AnimatedSprite2D.flip_h = (direction == -1)
	
	# Move the raycast to the other side of the enemy
	



func _on_timer_timeout() -> void:
	pass # Replace with function body.


func _on_area_2d_area_entered(area: Area2D) -> void:
	pass # Replace with function body.
