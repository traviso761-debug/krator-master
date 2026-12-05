# The Xanadu sphere: master handout

Written 2026-12-03 by the build coordinator, from the owner's brief of that day. Read
`HANDOFF-SESSION-ARCHITECTURE.md` (repo root) first: this session is a **region master** (its section 3) and follows
its rules (sections 7, 8 and 10). The sub-session handouts are the other files in this folder.

## State (keep this current at every milestone: rule 10.7)

*Updated 2026-12-03 by the master (Claude session "Xanadu sphere master", branch
`claude/xanadu-sphere-master-599cdb`, worktree `.claude/worktrees/eager-mccarthy-2c25e0`).*

**Paused, 2026-12-03, on the owner's word:** "Fold all the work back upstairs, I'm starting a new coordination session
when I'm home." Everything below is current. The hand-over note is `xanadu-sphere-master-handover-2026-12-03.md` in the
coordinator's shared notes folder. A new master, or the new coordinator, picks up from this State and the briefs in
`handoffs/briefs/`.

- **Done:** the master is up. Antigravity's footprint on Oidong, High Rift and Xanadu surveyed (section 2a): nothing
  of it is uncommitted or unmerged; its Erehwon plan is copied to `openworld/xanadu-sphere/ref/` and becomes D11.
  A coarse Godot sphere exists (section 2).
- **Settled:** D1-D11, the owner's answers of 2026-12-03 (section 3, "Answers"). Start of 01 and 06 approved, once the
  scifi session's merge lands in `godot-unity` (the coordinator says when).
- **Done (map-edit session, 2026-12-03):** edit 46 (5.1e46), Mount Abora as the long isle's cone (summit 840,1498,
  2,480 m, 3,000 m over the lake, 19.1 km north of Erehwon; the isle 88 → 111 cells; the Azure Dream untouched):
  `d3818c91e` on `claude/abora-1203` (worktree `krator-abora-1203`), unpushed, test_smodel 433/0. It first repaired the
  base: `3adc14964` puts back edit 44 and 5.1e45, which the godot-unity merge (d2fb77100) dropped. Integration takes
  both. To re-cut: xanadu-lake-shore, xanadu-north-shore, xanadu-oidong-highrift, the Azure Dream's region. D8 checked:
  Erehwon 841,1507.9 and White Gills 1015,1430 sane; 818,1554 is Tuatara (a lizardmen village), not the fort; the
  docs' stale copies fixed. Report: shared notes `abora-d8-2026-12-03.md`.
- **Done:** edit 47 (5.1e47, records), `7049884f7` on `claude/abora-1203`, test_smodel 435/0: Grēṭ-Āil's pin
  `sgretail0001` at its seat 845.075,1502.493 (the 11-23 re-run had moved the isle about 8 km north); West Watch Fort
  `smarchw0001` (818,1531) inside the Sultanate (polygon `rmufcgvtxatfx` took the vertex 818,1535) and in
  xanadu-lake-shore's sites with a 10 km corridor from Erehwon (its road comes at the region's next cut); caravan N6
  ends at Erehwon's pin. It also fixes `51-region-store.js`, which doesn't parse on `godot-unity` (told the coordinator).
