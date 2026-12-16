# Volumetric Fire (version 1.1.0)

Volumetric fire for Godot 4: flames that have real depth from every side, from above too, with sparks, lit smoke, heat haze and glowing coals. Fourteen fires made to be recolored, scaled and reused.

## Fires

- `burning/`: candle, torch, campfire, embers, brazier, bonfire
- `classic_fire/`: classic_fire
- `flame_jet/`: flamethrower, vent
- `fireball/`: fireball, comet (a projectile)
- `fire_zone/`: pillar, ring, wall

## Use

- Drop an effect scene into your level. From code: `play()`, `stop()`, `set_palette(name)`, `set_intensity(0..1)`. Scale the node to change the size of the fire.
- Classes: `QZFireVolumetric`, `QZFireVolumetricJet` (`aim_at(point)`, `fire(on)`, `burst(seconds)`), `QZFireVolumetricProjectile` (`launch(from, to, speed)`, signal `hit`). Every Inspector option has a tooltip.
- In your Environment turn on glow / bloom and use the Filmic (or ACES / AgX) tonemapper: the hot parts are drawn brighter than white so they bloom.
- Flames hide behind solid things, so floors and walls must write depth (any ordinary material does).

## Quality

Each fire has `quality_level`: Use Global, High, Medium, Low, Very Low or Custom. For all fires set to Use Global:

    QZFireVolumetricQuality.set_level(get_tree(), QZFireVolumetricQuality.Level.LOW)

Fire costs more the more of the screen it covers. Lower levels draw simpler flames and fewer sparks, then drop light shadows, heat haze, smoke and the light itself.

`fire_volumetric/fire_volumetric_showcase.tscn` shows all the fires. The character in it is from the Universal Animation Library by Quaternius (CC0).
