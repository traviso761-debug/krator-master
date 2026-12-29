# Building a room of Longsong

For whoever builds a zone. Read in this order: this file; `PLAN.md` sections 1, 2 and 8 (what the house is, its rings, its laws);
`NOTES.md` (the rooms that stand, and **the numbers every text must agree on**); your zones in `ZONES.md`; then one finished room,
`ls_z_hall.gd`, whole. After that you know how the house is built. `tools/zone_sample.gd` is a plain small room with everything a builder
must have, for copying from. `.claude/skills/grand-interiors/references/building-a-zone.md` and `light.md` say more about the engine;
`pitfalls.md` is long: search it when something looks wrong.

## 1. What is wanted

The owner asked for something that *would impress an architect and a video game designer*. So a room is finished when all of this is so:

1. **One image.** Whoever steps in sees one thing first, and `ZONES.md` says which. The plan, the ceiling and the light all lead to it.
2. **One light, and it has a cause** one can point at. If a lamp has no cause, it goes.
3. **The section is worth drawing.** Heights that change, a vault that is built like a vault, walls as thick as they are, something carried
   and something that carries it. No flat ceiling over a plain box; no bare wall longer than about four metres; no two rooms alike.
4. **It is lived in.** Eight hundred years of hands and feet: a hollowed step, a polished rail, the third bowl from the left mended. Things lie where
   somebody put them down. A perfect row has one thing out of order, and there is a reason.
5. **There is something to do**, and it is worth doing slowly. The brief names it.
6. **There is something to work out** that no text explains, and it is closed in another room.
7. **Real use.** So many people sit, eat, sleep or work here: the seats, desks and beds are there in that number, one can walk between them, and what they
   need is kept near by, in things that could hold it.

Tone: grave, warm, very old, dry. *Buddhist monks who run an archive of what went wrong with the world.* Nothing cute, nothing with a face, no joke made of
stone or wood. Wit is in the words, and rarely.

## 2. What you may touch

- **Your zone's builder, `godot/longsong/ls_z_<zone>.gd`, and nothing else.** Everything shared (`ls_parts.gd`, `ls_mason.gd`, `ls_mats.gd`, `ls_stairs.gd`,
  `ls_zone.gd`, `ls_plan.gd`, `longsong.gd`, `sanctum/*`, the tests) is read only: several people build at once. A thing you need and
  do not find is a `static func` of your own. If a shared file is wrong or lacks something others will want too, say so in your report, with the lines.
- A shader of your own may be added as `godot/longsong/shaders/ls_<zone>_<what>.gdshader`.
- No git commands that change anything (no add, commit, checkout, stash): the caller commits. No `.uid`, no `.import` files added by hand.
- No paid generation, no downloads, no web. The textures that are pulled are the ones `ls_mats.gd` names and about seventy more (a set is there when its `albedo.jpg` is larger than a few hundred bytes);
  another set of `core/materials/library` may be fetched with `git lfs pull --include="core/materials/library/<set>/*"`, one pull at a time.

## 3. Tools (from the repo's root; every Godot run goes through them, they take the lanes)

```
python3 godot/longsong/tools/rooms.py <zone>                             # your rooms and every way out of them, in the zone's own axes
bash godot/longsong/tools/once.sh <zone>                                 # does it compile and build? ten seconds. "== clean"
python3 godot/longsong/tools/shoot.py <out>/<set> <zone> --lane=arc < views.txt      # pictures: 60 to 140 s for four
bash godot/longsong/tools/walk.sh <zone> reach                           # floors reached, prompts reached, drops, leaks: half a minute
bash godot/longsong/tools/walk.sh <zone> eyes --rays=0.4                 # backs of faces, cracks, light through walls: a minute
bash godot/longsong/tools/outline.sh <zone>                              # finds the outline of each thing one can look at or use ([Alt]); when the room is done
bash godot/longsong/tools/walk.sh <zone> things                          # outlines, wares, what opens, what lies about
python3 godot/longsong/tools/book.py <id or prefix> ...                  # the finished books that lie in your rooms (no argument: all ids; --find <word>)
```

