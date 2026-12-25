extends Area2D

var velocity: Vector2

var tilemap: TileMapLayer

@onready var mat: ShaderMaterial = $Sprite2D.material.duplicate()
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var particles: GPUParticles2D = $GPUParticles2D
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

func _ready() -> void:
	$Sprite2D.material = mat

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
		destroy()
		return

	if tile_coords.y == tilemap.bottom_edge:
		destroy()
		return

	tilemap.mine_cell_at(tile_coords)
	destroy()

func destroy():
	audio.play()
	set_physics_process(false)
	await destroy_animation()
	queue_free()

func destroy_animation():
	particles.emitting = false
	
	var tween = create_tween()
	tween.tween_method(
		func(value: float): mat.set_shader_parameter("ramp_position", value),
		0.0,
		1.0,
		0.2
	)
	await tween.finished
