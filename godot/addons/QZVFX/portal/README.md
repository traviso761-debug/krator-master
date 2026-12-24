# Portal VFX (version 1.1.0)

31 effects for getting from one place to another, for Godot 4: portals that stand open (a vortex, a rift, a doorway, a stone gate, a wormhole, a mirror, a hole in the floor, a void hole, a sky rift), what happens when something goes through one (enter, exit, ripple, surge, collapse), teleports and blinks for a character (teleport out and in, beam up and down, blink, poofs, dissolve, materialize, shadow step, flash step) and pads, circles and beacons on the ground (teleport pad, waypoint, summoning circle, summon, respawn). Turn on glow / bloom in your Environment to see them at their best.

Open `portal_smooth/portal_smooth_showcase.tscn` to see every effect.

## Use

- Every effect is one scene. It plays when the scene is ready (in the editor too) and every time you call `play()`. A portal stands on the ground facing +Z (you see its face from +Z) and the way through it is -Z: you walk into a portal going toward -Z, and what comes out of a portal's face comes out toward +Z. Put the node where the portal should stand and turn it, or call `cast_at(point, dir)` (with a third argument, the ground's normal, it lies on a slope). The teleport effects stand at the traveler's feet.
- The portals (`portals/`) and the pads that stay lit (teleport pad, waypoint, summoning circle) are open-ended: `play()` opens them, they stay open until YOU call `stop()` and then they close (`duration` is -1). Set a `duration` if you know the length.
- Everything else is one-shot: call `play()` whenever it should happen. The transit effects (`transit/`) are played at an open portal: `portal_enter` when something goes in, `portal_exit` when something comes out, `portal_ripple` for a touch, `portal_surge` for a power-up, `portal_collapse` when it closes for good. A teleport needs two: `teleport_out` where the traveler leaves and `teleport_in` where it arrives.
- The showcase scene uses `shared/showcase/portal_driver.gd` to open and close the portals the way a game does: read it as an example.
- Inspector (all effects): `autoplay`, `start_delay`, `speed`, `free_when_done`, `mode` (once / repeat) with `interval`, `palette`, `intensity`, `light_scale`, `shake`, `light_energy`, `light_time`, `preview_in_editor`, and only on the effects that have it `duration`. The portal sheet, the circle and the beam inside an effect (`QZPortalPart`) have their own options: select one to change how long it takes to open, how long it stays and how it closes.
- Code (`QZPortalSmooth`): `play()`, `stop()`, `restart()`, `cast_at()`, `set_palette(name)`, `set_intensity(0..1)`, `set_speed(x)`, signals `impact(strength)` (shake your camera, used by the surge) and `finished`.
- Palettes: arcane, purple, blue, cyan, green, gold, white, orange, crimson, pink, void. `QZPortalPalette.apply(node, name)`. Each effect is made in the palette that fits it (the waypoint is gold, the beam cyan, the shadow step void), which is its default palette. The pale poof smoke keeps its color.
- Global quality: `QZPortalQuality.set_scale(get_tree(), 0.5)` scales the particles; below 0.5 it also leaves out the soft glows and the extra sparkles, below 0.25 the big parts (they cost the most to draw).

## Ground

- Ground parts (marks, rings, floor glows) wrap onto floors, slopes and steps (`ground_mode`, default Decal-like; they need a floor that writes depth). Flat Plane draws them as flat sheets. `ground_box_top` (0.15 m up from the mark's center), `ground_box_bottom` (1 m down) and `ground_max_slope` (35 degrees) limit what is painted.

## Your own colors

In your project make a new resource of type `QZPortalColors`, set its colors and drop it in an effect's `custom_palette` slot. No file in `addons/` needs editing.

A flat ground part with your own shader wraps once you add the pair to the effect's `ground_wrap_shaders` (shown in the Inspector while a part has no entry).

## Size

Scale the effect, or a parent of it, like any node: particles, lights and pixels follow the next time it plays. With an uneven scale the particles use the average.

## Changed in 1.1.0

New

- Portal effects follow their node scale (applied the next time they play).
- Ground circles, rings and floor glows wrap onto floors, slopes and steps by default (`Flat Plane` draws them as before). In the editor their box is outlined while the effect is selected.
- Your own colors with a `QZPortalColors` resource.

Fixed and improved

- Fixed things behind a portal showing through it.
- Fixed multiple rendering issues with smoke and particles.
- Improved light settings.
- Various other fixes and quality improvements.

Check when updating

- Effects you had scaled now look bigger or smaller to match.
- Effects you copied keep flat ground parts until `ground_wrap_shaders` is filled: copy it from the pack's scene.
