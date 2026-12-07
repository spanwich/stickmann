extends Node2D

const PLAYER_SCENE := preload("res://scenes/Player.tscn")
const TILE_SIZE := 64

# Tile atlas coordinates in res://assets/tiles/house_tileset.tres (source 0)
const T_WOOD_FLOOR := Vector2i(0, 0)
const T_HALL_FLOOR := Vector2i(1, 0)
const T_STONE_FLOOR := Vector2i(2, 0)
const T_SPLIT_STONE_HALL := Vector2i(3, 0)
const T_SPLIT_HALL_WOOD := Vector2i(4, 0)
const T_PORCH_MAT := Vector2i(5, 0)
const T_THRESH_H_WS := Vector2i(6, 0)
const T_THRESH_H_WW := Vector2i(7, 0)

const T_THRESH_V_WW := Vector2i(0, 3)
const T_THRESH_V_SH := Vector2i(1, 3)
const T_THRESH_V_HW := Vector2i(2, 3)

const T_WALL_FACE := Vector2i(0, 1)
const T_WALL_WIN_BLUE := Vector2i(1, 1)
const T_WALL_WIN_GREEN := Vector2i(2, 1)
const T_WALL_JAMB_R := Vector2i(3, 1)
const T_WALL_JAMB_L := Vector2i(4, 1)
const T_WALL_CORNER_TL := Vector2i(5, 1)
const T_WALL_CORNER_TR := Vector2i(6, 1)
const T_WALL_PILLAR_T := Vector2i(7, 1)

const T_EXT_SOUTH := Vector2i(0, 2)
const T_EXT_WIN := Vector2i(1, 2)
const T_EXT_DOOR := Vector2i(2, 2)
const T_WALL_OUTER_L := Vector2i(3, 2)
const T_WALL_OUTER_R := Vector2i(4, 2)
const T_WALL_INNER_V := Vector2i(5, 2)
const T_EXT_CORNER_BL := Vector2i(6, 2)
const T_EXT_CORNER_BR := Vector2i(7, 2)

@onready var floor_layer: TileMapLayer = $FloorLayer
@onready var wall_layer: TileMapLayer = $WallLayer
@onready var props_layer: Node2D = $PropsLayer

func _ready() -> void:
	_ensure_input_actions()
	RenderingServer.set_default_clear_color(Color(0.051, 0.051, 0.063))
	if floor_layer.get_used_cells().is_empty() and wall_layer.get_used_cells().is_empty():
		populate_empty_house(floor_layer, wall_layer)
	_ensure_player()
	_add_ui()

