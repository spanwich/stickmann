extends Node2D
## Room scene: loads a single room image and generates grid-based collision shapes.

var room_name: String = ""
var room_data: Dictionary = {}
const GRID_SIZE := 156.75
var tile_size: float = GRID_SIZE


func setup(p_room_name: String, data: Dictionary) -> void:
	"""Set up this room with its data and add tilemap + collisions."""
	room_name = p_room_name
	room_data = data
	
	# Create tilemap for the room image
	_create_tilemap()
	
	# Create grid-based collision shapes
	_create_grid_collisions()
	
	# Add door indicators for debugging
	_create_door_indicators()
	
	print("Room '%s' loaded: %dx%d grid at (%.1f, %.1f)" % [
		room_name, data["grid_cols"], data["grid_rows"],
		data["global_x"], data["global_y"]
	])


func _create_tilemap() -> void:
	"""Create a Sprite2D tilemap for this room."""
	var sprite := Sprite2D.new()
	sprite.name = "RoomTilemap"
	
	# Construct texture path
	var texture_path = "res://assets/maps/rooms/%s" % room_data["file"]
	var texture = load(texture_path)
	if texture:
		sprite.texture = texture
		sprite.centered = false
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	else:
		print("Room '%s': WARNING - Could not load texture %s" % [room_name, texture_path])
		sprite.texture = null
	
	sprite.position = Vector2(room_data["global_x"], room_data["global_y"])
	add_child(sprite)


func _create_grid_collisions() -> void:
	"""Create collision shapes aligned to the grid for this room."""
	var collision_node := Node2D.new()
	collision_node.name = "GridCollision"
	
	var cells: Array = room_data.get("cells", [])
	
	for cell in cells:
		var cell_type = cell.get("type", "floor")
		if cell_type == "wall":
			var body := _make_collision_box(
				Vector2(
					room_data["global_x"] + cell["x"] + cell.get("w", 1) / 2.0,
					room_data["global_y"] + cell["y"] + cell.get("h", 1) / 2.0
				),
				cell.get("w", 1),
				cell.get("h", 1)
			)
			body.name = "Wall_%d_%d" % [cell.get("col", 0), cell.get("row", 0)]
			collision_node.add_child(body)
		
		elif cell_type == "partial" and cell.get("floor_pct", 100) < 50:
			var body := _make_collision_box(
				Vector2(
					room_data["global_x"] + cell["x"] + cell.get("w", 1) / 2.0,
					room_data["global_y"] + cell["y"] + cell.get("h", 1) / 2.0
				),
				cell.get("w", 1),
				cell.get("h", 1)
			)
			body.name = "PartialWall_%d_%d" % [cell.get("col", 0), cell.get("row", 0)]
			collision_node.add_child(body)
	
	add_child(collision_node)


func _make_collision_box(pos: Vector2, width: float, height: float) -> StaticBody2D:
	"""Create a StaticBody2D with a RectangleShape2D for grid-aligned collision."""
	var body := StaticBody2D.new()
	body.position = pos
	
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width, height)
	shape.shape = rect
	body.add_child(shape)
	
	return body


func _create_door_indicators() -> void:
	"""Add door indicator nodes for room transitions (debug/visual)."""
	if not room_data.has("doorways"):
		return
	
	for doorway in room_data["doorways"]:
		var marker := ColorRect.new()
		marker.name = "Door_%s_to_%s" % [doorway["edge"], doorway["neighbor"]]
		marker.size = Vector2(30, 30)
		marker.color = Color(1.0, 0.8, 0.2, 0.5)
		
		# Position marker at doorway
		var edge: String = doorway["edge"]
		var pos: float = float(doorway["position"])
		
		match edge:
			"top":
				marker.position = Vector2(
					room_data["global_x"] + pos,
					room_data["global_y"] - 15
				)
			"bottom":
				marker.position = Vector2(
					room_data["global_x"] + pos,
					room_data["global_y"] + room_data["height"] + 15
				)
			"left":
				marker.position = Vector2(
					room_data["global_x"] - 15,
					room_data["global_y"] + pos
				)
			"right":
				marker.position = Vector2(
					room_data["global_x"] + room_data["width"] + 15,
					room_data["global_y"] + pos
				)
		
		add_child(marker)


func get_room_data() -> Dictionary:
	"""Get the room data dictionary (for player collision checking)."""
	return room_data
