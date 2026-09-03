extends Camera2D

#func _ready() -> void:
	#limit_left = 0
	#limit_right = 50 * 32

#@export var speed: float = 400.0
#@export var speed_fast: float = 1000.0
#@export var zoom_speed: float = 0.1
#@export var min_zoom: float = 0.2
#@export var max_zoom: float = 5.0
#
#func _process(delta: float) -> void:
	#var input_dir := Vector2.ZERO
	#input_dir.x = Input.get_axis("ui_left", "ui_right")
	#input_dir.y = Input.get_axis("ui_up", "ui_down")
#
	## WASD fallback, kdyby ui_* akce nebyly namapované na WASD
	#if Input.is_key_pressed(KEY_A):
		#input_dir.x -= 1.0
	#if Input.is_key_pressed(KEY_D):
		#input_dir.x += 1.0
	#if Input.is_key_pressed(KEY_W):
		#input_dir.y -= 1.0
	#if Input.is_key_pressed(KEY_S):
		#input_dir.y += 1.0
#
	#input_dir = input_dir.normalized()
#
	#var current_speed := speed_fast if Input.is_key_pressed(KEY_SHIFT) else speed
	#position += input_dir * current_speed * delta / zoom.x
#
	## Zoom kolečkem myši
	#if Input.is_action_just_released("ui_up") or Input.is_key_pressed(KEY_E):
		#zoom = (zoom + Vector2.ONE * zoom_speed).clamp(Vector2.ONE * min_zoom, Vector2.ONE * max_zoom)
	#if Input.is_action_just_released("ui_down") or Input.is_key_pressed(KEY_Q):
		#zoom = (zoom - Vector2.ONE * zoom_speed).clamp(Vector2.ONE * min_zoom, Vector2.ONE * max_zoom)
#
#func _unhandled_input(event: InputEvent) -> void:
	#if event is InputEventMouseButton:
		#if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			#zoom = (zoom + Vector2.ONE * zoom_speed).clamp(Vector2.ONE * min_zoom, Vector2.ONE * max_zoom)
		#elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			#zoom = (zoom - Vector2.ONE * zoom_speed).clamp(Vector2.ONE * min_zoom, Vector2.ONE * max_zoom)
