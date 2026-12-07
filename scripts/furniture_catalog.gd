class_name FurnitureCatalog
extends RefCounted

## Central metadata catalog for all 29 sliced furniture assets in res://assets/props/items/.
##
## Each entry defines:
##   - texture:          res:// path to the cleaned transparent PNG
##   - scale:            uniform sprite scale tuned to the 64x64 tilemap & player height
##   - solid:            whether the prop blocks player movement (false for rugs & wall art)
##   - layer:            "props" (Y-sorted with player), "floor" (under player), or "wall" (on plaster)
##   - footprint_ratio:  fraction of scaled sprite (width, height) used for base collision rectangle
##   - footprint_offset: optional pixel offset of collision box relative to base center

const ITEMS: Dictionary = {
	"barrel": {
		"texture": "res://assets/props/items/barrel.png",
		"scale": 0.50,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.76, 0.56),
		"footprint_offset": Vector2.ZERO,
	},
	"basket": {
		"texture": "res://assets/props/items/basket.png",
		"scale": 0.46,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.78, 0.52),
		"footprint_offset": Vector2.ZERO,
	},
	"bathtub": {
		"texture": "res://assets/props/items/bathtub.png",
		"scale": 0.62,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.88, 0.56),
		"footprint_offset": Vector2.ZERO,
	},
	"bed_double": {
		"texture": "res://assets/props/items/bed_double.png",
		"scale": 0.60,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.88, 0.78),
		"footprint_offset": Vector2.ZERO,
	},
	"bed_single": {
		"texture": "res://assets/props/items/bed_single.png",
		"scale": 0.60,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.86, 0.64),
		"footprint_offset": Vector2.ZERO,
	},
	"books_stack": {
		"texture": "res://assets/props/items/books_stack.png",
		"scale": 0.48,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.82, 0.58),
		"footprint_offset": Vector2.ZERO,
	},
	"bookshelf": {
		"texture": "res://assets/props/items/bookshelf.png",
		"scale": 0.56,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.88, 0.66),
		"footprint_offset": Vector2.ZERO,
	},
	"candle": {
		"texture": "res://assets/props/items/candle.png",
		"scale": 0.48,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.72, 0.38),
		"footprint_offset": Vector2.ZERO,
	},
	"chair": {
		"texture": "res://assets/props/items/chair.png",
		"scale": 0.50,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.76, 0.42),
		"footprint_offset": Vector2.ZERO,
	},
	"crate": {
		"texture": "res://assets/props/items/crate.png",
		"scale": 0.48,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.84, 0.54),
		"footprint_offset": Vector2.ZERO,
	},
	"desk_study": {
		"texture": "res://assets/props/items/desk_study.png",
		"scale": 0.60,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.88, 0.56),
		"footprint_offset": Vector2(0.0, -4.0),
	},
	"dresser": {
		"texture": "res://assets/props/items/dresser.png",
		"scale": 0.54,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.88, 0.66),
		"footprint_offset": Vector2.ZERO,
	},
	"floor_lamp": {
		"texture": "res://assets/props/items/floor_lamp.png",
		"scale": 0.54,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.54, 0.24),
		"footprint_offset": Vector2.ZERO,
	},
	"grandfather_clock": {
		"texture": "res://assets/props/items/grandfather_clock.png",
		"scale": 0.62,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.78, 0.58),
		"footprint_offset": Vector2.ZERO,
	},
	"painting": {
		"texture": "res://assets/props/items/painting.png",
		"scale": 0.27,
		"solid": false,
		"layer": "wall",
		"footprint_ratio": Vector2.ZERO,
		"footprint_offset": Vector2.ZERO,
	},
	"plant_small": {
		"texture": "res://assets/props/items/plant_small.png",
		"scale": 0.48,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.68, 0.44),
		"footprint_offset": Vector2.ZERO,
	},
	"plant_tall": {
		"texture": "res://assets/props/items/plant_tall.png",
		"scale": 0.54,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.58, 0.32),
		"footprint_offset": Vector2.ZERO,
	},
	"pot_clay": {
		"texture": "res://assets/props/items/pot_clay.png",
		"scale": 0.50,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.76, 0.52),
		"footprint_offset": Vector2.ZERO,
	},
	"rug_red": {
		"texture": "res://assets/props/items/rug_red.png",
		"scale": 1.0,
		"solid": false,
		"layer": "floor",
		"footprint_ratio": Vector2.ZERO,
		"footprint_offset": Vector2.ZERO,
	},
	"side_table": {
		"texture": "res://assets/props/items/side_table.png",
		"scale": 0.52,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.84, 0.46),
		"footprint_offset": Vector2.ZERO,
	},
	"sink_kitchen": {
		"texture": "res://assets/props/items/sink_kitchen.png",
		"scale": 0.56,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.88, 0.66),
		"footprint_offset": Vector2.ZERO,
	},
	"sofa_blue": {
		"texture": "res://assets/props/items/sofa_blue.png",
		"scale": 0.62,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.88, 0.68),
		"footprint_offset": Vector2.ZERO,
	},
	"stool_blue": {
		"texture": "res://assets/props/items/stool_blue.png",
		"scale": 0.48,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.76, 0.52),
		"footprint_offset": Vector2.ZERO,
	},
	"stove": {
		"texture": "res://assets/props/items/stove.png",
		"scale": 0.56,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.88, 0.66),
		"footprint_offset": Vector2.ZERO,
	},
	"table_round": {
		"texture": "res://assets/props/items/table_round.png",
		"scale": 0.56,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.78, 0.50),
		"footprint_offset": Vector2.ZERO,
	},
	"table_square": {
		"texture": "res://assets/props/items/table_square.png",
		"scale": 0.56,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.84, 0.52),
		"footprint_offset": Vector2.ZERO,
	},
	"toilet": {
		"texture": "res://assets/props/items/toilet.png",
		"scale": 0.54,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.74, 0.46),
		"footprint_offset": Vector2.ZERO,
	},
	"wardrobe": {
		"texture": "res://assets/props/items/wardrobe.png",
		"scale": 0.56,
		"solid": true,
		"layer": "props",
		"footprint_ratio": Vector2(0.88, 0.66),
		"footprint_offset": Vector2.ZERO,
	},
	"window_curtains": {
		"texture": "res://assets/props/items/window_curtains.png",
		"scale": 0.45,
		"solid": false,
		"layer": "wall",
		"footprint_ratio": Vector2.ZERO,
		"footprint_offset": Vector2.ZERO,
	},
}

static func get_item(prop_id: String) -> Dictionary:
	if ITEMS.has(prop_id):
		var entry: Dictionary = ITEMS[prop_id]
		return entry
	return {}
