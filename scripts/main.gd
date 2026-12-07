extends Node2D

const PLAYER_SCENE := preload("res://scenes/Player.tscn")
const FURNITURE_PROP_SCENE := preload("res://scenes/FurnitureProp.tscn")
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

# Room furniture blueprint: [node_name, prop_id, x, y, scale_override (-1 uses catalog default)]
const FURNITURE_LAYOUT: Array = [
	# --- BEDROOM (cols 1..7 -> x:64..530, rows 1..6 -> y:64..448) ---
	# Doorways: east (col 8, row 5 -> y:320..384), south (col 4, row 7 -> x:256..320)
	["BedroomRug",       "rug_red",           288.0, 224.0, 1.05],
	["BedroomPainting",  "painting",          416.0,  28.0, -1.0],
	["BedroomWardrobe",  "wardrobe",          116.0, 108.0, -1.0],
	["BedroomBed",       "bed_double",        288.0, 134.0, -1.0],
	["BedroomLamp",      "floor_lamp",        384.0, 120.0, -1.0],
	["BedroomDresser",   "dresser",           466.0, 108.0, -1.0],
	["BedroomSideTable", "side_table",        116.0, 276.0, -1.0],
	["BedroomPlant",     "plant_tall",        104.0, 410.0, -1.0],
	["BedroomBasket",    "basket",            480.0, 240.0, -1.0],

	# --- LIVING ROOM (cols 9..19 -> x:558..1280, rows 1..6 -> y:64..448) ---
	# Doorways: west (col 8, row 5), south hall (x:576..768), south study (x:1024..1088)
	["LivingRug",        "rug_red",           992.0, 268.0, 1.25],
	["LivingPainting1",  "painting",          864.0,  28.0, -1.0],
	["LivingPainting2",  "painting",         1120.0,  28.0, -1.0],
	["LivingLamp",       "floor_lamp",        608.0, 120.0, -1.0],
	["LivingSideTable",  "side_table",        694.0, 106.0, -1.0],
	["LivingClock",      "grandfather_clock", 796.0, 106.0, -1.0],
	["LivingSofa",       "sofa_blue",         992.0, 114.0, -1.0],
	["LivingPlantTall",  "plant_tall",       1120.0, 122.0, -1.0],
	["LivingBookshelf",  "bookshelf",        1224.0, 110.0, -1.0],
	["LivingTable",      "table_round",       992.0, 276.0, -1.0],
	["LivingChair",      "chair",            1208.0, 278.0, -1.0],
	["LivingPlantSmall", "plant_small",      1236.0, 412.0, -1.0],

	# --- KITCHEN (cols 1..7 -> x:64..530, rows 8..13 -> y:512..896) ---
	# Doorways: north (col 4, row 7 -> x:256..320), east (col 8, row 10 -> y:640..704)
	["KitchenBarrel",    "barrel",             96.0, 542.0, -1.0],
	["KitchenSink",      "sink_kitchen",      168.0, 554.0, -1.0],
	["KitchenStove",     "stove",             386.0, 550.0, -1.0],
	["KitchenPantry",    "dresser",           476.0, 556.0, -1.0],
	["KitchenTable",     "table_square",      282.0, 742.0, -1.0],
	["KitchenStoolL",    "stool_blue",        196.0, 748.0, -1.0],
	["KitchenStoolR",    "stool_blue",        368.0, 748.0, -1.0],
	["KitchenStoolB",    "stool_blue",        282.0, 822.0, -1.0],
	["KitchenPot",       "pot_clay",          102.0, 696.0, -1.0],
	["KitchenPlant",     "plant_tall",        104.0, 856.0, -1.0],
	["KitchenCrate",     "crate",             478.0, 846.0, -1.0],

	# --- CENTRAL HALLWAY (cols 9..11 -> x:558..786, rows 8..13 -> y:512..896) ---
	# Player spawn at (672, 800). Doorways: west (row 10), east (row 10), north (row 7)
	["HallPlantL",       "plant_small",       594.0, 862.0, -1.0],
	["HallPlantR",       "plant_small",       750.0, 862.0, -1.0],

	# --- STUDY (cols 13..19 -> x:814..1280, rows 8..13 -> y:512..896) ---
	# Doorways: north (col 16, row 7 -> x:1024..1088), west (col 12, row 10 -> y:640..704)
	["StudyRug",         "rug_red",          1064.0, 736.0, 1.15],
	["StudyPainting",    "painting",         1184.0, 476.0, -1.0],
	["StudyBookshelf1",  "bookshelf",         890.0, 558.0, -1.0],
	["StudyBookshelf2",  "bookshelf",         976.0, 558.0, -1.0],
	["StudyLamp",        "floor_lamp",       1150.0, 568.0, -1.0],
	["StudyPlantTall",   "plant_tall",       1236.0, 574.0, -1.0],
	["StudyDesk",        "desk_study",       1190.0, 728.0, -1.0],
	["StudyBooks",       "books_stack",       866.0, 858.0, -1.0],
	["StudyCandle",      "candle",            930.0, 862.0, -1.0],
	["StudySideTable",   "side_table",       1022.0, 860.0, -1.0],
	["StudyPlantSmall",  "plant_small",      1236.0, 860.0, -1.0],
]

@onready var floor_layer: TileMapLayer = $FloorLayer
@onready var floor_decor_layer: Node2D = $FloorDecorLayer
@onready var wall_layer: TileMapLayer = $WallLayer
@onready var wall_decor_layer: Node2D = $WallDecorLayer
@onready var props_layer: Node2D = $PropsLayer

