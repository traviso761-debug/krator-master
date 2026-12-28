# Building a zone

A zone is one GDScript file with three things: `KEYS` (the library materials it wants), `materials(mats)` (its own), `build(z)`.
Start from `godot/sanctum/tools/zone_template.gd`, a complete room of 110 lines, and look at it in another zone's place:

```
godot --path godot res://sanctum.tscn -- --zones=refuge --try=refuge=res://sanctum/tools/zone_template.gd
```

(every Godot run goes through `python3 tools/harness.py lock`, see `CLAUDE.md`).

## The first hour on a machine without a graphics card

All of the Sanctum was made in a container of four cores and 16 GB. Nothing about the method needs a GPU; the frame's cost does, and stays unknown until one has seen it.

```
git lfs pull --include="core/materials/library/<set>/*,..."      # only the sets the zones' KEYS name; a pointer file draws flat grey
godot --headless --path godot --import                           # once in a fresh checkout, some minutes
printf '[threading]\n\nworker_pool/max_threads=20\n' > godot/override.cfg      # four workers can all wait for one lock (pitfalls.md, "Working")
echo godot/override.cfg >> .git/info/exclude                     # this machine's own: never in git
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json KRATOR_VRAM=none      # Vulkan on the processor; textures left as they are, not packed at every start
python3 tools/harness.py lock --desc "a first picture" --priority --lane rtx --stall 10 -- xvfb-run -a -s "-screen 0 1920x1200x24" \
  godot --rendering-driver vulkan --audio-driver Dummy --path godot --resolution 960x540 res://sanctum.tscn -- --zones=petitions --shot-batch=<batch>.json
```

- A line of a batch is `{zone, eye, at, fov, out}`, eye and at in world metres. It may also press a prompt (`use`), set a state (`do`), let time pass
  (`run`), wait for somebody (`until`), say where the visitor stands whose shadow falls (`me`), or try the bounced light weaker or stronger in that one picture (`gi`).
- Keep the log of a run that died: one of the Sanctum's six hundred did, exit 134, and the next run had written over the only witness.
- The scene says at its start `168 stones read in 2225 ms; missing []`. What stands between the brackets has not been pulled.
- Reckon with 30 to 90 s before the first picture, then 10 to 70 s each at 1280 x 720 (the open roof up to 170). 1.5 GB for the engine and up to 1.7 GB for a large zone.
- One render, and beside it one headless job: the tests, the dumps and every check of geometry run without a renderer, in seconds to three minutes.
- A picture made this way is the same renderer's picture (Forward+, the same shaders). What it cannot tell is the frame time, and whether a driver of a
  real card reads a shader otherwise. Say so in every report.

## Axes and order

- One comes in at the zone's origin and walks along **-z**; +x is to the right; y is up from the zone's own floor. The zone's frame
  puts it in the building, so a room never knows its place in the world. Two rooms that mirror each other share one script and a sign.
- Write a room in this order and look at it after steps 3 and 5: (1) floor and its collider, (2) walls with their openings,
  (3) the ceiling and what carries it, (4) the light, (5) what stands there, (6) what one does there, (7) sound, dust, small life.

## The mason's kit (`sn_kit.gd`)

Everything is drawn by material key, in metres, with UVs in metres, so stone is one size on every wall.

| Call | For |
|---|---|
| `push(xf)` / `pop()`, `at(p, yaw)` | another frame. `at` turns +z to (sin yaw, 0, cos yaw) |
| `flat(key, poly, y, up)`, `band(key, outer, inner, y)` | floors, ceilings, borders |
| `wall(key, a, b, thick, y0, y1, openings, o)` | a wall with any number of openings. The inner face lies on a to b; the thickness goes away from `o.at`; an opening is `{s, w, y, h, head, n, rise, fill, fill_d, shut, nosill, deep}`, `s` measured from a; `o.orders`, `od`, `os` recess it. Colliders come with it. Two rooms that share a wall each draw their own face of it, and each brings its reveal to the middle: `deep` says how far in this side goes |
| `pier`, `cruci`, `prism`, `taper`, `rib` | piers with a stepped plan, solids by outline, arches that stand free |
| `sweep(key, path, profile, y, {closed, at, caps})` | skirtings, strings, cornices, coffers: `prof_skirt`, `prof_string`, `prof_steps`, `prof_coffer`. The profile grows **toward `at`**: the room's middle for a skirting, a point outside for a cornice. An end that stands free wants `caps`, or a block to stop against |
| `sheet(key, rows, closed, side)` | anything smooth: vaults, cloth, bells. Repeat the first point last when closed |
| `panel(key, a, b, c, d, n)` | a leaf one reads or looks at whole: UV 0 to 1 over it (a written page, a banner) |
| `lathe`, `tube`, `ball` | turned, bent and round things |
| `stair`, `helix`, `helix_wall`, `helix_guard` | steps with a ramp under them for the feet |
| `part(name)` + `put(name, xf)` | a thing drawn many times (one MultiMesh); its colliders go with it |
| `sol_box`, `sol_floor`, `sol_hull`, `sol_cyl`, `sol_prism` | colliders. Never a one-sided trimesh. A stepped pier or plinth gets `sol_prism` of the outline it is drawn with: a box stops one at its corners, at nothing |

