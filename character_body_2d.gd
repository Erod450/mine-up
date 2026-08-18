extends CharacterBody2D

@onready var tilemap: TileMapLayer = get_parent()

const SPEED = 100.0
const JUMP_VELOCITY = -250.0

var ladder_tile: Vector2i = Vector2i(2, 0) 
var no_tile: Vector2i = Vector2i(-1, -1) 

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_pressed("w") and is_on_floor() and get_tile_under_player() == no_tile:
		velocity.y = JUMP_VELOCITY
		
	elif Input.is_action_pressed("w") and get_tile_under_player() == ladder_tile:
		velocity.y = JUMP_VELOCITY/3

	var direction := Input.get_axis("a", "d")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

func get_tile_under_player() -> Vector2i:
	var tile_pos = tilemap.local_to_map(position)
	var tile_type = tilemap.get_cell_atlas_coords(tile_pos)
	return tile_type
