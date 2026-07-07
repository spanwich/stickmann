# Cozy RPG Web Prototype for Godot 4

This is a minimal top-down 2D RPG prototype generated from the current sample assets.

## What is included

- One house/interior map used as the playable background.
- One 4-direction walking character sprite sheet, converted to a 4x4 sheet with 128x128 cells.
- A furniture sprite sheet included as a reference asset.
- Approximate collision rectangles for walls and furniture.
- Keyboard controls: WASD / arrow keys.
- Basic on-screen touch buttons for browser/mobile testing.

## Godot version

Recommended: Godot 4.4+ or current stable Godot 4.x.

## How to run

1. Open Godot.
2. Import this folder as a project.
3. Open `scenes/Main.tscn` or press Run.
4. Move the character with WASD or arrow keys.

## Export to browser

1. Install Godot export templates if Godot asks for them.
2. Go to Project > Export.
3. Add preset: Web.
4. Export the project.
5. Serve the exported files through a local web server, for example:

```bash
python3 -m http.server 8000
```

Then open the local address in a browser.

## Notes

The assets are generated samples, not production-ready tilesets. The current map is a single background image, not a real TileMap yet. For the next iteration, the map should be rebuilt using actual 32x32 tiles and separated furniture objects.
