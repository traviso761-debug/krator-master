# Large buildings: palaces, monasteries, arcologies (Oct 2026)

Two methods for the biggest structures in a world, each tried in Krator. **Blueprints before interiors** (the first part):
programme a palace or monastery from historical plans, a sheet per floor, before any planner data. **A large building as a
layout** (the second part, from Span): a megastructure or ruin sized, laid out as data with its rules tested, sheeted,
then placed on a biome's published site. Formerly `blueprints.md`.

# Part 1. Blueprints before interiors: programme a palace or monastery from historical plans

Four worked examples in the Krator repo: `settlements/voth/palace/` (the Voth Palace canton), `settlements/iziz/palace/`
(the Iziz palace citadel), `settlements/longsong/` (the History Monks' monastery), `settlements/xanadu/citadel/`
(Erewhon's Sultan's Palace, Pleasure Dome and Vizier's palace). All four run on one generator,
`settlements/voth/palace/blueprint.py`: rooms as data, one labelled PNG per floor, a section, and a furniture
manifest derived from the same data. Read a `BLUEPRINT.md` before starting a fifth.

## Why a blueprint first

A building kit draws walls; an interior planner fills rooms by purpose counts. Neither knows what a palace is *for*.
The first Voth suite data had a 68 x 52 m "apartment" box: the owner's reaction ("we need to think harder about how
historical palaces actually used space") is the brief for this method. The blueprint is the agreed programme, owner-
approved, before any planner data is written.

## The method, in order

1. **Find the owner's design notes** (lore, the build's README, the suite data's own comments) and quote them in the
   blueprint. Keep what the owner fixed (the Voth state-room chain, the Iziz hangar hall, the Erewhon citadel wall);
   question only what was never designed.
2. **Study real plans the owner gives and a few you add.** Versailles, Topkapı (the harem numbered to 93), the Heian
   Daidairi and Dairi, Bangkok's Grand Palace, the Kyoto Kuge-machi, Westminster, the Palatine, the Potala and its
   Shöl, the Jokhang, Shaolin, a Tibetan dormitory plan, the Jetavana and St Gall ideal plans. Wikimedia SVG plans
   usually have their labels outlined as paths: fetch the file's PNG render through the API (`iiurlwidth`) and the
   legend from the file page's wikitext (`prop=revisions`), not the SVG. A journal page behind a bot wall opens in the
   in-app browser when curl gets 403.
3. **Write the lessons as principles**, one line each, and name which plan taught it. The ones that recur: depth is
   rank (a ladder of guarded thresholds); the ruler works in small rooms, not the throne room; ceremony, government and
   residence are three buildings that touch at few doors; service runs parallel and hidden (food corridor, back stair,
   gate of carts); deep plans breathe through repeated light courts; the great officers live where they work; religion
   is in-house; bulk is bureaucracy and stores; there is always a hidden way out.
4. **Ask the owner the forks that change whole floors**, three or four questions at once, each with a recommended
   option: the household's structure (kin only / consorts / a full harem), where government sits, whether to keep the
   build's footprints or enlarge, what crowns the building, what containment holds, scale (confirm *what* the "4x"
   is: a building, or the whole grounds). Ask before drawing; ask again when a mid-turn message changes scale.
5. **Lay out in the build's own frame.** For a canton suite: its `u` (along the axis) and `v` (across) so a rectangle
   transcribes into the suite data. For a placed landmark: the page's world coordinates, with the wall polygon and
   the site targets copied from the layout fragment, so every room is already placed. Note every assumed number (tier
   radii, rock height, storey) in an "Assumptions" section.
6. **One sheet per floor, numbered rooms, a key** with kind, decor level (0 bare to 4 sumptuous), area and a note;
   outlines of the tier above; stairs and shafts as fixed tuples shared across sheets so they line up. A section
   along the axis with heights exaggerated (x2 or x3) and every stair as a coloured line. A tower's floors can be
   drawn side by side on one sheet.
7. **The manifest from the same data.** A programme per room kind (pieces scale with area), a dressing per decor
   level, a key map from the reference culture's set to the target culture's (`voth_court_*` to `xanadu_court_*`),
   and a NEW list of pieces the catalog lacks, each with a one-line description a modeller can build from. Count
   big zones at a quarter of their drawn area (the planner cuts corridors and courts out of them); never dress open
   courts, gardens or voids.
8. **Record the decisions** in `BLUEPRINT.md`, in the lore where the owner's words were new canon, in the build's
   KNOWN_ISSUES when the work is deferred to a rebuild, and in memory.

## Things that bit

- Scale words are ambiguous: "4x the footprint" meant the whole walled grounds, not the main mass; the named
  reference building may not exist in the repo under that name. Say what you used and ask.
- Keep the big state rooms and subdivide the one oversized block (the owner chose this twice) rather than
  re-proportioning everything.
- A new feature of the renderer per project: a polygon wall (`poly`), a `ramp` kind (a Sultan carried in a litter
  has no state stair), frames centred on a rectangle, a culture key map, extra room programmes. Add them to the
  shared generator, not a copy.
- Bash heredocs with backslash escapes break on this Windows setup: patch Python with the Edit tool, or put a drawing
  routine in its own small module and import it.
- The generator takes a minute or two per ten sheets; run it in the background and wait on its output file.

**Laying a blueprint into the planner** (clip each sheet to its tier rather than scale it, zones cut into corridors and
rooms, galleries round voids, doors found outward from the core, exits through battered stone): `SKILL.md` section 5j.

# Part 2. A large building as a layout: Span, the ruined arcology (Oct 2026)

`settlements/span` (an Ancient arcology in a canyon, held by Dalab as a fort, trading post and arena town): `PLAN.md`,
`src/30-span-layout.js` (the layout), `src/31-span-rules.js` (its rules), `test-span.js`, `span_blueprint.py`.

## Size it first, from the layout itself

- Before drawing, ask what floor area and people the place held at its peak, and keep it practical: the first Span was
  impractically large; the owner took a trimmed version (about 811,000 m2 of floor, about 9,200 people at the peak, about
  750 today). The figures come from the layout (`SPAN.area`: floor per part by storeys, people by use), not by hand:
  `AREAS.md` is written by the sheet script and a node test fails when it and the layout disagree.
- Give the trimmed size a check with a range (700,000 to 850,000 m2, 8,000 to 10,500 people) and a negative.

## Lay it out as data, in its own frame

- Parts, ways and links keyed by stable ids, in the building's frame (u along its axis, v across, y from a datum such as
  the rim); a frame record (`SPAN.toWorld(F, u, v, y)`) is the only way to the world, so a page or a station can turn it
  onto any ground. Plain data with no three.js or DOM (`[G data]`): the layout is what Godot and the sheets read too.
