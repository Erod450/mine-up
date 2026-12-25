class_name ShopItemSlot
extends Area2D

signal purchase_requested(slot: ShopItemSlot, item: Item)
signal player_entered_range(slot: ShopItemSlot)
signal player_exited_range(slot: ShopItemSlot)

@export var static_shop: bool
@export var static_item: Item
@export var purchased_modulate: Color = Color(0.5, 0.5, 0.5, 0.6)
@onready var shop_ui_animation: AnimationPlayer = $shop_ui_animation
var item: Item

var is_purchased: bool = false
var _player_in_range: bool = false

@onready var img: TextureRect = $TextureRect

var anim: AnimationPlayer

func _ready() -> void:
	anim = get_tree().get_first_node_in_group("anim_player") as AnimationPlayer
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	check_static_shop()

func check_static_shop():
	if static_shop:
		item = static_item
	else: 
		select_random_item()

func select_random_item():
	item = Global.items.pick_random()
	set_item_texture()

func _unhandled_input(event: InputEvent) -> void:
	if is_purchased or not _player_in_range:
		return
	if event.is_action_pressed("interact"):
		purchase_requested.emit(self, item)
		get_viewport().set_input_as_handled()

func _on_body_entered(body: Node2D) -> void:
	_player_in_range = true
	player_entered_range.emit(self)
	
	show_item_name_on_screen()

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_player_in_range = false
	player_exited_range.emit(self)
	
	hide_item_name_on_screen()

func mark_purchased() -> void:
	is_purchased = true
	modulate = purchased_modulate
	_player_in_range = false

func set_item_texture():
	img.texture = item.icon

func show_item_name_on_screen():
	print("[Slot] show: item=", item, " label=", get_tree().get_first_node_in_group("item_label"), " anim=", anim)
	var label := get_tree().get_first_node_in_group("item_label") as Label
	label.text = item.item_name
	label.show()
	
	var desc_label := get_tree().get_first_node_in_group("desc_label") as Label
	desc_label.text = item.description
	desc_label.show()
	
	var item_show := get_tree().get_first_node_in_group("item_show") as NinePatchRect
	item_show.show()
	
	var price_label := get_tree().get_first_node_in_group("price_label") as Label
	price_label.text = str(item.price) + " $ - press \"E\" to buy"
	price_label.show()
	
	anim.play("jump")
	print("item_show: visible_in_tree=", item_show.is_visible_in_tree(), " pos=", item_show.global_position, " size=", item_show.size, " texture=", item_show.texture)
	print("viewport=", get_viewport_rect().size, " icon=", item.icon, " img.texture=", img.texture, " img.visible_in_tree=", img.is_visible_in_tree())

func hide_item_name_on_screen():
	anim.play_backwards("jump")
	await anim.animation_finished
	get_tree().get_first_node_in_group("item_label").hide()
	get_tree().get_first_node_in_group("desc_label").hide()
	get_tree().get_first_node_in_group("price_label").hide()
	get_tree().get_first_node_in_group("item_show").hide()
