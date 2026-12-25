extends CharacterBody2D

@onready var sfx_jump: AudioStreamPlayer2D = $sfx_jump

@onready var tilemap: TileMapLayer = get_parent()
@onready var sprite_2d: AnimatedSprite2D = $Sprite2D

@export var projectile_scene: PackedScene


@export var acceleration: float = 1800.0
@export var friction: float = 2200.0
@export var air_acceleration: float = 1200.0
@export var air_friction: float = 900.0

@export var jump_cut_multiplier: float = 0.45   # kolik rychlosti zůstane při puštění skoku brzo
@export var fall_gravity_multiplier: float = 1.7  # pád rychlejší než výstup
@export var low_jump_gravity_multiplier: float = 2.6 # ještě rychlejší pád po "uříznutí" skoku
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12

@onready var sfx_shoot: AudioStreamPlayer2D = $sfx_shoot

var can_shoot: bool = true
var can_dash: bool = false
var is_shooting: bool = false

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0


func _physics_process(delta: float) -> void:
	_update_timers(delta)

	if Input.is_action_pressed("shoot") and can_shoot:
		shoot()

	if is_on_floor():
		can_dash = true

	_apply_gravity(delta)
	_handle_jump()
	_handle_horizontal_movement(delta)

	if Input.is_action_just_pressed("up_dash") and Global.dash and can_dash:
		velocity.y = -Global.dash_velocity
		can_dash = false

	update_animation(Input.get_axis("a", "d"), get_tile_over_player() in Global.ladder_tiles)
	move_and_slide()


func _update_timers(delta: float) -> void:
	# coyote time - grace period po opuštění země
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta

	# jump buffer - zapamatuje si stisk, i když jsi ještě ve vzduchu
	if Input.is_action_just_pressed("w"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer -= delta


func _apply_gravity(delta: float) -> void:
	var gravity: float = get_gravity().y

	if get_tile_over_player() in Global.ladder_tiles and Input.is_action_pressed("w"):
		return # gravitaci na žebříku neaplikujeme (řeší se ve zvláštní větvi)

	if velocity.y < 0 and not Input.is_action_pressed("w"):
		# pustil jsi skok brzo -> uřízni rychlost a padej rychleji
		velocity.y *= jump_cut_multiplier if velocity.y < -jump_cut_multiplier else 1.0
		velocity.y += gravity * low_jump_gravity_multiplier * delta
	elif velocity.y > 0:
		velocity.y += gravity * fall_gravity_multiplier * delta
	else:
		velocity.y += gravity * delta


func _handle_jump() -> void:
	var on_ladder := get_tile_over_player() in Global.ladder_tiles

	if on_ladder and Input.is_action_pressed("w"):
		velocity.y = Global.jump_velocity / 3
		return

	var can_jump := coyote_timer > 0.0 and get_tile_over_player() in Global.background_tiles

	if Input.is_action_pressed("w") and can_jump:
		sfx_jump.play()
		velocity.y = Global.jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0


func _handle_horizontal_movement(delta: float) -> void:
	var direction := Input.get_axis("a", "d")
	var grounded := is_on_floor()

	if direction:
		var accel := acceleration if grounded else air_acceleration
		velocity.x = move_toward(velocity.x, direction * Global.speed, accel * delta)
		sprite_2d.flip_h = direction < 0
	else:
		var fric := friction if grounded else air_friction
		velocity.x = move_toward(velocity.x, 0, fric * delta)


func update_animation(direction: float, on_ladder: bool) -> void:
	var base_state := "idle"

	if on_ladder:
		base_state = "climb"
	elif not is_on_floor() and velocity.y < 0:
		base_state = "jump"
	elif not is_on_floor():
		base_state = "fall"
	elif direction:
		base_state = "walk"

	var anim_name := base_state

	if is_shooting:
		match base_state:
			"walk":
				anim_name = "shoot_walk_left"
				sprite_2d.flip_h = direction > 0
			"jump":
				anim_name = "shoot_jump"
			"fall":
				anim_name = "shoot_fall"
			"climb":
				anim_name = "climb"
			_:
				anim_name = "shoot"
	else:
		if direction:
			sprite_2d.flip_h = direction < 0
		anim_name = "walk_left" if base_state == "walk" else base_state

	if sprite_2d.animation != anim_name:
		sprite_2d.play(anim_name)


func get_tile_over_player() -> Vector2i:
	var tile_pos = tilemap.local_to_map(position)
	return tilemap.get_cell_atlas_coords(tile_pos)

var shoot_animation_time: float = 0.15

func shoot() -> void:
	sfx_shoot.play()
	is_shooting = true
	can_shoot = false

	var projectile = projectile_scene.instantiate()
	projectile.global_position = global_position
	projectile.velocity = (get_global_mouse_position() - global_position).normalized() * Global.projectile_speed

	EffectBus.fire("on_shoot", {"projectile": projectile})

	get_tree().current_scene.add_child(projectile)
	projectile.tilemap = tilemap

	get_tree().create_timer(shoot_animation_time).timeout.connect(func(): is_shooting = false)

	await get_tree().create_timer(Global.shoot_cooldown).timeout
	can_shoot = true