- Rules as plain functions over the records, each with a node negative (a copy broken in that one way must fail that
  check): unique ids; states from a list; children inside their parent; no two parts overlap on one level; benches and
  galleries on their own level with their backs to the wall; bridges' ends on walls; parts on the ground the layout gives
  (within 1.5 m); roads clear of the parts they do not serve; every walkable part reached from every entrance; every way
  out of the hold through a named gate, and with the gates shut nothing inside opens onto the outside; a sight line where
  the story needs one (the watch post sees the signal room); parts on a tower stand on its top inside its flat.
- Decay per part from its own seed (`KRAND.child(world, 'span:' + id)`), never from a stream's position.
- The ground is part of the layout (`SPAN.groundAt`: the section of benches, bays, cuts) until the biome carves it; the
  page meshes it with break rows either side of every wall line so a bench face stands sheer, not as an 8 m ramp.

## Other people's buildings in it

- What the occupiers built comes from their own kit, read in place, at each def's own footprint (a page check compares
  record and def). A missing piece is added to that kit (Dalab's gate, banners and watch post went into the Dalab set,
  the barricade and palisade into the Post-Apoc kit), not drawn on the page.
- New things the owner adds mid-stage (an arena where the highlanders fight Dalab's champions; their quarter, compacted
  inside a palisade whose gate faces the nearest entrance; a mission temple) go into the layout as parts and into the
  plan's section on the people, at once, with their footprints kept compact.

## Sheets before the page

- A rough floorplan before building, drawn from the layout by the shared generator (`settlements/voth/palace/blueprint.py`,
  with opt-in circles, fills and lines added for round domes, the river and the ways) through `span_blueprint.py` and
  `layout_dump.js`: one sheet per level and two sections. Redraw them after every layout change; they are what the owner
  reviews before the page exists.

## On a biome's published site

- A large building that stands on a biome's landform does not invent that landform. The biome publishes a plain site
  record (SW highlands station 4: `swhighlands-pillars-site`); the settlement vendors one export, checks its format and
  version and stops on any other, maps it with one rigid frame, and reads only its fields. The biome never moves for it.
  A stand-in drawn before the biome lands costs a re-plan: the first watch post sat 1.8 km from where the station's
  watch pillar stood.
- Ask the biome which way the river runs before choosing the frame: Span's canyon meets the rim off the station's map,
  where the river leaves the tableland, so the post sits 2 km along the rim from the canyon, not at its mouth.
- Read the finer fields as the biome adds them (`rimFine` every 5 m, a 2 m `ground` field round the site), and fit ways
  to them by bilinear sampling. A ground field may leave rock bodies out (the caprock): read it only where it is the
  ground (past the rim's line).
- On the settlement's own page, draw the biome's bodies as proxies from the record, labelled so; a world that draws both
  re-fits the stairs to the biome's drawn mesh.
- A stair round a tower: an even helix (the plan's angles unwrapped and respaced, a constant rise), its radius from the
  drawn wall binned by angle and height (empty heights filled between rows), a running maximum then a mean along the
  flight; treads cut 3 m into the rock. A square plan's corners on a rounded body jag.

