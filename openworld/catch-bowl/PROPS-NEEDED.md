# Props, furniture, beasts and animations owed to Esper, Solta and the Bowl's bands (2026-11-30)

For the prop and character sessions. Three Godot builds on branch `claude/esper-godot`:
- **Esper**, the walled caravan town (`settlements/esper/PLAN.md`);
- **Solta**, the salt works (`settlements/solta/PLAN.md`);
- **the Dasri bands** on the move across the Catch-Bowl region (`openworld/catch-bowl/PLAN-BANDS.md`).

Everything below is either drawn today with a stand-in, or not drawn at all. Each row says which.

The pieces go in through the usual routes:
- furniture and work props: `kits/catalog`, then `catalog-props.glb` (Waves A-D);
- tent and camp pieces: `kits/desert-nomads`, or `kits/tents`;
- beasts: rigged `.glb` like `fauna_rigged.glb`;
- clips: `core/charactermodels/data/clips.json` and `activities.json`.

## 1. Camp and caravan (the bands): the most wanted

Today the strike is drawn by:
- running the kit tent's build order backwards;
- laying a plain cylinder (the folded cloth) and a stack of thin boxes (the poles) beside the tent;
- standing static `camel-pack` meshes in front of it.

### Struck-tent pieces

| # | Piece | Kit | Notes | Today |
|---|---|---|---|---|
| 1 | **Folded goat-hair tent cloth (bayt roof), rolled for a camel** | desert-nomads | Black-brown striped *sāḥa* strips folded and rolled. Three sizes: bayt small, bayt great, sheikh's (in two or three rolls). Rests at `min_y = 0`. | primitive cylinder, flat dark colour |
| 2 | **Tent pole bundle, lashed** | desert-nomads | 7-12 poles, 2-3.5 m, rope-lashed at two points, with a pegs bag tied on | box staves, flat colour |
| 3 | **Woven tent wall (*ruag*) folded** and **guy-rope coils** | desert-nomads | Small; laid on the rolls | none |

### Household goods (packed and loaded)

| # | Piece | Kit | Notes | Today |
|---|---|---|---|---|
| 4 | **Saddlebags (*khurj*) pair, full** | desert-nomads or catalog | Hung over a pack saddle; sadu-woven | inside the `camel-pack` mesh only |
| 5 | **Water skins (*qirba*)**: full, and empty and flat | catalog | Also needed by Esper and Solta | none |
| 6 | **Household load set**, each piece packed for travel | catalog | Rug roll, rolled loom with beams, quern stones tied, cooking pots nested in a net, wooden chest, grain sacks | none |
| 7 | **Hearth stones ring with ash**, left behind at a struck camp | desert-nomads | | none (struck camps show nothing) |
| 8 | **Thorn brush bundles**, the zariba being cut and piled | desert-nomads | | zariba appears or vanishes whole |

### Beasts (rigged)

| # | Piece | Kit | Notes | Today |
|---|---|---|---|---|
| 9 | **Pack camel in three load states**: an empty pack saddle (*hawiya*), half loaded, fully loaded | desert-nomads | Today one `camel-pack` variant stands for every state | `camel-pack` v0/v1 |
| 10 | **Camel, rigged**. Clips: `walk`, `idle`, **`couch`** (kneel down), **`rise`**, couched idle, graze, and a `lead`-rope socket on the head | fauna | Every camel in all three builds is a static mesh, sliding along. Esper's raiders "couch" their camels with no pose for it. | static |
| 11 | **Goat and sheep, rigged**. Clips: `walk`, `graze`, `idle`. Plus a **herding dog**. | fauna | The herd is drawn at one head in five, as static meshes | static |
| 12 | **Donkey with water panniers** (and rigged) | desert-nomads or fauna | Water fetching from the source; each band's census has 2-4 | none |

### Living off the land (stage B3, added 2026-11-30)

The water rounds, the fuel gathering and the grazed pasture now run. The donkeys are the rigged `donkey` of
`fauna_rigged.glb` (walk and graze clips), so #12 is down to the panniers.

| # | Piece | Kit | Notes | Today |
|---|---|---|---|---|
| 35 | **Water panniers for the donkey**: two goatskin *qirba* slung either side on a wooden frame, full and empty | fauna tack (`Slot_Tack_*`) or catalog | Fits the rigged donkey's back. Goes with #5. | the donkeys walk bare |
| 36 | **Well head**: a dry-stone ring, a hide or wooden cover, forked posts with a cross pole, a leather bucket on a rope, a stone or hide trough | catalog or desert-nomads | One at every camp's water point | native boxes and cylinders, flat colours |
| 37 | **Dung basket and brush bundle**, carried on the back or head, and **a fuel heap** by the hearth | catalog | The children's loads | they walk empty-handed with `walk_carry` |
| 38 | **Clip: draw water** (haul a rope hand over hand, pour into a skin) | clips | At the well | `ual_water` |

