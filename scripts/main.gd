extends Node2D

const PLAYER_SCENE := preload("res://scenes/Player.tscn")
const MAP_TEXTURE := preload("res://assets/maps/house_map.png")

# Grid cell size for room positioning (1254x1254 map / 8x8 grid)
const GRID_SIZE := 156.75

func _ready() -> void:
	_ensure_input_actions()
	RenderingServer.set_default_clear_color(Color.BLACK)
	_add_map()
	_add_collision()
	_add_player()
	_add_ui()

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

func _add_map() -> void:
	var map := Sprite2D.new()
	map.name = "HouseMap"
	map.texture = MAP_TEXTURE
	map.centered = false
	map.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(map)

func _add_player() -> void:
	var player := PLAYER_SCENE.instantiate()
	player.name = "Player"
	# Starts near the front entrance / central hallway.
	player.position = Vector2(605, 980)
	add_child(player)

func _add_collision() -> void:
	# Load room grid data and generate collision shapes from cell data
	var rooms: Dictionary = {}
	var json_file := FileAccess.open("res://assets/maps/rooms/rooms.json", FileAccess.READ)
	if json_file:
		var json_text := json_file.get_as_text()
		var parsed: Variant = JSON.parse_string(json_text)
		if parsed is Dictionary:
			rooms = parsed
		json_file.close()

	if rooms.is_empty():
		print("WARN: Could not load rooms.json, skipping grid collision")
		return

	var walls := Node2D.new()
	walls.name = "Collision"
	add_child(walls)

	var collision_count := 0
	for room_name in rooms:
		var room_data: Dictionary = rooms[room_name]
		var global_x := float(room_data.get("global_x", 0))
		var global_y := float(room_data.get("global_y", 0))
		var cells: Array = room_data.get("cells", [])

		for cell_variant in cells:
			var cell: Dictionary = cell_variant
			# Create collision for partial/wall cells (not floor cells)
			var cell_type: String = str(cell.get("type", "floor"))
			if cell_type != "floor":
				var cell_x := global_x + float(cell.get("x", 0))
				var cell_y := global_y + float(cell.get("y", 0))
				var cell_w := float(cell.get("w", GRID_SIZE))
				var cell_h := float(cell.get("h", GRID_SIZE))
				var col_name := "%s_%d_%d" % [room_name, int(cell.get("col", 0)), int(cell.get("row", 0))]
				var center := Vector2(cell_x + cell_w / 2.0, cell_y + cell_h / 2.0)
				_wall(walls, col_name, center, Vector2(cell_w, cell_h))
				collision_count += 1

	print("Loaded %d collision shapes from %d rooms" % [collision_count, rooms.size()])

func _wall(parent: Node, name: String, pos: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.name = name
	body.position = pos
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)
	parent.add_child(body)

func _add_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "UI"
	add_child(layer)

	var label := Label.new()
	label.text = "Move: WASD / Arrow keys.  This is a generated-asset Godot prototype."
	label.position = Vector2(16, 16)
	label.add_theme_font_size_override("font_size", 18)
	layer.add_child(label)

	# Simple on-screen touch buttons for browser/mobile testing.
	_touch_button(layer, "◀", Vector2(34, 620), "move_left")
	_touch_button(layer, "▶", Vector2(142, 620), "move_right")
	_touch_button(layer, "▲", Vector2(88, 566), "move_up")
	_touch_button(layer, "▼", Vector2(88, 674), "move_down")

func _touch_button(parent: Node, text: String, pos: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = text
	button.position = pos
	button.size = Vector2(52, 52)
	button.add_theme_font_size_override("font_size", 24)
	parent.add_child(button)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
