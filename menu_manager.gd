extends Node

@onready var title_screen: Control = $"../Menus/Title_Screen"
@onready var pause_screen: Control = $"../Menus/PauseScreen"
@onready var game_over_screen: Control = $"../Menus/GameOver"
@onready var win_screen: Control = $"../Menus/WinScreen"

var root := MenuNode.new(&"Root")
var active_screen: Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var screens: Array[Control] = [
		title_screen, pause_screen, game_over_screen, win_screen
	]
	
	for screen in screens:
		if screen == null:
			push_error("Assign the four menu screens on MenuManager")
			return
	
	for screen in screens:
		screen.hide()
	
	var gameplay:= MenuNode.new(&"Gameplay")
	root.add_child_menu(MenuNode.new(&"Title", title_screen))
	root.add_child_menu(gameplay)
	gameplay.add_child_menu(MenuNode.new(&"Pause", pause_screen))
	gameplay.add_child_menu(MenuNode.new(&"GameOver", game_over_screen))
	gameplay.add_child_menu(MenuNode.new(&"Win", win_screen))
	
	var buttons:= title_screen.get_node("CenterContainer/PanelContainer/VBoxContainer")
	var new_game_button := buttons.get_node("Button") as Button
	var quit_button := buttons.get_node("Button3") as Button
	
	new_game_button.pressed.connect(resume_game)
	quit_button.pressed.connect(_on_quit_pressed)
	
	var container_path := "CenterContainer/PanelContainer/VBoxContainer"
	var pause_buttons := pause_screen.get_node(container_path)
	var game_over_buttons := game_over_screen.get_node(container_path)
	var win_buttons := win_screen.get_node(container_path)
	
	(pause_buttons.get_node("Button") as Button).pressed.connect(resume_game)
	#(game_over_buttons.get_node("Button2") as Button).pressed.connect(_on_back_to_title_pressed)
	#(win_buttons.get_node("Button2") as Button).pressed.connect(_on_back_to_title_pressed)
	
	(pause_buttons.get_node("Button2") as Button).pressed.connect(_reload_run.bind(true))

	for end_buttons in [game_over_buttons, win_buttons]:
		(end_buttons.get_node("Button") as Button).pressed.connect(_reload_run.bind(true))
		(end_buttons.get_node("Button2") as Button).pressed.connect(_reload_run.bind(false))

	for buttons_container in [pause_buttons, game_over_buttons, win_buttons]:
		var quit := buttons_container.get_node("Button3") as Button
		quit.pressed.connect(_on_quit_pressed)
	
	#show_menu(&"Title")
	
	var player:= $"../LevelRoot/Player"
	player.run_ended.connect(_on_player_run_ended)
	
	var skip_title := Global.skip_title_on_reload
	Global.skip_title_on_reload = false

	if skip_title:
		resume_game()
	else:
		show_menu(&"Title")

func show_menu(id: StringName) -> void:
	var menu := root.find_menu(id)
	
	if menu == null or menu.screen == null:
		push_warning("No screen assigned for menu %s." % id)
		return
	
	if active_screen != null:
		active_screen.hide()
	
	active_screen = menu.screen
	active_screen.show()
	get_tree().paused = true

func resume_game() -> void:
	if active_screen != null:
		active_screen.hide()
		active_screen = null
	get_tree().paused = false

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_player_run_ended(won: bool) -> void:
	show_menu(&"Win" if won else &"GameOver")

#func _on_back_to_title_pressed() -> void:
	#Global.reset_values()
	#Global.checkpoints.clear()
#
	#var error := get_tree().reload_current_scene()
	#if error != OK:
		#push_error("Could not reload Main: %s" % error_string(error))

#TODO: Make retry retry at the checkpoints

func _reload_run(skip_title: bool) -> void:
	Global.reset_values()
	#Global.checkpoints.clear()
	Global.skip_title_on_reload = skip_title

	var error := get_tree().reload_current_scene()
	if error != OK:
		Global.skip_title_on_reload = false
		push_error("Could not reload Main: %s" % error_string(error))

func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return

	get_viewport().set_input_as_handled()

	if active_screen == pause_screen:
		resume_game()
	elif active_screen == null and not get_tree().paused:
		show_menu(&"Pause")