- A view: `name | zone | eye x y z | at x y z | fov | hour | day | {json}`, in the zone's axes; the eye stands 1.62 over the floor. `<out>` is a folder of your own under
  `/tmp/claude-0/s/204396838936/scratchpad/shots/`. It writes `_sheet.jpg`: **look at it (Read), every time**, and at a single picture when something is doubtful.
  The json may press a prompt (`"use": "<its words>"`), or let seconds pass (`"run": 3`).
- `--no-gi` for the first look at a shape; then with bounced light, which is what counts. `--rebake` after the walls or lamps have changed and the bake seems old.
- **Hours for pictures.** Day 0 is the equinox and from 9:50 to 11:50 the giant stands before the sun (**the Dark**: every lamp lit, no sun). For daylight take
  12.5 to 15 on day 0, 8.4 to 9.6 for low morning sun, or day 40 for a morning without the Dark. Take each room by day, at night (21.5) and once in the Dark (day 0, 10.8).
- There are two lanes for the whole machine and four people on it: run a render and a headless check together, not three renders. Start long jobs in the background and write
  meanwhile. Never wrap a job in `timeout`, and never start Godot by hand.

## 4. Axes and data

- x east, y up, **z south**; every zone's axes are the world's, less its origin. North is -z; the sun is in the north at noon. Azimuths are degrees from north, eastward: 90 is +x.
- A room is a polygon at a height (`ls_plan.gd`, `rooms()`): its edges are the inner faces of its walls. **The plan is audited: keep to it.** You may go up into a vault as far as
  the room's `h`, dig niches into walls as deep as the wall is, and move things inside a room as you like. If the brief needs the plan changed, say so and build to the plan.
- **Between two rooms.** The way's `at` lies in the middle of what stands between them. Each side draws its own wall face, its reveal, its floor and its lintel **as far as that
  plane**, and no farther. In one zone you draw both sides. The leaf of a door between two zones, with its frame, is made by the zone that comes later in `longsong.gd`'s `WALK` list; the
  other leaves the opening clear. The size of the opening is the link's `w` and `h` (its head a parabola: `rise` about 0.55 h, so that a tall person passes at the sides).
- A way with a `gate` is a threshold: its door takes `ring` (who may pass: `longsong.gd`, `may`) and `no` ([title, text] said to who may not). `who=house` and servants' doors: `ring` 2.
- Open rooms (courts): you draw the four walls up to the height the brief gives, with their coping, and nothing above. The rest of the house and the valley stand behind them.
- Windows that look out: leave the opening clear where the brief says one sees the valley; elsewhere fill it (`"fill": "p.sky"` or `"p.day"`, `"net": "x.quarry"`).

## 5. A builder

`extends RefCounted`, preloads, tables, `materials(m)`, `build(z)`. In `build` take `var k: Kit = z.get("k")`, `var m: RefCounted = z.get("mats")`, and set
`z.set_meta("start", [Vector3, yaw degrees])` (where one stands who comes in; yaw 0 looks to -z, 180 to +z). Helpers take `z: Variant` and give types to what they read from it.

**Data every builder supplies** (the residents and the economy are run from them; the builder sets its own furniture out from the same rows, so they cannot disagree):

- `static func places() -> Array` of `{"id", "room", "name", "acts": [...], "work", "pose": "sit|cushion|stand|kneel|lie", "h": height of the seat, "at": [[x, y, z, azimuth], ...]}`.
  `y` is the floor; the azimuth is the way they look (lying: the way the head points). Acts: EAT PRAY STUDY READ_IN DEBATE DRILL WORK WATCH GUARD SLEEP LODGE WASH REST KEEP FARM
  PILGRIM WALK TALK AUDIENCE RITE SICK. For WORK, `work` is one of cook print forge bind mend grind weigh copy clean launder carry clerk brew garden repair polish draw. One entry
  for each kind of spot. Each spot can be stood at or stepped up to from the floor: leave 0.7 m to get in. `P.seats(k, part, at)` sets a seat at each. `"on": "<a mover's name>"`: these spots go round with it (the bars of the Lower Glass).
