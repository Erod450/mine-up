extends CanvasLayer
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _on_start_pressed() -> void:
	animation_player.play("new_animation")
	await animation_player.animation_finished
	await get_tree().create_timer(0.05).timeout
	get_tree().change_scene_to_file("res://hra/scenes/main.tscn")

func _on_highscore_pressed() -> void:
	get_tree().change_scene_to_file("res://hra/scenes/highscore_menu.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
