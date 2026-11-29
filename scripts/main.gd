extends Node2D

const PLAYER_SCENE := preload("res://scenes/Player.tscn")
const MAP_TEXTURE := preload("res://assets/maps/house_map.png")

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
	player.position = Vector2(625, 1060)
	add_child(player)

func _add_collision() -> void:
	# These are rough hand-made rectangles for prototype movement.
	# You can tune them in Godot by showing collision shapes, then adjusting values here.
	var walls := Node2D.new()
	walls.name = "Collision"
	add_child(walls)

	# Structural walls reviewed on an 8x8 grid. Door gaps are intentionally left open.
	# Grid cell size is 156.75px for the 1254x1254 generated map.
	_wall(walls, "outer_top", Vector2(627, 25), Vector2(1140, 50))
	_wall(walls, "outer_left", Vector2(28, 605), Vector2(56, 1110))
	_wall(walls, "outer_right", Vector2(1225, 605), Vector2(56, 1110))
	_wall(walls, "outer_bottom_left", Vector2(281, 1207), Vector2(448, 94))
	_wall(walls, "outer_bottom_right", Vector2(953, 1207), Vector2(488, 94))

	# Middle horizontal wall, split around the large center opening.
	_wall(walls, "middle_wall_left", Vector2(296, 592), Vector2(432, 40))
	_wall(walls, "middle_wall_right", Vector2(1022, 599), Vector2(293, 26))

	# Lower horizontal wall, split around three visible door gaps.
	_wall(walls, "lower_wall_left", Vector2(154, 1102), Vector2(187, 43))
	_wall(walls, "lower_wall_left_room", Vector2(424, 1102), Vector2(229, 43))
	_wall(walls, "lower_wall_right_room", Vector2(792, 1102), Vector2(234, 43))
	_wall(walls, "lower_wall_right", Vector2(1084, 1102), Vector2(221, 43))

	# Aisle-side wall segments. D6 and E6 are door/open aisle cells.
	_wall(walls, "kitchen_aisle_wall_d5", Vector2(492, 690), Vector2(26, 140))
	_wall(walls, "study_aisle_wall_e5", Vector2(780, 730), Vector2(18, 76))
	_wall(walls, "lower_door_left_jamb_d7", Vector2(559, 1047), Vector2(18, 82))
	_wall(walls, "lower_door_right_jamb_e7", Vector2(650, 1047), Vector2(18, 82))

	# Right-side interior partition, split around its visible door gaps.
	_wall(walls, "right_partition_upper", Vector2(715, 606), Vector2(14, 69))
	_wall(walls, "right_partition_lower", Vector2(747, 1009), Vector2(58, 54))

	# Bedroom furniture.
	_wall(walls, "bed", Vector2(320, 270), Vector2(220, 180))
	_wall(walls, "bedroom_wardrobe", Vector2(140, 190), Vector2(105, 180))
	_wall(walls, "bedroom_dresser", Vector2(125, 455), Vector2(95, 120))
	_wall(walls, "bedroom_plant", Vector2(122, 545), Vector2(70, 70))

	# Living room furniture.
	_wall(walls, "sofa", Vector2(905, 255), Vector2(220, 105))
	_wall(walls, "coffee_table", Vector2(855, 410), Vector2(150, 80))
	_wall(walls, "living_bookshelf", Vector2(1110, 250), Vector2(95, 180))
	_wall(walls, "living_chair", Vector2(1090, 435), Vector2(80, 105))
	_wall(walls, "tv_stand", Vector2(625, 395), Vector2(75, 150))

	# Kitchen furniture.
	_wall(walls, "kitchen_counter", Vector2(245, 675), Vector2(330, 95))
	_wall(walls, "fridge", Vector2(470, 680), Vector2(80, 145))
	_wall(walls, "dining_table", Vector2(305, 885), Vector2(155, 130))
	_wall(walls, "kitchen_plant", Vector2(125, 960), Vector2(75, 85))

	# Study furniture.
	_wall(walls, "study_bookshelf", Vector2(850, 700), Vector2(250, 95))
	_wall(walls, "study_desk", Vector2(1020, 840), Vector2(200, 120))
	_wall(walls, "study_chair", Vector2(940, 880), Vector2(75, 80))
	_wall(walls, "study_plant", Vector2(1105, 705), Vector2(85, 95))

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
