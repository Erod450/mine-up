class_name Item
extends Resource

@export var item_name: String
@export var icon: Texture2D
@export var description: String
@export var price: int
@export var rarity: int = 0

@export var is_consumable: bool = false

@export var effects: Array[ItemEffect] = []
