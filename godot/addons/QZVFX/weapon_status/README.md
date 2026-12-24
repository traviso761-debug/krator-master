# Weapon Status VFX (version 1.1.0)

18 effects for Godot 4 that go on any weapon, whatever its model: enchantments (fire, frost, lightning, poison, shadow, holy, stone, nature, arcane, blood), moments (hit, flare, charge, break, vanish) and auras (glow, orb, trail). Swords, axes, hammers, spears, bows, staffs, shields. No models are included except one sword for the showcase; the effects work on yours. Forward+ or Mobile renderer; turn on glow / bloom in your Environment to see them at their best.

## Set up a weapon (in the editor, no code)

1. Open your weapon scene and select the weapon's mesh node (the `MeshInstance3D`, or the node that holds it).
2. Add a `QZWeaponZone` as a child of it. It shows as an orange box. Move, rotate and scale it like any node: its scale is its size in meters. Wrap it around the part you want to cover: the blade, an axe head, a staff's crystal, a bow limb. For several parts add several zones.
   - The box's long side is the direction. The effect grows from the hilt (the end nearest your mesh's origin) to the tip; turn on `flip` on the zone if it goes the wrong way.
   - The effect shows only on the weapon's own surface inside the box. Make the box a little bigger than the part, not smaller.
3. Drag an effect scene from `effects/` (for example `enchants/fire.tscn`) onto the same mesh node. It becomes a sibling of the zone and finds it by itself. It plays in the editor right away, and in the game when the scene starts.
4. In the Inspector set `Palette`, `Intensity`, `Speed`, `Fade In` and `Fade Out` as you like. Save. Nothing in your mesh or materials was changed.

The tree looks like this:

```
Sword (Node3D)
  Blade (MeshInstance3D)       <- your mesh
    QZWeaponZone               <- box around the blade
    fire                       <- effects/enchants/fire.tscn
```

The zones belong to the weapon, so every effect you put next to them uses the same ones. A zone inside an effect's own node is used by that effect alone. With no zone anywhere the effect covers the whole weapon.

### Swapping one effect for another

- In the editor: delete the effect node and drag another effect scene onto the mesh node. The zone stays, nothing else to redo.
- In the game: make the effect from code and stop the old one:

```gdscript
@export var enchant: PackedScene          # any scene from effects/, set in the Inspector
@onready var blade: Node3D = $Sword/Blade
var _fx: QZWeaponFX

func enchant_with(scene: PackedScene) -> void:
    if _fx:
        _fx.stop()                         # fades out
    _fx = scene.instantiate()
    _fx.free_when_done = true              # removes itself once it has faded
    blade.add_child(_fx)                   # next to the zone; plays at once
```

- Two effects at once (a fire blade with a holy aura): add two effect scenes. They share the zones.
- Zones move: change a zone's position or size while the game runs (a glow that climbs the blade) and the effect follows. Zones you add or remove are picked up the next time the effect plays.

## Use

- The effect starts with the scene (`autoplay`). From code: `fx.apply(weapon)` or `fx.play()`, later `fx.stop()` (it fades out). `finished` is sent when it is over.
- Enchants and auras stay until `stop()`. Moments (hit, flare, charge, break, vanish) play once: call `play()` each time, or turn on `mode = repeat`.
- `pulse(world_point)` fires the burst of an effect at a point (a block, a hit).
- Colors: `palette` (ice, fire, toxic, electric, shadow, stone, gold, life, white, red, cyan, blue, green, purple, pink), or your own `QZWeaponColors` resource in `custom_palette`. The effect also has `intensity`, `speed`, `fade_in` and `fade_out`.
- Code: `apply(model)`, `play()`, `stop()`, `restart()`, `pulse(point)`, `set_palette(name)`, `set_intensity(0..1)`, `set_speed(x)`, `set_quality(0..1)`, signals `impact(strength)` and `finished`.
- Many weapons at once: every effect is a plain scene, so you can instance and pool them like any other. `QZWeaponQuality.set_scale(get_tree(), q)` sets the particle amount of all effects at once (1.0 is everything, lower leaves out the extras, lights and finally the particles; the glow on the weapon stays).
- Zones follow the weapon, so a swinging or animated weapon needs no update.
- Cost: each glow layer draws the weapon once more (only the part inside its zone shows).

## Effects

In `effects/`:

- `enchants/fire.tscn`: The blade burns: a skin of flames rises off it all along its length, with embers and smoke above
- `enchants/frost.tscn`: Ice grows along the blade in small crystal spikes, with cold mist rolling off it and glints in the frost
- `enchants/lightning.tscn`: Forked arcs hop along the blade and sparks jump off it
- `enchants/poison.tscn`: Green bubbles swell on the blade and pop, fumes curl off it and drops of venom fall
- `enchants/shadow.tscn`: Dark smoke pours off the blade, with wisps of shadow rising
- `enchants/holy.tscn`: The blade glows with golden light; sparkles twinkle on it and motes of light rise
- `enchants/stone.tscn`: Chunks of rock float up off the weapon's head and fall back, with dust around it
- `enchants/nature.tscn`: Leaves unfurl on the weapon and drift off it, with pollen rising
- `enchants/arcane.tscn`: Glowing runes rise off the weapon's head, with sparkles and a violet glow
- `enchants/blood.tscn`: Blood beads swell on the blade and run off it in drops
- `moments/hit.tscn`: Sparks thrown off the weapon with a short flash: play it when a blow lands
- `moments/flare.tscn`: A big burst of light with stars, rays and falling sparks: a block, a parry, a spell cast
- `moments/charge.tscn`: Light gathers on the weapon while you hold it; stop() lets it go in a burst
- `moments/break.tscn`: The weapon bursts into shards and chips with a puff of dust and a spray of sparks
- `moments/vanish.tscn`: The weapon dissolves into drifting motes and dark smoke
- `auras/glow.tscn`: A soft light along the marked part with sparkles and motes drifting off it: bow limbs, a shield's face, a blade
- `auras/orb.tscn`: A ball of power sits in the marked part, with a halo, sparkles and motes circling off it: a staff head, a gem
- `auras/trail.tscn`: Light and motes stay in the air behind the weapon as it moves: an arrow, a bolt, a thrown axe

`effects/effects_showcase.tscn` shows all of them on one sword (`shared/showcase/sword.glb`; it is only for the showcase).

## Your own colors

In your project make a new resource of type `QZWeaponColors`, set its colors and drop it in an effect's `custom_palette` slot. No file in `addons/` needs editing.

## Size

Particles are sized in meters for a normal weapon. For a very large or small one, scale the `QZWeaponFX` node.
