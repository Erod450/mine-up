extends TileMapLayer

@export var background_layer: TileMapLayer
@export var ore_layer: TileMapLayer
@export var greenery_layer: TileMapLayer
@export var character_scene: PackedScene

@export var ladder_shop_scene: PackedScene
@export var oxygen_shop_scene: PackedScene
@export var item_shop_scene: PackedScene

@export var plant_mat: ShaderMaterial

var map_height_increment: int = -50
var map_width: int = 50
var map_height: int = map_height_increment
var old_map_height: int = 0
var shop_height: int = 5
var shop_count: int = 0
var shop_pater_indx: int = 0



@export var noise_frequency: float = 0.075
@export var noise_lacunarity: float = 1.75
@export var falloff_power: float = -0.19

@onready var shop_pattern: TileMapPattern = tile_set.get_pattern(shop_pater_indx)
@onready var greenery_shop_pattern: TileMapPattern

@onready var lava: Area2D = $"../CollisionShape2D"
@onready var lava_timer: Timer = $"../CollisionShape2D/Timer"
@onready var oxygen_label: Label = $"../CanvasLayer/oxygen_label"
@onready var meters_label: Label = $"../CanvasLayer/meters_label"
@onready var oxygen_timer: Timer = $"../CanvasLayer/Oxygen_timer"
@onready var commonore_label: Label = $"../CanvasLayer/commonore_label"
@onready var rareore_label: Label = $"../CanvasLayer/rareore_label"
@onready var ladder_label: Label = $"../CanvasLayer/ladder_label"
@onready var player_to_lava_distance_label: Label = $"../CanvasLayer/player_to_lava_distance_label"
@onready var pause_menu: Control = $"../CanvasLayer/pause_menu"
@onready var loading_screen: Control = $"../CanvasLayer/loading_screen"
@onready var paralax_2_material: ShaderMaterial = $"../Node2D/Parallax2D/Paralax2".material
@onready var loading_animation: AnimationPlayer = $"../CanvasLayer/loading_screen/AnimationPlayer"
@onready var loading_color_rect: ColorRect = $"../CanvasLayer/loading_screen/ColorRect"
@onready var canvas_layer: CanvasLayer = $"../CanvasLayer"
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $"../CanvasLayer/pause_menu/AudioStreamPlayer2D"
@onready var ambient_player: AudioStreamPlayer2D = $"../ambient_player"
@onready var sfx_ladder: AudioStreamPlayer2D = $"../sfx_ladder"

var fragile_breaking_time: float = 0.2

var ore_noise_frequency:float = 0.18
var ore_noise_octave: int = 2

var crystal_tileset_id: int = 0

##tile types variables
var ground: Vector2i = Vector2i(3, 1)
##tile types variables

var left_edge: int = 0
var right_edge: int = map_width -1
var bottom_edge: int = -1
var map_center: int = map_width/2

var noise: FastNoiseLite = FastNoiseLite.new()
var ore_noise: FastNoiseLite = FastNoiseLite.new()

var is_mining: bool = false

var meters: int
var player: CharacterBody2D

var lava_speed: float

var in_pause_menu: bool = false
var was_in_shop: bool = false
var shader_transition_running: bool = false

func _process(delta: float) -> void:
	if player == null:
		return
	
	var player_tile_position: Vector2i = local_to_map(to_local(player.global_position))
	meters = int(player_tile_position.y) * -1
	update_meters()
	
	var lava_tile_position: Vector2i = local_to_map(to_local(lava.global_position))
	Global.player_to_lava_distance = (player_tile_position.y - lava_tile_position.y) * -1
	update_player_to_lava_distance_label()
	
	if meters >= (map_height * -1) - 20:
		old_map_height = map_height - shop_height
		map_height += map_height_increment - shop_height
		shop_count += 1
		generate_map()
	
	var lava_speeder: float = float(meters)/Global.lava_speed_accelerator
	lava_speed = Global.normal_lava_speed + lava_speeder
	
	var currently_in_shop = (meters >= (old_map_height * -1) -3 and meters <= (old_map_height * -1) +1)
	
	if currently_in_shop:
		lava_speed = 0
	else:
		lava.position.y = Global.lava_y_location
	
	if currently_in_shop != was_in_shop and not shader_transition_running:
		was_in_shop = currently_in_shop
		shader_transition_running = true
		
		if was_in_shop:
			stop_oxygen_timer()
			await set_shop_shader()
		
		else:
			start_oxygen_timer()
			await unset_shop_shader()
		
		shader_transition_running = false