Traps: a wall is drawn only on the side of `at`, so put a `cast_only` box where the sun must not pass; recessed orders widen an
opening outward, so its head plus `orders x os` must stay under the wall's top; a loop variable may not shadow a parameter.

**The floor through a wall is yours to lay.** An opening draws its own threshold, 4 mm above the wall's foot and as wide and deep as the
recessed opening; with `nosill` it draws nothing, and between the two rooms' floors there is a strip of sky as wide as the wall is thick. It
was the commonest hole here (thirteen of twenty). Lay the floor of one of the two rooms on through the wall, under the recess too, and keep
every other thing on that strip out of the 3 to 5 mm where a threshold lies.

## The zone (`sn_zone.gd`), called as `z.call("...")`

| Call | For |
|---|---|
| `omni`, `spot`, `area` | lamps; energies in light.md. They light this zone only |
| `bounce(centre, size, o)` | the VoxelGI box, baked once and cached; `yaw` turns it, `more: true` adds a second for another axis. How many of the zone's lamps go into it: `"bounces"` in the plan (light.md, "Which lamps bounce") |
| `probe(centre, size, o)` | what a polished floor reflects. Taken once: after a room has changed for good (woken, lit), call `look_again()`. `ambc`, `ambe`: inside this box that ambient light and no other (a covered walk round an open court). In a zone under the sky every place needs one, or it mirrors the sky |
| `use(p, prompt, callable, o)` | something to do. The callable returns true when it did something |
| `door(...)`, `bronze(...)`, `swing(...)` | leaves that open for the visitor and for residents: into the wall, into the wall heavily, on hinges (`rest`: how far ajar they stand) |
| `mover(name, kit, xf, solid)` | what moves. Carry people by the platform's own transform in `pticks` |
| `tick(callable)`, `pticks` | each frame; each physics step before the walker's |
| `prop(key, p, yaw)`, `figure(glb, p, yaw, height, o)` | catalogue pieces, statues, machines, dressed in this building's palette by `z.set_meta("dress", {...})` |
| `stores()`, `portieres(...)` | what the residents' plan puts here: goods, curtained doors |
| `dust(...)` | motes in the light |
| `shafts(name, frame, windows, sun, lo, hi, {...})` | the sun in a room's air, one body of light a window (light.md, "The sun in the air"); null when the switch `sn_shafts` is off |
| `set_meta("airs", [{"box", "fog", "exp", "gif", ...}])` | a room's own air and exposure: a small room in a tall zone wants a third of its fog |
| `set_meta("look", [[name, eye], ...])` | where the hole finder is to stand besides the plan's rooms: every walk, bridge and gallery that is no room |
| `static func blind(k)` beside `build` | a room that opens on a great court and is not always drawn: what its doorway looks like from far off (its door, shut). The host shows it exactly while the room is away |
| lamp options | `shadow`, `cube` (straight edges stay straight), `size` (softness), `blur`, `bias`, `nbias`, `spec`, `fog`, `gi`, `far`, `att` (0: a sun), `live` (moves or fades), `nogi` |

