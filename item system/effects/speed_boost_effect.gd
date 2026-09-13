class_name SpeedBoostEffect
extends StatModifierEffect

## Stejné jako StatModifierEffect, ale navíc ohlásí "on_speed_upgrade" -
## pro itemy typu "+1 common ore KDYŽ zvýším rychlost".
## Používej jen na JEDNODUCHÉ +shooting/+movement itemy (base, on_pickup),
## ne na podmíněné/threshold verze - ať se combo web zbytečně neřetězí.

func apply(context: Dictionary) -> void:
	super.apply(context)
	EffectBus.fire("on_speed_upgrade", {})