func _ready() -> void:
	await start_loading_screen()
	
	Global.update_ui.connect(_on_ui_changed)
	setup_greenery_layer()
	setup_material()
	setup_values()
	_setup_noise()
	setup_tile_lists()
	setup_ore_noise()
	await generate_map()
	Global.reset_run()
	update_ui()
	
	end_loading_screen()
	show_canvas_layer()
	
	spawn_player()
	play_music()

func setup_greenery_layer():
	greenery_shop_pattern = greenery_layer.tile_set.get_pattern(shop_pater_indx)

func setup_material():
	plant_mat = plant_mat.duplicate()

func setup_values():
	lava_speed = Global.normal_lava_speed

func update_ui():
	update_oxygen()
	update_meters()
	update_ores_label()
	update_ladder_label()
	update_player_to_lava_distance_label()

func _setup_noise() -> void:
	noise.seed = randi()
	noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	noise.frequency = noise_frequency
	noise.fractal_lacunarity = noise_lacunarity

func setup_ore_noise():
	ore_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ore_noise.frequency = ore_noise_frequency
	ore_noise.fractal_octaves = ore_noise_octave

func setup_tile_lists():
	find_custom_data_tiles("crystal_tile", Global.crystal_tiles)
	find_custom_data_tiles("cave_tile", Global.all_cave_tiles)
	find_custom_data_tiles("ground_tile", Global.ground_tiles)
	find_custom_data_tiles("fragile_tile", Global.fragile_tiles)
	find_custom_data_tiles("ladder_tile", Global.ladder_tiles)
	find_custom_data_tiles("oxygen_plant", Global.oxygen_plants)
	find_custom_data_tiles("roof_plant", Global.roof_plants)
	find_custom_data_tiles("roof_tile", Global.roof_tiles)
	find_custom_data_tiles("ground_plant", Global.ground_plants)
	
	Global.background_tiles = Global.crystal_tiles + Global.oxygen_plants + Global.no_tiles + Global.ground_plants

func find_custom_data_tiles(tile_type, tile_array):
	var source := tile_set.get_source(crystal_tileset_id) as TileSetAtlasSource
	for tile in source.get_tiles_count():
		var atlas_coords: Vector2i = source.get_tile_id(tile)
		var data: TileData = source.get_tile_data(atlas_coords, 0)
		if data and data.get_custom_data(tile_type):
			tile_array.append(atlas_coords)

func generate_map():
	var cave_tiles: Array[Vector2i] = []
	
	for x in range(map_width):
		for y in range(map_height, old_map_height):
			if tile_exists_xy(x,y):
				cave_tiles.append(Vector2i(x, y))
			build_edges()
	
	await place_terrain(cave_tiles)
	
	for x in range(map_width):
		for y in range(map_height, old_map_height):
			generate_plants(x, y)
			generate_ores(x, y)
	
	generate_shop()

func place_terrain(cave_tiles):
	var part_size: int = 750
	for n in range(0, cave_tiles.size(), part_size):
		var cave_list_part = cave_tiles.slice(n, n+part_size)
		set_cells_terrain_connect(cave_list_part, crystal_tileset_id, 0)
		await get_tree().process_frame

func generate_shop():
	var coords = Vector2i(0, old_map_height-1)
	
	add_shop_scene(coords, ladder_shop_scene, Global.shop_ladder_tile)
	add_shop_scene(coords, oxygen_shop_scene, Global.shop_oxygen_tile)
	add_shop_scene(coords, item_shop_scene, Global.shop_item_tile)
	
	clear_greenery_in_pattern(coords, shop_pattern)
	clear_ore_in_pattern(coords, shop_pattern)
	
	set_pattern(coords, shop_pattern)
	set_pattern(coords, greenery_shop_pattern)

func clear_ore_in_pattern(origin: Vector2i, pattern: TileMapPattern):
	var pattern_size = pattern.get_size()
	for x in range(pattern_size.x):
		for y in range(pattern_size.y):
			ore_layer.erase_cell(origin + Vector2i(x, y))

