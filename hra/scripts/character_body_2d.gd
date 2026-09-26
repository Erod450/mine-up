extends CharacterBody2D

@onready var tilemap: TileMapLayer = get_parent()
@onready var sprite_2d: AnimatedSprite2D = $Sprite2D

@export var projectile_scene: PackedScene
var can_shoot: bool = true
var can_dash: bool = false



func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("shoot") and can_shoot:
		shoot()
	
	if is_on_floor():
		can_dash = true
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		sprite_2d.play("fall")

	if Input.is_action_pressed("w") and is_on_floor() and get_tile_over_player() in Global.background_tiles:
		velocity.y = Global.jump_velocity
	
	elif Input.is_action_pressed("w") and get_tile_over_player() in Global.ladder_tiles:
		velocity.y = Global.jump_velocity/3
		sprite_2d.play("idle")
	
	var direction := Input.get_axis("a", "d")
	if direction: 
		velocity.x = direction * Global.speed
		sprite_2d.play("walk_left")
		sprite_2d.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, Global.speed)
		sprite_2d.play("idle")
		
	
	if Input.is_action_just_pressed("up_dash") and Global.dash and can_dash:
		velocity.y = -Global.dash_velocity
		can_dash = false

	move_and_slide()

func get_tile_over_player() -> Vector2i:
	var tile_pos = tilemap.local_to_map(position)
	var tile_type = tilemap.get_cell_atlas_coords(tile_pos)
	return tile_type

func shoot():
	can_shoot = false

	var projectile = projectile_scene.instantiate()
	
	projectile.global_position = global_position
	projectile.velocity = (get_global_mouse_position() - global_position).normalized() * Global.projectile_speed
	
	EffectBus.fire("on_shoot", {"projectile": projectile})
	
	get_tree().current_scene.add_child(projectile)
	projectile.tilemap = tilemap
	await get_tree().create_timer(Global.shoot_cooldown).timeout
	
	can_shoot = true
