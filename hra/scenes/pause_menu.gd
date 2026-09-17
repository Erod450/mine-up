extends Button

func _unhandled_input(event):
	if event.is_action_pressed("escape_menu"):
		if get_tree().paused:
			resume_game()

func resume_game():
	hide()
	get_tree().paused = false
