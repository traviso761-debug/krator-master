# Character Effects VFX (version 1.1.0)

22 effects for Godot 4 that go on a character or any other 3D model, static or animated: status effects, dissolves, outlines, hit flashes, and ghost, cloak and shield forms. Forward+ or Mobile renderer; turn on glow / bloom in your Environment to see them at their best.

## Use

- Make an effect a child of your character: it applies itself to its parent. Or from code: `fx.apply(model)`, later `fx.stop()`.
- Your materials and mesh nodes are never changed: the effect adds its own internal copies of the meshes, so several effects stack (frozen + outline) and nothing extra is saved in your scene.
- Dissolve, ghost and cloak stand in for your materials and copy their color, texture, roughness, metal and normal map (StandardMaterial3D; a custom shader's `albedo` / `albedo_color` color and `albedo_texture` are picked up too).
- A dissolve leaves the model hidden when it is done (`finished` signal); `stop()` brings it back (call it before you materialize the same model). `materialize` is the way in.
- Only one of dissolve / ghost / cloak at a time on a model (they all replace its materials); the other effects stack with them.
- `shield_bubble`: call `fx.pulse(world_point)` where it was hit.
- Code (`QZCharacterFX`): `apply(model)`, `play()`, `stop()`, `restart()`, `pulse(point)`, `set_palette(name)`, `set_intensity(0..1)`, `set_speed(x)`, signals `impact(strength)` and `finished`.
- Palettes: ice, fire, toxic, electric, shadow, stone, gold, life, white, red, cyan, blue, green, purple, pink.
- Graphics setting: `QZCharacterFXQuality.set_scale(get_tree(), q)` sets every effect at once. 1.0 is everything; 0.75 or less updates particle trails half as often (and below 0.5 drops the extra decorations); 0.45 or less also drops the effect lights and the flames or aura around the body; 0.2 or less keeps only the look on the model. Outlines stay whole.
- Made for a character about 1.8 m tall; for much bigger or smaller models, scale the effect. Blend shapes are not followed.
- Each layer of an effect draws the model once more.

## Effects

In `effects/`:

- `statuses/frozen.tscn`: Glossy faceted ice creeps up the body with frost, glints and a cold rim; flakes and mist fall off it
- `statuses/burning.tscn`: Charred skin with glowing ember cracks, flames licking off the outline, embers and smoke rising
- `statuses/poisoned.tscn`: Wet slime creeps over the body with glowing veins and swelling bubbles; bubbles, fumes and drips come off it
- `statuses/electrified.tscn`: Forked arcs crawl over the body, current writhes across the skin, sparks jump off and the light flickers with them
- `statuses/cursed.tscn`: Dark corruption veins throb across the skin inside a smoky violet aura, with gloom and spiraling wisps
- `statuses/petrified.tscn`: Rough cracked stone climbs the body until it stands still; dust and chips fall off
- `statuses/golden.tscn`: Polished gold pours up the body with studio reflections, a sweeping glint and sparkles
- `statuses/heal.tscn`: Bands of light rise up the body, two strands of motes spiral around it and pulses spread over the floor
- `hits/hit_flash.tscn`: A white flash over the whole body with a burst of sparks and streaks off the skin
- `hits/damage_flash.tscn`: A red flash over the whole body that lingers a little longer, with droplets of light thrown off
- `forms/ghost.tscn`: A see-through spirit with a glowing edge, wisps streaming up through it and a lower body that trails away
- `forms/cloak.tscn`: Invisibility: the body turns into a lens that bends the world behind it, with a faint shimmering edge
- `forms/shield_bubble.tscn`: An energy shield with a honeycomb that lights up in waves; pulse(point) ripples it where it was hit
- `outlines/outline_select.tscn`: A flowing gold outline and a turning ring on the floor: selected
- `outlines/outline_enemy.tscn`: A pulsing dashed red outline and ring: an enemy or a marked target
- `outlines/outline_friend.tscn`: A steady green outline and ring: an ally or something to use
- `outlines/xray.tscn`: Where something is in front of the model it shows through as a glowing silhouette with scan lines
- `dissolves/dissolve_burn.tscn`: The body chars, cracks with embers and burns away from the feet up along a ragged flame front
- `dissolves/dissolve_magic.tscn`: A wavy edge of light takes the body from the head down, a lattice of runes lighting up before it goes
- `dissolves/dissolve_digital.tscn`: The body breaks into voxels that blink, drift off and rise away
- `dissolves/dissolve_shatter.tscn`: The body freezes white, cracks into facets and breaks apart into falling shards and cold mist
- `dissolves/materialize.tscn`: The body is built out of light from the feet up: sparks gather in, a glowing edge climbs it and a hologram grid settles

`effects/effects_showcase.tscn` shows all of them on the included character (`shared/showcase/character.glb`).

## Ground

- Ground parts (marks, rings, floor glows) wrap onto floors, slopes and steps (`ground_mode`, default Decal-like; they need a floor that writes depth). Flat Plane draws them as flat sheets. `ground_box_top` (0.5 m up from the mark's center), `ground_box_bottom` (1 m down) and `ground_max_slope` (50 degrees) limit what is painted.

## Your own colors

In your project make a new resource of type `QZCharacterFXColors`, set its colors and drop it in an effect's `custom_palette` slot. No file in `addons/` needs editing.

A flat ground part with your own shader wraps once you add the pair to the effect's `ground_wrap_shaders` (shown in the Inspector while a part has no entry).

`preview_model` is the model an effect previews on in the editor when it has none.

## Size

Scale the effect, or a parent of it, like any node: particles, lights and pixels follow the next time it plays. With an uneven scale the particles use the average.
