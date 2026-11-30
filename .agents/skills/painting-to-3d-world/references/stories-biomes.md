# Build stories: biome kits and vegetation

Vegetation, biome kits on climate fields, stations, coasts.

Moved out of `SKILL.md` on 2026-10-27 (CORE-IMPROVEMENTS item 18) with their original section
letters, so "skill 5p" and the like still resolve. Text unchanged. The lessons they hold are in `SKILL.md`'s
checks catalogue and short rules; read a story when you work on that kind of build.

## 5b. Vegetation is its own discipline

Foliage is the largest population in any of these worlds and the one that most
decides whether the result looks built or looks alive, and it is where the same
handful of mistakes recur in every project. Put every plant behind ONE module
that every builder calls, and read `references/foliage-kit.md` before writing
any of it.

**When foliage looks wrong, measure the forest before touching the plants.**
Trunk heights binned, plants per hectare by ring, species mix by patch — three
numbers from one headless eval, and they usually say the primitives are fine
and the PLACEMENT is the problem: a canopy of 13-42 m trees beside a
kilometre-tall building, a floor at 7 plants per hectare in a single ring,
four species mixed so evenly the eye integrates them back into one green. The short version: leaf masses are alpha-mapped crossed quads
carrying ONE centred rosette with transparent corners (a texture that fills the
UV square makes every card a green square, which is the blockiness cards exist
to cure), measured at 55-65% opaque coverage; card size is capped near 16 m or
you are drawing a picture of a 16 m leaf, so coverage comes from count, not
size; four species means four leaf TEXTURES and four silhouettes, because four
hues within 0.17 of each other read as one green; hanging things are ribbons
pinned at the top; moss is a flat mat that has to be rolled over to face the
ground on a ceiling; growth on a structure needs the ledges, the risers and the
soffits treated differently, and which is which is the builder's knowledge, not
the geometry's. Check every new primitive's winding with a cross product on
paper -- a fan wound the wrong way is invisible from the side it is meant to be
seen from, and the symptom is indistinguishable from "not dense enough".

**Before a large-area biome, budget the forest, not the tree.** On a map of tens of km², count trees per LOD band (hero / mid / impostor) and triangles per instanced ITEM before tuning any builder; the small items (cushions, boulders, twigs, pods) are usually the budget, and full-detail heroes must be a small fraction (see threejs-pitfalls, Northern Highlands).

The placement half of this cuts both ways once buildings exist: flora usually runs BEFORE the building pass, so a tree it drops can never be removed to make room — it can only refuse the building. Leave the middle of a park unplanted, and make scheduled plots unplantable, in the flora pass itself.

## 5c. A biome is a kit on climate fields (the Rift, Sep 2026)

The eastern abyss and the Rift were built as BIOME KITS rather than worlds: a shared, engine-independent core (instanced items, merged vertex-coloured buckets, leaf cards, placement grids) plus one set of fragments per biome, and a host that hands the core `terrainH`, a mask, obstacles and a few CLIMATE FIELDS. Thirty-four species, five zones, 24M triangles, and the whole thing ports to another world by binding the same fields. What that shape taught:

