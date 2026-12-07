@tool
class_name FurnitureProp
extends StaticBody2D

## Reusable top-down 3/4 furniture prop with base-aligned Y-sorting and exact footprint collision.
##
## The node's origin (0, 0) is the center of its base collision footprint (matching the player's
## feet pivot in Player.tscn). That guarantees:
##   - Approaching from below: player stops flush against the front base and renders in front.
##   - Walking behind: player renders naturally behind the tall upper portion of the prop.
##   - Non-solid decor (rugs, wall paintings): collision is disabled automatically.

@export var prop_id: String = "":
	set(value):
		prop_id = value
		if prop_id != "":
			apply_catalog_defaults(prop_id)

@export var prop_texture: Texture2D:
	set(value):
		prop_texture = value
		_sync_visuals_and_collision()

@export var prop_scale: float = 0.56:
	set(value):
		prop_scale = maxf(value, 0.05)
		_sync_visuals_and_collision()

@export var solid: bool = true:
	set(value):
		solid = value
		_sync_visuals_and_collision()

@export var footprint_ratio: Vector2 = Vector2(0.84, 0.46):
	set(value):
		footprint_ratio = value
		_sync_visuals_and_collision()

@export var footprint_offset: Vector2 = Vector2.ZERO:
	set(value):
		footprint_offset = value
		_sync_visuals_and_collision()

func _ready() -> void:
	collision_layer = 1 if solid else 0
	collision_mask = 0
	_sync_visuals_and_collision()

func configure_from_catalog(id: String, scale_override: float = -1.0) -> void:
	prop_id = id
	if scale_override > 0.0:
		prop_scale = scale_override
	_sync_visuals_and_collision()

func apply_catalog_defaults(id: String) -> void:
	var cfg: Dictionary = FurnitureCatalog.get_item(id)
	if cfg.is_empty():
		return
	var tex_path: String = str(cfg.get("texture", ""))
	if tex_path != "" and ResourceLoader.exists(tex_path):
		prop_texture = load(tex_path)
	prop_scale = float(cfg.get("scale", 0.56))
	solid = bool(cfg.get("solid", true))
	var ratio_val: Variant = cfg.get("footprint_ratio", Vector2(0.84, 0.46))
	if ratio_val is Vector2:
		footprint_ratio = ratio_val
	var offset_val: Variant = cfg.get("footprint_offset", Vector2.ZERO)
	if offset_val is Vector2:
		footprint_offset = offset_val
	_sync_visuals_and_collision()

func get_collision_world_rect() -> Rect2:
	if not solid:
		return Rect2()
	var col_node: CollisionShape2D = get_node_or_null("CollisionShape2D")
	if col_node == null or col_node.disabled or not (col_node.shape is RectangleShape2D):
		return Rect2()
	var rect_shape: RectangleShape2D = col_node.shape
	var sz: Vector2 = rect_shape.size
	var center: Vector2 = global_position + col_node.position
	return Rect2(center - sz * 0.5, sz)

func _sync_visuals_and_collision() -> void:
	var spr: Sprite2D = get_node_or_null("Sprite2D")
	var col_node: CollisionShape2D = get_node_or_null("CollisionShape2D")
	if spr == null or col_node == null:
		return

	spr.texture = prop_texture
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.scale = Vector2(prop_scale, prop_scale)

	var vis_size := Vector2(64.0, 64.0)
	if prop_texture != null:
		vis_size = prop_texture.get_size() * prop_scale

	if not solid or footprint_ratio.x <= 0.0 or footprint_ratio.y <= 0.0:
		collision_layer = 0
		col_node.disabled = true
		col_node.shape = null
		# Non-solid floor/wall decor centers directly on the node position.
		spr.position = Vector2.ZERO
		return

	collision_layer = 1
	var foot_w: float = maxf(8.0, roundf(vis_size.x * footprint_ratio.x))
	var foot_h: float = maxf(8.0, roundf(vis_size.y * footprint_ratio.y))

	# Place the bottom edge of the sprite flush with the bottom of the collision footprint
	# (y = +foot_h / 2) so the origin (0, 0) sits at the center of the prop's base.
	spr.position = Vector2(0.0, -vis_size.y * 0.5 + foot_h * 0.5)

	var rect_shape := RectangleShape2D.new()
	rect_shape.size = Vector2(foot_w, foot_h)
	col_node.shape = rect_shape
	col_node.position = footprint_offset
	col_node.disabled = false
