# Light

The numbers are the Sanctum's, for Godot 4.7.2 Forward+, AgX, exposure 1.0, physical units off. Treat them as starting points
for a room of the same size, and scale by area.

## The parts and what each is for

1. **Say the source.** A window, a lit screen, one lamp. Each gets one light that carries the room.
2. **An `AreaLight3D` for whatever glows** (a window, an onyx wall, a trough). Set `area_normalize_energy = false`; energy is then per
   square metre, so a large panel wants a small number.
3. **A `SpotLight3D` from far away for the sun in a room** (attenuation 0, narrow, shadowed): a real `DirectionalLight3D` cannot be
   given to one room alone. Compute its direction from the site's latitude, day and hour.
4. **VoxelGI for the bounce**, one box a zone, baked at run time from plain-coloured stand-ins and cached by a hash of the geometry.
   SDFGI gave almost black; LightmapGI cannot be baked from a script.
5. **One `ReflectionProbe` a room** (box projection, updated once), and SSR over it on polished floors.
6. **Volumetric fog**, thin: it is what makes a shaft a shaft. `volumetric_fog_emission_energy` stays 0.
7. **A small ambient that is not black**: cool where the lamps are warm.

| Light | Size | Energy |
|---|---|---|
| Lit onyx or alabaster screen | 16 x 15 m | 0.34 |
| Window in a drum | 4.2 x 25 m | 0.26 |
| A square's daylight, from a gallery's mouth | 7.4 x 8 m | 1.1 |
| Slab of daylight down a corridor | 7.6 x 22 m | 0.13 |
| Lancet window | 1.5 x 5 m | 0.8 to 1.0 |
| Operating lamp | 2.2 x 0.9 m | 1.0 |
| Alabaster ceiling | 8.2 x 3.7 m | 0.17 |
| Lamp trough over a wall of small things | 6.4 x 0.18 m | 5.5 |
| Open sky as a panel | 130 x 90 m | 0.004 |
| Sun through a window (spot, attenuation 0) | | 4 to 9.5 |
| Lamp on a table or under a lantern (omni) | range 7 to 9 m | 0.9 to 2.0 |

**The bake sees plain colours, not shaders.** Each material needs a stand-in of its mean colour as drawn: the scan's linear mean, then
whatever greying, tint and gain its shader applies, in that order. Print the list once and read it: a wood that is brown on the wall and
orange in the list will turn the room orange, and it will look like a lamp's fault.

## Keep light in its room

Give every zone its own render layer. Its lamps' `light_cull_mask` **and** `shadow_caster_mask` hold that layer and the people's
only. Then no unshadowed lamp shines through a wall into the next room, and another room's cornice throws no bands across this
one's window. People are on every layer. It allows about 18 zones; show only the neighbours of the zone one is in.

## Looks that worked

- **Gold and blue.** Lamps near (1.0, 0.78, 0.50) with an ambient near (0.4, 0.5, 0.7) at a tenth of their strength. Deeper amber
  turns red as it falls off.
- **Backlight.** One figure between a lit screen and the visitor is worth ten lamps.
- **Depth in the dark** comes from rows of small lamps at known distances and their reflections in water or polished stone, not from
  more ambient.
- **A sleeping room**: slits of cold daylight, one warm lamp, dust. When it wakes, raise the lamps **and** the baked bounce
  (`VoxelGI.data.energy`) **and** the fog's share of it, or the walls stay lit by lamps that are off.
- **A tower into cloud**: dome and fog in the same colour in the same colour space (`fog_light_color` is sRGB, a shader's uniform is
  linear: `.linear_to_srgb()`), and `fog_height_density` below 0, so that the fog grows with height.
- **One day a year.** Write the sun's ray as a function of depth, `y(z)`, and cut every opening along the axis from it.
- **Mirrors**: normal = the bisector of the ways to the sun and to the target. Compute it; it will look designed because it is.

## Air, room by room

The first draft gave a zone one air, and every small room in it turned to brown or white milk. What did it was not the fog's density but
the **share of the bounce that the fog takes** (`volumetric_fog_gi_inject`, 0.6 by default): a lit small room fills its own air with light.

- A room's own values lie over its zone's: `z.set_meta("airs", [{"box": AABB, "fog", "gif", "exp", "ambe"}])`. The host eases between them.
- `gif` 0.6 in a hall with one great shaft, 0.2 in a lit room, 0.08 to 0.12 in a small one. Density 3 to 6 indoors in every case.
- A shaft is seen by its lamp's own `fog` energy, not by the room's density. Raise the one, never the other.
- The fog keeps 92% of itself from frame to frame. After a lift, a capsule or a camera put elsewhere, start it afresh as a running mean
  (`sanctum.gd`, `_tick_fog`), or the new room is seen through the last one's air. This also spoils pictures taken in a batch.

## The last guard of a palette

A law such as "no red anywhere" cannot be kept by choosing lamps: warm light falls off through red, and AgX leaves warm darks without
any blue. Put a colour table last (`Environment.adjustment_color_correction`, an `ImageTexture3D` made at start: `sn_grade.gd`) that turns
the forbidden hue to the nearest allowed one and caps the saturation of darks. Choose its numbers on pictures already taken
(`sanctum/tools/grade_preview.py`): seconds a try and no render.

## Cheap and right

- **An overcast sky throws no tree shadows.** One big soft panel does, badly. Let the trees cast nothing and lay a radial stain under each.
- **A lamp that stands for an opening follows the opening**: slits of light go to 0 as the shutters open, or they read as neon.
- **Glass is not a constant glow.** A dark inside, a bright rim, one highlight.
- **Wet paving** gives an open court its contrast and shows every lamp twice.
- **Snow lies where the winter sun cannot reach**: against the foot of whatever stands on the sunward side. It dates the day by itself.

## Exposure

Keep it still and tune the lamps: the Sanctum is at 1.0 nearly everywhere, 0.86 on the roof and 1.1 in the darkest rooms, though its
real lux run from 8 to 40,000. Change zones over about a second at the threshold, exposure, fog and ambient together. Check each zone's hero frame for burnt whites round lamps
and for a floor that is black without a reflection in it.