static func populate_empty_house(floors: TileMapLayer, walls: TileMapLayer) -> void:
	floors.clear()
	walls.clear()

	# 21x16 house grid (1344x1024 px at 64px/tile):
	# - Upper-left  (cols 1..7,  rows 1..6):  Bedroom (wood floor)
	# - Upper-right (cols 9..19, rows 1..6):  Living room (wood floor)
	# - Lower-left  (cols 1..7,  rows 8..13): Kitchen (stone floor)
	# - Center      (cols 9..11, rows 7..13): Central hallway (golden planks)
	# - Lower-right (cols 13..19, rows 8..13): Study (wood floor)

	# --- FLOOR LAYER (walkable, no collision) ---
	for y in range(1, 14):
		for x in range(1, 20):
			if y <= 6:
				if x == 8 and y == 5:
					floors.set_cell(Vector2i(x, y), 0, T_THRESH_V_WW)
				else:
					floors.set_cell(Vector2i(x, y), 0, T_WOOD_FLOOR)
			elif y == 7:
				if x in [9, 10, 11]:
					floors.set_cell(Vector2i(x, y), 0, T_HALL_FLOOR)
				elif x == 4:
					floors.set_cell(Vector2i(x, y), 0, T_THRESH_H_WS)
				elif x == 16:
					floors.set_cell(Vector2i(x, y), 0, T_THRESH_H_WW)
				else:
					floors.set_cell(Vector2i(x, y), 0, T_WOOD_FLOOR)
			else: # rows 8..13
				if x <= 7:
					floors.set_cell(Vector2i(x, y), 0, T_STONE_FLOOR)
				elif x == 8:
					floors.set_cell(Vector2i(x, y), 0, T_THRESH_V_SH if y == 10 else T_SPLIT_STONE_HALL)
				elif x in [9, 10, 11]:
					floors.set_cell(Vector2i(x, y), 0, T_HALL_FLOOR)
				elif x == 12:
					floors.set_cell(Vector2i(x, y), 0, T_THRESH_V_HW if y == 10 else T_SPLIT_HALL_WOOD)
				else:
					floors.set_cell(Vector2i(x, y), 0, T_WOOD_FLOOR)

	# Front entrance welcome doormat stoop (below centered front door at col 10)
	floors.set_cell(Vector2i(10, 15), 0, T_PORCH_MAT)

	# --- WALL LAYER (solid collision baked directly into each wall tile) ---
	# Row 0: North interior wall
	walls.set_cell(Vector2i(0, 0), 0, T_WALL_CORNER_TL)
	for x in range(1, 20):
		if x in [4, 15]:
			walls.set_cell(Vector2i(x, 0), 0, T_WALL_WIN_BLUE)
		elif x == 8:
			walls.set_cell(Vector2i(x, 0), 0, T_WALL_PILLAR_T)
		else:
			walls.set_cell(Vector2i(x, 0), 0, T_WALL_FACE)
	walls.set_cell(Vector2i(20, 0), 0, T_WALL_CORNER_TR)

	# Outer left and right walls (rows 1..13)
	for y in range(1, 14):
		walls.set_cell(Vector2i(0, y), 0, T_WALL_OUTER_L)
		walls.set_cell(Vector2i(20, y), 0, T_WALL_OUTER_R)

	# Upper vertical divider wall at col 8 (doorway at row 5)
	for y in range(1, 7):
		if y != 5:
			walls.set_cell(Vector2i(8, y), 0, T_WALL_INNER_V)

	# Middle horizontal dividing wall at row 7
	# Doorways at col 4 (Bedroom <-> Kitchen), cols 9..11 (Hallway -> Living), col 16 (Living <-> Study)
	for x in range(1, 20):
		if x in [4, 9, 10, 11, 16]:
			continue
		if x == 2:
			walls.set_cell(Vector2i(x, 7), 0, T_WALL_WIN_GREEN)
		elif x in [3, 8, 15]:
			walls.set_cell(Vector2i(x, 7), 0, T_WALL_JAMB_R)
		elif x in [5, 12, 17]:
			walls.set_cell(Vector2i(x, 7), 0, T_WALL_JAMB_L)
		else:
			walls.set_cell(Vector2i(x, 7), 0, T_WALL_FACE)

	# Lower hallway vertical walls at cols 8 and 12 (doorways at row 10)
	for y in range(8, 14):
		if y != 10:
			walls.set_cell(Vector2i(8, y), 0, T_WALL_INNER_V)
			walls.set_cell(Vector2i(12, y), 0, T_WALL_INNER_V)

	# Row 14: South exterior facade with centered front door (col 10)
	walls.set_cell(Vector2i(0, 14), 0, T_EXT_CORNER_BL)
	for x in range(1, 20):
		if x == 10:
			walls.set_cell(Vector2i(x, 14), 0, T_EXT_DOOR)
		elif x in [4, 16]:
			walls.set_cell(Vector2i(x, 14), 0, T_EXT_WIN)
		else:
			walls.set_cell(Vector2i(x, 14), 0, T_EXT_SOUTH)
	walls.set_cell(Vector2i(20, 14), 0, T_EXT_CORNER_BR)

func _ensure_input_actions() -> void:
	_bind_action("move_left", [KEY_A, KEY_LEFT])
	_bind_action("move_right", [KEY_D, KEY_RIGHT])
	_bind_action("move_up", [KEY_W, KEY_UP])
	_bind_action("move_down", [KEY_S, KEY_DOWN])

func _bind_action(action: StringName, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for key in keys:
		var already_bound := false
		for event in InputMap.action_get_events(action):
			if event is InputEventKey and event.keycode == key:
				already_bound = true
				break
		if not already_bound:
			var event := InputEventKey.new()
			event.keycode = key
			InputMap.action_add_event(action, event)

func _ensure_player() -> void:
	if props_layer.has_node("Player"):
		return
	var player := PLAYER_SCENE.instantiate()
	player.name = "Player"
	# Center of central hallway near the front entrance (col 10, row 12.5)
	player.position = Vector2(10.5 * TILE_SIZE, 12.5 * TILE_SIZE)
	props_layer.add_child(player)

func _add_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "UI"
	add_child(layer)

	var label := Label.new()
	label.text = "Move: WASD / Arrow keys  |  Empty TileMap House (ready for prop placement)"
	label.position = Vector2(16, 16)
	label.add_theme_font_size_override("font_size", 18)
	layer.add_child(label)

	# On-screen touch buttons for browser/mobile testing (ASCII labels avoid missing font glyphs)
	_touch_button(layer, "<", Vector2(34, 620), "move_left")
	_touch_button(layer, ">", Vector2(142, 620), "move_right")
	_touch_button(layer, "^", Vector2(88, 566), "move_up")
	_touch_button(layer, "v", Vector2(88, 674), "move_down")

func _touch_button(parent: Node, text: String, pos: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = text
	button.position = pos
	button.size = Vector2(52, 52)
	button.add_theme_font_size_override("font_size", 24)
	parent.add_child(button)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
