extends Node2D
## RoomManager handles loading individual room maps, grid-based collision,
## and player transitions between rooms.

const GRID_SIZE := 156.75  # grid cell size matching the original map

# Room scene to instantiate
const ROOM_SCENE := preload("res://scenes/Room.tscn")

# Room registry: name -> room info
var rooms: Dictionary = {}
var current_room_name: String = ""
var room_nodes: Dictionary = {}  # room_name -> Node2D

# Signal emitted when transitioning rooms
signal room_changed(old_room: String, new_room: String, camera_target: Vector2)

# Player reference (set by main.gd)
var player: Node2D


func _ready() -> void:
	_load_room_data()
	_setup_player()


func _load_room_data() -> void:
	"""Load room definitions from JSON and build room data."""
	var rooms_data := _load_json_safe("res://assets/maps/rooms/rooms.json")
	var connections_data := _load_json_safe("res://assets/maps/rooms/connections.json")
	
	if rooms_data.is_empty():
		print("RoomManager: WARNING - rooms.json is empty or missing!")
		# Create minimal fallback room data
		_rooms_fallback()
		return
	
	for room_name in rooms_data:
		var rd: Dictionary = rooms_data[room_name]
		var room_info: Dictionary = {
			"file": rd["file"],
			"global_x": float(rd["global_x"]),
			"global_y": float(rd["global_y"]),
			"width": float(rd["width"]),
			"height": float(rd["height"]),
			"grid_cols": int(rd["grid_cols"]),
			"grid_rows": int(rd["grid_rows"]),
			"cells": _normalize_cells(rd.get("cells", [])),
			"collision_shapes": _build_collision_shapes(rd.get("cells", []), room_name),
			"doorways": [],
		}
		
		# Build doorway positions from connections
		if room_name in connections_data:
			var conns: Dictionary = connections_data[room_name]
			for edge in conns:
				var target: Array = conns[edge]
				var neighbor: String = target[0]
				var pos: float = float(target[1])
				room_info["doorways"].append({
					"edge": edge,
					"neighbor": neighbor,
					"position": pos,
				})
		
		rooms[room_name] = room_info
	
	print("RoomManager: Loaded %d rooms" % rooms.size())
	for r in rooms:
		print("  - %s: %dx%d grid, %d cells, %d doorways" % [
			r, rooms[r]["grid_cols"], rooms[r]["grid_rows"],
			rooms[r]["cells"].size(), rooms[r]["doorways"].size()
		])


func _rooms_fallback() -> void:
	"""Fallback: create minimal room data if JSON failed."""
	print("RoomManager: Using fallback room data")
	rooms["kitchen"] = {
		"file": "kitchen.png",
		"global_x": 0, "global_y": 509,
		"width": 393, "height": 525,
		"grid_cols": 3, "grid_rows": 3,
		"cells": [], "collision_shapes": [],
		"doorways": [],
	}
	current_room_name = "kitchen"


func _normalize_cells(cells: Array) -> Array:
	"""Normalize cells: convert grid coords (x,y) to pixels, keep pixel dims (w,h)."""
	var normalized: Array = []
	for cell in cells:
		normalized.append({
			"x": float(cell.get("x", 0)) * GRID_SIZE,
			"y": float(cell.get("y", 0)) * GRID_SIZE,
			"w": float(cell.get("w", GRID_SIZE)),
			"h": float(cell.get("h", GRID_SIZE)),
			"type": cell.get("type", "floor"),
			"col": int(cell.get("col", int(cell.get("x", 0)))),
			"row": int(cell.get("row", int(cell.get("y", 0)))),
			"floor_pct": float(cell.get("floor_pct", 100)),
		})
	return normalized


