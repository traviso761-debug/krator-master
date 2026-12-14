# The Bargewreckers' hamlet: the plan (2026-12-14)

The camp kit for pirate faction `PF-08`, **the Bargewreckers**, on Jimjam's Lake
between the owner's settler pins Irongate (628, 622; Iron Republic settlers "with a smuggling, shady element of their
own") and Broadknuckle (652, 588; Ardent settlers "whom many call brigands"), both 2026-11-29
(`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` section 3; `LORE.md` sections 6.3, 6.4). A thin spec on `core/modhouse`
in the Highlands kit (`BWMOD`) that wraps `HLFR_MOD`, a set of fixed pieces, one new hull, and a skiff-post row on
`core/camp`. Built 2026-12-14: section 8 says what was built.
The owner's working copy is the doc "The Bargewreckers of Jimjam's Lake: pirate cove kit proposal"
(https://claude.ai/artifact/5ZGb3mrVEoR4VbSdW1GyyV), which holds the 16 open questions and their answers.

**The owner's answers (2026-12-14):** Jimjam's own lake (the Great Trough Lake, `lbl=77`) is the lake meant; Broadknuckle
is the right spelling; the faction is **the Bargewreckers**; **Brann Twice-Turned** leads it; every other question takes
its default. *The Drowned Thing* (*Drunkna Tinget*) is now only the name of their mid-lake assembly.

## 1. The idea

**Republic and Ardent settlers who fish by day and sink their boats in the reeds at dawn.** Their cove is a real fishing
hamlet; the pirate layer hides under it.

- **Enemies at home, partners on the water.** Ardent is allied with Dilihan against the Republic (`LORE.md` 6.4). On the
  lake both sit in one Thing, held on boats lashed together mid-lake, where no polity's ground lies and so no law runs.
- **No flag, no toll.** A toll would give them away. They take few barges, whole, at night or in storms, and the lake
  takes the blame. A taken barge is broken up before dawn and is a byre wall within the week.
- **The sunk boats.** Ballasted with basalt, sunk in the reed shallows by day, raised at dusk on windlasses.
- **The tells.** Windlasses with no nets, nets never wet, alabaster dust in the fish cellar, Jimjam brick in a Republican
  byre, a belfry turned to the barge lane.
- **The prey.** The Jimjam to Palewharf barge line (alabaster, marble, potash, scrap; 58% Jimjam, 42% Eternian flag;
  `core/simulation/PROPOSAL-ETERNIANS.md`). Never a Republic or Clan boat. Irongate fences; Broadknuckle sends the muscle.
- **The leader.** Brann Twice-Turned, the Lake-Speaker (*Sjø-Talr*), a Broadknuckle veteran who turned his clan disc down,
  then up again, and whom no clan will now own (the owner, 2026-12-14). His right hand is Marta Ninefinger (*Najnfingr*), an
  Irongate fisher-widow who keeps the crew roll and the fence.

## 2. Where

| Site | Map px | Height, air | Role |
|---|---|---|---|
| Jimjam's Lake (`lbl=77`) | x 562-757, y 500-625 | +430 m, 1.51 atm | 28,700 km2 of fresh water; Jimjam on the east end, Palewharf on the west |
| The hamlet (HQ) | ~641, 596 | +476 m, 1.51 atm | 27 km from Broadknuckle, 58 km from Irongate |
| Skiff post A | ~654, 573 | +481 m | a fisher's hut facing the barge line |
| Skiff post B | ~599, 562 | +496 m | a reed-cutter's camp on the west reach |
| The Thing | mid-lake | | boats lashed into a ring |

Read off the scale model with `tools/scale-model/smodel/page.py` (`heights`, `water_levels`).

## 3. Where it sits in the repo

| File (new) | What | Tag |
|---|---|---|
| `core/camp/53-camp-pirate-cove.js` | `KCAMP.pirateCove(o)` with the `face` layer, shared with PF-07 (`core/camp/PLAN-PIRATE-COVE.md`) | `[G data]` |
| `kits/highlands/extra/88p-hl-bw-mod-record.js` | `BWMOD`: `HLFR_MOD.house` (occupant `fisher`) plus the hidden slots `hid.<n>`, rules, record | `[G data]` |
| `kits/highlands/extra/88q-hl-bw-mod-plan.js` | the planner for the hidden layer, `masked` and `unmasked` | `[G data]` |
| `kits/highlands/extra/88r-hl-bw-houses.js` | the drawer (the face through `88r-hl-fr-mod-houses.js`, the hidden parts its own) | draw |
| `kits/highlands/extra/88s-hl-bw-pieces.js` | the fixed pieces of section 5 as records | `[G data]` |
| `kits/highlands/extra/88t-hl-bw-pieces-draw.js` | their drawer | draw |
| `kits/highlands/extra/88u-hl-bw-cove.js` | `BWCOVE.cove(o)`: the hamlet on `KCAMP.pirateCove`, the stages | `[G data]` |
| `kits/ringsea/src/89y-rs-uska.js` | the *uška*, sunk and afloat (fragment number to be taken free at D2) | draw |
| `kits/highlands/tests/test-hl-bargewreckers.js` | the record's rules | test |

`HLFR_MOD` is not edited: the frontier page (`tools/build.py kits/highlands --frontier`) and its baseline must not move.
Materials: the `kits/north-basin` table bound as the `northbasin` pack (basalt, rammed, turf, wattle, reed, poplar,
brick), plus `fibre.net`, `fibre.rope`, `wood.tarred`, `metal.bronze.cast`. No new texture.

## 4. The modular part: `BWMOD`

The face: `HLFR_MOD`'s fisher frames (`khata`, `soddy`, `burdei`), the Lake-Speaker's `dvor`, the `koshki` guard tower,
on the lush-shore register with the `jimjam` lean. The hidden layer, about 14 parts:

| Part | Where | Seen from the shore |
|---|---|---|
| `bw_armsloft` | in a net-loft | no |
| `bw_cellarvault` | under a smokehouse | no |
| `bw_sinkpen` | yard, at the water: a windlass gantry over a reed pen | yes, as a windlass (a tell: no nets) |
| `bw_ballast` | yard, basalt ballast stacked by each pen | yes (a tell) |
| `bw_signalflue` | the smokehouse flue: damper and green-wood rack | yes, as a chimney |
| `bw_belfry` | the chapel, turned to the barge lane, a shuttered lantern | yes (a tell) |
| `bw_wrongbrick` | a byre wall of Jimjam brick or barge planks | yes (a tell) |
| `bw_barred` | an ice-house room: bars, a lamp behind, an `NBHULK` `hatch` door | no |

Rules: every part marked "no" is out of sight of the street face and the shore; each stage shows a few tells, never none
and never all. Axes `stage` (foothold, established, surge, unmasked, shattered), `masked`, `kin` (`republic` hangs a
triskelion indoors, `clan` a disc face-up). Every opening is a real door or shutter: no black voids.

## 5. The hamlet on `KCAMP.pirateCove`

| Slot | The face | The hidden use |
|---|---|---|
| `boss` | the Lake-Speaker's `dvor` | the Thing's oar and net, the roll, the war chest |
| `vault` | the fish cellar (room) | silver and small loot |
| `store` | net-lofts and salt-fish sheds | alabaster and marble under salt fish, in their own containers (CARGO rule) |
| `cages` | the ice-house | a barred room for captives, lit |
| `fence` | the fish market on Irongate's market day | prizes bought at 75% |
| `forge` | the boat-smith's shed | windlasses and ballast; hazard gap downwind |
| `beds` | the homesteads; families as `followers` | |
| `mounts` (berths) | a jetty with two honest boats | the sink-pens, one a hull |
| `lookouts` | chapel belfry, smokehouse chimney | belfry on the barge lane, the signal smoke |
| `gate` | the lane to the jetty | |
| `tribute` | the lake's-share cairn at the jetty's end | where Irongate's buyers leave payment; the Thing's mooring |

Optional: `bw_thingring` (boats lashed in a ring, a raft floor, the hung net), `bw_breakyard`, `bw_tells`. Skiff
posts: `KCAMP.CULTURES` row `bargewreckers`, band 8 to 16. Hulls: 2 to 3 *uška*s (12 m, clinker lake poplar, 10 oars, a
lug sail, basalt ballast, a bung each end); foothold two, established three, surge three plus Broadknuckle's.

## 6. Open questions

All answered 2026-12-14: the owner's four answers above, defaults for the rest (in the doc).

## 7. Steps

| Step | What | Done when |
|---|---|---|
| C0 (shared) | `core/camp/53-camp-pirate-cove.js` and its test, with the `face` layer (`core/camp/PLAN-PIRATE-COVE.md`) | its test passes over 10,000 seeds with its `T.neg` cases |
| D0 | `88p` record and rules; `tests/test-hl-bargewreckers.js` with `T.neg` (a hidden part seen from the street, a stage with no tells, a void opening) | every rule holds over 10,000 seeds; `tests/test-hl-frontier.js` unchanged |
| D1 | `88q`, `88r`; the page `tools/build.py kits/highlands --bargewreckers` (`tools/new_build/` pattern, listed in `tools/checks_optin.json`), `masked` and `unmasked` views | 24 seeds a frame draw under the caps; `verify.py --assert` passes; the frontier page's hash unchanged |
| D2 | `88s`, `88t` fixed pieces; the *uška* fragment, sunk and afloat | each piece draws; a sunk boat shows only its windlass and slack chain |
| D3 | interiors of the hidden rooms; `tools/asbuilt`, `ASBUILT_NIGHTLY`, `KDOORCUT` | every room reached, every planned door cut |
| D4 | `88u` `BWCOVE.cove(o)` near 641, 596, five stages, the skiff-post row; `KRUINS.watch` on the shattered state | each stage draws; the owner looks at one shot a stage |

Owed: a model for Jimjam's lake barges (for the break-yard and the barges the player sees); a GPU-lane verify.

## 8. As built (2026-12-14, the owner: "build lake reavers & bargewreckers")

Built on one page with the Lake Reavers, `dist/highlands-lake-pirates.html` (`python3 tools/build.py kits/highlands
--lake-pirates`; `verify.py ... --assert`; as-built review `asbuilt/lake-pirates/REVIEW.md`). `BWMOD`
(`extra/88p-hl-bw-mod-record.js`) wraps `HLFR_MOD` unedited as planned: a fisher's house (re-dressed: no felt, hide or
hatch doors, no slits; no stockade), kin `republic` or `clan`, and 1 to 4 hidden slots by stage, each with its face and a
side (N, E or W, never the street face). Hidden parts: arms loft (face: net loft), strong cellar (root-cellar mound),
wrecking stones (net weights), signal flue (plain flue), watch belfry (chapel bell), loose-brick cache (woodpile), iron
bars (shutters), hook-boat (upturned boat). Masked, the signature reads the faces, so two houses hiding different things
look alike. The shared files are as the Lake Reavers' plan section 8 says (`LPPLAN`, `LPPIECE`, `LPCOVE`, the drawer);
the uska and break-raft are `LPPLAN.boat` records, not `kits/ringsea` fragments. The store is a piece (`bw_saltshed`,
its tubs, casks and sacks counted by the cargo rule), not a room, so its containers are drawn. Brann Twice-Turned's house
is the boss slot (a rich house); the Drowned Thing's ring (`bw_thingring`) is a kit slot. Skiff posts: drawn (2026-12-14, `LPCOVE.post`, defs `lr_post` / `bw_post`, the sheet's row "Lake pirates - the skiff posts"): the row's band camped by `KCAMP.outlawCamp` behind a shingle spit, out of sight of a barge lane 160 m out, with old lake terraces stepping up behind; two lookouts on the ground the core sited them on; the skiff berthed at the water before the camp; the cache's goods in their own containers. The spit and terraces are the post's own frame until the open world's ground (`WORLD.H`) sites it at the map pin. `tests/test-hl-lp-posts.js`; `verify.py` asserts `lake-posts`. A Bargewrecker post wears its face: the post-holder's reed hut with a net rack, reed-cutters' huts, an uška sunk in the reeds, fowlers' blinds for lookouts.
