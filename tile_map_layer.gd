extends TileMapLayer

@export var character_scene: PackedScene
@export var map_width: int = 100
@export var map_height: int = -100
@export var noise_frequency: float = 0.1
@export var falloff_power: float = -0.2

@export var lava_speed = 0.5
@export var lava_speed_increment = 0.1

@onready var lava: Area2D = $"../CollisionShape2D"
@onready var lava_timer: Timer = $"../CollisionShape2D/Timer"

var atls_id = 0
var ground: Vector2i = Vector2i(0, 0)
var ore: Vector2i = Vector2i(1, 0)
var support: Vector2i = Vector2i(2, 0)

var left_edge: int = 0
var right_edge: int = map_width
var map_center: int = map_width/2

var noise: FastNoiseLite = FastNoiseLite.new()

var is_mining: bool = false

func _ready() -> void:
	_setup_noise()
	generate_map()
	spawn_player()

func _setup_noise() -> void:
	noise.seed = randi()
	noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	noise.frequency = noise_frequency

func generate_map():
	for x in range(map_width):
		for y in range(map_height, 0):
			set_noise_xy(x, y)
	
	for x in range(map_width):
		for y in range(map_height, 0):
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

func spawn_player():
	var spawn_height = -5
	var spawn_width = map_center
	var character = character_scene.instantiate()
	
	while is_tile_occupied(spawn_width, spawn_height):
		spawn_width += 1
		
		if spawn_width >= left_edge - 1:
			spawn_width = map_center
			spawn_height -= 1
	
	character.position = map_to_local(Vector2i(spawn_width, spawn_height))
	
	add_child(character)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("lmb"):
		mine_cell()
		build_cell()

func mine_cell():
	if is_mining:
		return
	
	var coords = get_local_mouse_position()
	var tile_coords = local_to_map(coords)

	if tile_coords.x == right_edge-1 or tile_coords.x == left_edge or is_tile_occupied(tile_coords.x, tile_coords.y) == false:
		return
	
	is_mining = true
	await get_tree().create_timer(0.5).timeout
	
	if not Input.is_action_pressed("lmb"):
		is_mining = false
		return
	
	erase_cell(tile_coords)
	is_mining = false

func build_cell():
	var coords = get_local_mouse_position()
	var tile_coords = local_to_map(coords)
	
	if is_tile_occupied(tile_coords.x, tile_coords.y):
		return
	
	set_cell(tile_coords, atls_id, support)

func _on_collision_shape_2d_body_entered(body: Node2D) -> void:
	death(body)

func _on_timer_timeout() -> void:
	lava.position.y -= lava_speed

func death(body):
	print("umřel jsem")
	body.queue_free()
