# The foliage kit

Vegetation is the single largest population in any of these worlds and the one
that most decides whether the result looks built or looks alive. It is also
where the same four mistakes recur. This is the kit that fixes them, as built
for the Hexahedron (`examples/flora-module.js`, a working copy of
`src/71b-flora.js`), and the rules that make it work.

## 0. One module, called by everyone

Put every plant behind ONE object — `FLORA` — and make every builder in the
project call it: the forest, the growth on buildings, orchards, yards, the
generic `VEG.tree` hook, the moss and vine helpers. A project that plants
foliage in six places grows six qualities of plant, and five of them stay
blobs forever because nobody remembers they exist. When the Hexahedron's
jungle was rebuilt with leaf cards, four other passes were still stamping
faceted icosahedra onto the same building and they were what you actually saw.
Grep for every call site before declaring the vegetation done:
`kput('leafy'`, `kput('moss'`, `kput('vine'`, `'frond'`, `VEG.tree`.

## 1. Cards, not blobs — and one rosette per card

(§1 and §3 are written for **painted** cards: a centred rosette, a strip that tiles. A **library** card, a photograph or a
generated cut-out, is usually one whole plant with a stem, or a sheet of several: it is held by its stem, not centred and not
repeated. §15 is the rule for those; read it before putting a library image on a clump, a frond or a ribbon.)

A leaf mass is **alpha-mapped crossed quads** carrying a painted leaf cluster
— three quads, six triangles — not a low-poly solid. A faceted lump reads as a
boulder however it is coloured, and it costs three times as much.

    clump = 3 quads at 120 deg around y, tilted ~0.92 rad, unit size, alphaTest ~0.34

**Paint ONE rosette, centred, with transparent corners.** A texture that
scatters clusters across the whole UV square fills it corner to corner, and
since alphaTest cuts a hard edge every card then reads as a green SQUARE --
three crossed squares per clump, which is exactly the blockiness cards were
brought in to cure. Ragged outline, solid middle.

The solid middle matters as much as the ragged outline. Aim for **55-65%
opaque coverage, measured rather than guessed**:

    canvas -> getImageData -> count texels with alpha > 200

A single ring of leaves radiating from a point comes out near 25%, and a crown
built from those is sky with specks in it -- the tree looks dead. Three whorls
at falling radius over a small irregular filled core gets there while keeping
the outline broken. Iterate on that ONE number before rendering anything: the
measurement takes a minute and a screenshot takes five.

Fill the RGB of every low-alpha texel with the species' mid colour before
upload, or mipmapping bleeds a dark fringe round every leaf at distance.
`alphaTest`, never `transparent`: it renders in the opaque pass with correct
depth, so tens of thousands of clumps need no sorting.

## 1b. Four species means four textures

Bark colour is nearly invisible past 50 m, and hue alone will not carry a
species either: four leaf palettes within 0.17 of a hue of each other measure
as different and look like one green. Give each species **its own leaf texture**
-- differing in leaf shape, size, count and palette -- its own material and its
own kit item, and pass the species down through the canopy call. Four extra
draw calls is nothing, and it is the single change that makes a forest stop
looking like one tree stamped a thousand times.

Pull the hues deliberately apart (blue-green / yellow-green / teal / olive) and
differ the SILHOUETTE too, or four leaf colours on one shape still read as one
tree: trunk thickness, crown width, bough count, bough elevation, and a bottle
trunk for the baobab.

And make the trunk eight-sided, not six. A six-sided bole is visibly a
hexagonal prism from anywhere near it, and trunks are the one instanced thing
people walk right up to.

## 2. Card size is a hard constraint, and it fights coverage

The texture carries a *cluster of leaves at some real-world size*. Scale the
card up and you are drawing a picture of a 40 m leaf: hypertree crowns built
from four giant cards read as flat sheets with hard black gaps between them.
**Cap the card at 14–16 m** for a 400 m tree, less for anything smaller.

But coverage is `n × card²`, so capping the card means raising the count:

    canopy(x,y,z,R,col,dens):
      card = clamp(R*0.45, 1.1, 16)
      n    = clamp(round(PI*R*R/(card*card) * 2.6 * dens), 3, 90)
      mass(x,y,z, card, n, col, spread = R*0.80)

