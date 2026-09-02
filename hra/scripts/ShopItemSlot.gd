class_name ShopItemSlot
extends Area2D

signal purchase_requested(slot: ShopItemSlot, item: Item)
signal player_entered_range(slot: ShopItemSlot)
signal player_exited_range(slot: ShopItemSlot)

@export var item: Item
@export var purchased_modulate: Color = Color(0.5, 0.5, 0.5, 0.6)

var is_purchased: bool = false
var _player_in_range: bool = false

func _ready() -> void:
	print("SLOT ready: ", name, " item=", item)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _unhandled_input(event: InputEvent) -> void:
	if is_purchased or not _player_in_range:
		return
	if event.is_action_pressed("interact"):
		purchase_requested.emit(self, item)
		get_viewport().set_input_as_handled()


func _on_body_entered(body: Node2D) -> void:
	print("body entered: ", body.name, " groups: ", body.get_groups())
	if not body.is_in_group("player"):
		return
	_player_in_range = true
	print("player_in_range = true")
	player_entered_range.emit(self)


func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_in_range = false
	player_exited_range.emit(self)

func mark_purchased() -> void:
	is_purchased = true
	modulate = purchased_modulate
	_player_in_range = false
