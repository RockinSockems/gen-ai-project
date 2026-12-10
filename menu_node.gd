class_name  MenuNode
extends RefCounted

var menu_name: String
var screen: Control
var children: Array[MenuNode] = []

func _init(name: String, ui: Control = null) -> void:
	menu_name = name
	screen = ui

func add_child_menu(menu: MenuNode) -> void:
	children.append(menu)

func find_menu(target: String) -> MenuNode:
	if menu_name == target:
		return self

	for child in children:
		var result = child.find_menu(target)
		if result != null:
			return result

	return null