The 2.6 is an overlap factor: cards face three ways, so each covers rather
less than `card²` of silhouette. Keep `mass()` (card size, count, spread) as
the low-level call and `canopy()` (crown radius) as the one builders use.

**`spread` must be a separate argument from card size.** Scatter a crown's
clumps by their own size and a 300 m hypertree carrying 20 m clumps on a 70 m
bough comes out as a bare umbrella frame with tufts at the ends.

This treatment is only affordable for the few trees big enough to need it. At
1500 forest trees a full canopy each is over a million triangles; give the
forest one crown-sized card per bough (3–4 per bough) and spend the budget on
the 20-odd emergents that set the scale.

## 3. Hanging things hang

Curtains, trailing strands, aerial roots and moss beards are all one primitive:
a **ribbon whose origin is at the top**, running down to y = −1, one quad per
segment, tapering, drifting a little in z so it is not a flat plank. Repeat the
leaf texture once per segment or a long curtain is one stretched leaf -- **but only a
painted strip that tiles**. A whole plant (a library vine, a beard, a fern) repeated once
a segment is four small copies end to end, upside down on a frond: it spans the ribbon
once, hung by its top (§15).

Instance it with `scale = [width, length, 1]` and a quaternion facing the
outward normal of whatever it roots on. A curtain is 2–4 ribbons side by side
plus a thinner strand hanging past them — that ragged bottom edge is most of
what makes it read as growth rather than as a banner.

## 4. Moss is a mat, and the mat has a facing

Moss is a flat irregular fan (7–9 triangles, lobed outline so a carpet of them
is not a scatter of discs), laid on the surface — or **rolled over to face the
ground** when it grows on a ceiling. Rotating π about x flips both the normal
and the winding, which is what you want; laying the sky-facing version under a
soffit leaves it lit from inside the concrete.

Moss that has crept over an edge is its own piece: a tongue lying on the deck,
folding at the arris, dribbling down the face below.

## 5. CHECK THE WINDING BY CROSS PRODUCT, NOT BY EYE

This one cost a whole session and it will cost you one too. A fan in the xz
plane walked by INCREASING angle gives

    u × v = (0, r0·r1·sin(a0 − a1), 0)   which is −y for a1 > a0

so with the triangle order `[0,1,2]` its front face points at the FLOOR while
the normal attribute you declared points at the sky. On a floor it is invisible
from above; rolled onto a ceiling it is invisible from below. Eighteen thousand
moss mats rendered nothing at all, and every symptom said "not enough moss" —
three rounds of raising the density and enlarging the mats changed nothing,
because none of them had ever drawn a pixel. Write the cross product down for
every new primitive. Double-sided materials hide the bug (the ribbons had it
too and got away with it), which is worse, not better: the shading is then lit
from behind.

**When geometry is missing rather than wrong, colour-tag it.** Give the suspect
kit item a flat magenta `MeshBasicMaterial`, render one frame, look. Two
minutes settles what an hour of reasoning about normals will not, and it
answers the question you actually have — *is this thing on screen at all* —
which no amount of counting instances can. Counters said the mats existed;
they did.

## 6. Wind: one uniform, three weights

Displace in the vertex shader from a per-instance phase (`instanceMatrix[3].xyz`
— the instance's own translation, so neighbours are out of step with no extra
attribute). The weight differs by what the plant is pinned to and is compiled
into the shader, so it needs its own material:

| material | weight | pinned at |
|---|---|---|
| crown clumps | `1.0` | nothing; the whole clump sways |
| curtains, strands, roots, vines | `(-position.y)` | the top |
| fern and palm fronds | `(position.x)` | the base, free at the tip |

Amplitude scales with the instance's own scale, and **which column of the
instance matrix you read matters**: a curtain is scaled thin in x and long in
y, so reading column 0 leaves a 20 m vine trembling like a 1 m one. Pass the
column as an argument (`length(instanceMatrix[1].xyz)` for hanging things).

Two traps around the shader hook, both silent:
- three's default `customProgramCacheKey()` is `onBeforeCompile.toString()`.
  Every hook generated by the same factory function has the SAME source and
  differs only by its closure, so without an explicit key they all share
  whichever program compiled first and every plant sways with one weight. Set
  `mat.customProgramCacheKey = () => 'wind_' + name`.
