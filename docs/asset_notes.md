# Asset Notes

## Player

`assets/characters/player_4x4_128.png` is a processed transparent sprite sheet:

- 4 columns × 4 rows (`512×512`)
- `128×128` per frame
- Row order: down, left, right, up (4-frame walking loop)

## Modular House Tileset

- `assets/tiles/house_tileset.png` (`512×256`, `64×64` per tile, 8×4 atlas)
- `assets/tiles/house_tileset.tres` — Godot `TileSet` resource with Physics Layer 0 polygons baked directly into wall tiles:
  - Row 0 & Row 3: walkable floors (oak wood planks, golden hallway planks, kitchen stone tiles, floor split transitions, doorway thresholds, welcome doormat porch) — no collision.
  - Row 1 & Row 2: interior walls, windows, door jambs, outer walls, south exterior facade, centered vertical interior divider (`x = -14..+14` exact hitbox) — solid collision matching drawn pixels.
- `scenes/Main.tscn` uses `FloorLayer` (`TileMapLayer`), `WallLayer` (`TileMapLayer`), and `PropsLayer` (`Node2D`, `y_sort_enabled = true`) so rooms can be edited visually in Godot and furniture props placed on `PropsLayer` automatically Y-sort with `Player`.

## Furniture Props (Ready to Place)

29 cleaned individual transparent PNGs sliced from `assets/props/furniture_sheet_transparent.png` live in `assets/props/items/`:

`barrel`, `basket`, `bathtub`, `bed_double`, `bed_single`, `books_stack`, `bookshelf`, `candle`, `chair`, `crate`, `desk_study`, `dresser`, `floor_lamp`, `grandfather_clock`, `painting`, `plant_small`, `plant_tall`, `pot_clay`, `rug_red`, `side_table`, `sink_kitchen`, `sofa_blue`, `stool_blue`, `stove`, `table_round`, `table_square`, `toilet`, `wardrobe`, `window_curtains`.
