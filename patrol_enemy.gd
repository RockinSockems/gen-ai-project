extends CharacterBody2D


@export var speed: float = 300.0
var direction: int = 1
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
#const JUMP_VELOCITY = -400.0
var is_dead = false
@export var enemy_HP: int = 1
@export var score_value: int = 100

@onready var floor_checker: RayCast2D = $FloorChecker
#@onready var sprite: Sprite2D = $AnimatedSprite2D


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity.y += gravity * delta

	# Turn around if the raycast stops hitting the floor or if we hit a wall
	if is_on_floor() and (not floor_checker.is_colliding() or is_on_wall()):
		flip()
		$Timer.start()

	# Move the enemy
	velocity.x = direction * speed
	
	move_and_slide()
	
func flip() -> void:
	direction *= -1
	
	#Flip the sprite
	$AnimatedSprite2D.flip_h = (direction == -1)
	
	# Move the raycast to the other side of the enemy
	floor_checker.position.x = abs(floor_checker.position.x) * direction


func _on_timer_timeout() -> void:
	flip()

func _process(delta):
	if Global.game_win == true:
		die()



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
	$Timer.stop()
	#wait for animation to finish
	await $AnimatedSprite2D.animation_finished
	queue_free()
	

func _disabled_collisions():
	for child in get_children():
		if child is CollisionShape2D:
			child.disabled = true

#TODO: Fix the bullet not properly colliding with the enemy when its turned around.
#TODO: Fix the score getting added when the enemies get cleared/deleted when the goal is touched

func _on_area_2d_area_entered(area: Area2D) -> void:
	if is_dead or not area.is_in_group("PBullets") or area.is_queued_for_deletion():
		return

	area.queue_free()
	if enemy_HP <= 1:
		die()
	else:
		enemy_HP -= 1
		#Make flashing animation here
		$AnimatedSprite2D/AnimationPlayer.play("hurting")