- `Material.clone()` carries neither `onBeforeCompile` NOR
  `customProgramCacheKey`. If a bake step clones materials per InstancedMesh
  (it should — see `threejs-pitfalls.md`), re-attach BOTH. Re-attaching only
  the hook undoes the cache key you just set, which is exactly how the bug
  above survives a correct-looking fix.

## 7. Growing on a structure

Three surface kinds, and they need different treatment and different code:

- **Ledges** (open to the sky): moss mats everywhere, understorey and trees
  biased to the outer band where light and rain reach.
- **Risers** (the vertical faces): clumps rooted IN the wall — offset outward
  by a fraction of their own size, not floating beside it — with growth
  trailing below. From anywhere but directly overhead the risers are most of
  what you see of a stepped mass, so growth that stops at the tread leaves the
  building reading as clean concrete with a green fringe.
- **Soffits** (ceilings): moss rolled over, aerial roots, beards, curtains off
  the arris, bracket fungus. Density follows the light — strong at the rim,
  almost nothing in the dark middle of a 300 m underside. That gradient is
  what makes an underside read as depth instead of as texture.

**A soffit is rarely a plane.** If cells, coffers or service boxes hang below
it, they are what you see from the ground, and they carry the growth; moss laid
on the plane behind them is invisible from every angle a person can stand in.
Record those boxes as they are built and dress them directly.

**Which faces are ledges and which are soffits is the caller's knowledge, not
the geometry's.** An area sampler that tests `|normal.y|` finds horizontal
faces and cannot tell a floor from a ceiling — these shells are double-sided
and their winding is not dependable. Pass the two lists in separately from the
builder that made them. And capture those lists AS THE GEOMETRY IS MADE:

    const TREADS=[], SOFFITS=[];
    const keep=(arr,g)=>{ SHELLS.push(g); arr.push(g); return g; };

Indexing a shared array arithmetically (`SHELLS[BASE + 2*k]`) is a bug waiting
for someone to add a third push inside the loop — and on the Hexahedron
someone had: the lower city emits 2, 4 or 6 geometries per band depending on
its damage flags, so the growth pass was dressing interior decks nobody can see
and skipping the top four bands of the real underside. Publish the counts
(`window._surfaces = {treads, soffits}`) so a headless probe can assert one of
each per band.

## 7b. The forest is placement, not plants

The single most useful diagnostic in this whole area: when foliage looks wrong,
**measure the forest before touching the plants**. Three numbers settle it —

    trunk heights, binned          (is anything reaching full height?)
    plants per hectare, by ring    (is there a floor at all?)
    species mix, by patch          (do the species come in stands?)

all readable from the instance lists in one headless eval. On the Hexahedron
the plant primitives had just been rebuilt to a good standard and the forest
still read as parkland, and the measurements said why in one pass: 3 260
trunks of which 2 278 were under 30 m and 15 over 120; understorey present in a
single ring at 7 plants per hectare and absent everywhere else. No amount of
leaf detail rescues a canopy of 13–42 m trees standing next to a kilometre-tall
building, and nobody notices four species when every tree is a shrub.

What the numbers should look like, in a hyperjungle:

- **Emergents are the forest**, not decoration: spaced by roughly their own
  crown diameter (140 m here), sixty rather than twenty-six over a 3 km disc.
  One every 350 m is parkland — you see through it to the horizon.
- **Canopy trees at 40–90 m**, emergents among them to 165. A tree whose height
  is a few percent of the nearest building reads as a bush beside it.
- **The floor is a jittered GRID with an fbm patch mask**, not a scatter: every
  cell of an 8–12 m lattice gets something, full density out to the band you
  can actually see from the ground, then falling to a few percent over the next
  kilometre. Girder plants ~7 600 items in its near field; the pass that looked
  "impoverished" next to it had 520 in a ring and nothing inside or beyond.
  Budget honestly: matching that density over a clearing three times the size
  is not affordable, so spend it on the first 200 m outside the wall, where
  people stand, and thin hard behind that with a cheaper plant mix.
- **Species come in STANDS.** A per-tree random draw from four species mixes
  them so evenly that the eye integrates them back into one colour — which is
  most of why "four species" keeps reading as one. Pick the dominant species
  from an fbm field a few hundred metres across and let a quarter of the trees
  be off-pattern.

