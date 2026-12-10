# Dalab revamp: a scope (proposal, 2026-12-05)

**The owner's decisions (2026-12-05, through the coordinator).** (a) **One engine:** the record engine is `core/modhouse` (`KMODHOUSE.create(spec)`, its README), lifted from Xanadu's `extra/88p` before any second kit starts. Dalab's modular-house record is a spec on it: the kit writes its parts, menus, frame, style, slots, rules and interior, and takes `house`, `validate`, `edit`, `signature` and the fit hook from the engine. Where this plan says otherwise (an engine split inside `kits/xanadu/extra`, `XMOD_ENGINE`, `core/facade`, a lift later, or copying the API rather than the code), read `core/modhouse`. (b) **Mix:** modular houses fill ordinary streets; the kit's fixed houses stay as landmarks and variety. The canon questions stay open: the owner answers them for this kit when it starts.

The owner (2026-12-05): the Dalab look too primitive for a power that holds a huge area and runs complex logistics ("not a
full continent, but it does span a huge area with a lot of complex logistics"); they should read as **uniquely advanced and
strangely backward at the same time**. The revamp also gives Dalab **modular houses** at poor, middle and rich, the treatment
the Xanadu kit just got (`kits/xanadu/PLAN-MODULAR-HOUSES.md`).

Docs only. Nothing here is built. Everything not cited to the lore, a ruling or a file is ***proposed***. Section 9 holds
the questions the lore leaves open; most of the visual rules depend on questions 1-4.

## 1. The lore: what is advanced, what is backward

**Advanced** (all of it biological, none of it mechanical):

| What | Where |
|---|---|
| The God, the lab's AI, still answers; its counsel keeps biomedical knowledge alive | `LORE.md:168`, `:220` |
| Nearly everyone carries the photosynthesis mod: green, famine resistant | `LORE.md:221`, `:1447` |
| Genepriests sell night vision, pressure adaptation, extra limbs in the Halls of Reformation; Dalab's healers are prized across Krator | `LORE.md:47`, `:222` |
| Engineered Giants to 3.8 m, some four-armed, bred from stolen bloodlines; the Giant tribes of the south-west came from here | `LORE.md:223`, `:770`, `:1122-1124`, `:1450` |
| Skinchangers: raiders who came among the Talovolci disguised | `LORE.md:1122` |
| Cold and altitude mods, learned from the Tungangs' genes, make Dalab the only real power on the rift rim | `LORE.md:246` |
| Holds Ancient arcologies as outposts and trading posts (Blade, Span, Ledge), with Ancient road tunnels | `LORE.md:236-246` |
| A literate priesthood in the high tongue (our English), Latin letters; the God's fixed-width letters are holy | `LORE.md:295` |
| Scale: 320,000 people over about 253,000 km², 43 towns and 476 hamlets, a two-tier biogel chain (crop vats and salvaged Ancient gel), the Great Caravan over the Rift's rim | `core/region/DALAB-SCOPE.md` sections 0-4; `core/region/CONTINENTAL-SCOPE.md` rulings 3, 8, 36, 40 |
| Bio mods as stat equipment, fitted only by a flesh-shaper (medicine 40); one is planned at Thalaba's Dalab mission; mods bought for great sums or Dagod's Tokens (owner, 2026-12-05) | `core/simulation/params/README.md:125-140`, `godot/krator/kmods.gd:9` |

**Backward:**

| What | Where |
|---|---|
| They do not remember that they descend from the lab's staff, patients and test subjects | `LORE.md:218` |
| They worship the Ancient remains unknowingly | `LORE.md:183` |
| The God grows more erratic; no one knows how to clear its context window; the formula is lost; prayers are old prompts | `LORE.md:168`, `:220`, `:295` |
| The priests' power rests on a language the God alone answers; the low tongue's prayers go unanswered | `LORE.md:295`; `lore/tongues-of-krator.html:2026` |
| Light is the priests' to give: cold teal for priest, noble, civic; fire for everyone else; no power works | `LORE.md:192`; `DESIGN.md` "The God's light"; `src/77-dalab-trades.js` (stokers `na`) |
| They build in rammed earth, thatch and scrap, round plans; mounds of earth imitate the Ancient domes | `LORE.md:225-231` |
| Not seafaring; their Izani roads overgrow and decay | `LORE.md:1507`, `:178` |
| They take peoples "by hook or by crook" for their genes, and are not liked for it | `LORE.md:224`, `:1122-1125` |
| Their hold on the rim is tenuous, on an uneasy bargain with the Tungangs | `LORE.md:246` |

**The reading.** Dalab is a culture of the *second half* of a laboratory: it inherited the protocols, the reagents and an
oracle, but not the engineering. It can rewrite a body and cannot build a straight wall in anything but earth; it can graft a
second pair of arms and cannot keep a road. Its advancement is **living matter, bodies and organisation** (a 320,000-person
realm fed by chinampas and moved by Giants and lizards); its backwardness is **construction, machines, energy and
understanding**. Its monuments are copies of things it does not understand, made bigger to make up for it.

## 2. What exists now

**The build.** `settlements/dalab` (README.md, DESIGN.md, INDEX.md): the set sheet `dist/dalab-set.html` and the old flat
city `dist/dalab.html` (`targets/city`, pre-5.1; `PLAN.md` replaces it with a `core/city` port, steps D0-D6, not started).
It draws through **the Iziz Vernacular's helpers** (`69b-vern-mat.js`, `69c-vern-helpers.js`, `VERN.def` wrapped as `dDef`)
over the Ancients kit's core fragments (`10`-`69`), with Dalab's own materials and helpers (`69d-dalab-mat.js`: `DPAL`,
`69e-dalab-helpers.js`: `dnRoundHouse`, `dnMound`, `dnGiant`, `dnGodPost`, murals, steles). Vendored copies
(`build.py` `VENDORED*`, `VENDOR.json`): Ancients core (`kits/ancients/src`), Vernacular `69b`/`69c`
(`kits/iziz-vernacular/src`), Iziz host bits and the port pieces `75-port-embassy.js`, `76-port-chapterhouse.js`, the sky
(`core/atmos/placeholder`), and the Highlands kit's `70`-`74` (for the Republican embassy). `KNOWN_ISSUES.md` (2026-11-10):
drift against the Vernacular, Iziz and Highlands, `70-hl-tex.js` deliberately forked, the `vpArchGeo` door bar, and the city's
`swlowlands/glossy` instance cap. **Not vendored:** the Vernacular's hollow bodies (`69e-vern-hollow.js`), so no Dalab
building is hollow; Thalaba's interiors skip the Dalab round houses for that reason
(`settlements/thalaba/src/89t2-tb-interiors.js:38-39`).

**Who reads Dalab's `src/` in place:** `settlements/span`, `ledge`, `shelf`, `nulab` (build.py), `blakhed`, `nulab`,
`thalaba` (`kit.json` externals). Every change below reaches them (`python3 tools/reach.py`).

**The buildings (47 defs), by caste and role:**

| Caste (wealth tag) | Dwellings | Trade, works, town | Civic, sacred |
|---|---|---|---|
| peasant | `dalab_hut_a` earth drum, `hut_b` scrap hut, `hut_c` post house, `compound`, `rowhouse`, `tenement` | `earthyard`, `well`, `orchard`, `windmill`, `ranch` (lizards, monster pen) | `watchtower` |
| middle (traders) | (none of its own: traders live in shop rows) | `tavern`, `inn`, `market_small/large`, `shops`, `granaries`, `warehouse`, `smithy`, `workshop`, `potter`, `weaver`, `dyer` | |
| noble | `noble_a` stone hall, `noble_b` great roundhouse, `noble_c` earth-walled manor | | |
| civic | | | `barracks`, `halls` (Halls of Reformation, r 68), `healers`, `bathhouse`, `scribes`, 4 embassies, `chapterhouse`, `gate`, `banners`, `post` |
| priest | | | `temple`, `priest_house`, `priest_compound`, `shrine`, `mound`, `palace_mound`, `high_mound` |

Opt-in (`opt/75-dalab-lake-works.js`, for Nulab): 16 `nl_*` pieces, among them `nl_halls` (a daughter Halls), `nl_vats`
(six glowing breeding vats), `nl_genebeds`, `nl_tithebarn`. The Ancient lab itself is `kits/ancients/src/64-dalab.js`
(always ruined, never shown intact). Owed by the rulings and not drawn: `dalab_biogel_vat`, `dalab_cryo_sanctum`,
`dalab_crucible_works`, `dalab_funerary_court` and 12 census trades (`KIT-RIDE-ALONG-BUILDINGS.md` 3.1; `PLAN.md` 2.4).

**Interiors.** `kits/interiors/sets/dalab.js`: 37 items, one per def key, rooms as circles (`drumRoom`) or rect bodies;
custom kind `dalab_prompt`. **Catalog culture** `kits/catalog/krator-master-furniture-dalab.js`: 29 pieces (poor 7, common 14,
court 11), among them the Reformation couch, the cabinet bank (the God's seat), the prompt lectern, the Giant arm rack. No
Giant-scale furniture beyond the rack.

**Textures.** `materials.json`: 44 families on library sets: rammed earth (`earth.rammed`), banco, turf, thatch, shingle,
`stone.cut` tinted andesite, the Dalab patterns (`patterns/dalab/`: 8 murals, reliefs, checker, god panels, mosaic,
banner, `god-eye-tiwanaku`, `cahokia-copper-repousse`), Ancient white metal and concrete for the lab and salvage.

**The Giants and the buildings now.** Giants are `mpfb_giant` (`core/charactermodels/tools/giant.py`: scale 2.0, 3.4-4.1 m;
four arms are `mod_arms_flesh` in `tools/mods.py`; NPC mix in `data/peoples.json`: 70 % two-armed patrols, 30 % four-armed
temple guards). In the kit they are props (`dnGiant`, 69e:184) at gates and towers. Only the barracks has a "door tall enough
for a giant" (`72-dalab-civic.js:11`) and a giant-scale hut; doors elsewhere are 1.9 m (`69e` round house). `PLAN.md` asks
`minDoorH` 4.2 m (4.5 m for four-armed guards) on Giant routes. No Giant lives anywhere in the kit.

**Dalab-camp** (`settlements/dalab-camp/PLAN.md`, proposal): a tent ring in `kits/tents` with a new Dalab dress, a seed store
in `dnGranary` form, a God's post. **Thalaba's mission** (`settlements/thalaba/PLAN.md` 3): the genepriests' house (drawn as
`dalab_healers`), seed stores, lodgings.

## 3. The visual language

**The rule in one line: what is grown is refined, what is built is crude, and what is copied is huge.** Three registers, each
with its own forms, materials and light, never blended within one element:

| Register | What | Forms | Materials | Light |
|---|---|---|---|---|
| **The Relic** | the lab, its salvaged panels, the God's seat | smooth, white, exact, orthogonal or true domes; never repaired well | Ancient white panel, concrete, glass (library sets as now) | the God's cold teal-white |
| **The Grown** | vats, gene gardens, clinics, living fences and arbours, the bodies (Giants, mods) | swelling, ribbed, lobed, symmetrical by growth not by rule; glossy and wet-looking | glazed stoneware, biogel, living wood, chitin, gourd, cultured hide | the vats' own glow (Q2), the God's teal in priest-held rooms |
| **The Built** | everything people make by hand: houses, mounds, walls, roads, the copies | round, battered, heavy, hand-patted; megaliths rough-fitted; copies of Relic shapes in earth, oversized and slightly wrong | rammed earth, banco, thatch, turf, andesite, timber, scrap | fire |

**What gets grander** (the "advanced" half the owner wants seen):
1. **Scale of the sacred landscape.** The mounds become a planned earthwork system on a surveyed axis to the lab: causeways,
   plazas, borrow ponds turned to vat cisterns. The High Mound grows from 20 m to about 30-35 m (Monks Mound at Cahokia is
   about 30 m on a 290 x 236 m base); neighbourhood mounds about 15 m. Cahokian monumentality is in canon (`LORE.md:231`); the
   revamp makes it continental in extent, not taller towers.
2. **The Giant order.** Megalithic stone becomes **polygonal cyclopean masonry** (Sacsayhuamán, Ollantaytambo as references):
   blocks of 5-40 t, fitted by Giants. It explains how an earth culture raises megaliths: its cranes are four-armed people.
   Civic and noble stone is laid this way; nobody else may build in it.
3. **Two orders on every civic building.** A Giant door (4.2-4.5 m, see scale below) beside a human door (2.1 m); a Giant
   stair (risers 0.32 m, treads 0.62 m) beside a human flight. Seen from far off, the doubled openings read at once as
   "a people who made other people".
4. **The grown works.** The vat halls, the cryo sanctum, gene gardens and clinics are the cleanest, most finished buildings in
   Dalab after the lab: glazed, symmetrical, ribbed, wet-bright. They are inside earth or stone shells but their **interiors
   and their vats are fine**: the crude shell and the refined organ (references: a Shaker herb house; a Victorian
   glass-and-iron fernery; tiled apothecaries; Meghalaya's living root bridges for grown structure).
5. **Logistics made visible.** Granary rows, tithe barns, caravan yards, road stations, causeways with relay posts, lizard
   stables, signal posts with mirrors (the `dalab_post` mirror exists). Orderly, repeated, numbered: a realm that counts.
6. **Ornament: Amerindian Art Deco gets the Relic's letters.** Friezes of the God's fixed-width letters (`LORE.md:295`),
   copied as holy text without meaning (room codes, hazard words, unit numbers), in turquoise inlay on cream; the eye in the
   sun (`LORE.md:1524`) as the one device. The red holy band stays priest-only (`DESIGN.md`).

**What stays crude** (the "backward" half, on purpose):
1. **Peasant and trader housing**: round earth drums, thatch cones, scrap patches, post frames. No change of material; better
   variety (section 5), not more finish.
2. **No machines, no power.** No engines, pipes that carry power, wheels larger than a cart's, or electric fittings outside the
   God's light. Lifting, pumping and milling is by Giants, lizards, windmills and treadwheels.
3. **The copies stay wrong.** Salvaged Ancient panels on the Halls' domes are mounted out of order, upside-down letters, mixed
   colours; earth domes have the lab dome's ribs as painted lines; Relic-shaped doors are cut into earth and lintelled with
   timber. Repair is ritual, not technical.
4. **Roads and bridges outside the core** are earth and timber; the Izani way is left to decay (`LORE.md:178`).
5. **Furniture and tools** stay the catalog's poor and common tiers for everyone below noble.

**Scale for the Giants** (from `giant.py`, 3.4-4.1 m, shoulder about 3.0 m; four-armed span about 1.6 m):

| Element | Human | Giant | Note |
|---|---|---|---|
| Door clear height | 2.0-2.2 m | 4.2 m (two-armed), 4.5 m (four-armed, carrying a staff) | `PLAN.md` minDoorH |
| Door width | 0.9-1.0 m | 1.8 m (two-armed), 2.2 m (four-armed) | |
| Ceiling | 2.5-2.7 m | 5.5-6.0 m | Giant rooms; a mezzanine for humans can sit inside |
| Stair | 0.18 / 0.28 m | 0.32 / 0.62 m, 1.8 m wide | separate flights, never a shared one |
| Bench, bed | 0.45 m, 2.0 m | 0.9 m, 4.2 m | Giant furniture is a catalog gap |

**Materials.** Keep `DPAL` and the tiered palette (`LORE.md:207`: wealth is legible in material). Add: glazed stoneware
(teal and cream, for vats and clinics), biogel (amber-green, translucent), living wood (pleached fig, madrone), cultured hide
(stretched over frames for shade and partitions), polygonal andesite. Moebius's flat calm colour (`LORE.md:197-204`):
cream, terracotta, turquoise fields with one gold or red accent; the grown parts wet-bright, the earth matte.

**Light.** Unchanged in law: the God's teal-white for priest, noble and civic; fire for everyone else (`DESIGN.md`; `PLAN.md`
2.2). Proposed: the biogel vats glow faintly green-amber by themselves (`nl_vats` already draws six "glowing" vats), a third
light that is neither the God's nor fire: the only cold light a commoner ever works beside (question 2).

**Photosynthesis as a design driver** (proposed). People who feed partly on sunlight build for the sun: every house has a
**sun bench** or sun yard on its sunny side; middle houses a sun terrace on the roof; the rich stepped sun loggias. Roofs over
work yards are slatted, not solid. It is the one comfort the poor have that the rich have more of (question 12).

## 4. The revamp's buildings

| Group | Piece | New or rework | What |
|---|---|---|---|
| Relic | `dalab_lab` precinct (from `64-dalab.js`) | rework (ornament only) | the God's seat as a sunken chamber of cabinet banks (`LORE.md:220`), priests' scaffolds and wrongly-mounted panels added round the Relic, which is not touched |
| Sacred | `dalab_high_mound`, `dalab_mound`, `dalab_palace_mound` | rework | larger profiles (section 3), Giant stair beside the human one, causeway and borrow-pond plaza, letter friezes |
| Sacred | `dalab_temple`, `priest_house`, `priest_compound`, `shrine` | rework | cyclopean base courses, two orders of doors at the temple |
| Grown works | `dalab_biogel_vat` | new | crop-vat hall (rammed-earth shell, six to eight glazed tuns, copper hoods, catwalk, spent-mash troughs) (`KIT-RIDE-ALONG-BUILDINGS.md` 3.1) |
| Grown works | `dalab_cryo_sanctum` | new | cyclopean rotunda round Ancient cryo-vats, `ancient-biogel`; the four-armed elevation (ruling 36) |
| Grown works | `dalab_gene_garden` | new (promote `nl_genebeds`) | walled trial beds, shade of cultured hide, cisterns, a specimen house |
| Grown works | `dalab_seed_bank` | new | the seed and specimen house (Thalaba's mission, Ledge's "Gene Bank"): a sealed earth drum, a glazed cold store inside |
| Grown works | `dalab_halls` | rework | interiors: surgical theatres in glazed tile, convalescent cells, the vat court; the domes' mis-mounted panels |
| Clinics | `dalab_reformation_clinic` (the flesh-shaper) | new | the town-scale Halls: a waiting court, the grafting room, the recovery ward; the bio-mod fitter for `KMods` (`at: flesh_shaper`); one variant for Thalaba's mission |
| Clinics | `dalab_healers` | rework | becomes the clinic's small form for hamlets and market towns |
| Giants | `dalab_giant_hall` | new | Giant quarters: a long cyclopean hall, Giant bunks and benches, a human steward's room |
| Giants | `dalab_giant_household` | new (question 6) | a four-armed lineage's compound: Giant drums round a yard, a human-scale guest room |
| Giants | `dalab_barracks` | rework | two orders, Giant yard and arm racks |
| Giants | `dalab_capstan_yard` | new | Giant-powered lifting and haul: capstan, sledge rails, block yard (also the quarry's) |
| Logistics | `dalab_caravan_yard` | new | Great Caravan staging: lizard lines, bale stacks, counting shed, water troughs |
| Logistics | `dalab_road_station` | new | a relay post on the circuit: stable, granary pit, mirror mast, a God's post |
| Logistics | `dalab_tithe_barn` | promote `nl_tithebarn` | into the set proper |
| Logistics | `dalab_causeway` | new | raised earth way with culverts and a mound-stair at each end |
| Holding | `dalab_specimen_house` | new (question 7) | the monster pen of aberrations (`LORE.md:233`) as its own compound; and, if the owner wants it shown, where acquired people are kept |
| Death | `dalab_funerary_court` | new | the Court of Return (`PLAN.md` 2.4: biocompost to the groves) |
| Trades | the 12 census gaps | new (`PLAN.md` 2.4) | built in the revamp's language, not the old one |
| Camp | Dalab tent dress | new (`kits/tents`) | genepriests' tents in cream and terracotta with the eye; hide shades (dalab-camp D1) |

## 5. Modular houses

Template: `kits/xanadu/PLAN-MODULAR-HOUSES.md` (M0-M3 and M1b done: `extra/88p-xa-mod-record.js` the record and rules,
`88q` the parts, `88r` the drawer and defs; tests `tests/test-modular.js`, `-draw.js`, `-interiors.js`). Dalab's are **the same
contract on round frames**. Namespace `DMOD`, defs `dalab_mod_poor`, `dalab_mod_middle`, `dalab_mod_rich`.

**Lessons carried over, as rules:**
- the interior item key is unique per house: `dalab_mod_<wealth>@<seed>` (else `VHOLLOW.plans` gives every house the first plan);
- the interior is derived from the record (`DMOD.interior(H)`), never matched to a fixed shell;
- hollow walls by construction: every body drawn through a hollow helper when the interiors are on;
- a shop keeps the home above it (a trader's hall: shop below, loft home above; a poor shop-house is two storeys);
- a smaller upper storey keeps a wall in common with the one below so its stair fits (for a drum: the upper drum tangent to
  the lower one's back arc, sharing it; or the record carries an outside stair, as `dalab_tenement` has);
- the opt-in files sort **before** the sheet's rows fragment (`88p`, `88q`, `88r` before `targets/set/89z-rows.js`);
- no dark-void openings when hollow: doors drawn open with the leaf swung in, windows without a backing plate, the hearth
  window's fire card moved inside the room;
- caps set for the hollow build and measured by `verify.py --assert`.

**New for round frames.** The Vernacular's hollow body (`69e-vern-hollow.js` `vnBody`) is four walls: Dalab needs
`dnDrumBody(x, y, z, r, h, o)`, a ring of N wall segments (16 poor, 20 middle, 24 rich) cut where the parts' openings stand,
with a batter `k`, a floor disc and the same `VHOLLOW.jobs` record, so `vnIxStructure` plans and draws its rooms. The interiors
kit already takes circle bodies (`kits/interiors/src/48b-sets.js` `circle`; `sets/dalab.js` `drumRoom`). Dalab must also
vendor `69e-vern-hollow.js` (and `69e6-vern-autobody.js` if the rect frames use it).

**Frames:**

| Frame | Wealth | Massing |
|---|---|---|
| `drum` | poor, middle | one earth drum r 2.8-4.5 m, 1 storey, cone roof |
| `cluster` | poor, middle | two or three drums joined by short passages round a yard wall |
| `stack` | poor, middle | two storeys: a lower drum or square, an upper drum tangent to its back, outside stair and gallery |
| `row` | poor | terrace cells with party walls (as `dalab_rowhouse`); front face only |
| `hall` | middle | a timber post-frame hall on an earth plinth (traders: `LORE.md:228`), shop front possible, loft home |
| `court` | rich | an earth-walled compound: a main drum or hall, two side drums, a sun yard, a gate |
| `platform` | rich | a cyclopean stone hall on an earth platform with a stair, side drums behind |

**Slots.** Round faces are cut into **sectors**: `R.<storey>.<sector>` (sector 0 faces the street, numbering clockwise), each
slot's frame tangent to the ring (x along the tangent, y up, z out). Rect faces keep Xanadu's `<face>.<storey>.<bay>`. Plus
`R.roof`, `R.crown`, `R.band.<n>`, `R.porch`, `yard.<n>`.

**Parts** (about 40; most wrap existing helpers in `69e-dalab-helpers.js` and `69c-vern-helpers.js`):

| Slot | Parts | Wealth | New |
|---|---|---|---|
| door | earth arch door, post door, scrap-plate leaf, timber double door, trilithon door, shop front, Giant door | trilithon rich; Giant door per question 6 | shop front, Giant door |
| window | hearth window (fire), slit, shuttered square, reed lattice, God-light pane (`lit` only, rich) | | reed lattice |
| roof | thatch cone, two-tier thatch cone, shingle cone, turf dome (a little mound), flat earth roof with parapet, shingle pyramid on stepped cornice | pyramid rich | two-tier cone |
| crown | pot finial, eye-in-the-sun disc, banner pole, ziggurat crest (`dnCrest`) | crest rich | eye disc |
| band | mural band (4 themes), stepped-fret relief, letter frieze, scrap patch course | relief, frieze middle and rich | letter frieze |
| porch | reed shade on poles, thatch verandah ring, timber porch, hide awning | | all but the verandah |
| sun | sun bench, sun yard, roof sun terrace, stepped sun loggia | terrace middle, loggia rich | all |
| living | woven hedge fence, gourd arbour, pleached fig screen | | all |
| yard | granary basket, olla stand, lizard stall, well, kitchen bed, household eye board | | from the catalog |
| patch | corrugate patch, Ancient plate panel, tarp | poor only | |

**Style axes** (chosen first, per house, so the result reads as designed):
1. **caste** sets the menu (the red holy band never on a house; God-light panes only rich; cyclopean only on the `platform`);
2. **register**: earth, timber or stone for the whole house (no stone door in an earth wall below rich);
3. **roof family**: one per house, cones on drums, a pyramid only on stone;
4. **mural theme**: one of harvest, giants, lizards, eye-god, priests (the existing patterns), per house;
5. **scrap degree** 0-2 and **living degree** 0-2 (how much patching, how much hedge and arbour);
6. **orientation**: the door faces the street, the sun slot the sun, the crown's eye toward the quarter's mound (proposed);
7. **quarter**: a mound quarter can fix 1-2 axes so a street reads as one neighbourhood (Xanadu question 3, open there too).

**The record** (`[G data]`, seeded by `KRAND.hash(world, houseId, slotId, salt)` and `KRAND.child`):

```js
DMOD.house({id:'dm-ward3-0412', world:5, wealth:'middle', seed:412}) ->
{id:'dm-ward3-0412', world:5, wealth:'middle', seed:412, lot:{w:16,d:18},
 frame:{kind:'stack', storeys:2, plinth:.35, lower:{shape:'drum', r:4.2, h:2.8},
        upper:{shape:'drum', r:3.0, h:2.5, tangent:'back'}, sectors:[8,6], outsideStair:'E'},
 style:{register:'earth', roof:'thatch2', mural:'harvest', scrap:1, living:2, sun:'terrace', door:'post'},
 slots:{'R.0.0':'post_door', 'R.0.2':'hearth_win', 'R.0.6':'lattice_win', 'R.1.0':'shutter_win',
        'R.band.0':'mural', 'R.roof':'thatch2', 'R.crown':'eye_disc', 'R.porch':'reed_shade',
        'yard.0':'granary_basket', 'yard.1':'gourd_arbour', 'sun.0':'roof_terrace', 'patch.0':'corrugate'},
 need:{front:1.4}, tris:9800,
 interior:{key:'dalab_mod_middle@412', set:'dalab-mod', culture:'dalab', residence:true, bodies:[...]}}
```

Edits are deltas by slot id (`DMOD.edit(H, {slot:'R.0.6', part:'slit_win'})`), as in `core/city`.

**Interiors and room kinds.** `DMOD.interior(H)` gives circle bodies for drums (inset by the wall), rect bodies for halls,
one street door at the door slot, the program by wealth. Room kinds: poor `cottage` (one drum: hearth, sleeping bench,
ollas, eye board), `store`; middle `living`, `kitchen`, `bedroom`, `shop`, `workshop`, `store`; rich adds `hall`, `study`,
`shrine` (the household eye), `dalab_prompt` (priests' kin only), a sun loggia as an outdoor room (`to:'terrace'`, as
Xanadu's `to:'balcony'`). Giant households (question 6) take a `giant_bedroom` kind with Giant furniture (catalog gap).
**Residence:** every modular house is a residence by its rooms (a `cottage`, or `living`/`kitchen` with a `bedroom`), checked
by the test as in Xanadu's `test-modular-interiors.js`.

**Caps** (hollow drums cost more than flat walls; measured, then set): poor 6k, middle 14k, rich 32k triangles.

## 6. Steps

| Step | What | Done when |
|---|---|---|
| D-R0 | The owner's answers to section 9; the kit's home decided (stay in `settlements/dalab/src` or move to `kits/dalab`, `PLAN.md` 4.3 question 3); re-vendor the drifting copies, read diff by diff (`KNOWN_ISSUES.md` 2026-11-10); vendor `69e-vern-hollow.js` | `build.py --vendor-check` clean or every drift recorded; questions answered in this file |
| D-R1 | The language sheet: `DPAL` and `materials.json` additions on library sets (glaze, biogel, living wood, hide), the letter frieze painter, the eye disc, one row on the set sheet showing a Relic, a Grown and a Built piece side by side | the owner looks at one screenshot of the row and says yes |
| D-R2 | `DMOD` record, frames, slots, style, rules as plain functions; `settlements/dalab/tests/test-modular.js` on `tools/ktest.js` over 10,000 seeds a wealth, `T.neg` (a trilithon on a poor house; a Giant door on a drum under 4.5 m) | the test passes and reports the distinct-house count |
| D-R3 | `dnDrumBody` (hollow ring) and its node test; `DMOD.interior`; `tests/test-modular-interiors.js` (keys unique, doors on the outline into a ground room, every room reached, residence, shop with home above, upper drum's stair fits) | both tests pass over 2,000 seeds a wealth |
| D-R4 | Parts `88q-dalab-mod-parts.js` and drawer and defs `88r-dalab-mod-houses.js`; "Modular houses" rows of 24 seeds a wealth on the set sheet; `?interiors=1` | `verify.py dist/dalab-set.html --assert` passes, interiors on and off, on a GPU lane; one shot per row |
| D-R5 | The grown works: `biogel_vat`, `cryo_sanctum`, `gene_garden`, `seed_bank`, the Halls' interiors | each on the sheet, its interior item planned, verify passes |
| D-R6 | The clinic (flesh-shaper) and its Thalaba variant; the mission swaps `dalab_healers` for it | Thalaba's pieces sheet and town verify; the fitter record named for `KMods` |
| D-R7 | The Giant order: `giant_hall`, `giant_household`, `capstan_yard`, barracks rework; two orders on the temple, mounds and Halls | a Giant figure walks every Giant route (door 4.2-4.5 m, stair 0.62 m treads) in the verify's reach audit |
| D-R8 | The sacred and Relic reworks: mounds, High Mound, palace mound, lab precinct ornament | `verify.py --assert` on the set; the owner's look |
| D-R9 | Logistics: `caravan_yard`, `road_station`, `tithe_barn` (promoted), `causeway`; the 12 census trades in the new language; `DALAB_TRADES` closed | `tools/check_trades.py settlements/dalab` with no `gap` |
| D-R10 | Dalab-camp's tent dress (`kits/tents`) and its seed store from `seed_bank` | the camp's own checks (dalab-camp D1) |
| D-R11 | Reach: rebuild Span, Ledge, Shelf, Nulab, Blakhed, Thalaba; `tools/port_baseline.py`; `tools/test_all.py`; ask the owner about the gallery | every reached page verifies; baseline rows changed only on purpose |

The city port (`PLAN.md` D0-D6) is separate and comes after D-R4: its `core/city` infill then passes the lot id as the seed.

## 7. Textures owed

Reuse first (library sets that exist): `ceramic.glaze`, `ceramic.celadon.crackle`, `ceramic.terracotta` (vats, clinics);
`armor.biogel.vat` (try for biogel panes and vats); `bark.madrone`, `bark.strangler` (living wood); `hide.panels.sewn`,
`leather.buckskin` (cultured hide); `organic.gourd`, `organic.flesh.cells`, `organic.lattice.cage` (grown detail);
`metal.gold.sheet.beaten` (crowns); `stone.cut` tinted (as now). Gaps to add to `core/materials/PROMPTS-NEEDED.md` (one line
each here; full prompts there when D-R1 starts):

| Id (proposed) | Prompt idea |
|---|---|
| `stone.polygonal.andesite` | grey andesite cyclopean wall of many-sided blocks fitted without mortar, pillowed faces, tight joints (Inca-type fit), 4 m tile |
| `tile.clinic.glazed` | cream glazed handmade floor and wall tile, turquoise stepped-fret border, faint crazing, clean but hand-laid |
| `glass.biogel` | translucent amber-green gel sheet with suspended fibres and bubbles, wet sheen, for panes and vat windows (if `armor.biogel.vat` fails) |
| `wood.living.pleached` | woven living fig or willow screen, grafted junctions, leaves in the gaps, for hedges and arbours |
| `patterns/dalab/letters-mono` | a frieze of fixed-width capital letters and digits in turquoise inlay on cream, copied out of order like holy text |
| `patterns/dalab/mural-reformation` | a mural in the Dalab style: genepriests at a vat, a Giant rising from it, the eye in the sun above |
| `ceramic.glaze.vat` | teal-glazed stoneware with thick runs and drips over red clay, for the great tuns (if `ceramic.glaze` reads too fine) |

Already owed and Dalab's: `wall.barricade.earth_timber` (PROMPTS-NEEDED section 90, Dalab frontier redoubts).

## 8. Rough size

| Part | Size |
|---|---|
| `DMOD` record and rules (`88p`) | about 30 KB, as Xanadu's 27 KB, plus the sector math |
| `dnDrumBody` and its test | 6-8 KB |
| parts and drawer (`88q`, `88r`) | about 30 KB |
| node tests (three) | about 20 KB |
| about 20 new or reworked pieces | 4-8 KB each, 100-140 KB |
| interiors items for the new pieces; Giant furniture (6-10 catalog pieces) | 15 KB and 20 KB |
| sessions | about 8-10: D-R0/1 one, D-R2-4 three, D-R5-7 two or three, D-R8-9 two, D-R10-11 one |

## 9. Canon rulings (owner, 2026-12-05 — LOCKED)

1. **Grown things vs. grown buildings:** Living fences/hedgerows, root bridges, luminescent plants, and some grown furniture/items; **no grown buildings**, though Dalabites can train/arrange trees into a tightly latticed canopy where it looks good.
2. **The God's light & bioluminescence:** The Lab itself runs on a working Ancient geothermal power source (not failing). Settlements are lit with fire plus/minus bioluminescent plants; **biogel vats emit a cold working light**.
3. **Why they do not build like the Lab:** **Both** — religious taboo (only the God's house may be smooth and white) and lost engineering skill.
4. **Polity & regional transitions:** Dalab calls itself the **Realm**. Frogmen get their own kit (`kits/frogmen`). Near Shumar (east/Dayshun), there is architectural influence from assimilated Shumari stone building; in South Dalab, Dalab buildings blend naturally so Fellgang drystone/turf buildings do not look jarring side by side.
5. **Mods among commoners:** A few Halls of Reformation stand at major settlements; commoners are occasionally chosen to be blessed by the priests, so every hamlet has at least a few people carrying extra mods (especially those favoured by the Realm).
6. **Giants' lives:** Carrot-and-stick: loyal Giants live apart in **batch/clan longhouses**, kept in line by an **exogenous hormone** they require from the priests to maintain their muscle mass (without which they waste away).
7. **Experiments & acquired peoples:** Various experiments take place behind walls depending on how unsavoury they are. Experiments on people are one of them and are **officially denied**; a **wing of the Lab is converted into a political prison / biological experimentation facility**.
8. **Vat-Brutes & Graft-Servitors:** **Shock troops** produced as another result of the Lab's experimental wing (not everyday civilian castes in town).
9. **The God's letters:** Ordinary people paint **simplified painted letters** on houses and shops (exact Relic monospace friezes and the red band remain sacred/priest-tier).
10. **Metal and glass:** **Yes** — copper, iron, and glass are available for copper vat hoods and glazed clinic/wealthy windows.
11. **Thalaba flesh-shaper & Dagod's Tokens:** A **separate clinic** in the mission compound; Tokens and clinic emblems bear a **radiating, all-seeing eye** (redeemed at the clinic and other Realm seats).
12. **Sun-bathing:** **Yes** — green-skinned Dalabites bask; sun benches, sunlit yards, roof sun terraces, and slatted shade roofs are everyday house features.
13. **Skinchangers:** Disguise is **a mod**; skinchangers' unsavoury reputation also comes from their close association with the Lab's experimental wing, where they acquire new skins.
14. **Modular houses & mound quarters:** Modular houses **mix** with fixed landmarks, and houses within a **mound quarter share a cohesive style**.
15. **Kit home:** Extracted to **`kits/dalab`** (`dalab.py`, read in place by `settlements/dalab` and satellite settlements).
16. **Thracian architectural vocabulary (2026-12-06):** Matching Dalab's Thracian wardrobe and wargear (`rhomphaia`, `falx`, `sica`, Phrygian crests, embossed copper/bronze *pelta* shields), Dalab's architecture weaves Odrysian/Getic Thracian motifs (Kazanlak, Sveshtari, Starosel, Seuthopolis) into its Cahokian-Tiwanaku monumentality: dressed stone *crepis* retaining rings around mounds and turf-dome *tumuli*, *tholos* chambers approached via stone *dromos* corridors (`dalab_funerary_court`, `dalab_seed_bank`), tapered Doric *echinus*-capital *prostas*/*pastas* porticos (`thracian_prostas`), Sveshtari-inspired four-armed Giant Caryatid/Telamon relief piers (`dnTelamonPier`), Doric *triglyph* friezes with embossed bronze *pelta* crescent metopes (`metope_pelta`), terracotta eaves *antefixes*, and forward-curling bronze Phrygian-horn *akroteria* (`akroterion_crest`).
