# PF-02 Tei Lete, the Kautoan Sea-Rovers: the cove kit KRMOD (plan, 2026-12-14)

`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` section 3, `PF-02`: Kautoan rovers under Kapitan Manuʻa (White Moon and
Red Tail), fast outrigger `lanong`s and a `karakoa`, mangrove coves off R1 and the isle demo's outer reefs; they take
spice, cloth and iron tools, spare poor Islander fishing canoes, and sell charts of shoals and drowned Tier 2 wrecks.

This is a plan: nothing is built. The proposal, with its open questions and defaults, is the doc
https://claude.ai/artifact/Lo9vgxe78f31nf3CFnS7KV . Everything here past the scope's own line is *proposed* until the
owner answers it.

## 1. Lore (proposed)

- **Name.** *Tei Lete*, Sikau for "red tail" (`tools/names/sikau.py`: tail > *tei*, red > *lete*, the describing word
  after), from the jack: the White Moon with a red tail under it. Foreigners say the Red Tails.
- **Leader.** Kapitan Manuʻa (the scope's name; *kapitan* a loan from foreign crews): a former pilot of Kautoa's royal
  drua fleet, who left it after the court gave a captured prize back to an Izani merchant. Draws the band's charts.
- **Prey.** Izani, Marr and Vothic coasters between I-02, Seto and Kautoa's ports. Never a White Moon hull or a canoe
  under 2 t. Iron tools are the prize.
- **Shore cover.** The four tributary R1 hamlets (CONTINENTAL-SCOPE ruling 25) hide the boats and lie to the Beast
  Riders' tribute-takers, for a share of taken iron.
- **Charts.** Kautoan stick charts: split-cane swells, tied cowries for isles, a black shell for each drowned Tier 2
  wreck; sold for Kautoan shells; each drawn from a record `{isles, swells, wrecks}` that also marks the sites in the
  world.
- **Kautoa** (decided, Travis 2026-12-14). Kautoa keeps a decent navy of its own. The court neither owns nor hunts the
  Red Tails, but can rely on them to help defend the homeland in a pinch.

## 2. Site

A mangrove creek (`mangal` coast class, `openworld/isle-demo` 43) on a north-east isle of the isle demo, behind the reef
crest and reached through one pass, facing the R1 shore; at least 40 km from Kautoa city, out of sight of the Raptor camp
(`48k-world-camps.js`). K0 picks the pin by probe. Two skiff posts on the strait's headlands.

## 3. The cove (`KCAMP.pirateCove`, `core/camp/PLAN-PIRATE-COVE.md`)

Census 25-35 / 35-50 / up to 60 by stage. The spine runs up the creek: the waterline is the creek, the back the first
dry ground. No `face` layer; instead a kit rule: no mast above the canopy (berthed hulls have their masts unstepped).

| Slot | Fill | Sized by |
|---|---|---|
| `boss` | ISMOD East `clan`, rich, over water, PIRMOD `white_moon_shield` + `lantaka_swivel_battery` | Manuʻa and a guard |
| `vault` | a room under the boss house: strung shells, tool chests | contract default |
| `store` | `kr_store` pile store (rat-guard collars): spice, cloth, tools in drawn containers | CARGO rule |
| `cages` | `kr_cage` on piles, lit behind | ransomed officers (8%) |
| `fence` | `kr_chart_house` | 1 |
| `forge` | `kr_tar_works` on the careening spit | shipwrights; fire, 20 m, downwind |
| `beds` | ISMOD East `uma`, `twin`, kept to patched | census less captives |
| `mounts` | `kr_root_berth`, one a hull | hulls |
| `lookouts` | `kr_mast_tree` | 2-3 |
| `gate` | `kr_pass_boom` (log boom, hidden gap) | 1 |
| `tribute` | `kr_offering_raft` | 1 + 1 a skiff post |
| `kr_careen` | shell-sand spit, a hull hove down | kit |
| `kr_ancestor` | Kautoan ancestor shrine | kit |

Hulls: 1 `lanong` at foothold; 2 `lanong` + Manuʻa's `karakoa` from established (`kits/ringsea` 89b, 70). Skiff posts:
`KCAMP.CULTURES.kautoan_rovers`, keys `kr_`, band 8-16.

## 4. The kit

- `kits/islanders/extra/88s-kr-mod-record.js` (`[G data]`): KRMOD, a preset over ISMOD (East frames only, setting
  `water`), standings `oar` / `hand` / `kapitan` for poor / middle / rich, state from the stage, scrap 0-0.3, the
  PIRMOD grafts through core/modhouse donors (`white_moon_shield`, `outrigger_veranda`, `outrigger_canoe_rack`,
  `ship_bulkhead`, `lantaka_swivel_battery` on the kapitan's house), the yard part `kr_root_skirt`.
- `kits/islanders/extra/88t-kr-pieces.js`: the ten `kr_` defs on core/engine and the stick chart.
- No edit to `kits/islanders/src` (it reaches eight builds) or to ISMOD's own files.
- No void openings: plank, mat or bulkhead leaves on every door; mats half down on the chart house; a lamp behind the
  cage's lattice.

## 5. Steps

| Step | What | Done when |
|---|---|---|
| K0 | core/camp 53 `KCAMP.pirateCove` + `test-camp-pirate-cove.js` (unless PF-07/PF-08 wrote it first), the `kautoan_rovers` row, the pin | the test passes; the pin is recorded here |
| K1 | 88s KRMOD + `tests/test-kr-mod.js` (ktest) | every stage and standing makes a valid house; the mast rule has a fault and a fix |
| K2 | 88t the ten pieces and the chart record | each piece drawn, no open void, doors sized |
| K3 | the page, `tools/build.py kits/islanders --rovers`; `verify.py --assert` (mast, berths, openings); asbuilt and budgets | verify passes; REVIEW.md current |
| K4 | placed on the isle demo with its skiff posts; raids by flag on `SIM.convoy`; charts at `wary`, fence at `associate`; the scope's PF-02 row updated | the isle demo's verify passes with the cove drawn |

Waits on: ISMOD (PR 30) and `core/camp/52-camp-outlaw-hq.js` (PR 38).