## 2. People's animations (all three builds)

The crowd plays `idle`, `walk`, `walk_carry`, `sit` and `walk_lead`. The catalog already has:
- `pick_up`, `pick_up_side`, `ual_carry`;
- `dig`, `hammer_anvil`;
- `walk_bucket`, `ual_water`;
- `milk`, `push`, `pull_handcart`, `sweep`, `kneel`;
- `sit_crosslegged`, on the ground (wired: the bands' households; not `sit_floor`, which sits at a stool's height, hips 0.61 m up).

Those exist but aren't wired to the bands and Solta yet. That wiring is my side, not a gap. These clips **don't exist**:

| # | Clip | For | Today |
|---|---|---|---|
| 13 | **Camel riding seated astride** (legs either side of the hump saddle, hands on the halter), plus mount and dismount | Bands' riders, Esper's raiders and lancers | the chair `sit` clip, held at saddle height |
| 14 | **Lead a camel by the halter** (the arm back, a rope socket) | File leaders | `walk` with no rope |
| 15 | **Lift and lash a load onto a couched camel** (two people, lifting from both sides) | Strike and pitch | walking to and fro |
| 16 | **Raise or lower a tent pole**; **fold the tent cloth** (two people walking the cloth in); **drive a tent peg** with a mallet | Strike and pitch | none |
| 17 | **Herd with a stick or goad** (`HERD`'s activities row already records this gap) | Herders | `walk` |
| 18 | **Rake salt**: push and pull a long-handled wooden rake. Also **scrape and shovel salt into a basket**. | Solta's rakers, 150 in season | none |
| 19 | **Carry a basket on the head or shoulder** (salt, dates, water jar) | Solta, Esper | `walk_carry` (box hold) |
| 20 | **Swing a pick at a rock face**; **split with wedge and maul** (`QUARRY`'s row records this gap) | Solta's quarry | `dig` (not wired) |
| 21 | **Tend a kiln**: feed brush, rake ash | Solta's gypsum kilns | none |
| 22 | **Sit cross-legged on a rug** (the hearth, the majlis) | Camps, Esper's diwan | it exists: `sit_crosslegged`, hips 0.18 m up; the bands' households sit in it in the tents' shade |

## 3. Solta's works (salt and gypsum)

| # | Piece | Kit | Notes | Today |
|---|---|---|---|---|
| 23 | **Salt rake (long wooden, toothless pusher)** and **wooden salt shovel** | catalog | Props for #18 | none |
| 24 | **Salt basket** (palm-leaf, carried) and **salt sack** (filled, tied) | catalog | | none |
| 25 | **Baled salt in palm matting**, for the camel trade, stackable | catalog | At the loading yard | procedural boxes, adobe texture |
| 26 | **Salt rick cover**: a matting or thatch cap for a raked salt heap | catalog | | bare white cones |
| 27 | **Sluice gate for a pond bund**: wooden board in slots, with a lift handle | catalog or native | Between the concentrators and the crystallisers | none |
| 28 | **Cut halite blocks** (rough and squared), and **a sledge** for dragging them | catalog | The quarry and the warehouse | none |
| 29 | **Balance-beam scale** with weights (the Train weighs the salt out) | catalog | Loading yard | none |
| 30 | **Gypsum**: kiln fuel stacks (brush), plaster sacks, a crushing stone | catalog | Next to `ds_vil_potter_kiln`, which stands in as the gypsum kiln | none |
| 31 | **Salt-cart or donkey panniers for salt** | catalog or fauna | Hauling from the ricks to the sheds | none |

## 4. Esper's open items

| # | Piece | Notes | Today |
|---|---|---|---|
| 32 | **Iziz Vernacular kit: remove the baked box people** (`vnFolk`, family `fig`) | Esper strips 40 surfaces at load; every other build that loads the kit still shows them | stripped in `es_town.gd` |
| 33 | **Furniture for the remaining house types** (`ds_vil_house_poor`/`mid`/`elder`, `vern_house_poor_c`/`mid_a`/`mid_b`): a layout table each | Mostly my side, from existing catalog pieces. Missing pieces: a Dasri floor bed roll, a sleeping mat stack and a water-jar stand. | unfurnished |
| 34 | **Bunk (`generic_trade_bunk`) in a Dasri dress** | The khan and serai bunks are generic | generic |

## 5. Textures (not props, for the texture list)

- **Black goat-hair tent cloth**, striped. The rolls in #1 want it.
- **Palm-leaf matting** (#24-26).

Both are in the library now (2026-12-07 check): `cloth.goathair.saha` (the striped *sāḥa* strips) and `weave.matting.palm`; nothing is owed
to `core/materials/PROMPTS-NEEDED.md` for them. The web Catch's oasis station packs both (`biomes/catch/caravan/materials.json`).

**On the web (2026-12-07).** `biomes/catch --station oasis` draws a first web cut of several of these for Stair's campground
(`stations/oasis/45d-host-caravan-plan.js`, `80c-host-caravan.js`): full water skins and a skin stand (#5), grain and fodder
sacks and bales as whole containers by their kilograms (#6), pack saddles at the picket lines (#9's empty *hawiya*), the cook's
tripod, a fodder heap, and a watering line (troughs and a shaduf, near #36). They are page geometry, not catalog pieces: the
Godot builds still need the rows above.

## 6. Mantis and Resinmonger Estates (`settlements/mantis/PLAN.md`, added 2026-11-30)

A fourth Godot build on this branch: the Bowl's second city (three kits by quarter) and its incense village.

| # | Piece | Kit | Notes | Today |
|---|---|---|---|---|
| 38 | **Izani merchant tower with a wind-catcher** (`vern_merchant_tower`) | iziz-vernacular | The houses' towers on Mantis's high ground: 22-28 m, timber and plaster over orange ashlar, a four-sided *badgir* at the head, a counting room under it, copper where they can afford it. About 12 x 12 m | **Done 2026-12-10**: Mantis's three Izani towers are `vern_merchant_tower` (Yuni's `rich_tower_house` stays in Yuni's quarter) |
| 39 | **Domed shrine** (`vern_shrine`, a town's) | iziz-vernacular | The shrine at the merchant quarter's crown: a drum and dome sized for an upward sightline (tambour 4.5-5 m), an incense court before it. `core/hamlet`'s Iziz row also wants a village shrine (`vern_shrine`, 9 x 12 m, pending there) | **Done 2026-12-10**: Mantis's crown shrine is `vern_shrine`; the village shrine is `vern_shrine_small` |
| 40 | **Myrrh tree** (Commiphora), a flora species | the region's flora (`catch_bowl_flora.gd`) | 2-4 m, thorny, peeling papery bark, sparse small leaves; a tapped variant with resin beads | `desert_ironwood` stands in (3,100 tapped trees) |
| 41 | **Tapped frankincense tree**: bark scored in bands, hardened tears on the cuts | the region's flora | A variant of `frankincense` for the groves' tapped parcels; the resting parcels keep the plain tree | the plain `frankincense` tree |
| 42 | **Resin trays and sorting baskets**: tears graded in four heaps on palm mats | catalog | For the sorting floors (`ds_vil_shade_loggia`) and the resin stores; sacks sewn for a camel | none |
| 43 | **Tapper's kit**: the scoring knife (*mingaf*), a scraping blade, a collecting basket on a strap | catalog | Carried by the tappers on their rounds; a hand prop each | none |
| 44 | **Lake boat**, plank-built, 6-9 m, with a furled lateen and nets | port or catalog | Mantis's strand: 14 hauled out on the shore | a native hull (a tapered box section with thwarts), flat timber colour |
| 45 | **Fish-drying frame** with split fish, and a **shrimp-drying mat** | catalog | The strand and the lake margin's sheds | native poles and rails, no fish |
| 46 | **Date-harvest pieces**: climbing belt, bunch baskets, a drying floor's mats | catalog | The walled gardens in the monsoon window | none |
| 47 | **Izani factor's house** (`vern_factor_house`) | iziz-vernacular | The Resinmongers' factor's seat at Resinmonger Estates, and any Izani house's estate: a dwelling over a ground-floor counting room with a barred strong-room, a covered weighing porch on the yard side, an outside stair; about 20 x 16 m, two storeys; orange ashlar base, timber and plaster above | `vern_customs_house` stands in |
| 48 | **Weigh beam (steelyard) on a tripod**, with pans, a set of stone and bronze weights, resin sacks sewn for a camel, grading trays | catalog | The factor's weigh yard; also Mantis's resin khan and the merchant quarter's stores | native poles, beam and two flat pans, no weights or sacks |

## Priority

1. #1, #2, #9, #10, #13, #14, #15 (the strike, load and march the owner asked for);
2. #18, #19, #23, #24 (Solta's rakers);
3. #11, #16, #17, #35, #36, #37;
4. the rest.