- `static func stores() -> Array` of `{"id", "room", "kind", "good", "kg", "m3", "p": [x, y, z], "n": how many of them}`: containers that are drawn, with what they really hold.
  Goods: barley tsampa butter butter_tea tea_bricks salt lamp_oil incense fuelwood fruit dried_fruit vegetables bark_paper pine_ink sutras chronicles relic_seals clockwork lenses
  brass steel reagents order_gear mini_procrastinator cloth silk yak_wool saffron gold sand.

**Tables**: `NOTES`, `HOLDS`, `LIES`, `HINTS`, and `RIDES` where one is carried (all in `ls_z_hall.gd`, the simplest in the sample).

- `NOTES`: `{"kind": "look"|"read", id, name (what it is), say (the prompt), sub, p, reach, toward, box, till, title, text | pages: [..] | book: "<id>", deed}`. `p` is where one stands or reaches to, about a metre and a half up; `toward` what one
  looks at; `box` = `[x0, y0, z0, x1, y1, z1]` the thing's own extent (it is outlined when one looks at it); give both for a thing that is not at `p`. `deed` opens a ring (`longsong.gd`, `DEEDS`).
- `HOLDS`: `{"is": "press"|"coffer"|"casket"|"case"|"basket", id, p, yaw (degrees), w, d, h, name, sub, says, "in": [{name, sub, "with": [[ware, n], ...]}]}`: something that opens. It makes
  itself solid; you draw what it looks like, or let it (see `ls_touch.gd`, `sanctum/sn_things.gd`).
- `LIES`: `[ware, x, y, z, yaw, sub, n]`: something that lies about and can be taken. Wares: bowl scarf tsampa broom slip card pen ink quire bookling leaf seal block glasslet watch lens
  gear valve code pass bun butter tea salt apricots cheese honey herbs lamp incense beads handwheel flag grain vial chip key stave soap.
- **Outlines.** [Alt] draws a line round everything one can do something with. `outline.sh` finds the piece of your room nearest to `p` by itself; where it says NOTHING (or takes the wrong thing), help it with a key in the note or in the use's options:
  `"box": [x0, y0, z0, x1, y1, z1]`, `"like": "<a part's name>", "seek": Vector3, "r": metres` (every part so called within r of there), `"plate": [x0, y, z0, x1, z1]` for a place on a floor, `"only": true` (the nearest piece and nothing
  that touches it), `"view": 40.0` for something one looks at from afar and that is no thing (no outline).
- Uses: `z.use(p, "Words of the prompt", callable, {"sub", "reach", "toward", "when": Callable, "view"})`. The callable may take a Dictionary and return whether it did something, or take nothing.

**What the host can do for a use** (`var host: Node = z.host`; world coordinates are `z.transform * local`): `toast(title, text, secs)`, `sound(what, world, volume)` (`door
latch knock cloth paper wood stone water drop splash glass bell gong chime drum horn wheel tick clack steam bowl chain rope ladder coin rake press hammer`: they are made later, a name that is missing is silent; say in your
report which you used, and what one should hear all the time in each room), `has(flag)`, `set_flag(flag)`, `flag(name)`, `deed(what, title, text)`, `give(ware, n)`, `carries(ware)`, `hand_over(ware)` (a ware by its bare name everywhere: `carries("broom")`),
`pass_time(hours, title, text, then)` (sleep, wait, work: it goes dark and the clock moves), `haul_in(zone, path, secs, {look, dark, then})` (one is taken along a path), `in_the_dark()`, `may(ring)`.
Things that move: `z.mover(name, kit, xform, solid)` and `z.tick(func(dt))`; `z.snare(at, radius | half sizes, callable, {when, again, out})` for whoever steps there.

## 6. Words (they are half of the room)