The host gives `toast(title, text)`, `sound(name, at, loudness)`, `set_flag` / `has` / `flag` (a story's memory), `bow()`, `ride(...)`.

## What a hand can do

`z.use(p, prompt, callable, o)` is the one list. The key takes what one looks straight at, or else the nearest of it that one faces, Alt outlines all of it, Ctrl what holds things and what can be taken, the tests stand at each. Its options:

| Option | For |
|---|---|
| `sub`, `reach` (3.2 m), `until` | the second line; how near; a Callable that is true once the thing is done with |
| `kind` | `use`, `read`, `look`, `talk`, `store`, `take`; otherwise from the prompt's first word. It gives the colour, and whether Ctrl shows it |
| `id`, `name` | what the shapes and the tests call it; what is said while Alt is held |
| `shapes` | nodes to outline, for whatever has a node of its own (a chest, a cup, a lever) |
| `toward`, `view`, `wide` | a prospect: offered only to whoever looks at it; not a thing that has a shape near by; not visible from any one spot |

What has no `shapes` gets them from `things.json`: run `tools/outline_boxes.gd --of=<zones> --dump=<folder>` after the room has changed, then `tools/outline_sheet.py`, and look. Notes stand in one table by room (`sn_lore.gd`),
chests and what lies about in another (`sn_goods_text.gd`): the builders know nothing of them, and a room can be furnished with words after it is finished. **What a visitor may take is put there for that**; what belongs to the residents is
looked into and stays (`"sealed"`), or the sim's ledger no longer adds up.

A new building does not write any of this again. It extends `sanctum/sn_touch.gd` by a few lines and brings its own words, things and file of shapes: `godot/krator/interact/README.md`, "A building with tables of its own";
`godot/tests/touch_host_test.gd` is the smallest one there is.

## People

Give each zone its places in the residents' plan before it is dressed: nodes, links, spots with a yaw, seats. Then:

- a square needs about 130 people in knots of three to five; a gallery wants two, a long way off;
- put people where the hero frame needs them by giving them a reason to be there, never by hand;
- no spot in a gap, on a landing or in front of a door: the flood test treats a standing resident as a wall;
- the nearest ten are solid, and let one through when leaned on for a second.

**Dressed bodies are a fixed cast.** A figure of the character system costs too much for 467 people, so some have one and the rest are robed figures drawn many at a time. Who has one is settled before the first
frame and never changes (`CAST` in `sn_sim_layer.gd`: so many of each trade, by lot; of the clerks the front rows, which one walks past). One body may serve two people nobody can see together: here one of the near side and one of the far side, of
the same rank and sex, 186 bodies for 227. **And as soon as everybody has one, they are seen to wear the same thing**: draw each one's walk of life by lot too, by the shares the people's own file gives (`COMMONS`), and ask
`KratorSimCrowd.has_tier_pieces` whether the clothes are on the machine before a body is told to wear them. What each body needs from the building:

- **the light**: `KratorSimCrowd.light_layers` set to all the zones' layers (a zone's lamps light nothing else), and a reach for its shadows (`shadow_m`: 13 m under a roof, 28 m under the sky);
- **the seat**: `KSeats` puts the clip's hips over the seat; a clip recorded beside its own origin has its offset there (`ASIDE`), and so has the smaller body (`BODY`);
- **the hands**: what is carried is one thing with two places to hold it, and the hands go there (`hands_on`), not the thing to the hands.

## The building's own drawings (`tools/draw_plan.py`)

A section over a plan for each zone, at one scale, taken by the scene's own camera: the lamps, the people and the shafts of light are in it. Ask for them as soon as
two zones stand; they cost half a minute each, and the critic's best findings came from holding a picture against them.

- One line a zone in `CUTS`: from where to where along the way, the heights shown, half the width, how high the plan is cut, and how much brighter than one sees it (plan,
  section). The lamps stay as they are, only the exposure rises: 1 to 1.5 for a lit room, 3 to 6 for a black floor. The walls come out black by themselves, because their
  faces are one-sided.
- **The plan's data lies over what was built as a hairline.** Dark rooms can be read, and where the two differ one of them is wrong.
- **Light is part of the drawing**, a little more than one sees of it: window shafts and the shaft down the well 1.5 times as strong, a single ray that the rooms are laid out on 2.5 times. (At six and ten times
  a hall fills with milk, and the ray is a white pipe.)
- `"x"`: the section stands beside the axis wherever a figure stands on it. Cut through its middle a statue shows its hollow inside, eyeballs and all.
- `"then"`: a bright hall and the dark rooms behind it are drawn twice and joined in the wall between them.
- The camera stands kilometres off and is not a parallel one (pitfalls.md, "Working": the engine mirrors the bounced light under it). Draw each zone alone, without its neighbours.

## The map

The host's map (`KratorMinimap`) knows open country: relief, roads, houses as boxes. Indoors it stays an empty grid until it is given plans, and they come out of the building, like its drawings:

- `tools/dump_tris.gd` writes every triangle, where the residents walk and where the doors are; `tools/floor_maps.py` cuts each storey 1.35 m over its floor. A line of the cut is a wall. **Which side of a wall is a room, triangles do not
  say**: open floor is what can be got to from where people walk, and the largest free piece of each planned room. The rest is stone.
- One sheet a storey, a small PNG and a line in `maps.json` (what ground it shows, between which heights one is on it). A stair without storeys is cut along itself, half a turn to each side of a landing. Six to eight dots a
  metre are enough; drops, water, steps and doors each get a colour, and the drop is the darkest.
- `sn_map.gd` picks the sheet by the height one stands at, names the rooms, and puts one down where the map is clicked: with the walker's own body, from the ceiling of that storey, on something drawn as floor.
- The test (`--part=map`) walks the residents' ways over the plans, asks for each door on its brass and clicks 420 times. It also asks **how many places three metres beside the ways are not floor**: without that, one large
  patch of floor passes everything.

## Checks for a zone

1. `--check-only` on its script. 2. The plan's `audit()`. 3. The reach half of the walk test (`-- --part=reach`, half a minute).
4. Two to six views, one of them looking back. 5. The sheet: is the section as good as the view? 6. The look half (`-- --part=look --in=<zone>`): holes,
backs, and drawn things one can walk through, asked from everywhere one can stand; and `--part=held --in=<zone>`: things that stop one and are not drawn. 7. Faces in one plane (`tools/dump_tris.gd`, `coplanar.py`). 8. The reach half
again, because 6 gave something a body. All in pitfalls.md; together they take five minutes and find what no picture shows.
