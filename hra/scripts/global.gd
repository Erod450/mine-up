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
var save_path = "user://variable.save"

var player_to_lava_distance: int



func _ready() -> void:
	load_high_score()
	set_up_silentwolf_leaderboard()
	find_items()

func set_up_silentwolf_leaderboard():
	SilentWolf.configure({
		"api_key": "cKxrGg9B0Gabisdu8S5dh1XxmtAdgwXp8Am5rxPz",
		"game_id": "Mineup!",
		"log_level": 1
	})

	SilentWolf.configure_scores({
		"open_scene_on_close": "res://scenes/MainPage.tscn"
	})

func load_high_score():
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		high_score = file.get_var(high_score)
	else:
		print("failed load")

#xxxxxxxxxxxxxxxxxxx potrebuju tohle jeste vubec??
var base_shoot_cooldown: float = 0.5

#xxxxxxxxxxxxxxxxxxx
var score: int = 0
var speed = 200
var jump_velocity = -350
var dash_velocity = 400
var dash = false

var shoot_cooldown: float = base_shoot_cooldown
var projectile_speed: int = 175

var oxygen: int = 30
var ladder_count: int = 40

var common_ore_count: int = 0
var rare_ore_count: int = 0

var lava_speed_accelerator = 150 # cim mensi tim rychlejsi stoupani 

var normal_lava_speed: float = 1

var lava_y_location: float

var lava_speed_increment: float = 0.1
var oxyore_oxygen_increase: int = 5
var oxyplant_oxygen_increase: int = 15

var oxygen_plant_chance: float = 0.1
var ground_plant_chance: float = 0.75
var roof_plant_chance: float = 0.4

var items_in_inventory: Array[Item] = []

var items: Array[Item] = []

func find_items() -> void:
	var path := "res://item system/tres/items/"
	var dir := DirAccess.open(path)
	if dir == null:
		push_error("find_items: nelze otevřít %s" % path)
		return
	for file_name in dir.get_files():
		var f := file_name.trim_suffix(".remap")
		if f.ends_with(".tres"):
			var res := load(path + f) as Item
			if res:
				items.append(res)
			else:
				push_error("find_items: nelze načíst " + f)

#xxxxxxxxxxxxxxxxxx

func reset_run():
	score = 0
	speed = 200
	jump_velocity = -350
	dash_velocity = 400
	dash = false

	shoot_cooldown = base_shoot_cooldown
	projectile_speed = 175

	oxygen = 30
	ladder_count = 40

	common_ore_count = 0
	rare_ore_count = 0

	lava_speed_accelerator = 150

	normal_lava_speed = 1

	lava_y_location = 0

	lava_speed_increment = 0.1
	oxyore_oxygen_increase = 5
	oxyplant_oxygen_increase= 15

	items_in_inventory = []