- A **look** is what somebody with a broom would say if asked: it begins with what is before one's eyes, says one thing, explains nothing, and stops. Under fifty words, over forty letters.
- A **read** is the Order's own writing: exact, dated by the watch or the week, honest about what was *seen*, what was *said* and what is only *inferred*, and dry. Under a hundred and twenty words.
- Three to ten to a zone, **not more**. Each is about something that stands there. None says how old, how holy or how strange a thing is; it gives a number, a name or a small fact and lets that do it.
- Write in plain English of short sentences. *One* does things, never *you*. No exclamation marks, no rhetorical questions, no "not X but Y", no lists of three for the sound of it.
- Never: `player click quest inventory npc spawn level save screen` (the test refuses them). No year numbers: *eleven years ago*, *in the week of the thaw*. The house's calendar: Manḍē Ṭyūsḍē Vensḍē Tarsḍē
  Firaiḍē Sa'arḍē Sanḍē; the days *the Opening, the Halving, the Hearing, the Closing, the Putting Back*; *the Dark* and *the giant*.
- Names: monks take chroniclers' and sages' names "of Longsong" (Bede, Froissart, Gibbon, Tacitus, Sima, Khaldun, Laozi, Mencius, Basho, Rumi, Biruni; Sisters Herodotus, Anna, Pepys, Murasaki, Ban Zhao, Hypatia,
  Rabia). **They/them for everybody** unless the brief says otherwise. The Abbot, the Archivist and the Prior have no names. Invent no other named person of rank, and no register numbers.
- Whole books are written elsewhere (`ls_books_order.gd`, `ls_books_world.gd`, `ls_books_house.gd`; print them with `tools/book.py`): where the brief names one, set it out, give the note its `book` id, and see that the room agrees with it.
- In a text that opens as a page `*so*` slants, consecutive lines with ` | ` in them become a table, `\n\n` is a paragraph and `\n` a line (written once, not `\\n`). Names, subs and what a chest says are plain labels: there `*so*` turns into “so”.
- What the house does not say aloud: that it has a radio, who its people abroad are, what happened at the Pile. Rooms of ring 4 and 5 may know; rooms below may only show something that does not add up.
- **No English on anything that is drawn.** `P.tablet(k, m, p, w, "Title", "line")` writes in the Order's script; `m.glyph*`, `m.books*`, `sn_page` pictures and the sixteen signs (`P.sigil`) do the rest.

## 7. The stuffs (`ls_mats.gd`; a key must stand whole in your text, or it is not made)

| | |
|---|---|
| walls | `m.wall` limewashed rubble, `m.lime` smooth, `m.limes` smoked, `m.limeg` grey (rooms people read in), `m.mold` mouldings, `m.saff` ochre, `m.red` `m.redd` (the Red Palace only), `m.black` the field round doors |
| stone | `m.gran` `m.grand` granite in courses, `m.chis` `m.chisd` tooled (treads, kerbs), `m.hone` polished by use, `m.fort` great blocks underground, `m.tuff` `m.sand` `m.white` (travertine) `m.shell` `m.bas` (black) `m.flag` `m.drill` (rock cut by hand) `m.dry` `m.mani` `m.alab` `m.neph`; rock `m.rock` `m.rockd` `m.rockf` `m.rocks` |
| brick, clay | `m.brick` pale, `m.brickr` red, `m.bricks` smoked, `m.terra` `m.terrad` `m.cone` `m.tile` `m.pot` |
| timber | `m.beam` `m.beamd` old, `m.timb` `m.pale` new, `m.plank`, `m.maho` dark furniture, `m.lacr` red lacquer, `m.lack` black, `m.carv`, `m.kund` painted ceiling |
| metal | `m.brass` `m.brassd` `m.gilt` `m.giltm` `m.brz` `m.verd` `m.clock` `m.mantra` (copper prayers) `m.iron` `m.lead`; with a 2 at the end: seen from both sides |
| cloth | solid `c.saff` `c.maro` `c.white` `c.wool` `c.grey` `c.dark` `c.brok` `c.kesa` `c.rug` `c.felt`; hung, through `P.hanging`: `h.val h.saff h.maro h.white h.sheet h.brok h.kesa h.than h.mur h.felt h.feltr` |
| floors | `f.gran f.shell f.flag f.dark f.honey` (waxed clay tiles) `f.brick f.wood f.woodl f.reed` |
| the Order's pictures | `m.glyph` `m.glyphs` `m.glyphw` clay reliefs, `m.mosa` `m.mosab` mosaic, `m.wheel`, `m.books` `m.booksb` backs of books, `m.etch`; fitted to a face with `P.pic`: `m.mand` `m.mural` `m.than` `m.rug` |
| with light behind | `p.oil` `p.bone` lanterns, `p.day` `p.dayw` `p.sky` windows (tell the host once: `host.call("with_day", "p.day", "up", 1.0, 0.02)`), `p.pane` `p.blue` `p.moon` |
| openwork | `x.quarry` window lattice, `x.wheel` `x.wheelw` `x.wheelg`, `x.glass` hourglasses, `x.bars`, `x.rays`, `x.net` |
| other | `m.reed m.rope m.parch m.days` (sand) `m.moss m.turf m.trenc m.bark`; `flame flame.b`; lamps' glow `g.oil g.wax g.green g.valve g.glyph` |

