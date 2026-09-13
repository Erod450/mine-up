class_name ConditionalActiveModifierEffect
extends ItemEffect

## Pro itemy typu "KDYŽ [stat] <= X -> +Y [jiný stat]" jako TRVALÝ toggle:
## dokud watch_stat splňuje podmínku, bonus_stat má navíc bonus_amount.
## Jakmile podmínka přestane platit, bonus se zase odebere.
##
## Ignoruje hodnotu z contextu a čte watch_stat vždy přímo z Global - funguje
## tak spolehlivě na jakémkoliv triggeru, který se "dost často" pálí
## (on_oxygen_tick pro kyslík, on_stat_changed pro věci měněné itemy/hrou).
##
## POZOR: má vlastní stav (_is_active) - Item musí být při pickupu
## duplikovaný (item.duplicate(true)), viz README.

enum Comparison { LESS_EQUAL, GREATER_EQUAL, LESS, GREATER }

@export var watch_stat: StringName
@export var comparison: Comparison = Comparison.LESS_EQUAL
@export var threshold: float = 15.0
@export var bonus_stat: StringName
@export var bonus_amount: float = 2.0

var _is_active: bool = false

func apply(context: Dictionary) -> void:
	# Pokud přijde context z on_stat_changed a je pro jiný stat, ignoruj.
	if context.has("stat_name") and context.get("stat_name") != watch_stat:
		return
	if not (watch_stat in Global):
		return

	var current_value = Global.get(watch_stat)
	var condition_met := _check_condition(current_value)

	if condition_met and not _is_active:
		_is_active = true
		_apply_bonus(bonus_amount)
	elif not condition_met and _is_active:
		_is_active = false
		_apply_bonus(-bonus_amount)

func _check_condition(value: float) -> bool:
	match comparison:
		Comparison.LESS_EQUAL:
			return value <= threshold
		Comparison.GREATER_EQUAL:
			return value >= threshold
		Comparison.LESS:
			return value < threshold
		Comparison.GREATER:
			return value > threshold
	return false

func _apply_bonus(delta: float) -> void:
	if bonus_stat in Global:
		var new_value = Global.get(bonus_stat) + delta
		Global.set(bonus_stat, new_value)
		Global.stat_changed.emit(bonus_stat, new_value)