## 7c. Two things that quietly read as litter

- **A flattened hemisphere lying on open ground** is a dropped white plate, not
  a bracket fungus. Brackets belong on boles and deadfall; the floor mix should
  not contain one.
- **A pale flower bigger than about 30 cm** lying in grass reads as paper.
  Drop the near-whites from the flower palette and keep the cards small.

Both were invisible as bugs until the floor was dense enough to show them, and
then they were most of what the floor showed.

## 8. Density: walk the perimeter, don't sample the area

Area-weighted sampling puts growth where there is the most triangle, which on a
stepped mass means the widest terrace takes nearly everything. A fixed sample
count per band is the mirror image: the 40 m ring at the tip gets as much as
the 440 m ring at the top. **Walk each band at a fixed spacing in metres and
scale the count by that band's own perimeter.** Same rule for trees, for
understorey, for moss and for the curtains along an edge.

Scattered discs also fail on a surface seen at a grazing angle — which, for
anything overhead, is every angle from the ground. Lay two or three overlapping
mats of different size per station so it reads as film rather than as spots.

## 9. LOD is a curve

Nearly all of a forest is far away, so a continuous grade is what buys a lush
near field inside the same budget:

    lod = clamp(1.18 - distance/2600, 0.22, 1)

and multiply canopy density, clump counts and optional dressing (hanging
things, flowers, bracket fungus) by it. Two discrete steps leave the near
field as thin as the far field, which is where the budget was actually going.

## 10. Give the growth its own budget line

On a building whose overgrowth is the biggest population in the scene, account
it as its own type rather than folding it into the structure's budget — set the
per-type accounting key around the pass and restore it after. Both numbers
become readable, and you can see immediately which of the two is the thing that
grew. Expect the flora to land in the same order of magnitude as the building
it grows on.

## Sizes that worked (metres)

| thing | size |
|---|---|
| leaf card, small tree | 1.5–4 |
| leaf card, forest tree | 4–9 |
| leaf card, hypertree | 14–16 (cap) |
| moss mat, terrace | 3–11 |
| moss mat, soffit | 6–24 (they overlap) |
| vine curtain | 10–56 long, 1.5–6 wide |
| aerial root / strand | 4–34 long, 0.5–2.6 wide |
| fern rosette | 0.7–4 |
| understorey plant | 1.5–8 |

## 11. Biome kits: the Rift (Sep 2026)

The third kit on the biome-core contract: an algal salt lake, an abyssal jungle of alien iridescent flora, a benched ridge with a cloud forest and a Mediterranean crest, an abyssal savannah; 34 species, 24M triangles on a 6.4 km map. The shape to copy, and what it cost.

**The contract.** The host gives the core `{THREE, scene, terrainH, mask, obstacles, ticks, seed, origin (a LOD spine, a list of points), center, fields, err, stat}`. `fields` is the whole climate: `wet, salt, upland, flow, mist`, each `(x,z)->0..1`, sampled once on an 18 m lattice before `init` and read back bilinearly. The biome computes its zone weights from those with smoothstep bands and never looks at the map. The build script greps every biome fragment for the host's kit names and fails if one appears.

**One species, one builder, one record.** A record is data: height band, bole radius, crown radius, bark kind, bark and leaf colours, the iridescence pair, habit numbers (`ribs`, `forks`, `boughs`, `tiers`, `fronds`), tags, and flags a variant may set (`flowers`, `dome`). The builder reads `SP[T.sp]` and nothing by index, so a highland form of a jungle tree is a new record and an alias (`B[23]=B[0]`), and saplings are the same builder through a `scale` option on the pass that shrinks `H`, `rb` and `crownR` and marks `T.young` (fewer lathe segments, no cauliflory, fins and flower heads scaled by `min(1, H/adultH)`).