- A floor worn by feet is a variant of an `f.` stuff with `worn` (at most 36 points `Vector4(x, z, 1 to lift the pen, half width)`), `worn_n`, `worn_k`, `worn_to`, `worn_rag`. The points are in **your zone's own metres, without its origin** (`org` only shifts the slabs); a path given in the house's metres lies in the next room. Look at it in a picture: on a honey floor under lamps it has to be stronger than one thinks.
- A shade of your own: `LsMats.variant(m, "m.lime", "m.lime.mine", {"tint": ..., "gain": ...})` in `materials(m)`. Laws: no earth walls; **blue only in glass and mosaic; saffron only in cloth**; real pigments on real stuffs.
- `rock.cut.polished` reads as wooden planks: leave it. Bronze under the feet reads as a black hole in a dim room: walk on stone or wood.

## 8. Parts

List the signatures when you begin, with the comments over them:
`grep -nE "^static func|^class|^	func " godot/longsong/ls_mason.gd godot/longsong/ls_parts.gd godot/longsong/ls_stairs.gd`, and `grep -nE "^func|^static func" godot/longsong/ls_zone.gd godot/sanctum/sn_zone.gd godot/sanctum/sn_kit.gd`.

- **Mason** (`M`): `M.Flat.new(a, b, toward)` and `M.Bow.new(centre, r, az0, az1, hollow)` are runs of wall seen from inside; `M.wall(k, key, run, thick, y0, y1, openings, {back, revkey, sillkey, cap, foot})` with openings
  `{s | az, w, h, y, rise, fill + fill_d, net + net_d, frame, shut, nosill, deep}`; `M.band` a moulding round an opening; `M.vault` a barrel, `M.rib` a free arch, `M.tympanum` the wall under one. The arch of this house is the parabola.
- **Parts** (`P`): a `(part)` returns a name for `k.put(name, transform)`: many copies cost little. Everything looks to +z at yaw 0; `k.at(p, yaw)` places it; **`P.face(azimuth)` is the yaw that makes it look that way**.
  There are doors, cases, eaves, cloth, valances, flags, cushions, tables, benches, stools, chairs, wrapped books and racks for them, bookcases, open books, lamps of eight kinds, braziers, basins, jars, baskets, chests, crates,
  prayer wheels, bells, the wheel, the hourglass, lotus cups, skirtings, rails, cornices, rugs, the sixteen clay signs. Use them, and build what makes your room yours.
