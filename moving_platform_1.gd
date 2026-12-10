extends AnimatableBody2D

@export var travel_offset: Vector2 = Vector2(-20, 0)
@export var travel_time: float = 2.0

var start_position: Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_position = position
	start_tween()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func start_tween():
	#var tween = create_tween()
	#tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	#tween.set_loops()
	#tween.tween_property(self, "position", travel_offset, travel_time)
	var tween = get_tree().create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_loops().set_parallel(false)
	tween.tween_property(self, "position", start_position + travel_offset, travel_time / 2)
	tween.tween_property(self, "position", start_position, travel_time / 2)
