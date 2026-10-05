extends CanvasLayer

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://hra/scenes/main.tscn")

func _on_highscore_pressed() -> void:
	get_tree().change_scene_to_file("res://hra/scenes/highscore_menu.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
