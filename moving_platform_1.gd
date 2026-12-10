extends AnimatableBody2D

@export var travel_offset: Vector2 = Vector2(-20, 0)
@export var travel_time: float = 2.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var tween = create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_loops()
	tween.tween_property(self, "position", travel_offset, travel_time)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
