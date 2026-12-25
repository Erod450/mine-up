extends CanvasLayer

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animationplayer_2: AnimationPlayer = $TextureRect2/animationplayer2
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

var pressed = false

func _ready() -> void:
	animationplayer_2.play("new_animation")
	await animationplayer_2.animation_finished

func _on_highscore_pressed() -> void:
	audio.play()
	animation_player.play("new_animation")
	await animation_player.animation_finished
	if pressed == false:
		get_tree().change_scene_to_file("res://hra/scenes/highscore_menu.tscn")

func _on_quit_pressed() -> void:
	audio.play()
	get_tree().quit()

func _on_start_pressed() -> void:
	audio.play()
	animation_player.play("new_animation")
	await animation_player.animation_finished
	if pressed == false:
		get_tree().change_scene_to_file("res://hra/scenes/main.tscn")
	pressed = true
