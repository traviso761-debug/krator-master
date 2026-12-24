# Explosions Real (version 1.1.0)

39 fire explosions for Godot 4.

Extract the archive into your Godot project's root. To install multiple 3D editions, merge them into
`addons/QZVFX/explosion/` so they use one `shared/` folder. Each edition has its own README.

Open `res://addons/QZVFX/explosion/explosions_real/explosions_real_showcase.tscn` to see the showcase.

Explosions Real includes the full flash family, volumetric fireballs, directional blasts, sequential impacts, lingering fire, falling magma, and rising plumes.
Use Forward+ with Environment glow to match the showcase. Choose Showcase → Highlights grid to play
six effects together. H toggles the HUD, P holds the Highlights frame, and Space replays the current view.
Press F or click Fly camera to fly in either view. Hold the right mouse button to look around, use WASD
to move and Q/E to descend or rise. Scroll to change speed, hold Shift or Ctrl to go faster or slower,
and press Home to reset the camera. Press F or Esc to exit fly mode.


## Use

- Add an effect scene to a level. It goes off when the scene is ready, in the editor too. Its origin is the point of the blast, +Y is the surface normal, forward is -Z.
- Inspector (all explosions): `autoplay`, `start_delay`, `speed`, `free_when_done`, `mode` (once / repeat) with `interval`, and, only on the effects that have them, `burn_time` (lingering fire) and `late_delay` / `late_light` (a second stage), `palette`, `intensity`, `light_scale`, `shake`, `light_energy`, `preview_in_editor`.
- Code (`QZRealExplosion`): `play()`, `stop()`, `play_at(point, normal)`, `cast_at(point, dir)`, `set_palette(name)`, `set_intensity(0..1)`, `set_speed(x)`, signals `exploded(strength)` (shake your camera) and `finished`.
- Palettes: orange, blue, green, purple, pink, crimson, ink, yellow, ghost. `QZExplosionPalette.apply(node, name)`.
- Global quality: `QZExplosionQuality.set_scale(get_tree(), 0.5)`.

## Ground

- Ground parts (marks, rings, floor glows) wrap onto floors, slopes and steps (`ground_mode`, default Decal-like; they need a floor that writes depth). Flat Plane draws them as flat sheets. `ground_box_top` (0.15 m up from the mark's center), `ground_box_bottom` (1 m down) and `ground_max_slope` (35 degrees) limit what is painted.

## Your own colors

In your project make a new resource of type `QZExplosionColors`, set its colors and drop it in an effect's `custom_palette` slot. No file in `addons/` needs editing.

A flat ground part with your own shader wraps once you add the pair to the effect's `ground_wrap_shaders` (shown in the Inspector while a part has no entry).

## Size

Scale the effect, or a parent of it, like any node: particles, lights and pixels follow the next time it plays. With an uneven scale the particles use the average.

## Changed in 1.1.0

New

- Explosions follow their node scale (applied the next time they play).
- Ground marks and rings wrap onto floors, slopes and steps by default (`Flat Plane` draws them as before). In the editor their box is outlined while the effect is selected.
- Your own colors with a `QZExplosionColors` resource.

Fixed and improved

- Fixed multiple rendering issues with smoke and sparks.
- Fixed scaling explosions in the editor.
- Various other fixes and quality improvements.

Check when updating

- Explosions you had scaled now look bigger or smaller to match.
- Explosions you copied keep flat ground marks until `ground_wrap_shaders` is filled: copy it from the pack's scene.
