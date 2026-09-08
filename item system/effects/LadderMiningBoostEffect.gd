class_name LadderMiningBoostEffect
extends ItemEffect

@export var ladder_per_step: int = 10
@export var bonus_per_step: float = -0.05

func apply(context: Dictionary) -> void:
	var projectile = context.get("projectile")
	if projectile == null:
		return

	var steps = floori(Global.ladder_count / float(ladder_per_step))
	projectile.mining_power += steps * bonus_per_step
