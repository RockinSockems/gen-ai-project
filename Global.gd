extends Node

signal health_changed

var game_over = false
var game_win = false
var health = 3
#var coins = 0
var in_boss_fight = false
var dead_boss = false

func reset_values():
	var game_over = false
	var game_win = false
	var health = 3
	#var coins = 0
	var in_boss_fight = false
	var dead_boss = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