- **Zone from fields, never from the map.** The host exposes `wet / salt / upland / flow / mist` as `(x,z)->0..1`; the biome's zones are smoothstep thresholds on those and nothing else. A world that binds the fields gets the same jungle, savannah, cloud forest and crest without touching a species. **Cache the fields on a coarse lattice before `init`** (18 m cells for a 6 km map): the placement grids read them a million times per build and an analytic field with a dozen fbm calls took the build from thirty seconds to minutes.
- **One hue drives every accent.** The lake's hue sets the water, the crust, the shore plants, the blooms (its complement) and the second colour of every iridescent leaf. Change one number and the biome re-keys itself; a yellow lake gives a green-to-purple valley, a red one green-to-cyan.
- **Builders read their species from the tree, not from a fixed index.** `const S=SP[T.sp]` instead of `SP[3]` is what let the cloud forest reuse the jungle's builders as light-green variants (a new record, an alias `B[23]=B[0]`), and a `scale` option on the placement pass grow saplings from the adult builders with fins and flower heads in proportion. A species record carries everything the variant needs (`leaf`, `irid`, `flowers`, `ribs`, `dome`); the builder carries none of it.
- **Count triangles per item times instances before you add the item.** The first Rift build measured 27.5M against a 7.4M predecessor, from three things: a 340-triangle helix put three to six times per curl plant, 9 m faceted brain domes, and a 28-triangle capped cylinder as the beam under every tiered tree (open-ended six sides is 12, and the ends are inside a bole or a clump anyway). The heavy items are always the many small ones, not the hero trees.
- **Silhouettes beat displaced spheres at this scale.** The brain-coral dome never read, at 320 or 1280 triangles, smooth-shaded or not; a lathe with ribs (the trumpet tree) read from the first frame. Lathes, tubes and cards; spheres only as impostor blobs.
- **Iridescence is a second per-instance colour, and it needs a normal.** The foliage hook mixes a second colour in by sun-facing and grazing angle. Items with no normal of their own (fans, fins, tufts, rosettes) fall back to world-up, which is grazing at every horizontal view, so the whole jungle went blue. Give fins and fans a per-instance outward normal (`aN`), and pull the second colour part way back toward the base for the items that must stay on world-up.
- **A registered volume must hold at least one instanced item.** The probe's non-empty invariant counts instances and mesh centres; a species built only from merged lathes (the spire cactus) failed it on sixty-nine trees. A bud, a bloom, anything instanced, on every one.
- **A benched mountain face needs run.** The first ridge climbed 390 m in 370 m: forty-metre treads between 68-degree risers, where nothing could root and the painter showed rock. Spreading the climb over 640 m and cutting the ramp into treads with a sinusoid (`f - A sin(2πnf)`, `A = 1/(2πn)` so the treads come out level) gave the cloud forest its ledges. The mask goes to zero on cliffs; the painter lerps to rock by slope.
- **A finite ground plane shows the sky dome below the horizon from any high viewpoint** (seven degrees down from a 430 m crest). Fade the painted wall out under the horizon on the overlay dome and paint the under-horizon of the main dome with the zone's ground colour by azimuth, half lost in haze, or every crest view ends in a grey band.
- **Software-GL verification at 20M triangles is three to four minutes a view.** Six views a run, the error panel a hard fail, invariants (non-empty volumes, no NaN, per-pass budgets) every run, a baseline saved by the run that passes; and the ceiling is a number agreed with the user, raised on request and written into KNOWN_ISSUES with the measured figure.

The SW and NW lowlands kits (Sep 2026; 27 and 23 species, 11.2M and 9.4M triangles) were built by copying the eastern abyss's core and writing new species against it. They added:

- **Foliage hangs off the skeleton, never off the crown volume.** Clumps scattered inside a crown ellipsoid float wherever no branch reaches them, and users notice it at once. Put every clump within a third of its own size of a real branch point; give every crown top a leader; put flowers and fruit on the TIP of a twig grown from a branch end, never at an offset from it ("so they show from the ground" is how the magnolia's flowers ended up hanging in the air).
- **A copied kit brings the source biome's traits with it.** The abyss trees carried cauliflory, and perched bromeliads painted in heliconia reds read as flowers growing out of trunks. When the brief says "normal flowering trees", go through the inherited builders and palettes and take out anything the new brief doesn't ask for.
- **Width comes from LIMBS, not from bigger clumps.** A wide crown is long limbs that sag, rest on the ground and rise again, with the crown carried on short flat secondaries. A vaulting avenue (the Wormsloe oaks) needs its own limb, described by reach, peak and end height: it climbs steeply, arches over at 40-55% of its reach and comes down at the tips. "More massive" means height, bole AND crown radius together (+50% each), and the hero species is exempt from the density knob, so cost it first.
- **"Verticality" is a habit, not a scale factor.** For "50% taller, thin, few low branches", raise H, start the crown high, shorten the limbs and use column, fastigiate and spire habits. Keep the exceptions the brief names (the willow) on their own builder.
- **Every species needs a far form, small ones included.** The kits stopped drawing their manzanitas, palms and cycads about 1.2 km out, and from the hills the chaparral visibly thinned at a ring. A 20-triangle blob impostor in the species' colour costs almost nothing.
- **Preset views are FOUND, then checked.** `viewTree(species, near, dist×crownR, height, look, side)` frames the nearest detailed tree of a species from the sun side, so a placement change never strands a view on empty ground. It can still put the camera inside a NEIGHBOUR's crown: look at every shot and change the side angle.

## 5t. A biome built as stations, with its rule, its traps and its lessons (Korona, Oct 2026)

Korona (`biomes/korona`) is the north-east under the gas giant: tepuis and a carnivorous-plant hell, built in one day as
six Throne-style stations (the tepui, the pitcher hollow, the fertile basin, the trenches, the lee gorge, the hoar
table) on one `src/`, each station a folder of host fragments that override the shared ones (`build.py --station
<name>`, `station.json` naming its page, the other kits it reads and their packs). The owner reviewed every page live,
three side sessions ran the look pass, the ecotones and the gallery, and a merge brought it all to main. What held up:

- **Texture prompts before the first build.** The owner asked for the whole prompt list up front so no station was built
  and verified twice: one section in `core/materials/PROMPTS-NEEDED.md` (19 prompts, tiles and cards, each with its tint
  and scale written in), delivered as a batch, packed once, then built. Prune the delivered entries into a log line.
- **One rule decides where the danger grows, and the page proves it.** `hell = poor x wet x warm`, with `poor` from the
  rock, the wet and the station's extra and cut by `rich`; man-eaters only over .5, lesser traps from .3, the reagent
  only on rich ground. Every station's host checks test the rule on its own geography (no man-eater where hell is under
  .3, none above the cloud, the cold traps only at the melt pools) with a negative control each, and the inspector
  prints the fields at the point. When a station's traps come out wrong, move its fields (`poorExtra`, `rich`), not the
  rule.
