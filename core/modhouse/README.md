# core/modhouse: modular houses as records (`KMODHOUSE`)

`[G data]`: plain records and pure functions, no three.js, no DOM. Draws only through `core/rand` (`KRAND`), order-free.

A modular house is a **record**: a frame (its bays, storeys and faces) cut into **slots**, a **style** chosen first, and one
**part** per slot chosen from the style's menus by wealth. Rules are plain functions on the record; an edit is a delta by
slot id; the interior is a `kits/interiors` set item made from the same record, so the walls are hollow by construction and
never matched to a shell afterwards. A kit's drawer (its own three.js fragments) turns a record into a house; nothing here
decides geometry beyond what the kit's spec computes.

This module is the engine every kit's modular houses share (the owner's ruling, 2026-12-05: one engine before a second kit
starts). It was lifted from `kits/xanadu/extra/88p-xa-mod-record.js`, which is now Xanadu's spec on it: the lift changed no
Xanadu record (a digest over 30 000 houses, their edits, rules and signatures, the same before and after).

## Use

```js
const E = KMODHOUSE.create({
  name: 'XMOD', idPrefix: 'xmod-', defaultWealth: 'middle',
  parts, wealth, cap, frameTris,            // the catalogue's metadata, the menus by wealth (frame: [[kind, weight]] required)
  frameOf, styleOf, fill, needOf,           // (seed, wealth, kind) -> {lot, frame}; (seed, wealth, frame) -> style; ... -> slots; H -> need
  extraTris, interior, rules, signature     // optional
});
const H = E.house({ id, world, wealth, seed });   // {id, world, wealth, seed, lot, frame, style, slots, need, tris[, interior]}
E.validate(H); E.edit(H, { slot, part }); E.edit(H, { style, value }); E.signature(H); E.trisOf(H);
E.setFit(item => plansClean(item)); E.fits(item);   // the page sets the planner as the fit hook; no hook: every candidate fits
```

The draws for a spec (the engine's own): `KMODHOUSE.u(seed, name, salt)`, `pickW(seed, name, [[v, w]...])`,
`rng(seed, name, a, b)`, `irng(seed, name, a, b)`, `r2`, `r3`, `rect(w, d, cx, cz)`, `clone`. Key every draw by the slot id
(`KRAND.child(seed, slotId)` or the name), never by draw order: a slot's part must not move when another slot's menu does.

**The fit hook.** Where the record has to choose among candidates that only the interiors planner can judge (Xanadu's roof
stair hut: which spot leaves room for the ladder), the spec tries them in order and keeps the first `E.fits(item)` accepts.
A page that carries the interiors core sets the hook to the planner, planning as its hollow walls do; a page without it (a
kit sheet with no interiors) gets the first candidate. The record stays plain data.

## Two-axis opt-in cross-kit mixing (`10-core-modhouse.js`, `20-modhouse-donors.js`)

Cross-kit mixing is strictly opt-in on two independent `[G data]` axes:

1. **`buildingMix` (whole-building placement ratio per settlement or ward):** `KMODHOUSE.mixPolicy({ foundingKit, buildingMix, detailMix })` normalises `{ kitId: weight }` (defaulting to `100 %` `foundingKit`), and `KMODHOUSE.pickBuildingKit(seed, lotId, policy)` picks each lot's kit order-free through `KRAND`.
2. **`detailMix` (slot-level accent grafting ratio, default `rate: 0` / off):** donor kits register accent-safe parts (`awning`, `window_grill`, `door_trim`, `fixture_light`, `parapet_accent`, `yard_dress`) via `KMODHOUSE.registerDonor(kitId, cats)`. Each host kit declares `lockedSlots` (identity-defining massing, street-wall, roof form, profile, caste/Giant clearance — never grafted, enforced by `validate`) and `graftSlots` (`{ category, allowDonors, forbidTags }`). When `detailMix.rate > 0`, `E.house({ ..., detailMix })` rolls `H.grafts[slot]` order-free without moving `frame`, `style` or native `slots`.

## Loading

`10-core-modhouse.js` (and `20-modhouse-donors.js` when cross-kit donor accents or preset policies are used) sorts before every kit fragment. A build lists them by path (`kits/xanadu/build.py` `paths`, `settlements/xanadu/build.py` `TARGET_FILES['modular']`, `kit.json` `"external"`); in node a kit's record `require`s them when the global is absent. Both draw nothing, so builds list them as deterministic.

**A kit that goes modular reaches every page that takes its files** (the 2026-12-07 sweep). Its record falls back to `require()`
when `KMODHOUSE` is absent, so a page that takes the kit's `src/` without `10-core-modhouse.js` throws "require is not defined" at
load: six pages took Qiblai's QMOD that way (Lightwall, Azure Dream, Beacon, the Flashing Eye, Opal Ford, Viridian; fixed in
their kit.json by 759e55116 on `claude/monastery-asbuilt-fixes-8f96c0`). Before a kit's record lands, run
`python tools/reach.py <record>` and add core/modhouse to every build it names, and declare the need in
`tools/fragment_needs.json` so `check_assembly` fails the build rather than the page. A node test that seals a bundle already
holding core/modhouse (`kit_bundle.py` with `scrap=True`) must not append it again ("KMODHOUSE already declared").

