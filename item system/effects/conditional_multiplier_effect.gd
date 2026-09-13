class_name ConditionalMultiplierEffect
extends ItemEffect

## Pro itemy typu "x2 [ore] [KDYŽ podmínka]". Na triggeru (typicky
## "on_ore_collect") zkontroluje context[watch_key] == watch_value,
## volitelně i podmínku (use_condition + condition_stat <= condition_max),
## a pokud sedí, přidá bonus_stat += context[amount_key] * (multiplier - 1).
## Tzn. multiplier = 2.0 zdvojnásobí konkrétní pickup, ne celkovou zásobu.

@export var watch_key: String = "ore_type"
@export var watch_value: String = "common"
@export var amount_key: String = "amount"
@export var bonus_stat: StringName
@export var multiplier: float = 2.0

@export var use_condition: bool = false
@export var condition_stat: StringName
@export var condition_max: float = 15.0 ## podmínka: condition_stat <= condition_max

func apply(context: Dictionary) -> void:
	if watch_key != "" and context.get(watch_key) != watch_value:
		return
	if use_condition:
		if not (condition_stat in Global):
			return
		if Global.get(condition_stat) > condition_max:
			return

	var amount: float = context.get(amount_key, 0.0)
	var bonus: float = amount * (multiplier - 1.0)
	if bonus == 0.0 or not (bonus_stat in Global):
		return

	var new_value = Global.get(bonus_stat) + bonus
	Global.set(bonus_stat, new_value)
	Global.stat_changed.emit(bonus_stat, new_value)
