class_name StatPercentModifierEffect
extends ItemEffect

@export var stat_name: StringName
@export var percent_amount: float = 0.0

func apply(context: Dictionary) -> void:
	if not (stat_name in Global):
		return

	var current: float = Global.get(stat_name)
	var new_value: float = current * (1.0 + percent_amount / 100.0)
	Global.set(stat_name, new_value)
	Global.stat_changed.emit(stat_name, new_value)