**What the species were made of.** The frill tree (a ribbed lathe column, a fin card on every rib on every row, pointing out and up; 95-140 m), the bell palm (dichotomous tubes, an inverted bell of pleated fan cards leaning outward at each tip), the lobe tree (arching tubes, lobed-leaf clumps), the trumpet tree (one lathe: a slim ribbed stalk flaring into a wide funnel, the cup's floor closing it), the parasol and violet dome (boughs radiating level from one point, secondaries, broad-leaf clumps lifted toward the middle for the dome), the carrot frill (fins longest low and shrinking to a point, a head of pink urchin cards), the baobab (a bottle lathe with fluting), the monkey-puzzle and pagoda tree (tiers of beams ending in rope clumps), the dragon tree and fan tree (forking beams, dense strap heads or fan heads), the curl succulent (a 160-triangle helix as an instanced item), the pinecone succulent (tiers of fat pointed leaves, vertex-coloured paler to the tips), the zebra bromeliad (a rosette with uvs along the leaf and a chevron colour texture), the croton (broad veined leaves, the veins lit by the second colour). Everything else is the hyperjungle's kit: tufts, clumps, fronds, fans, ribbons, mats, bloom cards.

**Iridescence.** The foliage hook's `irid` option mixes a second per-instance colour (`aC2`) in by `dot(N, sun)` and grazing angle, shimmering slowly with the wind. The rule for this valley is green to purple, and the second colour of every pair is measured off the lake's hue so the whole kit re-keys from one number. Two traps: an item defined with `aC2` and put without one silently copies the base colour (the species goes flat, no error); and an item with no normal of its own uses world-up, which is grazing at every horizontal view, so fins and fans must carry a per-instance outward normal and the up-normal items (curls, rosettes, tufts) get their second colour pulled 30-60 % back toward the base.

**Budget arithmetic.** Triangles per item times instances, before the item goes in. The first build's 27.5M came from a 340-triangle helix three to six times per plant, 9 m brain domes at 320 triangles, and the 28-triangle capped beam under every tiered tree; open-ended six-sided beams, a 160-triangle helix, smaller and fewer domes and one pass of density trims brought it to 12M, and every species added since was costed first. Rosettes are 72 triangles and are everywhere; the boulder is an 80-triangle icosahedron; a ball vine is seven 40-triangle spheres on seven beams. The tree pass and the floor pass each get a budget line.

**Verification, measured.** SwiftShader renders a view of this scene in three to four minutes; a run is at most six views. The probe asserts every registered volume holds an instance (a merged-only species fails it: give it a bud), no NaN, per-pass and scene ceilings, and the error panel clean, which is where a missing bucket or a missing builder shows up. The baseline is saved by the run that passes. Known-issues records the measured number next to the agreed ceiling.

## 12. Biome kits: the SW and NW lowlands (Sep 2026)

Two terrestrial kits on the same core: the SW lowlands (mangrove shore, bayou, a strip of rainforest, a humid-subtropical oak plain, Mediterranean hills; 27 species, 11.2M triangles against a 12M ceiling) and the NW lowlands (Asian and Australian species, tall and thin, bamboo groves, a glow-willow; 23 species, 9.4M against 10M). Each map is 6 km across. The brief for the first was WIDTH and BARK COLOUR; for the second, VERTICALITY. What they cost:

**Crowns on the skeleton.** `crownOn(pts, n, size)` picks a branch point and puts the clump's centre within `.3*size` of it; `twigs()` sprouts short tips for more clumps to sit on; `leader()` runs a stem up through any crown top that has nothing under it. Before this, fig, cypress, mangrove, madrone and cork oak all hung their top clumps in the air. Flowers are the same rule: a tube from the branch end to a tip, the bloom at the tip.

**Limbs.** `limbPts(origin, dir, len, sag, rise)` gives a sinuous tube that sags with distance, can rise at its end, and RESTS where it meets the ground (clamp to `terrainH` + radius, then let it climb again: the Angel Oak's limb). `archPts(reach, peak, endH)` gives the avenue habit. The crown is clumps on short, nearly level secondaries along the limbs, so a crown is as wide as its limbs are long. Bare vertical secondaries read as poles; keep them short and flat.

**Two colours per bark for one draw call.** Each bark LOOK is one merged bucket with its own material. Its canvas carries relief in R, normalised by the canvas's own mean in the shader (keep the mean on the texture, as `t.biomeMean`, since r128 `Texture` has no `userData`), and a mask in G that mixes toward one uniform second colour (lichen, underbark, char). Fold the lighting rig's 2x into a gain uniform so palettes are written as the bark should look. Fifteen barks are fifteen draw calls. The cost: the second colour belongs to the BUCKET, so a species that needs its own lichen needs its own bucket.

**Tiling bark seams if the wobble comes from position.** A shape painted near the edge of a wrapping canvas is drawn nine times. If its jitter comes from its position or from a running RNG, the copies differ and the tile seams. Seed each shape's wobble from its size or its index.

**Stock per species, against a per-species triangle report.** The first SW build was ~25M and crashed the page. Manzanita, cane palm and pine were cheap per tree and ruinous in count. `trisBySpecies` in the build report is the tool. Use one `DENS` knob for the stand trees, the hero species exempt from it and costed separately (the sprawl oak alone is ~1.0M), and cell sizes per pass. The NW kit's first build was ~30M, from the bamboo: make groves rarer and clumped, not thinner everywhere.

**The floor asks about the bole, not the crown.** Trees keep apart by a share of their crown radius; if the floor uses the same test, nothing grows under an oak. Keep two queries: `blocked` (the bole, for floor plants) and `blockedGround` (spacing, for trees).

**Understorey under the crowns.** Walk every near and mid tree and scatter shade plants over the ground its crown covers, clear of the bole. Scale the count by crown AREA (up to ~48 under a near giant, ~8 under a mid one), with a mix chosen by zone and a share of saplings. About 14k plants; pay for them by thinning the open floor's far band, which nobody sees from the ground.

**Sub-biomes from an fbm patch, with hard edges.** The NW bamboo groves are `smooth(.61,.65, fbm)`, a narrow band, so a grove has an edge you can walk up to. Inside one, culms come in tight CLUMPS, banded by distance from the spine (dense near, sparse mid, none far), with one shared leaf mass starting about a third of the way up the culm. Scattered culms read as a field of poles. A grove gets its own far blob.

**Planted structures are host inputs.** `avenues:[{path, spacing, offset, species}]` and `groves:[{center, r, spacing, species, stripped}]` let the host plant an oak avenue along its road and a harvested cork grove on a slope. A treatment that only people would apply (stripped cork) appears only in the grove; wild trees stay intact.

**Bioluminescence without a night.** The glow-willow's lanterns are a 7x5 lathe in an unlit `MeshBasicMaterial`, hung on strands, each with a small, dim additive halo card. Large or bright halos turn into specks in fog at range, so start small.

**Curtains hide what they hang from.** Spanish moss at full strength hid the oak limbs, which were the reason for the avenue. Grey it, thin it, and keep willow veils as many fine strands (8 per texture), not planks.

**Roads go on the rendered mesh.** A road ribbon laid on `terrainH` vanished into a ground mesh of 16 m cells, which rides above the analytic height between vertices. Sample the mesh's own bilinear height (`meshH`), and scroll the road texture by length (`v += L/44`) so it does not stretch.

**Small species need a far form.** A 20-triangle icosahedron blob in the species' foliage colour, in the far bucket. Without one, the chaparral and palm stands end at a visible ring about 1.2 km out.


## 13. A flat-topped thorn tree (the Ring Sea isles, Oct 2026)

A low acacia read as "a few blobs on sticks" until three changes:
- **The stems splay** (55 to 65 degrees, not near vertical) and **fork near the top into near-level branches** that run
  out to the crown's rim; the twigs off them stay low too. The umbrella is made by the branches, not by the leaves.
- **The crown is plates, not balls**: two or three flat tiers, the top one widest and densest (24 to 32 sprays), each
  spray squashed (flatness 0.22), slightly domed toward the middle.
- **Pull each spray part of the way toward a branch tip** (40 %), or the branch ends poke out bare past the leaves.
- A per-tree share of dry-season sprays (a second palette, 5 to 40 % of sprays) breaks up a stand of identical greens.

## 14. Karst towers that read as Guilin (biomes/guilin, Oct 2026)
- **A tower is one tapering column, not tiers.** `butte` tiers stepping in along a dome read as a stack of drums (vertical
  walls, flat terraces). Make a KSTACKS `spire` with `taper:0, crown:1`, then rewrite its beds' `rx/rz/tp` to the
  profile you want (a sheer cliff for half the height, a superellipse dome above) and drift the upper beds' centres
  off the axis. The record stays a plain KSTACKS record, so `KSTACKS.mesh` draws it.
- **Vegetation on a sloped wall needs the wall's height.** `KSTACKS.at` only knows bed tops, so a point on a tapering
  wall reads as the bed below's top and a tree there is buried. Interpolate between the bed's foot outline and its top
  outline, and split by rise over run: gentle (under ~70 degrees) holds forest, steep is cliff (scrub points only).
- **Green from afar comes from three layers**: paint the gentle dome's rock soil-green by the same steepness, pack a
  shrub skin every ~3 m over it, and put scrub clumps of 3-5 m on cliff points in rows up each bed. Tiny clumps on bare
  grey rock read as black specks.
- **A zone grid over hundreds of bodies**: fill it body by body over the cells round each body, not cell by cell over a
  spatial query (9 s down to 1.5 s for ~900 bodies), and read bed outlines from per-bed tables instead of calling
  `KSTACKS.footR`'s noise each time. A blade narrower than a grid cell needs its cells marked for exact lookup.
- **`harvest.wood` is parsed** (`core/hamlet` `KHAMLET.WOOD_RULES`, checked by `core/hamlet/test-hamlet.js` across
  every kit): a use word with no rule (e.g. "brooms") fails the test. Put the odd word in brackets as a note.

## 15. Cards on their stems, and the checks that keep them there (Krator, Oct 2026)

The same three bugs came back in build after build of the Krator biome kits: **cut-outs drawn wrong** (a whole sheet of nine
plants on every card; a fragment of one plant; a fern drawn four times down a frond, upside down), **foliage floating** (crown
clumps hung beside the boughs, a top mass 10 m over the branches, flowers off the twig ends) and **branches without leaves or
leaves without branches** at mid range. Each time the fix was local and the next build repeated it. What stopped it:

**Know which kind of card you have.** A painted card (§1) is a centred rosette or a strip that tiles: centre it, repeat it. A
library card is a picture of a plant: it has a stem point and a long axis, and a sheet holds several such plants. The geometry
must hold it by that stem. Every card geometry says which end of its uv holds its plant (Krator's `geo.userData.card`: frond,
ribbon and hang from v 0; the tripod clump shows its image upside down), and every library slot says where its plant attaches
in the image (`base`) and which plant it is (`cell`, the plant's tight alpha box, never a third of the sheet copied from
another build). The core turns the uv to meet and spans a whole plant once. A crown's sprigs go on the clump as three cards,
each starting at the twig with its sprig's stem and running out along the sprig's own axis (`stems`), not as a tripod centred
on a point. Keep what an image is (one plant or a sheet, each plant's box, stem and base) with the image, not in each build.

**Hang every card from the skeleton, never from a crown centre.** Record the branch segments as the builder makes them and
put each clump, sprig, frond and flower at a recorded twig tip or branch point: §12's `crownOn` (the centre within 0.3 x the
card of a branch point), sprays pulled 40% toward the branch tip, a leader through any crown top with nothing under it.
Placing crowns by a centre plus a random offset is what floats them, and once a card is held by its stem it shows at once: on
the north-eastern canyons 1,496 of 1,585 flametip sprigs started more than a metre from any bark once their stems were fitted.

**Levels drop leaves before branches.** A lower detail level may drop leaf masses, never the boughs under them ("lit whole on
bare boughs"); the far tier swaps the whole tree for its impostor. A tree's bark, rods, leaves and flowers share one LOD key
(the tree's foot) and one box, so they switch at one distance, and leaves never reach further than their branches.

**Look at the item, not the alpha, then measure.** Draw each card on its geometry before looking at the world (Krator's
`tools/textures/card_probe.py`, an item sheet), and let the page measure attachment rather than a screenshot: Krator's
`BIO.attachAudit` takes every leaf and hanging card above the ground and finds the nearest bark, rod, rock or wall; a card
whose stem is more than a quarter of its size (a centred tripod: six tenths) plus half a metre from any structure floats. It
runs as a host check with negative controls in every verify, beside the card guard (the core refuses a sheet drawn whole, a
library plant on a frond with no base, a crown with no stems) and the one-key-per-tree check. Counting beats looking: the
canyons looked fine in a wide shot and a third of their cards were floating.

**Check winding by cross product, not by eye** (§5): a face culled backwards is invisible, and a garden hung under a dome
because its shell was wound inside out reads as foliage floating in the air.

**Opt into `check_cells --strict` and `leaf-stems`, and watch `BIO.kin`'s far mesh** (Nov 2026): on Crook and the northern
biomes, multi-cluster plant sheets mapped `0..1` onto `BIO.geo.clump` / `frond` floated detached sub-clusters in mid-air even
when the card's origin sat on a twig, and tree builders that offset `BIO.put(fol, ...)` away from `BIO.tube` endpoints left
crowns hovering. `python3 tools/check_cells.py <build> --strict` refuses whole-sheet or unanchored cells at build time, and
`"leaf-stems"` in `tools/checks_optin.json` (`tools/harness.py` `LEAF_STEMS_JS`) asserts zero floating leaf stems across every
station in headless Chromium. One sibling trap when borrowing species via `BIO.kin`: `BIO.bake()` merges distant trees into
vertex-coloured `biome:far` chunk meshes whose material has `!material.map`; if a build's verify asserts every lit mesh carries
a detail map, either bind a packed bark map onto `biome:far` post-bake or exempt `biome:far` explicitly.

Two more `BIO.kin` and underwater-kelp traps (Battered Isle, Nov 2026): `BIO.kitWrap` only wraps top-level methods on `api`, NOT nested `api.builders[key].grow`, so a custom kin bridge must wrap `grow` in `const pv = BIO.kit("<src>"); try { ... } finally { BIO.kit(pv); }` (and `core/tags` item `cls` is `"feature"`, never `"rock"`). And submarine canopy kelp (`BIO.geo.hang` at `seaLevel - 0.35 m` over a `-8 m` seabed) is still checked by `attachAudit` / `leaf-stems`: grow a `BIO.beam` kelp stipe from `bedY` up to `topY` inside `BIO.tree` so every frond holds its stipe.

**Coupled 3D bark + wind crowns, all ontological growth stages & settlement grass (`5ad`, Nov 2026):** Never emit trunkless cypress/conifer foliage cones (`nhighlands` Mesa plaza) or sparse single-stem "stick plants", and never root trees inside stream channels (`river_water_y`) or paved plazas (`road_mask_at`). Every ported biome species family must couple 3D `bark.gdshader` multi-limb trunks/boughs with wind-animated `foliage.gdshader` crowns across **all stages of plant growth** (seedling, sapling, juvenile, mature, ancient/emergent, snag & nurse-log deadfall), carry chunk-streaming scaffolding for cut open-world segments, and populate unpaved lawns, orchards, parks, courtyards and roadside verges *inside settlements* with wind-animated 3D grass swards (masked off roads, footprints, indoor floors and water).

**Upstream HTML -> Godot Flora, LOD & Hydrology Export Contracts (Dec 2026 42-Biome Sweep):**
1. **Atomic Multi-Part Flora & Welded Cauliflorous Pods**: Never scatter `pod` / `comb` instances on fixed cylinder radii around tapered trunks (`eastabyss/pod`, `rift/pod` float `0.5–2.5 m` in mid-air across primary and ecotone stations). Embed pod/comb bases `>= 6–10 cm` inside the host bole or near-horizontal limb centerline, and tag multi-part trees (`trunk`, `barkU`/`rod`, `plate`/`leaflet`, `pod`) under one species prefix so Godot overrides hide the entire assembly atomically across ecotone borders.
2. **Umbrella / Acacia Bough Termination & Mangrove Seabed Roots**: Terminate straight `barkU` bough cylinders *inside* multi-card leaf rosettes (never protruding past flat leaf plates), pinch `card.reed` strips to `w = 0` at culm tips instead of mapping full-bleed `v = 0` textures onto rectangles, include explicit `cell` UV rects on `3×3` (`plants == 9`) foliage atlases, and extend mangrove/várzea prop-roots down to `terrainH(x, z) - 0.95 m` below water level.
3. **Far Landform Risers & Cliff-Brink Water Clipping**: Far-ring mesa/yardang LOD builders (`catch/white-dragon`) must extrude vertical skirt risers down to `terrainH - 2 m` (never horizontal caprock pancakes floating in mid-air), clip `WATER.flow` ribbons flush at cataract cliff brows (`drop > 6 m`), and strip debug/placeholder primitives (`twins/erebus` torus+ball, `godthrone/blood` pink tubes) before export.