func clear_greenery_in_pattern(origin: Vector2i, pattern: TileMapPattern):
	var pattern_size = pattern.get_size()
	for x in range(pattern_size.x):
		for y in range(pattern_size.y):
			greenery_layer.erase_cell(origin + Vector2i(x, y))

func add_shop_scene(coords, shop_scene, shop_tile):
	var shop_tiles: Array[Vector2i]
	
	for cell in shop_pattern.get_used_cells():
		var cell_type: Vector2i = shop_pattern.get_cell_atlas_coords(cell)
		if cell_type == shop_tile:
			shop_tiles.append(cell + coords)
	
	for slot in shop_tiles:
		var global_coords = map_to_local(slot) 
		var shop = shop_scene.instantiate()
		shop.position = global_coords
		add_child(shop)
	
func tile_exists_xy(x, y):
	var falloff_value: float = setup_width_falloff(x)
	
	y *= 2.5
	var noise_xy_value: float = noise.get_noise_2d(x, y)
	y /= 2.5
	
	var end_noise_value = noise_xy_value + falloff_value * falloff_power
	
	return end_noise_value < -0.55

func generate_crystals(x, y):
	var coords = Vector2i(x, y)
	var rndm_chance = randf()
	if get_bottom_side_type(coords) in Global.ground_tiles:
		if rndm_chance <= 0.1:
			var crystal_tile = Global.crystal_tiles.pick_random()
			set_cell(coords, crystal_tileset_id, crystal_tile)

func generate_plants(x, y):
	generate_oxygen_plants(x, y)
	generate_roof_plants(x, y)
	generate_ground_plants(x, y)
	
	generate_ground_tile_greenery(x, y)

func generate_oxygen_plants(x, y):
	var coords = Vector2i(x, y)
	var rndm_chance = randf()
	if get_bottom_side_type(coords) in Global.ground_tiles and check_space_over(6, coords):
		if rndm_chance <= Global.oxygen_plant_chance:
			var oxygen_plant = Global.oxygen_plants.pick_random()
			set_cell(coords, crystal_tileset_id, oxygen_plant)

func generate_roof_plants(x, y):
	var coords = Vector2i(x, y)
	var rndm_chance = randf()
	if get_top_side_type(coords) in Global.roof_tiles and check_roof_plant_space(coords):
		if rndm_chance <= Global.roof_plant_chance:
			var roof_plant = Global.roof_plants.pick_random()
			set_cell(coords, crystal_tileset_id, roof_plant)

func generate_ground_plants(x, y):
	var coords = Vector2i(x, y)
	var rndm_chance = randf()
	if get_bottom_side_type(coords) in Global.ground_tiles and check_ground_plant_space(coords):
		if rndm_chance <= Global.ground_plant_chance:
			var ground_plant = Global.ground_plants.pick_random()
			set_cell(coords, crystal_tileset_id, ground_plant)

func generate_ores(x, y):
	var ore_tile = Global.ore_tile
	
	#oxyore
	var oxyore_index: int = 0
	var oxyore_chance: float = 0.5
	generate_ore(x, y, oxyore_chance, ore_tile, oxyore_index)
	
	#common ore
	var commonore_index: int = 1
	var commonore_chance: float = 0.55
	generate_ore(x, y, commonore_chance, ore_tile, commonore_index)
	
	##rare ore
	#var rareore_index: int = 2
	#var rareore_chance: float = 0.5
	#generate_ore(x, y, rareore_chance, ore_tile, rareore_index)
	
	#legendary ore
	#var legendaryore_chance: float = 0.7
	#generate_ore(x, y, oxyore_chance, oxyore_tile)

func generate_ore(x, y, ore_chance, ore_tile, ore_index):
	var coords: Vector2i = Vector2i(x, y)
	ore_noise.seed = randi()
	var ore_noise_xy: float = ore_noise.get_noise_2d(x, y)

	if ore_noise_xy < -ore_chance and get_cell_atlas_coords(coords) == Global.black_tile:
		ore_layer.set_cell(coords, crystal_tileset_id, ore_tile, ore_index)

func generate_ground_tile_greenery(x, y):
	var coords = Vector2i(x, y)
	if get_cell_atlas_coords(coords) in Global.ground_tiles:
		greenery_layer.set_cell(coords, crystal_tileset_id, Vector2i(0,0))

