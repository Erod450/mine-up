class_name Shop
extends Node2D

func _ready() -> void:
	for slot in find_children("*", "ShopItemSlot", true, false):
		slot.purchase_requested.connect(_on_purchase_requested)

func _on_purchase_requested(slot: ShopItemSlot, item: Item) -> void:
	if item == null:
		push_warning("Shop: slot nemá nastavený item")
		return

	if Global.common_ore_count < item.price: return
	
	if item in Global.items_in_inventory: return
	
	Global.items_in_inventory.append(item)
	Global.items.erase(item)
	Global.common_ore_count -= item.price
	
	if item.is_consumable:
		EffectBus.apply_consumable(item)
	else:
		EffectBus.register_item(item)
	slot.mark_purchased()
	
	Global.stat_changed.emit("common_ore_count", Global.common_ore_count)
	Global.update_ui.emit()