- **Done:** edit 48 (5.1e48, records), `1aa5490e7` on `claude/abora-1203`, test_smodel 436/0 (the master's call,
  2026-12-03: the march forts are the Sultanate's). The south watch fort `smarchs0001` (843,1546) stood inside the
  lizardmen's polygon: one shared vertex 840,1551 moves both borders, so the lizardmen lose a small notch round the
  fort. The "east fort" at 853,1540 is the Beacon (`sbeacon00001`), already the Sultanate's. All three march places
  are in xanadu-lake-shore's sites with corridors from Erehwon; their roads come at the region's next cut. South-Rim
  Muster, Gold-Lode Watch and Tuatara stay the lizardmen's. 05 plans its frontier on these borders.
- **Merged:** `claude/abora-1203`'s four commits (3adc14964, d3818c91e, 7049884f7, 1aa5490e7) are on Integration 2's
  `claude/merge-godot-unity` through 222e05d0d (2026-12-03; test_smodel 438/0, geology and ledger re-baked, rebuild
  6897bca7e: check_stale 0, baseline unchanged). Unpushed. **Owed by Integration:** the four region re-cuts
  (xanadu-lake-shore, xanadu-north-shore, xanadu-oidong-highrift, the Azure Dream's); 01's ground bake near Erehwon
  waits on them.
- **Stale pins left in code and data** (from the report), each for its owner: `xan-tune.js` 101 (the great isle),
  386 (Erehwon at 841,1517), 522 and `resources-settlements.json` (805,1516): 03 with the Sim master; the Beacon's and
  the Flashing Eye's sight lines and `export_godot_lake_towns.js` (the isle): 02; `xanadu-north-shore/verify.py:47`:
  01 with the re-cut; `gemini_trade_model.py:4757`: the map-edit session.
- **Ready to start:** 01 and 06. The combat merge landed (`godot-unity` cdd953abb, 2026-12-03) and is merged into the
  master's branch (a8c4131e3), so both cut from `claude/xanadu-sphere-master-599cdb` and see the State and the
  answers. Their briefs are in `handoffs/briefs/01-brief.md` and `06-brief.md`. The owner said "Start 06"
  (2026-12-03), but this session can't start sessions while the owner is on Remote Control (it was itself started by
  another session). 06 is to be started from a session the owner opened, or in the desktop app: from branch
  `claude/xanadu-sphere-master-599cdb`, own worktree, with `briefs/06-brief.md` as the brief. 01 is held.
- **Next three steps:** take the map-edit session's pin check and Abora edit back into 01's brief; start 01
  (terrain and the town table) and 06 (the dev/game toggle) when the scifi merge lands; brief 02 once 01's town table
  exists. Ask the coordinator when the Sim master starts (03, 04, 05 and 08 lean on it; D2-D4 give it census work).
- **Open decisions:** none (D11a′ settled 2026-12-03: section 3).
- **Settled (the owner, 2026-12-04, relayed by the coordinator):** "Abora looks good, we can proceed to next step of
  terrain build". The overland ground is drawn at 1:30 (height version c), with footprints at 1:1. Mount Abora is drawn
  through the 9.5 km lens at 1:4 (`k30L95k4`), with the far land cast from the scale model's real heights. Judged on
  `far-abora-k30L95k4-eye-nozigzag.png` (789996fba, `claude/xs01-terrain-d60096`). 01 now puts this compressed world
  into the open world (X1-C, `01-TERRAIN-WORLD.md` "Settled").

## 1. The goal

Bring **the Xanadu sphere** up to a fully playable, fully fleshed-out Godot open world:
- **Terrain and map** at the level of the Oidong / High Rift valley (`godot/oidong.gd`) and the Eastern Highlands open
  world (`godot/ehighlands_open.gd`): ring-streamed ground, water, trails, towns mounted as you approach.
- **An embodied sim** at the level of Skywatch (`godot/skywatch.gd`, `skywatch/sw_sim_layer.gd`): named, persistent
  citizens with homes, work, meals and beds, porters and carts, caravans, a closed ledger, every good a physical prop.
- **Combat and party mechanics** like Esper and the Party Yard (`godot/krator/party/`, `krator/combat/`,
  `esper/es_fight.gd`), with a **dev mode / game mode toggle**: in game mode the player controls the party.
- **Society and politics, all running:** trade, governance (the Sultanate, the Prismarchy and its eight orders, the
  provinces' dues), crime and law, raids both ways against semi-abstracted lizardmen, pilgrimages, the History Monks,
  mercenaries, and the guilds and merchant houses at work.
- **Basic ruin and dungeon exploration.**
- **Fauna and an ecosystem** on the open world, the Stalkers of the Catch among them, and **weather** with effects.
- **Audio, graphics, props, animations and furniture** enough that it feels lived in.

**Out of scope for this stage:** the mid-rift and the rest of the Catch-bowl corridor (the next stages, once the sphere
is done). The lizardmen are semi-abstracted: their towns aren't built; their war bands, raids, trade and diplomacy are.

## 2. What exists (read before planning)

**The sphere in Godot, coarse:** `openworld/xanadu-sphere/tools/export_godot.py` joins seven scale-model polygons
(xanadu, opal valley, Oidong, twins, godshearth, the catch, High Rift) at 2 km/px into `godot/data/xanadu-sphere/`;
`godot/xanadu_sphere.gd` (+ `krator/xanadu_sphere_populator.gd`) draws ArrayMesh terrain with a heightfield collider,
KCOAST shores, MultiMesh flora, a live [T] tuner, `KSimWorldPolities` + `KSimPolityHud`, setpiece GLBs per subregion,
caravan and watercraft splines; tests `tests/xanadu_sphere_test.gd`, `xanadu_sphere_perf_probe.gd`. It links into 1:1
scenes that exist: erewhon, qiblai, gihon, strongbow, lightwall, oidong, xanadu_lake_town, xanadu_march_post,
catch_bowl. It has **no settlement-grade ground, no baked hydrology or trails, no embodied sim, no towns at 1:1 in the
world**. A second overworld, `godot/xanadu_rift.gd`, reads `data/sim/south_integration_sim.json`.

**Plans already written, which this one takes over or builds on:**
- `settlements/xanadu/BUILD-PLAN.md` (phase A mostly built 2026-11-23; A6 life and interiors partly; A10 not) and
  `settlements/xanadu/STACK-PLAN.md` (XS0-XS2 done or open; **XP1-XP6, the after-Stage-8 sessions, are now
  unblocked**: Stage 8 is on `main`).
- Regions in `openworld/SITES.json`: `xanadu-lake-shore`, `xanadu-north-shore`, `xanadu-oidong-highrift`,
  `oidong-highrift`; six provinces have no region yet (Bhēl, Qāṭarāq, Gōlḍ-Mārch, Siqārp, Ōpal-Bhālī, Mārchiz).
- The society: `core/region/data/xan-tune.js` (`XAN_TUNE`, built and tested: Treasury, provinces' dues, the Sultan's
  Fifth, Qiblai's fealty; phases X0-X2), `core/simulation/PROPOSAL-XANADU.md` (X3-X5 planned),
  `PROPOSAL-SOUTH-INTEGRATION.md`, `LIZARDMEN-CENSUS.md`, `PLAN-POLITICS.md` (a draft, not built), the master scopes
  in `core/region/*-SCOPE.md` (mercenaries, monastery network, relics, espionage, contraband and law, bandits,
  convoys, the west rift, the continental census), `LORE.md` (the Prismarchy, l. 587-618; the guilds, l. 560).
- Godot society code: `krator/sim/ksim_world_polities.gd`, `ksim_governance.gd` (a `PRISMARCHY_SEAT` archetype,
  defined but attached to nothing), `ksim_polity_hud.gd`, `krator/news.gd` (KNews, wired only to Skywatch),
  `krator/crime.gd`, `krator/unrest.gd`. **The Godot layer does not read `XAN_TUNE` yet.**

**Who else works here.** Antigravity is fixing Oidong and Xanadu and doing region-master work there now. Before
starting, agree with the owner who holds what (section 3, D0), so two masters never edit the same files.

### 2a. What Antigravity left (surveyed 2026-12-03, Antigravity out for the week)

**Committed and merged; nothing uncommitted.** No checkout holds uncommitted work under `openworld/oidong-highrift`,
`openworld/xanadu-oidong-highrift`, `godot/oidong*` or `godot/xanadu*` (only `.uid` sidecars in `krator-batteredisle`
and `bowl-site-plans-ed1578`; `krator-stage8`'s staged files are Integration 2's merge). No stash touches them.
- `claude/oidong-godot` (to 04cf93076) is wholly in `godot-unity` (merge 82ab6f8ac): the Godot-native valley, the
  Longsong monastery M1-M6, its economy and closed ledger, the Cham festival, fealty and esteem gifts, the Prismatic
  Orders, the Radio Room, `KSimGovernance` and the polity HUD.
- `claude/esper-godot` (Antigravity worked in `bowl-site-plans-ed1578`): the Longsong hero kits wired, Gihon's hollow
  citadel buildings stood in, the 30 m tree-free ring round the monastery, the Hall of Hours dressed (07e6c3fbf,
  abe6e5afc). On `origin/godot-unity` (716f2122d), **not yet on local `godot-unity`**.
- The sphere itself (d106313d4 → e66df4716: the 6-then-7-polygon slice, the [T] tuner, KCOAST shores pre-baked, flora,
  lazy subregion GLBs, Stage 8's Xanadu fixes): in `godot-unity`.
- Erehwon's benchmark place started: `settlements/xanadu/tools/bake_erehwon_station.py`, `lay_erewhon.js`, the bake in
  `godot/data/erehwon-vale/` (Oidong's station-ring format), `godot/erehwon_vale/ev_flora.gd`. **No scene yet**
  (`erehwon_vale.tscn` is step 3 of its plan, unbuilt).

**Plans in flight, not built** (copied to `openworld/xanadu-sphere/ref/`):
- `erehwon-grand-capital-plan.md`: the owner's answers of 2026-12-03 (lake warm and low at -520 m; a lakeside vista of
  the Pleasure Dome isle with a tall Atitlán cone on the far shore; an 80 m acropolis; a walled citadel; 35,000 in the
  city now, about 85,000 with the lake ring; the Caves of Ice moved out to their own dungeon site) and phases E1-E6.
  Two questions open: D11 below.
- `erehwon-benchmark-plan.md`: Erehwon as a 1 km = 1 km place on Oidong's stack (flora library export, station ground,
  `erehwon_vale.tscn`).

**Open faults Antigravity named** (its pass report, in the shared notes folder `antigravity-1203/`):
- the Hall of Hours' drum stays black above the lit wall band (interior lighting, or re-export the case with a ceiling);
- grid lines in the bare ground where grass hasn't loaded (source not found; may show in play where grass is thin);
- `xanadu-citadel.glb`'s courtyard buildings are hollow (room-plan data missing from the pack's export; probably the
  chancellor, vizier and envoys too): re-export with the interiors bundle (`tools/kit_surface_probe.gd` checks it).
  Blocks Erehwon's palace precinct (E1) and Gihon's real buildings;
- 1,801 of 1,921 garments per body unbuilt in that checkout (git-ignored output, rule 10.1);
- the Erehwon cone and caldera owed as a scale-model edit (to the map-edit queue).

**Research Antigravity wrote the same day** (read-only audits of `gemini-garments`, in `antigravity-1203/`):
`pilgrimage_diplomacy_audit.md` (for 04: the Godot polity graph lacks the scope's diplomatic players, and its treaty
words don't match the locked `SIM.treaty` kinds), `bandits_screamers_mercs_audit.md` (04), `war_camps_audit.md` (05),
`ruins_dungeons_audit.md` (07).

## 3. Decisions to settle with the owner first

Proposed defaults in brackets; the master takes them if the owner doesn't say otherwise.

- **D0. Who is master:** this session, Antigravity, or this session with Antigravity as the Oidong sub-session?
  [This session masters the sphere; Antigravity keeps Oidong/High Rift and the Longsong monastery as its own area
  and hands in through integration.]
  **Answered 2026-12-03 (owner): a new Claude session masters the sphere.** Antigravity is out for the week, so
  Oidong and High Rift are this master's too for now; find what Antigravity left in flight before touching them, and
  hand it back if Antigravity resumes.
- **D1. The sphere's extent for this stage:** the 7-polygon export includes the Catch and High Rift. [Build to full
  depth: Xanadu, the Opal valley, the lake, the provinces, Oidong (already deep), Godshearth and the Twins. Keep the
  Catch and High Rift at today's coarse level as the border with the next stages.]
- **D2. Population:** 152,000 (`CONTINENTAL-SCOPE.md:177`) or ~350,000 (`XAN_TUNE`, 348,710 fed in X0). [`XAN_TUNE`:
  it is built and tested; fix the continental figure.]
- **D3. Lizardmen:** 92,500 (continental, "LOCKED") or 74,500 (`LIZARDMEN-CENSUS.md:41`). [The census, which has the
  war bands.]
- **D4. Strongbow:** 3,500 / 4,000 / 7,000, and Godot's `TRIBAL_CONFEDERACY` against the docs' "the Sultan's".
  [4,000, the Sultan's, with its own muster court.]
- **D5. Theodiga:** a separate "Conclave" country in Godot or the Sultanate's Vale seat (P2) in the docs. [The Vale
  seat.]
- **D6. Esper, Solta, Mantis:** Godot puts them under the Sultanate; the census puts Solta in Jabal and Mantis with
  Iziz. [Follow the census; they are outside the sphere.]
- **D7. The Mint:** Erehwon's citadel (`PROPOSAL-XANADU.md` §3a) or Gihon (SITES, the contraband scope). [Gihon.]
- **D8. Pins:** Erehwon 841,1517 / 841,1507.9 / 805,1516; West Watch Fort 818,1531 / 818,1554; Grēṭ-Āil 852,1492 /
  845,1504 / 846,1508.7; White Gills 1015,1430 (stale 1035,1535 in places). [The scale model's current pins win;
  the map-edit session lists the mismatches and fixes the docs.]
- **D9. The polity's name:** "Sultanate of the Two Horns" (`CONTINENTAL-SCOPE.md:415`) while the Two Horns are a
  merchant house elsewhere. [The Sultanate of Xanadu; the Two Horns stay a house.]
- **D10. Ground pipeline:** the export pipeline (`world_stream.gd`, STACK-PLAN's XP1/XP4/XP5) or the Godot-native ring
  lineage (`eh_region_ground.gd`, as the Eastern Highlands). [Native rings for the ground, with `world_stream`'s
  floating origin added (the sphere is over 1,000 km across); towns and kit packs as exported places.]
  *Master's note (2026-12-03):* Erehwon's station bake (`godot/data/erehwon-vale/`, Oidong's ring format) already
  exists; under the default it becomes the town's own bake blended into the sphere's rings (01 step 2), not a third
  ground lineage.
- **D11. Erehwon's grand-capital plan** (Antigravity's, the owner's answers of 2026-12-03; section 2a). Take it on as
  02's Erehwon work, with 01 doing its ground (E2)? [Yes. The citadel pack's re-export (E1) goes first.] And its two
  open questions:
  - **D11a. The far cone:** a new named peak on the north shore at about 15-19 km, or move Mount Abora in from 34.5 km?
    [A new peak: Abora is pinned and named across the docs. Owed as a scale-model edit.]
  - **D11b. The Caves of Ice:** Mount Kubla's west flank, about 6 km west of the city, or in sight of the Pleasure
    Dome on the isle's side? [Kubla's west flank: the lore's cold air sinking down a lava tube; 07 builds it.]
  - The census: the city's 35,000 and the ring's ~85,000 must agree with `XAN_TUNE`'s rows (03 reconciles them; a
    change to the tune is the Sim master's).

Record each answer in this section, dated.

### Answers (the owner, 2026-12-03, over Remote Control to the coordinator, relayed verbatim)

> "1. Agree / 2. 350k for economy purposes, but we may need to scale back the number of actual npcs for practicality
> and performance reasons / 3 higher number how about 100k, since we have new western settlements / 4 7k total pop. It
> is a city under the sultan / 5. Vale seat. Theocratic city govt under the Sultan, like Qiblai. / 6. Correct, none of
> these are the sultanate / 7 gihon / 8. Current pins win, but do sanity check / 9 sultanate of xanadu; two horns are
> merchant house / D10 and 11 agree all except move abora closer"

| # | Settled | Who carries it |
|---|---|---|
| D1 | The default: full depth for Xanadu, Opal, the lake, the provinces, Godshearth, the Twins; Oidong joined as it is; the Catch and High Rift coarse | 01 |
| D2 | **350,000 in the economy** (`XAN_TUNE`). Embodied NPCs may be far fewer for performance: 03's level-of-detail tiers carry it (bodies near, rows far). Fix `CONTINENTAL-SCOPE.md:177` | 03; the Sim master (the continental figure) |
| D3 | **About 100,000 lizardmen**, for the new western settlements (neither 92,500 nor 74,500). `LIZARDMEN-CENSUS.md` and `lz-tune.js` to be updated | the Sim master (09 ask); 05 plans on 100,000 |
| D4 | **Strongbow: 7,000 in all, a city under the Sultan** (not `TRIBAL_CONFEDERACY`); its muster court stays (the default, not contradicted) | 04 (polity records); the Sim master (the tune) |
| D5 | **Theodiga: the Vale seat, a theocratic city government under the Sultan, as Qiblai** (no separate Conclave country) | 04 |
| D6 | Esper, Solta and Mantis are **not** the Sultanate's | 04 (`ksim_world_polities.gd`) |
| D7 | The Mint is at **Gihon** | 04; 02 |
| D8 | **The scale model's current pins win, after a sanity check** (each pin on its site: land not lake, slope, in its province, near its road; the stale copies listed) | the master runs the check; the map-edit session fixes what fails and the docs |
| D9 | **The Sultanate of Xanadu**; the Two Horns are a merchant house | 04; fix `CONTINENTAL-SCOPE.md:415` |
| D10 | The default: native rings (the Eastern Highlands' lineage) with `world_stream`'s floating origin; Erehwon's station bake blended in as its own ground; towns and kit packs as exported places | 01 |
| D11 | The default: Antigravity's grand-capital plan is 02's Erehwon work, 01 doing its ground; the citadel pack re-exported first | 02, 01 |
| D11a | **Move Mount Abora closer** (from 34.5 km to about 15-19 km on the city's axis, behind the Pleasure Dome isle), not a new peak | a scale-model edit, proposed to the map-edit session (09) |
| D11a′ | **"Do A"** (the owner, 2026-12-03, relayed by the coordinator). The map-edit session found that 15-19 km due north of Erehwon is Grēṭ-Āil's long isle (px 834-856 × 1496-1503, crest -220 m), not the north shore, which lies at about 33-36 km where Abora stood; Abora was only in `bake_erehwon_station.py`'s `CONES`, not on the model. So **the long isle becomes Mount Abora, an island cone about 3,000 m over the lake**, with the Azure Dream's cove kept on its south flank and Grēṭ-Āil's town keeping its seat. The north-shore Abora in `CONES` is dropped | the map-edit session (the edit); 01 (the station bake's `CONES` follows the model) |
| D11b | The default: the Caves of Ice on Mount Kubla's west flank, about 6 km west of the city | 07 |
| D12 | **Travel** (the owner, 2026-12-03, relayed by the coordinator): "'fast travel' = speeding up the game clock +/- hitching a ride on a ship or other transport"; "player can set clock with multiple levels of speed, like kenshi"; "there is no instant teleport travel except maybe a high level relic". So: one shared clock control every open-world scene takes (`godot/krator/game_clock.gd`, beside KGameMode): pause, normal and faster steps on keys and a HUD row, the world (sim, needs, news, encounters by hour and cell) run at the level set, an encounter, an arrival or an event of note dropping it back to normal or pausing it (the player's option); rides as an option (the lake ferry first, on `core/simulation/ride`'s KRide), their encounters the transport's own (a ship's from the water); no teleport, and a relic's teleport only as a hook that is off and not built. The steps, the fight's cap, the drop-back and the clock's rate go to the Sim master as proposed numbers behind switches. The pacing target (the owner, the same day, relayed): travel between settlements should feel like Kenshi's, with movement speed "fudged" if needed; a top runner there makes about 26-27 km/h. The defaults until the Sim master signs them off, all in one place (`godot/krator/game_pace.gd`, KGamePace): a game day in 48 real minutes; pause / 1x / 2x / 5x; an overland run shaped by athletics and load. Then ONE PACE (the owner, 2026-12-04; the Sim master 3d7908894): walk 1.9, run base 4.4 within 3.3-5.5, the trudge 1.1 under 3.3; the same speeds a body has in a scene (KPartyMember, KFightBody), compression 1:30 far out. Needs, encounter odds and news run on game time only. Run by default (the owner, 2026-12-04: "Yes run by default"): the party runs everywhere at the registry's run pace, in towns too; walking is the player's toggle (R for the selected characters, a HUD button for the whole party); a load past the limit forces a trudge whatever the toggle says; in a fight the combat code's own speeds apply. Why: at a 48-minute day, 1 km at a walk costs about 6 game hours, and at a run about 1.4. Road encounters are by region danger (the owner, 2026-12-03): no flat rate, the Sim master's rule (06's twin signed off, a2e2030d6; on). A ride's vessel is the place's own (the owner, 2026-12-04: the ferry should be Xanadui watercraft in the real thing; the Dalab barge only stands in) | 06 (built: HANDOFF-06.md); the Sim master (the numbers); 04 (the relic, as an item) |

## 4. The sub-sessions

Each has a handout in this folder. Start them in the order of section 5; brief each from its handout plus the
design docs it lists (the architecture doc's section 2 rule). Each hands back to this master, never straight to
integration.

| # | Handout | Owns | Main dependency |
|---|---|---|---|
| 01 | `01-TERRAIN-WORLD.md` | The ground, water, trails, the town table, streaming, the floating origin | the map-edit session for model edits |
| 02 | `02-SETTLEMENTS.md` | The towns at 1:1 in the world: Erehwon, the lake towns, Qiblai, Gihon, the provinces' places; interiors | 01's town table |
| 03 | `03-EMBODIED-SIM.md` | Skywatch-grade embodiment across the sphere, with level of detail by distance | the Sim master's shared sim |
| 04 | `04-SOCIETY-POLITICS.md` | Xanadu's governance, guilds and houses, crime and law, news, diplomacy, mercenaries, pilgrimages, the History Monks, as data on the shared sim | the Sim master (rules), 03 |
| 05 | `05-LIZARDMEN-RAIDS.md` | The semi-abstract lizardmen polity, war bands, the Marches' forts, raids both ways | 04, 06 |
| 06 | `06-PARTY-COMBAT-MODES.md` | The dev/game toggle, the party in the open world, combat and hazards, ventures | the Sim master's combat sub-session |
| 07 | `07-RUINS-DUNGEONS.md` | Basic ruin and dungeon exploration, relics | 06 |
| 08 | `08-ECOLOGY-WEATHER.md` | Fauna and the ecosystem, the Stalkers of the Catch, weather and its effects | the Sim master's hazards sub-session |
| 09 | `09-CONTENT-ASKS.md` | Not a sub-session: the master's running list of asks to the domain sessions (audio, props, furniture, outfits, animations, textures, model edits) | |

Two **domain sessions** the sphere depends on have first handouts here too, though they serve every region and are not
under this master: `10-SIM-MASTER.md` and `11-AUDIO-DESIGN.md`.

**The domain sessions are not under this master.** Sim rules belong to the Sim master; clips to animations; cues to
audio; pieces and seats to props; the scale model to the map-edit session (architecture doc, section 2). This master
and its sub-sessions *propose* to them and *wire in* what they hand back. A mechanic a sub-session invents while
exploring goes ahead on its branch and is handed to the Sim master as a proposed mechanic (section 2c there).

## 5. Order of work (milestones)

| Milestone | What | Sub-sessions | Done when |
|---|---|---|---|
| **X1. Ground** | The sphere streams at settlement grade from Erehwon to the Opal valley; the lake and rivers; trails; the floating origin | 01 | `xanadu_sphere_open_test.gd` green (no seam steps, water falls all the way, collision under every town, at most N chunks held); GPU perf probe ≥ 50 fps on the RTX lane at the four route stops; shots inspected |
| **X2. Towns** | Erehwon, the 20 lake towns, Qiblai, Theodiga, Gihon, Strongbow, Kirstabal, Lāiṭwāl, Thalaba, Phēr, Strongwall, the Marches' forts mounted as you approach; the citadel's interiors (STACK-PLAN XP2) | 02 | every town in the town table mounts within its radius; Gate 5 for the citadel; no untextured surface (GODOT-LOOK) |
| **X3. Game mode** | The dev/game toggle; the party walks, rides and fights anywhere in the sphere | 06 | `xanadu_party_test.gd`; switching modes keeps the world and the sim untouched |
| **X4. Life** | The embodied sim near the player, abstract far away; caravans and barges on the roads and the lake; pilgrims | 03 | ledger residual 0 after a replayed week; 0 box NPCs; the peer check (the Sim master's) passes for every Xanadu settlement |
| **X5. Society** | Governance, dues and the Treasury, guilds and houses, crime and law, news and diplomacy, mercenaries, the History Monks | 04 | `XAN_TUNE` read by Godot (one table, both runtimes: the parity test); a replayed season with decrees, a crime and its trial, a news item that travels |
| **X6. Frontier** | Lizardmen war bands; raids on the Marches and back; captives, ransoms, bounties | 05, 06 | a sim-rolled raid hands to the party when the player is near (Esper's pattern); raids recorded both ways in the ledger |
| **X7. Wild** | Fauna and food webs, the Stalkers on the Catch's rim, weather with effects on travel, crops and fights; ruins and dungeons | 07, 08 | the ecology test (populations stay in their bands over a replayed year); a dungeon run in the Party Yard and one in the world |
| **X8. Fleshed out** | Audio wired throughout, props and furniture in every interior that matters, animations for every action, the last textures | 09's asks landed | the content checks of rule 10.5 green for the sphere; the owner's walk-through |

X1-X3 come first and in that order. X4-X7 can overlap once X3 is in.

## 6. How this master works

- **One branch line.** Sub-sessions branch from the current `main` (after the godot-unity merge), each in its own
  worktree, and hand back to the master; the master hands finished milestones to integration in small waves (rule
  10.2).
- **Tests first-class.** Every mechanic gets a headless test with a negative; every look gets GPU shots on a lane,
  inspected (`godot-worldbuilding` skill, its verification loop). Never call a look done from a headless run.
- **Knowledge sweep at each hand-off** (architecture doc, section 8): tips, pitfalls and bugs into
  `.claude/skills/godot-worldbuilding/` (and its `.agents/` and `.codex/` copies), the area's `KNOWN_ISSUES.md`.
- **Report to the coordinator** one line per milestone, plus any decision for the owner as one question.
- **Read first, every session:** `godot/CLAUDE.md`, `.claude/skills/godot-worldbuilding/SKILL.md` and
  `references/pitfalls.md` (sections 9, 14, 17, 18, 19 especially), `GODOT-PLAN.md` (Phase 5, Phase 7, M7-M9, section
  6 rules), `godot/CHECKLIST.md`, `GODOT-LOOK-PLAN.md`, `VISUAL-BAR.md`.
