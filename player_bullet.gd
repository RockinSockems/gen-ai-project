extends Area2D

@export var speed: float = 100
var direction: int = 1


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Sprite2D.flip_h = direction == -1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	position.x += speed * delta * direction

#TODO: kill the bullet when it hits the boss

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemies"):
		#body.die()
		queue_free()
	

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
