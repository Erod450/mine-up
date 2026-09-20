extends Area2D

var velocity: Vector2

var tilemap: TileMapLayer

func _physics_process(delta: float) -> void:
	position += velocity * delta
	_check_tile_hit()

func _check_tile_hit() -> void:
	var tile_coords = tilemap.local_to_map(tilemap.to_local(global_position))

	if not tilemap.is_tile_occupied(tile_coords.x, tile_coords.y):
		return

	var tile_type = tilemap.get_cell_atlas_coords(tile_coords)

	if tile_type in Global.ladder_tiles:
		return

	if tile_type == Global.obsidian_tile:
		queue_free()
		return

	if tile_coords.y == tilemap.bottom_edge:
		queue_free()
		return

	tilemap.mine_cell_at(tile_coords)
	queue_free()
