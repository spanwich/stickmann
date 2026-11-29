extends CharacterBody2D
## Player controller with grid-based movement and room transition support.
## Movement speed: 200px/s, snapped to 156.75px grid cells.

const MOVE_SPEED := 200.0
const GRID_SIZE := 156.75
const COLLISION_RADIUS := 16.0  # player collision shape is 32x32 (centered)

# Player sprite animation frames (4x4 grid in player_4x4_128.png, 32x32 each)
var current_frame := Vector2i(0, 0)
var facing_direction := Vector2i.DOWN
var is_moving := false
var anim_timer := 0.0
var anim_speed := 0.15

# Camera reference (set by main.gd)
var camera: Camera2D


func _ready() -> void:
	# Find camera in parent
	camera = get_parent().get_node_or_null("Camera2D")
	if not camera:
		camera = get_node_or_null("Camera2D")
	
	# Center the sprite
	$Sprite2D.position = Vector2(32, 32)
	
	# Collision shape: 32x32 rectangle centered on player
	$CollisionShape2D.position = Vector2(0, 0)
	
	print("Player ready at position %s" % position)


func _process(delta: float) -> void:
	"""Handle input and movement."""
	_move_player(delta)
	_handle_room_transitions()
	
	# Update camera
	if camera:
		camera.position = position


func _move_player(delta: float) -> void:
	"""Move player based on input, respecting grid-based collision."""
	var move_vec := Vector2.ZERO
	
	if Input.is_action_pressed("move_left"):
		move_vec.x -= 1.0
	if Input.is_action_pressed("move_right"):
		move_vec.x += 1.0
	if Input.is_action_pressed("move_up"):
		move_vec.y -= 1.0
	if Input.is_action_pressed("move_down"):
		move_vec.y += 1.0
	
	is_moving = move_vec.length() > 0
	
	if is_moving:
		move_vec = move_vec.normalized()
		facing_direction = _vector_to_dir(move_vec)
	
	var velocity := move_vec * MOVE_SPEED
	velocity = move(velocity, delta)


func move(velocity: Vector2, delta: float) -> Vector2:
	"""Move player with grid-based collision checking."""
	velocity = velocity * delta
	
	# Check grid-based collision before moving
	var new_pos = position + velocity
	var snapped_pos = _snap_to_grid(new_pos)
	
	# Check if the target position is valid (not in a wall)
	if _is_position_free(snapped_pos):
		position = snapped_pos
	else:
		# Try sliding along walls (grid-aligned)
		position.x += velocity.x
		position.y += velocity.y
	
	# Update sprite
	_update_sprite()
	
	return Vector2.ZERO


func _is_position_free(pos: Vector2) -> bool:
	"""Check if a position is free of grid-based collision."""
	# Player collision area (32x32 centered)
	var left := pos.x - COLLISION_RADIUS
	var right := pos.x + COLLISION_RADIUS
	var top := pos.y - COLLISION_RADIUS
	var bottom := pos.y + COLLISION_RADIUS
	
	# Check against all collision shapes in current room
	var room = get_parent().get_node_or_null("Room")
	if not room:
		room = get_parent().get_node_or_null("RoomManager")
		if room:
			# Look for room node in children
			for child in room.get_children():
				if child.name == "Room":
					room = child
					break
	
	# Simple collision check: test against nearby grid cells
	var test_cells = _get_nearby_cells(pos)
	for cell in test_cells:
		if cell.type == "wall":
			# Check AABB overlap
			var cell_left = cell.x
			var cell_right = cell.x + cell.w
			var cell_top = cell.y
			var cell_bottom = cell.y + cell.h
			
			if (right > cell_left and left < cell_right and
				bottom > cell_top and top < cell_bottom):
				return false
	
	return true


func _get_nearby_cells(pos: Vector2) -> Array:
	"""Get grid cells near the player's position for collision checking."""
	var cells := []
	
	# Look for room node
	var room = get_parent()
	for child in room.get_children():
		if child.name == "Room":
			# Get room data
			if child.has_method("get_room_data"):
				var rd = child.get_room_data()
				cells = rd.get("cells", [])
			break
	
	# Also check parent RoomManager for room data
	var rm = get_parent().get_node_or_null("RoomManager")
	if rm:
		var rd = rm.get_current_room_data()
		if not rd.is_empty():
			# Convert global positions to local
			var local_cells = []
			for cell in rd.get("cells", []):
				var local_x = cell["x"]
				var local_y = cell["y"]
				if (local_x - pos.x < COLLISION_RADIUS and 
					local_x + cell["w"] - pos.x > -COLLISION_RADIUS and
					local_y - pos.y < COLLISION_RADIUS and
					local_y + cell["h"] - pos.y > -COLLISION_RADIUS):
					local_cells.append({
						"type": cell["type"],
						"x": cell["x"],
						"y": cell["y"],
						"w": cell["w"],
						"h": cell["h"],
					})
			cells = local_cells
	
	return cells


func _handle_room_transitions() -> void:
	"""Check for room transitions and handle them."""
	var rm = get_parent().get_node_or_null("RoomManager")
	if not rm or not rm.has_method("check_room_transition"):
		return
	
	var new_room = rm.check_room_transition(position)
	if new_room and new_room != rm.current_room_name:
		# Let RoomManager handle the transition
		pass  # RoomManager will trigger load_room and move player


func _update_sprite() -> void:
	"""Update player sprite animation."""
	if is_moving:
		anim_timer += get_process_delta_time()
		if anim_timer >= anim_speed:
			anim_timer = 0.0
			current_frame.x = (current_frame.x + 1) % 4
		$Sprite2D.set("frame_offset", Vector2(current_frame.x * 32, 0))
	else:
		$Sprite2D.set("frame_offset", Vector2(0, 0))


func _vector_to_dir(v: Vector2) -> Vector2i:
	"""Convert a direction vector to a 2D direction index."""
	var abs_x = abs(v.x)
	var abs_y = abs(v.y)
	
	if abs_x > abs_y:
		if v.x < 0:
			return Vector2i.LEFT
		return Vector2i.RIGHT
	else:
		if v.y < 0:
			return Vector2i.UP
		return Vector2i.DOWN


func _snap_to_grid(pos: Vector2) -> Vector2:
	"""Snap position to nearest grid cell center."""
	var grid_x := roundf(pos.x / GRID_SIZE) * GRID_SIZE
	var grid_y := roundf(pos.y / GRID_SIZE) * GRID_SIZE
	return Vector2(grid_x, grid_y)
