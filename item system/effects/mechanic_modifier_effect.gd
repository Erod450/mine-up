class_name MechanicModifierEffect
extends ItemEffect

@export var mechanic_name: StringName

func apply(context: Dictionary) -> void:
	if not (mechanic_name in Global):
		return

	Global.set(mechanic_name, true)
