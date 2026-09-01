class_name ShopItemSlot
extends Area2D

signal purchase_requested(slot: ShopItemSlot, item: Item)

@export var item: Item
@export var purchased_modulate: Color = Color(0.5, 0.5, 0.5, 0.6)

var is_purchased: bool = false


func _ready() -> void:
	input_event.connect(_on_input_event)
	input_pickable = true


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if is_purchased:
		return
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		purchase_requested.emit(self, item)


func mark_purchased() -> void:
	is_purchased = true

	modulate = purchased_modulate
	input_pickable = false