func build_background(x,y):
	var random_tile = Global.backgroundLayer_tiles.pick_random()
	background_layer.set_cell(Vector2i(x, y), crystal_tileset_id, random_tile)

func build_edges():
	for x in range(map_width):
		var coords = Vector2i(x, bottom_edge)
		set_cell(coords, crystal_tileset_id, Global.obsidian_tile)
	
	for y in range(map_height, 0):
		var coordsL = Vector2i(left_edge, y)
		set_cell(coordsL, crystal_tileset_id, Global.obsidian_tile)
		var coordsR = Vector2i(right_edge, y)
		set_cell(coordsR, crystal_tileset_id, Global.obsidian_tile)

func setup_width_falloff(x):
	var falloff: float
	
	if x <= map_center:
		falloff = smoothstep(map_center, left_edge, x)
	else:
		falloff = smoothstep(map_center, right_edge, x)
	return(falloff)

func is_tile_occupied(x, y):
	return get_cell_source_id(Vector2i(x, y)) != -1

func spawn_player():
	var spawn_height = -10
	var spawn_width = map_center
	var character = character_scene.instantiate()
	
	while is_tile_occupied(spawn_width, spawn_height) or get_bottom_side_type(Vector2i(spawn_width, spawn_height)) not in Global.ground_tiles:
		spawn_width += 1
		
		if spawn_width >= right_edge - 1:
			spawn_width = map_center
			spawn_height -= 1
	
	character.position = map_to_local(Vector2i(spawn_width, spawn_height))
	
	player = character
	add_child(character)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("lmb"):
		build_ladder()
		
	if event.is_action_pressed("escape_menu"):
		pause_game()

func mine_drops(tile_coords):
	if ore_layer.get_cell_atlas_coords(tile_coords) == Global.ore_tile and ore_layer.get_cell_alternative_tile(tile_coords) == 0:
		Global.oxygen += Global.oxyore_oxygen_increase
		Global.stat_changed.emit("oxygen", Global.oxygen)
		EffectBus.fire("on_oxygen_collect", {"amount": Global.oxyore_oxygen_increase})
		update_oxygen()
	
	if ore_layer.get_cell_atlas_coords(tile_coords) == Global.ore_tile and ore_layer.get_cell_alternative_tile(tile_coords) == 1:
		Global.common_ore_count += 1
		Global.stat_changed.emit("common_ore_count", Global.common_ore_count)
		EffectBus.fire("on_ore_collect")
		update_ores_label()
	
	if ore_layer.get_cell_atlas_coords(tile_coords) == Global.ore_tile and ore_layer.get_cell_alternative_tile(tile_coords) == 2:
		Global.rare_ore_count += 1
		Global.stat_changed.emit("rare_ore_count", Global.rare_ore_count)
		EffectBus.fire("on_ore_collect")
		update_ores_label()
	
	if get_cell_atlas_coords(tile_coords) in Global.oxygen_plants:
		Global.oxygen += Global.oxyplant_oxygen_increase
		Global.stat_changed.emit("oxygen", Global.oxygen)
		EffectBus.fire("on_oxygen_collect", {"amount": Global.oxyore_oxygen_increase})
		update_oxygen()
	
	if get_top_side_type(tile_coords) in Global.fragile_tiles:
		await plant_destroy_shader()
		ground_break_logic(tile_coords)
	
	if get_bottom_side_type(tile_coords) in Global.fragile_tiles and get_bottom_side_type(tile_coords) not in Global.ladder_tiles:
		roof_break_logic(tile_coords)

func build_ladder():
	var mouse_coords = get_local_mouse_position()
	var tile_coords = local_to_map(mouse_coords)
	
	if get_cell_atlas_coords(tile_coords) in Global.roof_plants or get_cell_atlas_coords(tile_coords) in Global.ground_plants:
		pass
	elif is_tile_occupied(tile_coords.x, tile_coords.y):
		return
		
	if Global.ladder_count <= 0:
		return
	
	if get_bottom_side_type(tile_coords) in Global.all_cave_tiles or get_bottom_side_type(tile_coords) in Global.ladder_tiles:
		sfx_ladder.play()
		set_cell(tile_coords, crystal_tileset_id, Global.ladder_tiles.pick_random())
		
		Global.ladder_count -= 1
		Global.stat_changed.emit("ladder_count", Global.ladder_count)
		update_ladder_label()

