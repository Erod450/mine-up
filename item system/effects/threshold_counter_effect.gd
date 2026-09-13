class_name ThresholdCounterEffect
extends ItemEffect

## Pro itemy typu "ZA KAŽDÝCH X [něco] -> +Y [jiný stat]".
## Sleduje context[watch_key] == watch_value (nech watch_key prázdné, pokud
## filtr nepotřebuješ, např. u obecného počítání bez rozlišení typu),
## sčítá context[amount_key] (default 1), a po každém překročení threshold
## aplikuje bonus_amount na bonus_stat.
##
## POZOR: tenhle efekt má vlastní stav (_counter). Aby se nesdílel mezi runy/
## kopiemi itemu, MUSÍ se Item při pickupu duplikovat (item.duplicate(true))
## před registrací v EffectBus - viz README.

@export var watch_key: String = "ore_type"
@export var watch_value: String = "common"
@export var amount_key: String = "amount"
@export var threshold: int = 10
@export var bonus_stat: StringName
@export var bonus_amount: float = 1.0

var _counter: int = 0

func apply(context: Dictionary) -> void:
	if watch_key != "" and context.get(watch_key) != watch_value:
		return

	var amount: int = context.get(amount_key, 1)
	_counter += amount

	while _counter >= threshold:
		_counter -= threshold
		if bonus_stat in Global:
			var new_value = Global.get(bonus_stat) + bonus_amount
			Global.set(bonus_stat, new_value)
			Global.stat_changed.emit(bonus_stat, new_value)
