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

## Exposure

Keep it still and tune the lamps: the Sanctum is at 1.0 nearly everywhere, 0.86 on the roof and 1.1 in the darkest rooms, though its
real lux run from 8 to 40,000. Change zones over about a second at the threshold, exposure, fog and ambient together. Check each zone's hero frame for burnt whites round lamps
and for a floor that is black without a reflection in it.