func get_8_neighbors_coords(tile_coords: Vector2i):
	var neighbors_coords: Array[Vector2i] = []
	
	var directions: Array[TileSet.CellNeighbor] = [
		TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER,
		TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
		TileSet.CELL_NEIGHBOR_BOTTOM_SIDE,
		TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER,
		TileSet.CELL_NEIGHBOR_LEFT_SIDE,
		TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER,
		TileSet.CELL_NEIGHBOR_TOP_SIDE,
		TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER
	]
	for direction in directions: 
		neighbors_coords.append(get_neighbor_cell(tile_coords, direction))
	return neighbors_coords

func ground_break_logic(tile_coords):
	var top_tile = get_top_side_coords(tile_coords)
	erase_cell(top_tile)
	
	var new_top_tile_coords = get_top_side_coords(top_tile)
	var new_top_tile_type = get_cell_atlas_coords(new_top_tile_coords)
	
	while new_top_tile_type in Global.fragile_tiles:
		await get_tree().create_timer(fragile_breaking_time).timeout
		erase_cell(new_top_tile_coords)
		new_top_tile_coords = get_top_side_coords(new_top_tile_coords)
		new_top_tile_type = get_cell_atlas_coords(new_top_tile_coords)

func roof_break_logic(tile_coords):
	var bottom_tile = get_bottom_side_coords(tile_coords)
	erase_cell(bottom_tile)

func check_roof_plant_space(coords):
	var sides_for_no_tiles = [
	TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
	TileSet.CELL_NEIGHBOR_LEFT_SIDE,
	TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_SIDE,
	TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_SIDE,
	]

	var sides_for_cave_tiles = [
	TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER,
	TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER,
	]

	if check_space_under(2, coords) and check_no_space_on_sides(coords, sides_for_no_tiles) and check_cave_tiles_on_sides(coords, sides_for_cave_tiles):
		return true
	return false

func check_ground_plant_space(coords):
	var sides_for_no_tiles = [
	TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
	TileSet.CELL_NEIGHBOR_LEFT_SIDE,
	TileSet.CELL_NEIGHBOR_TOP_LEFT_SIDE,
	TileSet.CELL_NEIGHBOR_TOP_RIGHT_SIDE,
	]
	
	var sides_for_cave_tiles = [
	TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER,
	TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER,
	]
	if check_space_over(2, coords) and check_no_space_on_sides(coords, sides_for_no_tiles) and check_cave_tiles_on_sides(coords, sides_for_cave_tiles):
		return true
	return false

func check_no_space_on_sides(tile_coords, sides) -> bool:
	for side in sides:
		var neighbor = get_neighbor_cell(tile_coords, side)
		var neighbor_type = get_cell_atlas_coords(neighbor)
		if neighbor_type not in Global.no_tiles:
			return false
	return true

func check_cave_tiles_on_sides(tile_coords, sides) -> bool:
	for side in sides:
		var neighbor = get_neighbor_cell(tile_coords, side)
		var neighbor_type = get_cell_atlas_coords(neighbor)
		if neighbor_type in Global.no_tiles:
			return false
	return true

func get_bottom_side_type(tile_coords):
	var bottom_coords = get_bottom_side_coords(tile_coords)
	var bottom_tile = get_cell_atlas_coords(bottom_coords)
	return bottom_tile

func get_top_side_type(tile_coords):
	var top_coords = get_top_side_coords(tile_coords)
	var top_tile = get_cell_atlas_coords(top_coords)
	return top_tile

func get_bottom_side_coords(tile_coords):
	var bottom_coords = get_neighbor_cell(tile_coords, TileSet.CELL_NEIGHBOR_BOTTOM_SIDE)
	return bottom_coords

func get_top_side_coords(tile_coords):
	var top_coords = get_neighbor_cell(tile_coords, TileSet.CELL_NEIGHBOR_TOP_SIDE)
	return top_coords

func get_right_side_coords(tile_coords):
	var right_coords = get_neighbor_cell(tile_coords, TileSet.CELL_NEIGHBOR_RIGHT_SIDE)
	return right_coords

func get_left_side_coords(tile_coords):
	var left_coords = get_neighbor_cell(tile_coords, TileSet.CELL_NEIGHBOR_LEFT_SIDE)
	return left_coords

