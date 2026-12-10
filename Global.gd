extends Node

signal health_changed
signal score_changed(new_score: int)

var game_over = false
var game_win = false
var health = 3
var score: int = 0
var in_boss_fight = false
var dead_boss = false
var checkpoints: Array[Vector2] = []
var starting_position: Vector2
var skip_title_on_reload: bool = false

func reset_values():
	game_over = false
	game_win = false
	health = 3
	score = 0
	in_boss_fight = false
	dead_boss = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func add_score(points: int) -> void:
	score += points
	score_changed.emit(score)

func save_checkpoint(position: Vector2) -> void:
	checkpoints.push_back(position)

func get_respawn_position() -> Vector2:
	if checkpoints.is_empty():
		return starting_position
	return checkpoints.back()