- **Kit** (`k`): `bx`, `flat`, `band` (outer and inner outlines need as many points as each other), `quad`, `prism` and `taper` (no underside unless `"bot": true`), `lathe`, `tube`, `ball`, `sheet` (anything smooth), `sweep`, `part`, `push` and `pop`.
- **Everything one could walk into is solid** (`k.sol_box`, `k.sol_cyl`, `k.sol_hull`, `k.sol_floor`): the walls of `M.wall` are already. Steps up to 0.3 m are climbed; a flight wants one sloping hull, not boxes; nothing solid may stand in a flight.
- Size: doors 0.95 by 2.1 at least, 1.4 between benches, stools 0.45, tables 0.76, low tables 0.36, a bed 0.75 by 1.95, a rail 1.0. Steps 0.15 to 0.18.
- Cost: 60,000 to 400,000 triangles a zone, by its size; small things as parts, seen from 25 to 60 m (`k.part(name, far)`).

## 9. Light (what was learned the hard way)

- `z.area(p, direction, w, h, colour, energy, range, {att, fog, spec})` for whatever glows as a surface (a window, a skylight, a bed of coals): 0.3 to 1.0. `z.omni` for a lamp: 1 to 3 by day's side, 2 to 7 in the dark rooms,
  `att` 1.2 to 1.4, `fog` 0.5 to 0.8. Amber `Color(1.0, 0.70, 0.40)`; in very dim rooms `Color(1.0, 0.63, 0.32)`: anything redder turns to blood. Daylight `Color(0.76, 0.86, 1.0)`.
- `z.sun(name, middle of the windows, half their breadth, energy, {az: Vector2(from, to), reach})` is the valley's own sun through these windows: 9 to 12; its beams: `z.shafts(...)` with `k` about 0.0013 (see the hall). Only where windows look north, north-east
  or north-west and nothing stands before them.
- `z.lit(lamp, "day")` goes with the sky, `"night"` comes on when it goes (the Dark too), `"dusk"` earlier, `"sleep"` until 20:00. Give each a `least` (0.02 day, 0.1 night). A lamp that burns always needs none.
- **`z.bounce(middle, size, {"energy": 1.2, "prop": 0.6})` once a zone (or one for each group of rooms), and `z.probe(middle, size, {})` once a room.** With white walls keep the floor's tone in the middle, or everything washes out. About `bounces` lamps (the
  zone's row in the plan) are baked; a lamp that is only a glint takes `"gi": 0`.
- A lamp may not hang inside something that throws its shadow: put its light 0.3 below or above the drawn thing, or make that thing's stuff `"cast": false`.
- A wall that has no back lets the sun through: `"back": true` on walls beyond which there is sky, and `z.cast_only.append([transform, size])` for a roof or a hill.
- Night: the room should be beautiful, not grey: pools of lamplight with dark between them. In the Dark all lamps are lit and one sees why they are there.

**Learned in the Assembly and the Round.**
- By lamplight the house's reds go to blood (`m.terra`, `m.redd`, `m.brickr`, `m.bricks`). A room that lives by lamps takes paler, less saturated variants of them (`ro.clay` in `ls_z_round.gd`: `LsMats.variant(m, "m.terra", "ro.clay", {...})`).
- A room of dark red and amber only is monotonous however good its shapes are: give it one cool or pale thing that runs through it (the Round's blue and white mosaic; the Assembly's thread of light).
- On a curved wall a `P.strip` or a moulding stands at least 2 cm proud: the wall is flat pieces, and lime shows through a thinner strip as pale slits.
- `z.lit(lamp, "office", 0.0)` burns for the Opening and the Closing only; `"night"`, `"dusk"`, `"day"`, `"sleep"` as before. `P.sconce(k, key)` makes one part for every key, so half of a room's lamps can hang on a glow of their own.
- **A small door under an arch**: a body is 0.72 m wide and 1.74 m high, and the arch comes in over its shoulders. Under 1.1 m of width and 2.7 m of height nobody gets through. A flight between two walls or two rails needs 1.25 m.
- **Two arches with a passage between them** are joined by one lofted sheet from inside the one to inside the other (`_arch` and `k.sheet` in `ls_z_round.gd`), never by flat walls and a ceiling: those leave slits at both ends.
- What moves is not found by an outline's box: give `const LINES := {"id": ["NameOfTheMover"]}`.
- What lies about must lie: `laid.gd` prints for every `LIES` row the height it should have been given:
  `python3 tools/harness.py lock --desc "<who>: laid" --lane auto --stall 5 -- godot --headless --path godot --script res://longsong/tools/laid.gd -- --zones=<a,b> --no-gi | grep LAID`
