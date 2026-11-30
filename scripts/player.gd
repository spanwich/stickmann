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
	_move_with_collision(velocity, delta)


func _move_with_collision(velocity: Vector2, delta: float) -> void:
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


func _is_position_free(pos: Vector2) -> bool:
	"""Check if a position is free of grid-based collision."""
	# Player collision area (32x32 centered)
	var left := pos.x - COLLISION_RADIUS
	var right := pos.x + COLLISION_RADIUS
	var top := pos.y - COLLISION_RADIUS
	var bottom := pos.y + COLLISION_RADIUS
	
	# Get collision shapes from Room or RoomManager
	var collision_shapes := get_collision_shapes()
	
	for shape_data in collision_shapes:
		# Check AABB overlap
		var sx: float = shape_data.x
		var sy: float = shape_data.y
		var sw: float = shape_data.w
		var sh: float = shape_data.h
		
		if (right > sx and left < sx + sw and
			bottom > sy and top < sy + sh):
			return false
	
	return true


func get_collision_shapes() -> Array:
	"""Get collision shape data from the current room."""
	var shapes: Array = []
	
	# Look for Room node
	var parent = get_parent()
	for child in parent.get_children():
		if child.name == "Room" and child.has_method("get_room_data"):
			var rd = child.get_room_data()
			if not rd.is_empty():
				shapes = rd.get("cells", [])
				return shapes
	
	# Check parent RoomManager for room data
	var rm = parent.get_node_or_null("RoomManager")
	if rm:
		var rd = rm.get_current_room_data()
		if not rd.is_empty():
			shapes = rd.get("cells", [])
			# Only return cells near the player
			var filtered: Array = []
			for cell in shapes:
				var cx = cell["x"]
				var cy = cell["y"]
				var cw = cell["w"]
				var ch = cell["h"]
				if (cx - pos.x < COLLISION_RADIUS and
					cx + cw - pos.x > -COLLISION_RADIUS and
					cy - pos.y < COLLISION_RADIUS and
					cy + ch - pos.y > -COLLISION_RADIUS):
					filtered.append(cell)
			return filtered
	
	return shapes


func _handle_room_transitions() -> void:
	"""Check for room transitions and handle them."""
	var parent = get_parent()
	var rm = parent.get_node_or_null("RoomManager")
	if not rm or not rm.has_method("check_room_transition"):
		return
	
	var new_room = rm.check_room_transition(position)
	if new_room and new_room != rm.current_room_name:
		# Let RoomManager handle the transition
		pass  # RoomManager will trigger load_room and move player


func _update_sprite() -> void:
	"""Update player sprite animation."""
	if not is_node_ready():
		return
	var sprite = $Sprite2D
	if not sprite:
		return
	
	if is_moving:
		anim_timer += get_process_delta_time()
		if anim_timer >= anim_speed:
			anim_timer = 0.0
			current_frame.x = (current_frame.x + 1) % 4
		sprite.set("frame_offset", Vector2(current_frame.x * 32, 0))
	else:
		sprite.set("frame_offset", Vector2(0, 0))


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
