extends Control

@onready var label: Label = $Label
@onready var score_label: Label = $score
@onready var animation_player: AnimationPlayer = $TextureRect/AnimationPlayer

var player_name

func _ready() -> void:
	animation_player.play("new_animation")
	await animation_player.animation_finished
	
	score_label.text = "Score: " + str(Global.score) + "m"
	label.text = "Highscore: " + str(Global.high_score) + "m"

func _on_submit_button_pressed() -> void:
	if $LineEdit.text != "": 
		player_name = $LineEdit.text
		SilentWolf.Scores.save_score(player_name, Global.high_score)
