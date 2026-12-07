# Build stories: culture, machine, fauna and vassal kits

The Lizardmen review, the Iziz mechs, the fauna kit, Pylon and Talia on a host's contract.

Moved out of `SKILL.md` on 2026-10-27 (CORE-IMPROVEMENTS item 18) with their original section
letters, so "skill 5p" and the like still resolve. Text unchanged. The lessons they hold are in `SKILL.md`'s
checks catalogue and short rules; read a story when you work on that kind of build.

## 5i. A culture kit reviewed live: the defects that recur, and why (the Lizardmen, Oct 2026)

The Lizardmen kit (`kits/lizardmen`, 48 defs) was built in one day from a design doc and the owner's reference zips, then
reviewed live: the owner walked the page in the app's browser and sent a terse note per defect ("wall-roof gap", "x/y
fighting", "floating glyphs", "medallion clips"), often several in one turn, each expecting a fix re-shown, not an
explanation. Forty-odd fixes later, nearly all of them were one of seven causes. Check for these before the owner does:

- **An inverted outward normal in a wall helper.** Every inner sheet stood outside its face and every `door()` yaw pointed
  in; it showed as striping on ONE end of each building (the end that leaned in hardest) and looked like z-fighting. When
  "the same wall relative to orientation" fails on every building, the helper's normal is wrong, not the buildings.
- **Double-sided cloth materials self-shadow at a grazing sun.** A hide or mat key marked double-sided for flutter shadows
  its own back face: speckled "texture fighting" on sunward gables. Roofs and gables take a single-sided twin of the set
  (`matW`, `hideW`); only loose cloth stays double-sided.
- **A prism outline wound clockwise drops its side faces.** `prism()` wants its footprint anticlockwise seen from above; the
  wrong way round the sides face in and the slab reads as a floating lid with a gap under it. A helper that builds the
  outline from a room's corners must order them, not pass them as it got them.
- **A vertical panel on a leaning face floats off it near the top.** Glyph bands on tapering stelae and on battered pylons
  must tilt with the face (`WX` by `-atan(lean)`), and any roof's end gable must lean with its end wall (`leanEnds`).
- **A hollow course under a course turned past it opens a wedge at every corner** (twisted towers): cap each hollow
  course with a ring along its wall tops.
- **A lathe cut into arcs round a door never matches the surfaces that patch the door**: the seam and the "slice" come from
  two parameterisations shading differently, not from a gap. Draw the whole dome from ONE surface function in panels
  (sectors between the doors from the floor, a sector over each door from its triangle up, outer and inner), so every edge
  is shared. And cut the door as a straight-edged triangle in metres, not a constant angle: a shell that bulges above the
  floor widens a constant-angle wedge past the straight tunnel that meets it.
- **Things placed by a fraction of a room's size clip its curved wall** (a 2.3 m dais at 0.55 r of a 1.7 m chamber, a
  3 m carpet in a 2 m cell, an eye disc at a dome's narrow crown). Offset by the piece's own half-size inside the inner
  shell, lay discs on the slope at three-quarters height, and when the piece cannot fit, enlarge the room and say so.

Three habits that paid for themselves: a pointed arch helper with a cusp at ANY rise (a Bezier reads round at low rises,
and round reads as a mudhif); `?only=key,...` to bisect a page that hangs (it was a stale cache every time, so cache-bust
with `&v=N` before debugging); and when a mid-turn note names a building, zoom that exact wall from the owner's angle before
touching the code, since twice the real defect was on the opposite side from the one I checked.

Working beside a second session in the same worktree: it will leave a fragment mid-edit that fails `node --check` and
blocks the page build for both of you. Build a throwaway copy of the kit with that fragment from HEAD (`git show`) to keep
iterating, message the session, and commit only your own files (`git add <paths>`, never `-A`).

## 5k. Animated machines as a kit: a skinned rig, planted feet, attack clips (the Iziz mechs, Oct 2026)

Eleven walkers (`kits/mechs`, bundled as `KratorMechs`), each 4-6 m, biped, digitigrade or four-legged, built from
reference images in two days. The owner asked for "fully animated: a plodding walk, an idle and an attack". What it took:

- **Draw each part in its bone's frame, then skin it rigidly.** `R.bone(name, parent, x, y, z, rest turn)`; `R.on(bone)`
  sends the next primitives into that bone's frame. The runtime merges every bone's meshes into a few SkinnedMeshes
  (one per surface bucket: plate, livery, metal, bronze, cloth, hair, glass, glow) on one Skeleton, weight 1 on the bone:
  8-12 draw calls per machine. Things that run BETWEEN two bones (ballista strings, hoses, pistons) are drawn in rest
  space and weighted from one bone to the other along their length, so they stretch as the joint moves. r128: every
  material on a SkinnedMesh needs `skinning: true`.