- **Stations share one host and differ by a stage.** The shared land fragment reads everything from `STAGE` (the rock
  bodies, the floor, the fields, the pools, the masks a kit may use, the layers the floor wears, the bias per plant, the
  safe path) and the station's `45-host-stage.js` ends in that object; a station adds a kit by listing its fragments and
  pack in `station.json`, and the build reads them in place under their own masks. Every extra a station may set
  (`meadow`, `extra`, a bias) defaults to 0, not 1: an undefined `cobraMeadow` once placed 918,541 cobra lilies and
  looked like a hung verify.
- **Mind the kit you read in place.** Its far-impostor cone is measured from the stage centre (`heroR` at least the
  stage radius, or a brown pyramid stands in the gorge); its pack name is its own (`ehigh`, not `ehighlands`); the
  fields it reads (`grep "BIO.field('" and "F('"`) must exist on your page; a kit that sets `BIO.range` needs the host's
  `lodTick` every frame or its far stand-ins draw over its trees; a long strip wants `BIO.LOD.chunk` 2000. Read its zone
  function before choosing a band (a shore zone that is terrain height under 3.2 m; a crag zone that needs rock over .75)
  and its `build(opt)` options before fighting its zones. Swap `MASK` per kit and restore it in `finally`.
- **The rock is KSTACKS records, weathered on the record.** A table drawn from clean cylinders reads as drums: stepped
  beds (`1 - .022 k`), `weather`, lobes, an apron and a rim chamfer on the tier tops, streaks on the walls. A body footed
  under the lowest ground buries itself on a slope (a mesa on a crest wants its first tier taller by the drop, a stack a
  `lift`); a wrapped `topH` (knolls, a tarn's basin) must be what the mesh draws, not only what the field reads. Anything
  hung on a wall (carvings, talus, an apron) is placed against the DRAWN ground by rays and recorded with its distance
  off the wall, so a check can measure it.
- **Ground tiles need a dither, not a second scale.** The owner's first note on the tepui was the repeat and the
  floating plants: a hex-cell bomb (per-cell turn and shift by a fract hash, three corners blended by cubed weights, two
  scales mixed by value noise, a coarse luminance and hue drift) on the top, floor and wall materials; walls keep beds
  level with a small rotation only. A library set's mean colour is what 500 m shows: a strong per-layer tint is the knob.
  An instanced item on a bucket's skin comes out black without an explicit bright colour; a leaf material on a cylinder
  shades dark (bark material, vertex colours off).
- **Traps are records that move.** Each carnivore is a trap record (`kind, mouth, preyMax, cycle, lure, danger`) in
  `core/tags`, and its moving part a shader hook on the trap cycle (`hinge`, `fold`, `whip`); a pitfall has no cycle until
  you give it one; at the page's speed every trap is shut most of the time, so expect the shut state in a screenshot.
  The owner asked for what moves and what the plant looks like in the same breath: a punji pit, a bear-trap, a numbing
  thorn that became a Jumanji flower; sketch the silhouette (stalk, petals, throat, tongue) before the first build, and
  a plant made of buckets only needs one instance inside (a mouth disc, an eye) or the probe reads its volume as empty.
- **Take the core modules before the owner has to ask.** The audit (`CORE-ADOPTION.md`) found the pages drawing a disc
  per pool and a ribbon on a plain material with no `core/atmos`: the stream became a `WATER.flow`, every pool and
  pothole a `WATER.still` record drawn as one mesh on `WATER.stillMaterial`, `core/atmos` bound for the clock, the
  skylight (the page's own sky and giant given to the water only) and the export's `atmos` section; the verify's export
  profile requires both. What the core lacks (a `hazard` tag key) goes to its `PROPOSAL.md`, not into a kit's own field.
- **A pool under a rough top needs a basin** (the roughness damped inside it) before any plate shows; a frozen one is
  the page's ice plate, not a water record. A preset view set at a plant's foot stands inside its crown: scale the
  camera by the plant's height or look from over the canopy.
- **Probe and verify on this harness.** The probe samples a merged mesh once, so many-part things (154 icefalls) are
  tag records, not registered volumes; a page's bake blocks the main thread for ~40 s, so wait before scripting it;
  "Target crashed" is memory (drop a pass or the quality), the 1-in-7 SwiftShader flake is a shader-info-log TypeError;
  `--assert` does not screenshot presets (`--views` does); a soft budget OVER still says OK. A fresh worktree holds LFS
  pointers for the pages and the library sets: pull them first or the surfaces build black. Rewrite baseline rows with
  `port_baseline`'s own functions; `make_index.py` and `audit_port.py` rewrite every build's index: keep only yours.
  Stopped verify loops leave `chrome-headless-shell` orphans at 500 MB each: kill them before the next run.
- **Merging side sessions.** Merge main first, then each branch in turn; take generated files (`dist/`, manifests, the
  baseline, `INDEX.md`, `PORT.md`) from either side and regenerate, and read every source conflict (two closed entries in
  a `KNOWN_ISSUES.md` both stay; a gallery log keeps both versions' entries in date order; main's later decision wins over
  an older branch's). A change to a shared module (KSTACKS) is proved on its other takers by an old-vs-new record
  comparison, whose pages then differ by the module's text only. The lessons each side session leaves in its notes folder
  are the raw material for this section: ask for them in its brief.
- **Publishing a multi-page kit.** Join a gallery part that has room rather than make an artifact (sum the live listing's
  sizes); name station cards "Korona 1 · the tepui" so the alphabetical sort keeps station order; edit the live index in
  place (`raw_decode`'s end index is absolute); copy pages byte for byte (a Windows write adds CRLF); read the artifact
  before publishing to it; log every version in `gallery/README.md`.

## 5u. A coast biome in a parallel session, and what the owner's live review caught (Farside, Oct 2026)

Farside (`biomes/farside`) is the crater's one ocean shore: the sea's plants come ashore. It was built in one session of
its own (one of five biome sessions running at once off a shared rebuild branch), as four Korona-style stations (the kelp
coast, the strand, the front, the fog belt), with the north-western lowlands kit read in place for the native forest.
The owner reviewed the pages live mid-session and sent short notes; every one of them was a defect a verify would not
have caught. What held up, and what the review taught:

- **Ask the plan's open questions first, batched, then build.** One question card with four questions (species, the
  octopus's builder, how much settlement goes on a biome page, the State's view) before any code: the answers changed
  the works (drawn, but tagged as another kit's furniture to backport later) and nothing had to be redone.
- **Coast coordinates make a coast easy.** Every station's ground and every field is a closed function of `(u, v)`: u
  inland down the wind, v along the shore (`UV`, `XZ` on the stage). The shoreline is `shoreU(v)`, the signed distance
  inland is `u - shoreU(v)`, and the sea, the beach band, the wrack line, the terraces and the spray are all one-liners
  in it. The wind's direction is the u axis, so "streams inland" is one vector the whole kit reads.
- **A plant that leans with the wind has a check that can fail.** The blades hang along `streamDir` (down the wind,
  flatter in the spray); a host check reads every blade's quaternion and wants 85 % down-wind, and its negative feeds the
  reversed wind. A negative must be able to fail on every station: on a page with no blades (the fog belt) hand it one,
  and inject the misplaced plant where that page has water (a stream when there is no sea), or the verify fails with
  "PASSED A BROKEN INPUT".
- **Placement on core/rand from the first line.** A kit-level grid (`FARSIDE.kgrid(salt, cell, accept, fn)`): one
  candidate per cell from `KRAND.stream(KRAND.cell(KRAND.child(root, salt), ix, iz))`, each plant built from its own
  `KRAND.hash`; the keep-clear between stands on `KSPACE` (a linear scan over 15,000 stands is 225M tests). Geometry
  variants are built once from their own streams too (`KRAND.hash(child(seed, 'farside-coral'), kind, variant)`).
- **Count every pass before you look at it.** The first floor held 338,000 lettuce sheets and 215,000 anemones (cells
  of 1.8 and 3.4 m over 5 km2); the owner's request for more kelp-forest species took the page to 68M triangles before a
  trim. After any pass change print `window._biome` (counts per item) and the triangles per item (instanced count x the
  geometry's triangles), and fix the worst three: a cell size, a clump size, a geometry (a 20-cylinder coral colony is
  1,200 triangles; seven rods are 70). Tie the 3D near-band variants to the spine's floor radius, keep cards for the mid
  band.
- **A custom ground shader must decode sRGB itself.** Sampling the library layers with a raw `texture2D` skips three's
  map decode: the wrack layer (99, 71, 40) rendered as pale sand. `pow(c, vec3(2.2))` per read.
- **Dither every ground layer** (the owner: "ground needs dithering for most textures"). Korona's hex-cell bomb
  (`kdither`, `kditherW` for rock that keeps its strata level, `kmacro` for the coarse mottle) on every layer, each read
  only where its weight is over 0.004. It is copied into two biomes now; it belongs in core.
- **Things that lie on the ground lie on its slope.** A flattened lobe put at the ground's height under its centre
  floats off a rock knoll's flank: tilt it to the normal from central differences over its footprint and seat it at the
  lowest of its centre and ends. A stalked plant on a steep face: seat its foot at the lowest ground round it.
- **Wrap epiphytes round the bole, not beside it.** Sponge crusts as half-domes offset by the bole radius stood off the
  bark with no underside. A lathed shell on the trunk's own axis (the instance at the trunk's centre, scaled by the
  bole's radius at that height, its inner face at .96, a closed underside, the thickness tapering to nothing at the
  arc's ends) reads as grown there. Dress only the read-in-place kit's trees drawn in full (`lv > 0`), or a sponge hangs
  in the air where only a far stand-in stands.
- **Low-poly round things read as polygons.** Icosahedron(1, 0) bladders were the first thing the owner saw; a
  Sphere(1, 7, 5) with smooth normals reads round at a bladder's size, and the few big floats take a rounder one.
  Geometry fixes a shape problem; ask for a texture only when the surface itself is wrong.
- **The shared sky owns the fog.** `ATMOS.sky` sets `scene.fog` every frame, so `ATMOS.bindWeather`'s thickening never
  shows unless the weather is handed to the sky too: `ATMOS.sky(preset, {..., weather: () => ({cover, grey, fog})})`.
- **Give the owner the hour.** core/host shows the hour slider (and run / hold) only when the page's clock takes it
  (`clock: {hour, onSet}`); without `onSet` the page is stuck at its opening hour. Open a biome page in full daylight.
- **Another kit's defect seen on your page: fix it on your page, note it in theirs.** The lowlands kit draws its shrub
  lobes on a plain shared material; Farside gives the `lobe` def its own textured material in that kit's registry
  (`BIO.kits.nwlowlands.defs.lobe.mat`) before the bake, and the kit's own fix is a `KNOWN_ISSUES.md` item there (the
  owner asked for both). Changing the other kit would have meant rebuilding every page that reads it.
- **Three r128 has no `BufferGeometry.applyQuaternion`**: `applyMatrix4(new Matrix4().makeRotationFromQuaternion(q))`.
- **In a shared heredoc, an escaped quote is a trap**: a `\\'` inside a Python string written through bash came out
  as a bare `'` and broke a JS row. Write edit scripts to a file in the scratchpad and run them.
- **The GPU verify lock is shared by every session on the machine**: queue a run in the background with the lock loop,
  never hold the lock while building, and do not rebuild pages a queued run will load (its results then mix builds).
  Iterate on looks in the in-app browser (a launch.json static server; add a `?v=` to the URL or it serves the cached
  page) and keep verify for the assert run.