var _debug_draw_collisions: bool = false
var _debug_overlay: Node2D = null

func _ready() -> void:
	_ensure_input_actions()
	RenderingServer.set_default_clear_color(Color(0.051, 0.051, 0.063))
	if floor_layer.get_used_cells().is_empty() and wall_layer.get_used_cells().is_empty():
		populate_empty_house(floor_layer, wall_layer)
	if not _has_baked_furniture():
		populate_furniture(floor_decor_layer, wall_decor_layer, props_layer)
	_ensure_player()
	_setup_debug_overlay()
	_add_ui()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
		_debug_draw_collisions = not _debug_draw_collisions
		if _debug_overlay != null:
			_debug_overlay.visible = _debug_draw_collisions
			_debug_overlay.queue_redraw()

func _process(_delta: float) -> void:
	if _debug_draw_collisions and _debug_overlay != null:
		_debug_overlay.queue_redraw()

func _has_baked_furniture() -> bool:
	for child in props_layer.get_children():
		if child is FurnitureProp:
			return true
	return false

static func populate_empty_house(floors: TileMapLayer, walls: TileMapLayer) -> void:
	floors.clear()
	walls.clear()

	# 21x16 house grid (1344x1024 px at 64px/tile)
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
			else:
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

	floors.set_cell(Vector2i(10, 15), 0, T_PORCH_MAT)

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

static func populate_furniture(
	floor_decor: Node2D,
	wall_decor: Node2D,
	props_parent: Node2D,
	scene_owner: Node = null
) -> int:
	# Clear existing furniture nodes (keeping Player intact)
	for layer_node in [floor_decor, wall_decor]:
		for child in layer_node.get_children():
			layer_node.remove_child(child)
			child.queue_free()
	for child in props_parent.get_children():
		if child is FurnitureProp:
			props_parent.remove_child(child)
			child.queue_free()

	var placed: int = 0
	for item_variant in FURNITURE_LAYOUT:
		var item: Array = item_variant
		var node_name: String = str(item[0])
		var prop_id: String = str(item[1])
		var pos := Vector2(float(item[2]), float(item[3]))
		var scale_override: float = float(item[4])

		var cfg: Dictionary = FurnitureCatalog.get_item(prop_id)
		if cfg.is_empty():
			push_warning("Unknown furniture prop_id: %s" % prop_id)
			continue

		var prop: FurnitureProp = FURNITURE_PROP_SCENE.instantiate()
		prop.name = node_name
		prop.position = pos
		prop.configure_from_catalog(prop_id, scale_override)

		var target_layer: String = str(cfg.get("layer", "props"))
		var parent_node: Node2D = props_parent
		if target_layer == "floor":
			parent_node = floor_decor
		elif target_layer == "wall":
			parent_node = wall_decor

		parent_node.add_child(prop)
		if scene_owner != null:
			prop.owner = scene_owner
		placed += 1

	return placed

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
	player.position = Vector2(10.5 * TILE_SIZE, 12.5 * TILE_SIZE)
	props_layer.add_child(player)

func _setup_debug_overlay() -> void:
	_debug_overlay = Node2D.new()
	_debug_overlay.name = "CollisionDebugOverlay"
	_debug_overlay.z_index = 100
	_debug_overlay.visible = false
	_debug_overlay.draw.connect(_on_debug_overlay_draw)
	add_child(_debug_overlay)

func _on_debug_overlay_draw() -> void:
	if _debug_overlay == null:
		return
	# Draw wall tile collision boxes (amber)
	for cell in wall_layer.get_used_cells():
		var atlas_coords: Vector2i = wall_layer.get_cell_atlas_coords(cell)
		var center: Vector2 = wall_layer.map_to_local(cell)
		var sz := Vector2(28.0, 64.0) if atlas_coords == T_WALL_INNER_V else Vector2(64.0, 64.0)
		var r := Rect2(center - sz * 0.5, sz)
		_debug_overlay.draw_rect(r, Color(1.0, 0.65, 0.1, 0.22), true)
		_debug_overlay.draw_rect(r, Color(1.0, 0.75, 0.2, 0.8), false, 1.5)

	# Draw furniture collision boxes (emerald)
	for child in props_layer.get_children():
		if child is FurnitureProp and child.solid:
			var r: Rect2 = child.get_collision_world_rect()
			if r.size != Vector2.ZERO:
				_debug_overlay.draw_rect(r, Color(0.15, 0.95, 0.45, 0.28), true)
				_debug_overlay.draw_rect(r, Color(0.2, 1.0, 0.55, 0.9), false, 1.5)

	# Draw player feet hitbox (cyan)
	var player: Node2D = props_layer.get_node_or_null("Player")
	if player != null:
		var col: CollisionShape2D = player.get_node_or_null("CollisionShape2D")
		if col != null and col.shape is RectangleShape2D:
			var rect_shape: RectangleShape2D = col.shape
			var center: Vector2 = player.global_position + col.position
			var r := Rect2(center - rect_shape.size * 0.5, rect_shape.size)
			_debug_overlay.draw_rect(r, Color(0.2, 0.85, 1.0, 0.35), true)
			_debug_overlay.draw_rect(r, Color(0.3, 0.95, 1.0, 0.95), false, 1.5)

func _add_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "UI"
	add_child(layer)

	var label := Label.new()
	label.text = "Move: WASD / Arrow keys  |  F3: toggle collision boxes"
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
