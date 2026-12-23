# The hero slice

One place and one person at the quality Krator is aiming for: a cliff-top path on the Oidong high rift's rim, late in the afternoon, and
a man in wool walking along it. Everything is Godot 4.7 Forward+. Nothing here changes a world that does not ask for it.
`PLAN.md` beside this file is what it would take to bring the rest of Krator up to it.

```
godot --path godot res://hero_walk.tscn       # play: W A S D, Shift runs, the mouse turns the camera, the wheel brings it nearer
                                              # T he walks the path himself, 1 the grade, 2 the clothes' own swing, 3 a gust of wind
godot --path godot res://hero_studio.tscn     # him alone
godot --path godot res://hero_rim.tscn        # the land alone, with a flying camera
godot --path godot res://walk.tscn -- --third-person --hero-pc      # him in any Krator world, in place of the walker's figure
godot --path godot res://walk.tscn -- --third-person --hero-gait    # the preset's own figure, in its own clothes, moving as he does
```

A checkout needs `git lfs pull --include="godot/data/hero/**"`. Every scene takes `--shot-batch=<json>`; the scripts' heads say what goes in it.

## The hero

| File | What it does |
|---|---|
| `hero_char.gd` | Builds him from `data/hero/char/hero.bin` and drives him: `build()`, `stand(height, normal)`, `drive(dt, velocity, yaw)`, `wind` |
| `hero_motion.gd` | His motion: which captures and how much of each, springs, breath, gaze, blinks, and feet that stay where they came down |
| `hero_weave.gd`, `shaders/hero/cloth_pose.gdshaderinc` | The clothes' points, worked out once a frame by a compute pass; depth, shadow and colour all read the result |
| `hero_walker.gd` | Him under a player's hand, and the camera behind him |
| `hero_stand_in.gd` | Him in the place of the walker's figure in Krator's worlds (`--hero-pc`); rays from the walker's own colliders put his feet down |
| `hero_gait.gd` | His strides and his feet on any of Krator's human figures (`--hero-gait`), whatever its height and build; see below |
| `hero_dust.gd` | Dust where a boot lands or pushes off on loose earth |
| `shaders/hero/char_light.gdshaderinc` | How cloth, skin, hair and leather take light; the shade and the air are the land's own (`ground_light.gdshaderinc`) |
| `shaders/hero/hero_{cloth,skin,hair,eye,leather,dust}.gdshader` | One for each thing he is made of |
| `tools/hero_cloth/`, `tools/hero_motion/` | The bake: tailoring, cloth simulation, hair, leather, gaits. Each has its own readme |

**The clothes** are cut from flat patterns, sewn, and simulated through every gait and through gusts, offline. What the cloth does of
itself is kept as an average and 32 to 72 shapes a garment, with an amount of each for every point of the stride. At run time the amounts
are mixed as the gaits are mixed; a damped swing answers wind and changes of pace; the scarf's loose end ripples. No cloth is simulated in
the game.

**The motion** is five gaits and an idle, captured from people, on one stride clock. Speed picks the two nearest. On top of them: the hips
lead a turn and the shoulders follow, he leans into a change of pace, his head stays steadier than his chest and looks where he is going,
his fingers close as he runs. A planted foot is held where it came down, by the heel and then by the ball; it lies along the ground,
rises before a kerb, and lets the hips sink on a slope.

**The skin** has pores and fine lines at their true size, light that bleeds a few millimetres past the edge of a shadow and comes red
through the ears. **The hair** is strands, 25,000 of crop and 8,200 of beard, each a ribbon turned to the eye and never thinner than the
picture can hold. **The cloth** has a weave, fibres that stand off it and catch a low sun, wrinkles where the simulation says it is squeezed.

**On Krator's own figures** (`hero_gait.gd`) the same strides run at the scale of the figure's legs, from the way its own idle clip
stands, and are written into its skeleton where its clip would be. Everything after that is the figure's: posture, cloth, hands, gaze,
blinks. Thighs that would run into each other are parted as before, and the feet put back where they stand. It moves a figure on foot;
in a saddle and in a fight its clips have it. It needs no garments of its own, so it is the first piece that can go to every player
character. Tried on the man at three builds, about 1.45 m, 1.65 m and 2 m tall; the women's body is not in the checkout this was made in.

### Numbers

| | |
|---|---|
| Triangles | 460,000 at four metres, 613,000 in a close-up |
| Draws | 15, and as many again for each shadow split he is in |
| Files | `hero.bin` 52 MB, 3.8 MB of textures |
| Built in | about 1.3 s |
| Script time | about 1.2 ms a frame on a slow server core; the motion on a preset's figure adds 2 to 3 ms there. Not measured on a player's machine |
| Graphics time | **not measured**: everything so far was drawn in software. The first run on a real card should be timed before this goes further |

### Tests

`godot --headless --path godot --script res://tests/hero/hero_char_test.gd` : feet that hold, on the flat, on slopes and on rough ground;
joints that never jump; starts, stops and turns. `.../hero_stand_in_test.gd` : the same in a physics world, with a ramp, a kerb, a moved
origin and a saddle. `.../hero_gait_test.gd` : Krator's own figure moving so, at three builds. `.../hero_walk_test.gd` : the scene as it is
played, by its keys.

### What he is not yet

- **One man, one build, one outfit.** The shapes hold for the body they were simulated on. The character creator's sliders do not reach him.
  A second outfit is a cutting table and a bake; a second body is the whole bake again. Many bodies want either a bake for each of a few
  builds and a blend between them, or a small net that predicts the shapes from the build.
- He walks, runs, turns, stands and stops. He does not jump, climb, sit, swim, ride, fight or hold anything.
- His face does not move beyond the eyes, the lids and the breath.
- The skin's fine relief is drawn by a script: the library has no human skin close up (`core/materials/PROMPTS-NEEDED.md`, section 109).
- The idle comes from the 100STYLE captures (CC BY 4.0). Its credit line must ship with the game: `tools/hero_motion/SOURCES.md`.
