extends Node2D

@onready var goal_sfx: AudioStreamPlayer2D = $Goal/Goal_SFX

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Goal.hide()
	$Goal.monitorable = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_boss_defeated() -> void:
	$Goal.show()
	goal_sfx.play()
	$Goal.set_deferred("monitorable", true)