func _build_collision_shapes(cells: Array, room_name: String) -> Array:
	"""Convert grid cells into collision shape data for static bodies."""
	var shapes: Array = []
	
	for cell in cells:
		if cell.get("type", "floor") == "wall":
			var shape: Dictionary = {
				"offset_x": cell["x"] + cell.get("w", 1) / 2.0,
				"offset_y": cell["y"] + cell.get("h", 1) / 2.0,
				"size_x": cell.get("w", 1),
				"size_y": cell.get("h", 1),
				"room": room_name,
			}
			shapes.append(shape)
		elif cell.get("type", "floor") == "partial" and cell.get("floor_pct", 100) < 50:
			var shape: Dictionary = {
				"offset_x": cell["x"] + cell.get("w", 1) / 2.0,
				"offset_y": cell["y"] + cell.get("h", 1) / 2.0,
				"size_x": cell.get("w", 1),
				"size_y": cell.get("h", 1),
				"room": room_name,
			}
			shapes.append(shape)
	
	return shapes


func _setup_player() -> void:
	"""Find and configure the player node."""
	player = get_node_or_null("../Player")
	if player:
		player.centered = true
		print("RoomManager: Player found, ready for room transitions")
	else:
		print("RoomManager: WARNING - Player node not found! Must be child of RoomManager")


func load_room(room_name: String, camera_target: Vector2 = Vector2(0, 0)) -> void:
	"""Load a room and switch the player's camera to it."""
	if not rooms.has(room_name):
		push_error("RoomManager: Room '%s' not found!" % room_name)
		return
	
	var old_room = current_room_name
	current_room_name = room_name
	
	# Clear previous room
	_clear_room()
	
	# Create room node
	var room_node := ROOM_SCENE.instantiate()
	room_node.setup(room_name, rooms[room_name])
	add_child(room_node)
	room_nodes[room_name] = room_node
	
	# Position player in the new room
	if player:
		player.position = camera_target
		print("RoomManager: Loaded '%s', player at %s" % [room_name, camera_target])
	
	# Emit signal
	room_changed.emit(old_room, room_name, camera_target)


func _clear_room() -> void:
	"""Remove the current room and all its collision shapes."""
	for room_name in room_nodes:
		var node: Node2D = room_nodes[room_name]
		if is_instance_valid(node):
			node.queue_free()
	room_nodes.clear()


func get_room_boundaries(room_name: String) -> Dictionary:
	"""Get the world-space boundaries of a room."""
	if not rooms.has(room_name):
		return {}
	var rd: Dictionary = rooms[room_name]
	return {
		"x_min": rd["global_x"],
		"y_min": rd["global_y"],
		"x_max": rd["global_x"] + rd["width"],
		"y_max": rd["global_y"] + rd["height"],
		"width": rd["width"],
		"height": rd["height"],
	}


func check_room_transition(new_pos: Vector2) -> String:
	"""Check if the player has crossed into a new room.
	Returns the new room name if transition needed, else empty string."""
	if not player or current_room_name.is_empty():
		return ""
	
	var player_pos = player.position
	var current_bounds = get_room_boundaries(current_room_name)
	
	if current_bounds.is_empty():
		return ""
	
	# Check if player is out of current room bounds
	var in_current_room = (
		player_pos.x >= current_bounds["x_min"] and 
		player_pos.x <= current_bounds["x_max"] and
		player_pos.y >= current_bounds["y_min"] and
		player_pos.y <= current_bounds["y_max"]
	)
	
	if in_current_room:
		return ""
	
	# Find adjacent room
	for room_name in rooms:
		if room_name == current_room_name:
			continue
		var bounds = get_room_boundaries(room_name)
		if bounds.is_empty():
			continue
		var dist_x = abs(player_pos.x - (bounds["x_min"] + bounds["width"]/2))
		var dist_y = abs(player_pos.y - (bounds["y_min"] + bounds["height"]/2))
		
		# Player is close enough to enter this room
		if dist_x < bounds["width"] and dist_y < bounds["height"]:
			return room_name
	
	return ""


func _load_json_safe(path: String) -> Dictionary:
	"""Safely load a JSON file. Returns empty dict on any error."""
	var result := {}
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		push_warning("RoomManager: Could not open %s" % path)
		return result
	var text = file.get_as_text()
	file.close()
	
	var data = JSON.parse_string(text)
	if data is Dictionary:
		result = data
	else:
		push_warning("RoomManager: Invalid JSON in %s" % path)
	return result


func get_current_room_data() -> Dictionary:
	"""Get data for the current room."""
	if current_room_name in rooms:
		return rooms[current_room_name]
	return {}
