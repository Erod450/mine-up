class_name StatModifierEffect
extends ItemEffect

@export var stat_name: StringName  # "max_oxygen", "ladder_count", ...
@export var amount: float = 0.0

func apply(context: Dictionary) -> void:
	var run_state = context.get("run_state")
	if run_state == null:
		push_warning("StatModifierEffect: context postrádá 'run_state'")
		return
	run_state.modify_stat(stat_name, amount)
