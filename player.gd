extends CharacterBody2D


@export var SPEED = 300.0
@export var JUMP_VELOCITY = -850.0


func _physics_process(delta: float) -> void:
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
