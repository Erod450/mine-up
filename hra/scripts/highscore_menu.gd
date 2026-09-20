extends Control

@onready var label: Label = $Label

var player_name

func _ready() -> void:
	label.text = "highscore: " + str(Global.high_score) + "m"

func _on_submit_button_pressed() -> void:
	if $LineEdit.text != "": 
		player_name = $LineEdit.text
		SilentWolf.Scores.save_score(player_name, Global.high_score)
