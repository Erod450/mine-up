extends Control

var player_name
var score = Global.high_score

func _on_submit_button_pressed() -> void:
	SilentWolf.Scores.save_score(player_name, score)
