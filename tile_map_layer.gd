extends TileMapLayer

@export var map_width: int = 50
@export var map_height: int = 100
@export var noise_frequency: float = 0.15
@export var falloff_power: float = -0.2

var atls_id = 0
var ground: Vector2i = Vector2i(0, 0)
var ore: Vector2i = Vector2i(1, 0)

var left_edge: int = 0
var right_edge: int = map_width
var map_center: int = map_width/2

var noise: FastNoiseLite = FastNoiseLite.new()

func _ready() -> void:
	print(map_center)
	_setup_noise()
	generate_map()

func _setup_noise() -> void:
	noise.seed = randi()
	noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	noise.frequency = noise_frequency

func generate_map():
	for x in range(map_width):
		for y in range(map_height):
			set_noise_xy(x, y)
	
	for x in range(map_width):
		for y in range(map_height):
			generate_ores(x, y)

func set_noise_xy(x, y):
	var coords = Vector2i(x, y)
	
	var falloff_value: float = setup_width_falloff(x)
	var noise_xy_value: float = noise.get_noise_2d(x, y)
	
	var end_noise_value = noise_xy_value + falloff_value * falloff_power
	
	#cavern generation
	if end_noise_value < -0.5:
		set_cell(coords, atls_id, ground)

func generate_ores(x, y):
	var coords = Vector2i(x, y)
	var chance_number = randf()
	
	if chance_number < 0.05 and is_tile_occupied(x, y):
		set_cell(coords, atls_id, ore)

func setup_width_falloff(x):
	var falloff: float
	
	if x <= map_center:
		falloff = smoothstep(map_center, left_edge, x)
	else:
		falloff = smoothstep(map_center, right_edge, x)
	return(falloff)

func is_tile_occupied(x, y):
	return get_cell_source_id(Vector2i(x, y)) != -1