- **Draw legs hanging straight down from the hip (the bind pose) and let IK pose them.** Two-bone IK with a knee sign
  (+1 a man's knee, -1 a bird's); a splayed leg (crab, spider) yaws toward its foot first, a sagittal one rolls toward it.
  Set the ankle from the knee's world quaternion inverted times the goal, so the foot stays level whatever the body does.
- **Plant feet in the WORLD, not in the group's frame.** On landing a foot records its world point and stays there; a swing
  goes from lift-off to a predicted landing (rest point + host velocity x (swing left + half a stance)). Then the host
  moves the group at `stride / (duty x period)` and nothing slides, through turns and speed changes. Measure the host's
  velocity from the group's world position; do not ask the host for it.
- **Three stepping rules besides the phase:** standing, step back any foot that strayed from its rest point; walking,
  step at once any foot left more than a stride behind (the host outran the gait); on starting to walk, a leg already in
  the swing part of its cycle steps now, or it waits a whole stance and over-reaches. An out-of-phase step starts its
  swing at 0: a negative swing fraction made `Math.pow(sin(...), 0.7)` NaN and froze the legs.
- **Re-plant on the first update after a build, and on any jump further than it could walk in a frame.** The sheet built
  at the origin and then moved each mech into its lane: the feet stayed 40 m away (IK reach 31 x the leg).
- **Attacks are data: offsets from rest per bone, an ease per segment, events at named points** (`fire`, `impact`,
  `call`, plus `step` from the feet). Hosts fly the projectile from the event's position and direction. A muzzle point on
  a SPINNING bone (a rotary drum) fires each bolt from whichever barrel is on top.
- **Dangles are spring pendulums**: hanging (feathers, banners, a crane hook) or whip (poles, aerials, radiator vanes).
  Start a hanging one at its equilibrium or it swings into place on the first frames. Banner cloth fluttered on the CPU
  needs its edge weights clamped to [0, 1]: `pow(-1e-17, 1.3)` is NaN at the pinned edge.
- **Verify the skin on the CPU**, as the GPU does (bone.matrixWorld x boneInverse x bindMatrix per vertex), for "feet on
  the ground" and the declared box. Gait invariants: every leg steps, a planted foot moves < 3 cm, IK reach stays under
  0.995 of the leg; then march every lane 25 s with U-turns and assert the reach again (that caught the two bugs above).
  Attack invariant: the clip gives every event it declares and ends standing.

**The bug no screenshot explained:** three attacks looked wrong in different ways (an auger raised overhead, a pile driver
punching upward, a rivet gun aimed backward). Printing each weapon bone's world direction at each key's time showed every
pose was about twice its keyed angle: the attack layer took the union of channel names from two neighbouring keys, so
a bone keyed in both was added twice. Measure directions numerically before re-keying anything by eye. And when keying a
held weapon, add up the chain: the weapon's pitch is shoulder + elbow + wrist, so to hold it level the wrist must cancel
the other two (the first cleaver chop ended blade-up because the wrist did not).

**Z-fighting is an audit, not a hunt.** The owner's note "x/y fighting in dark areas" led to `KratorMechs.audit`: every
rest-pose triangle, then pairs from different meshes that are coplanar (normals within 1 degree, planes within 4 mm) and
overlap by more than 4 mm (2D separating axes), skipping pairs of one colour. It found about 2,000 triangles across ten
mechs; it is now a `verify.py --assert` invariant (40 per mech). The causes, nearly all in shared parts, so fix them there:
- a joint drum drawn exactly as wide as the limb round it (the dark-area fights): the drum now stands 16 mm proud;
- hub caps, lamp lenses and bezels within 3 mm of the surface behind them;
- rails as long as the groove they flank (their end faces coincide);
- a trim stripe as tall as the plate it lies on, or two plates of one height side by side;
- stripes of an awning overlapping by 5 mm (abut them instead);
- hexagonal rods along the edge of a thin panel (the rod's flat side lands within the panel's half-thickness);
- two coaxial parts each tilted about its own centre (a canister and its band).
The audit does not see parts passing THROUGH each other: a deck ballista on a turntable swept through its awning's valance.
Check a pivoting weapon at its idle swing and at the attack's extremes against its neighbours.

