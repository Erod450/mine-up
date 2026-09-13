class_name LavaReductionEffect
extends StatModifierEffect

## Stejné jako StatModifierEffect, ale navíc ohlásí "on_lava_decrease" -
## pro itemy typu "+1 common ore KDYŽ klesne láva".

func apply(context: Dictionary) -> void:
	super.apply(context)
	EffectBus.fire("on_lava_decrease", {})
