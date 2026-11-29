extends Node2D
## Main game scene: uses grid-based collision and room-based map system.
## Each room is a separate tilemap with collision shapes snapped to the 8x8 grid
## (156.75px per cell). Rooms transition seamlessly via doorways.

const PLAYER_SCENE := preload("res://scenes/Player.tscn")
const ROOM_MANAGER_SCENE := preload("res://scripts/room_manager.gd")

# Starting room and position
const START_ROOM := "kitchen"
const START_POSITION := Vector2(196.5, 700.0)  # Center of kitchen

var room_manager: Node2D
var player: CharacterBody2D
var current_room: String


func _ready() -> void:
	_ensure_input_actions()
	RenderingServer.set_default_clear_color(Color(0.05, 0.05, 0.08))  # dark bg
	
	# Create and configure room manager
	room_manager = ROOM_MANAGER_SCENE.new()
	room_manager.name = "RoomManager"
	add_child(room_manager)
	
	# Connect room transition signal
	room_manager.room_changed.connect(_on_room_changed)
	
	# Add player
	_add_player()
	
	# Load initial room
	current_room = START_ROOM
	room_manager.load_room(current_room, START_POSITION)
	
	# Add UI
	_add_ui()
	
	print("Game started in room '%s' at %s" % [current_room, START_POSITION])


func _process(delta: float) -> void:
	"""Check for room transitions and update camera."""
	if player and room_manager:
		_check_room_transition()
		_update_camera()


func _add_player() -> void:
	player = PLAYER_SCENE.instantiate()
	player.name = "Player"
	room_manager.add_child(player)  # Add as child of RoomManager


func _check_room_transition() -> void:
	"""Check if the player needs to transition to a new room."""
	if not player or not room_manager:
		return
	
	var new_room = room_manager.check_room_transition(player.position)
	if new_room and new_room != current_room:
		_transition_to_room(new_room)


func _transition_to_room(new_room: String) -> void:
	"""Transition the player to a new room."""
	var old_room = current_room
	current_room = new_room
	
	# Calculate target position (center of the doorway)
	var target_pos = _get_doorway_target(new_room)
	
	# Get room data for exit position
	var room_data = room_manager.get_current_room_data()
	if room_data.is_empty():
		print("WARNING: No room data for '%s'" % new_room)
		return
	
	# Find exit point based on which direction we're entering from
	var exit_pos = _find_exit_position(old_room, new_room, room_data)
	
	if exit_pos:
		room_manager.load_room(new_room, exit_pos)
		print("Transitioned: %s -> %s at %s" % [old_room, new_room, exit_pos])


func _get_doorway_target(new_room: String) -> Vector2:
	"""Get the default target position for entering a room."""
	# Default: center of the room
	var room_data = room_manager.get_current_room_data()
	if room_data.is_empty():
		return Vector2(0, 0)
	return Vector2(
		room_data["global_x"] + room_data["width"] / 2.0,
		room_data["global_y"] + room_data["height"] / 2.0
	)


func _find_exit_position(from_room: String, to_room: String, to_data: Dictionary) -> Vector2:
	"""Find the doorway position for room transitions."""
	var connections_data = room_manager._load_json("res://assets/maps/rooms/connections.json")
	
	# Check connections from target room
	if to_room in connections_data:
		var conns = connections_data[to_room]
		for edge in conns:
			var target = conns[edge]
			if target[0] == from_room:
				var pos: float = target[1]
				return _edge_to_world_pos(to_room, edge, pos, to_data)
	
	# Check connections from source room
	if from_room in connections_data:
		var conns = connections_data[from_room]
		for edge in conns:
			var target = conns[edge]
			if target[0] == to_room:
				var pos: float = target[1]
				return _edge_to_world_pos(to_room, _opposite_edge(edge), pos, to_data)
	
	# Default: room center
	return Vector2(
		to_data["global_x"] + to_data["width"] / 2.0,
		to_data["global_y"] + to_data["height"] / 2.0
	)


func _edge_to_world_pos(room_name: String, edge: String, pos: float, data: Dictionary) -> Vector2:
	"""Convert edge+position to world coordinates."""
	match edge:
		"top":
			return Vector2(
				data["global_x"] + pos,
				data["global_y"] + 20
			)
		"bottom":
			return Vector2(
				data["global_x"] + pos,
				data["global_y"] + data["height"] - 20
			)
		"left":
			return Vector2(
				data["global_x"] + 20,
				data["global_y"] + pos
			)
		"right":
			return Vector2(
				data["global_x"] + data["width"] - 20,
				data["global_y"] + pos
			)
	return Vector2(data["global_x"] + data["width"]/2, data["global_y"] + data["height"]/2)


func _opposite_edge(edge: String) -> String:
	"""Get the opposite edge of a room."""
	match edge:
		"top": return "bottom"
		"bottom": return "top"
		"left": return "right"
		"right": return "left"
	return edge


func _update_camera() -> void:
	"""Update the Camera2D to follow the player within the current room."""
	if not player or not room_manager:
		return
	
	var camera = get_node_or_null("Camera2D")
	if not camera:
		# Create camera if it doesn't exist
		camera = _create_camera()
	
	camera.position = player.position
	camera.limit_left = 0
	camera.limit_top = 0


func _create_camera() -> Camera2D:
	"""Create a Camera2D that follows the player."""
	var camera := Camera2D.new()
	camera.name = "Camera2D"
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 1254
	camera.limit_bottom = 1254
	camera.smoothness = 0.1
	add_child(camera)
	return camera


func _on_room_changed(old_room: String, new_room: String, _camera_target: Vector2) -> void:
	"""Handle room change signal."""
	print("Room changed: %s -> %s" % [old_room, new_room])


func _ensure_input_actions() -> void:
	"""Set up movement input actions."""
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


func _add_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "UI"
	add_child(layer)
	
	var label := Label.new()
	label.text = "Room: %s | WASD/Arrows to move | Grid: 156.75px cells" % current_room
	label.position = Vector2(16, 16)
	label.add_theme_font_size_override("font_size", 18)
	label.name = "RoomLabel"
	layer.add_child(label)
	
	# Update label on room change
	room_manager.room_changed.connect(func(_old, new_room, _target):
		var lbl = layer.get_node_or_null("RoomLabel")
		if lbl:
			lbl.text = "Room: %s | WASD/Arrows to move | Grid: 156.75px cells" % new_room
	)
	
	# Touch buttons for browser/mobile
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