**Livery that reads as paint over metal:** route painted plate in a saturated colour into its own bucket with a chipped
paint map, and let the shader show bare steel where the map is dark (`mix(steel, vColor, smoothstep(lo, hi, detail))`).
Keep bump low on fine scratched metal: a derivative bump on a 1 m tile sparkles at distance. A brief of "metal shades with
orange livery" means a colour budget: structure in steel and gunmetal, orange on the armour plates. The first pass was
mostly orange and the owner noticed.

**Working order that held up:** a parts library (joints, pistons, cages, feet, a torsion ballista with its own bones, a
seated pilot) and a culture dressing file (sun, phalerae, crests, feathers, vexillum, sashimono) first; ONE machine through
build, rig, verify and screenshots; then the rest one file each. Review many at once with a contact sheet per machine (two
views, a walking frame, three attack frames) instead of single shots.

## 5n. A fauna kit: animals as data on shared builders (Oct 2026)

Every animal of Krator moved into one kit (`kits/fauna`), the way furniture moved into the catalog: an `ANIMAL({...})` entry
is data first (tags by biome, koppen, aridity and climate; yields; traits; the life layer's numbers), then a build that draws
the animal as named parts a host can move (body, head, tail, legs, wings). `fauna_bundle.bundle(groups)` ships the groups a
world asks for as ONE closure exposing `KratorFauna`. About 190 animals later:

**Plan before drawing.**
- **Plan by biome, in a table, before any animal is drawn.** Each biome gets at least two grazers, one predator, one flyer
  and one water creature. Give the owner the table with the proposed names first: they will redirect it (a giant sea lion
  for the Ring Sea, domestic stock, "make some sea and lake fauna"). Where biomes overlap (the Throne's ten sub-biomes) share
  creatures instead of inventing ten sets. Start with the biome that has the fewest animals, then go in waves, one commit each.
- **Pin a name the owner uses that the repo lacks.** "Plumelands" was nowhere in the repo. Take the nearest reading (the ash
  plain under the volcano's plume), tag it as a new biome, write the assumption into the plan, say so in the reply. The owner
  confirmed it; only then retag existing animals, because a tag edit changes the group and every kit that bundles the group
  must be rebuilt (only the Ash Nomads bundled `ash`).

**Builders, not one-off code.**
- **A dozen shared builders, a five-line entry per animal.** Quadruped, fish, serpent, crab, ray, squid, jelly, octopus,
  bee, six-limbed, glider: each takes a `spec`; an animal is dims, mass, yields, a lore note, speeds and colour variants.
  New capability goes into the builder as an option (`stock`, `limbWeb`, `glowTips`, `lure`) so the next animal gets it for
  free. The entry helper fills default tags and derives the rest (a centaur gait adds `climbs` to locomotion).
- **Scale by spec, not by new code.** The Rift's four gliders run from a raccoon-sized one (1.2 m span) to a
  quetzalcoatlus-scale one (10.8 m span) on one builder. The big one needed its own triangle budget and a shorter tail,
  or its length beat its span.

**Declared size is a contract.**
- **Verify asserts the contract** (12 checks): the built box within 10% of the declared `dim`, the animal on y = 0, triangles
  under budget, tags and yields in the vocabulary, every mode (idle, graze, walk, rest, fly, swim) keeping the animal in
  its box, a deterministic build, detail maps decoded. Do not paste a measured size over a bad build: look at the animal first.
- **Fit `dim` by script.** Build, assert, raise only the failing keys' `dim`, repeat (one to three passes). If it never
  converges the failure is not box-related: read the FAIL lines. A flyer declares its FULL wingspan (the animation check
  fails an animal that "grows" past 1.6 times its width). Webbed gliders pass the default 9,000-triangle budget: give the
  entry `data.budget` (11,000 to 12,000) rather than raising the default for everyone.
- **Run the assertion pass alone.** Screenshots taken at the same time starve it and both time out.

**Anatomy that reads right.**
- **Ask what the beast should NOT read as.** The first six-limbed animals came out insectoid; the owner wanted them
  ambiguous. What fixed it: a shoulder or hip bulge so each limb grows out of the body, a heavy thigh, a knee, a tapering
  shank, a padded foot with blunt toes, a seamless torso lofted in rows with belly and back shading, a muzzle with nostrils
  and a mouth line. A `stock` option (body and limbs times k, legs divided by k) cures spindliness in one number.
- **Options that suit a pony break a raccoon.** The ash racer's `hindBig` thighs stood up through its back and its swept
  crest read as a flat slab; both came out and the limbs got thicker instead.
- **Clamp whatever hangs.** Feet, whiskers and hanging tails dipped below the ground until they went through `Math.max`
  and the feet got a floor. The on-the-ground assertion found them; the eye did not.
- **A colour function can return nothing.** A `pat(x, y, z)` that returned null turned a fish white: end with
  `p || mix(...)`. A mix helper given arrays of colours also returned white until it accepted them.
- **Judge each animal in the pose it is used in, at the distance it is seen.** A contact sheet of rest poses from far away
  hid the membranes and made every glider look spidery. Shoot per pose (walk from the front three-quarter and side, fly from
  above); `?only=key&mode=fly` plus `_sheet.view(i, 'top')` does it. `verify.py --views` takes names (`front34`, `side`,
  `top`), not numbers.

**Gaits and gliders.**
- **A gait is the owner's call, scoped by habitat.** The `centaur` gait: front limbs always arms, middle limbs arms at a walk
  and legs at a run (blended by speed), hind limbs legs. It is for arboreal animals in biomes with hypertrees (the
  hyperjungle, the NW bay, the Throne's windward side), NOT every six-limbed beast; lowland gliders use it too. Its animals
  must climb: a `climb` mode pitches the body up the trunk, and `gait.walk` lets a flyer walk on the centaur gait while its
  type stays `flyer`.
- **Glider membranes go between the limbs, like a bat's, not on the back like wings.** A web from limb to limb as ruled
  surfaces (front to middle, middle to hind, hind to tail) with a scalloped free edge and a sag. In a glide the limbs go
  level (spread anchors); folded, the web is a small flap. The fanged ambush glider gets the full bat panel set (a
  propatagium, fanned membranes between finger struts, a membrane to the hip, one from hind leg to tail). A plain
  "reptilian" glider is reptilian only: no fangs unless the brief says so.
- **An alien biome gets an emissive vocabulary.** The Rift's gliders carry glowing limb tips, a row of lamps down the back and
  a lure on a stalk, all drawn from the kit's `glow` family, over dark bodies and coloured veils.

**Process.**
- **Rebuild what the change reaches.** A runtime or core change: rebuild every consumer (Scyvoi, Desert Nomads, Ash Nomads)
  and run its own `verify.py --assert`. A group's tag change: only the kits that list the group.
- **The plan and README are the log.** Each commit adds its line (what, why, the count) to the kit's plan and README, so a
  fresh session knows which biomes are done. Commit and push every step; open no pull request and republish no gallery
  unless asked.
- **Know what procedural cannot do.** Invented anatomy, insects, fish and gliders work; real animals with feathers or humps
  (goose, turkey, camel, small birds) stay weak. Plan generated models for those (Meshy: preview 20 credits, refine 10;
  rig through `rig/qmodel.py`), and when the credits run out (a 402) defer rather than fake it. Never write an API key into a
  file; a key pasted into chat should be rotated.

## 5r. A vassal kit on a host's contract, and furniture textured from a delivered art set (Pylon, Talia, the Iziz court, Oct 2026)

Talia (a university and caravan city) and Pylon (an arcology town) are kits written on the Iziz Vernacular's contract and
built on Iziz's page (`settlements/iziz/build.py --kit`): the host's helpers, materials, hollow bodies, interiors and
export are read in place, the kit adds builders, rows and its own catalog culture. The owner reviewed it live, several
times. What held up, and what cost hours:

- **A kit on a host's page takes everything by `kit.json`, nothing by copy.** `external` lists host and core fragments
  read in place (the export contributor, the stage, `core/walk`), `core` the shared modules, `furniture` and
  `interiorSets` the catalog cultures and room sets, `pack` its own texture pack. Give each kit its own seed block
  (Talia 9401-9799) and open every builder with `reseed(n)`. Watch the placer's own option names: `o.y` was the
  host's base height, so a sky bridge given `o.y` for its deck sat on the ground (renamed `o.deck`).
- **"No dark voids" means a real opening behind every hole.** The owner rejected dark recessed boxes standing in for
  doors and windows. Map every fill to a door (tall and wide enough, no sill) or a glazed pane, cut the wall with the
  host's hole tool so the room shows through, and give pointed windows a head. Leave the host's own dark recesses alone
  (they are its sheet's to fix) and note to re-import its buildings when it does.
- **A hollow body needs a ceiling and storey slabs that are rings, not lids.** Seen from above with no cut-away, the
  rooms showed through roofs, and string-course slabs spanning a room became a second floor 30 cm above the real one.
  A tidy pass after each builder turns any thin slab spanning a room (or lying just under a planned floor) into a ring
  round the wall, and puts a ceiling under the body's top. Check a "floor too high" report against the plan's levels
  before moving anything.
- **Walk on what the plan says is a floor.** Register each room's floor rectangle and each stair as a strip from the
  interiors plan (`KWALK.floor`, `KWALK.strip`), plus the tops of large solids (terraces, podiums); a polygon walker
  choked on degenerate room polygons, rectangles did not. Wrap the host's `take` once so its camera gets the registry.
- **Budget triangles per type, not per sheet.** A cloister of lathed columns hit 288k triangles; ten-sided shafts,
  six-sided balusters and low-poly capitals brought every type under the cap without the owner noticing.
- **Texture catalog furniture without UVs, two ways.** The catalog batch merges every piece into one world-space mesh
  per render family, with vertex colours and no UVs. (1) Where a picture must sit exactly (a canvas, a frame's moulding,
  the band round a jar, a whole carpet, book spines on a shelf), lay a UV'd overlay on the placed piece in its own frame
  (+z front, y up from its foot), one InstancedMesh per texture and shape. (2) Where a pattern should run over a
  surface (marquetry, brocade, cut marble), give the court tier palette keys of its own a hair off their plain twins
  (`courtMahogany` 0x6b2b1f beside 0x6a2a1e), add a texture-family split for those keys, and map the split buckets
  triplanar in world space: full colour where the set is the surface, a detail map multiplied into the palette colour
  where it is grain (gold leaf, velvet). New keys keep common furniture and every other culture plain. Push the split
  rules from the culture's own file, so the shared core does not change.
- **Overlay geometry must hug the piece.** A lathe sampled evenly in height cut inside the jar's shoulder, and the old
  terracotta showed as a ring: keep the profile's knots as points and set v from height afterwards. Put overlays a few
  millimetres proud and give abutting ones different depths (frame sides between the top and bottom bars), or they
  z-fight. A metallic overlay with no environment map renders dark bronze; keep gilt's metalness low.
- **Ask for art as sheets of cells, cut a few pixels in.** Eight paintings on one 2:1 sheet (four by two) came back
  clean; cut each cell 3 px inside its edges. Pick a painting per piece from a hash of its position among the sets the
  page's pack actually holds, so a page with fewer sets still draws one.
- **Find what the owner means by "those vases" from the page, not the catalog.** The tag registry knows every placed
  piece: list what stands within a few metres of the pieces in the screenshot. Here they were a Talia jar stand and the
  Iziz ewer, not the catalog's urn.
- **Before blaming your change for a failed verify, run the committed page.** Every Iziz page ended on a WebGL context
  loss once memory ran low with other sessions' headless browsers running; the committed page, with the committed
  texture sidecars swapped back, failed the same way. A crashed run also prints no "FAIL", so a grep for it reads as a
  pass: check the exit code.
- **A full rebuild touches pages that are not yours.** `test_all.py` rebuilds everything, including pages whose sources
  other work changed and never rebuilt. Rewrite baseline rows only for your pages, restore the rest, and check every
  page you commit has all its texture sidecars tracked (a growing pack splits into `-2` files).
- **Take the host culture's furniture outright; add only the signature pieces.** The owner's call for Pylon: four pieces
  of its own (a leather banquette, a hearth block, a platform bed, a niche planter) and the rest from Iziz by the culture
  chain, set from the kit's room set (`IX.CULTURE_FAMILY.pylon = ['iziz', 'post-apoc', 'scrap', 'generic']`). The catalog's
  verify fails a piece whose built box leaves its declared size (a hearth slab standing 22 cm proud of a 70 cm depth) and
  a `materials` tag outside its list (`plant` is a family, `foliage` the tag): run `verify.py --assert` after adding one.
- **When the host's build changes, prove its pages did not.** Hash every page and manifest the host writes before the
  change, rebuild after, compare (`sha1sum -c`). A renamed function argument shadowed by a loop variable changed every
  Iziz page once; the hashes caught it, the eye would not have. A page that differs before your change is someone
  else's staleness: rebuild it without your edit to tell which.
- **A kit's sheet exports to Godot through the host's contributor, read in place.** Add the host's export fragment and
  `core/biome/44-core-stage.js` to `external` and `export` to the target's core. Two things a sheet differs in: its
  materials come from two packs (look a material up in the host's pack, then every other; the harness copies each as
  `tex/<pack>.pack.json` side by side and must fail on a file name two packs share; the importer reads a texture's own
  pack), and it has flat ground and no weather (the test takes a `--sheet` mode rather than a fake negative). Prove
  the host's own export unchanged by exporting one box before and after and diffing the JSON field by field: only the
  running clock and the sky picture may differ. Choose the committed box for size: with interiors baked as furniture
  meshes a wide box was 12 MB of glb, one street 1.5 MB; pick a street whose buildings use the kit's own pack.
- **Push only your commits from a branch you share.** When another session's unpushed commits sit under yours, cherry-
  pick yours onto the remote's tip in a temporary worktree, `git lfs pull` the tex/ packs the build reads (a fresh
  worktree holds pointers and builds black surfaces silently), rebuild every generated page there (a conflict in a
  built page is resolved by rebuilding, never by picking a side), re-export any Godot case and rerun its test.
  Rewrite baseline rows by hand for the pages you changed: `port_baseline.py --write` in a fresh worktree rehashes
  every LFS pointer page as if it were built. Read the log right before the push; a rejected push means someone landed
  first: rebase, rebuild, check again.
- **The gallery's parts re-split, so a page can move.** When a world seems to have vanished from its part, list the
  files of every part before restoring it: here Pylon had moved from I-S to S-Z with its packs when Talia was added.
  Read a part's URL just before publishing to it; another session may have published since, and the tool refuses a
  file you did not see last.

## 5ae. One building on seven engines: the Order's chapterhouses (core/hall, Dec 2026)

The owner asked for the Order of Historians' chapterhouse in every host that keeps one: nineteen nodes in eleven kits running
four engines (the Ancients core with the Vernacular helpers, the Yuni engine and Locus's fork of it, core/engine, the catalog's
asset engine), plus Keepwell, an 800-resident monastery. What worked and what bit:

- **The record first, then one drawing against an adapter.** `KHALL.chapter` is plain data (rank, rooms, headcounts) and frame
  'chapter' sets it out; the Vernacular hosts got a drawer with dress hooks (`vncDraw`), and every other engine the SAME drawing
  written once against an adapter of a dozen primitives (`core/hall/80`, `KHALL.drawChapter`: box, cyl, cone, ball, beam, disc,
  window, door). Each engine then needs only its adapter (core/hall/host/90, 91; kits/yuni/extra/59w), and the Order's forms and
  colours live in one place. The drawer touches no three.js, so it is `[G data]` and Godot can take it.
- **Test the drawing in node through a recording adapter**: every chapter to be built, whole and cut, draws finite, non-empty
  shapes inside its own footprint, hands over every catalog piece of the storey it opens, seats every monk; a muted dress is a
  negative. It found nothing wrong only after the test's own extent maths stopped treating long boxes as circles.
- **Engine traps** (each cost a rebuild): a page that wraps its code in `BUILD()` hides the spec from the checks (put it on
  `window`); an engine that centres a building on its origin needs the record's z shifted (`KHALL.chapterFoot`'s `oz`); an engine
  whose cylinders are capped draws an open drum as a ring of staves; a fork that demands a culture tag on every asset refuses
  one without; catalog-engine colours are linear, the drawer's sRGB; a beam from y 0 dips below the ground at its corners.
- **A geometry bug shows only at the extremes**: the lantern stood at 0.62 of the cone's height, inside the cone on every drum,
  and nobody saw it until Silkhead's 10 m drum made it obvious. Check a drawing at the largest and smallest record it takes.
- **A second page of a kit**: its own `--chapters`/`--halls` output, its own build manifest (swap `build-manifest.json` back),
  the kit's sheet left byte-identical; a new page inherits the shell's baselined `check_assembly` findings (record the same
  finding for it) but not unbaselined ones (leave those visible).
- **A new catalog culture is a core/tags change**: the vocabulary copies the catalog core's list and pins a digest, and both reach
  every page, so a new culture waits for the all-builds rebuild (TODO.md's ride-along list) and its pieces are tagged an existing
  culture with a style until then (`order`/`oidong`, as the Warden Tribe's are `kimr`/`warden`).
- **Fan-out to subagents**: one brief per host group, naming the worked examples to copy and the files not to touch; they do not
  commit; the shared drawer may be edited only for a bug or an optional hook. Three edited it at once and one dropped another's
  header lines: after the last report, rebuild and re-verify every page the shared drawer reaches before committing the pages.
