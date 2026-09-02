class_name StatModifierEffect
extends ItemEffect

@export var stat_name: StringName
@export var amount: float = 0.0

func apply(_context: Dictionary) -> void:
	if not (stat_name in Global):
		push_warning("StatModifierEffect: Global nemá proměnnou '%s'" % stat_name)
		return
	var new_value = Global.get(stat_name) + amount
	Global.set(stat_name, new_value)
	Global.stat_changed.emit()
