extends Node2D

@onready var label: Label = $Label

func _ready() -> void:
	label.text = str(Global.high_score) + "m"

func _on_back_to_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://hra/scenes/main_menu.tscn")
