class_name ItemEffect
extends Resource

@export var trigger: StringName  # "on_pickup", "on_dig", "on_ore_collect",
								   # "on_oxygen_tick", "on_take_damage",
								   # "on_death", "enter_shop", "on_depth_milestone"

## context je Dictionary se vším, co daný trigger potřebuje předat.
## Konkrétní klíče (např. "tile", "amount", "run_state") si drž
## konzistentní per-trigger — nejlíp poznámkou u fire() volání v systémech.
func apply(context: Dictionary) -> void:
	pass
