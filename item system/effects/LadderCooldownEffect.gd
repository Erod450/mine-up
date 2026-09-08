class_name LadderCooldownEffect
extends ItemEffect

@export var ladder_per_step: int = 10
@export var cooldown_reduction_per_step: float = 0.02
@export var min_cooldown: float = 0.05

func apply(context: Dictionary) -> void:
	var changed_stat: String = context.get("stat_name", "")
	if changed_stat != "" and changed_stat != "ladder_count":
		return

	var steps = floori(Global.ladder_count / float(ladder_per_step))
	var new_cooldown = Global.base_shoot_cooldown - steps * cooldown_reduction_per_step
	Global.shoot_cooldown = max(new_cooldown, min_cooldown)
