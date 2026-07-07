extends CharacterBody2D

@export var speed: float = 165.0

@onready var sprite: Sprite2D = $Sprite2D

const SHEET := preload("res://assets/characters/player_4x4_128.png")
const COLS := 4
const ROWS := 4
const CELL := 128.0
# Rows in the generated sheet: down, left, right, up.
var facing_row := 0
var frame_col := 0
var frame_timer := 0.0
var frame_time := 0.14

func _ready() -> void:
	sprite.texture = SHEET
	sprite.region_enabled = true
	sprite.scale = Vector2(0.72, 0.72)
	_set_frame(0, 0)

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_vector * speed
	move_and_slide()

	if input_vector.length() > 0.01:
		_update_direction(input_vector)
		frame_timer += delta
		if frame_timer >= frame_time:
			frame_timer = 0.0
			frame_col = (frame_col + 1) % COLS
			_set_frame(frame_col, facing_row)
	else:
		frame_timer = 0.0
		frame_col = 0
		_set_frame(frame_col, facing_row)

func _update_direction(input_vector: Vector2) -> void:
	if abs(input_vector.x) > abs(input_vector.y):
		facing_row = 2 if input_vector.x > 0.0 else 1
	else:
		facing_row = 0 if input_vector.y > 0.0 else 3

func _set_frame(col: int, row: int) -> void:
	sprite.region_rect = Rect2(col * CELL, row * CELL, CELL, CELL)