- **What stands on an arc or a stair is reckoned, not typed.** Give a note an index of your own (`"left": 5`, `"clock": 2`) and write `static func placed(row: Dictionary) -> Dictionary`: what it returns (`p`, `toward`, `reach`, `box` ...) is laid
  over the row. And `P.door` takes `"draw": func(kit, width, height)` for a leaf of your own, hinged at x 0 (the Neck's grilles); `"way": 1.0`: it always opens away from its
  own +z side, whoever comes (the great door).
- **A door that is asked about shows its knocker, and its prompt, at its frame's +z side**: +z looks at whoever is to be stopped.
- **A round wall is lit through its seams** by a lamp behind it (bright hairs on the wall opposite): a second skin inside the wall's thickness, whose seams are elsewhere.
- **A landing is as thick as the first riser below it is high** (0.20), and a vault under a stair keeps clear of it: 0.40 under the line of a flight, 0.235 under a landing. Otherwise one sees treads through the ceiling, or in between.
- A rail, a rope, a band runs in lengths: it stops short of every door, niche and thing on the wall. Ask `near(az)` once for all of them.
- What is made by the hundred casts no shadow (`LsMats.variant(m, key, name, {"cast": false})`).
- In GDScript `(rows[0] as PackedVector3Array).append(p)` works on a copy: fill the packed array first, put it into the list afterwards. And a loop over a plain array gives Variants: `for n: int in LEFT`.

**Learned in the Catalogue, the Stacks and the Restoration Halls.**
- **One mesh is lit by at most two bounce volumes, and a zone has one mesh for every stuff.** So a zone with three volumes in which one lime wall runs through all of them has one that stays dark. Either one volume (two at most) for the whole zone,
  or a variant of the stuff for each group of rooms (`LsMats.variant(m, "m.wall", "ke.wall2", {})`).
- **The jamb of a door in a round wall.** A round wall ends on a curve, a straight way begins on a plane: at each jamb there is a wedge of about 6 cm that opens on nothing. Close it with a stone rib and a threshold (`_way` in `ls_z_catalogue.gd`).
  A zone tested alone hides it: `bash godot/longsong/tools/walk.sh <zone>,round eyes --rays=0.4 --in=<zone>` shows it.
- `k.lathe(..., inward)` wants its profile from the foot to the head. `M.band` has no back: with a negative `g0` one sees through it from behind. A lamp's `"stands"` also takes it out of the wall test.
- `P.seats` makes a stool solid, not a chair's back: give chairs `r` 0.22 and `h` 0.90.
- A light that is drawn as moving lines over a room (sun through a saw-toothed roof) costs one unshaded sheet and no lamp: `ls_restore_beams.gdshader`, `ls_catalogue_beams.gdshader`.

**Learned in the chapels and behind the Red Door.**
- **A lamp with a shadow and a `size` stands 3 to 4 cm above the rim of its own cup.** Level with the rim the cup is the nearest thing in the way for everything below it, and the soft edge of its shadow grows to metres: a lamp leaked
  through an arch as a white patch on the next room's floor.
- The neighbours' bounce volumes count towards the two that light a mesh. A second `z.bounce` without `"more": true` silently replaces the first.
- A lamp's `soft` is meant at the point it is aimed at; beyond that it widens with the cube of the distance.
- `nosill` belongs in the opening's own dictionary. A reveal is never deeper than its wall: where the joint lies farther out, add the rest from your side.

**Learned in the deep stacks and the Keepers' Round.**
- **Shadow lamps are redrawn while anything in their reach moves.** With fifteen of them in reach a ring of rooms drew every shadow anew each frame. `distance_fade_shadow` for the far ones took one view from 854 to 202 draw calls, the picture
  the same. A lamp whose reach goes through a wall keeps its shadow wherever that spot can be seen.
- What moves (pendulums, steam, sand) casts no shadow, or every lamp near it is redrawn.
- What is made by the hundred is a plain body and its fine detail apart, the detail with a short `far`; a part with far 0 is drawn from everywhere.
- A finely bent piece in a coarser bent wall leaves hair lines that glow: a strip 4 mm behind. A lamp inside a body that casts its shadow gives no bounce.
- A cushion has no collider. An opening outside its wall is left out: the mason now says so in the log.

**Learned in the Reading Room, the Testimony and the House of Forms.** (The first of these is the greatest: look there before you add a lamp.)
- **Most of a lamp's bounced light can be lost, and nothing tells one.** For a lamp that throws shadows the engine asks, cell by cell, whether its light gets there, from a point up to a cell and a half (0.2 to 0.26 m) *behind* the lamp. Its own
  lantern, a shade, a stem, or the pane behind a window's lamp then hides the whole room, and the room gives nothing back: of what should have come back only 7 % did in the School, 32 % in the Testimony. **The cure**: `z.thin(["lant_", "umbr"])` *before*
  the parts are put up keeps parts out of the bake whose names begin so; stuffs that are laid once go into the bounce's `"without": [keys]`; and a window's area lamp has no shadow. Then bake anew (`--rebake`: what is kept does not know that a
  part left it). Measure it: `/tmp/claude-0/s/204396838936/scratchpad/work/bounce_of.gd`, run as the walk test is (`-- --zones=<a> --part=lamps --no-crowd`). 90 % and more is right.
- **Red stains by night on pale walls** are the bounce's last steps (eight bits): `z.fine(0.4)` makes its range follow the light.
- **What a view may cost**: 150 draw calls on average, 350 at most, and no shadow drawn anew where nothing moves (140 for a thing that always moves). A door's leaf costs 90 to 940 while it swings. The day's lamps give `"day"` a least of `-0.05` where they
  are to go out altogether in the Dark: at 0.012 they still draw their shadows.
- The largest shadow map is 1,024 points. A lamp that throws farther than eight metres on to a grazing wall wants `"nbias": 2.6, "bias": 0.08`, or it shows dark smudges.
- No more lamps with a `gi` than the plan's `bounces` for the zone: the choice does not know day from night.
- A lamp whose reach ends in the open leaves a black edge on a vault: let it reach the far wall and fall off more steeply. A lamp without a shadow at a tenth of the main one takes the pure black out of a shadow. Hairs on timber under a grazing lamp:
  a lower `nscale`.
- The walk test forgives holes beside a zone that is not loaded: run `reach` and `eyes` once with each neighbour.

## 10. How to work

1. Say in five lines what the room is: image, light, section, what one does, what does not add up. Then the floor, walls and ceiling; `once.sh`; pictures with `--no-gi`. Judge the shape before anything is put in it.
2. The light. Pictures by day, at night, in the Dark. Then what stands there, then what one does there, then the words.
3. `reach`, `outline.sh`, `things`, `reach` again (outlines change what is offered), then `eyes`. All of `reach` and `things` passes; in `eyes` what is left is only what looks into zones that are not built yet, and you say so.
4. Go back to the first picture and ask what a stranger would find wrong: *a box, a bare wall, one lamp for a whole room, things in a grid, floating, buried in the wall, too new, too much, nobody has ever been here.* Mend the three worst. Do that twice.
5. Take the pictures again: the way in, the image, the way back, one near thing, night, the Dark.

Things that went wrong here before: a block under a stair stood out through the steps, and nobody could climb it. An outer and an inner outline of a `band` with different numbers of points. A shelf buried in a curved wall. A basin with no bottom.
Values from an untyped `z` in `:=`. `sign` is a function of the engine's. Lamps inside their own shades. A face seen from its back is not drawn: a leaf, a cloth or a rail that one can walk round needs both sides.

**Your report** (it is read by the caller, not by the owner): for each zone, what stands there, in ten lines, as a paragraph that can go into `NOTES.md`; what the tests say, with what is left; the counted numbers other rooms may quote; what you would change in the plan
or in a shared file; and the paths of the last pictures.