**A record's key or hash takes every option that changes the house**: two trades on one seed shared an interior key until the
trade went into the hash (Xanadu's modular cities, `claude/xanadu-modular-plan-982fd6`). Pin a digest over many default records
before adding an option, so each new option proves it left the default houses alone.

## Kits on it

| Kit | Spec | Status |
|---|---|---|
| Xanadu | `kits/xanadu/extra/88p-xa-mod-record.js` (`XMOD`) | M0-M4 (`kits/xanadu/PLAN-MODULAR-HOUSES.md`) |
| Scrap Xanadu | `kits/xanadu/extra/88s-xs-mod-record.js` (`XSMOD`) | Live on `xanadu-scrap.html` & `XAK` (`kits/xanadu/PLAN-SCRAP.md` §6) |
| Qiblai | `kits/qiblai/src/89q6a-qb-mod-record.js` (`QMOD`) | Q-M0 to Q-M4 live on `kits/qiblai` sheet & `settlements/qiblai` (`kits/qiblai/PLAN-MODULAR-HOUSES.md`) |
| Yuni | `kits/yuni/src/59m-yu-mod-record.js` (`YMOD`) | Y-M0 to Y-M4 live on `kits/yuni` sheet (`kits/yuni/PLAN-MODULAR-HOUSES.md`) |
| Fellgangs (`kits/tungang`) | `kits/tungang/opt/51m-fg-mod-record.js` (`FGMOD`) | F-M0 to F-M4 + Raider pueblos (`Wildcat`, `Skalphorn`, `Kraghoul` across `line`, `L`, `U`, `rect` on `KPUEBLO`) live on `kits/tungang` sheet & `settlements/blakhed` |
| The Lizardmen | `kits/lizardmen/extra/88p-lz-mod-record.js` (`LMOD`) | L-M0 to L-M3 live on `lizardmen-modular.html` (`kits/lizardmen/PLAN-MODULAR-HOUSES.md`); `rec.ix` in `core/engine/91i-interiors.js` |
| The Kimr | `kits/kimr/extra/88p-km-mod-record.js` (`KMMOD`) | Hollow furnished `KPUEBLO` pueblos (`lesser`, `haws`, `greidhaws` & plinth-free mesa-bench blocks) live on `kimr-modular.html` (`kits/kimr/PLAN-MODULAR-HOUSES.md`) |
| Warden Cliff | `kits/warden-cliff/extra/88p-wd-mod-record.js` (`WDMOD`) | Hollow furnished South Rim cliff-pueblos (`ledge`, `alcove`, `civic` & world-riser blocks) live on `warden-cliff-modular.html` (`kits/warden-cliff/PLAN-MODULAR-HOUSES.md`) |
| Iziz Vernacular | `kits/iziz-vernacular/extra/88p-iz-mod-record.js` (`IZMOD`) | Hollow furnished settler houses (`poor`, `middle`, `rich`) & `detailMix` showcase on `iziz-vernacular-modular.html` |
| Shell (`kits/shell`) | `kits/shell/src/88p-shl-mod-record.js` (`SHLMOD`) | Brutalist "scrap Uruk-hai" ferrocrete & slab-iron houses + salvaged/vaulted clamshell carapace (`shl_clamshell_arcology`) on `shell.html` |
| Porta Marr | `kits/marr/extra/88p-mar-mod-record.js` (`MARMOD`) | Street-facing Spanish Colonial, NOLA iron galleries, Barcelona *xamfrà* & inhabited patios on `marr-kit.html` |
| Pylon | `kits/pylon/extra/88p-pyl-mod-record.js` (`PYLMOD`) | Futuristic neo-Ancient & heavy industrial salvage (`tombstone` / `stadium` / `pointed_hex` locked profiles) on `pylon.html` |
| Talia | `kits/talia/extra/88p-tal-mod-record.js` (`TALMOD`) | Byzantine domes, classical orders & Indo-Baroque `jharokha` / `jali` houses on `talia.html` |
| Dilihan | `kits/dilihan/extra/88p-dil-mod-record.js` (`DILMOD`) | Dense-air monsoon kiln-brick houses with mandatory passive cooling on `dilihan-modular.html` |
| Ancient Iziz | `kits/iziz-ancient/src/88p-anc-mod-record.js` (`IZANC_MOD`) | Procedural Ancient Iziz low-rises (`2–3 st`), mid-rises (`4–8 st`) & small skyscrapers (`9–18 st`) across `intact` / `ruined` / `reclaimed` / `rehab` on `iziz-ancient.html` |
| Shumari | `kits/shumari/extra/88p-sm-mod-record.js` (`SMMOD`) | Highland basalt/*ablaq* Mamluk houses (`cadet` `-ko`, `hearth` `-ra`, Giant-cleared `sword` `-šu`, and lowland *Dōriyan* / south-Dalab) on `shumari-modular.html` |
| Imperial Voth | `settlements/voth/catalog/mod/voth-mod-record.js` (`VMOD`) | Procedural Hlaalu/Velothi/Mournhold dwellings with mandatory `roof_life` & Chichani ancestry `detailMix` in `settlements/voth/catalog` (`voth-modular`) |
| Scrap Voth | `settlements/voth/catalog/mod/voth-scrap-mod-record.js` (`VSMOD`) | Dunmer body + homologous Ancient tank/hull/carapace/girder salvage & Hook Sun Canton `detailMix` in `settlements/voth/catalog` (`voth-scrap-modular`) |
| Archaic Shim & Chichani | `kits/chichani/src/88p-ch-mod-record.js` (`CHICMOD`) | Hollow furnished archaic monumental houses (`o.moss` dial `0..1`) + Shim *Blïtrit* blood-reed plantation works on `chichani.html` |
| Zeijani | `kits/zeijani/extra/88p-zj-mod-record.js` (`ZJMOD`) & `88s-zj-catacomb-record.js` (`ZJCATA`) | Wooden kipuka, constructed tuff/basalt dome & ziggurat houses, carved Cappadocian / oxidised-basalt rock estates, and 4-topology procedural `KCAVERN` catacombs on `zeijani-modular.html` |
| Dasri | `kits/dasri/extra/88p-ds-mod-record.js` (`DSMOD`) | Urban `Jabal` (Sana'a brick, Shibam `qadad`, Haraz stone, `4–7 st`) & Village/Oasis (`zabur`, beehive granary, `qasr`, `1–3 st`) standalone + `o.cliff` houses on `dasri-modular.html` |
| Dalab (`kits/dalab`) | `kits/dalab/extra/88p-dalab-mod-record.js` (`DMOD`) | D-R0 to D-R9 live on `dalab-set.html`, `settlements/dalab`, & `settlements/blakhed` (`settlements/dalab/PLAN-REVAMP.md`) |
| Talovolci (`kits/talovolci`) | `kits/talovolci/src/53m-tv-mod-record.js` (`TVMOD`) | Gaulish-Izani `murus gallicus` & timber/slate modular houses live on `talovolci.html` & `settlements/tallwalls` |
| Vrivolci (`kits/vrivolci`) | `kits/vrivolci/src/53m-vr-mod-record.js` (`VRMOD`) | Free Giants Gaulish-over-Dalab/Shumari Giant-cleared (`4.45 m`) modular houses live on `vrivolci.html` & `settlements/tallwalls` |
| Islanders (`kits/islanders`) | `kits/islanders/extra/88p-is-mod-record.js` (`ISMOD`) | I0-I2 live on `islanders-modular.html` (`build.py --modular`): West, Kautoan and mixed houses, Hook's hull houses over the water, growth by a bay, hollow furnished rooms, asbuilt clean (`kits/islanders/PLAN-MODULAR-HOUSES.md`) |
| Jimjam (`settlements/jimjam`) | `settlements/jimjam/extra/88p-jj-mod-record.js` (`JJMOD`) | J0-J3 live on `jimjam-modular.html` (`tools/build.py settlements/jimjam --modular`, on the Iziz Vernacular's sheet contract): chawls, yards, kiln yards, the strand, shophouses, towers, gallery houses, havelis, villas and hanḍu farmsteads, growth by a storey, hollow furnished rooms, asbuilt clean (`settlements/jimjam/PLAN-MODULAR-HOUSES.md`) |

Modular houses **mix** with each kit's fixed houses (the owner, 2026-12-05): they fill ordinary streets, the fixed houses stay
as landmarks and variety.

## Sheet seed controls (`host/`)

Modular kit sheets include `host/11-modhouse-seed.js` (`?modseed=<uint32>`) and `host/96m-modhouse-host.js` (`Randomize seed` and
`Copy seed` in `#bar`), paired with `KMODHOUSE.seedFor(base, a, b)` (identical to `KRAND.hash` when `batchSeed === 0`, shifted
deterministically on reroll, and preserving camera pose via `&modcam=`).

## The opt-in helpers (PROPOSALS.md P1-P6, P9-P11; 2026-12-14)

Each is its own fragment, `[G data]`, attached to `KMODHOUSE`. No HTML build lists them (the pages are being retired, and a
page that took them would only rebuild); `tools/kit_pack.py` loads them after `10-core-modhouse.js` in every Godot kit bundle
(`MODHOUSE_HELPERS`, and `_with_modhouse_helpers` for the bundles Xanadu's and Tungang's own bundlers seal). No record calls
one, so every record's digest is the same with them loaded. Each file's header is its API.

| Fragment | Proposal | What |
|---|---|---|
| `30-modhouse-lot.js` | P1 | `lotSeed`, `houseId`, `lotPick(lot, {world, fixed, kit, menu, mix, policy, kits})`, `mixed`, `mixFrame`, `distinctWeights(E, fixed)`: Xanadu's town glue (88rc `XMODCITY`) made general, held equal to it over 3000 lots |
| `40-modhouse-ids.js` | P2 | `exportHouse(H, {E, IX, plans, holds, meta})`: ids `<town>/<lot>`, `<house>/<body>.<room>`, `<room>/<need>.<n>` from the programme (never draw order); stores with their holds (CARGO.md); `editLog`, `replay`; `index`, `query`, `queryOne` for quests |
| `50-modhouse-ix.js` | P5 | `KMODHOUSE.ix`: `body`, `levels`, `doors` (snapped onto the outline), `program` (by wealth, a work room heading the ground), `roofAccess` (the fit hook), `item`, `check` |
| `60-modhouse-states.js` | P6 | `KMODHOUSE.states(E, decl)`: `apply(H, 'worn' / 'ruined' / 'reclaimed' / 'building')`, `edit`, `validate` (the kit's rules on the design, the state's on the state), `base`; `stateAt(events, lot, t)` |
| `64-modhouse-layout.js` | P4 | `layout(E, H, {slotFrame, boxes, material})` (the parts in the house's frame: what P7's Godot drawer reads), `layoutCheck`, `instances` (one group a part x material), `impostors` (far cards by class) |
| `66-modhouse-materials.js` | P9 | `partRoles`, `materialGaps(E, {palettes, families, has})`, `promptStub`; a node CLI over a record, its `materials.json` and its palettes |
| `80-modhouse-facade.js` | P10 | `KMODHOUSE.facade`: `rhythm`, `family`, `fill`, `bands`, `clearance` (for new kits; none migrated) |
| `90-modhouse-stack.js` | P11 | `KMODHOUSE.stack`: `decks(item)`, `place(E, host, deck)`, `join` (one reach graph), `check` (on the deck, the load, the triangle cap, reached) |

P3's packer side is `tools/kit_rooms.py --mod-record <json>` (any kit's seed menu and its rooms; `KMODHOUSE.menuEntry` /
`menuKit` / `menuSeed` in `30-modhouse-lot.js` read the json). P7 and P8 (the Godot drawer and the player builder) are their own
work, on `layout` and on `editLog` / `replay`. Test: `node core/modhouse/test-modhouse-p.js`.

**Every kit in the table above has adopted them (2026-12-13, the owner: "activate p1-11 for all modular kits").** Each kit has
`mod-record.json` (its seed menu: the drawer's seeds, held equal entry by entry; `tools/kit_pack.py`'s KITS entry names it as
`mod_record` and packs `mod_variants` 24) and `mod-p.js` (its declarations: states, layout slot frames, material palettes,
facade parts, stacking decks, and the reason for every proposal it skips), checked by `tests/test-mod-p.js` through the shared
runner `kit-p.js` (`node core/modhouse/kit-p.js <mod-p.js>...` runs several). The runner proves the record's digest unchanged
with the helpers loaded, then checks each proposal on the kit's own houses and prints the kit's P1-P11 table (ACTIVE or SKIP
and why). Voth's two live in `settlements/voth/catalog/mod/` (tests in `settlements/voth/catalog/tests/`), Scrap Xanadu's
beside Xanadu's (`kits/xanadu/scrap-mod-p.js`). What the adoption is and is not:

- no record, drawer or town changed: P1's towns keep their own lot glue (Xanadu's already picks as `lotPick`); P5 checks each
  kit's interiors and keeps its own builder; P10 checks clearance and bands and migrates no facade; P7 and P8 stay Yuni's.
- a defect a kit's houses show is named in its `mod-p.js` (P5 `known`, a skipped layout's reason), not fixed here: fixing one
  changes houses the pages and packs draw, so it is that kit's own step.
- P9's gaps are owed in `core/materials/PROMPTS-NEEDED.md` section 101, or answered by a library set (`mod-p.js` `wire`).

## Proposals

`PROPOSALS.md` (2026-12-07) ranks ways to grow the system: the core/city bridge, stable ids for the sim, Godot export and
drawing, batching, a shared interior helper, states (ruin, construction), the player builder, library materials, facade
helpers, stacking. Xanadu's cities on it: `settlements/xanadu/PLAN-MODULAR-CITIES.md`.

## The draw list and the player's houses (P7, P8)

`70-modhouse-drawlist.js` records a kit's own drawer as data so Godot draws any record, edited, natively
(`godot/krator/modhouse/kmod_draw.gd`); `openworld/outposts/src/20-outposts-houses.js` puts the player's houses on the
settlements' op log. Read `DRAWLIST.md`.

## Test

`node core/modhouse/test-modhouse.js`: a toy kit on the engine (determinism, order-free draws, weights, edit as a delta,
validate, signature, the fit hook) and Xanadu's record as a spec on it, with negatives. Each kit keeps its own record tests
(`kits/xanadu/tests/test-modular*.js`).
