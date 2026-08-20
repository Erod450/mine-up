extends TileMapLayer

@export var character_scene: PackedScene
@export var map_width: int = 100
@export var map_height: int = -100
@export var noise_frequency: float = 0.075
@export var noise_lacunarity: float = 1.75
@export var falloff_power: float = -0.19

@export var lava_speed: float = 0.5
@export var lava_speed_increment: float = 0.1

@onready var lava: Area2D = $"../CollisionShape2D"
@onready var lava_timer: Timer = $"../CollisionShape2D/Timer"
@onready var oxygen_label: Label = $"../CanvasLayer/oxygen_label"
@onready var oxygen_timer: Timer = $"../CanvasLayer/Oxygen_timer"

var mining_time: float = 0.5
var oxygen: int = 60

var ore_noise_frequency:float = 0.18
var ore_noise_octave: int = 2

var crystal_tileset_id = 0

##tile types variables
var ground: Vector2i = Vector2i(3, 1)
var ore: Vector2i = Vector2i(-1, -1)
var ladder: Vector2i = Vector2i(9, 3)

var all_cave_tiles: Array[Vector2i]
var ground_tiles: Array[Vector2i]
var crystal_tiles: Array[Vector2i]
##tile types variables

var left_edge: int = 0
var right_edge: int = map_width
var bottom_edge: int = -1
var map_center: int = map_width/2

var noise: FastNoiseLite = FastNoiseLite.new()
var ore_noise: FastNoiseLite = FastNoiseLite.new()

var is_mining: bool = false

func _ready() -> void:
	setup_ui()
	_setup_noise()
	setup_tile_lists()
	setup_ore_noise()
	generate_map()
	spawn_player()

func setup_ui():
	update_oxygen()

func _setup_noise() -> void:
	noise.seed = randi()
	noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	noise.frequency = noise_frequency
	noise.fractal_lacunarity = noise_lacunarity

func setup_ore_noise():
	ore_noise.seed = randi()
	ore_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ore_noise.frequency = ore_noise_frequency
	ore_noise.fractal_octaves = ore_noise_octave

func setup_tile_lists():
	find_custom_data_tiles("crystal_tile", crystal_tiles)
	find_custom_data_tiles("cave_tile", all_cave_tiles)
	find_custom_data_tiles("ground_tile", ground_tiles)
	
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
		for y in range(map_height, 0):
			if tile_exists_xy(x, y):
				cave_tiles.append(Vector2i(x, y))
			build_edges()
	
	set_cells_terrain_connect(cave_tiles, crystal_tileset_id, 0)
	
	for x in range(map_width):
		for y in range(map_height, 0):
			generate_crystals(x, y)
			
			#generate_ores(x, y)

func tile_exists_xy(x, y):
	var coords = Vector2i(x, y)
	
	var falloff_value: float = setup_width_falloff(x)
	
	y *= 2.5
	var noise_xy_value: float = noise.get_noise_2d(x, y)
	y /= 2.5
	
	var end_noise_value = noise_xy_value + falloff_value * falloff_power
	
	return end_noise_value < -0.55

func generate_crystals(x, y):
	var coords = Vector2i(x, y)
	var rndm_chance = randf()
	if get_bottom_side_type(coords) in ground_tiles:
		if rndm_chance <= 0.1:
			var crystal_tile = crystal_tiles.pick_random()
			set_cell(coords, crystal_tileset_id, crystal_tile)
	
func generate_ores(x, y):
	var coords = Vector2i(x, y)
	var oxygen_noise = ore_noise.duplicate()
	var oxygen_noise_xy: float = oxygen_noise.get_noise_2d(x, y)
	
	if oxygen_noise_xy < -0.6 and is_tile_occupied(x, y):
		set_cell(coords, crystal_tileset_id, ore)

func build_edges():
	for x in map_width:
		var coords = Vector2i(x, bottom_edge)
		set_cell(coords, crystal_tileset_id, ground)
	
	for y in range(map_height, 0):
		var coordsL = Vector2i(left_edge, y)
		set_cell(coordsL, crystal_tileset_id, ground)
		var coordsR = Vector2i(right_edge, y)
		set_cell(coordsR, crystal_tileset_id, ground)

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
	
	while is_tile_occupied(spawn_width, spawn_height):
		spawn_width += 1
		
		if spawn_width >= right_edge - 1:
			spawn_width = map_center
			spawn_height -= 1
	
	character.position = map_to_local(Vector2i(spawn_width, spawn_height))
	
	add_child(character)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("lmb"):
		mine_cell()
		build_ladder()

func mine_cell():
	if is_mining:
		return
	
	var coords = get_local_mouse_position()
	var tile_coords = local_to_map(coords)
	var player_tile_coords = local_to_map(get_child(0).position)
	var neighbors_coords: Array[Vector2i] = get_8_neighbors_coords(player_tile_coords)
	
	if tile_coords.x == right_edge-1 or tile_coords.x == left_edge or tile_coords.y == bottom_edge or is_tile_occupied(tile_coords.x, tile_coords.y) == false:
		return
	if tile_coords not in neighbors_coords:
		return
	
	is_mining = true
	await get_tree().create_timer(mining_time).timeout
	
	if not Input.is_action_pressed("lmb"):
		is_mining = false
		return
	
	if get_cell_atlas_coords(tile_coords) == ore:
		oxygen += 5
		update_oxygen()
	
	set_cells_terrain_connect([tile_coords], 0, -1)
	
	is_mining = false

func build_ladder():
	var mouse_coords = get_local_mouse_position()
	var tile_coords = local_to_map(mouse_coords)
	
	if is_tile_occupied(tile_coords.x, tile_coords.y):
		return
	
	if get_bottom_side_type(tile_coords) in all_cave_tiles or get_bottom_side_type(tile_coords) == ladder: # or get_bottom_side_type(tile_coords) == ore:
		set_cell(tile_coords, crystal_tileset_id, ladder)

func get_8_neighbors_coords(tile_coords: Vector2i):
	var neighbors_coords: Array[Vector2i] = []
	#var neighbors_types: Array[Vector2i] = []
	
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
	
func get_bottom_side_type(tile_coords):
	var bottom_coords = get_neighbor_cell(tile_coords, TileSet.CELL_NEIGHBOR_BOTTOM_SIDE)
	var bottom_tile = get_cell_atlas_coords(bottom_coords)
	return bottom_tile

func _on_collision_shape_2d_body_entered(body: Node2D) -> void:
	death(body)

func _on_timer_timeout() -> void:
	lava.position.y -= lava_speed

func death(body):
	body.queue_free()

func _on_oxygen_timer_timeout() -> void:
	oxygen -= 1
	update_oxygen()
	if oxygen <= 0:
		death(get_child(0))
		oxygen_timer.stop()

func update_oxygen():
	oxygen_label.text = str(oxygen)
