extends Node

var _active_items: Array[Item] = []
var _effects_by_trigger: Dictionary = {}

func _ready() -> void:
	Global.stat_changed.connect(_on_global_stat_changed)
 
func _on_global_stat_changed(stat_name: StringName, new_value) -> void:
	fire("on_stat_changed", {"stat_name": stat_name, "new_value": new_value})

#přiřazuje efekty (hodnota v dictionary) v dictionary ke triggeru (klíč v dictionary)
##například efekt "dej 2x víc ore" přiřadí ke triggeru "on_dig"

func register_item(item: Item) -> void:
	if _active_items.has(item):
		return
	_active_items.append(item)

	for effect in item.effects:
		if not _effects_by_trigger.has(effect.trigger):
			_effects_by_trigger[effect.trigger] = []
		_effects_by_trigger[effect.trigger].append(effect)

	fire("on_pickup", {"item": item})

func apply_consumable(item: Item) -> void:
	for effect in item.effects:
		effect.apply({"item": item})

func unregister_item(item: Item) -> void:
	if not _active_items.has(item):
		return
	_active_items.erase(item)

	for effect in item.effects:
		if _effects_by_trigger.has(effect.trigger):
			_effects_by_trigger[effect.trigger].erase(effect)

#podiva se do slovniku, co za trigger se objevil, například "on_dig", a projede vsechny efekty
#ktere byli prirazeny na "on_dig", a následně efekty exekuje (pomoci "apply" funkce v skriptu efektu)
func fire(trigger: StringName, context: Dictionary = {}) -> void:
	if not _effects_by_trigger.has(trigger):
		return
	
	for effect in _effects_by_trigger[trigger]:
		effect.apply(context)

func get_active_items() -> Array[Item]:
	return _active_items