func _on_collision_shape_2d_body_entered(body: Node2D) -> void:
	death(body)

func check_space_over(tile_count, tile_coords):
	for i in range(tile_count):
		if get_top_side_type(tile_coords) not in Global.no_tiles:
			return false
		tile_coords = get_top_side_coords(tile_coords)
	return true

func check_space_under(tile_count, tile_coords):
	for i in range(tile_count):
		if get_bottom_side_type(tile_coords) not in Global.no_tiles:
			return false
		tile_coords = get_bottom_side_coords(tile_coords)
	return true

func _on_timer_timeout() -> void:
	Global.lava_y_location -= lava_speed

func death(body):
	set_high_score()
	
	Global.score = meters
	
	if body != null:
		body.queue_free()
	
	#get_tree().reload_current_scene()
	get_tree().change_scene_to_file("res://hra/scenes/highscore_menu.tscn")

func _on_oxygen_timer_timeout() -> void:
	Global.oxygen -= 1
	Global.stat_changed.emit("oxygen", Global.oxygen)
	update_oxygen()
	
	if Global.oxygen <= 0:
		death(player)
		oxygen_timer.stop()

func update_oxygen():
	oxygen_label.text = str(Global.oxygen)

func update_meters():
	meters_label.text = str(meters) + "m"

func update_ores_label():
	commonore_label_update()
	rareore_label_update()

func commonore_label_update():
	commonore_label.text = str(Global.common_ore_count)

func rareore_label_update():
	rareore_label.text = str(Global.rare_ore_count)

func update_ladder_label():
	ladder_label.text = str(Global.ladder_count)

func mine_cell_at(tile_coords: Vector2i) -> void:
	mine_drops(tile_coords)
	set_cells_terrain_connect([tile_coords], 0, -1)
	ore_layer.erase_cell(tile_coords)
	greenery_layer.erase_cell(tile_coords)

func _on_ui_changed():
	update_ui()

func save_high_score():
	var file = FileAccess.open(Global.save_path, FileAccess.WRITE)
	file.store_var(Global.high_score)

func set_high_score():
	if meters > Global.high_score:
		Global.high_score = meters
		save_high_score()

func update_player_to_lava_distance_label():
	player_to_lava_distance_label.text = str(Global.player_to_lava_distance) + "m"

func pause_game():
	in_pause_menu = true
	pause_menu.show()
	loading_animation.play("pause_menu")
	await loading_animation.animation_finished
	get_tree().paused = true

func resume_game():
	in_pause_menu = false
	get_tree().paused = false
	loading_animation.play_backwards("pause_menu")
	await loading_animation.animation_finished
	pause_menu.hide()


func _on_main_menu_pressed() -> void:
	resume_game()

func _on_main_menu_2_pressed() -> void:
	resume_game()
	get_tree().change_scene_to_file("res://hra/scenes/main_menu.tscn")
	

func start_loading_screen() -> void:
	loading_screen.show()
	loading_animation.play("loading")
	await loading_animation.animation_finished

func end_loading_screen() -> void:
	await get_tree().create_timer(0.2).timeout
	loading_color_rect.hide()
	loading_animation.play_backwards("loading")
	await loading_animation.animation_finished
	loading_screen.hide()

func set_shop_shader():
	var tween = create_tween()
	tween.tween_method(
		func(value): paralax_2_material.set_shader_parameter("strength", value),
		0.002,
		0.25,
		1.0
	)
	await tween.finished

func unset_shop_shader():
	var tween = create_tween()
	tween.tween_method(
		func(value): paralax_2_material.set_shader_parameter("strength", value),
		0.25,
		0.002,
		1.0
	)
	await tween.finished

func plant_destroy_shader():
	pass

func stop_oxygen_timer():
	oxygen_timer.stop()

func start_oxygen_timer():
	oxygen_timer.start()

func show_canvas_layer():
	#tohle je hřích
	ladder_label.show()
	oxygen_label.show()
	meters_label.show()
	commonore_label.show()
	player_to_lava_distance_label.show()
	$"../CanvasLayer/Zebriky".show()
	$"../CanvasLayer/KVode".show()
	$"../CanvasLayer/Vyska".show()
	$"../CanvasLayer/ZnakDolaru".show()
	$"../CanvasLayer/O2".show()

func play_music():
	ambient_player.play()
