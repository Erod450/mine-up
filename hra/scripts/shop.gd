class_name Shop
extends Node2D

func _ready() -> void:
	for slot in find_children("*", "ShopItemSlot", true, false):
		slot.purchase_requested.connect(_on_purchase_requested)


func _on_purchase_requested(slot: ShopItemSlot, item: Item) -> void:
	if item == null:
		push_warning("Shop: slot nemá nastavený item")
		return

	if Global.common_ore_count < item.price:
		# sem časem: feedback hráči (zvuk, shake, "not enough ore" popup)
		return

	Global.common_ore_count -= item.price
	EffectBus.register_item(item)
	slot.mark_purchased()
