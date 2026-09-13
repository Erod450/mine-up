extends Node

signal stat_changed()
signal update_ui()

var all_cave_tiles: Array[Vector2i]
var ground_tiles: Array[Vector2i]
var roof_tiles: Array[Vector2i]
var crystal_tiles: Array[Vector2i]
var fragile_tiles: Array[Vector2i]
var ladder_tiles: Array[Vector2i]
var oxygen_plants: Array[Vector2i]
var roof_plants: Array[Vector2i]
var ground_plants: Array[Vector2i]

var backgroundLayer_tiles: Array[Vector2i] = [Vector2i(8, 6), Vector2i(10, 6)]

var black_tile: Vector2i = Vector2i(3, 1)
var obsidian_tile:Vector2i = Vector2i(0,30)

var ore_tile: Vector2i = Vector2i(0, 0)
var oxyore_tile: Vector2i = Vector2i(0, 0)

#var commonore_tile: Vector2i = Vector2i(0, 0)
#var rareore_tile: Vector2i = Vector2i(0, 0)
#var legendaryore_tile: Vector2i = Vector2i(0, 0)

var no_tiles: Array[Vector2i] = [Vector2i(-1, -1)]

var shop_ladder_tile: Vector2i = Vector2i(2,6)
var shop_oxygen_tile: Vector2i = Vector2i(3,6)
var shop_item_tile: Vector2i = Vector2i(4,6)

var background_tiles: Array[Vector2i]

var high_score: int

#xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx#xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx#
var base_shoot_cooldown: float = 0.5
#xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx#xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx#
var speed = 200
var jump_velocity = -350

var shoot_cooldown: float = base_shoot_cooldown
var projectile_speed: int = 175

var oxygen: int = 60
var ladder_count: int = 40

var common_ore_count: int = 0
var rare_ore_count: int = 0

var normal_lava_speed: float = 0.75

var lava_y_location: float

var lava_speed_increment: float = 0.1
var oxyore_oxygen_increase: int = 15
var oxyplant_oxygen_increase: int = 15

var test_stat: int = 0

var items: Array[Item] = []

func _ready() -> void:
	var dir := DirAccess.open("res://item system/tres/items/")
	for file_name in dir.get_files():
		if file_name.ends_with(".tres"):
			items.append(load("res://item system/tres/items/" + file_name))

var items_in_inventory: Array[Item] = []
