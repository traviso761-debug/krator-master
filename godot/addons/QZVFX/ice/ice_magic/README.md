# Ice Magic VFX (version 1.1.0)

21 ice spells for Godot 4, built from 3D crystals that form, fly and shatter. Made in Godot 4.7.

Open `ice_magic/ice_magic_showcase.tscn` and run it (F6) to see all of them.

## The spells

- **Projectiles:** glacier lance, rime crescent, rime orb, shard volley
- **Spells:** frost nova, frost beam, frost breath, glacier serpent, hex crystal
- **Eruptions:** crystal bloom, frozen wave, glacial cleave
- **Areas:** ice cyclone, icicle storm
- **Wards:** glacier aegis, ice wall
- **Impacts:** ice hit, comet fall, frost blades, titan's fist
- **Casts:** ice cast

## Use

Drag a spell into your scene. Each one starts at its origin (on the ground, Y up) and goes forward (-Z).

From code:

```gdscript
var spell := preload("res://addons/QZVFX/ice/ice_magic/projectiles/glacier_lance_magic.tscn").instantiate() as QZIceMagic
spell.autoplay = false
spell.free_when_done = true
add_child(spell)
spell.global_position = $Hand.global_position
spell.impact.connect(func(strength: float) -> void: print("hit ", strength))
spell.cast_to($Enemy.global_position)
```

- `play()`: cast where the node is, forward (or at `target`).
- `cast_to(point)`: cast from the node toward a point. Area effects are centered on it.
- `cast_on(node, 1.8, keep_following)`: cast at a node; with `keep_following` it is tracked.
- `cast_at(point, direction)`: put the effect there and cast.
- `stop()`: end it.
- Signals: `impact(strength)` (shake your camera, deal damage) and `finished`.

Frost beam, ice cyclone, icicle storm, glacier aegis and ice wall stay until you call `stop()`. To end one by itself, set its `duration` in seconds (-1 = until `stop()`); it takes another second or two to break apart.

## Inspector

- **Quality:** `detail` Low, Medium, High or Ultra.
- **Targeting:** `target`, `follow_target`.
- **Playback:** `duration`, `autoplay`, `start_delay`, `speed`, `free_when_done`, `mode` (once or repeat) with `interval`.
- **Look:** `palette`, `custom_palette`, `intensity`, `light_scale`.
- **Impact:** `shake`, `light_energy`, `light_time`.

Palettes: ice, glacier, teal, purple, green, orange, crimson, pink, ink, white. For your own colors, make a `QZIceColors` resource and drop it in `custom_palette`.

The spells change no screen settings. MSAA (Project Settings, Rendering, Anti Aliasing) makes the crystal edges smoother.
