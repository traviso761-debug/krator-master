# Xanadu sphere 02: the towns at 1:1 in the world

A sub-session of the Xanadu sphere master (`00-MASTER.md`). Milestone **X2**. Waits on 01's town table.

## Goal

Every place in the town table mounts at 1:1 as the player approaches, built from the kits and the existing scenes,
with interiors where people live and work. No place is a stand-in box; no surface is untextured (GODOT-LOOK).

## What exists

- **Godot scenes:** `godot/erewhon.gd` + `erewhon/er_*.gd` (citadel, Pleasure Dome, Bay Islet, caravanserai, works,
  a sim layer), `qiblai.gd` + `qiblai/qb_city.gd`, `qb_sim.gd`, `gihon.gd`, `strongbow.gd`, `lightwall.gd`
  (Lāiṭwāl), `xanadu_march_post.gd` (the Marches' forts, Strongwall), `xanadu_lake_town.gd` (all 20 lake towns from
  one parameterised scene, `towns.json`), `oidong.gd` (Longsong and the hamlets).
- **No Godot scene yet:** Theodiga (JS built: `settlements/theodiga`, `kits/ancients` `theodiga-today`), Kirstabal,
  Phēr, Thalaba, Viridian, Ōpal-Phōrḍ and the Iridescent, the Tempest, the Beacon, the Flashing Eye, the Azure Dream
  (blueprints and sheets; single hero GLBs in Godot).
- **Kits:** `kits/xanadu` (packed as `xanadu`, `xanadu-scrap`; `kits/qiblai` as `qiblai`; `tools/kit_pack.py`),
  `kits/tents`, `kits/construction`, `kits/tungang`, core/hamlet's and core/camp's `xanadu` rows.
- **Plans:** `settlements/xanadu/BUILD-PLAN.md` (A6, A10 open), `BUILD-OUT.md` wave E (Erewhon to its new site and
  onto core/city), `STACK-PLAN.md` XP1-XP6 (exports, the citadel's interiors and Gate 5, surfaces, the six province
  regions, the interiors rollout).

## Owns

Mounting each place into the open world (02 writes the mount, 01 owns the ground under it); the scenes for the places
that have none; per-town identity for the lake towns; interiors (the citadel's blueprint rooms through `KInteriorsLight`,
the kit's room sets `kits/interiors/sets/{xanadu,xanadu-citadel,xanadu-lake,xanadu-scrap,qiblai}.js` ported).

## Steps

1. **Mount what exists.** Erehwon, Qiblai, Gihon, Strongbow, Lāiṭwāl, the forts and the lake towns into the open world
   from the town table: on a worker thread as EH's `_start_town` / `_build_town_job` / `_finish_town`, seats from
   the ground bake, no pop-in inside the mount radius.
2. **Erewhon on its site.** Settle with the master whether wave E (re-seat at 841,1517 or the D8 pin, onto core/city)
   happens before the mount. It decides where everything in Erehwon sits.
3. **The citadel's interiors** (STACK-PLAN XP2): `interiors.json` v2 from `XACITR` (163 rooms, 851 windows, 50 lamps),
   `KInteriorsLight`, Gate 5 with the oculus probe. This replaces the procedural pavilions in
   `godot/xanadu/xa_interior_builder.gd`.
4. **The missing scenes,** by the master's priority. Suggested: Theodiga (the Vale seat; its sealed levels are 07's
   dungeon), Kirstabal (the barge port), Phēr and Thalaba (the north shore), then the six orders' houses (04 needs
   them for the Prismarchy).
5. **Lake towns with identity:** each of the 20 its own layout seed, trades and landmark from `settlements/xanadu-lake/`
   per-town folders, still one host scene.
6. **The provinces' countryside** (XP5): the six province regions cut and placed once, with the held sites (mines,
   the Marches' forts, countryside samples).
7. **Furnish:** every interior a citizen of 03 uses (home, workshop, temple, inn) furnished from the catalog through
   `KFURN` (indexed batch); measured against section 5's table so 03's sitters sit.

## Done when

Every town in the table mounts inside its radius with no gap or float (a test walks the table); Gate 5 passes for the
citadel; the GODOT-LOOK check finds no untextured surface on the route; shots at the three hours inspected.

## Hands to

03: every bed, workplace, stall and seat with its id (the embodied sim needs them). 09: missing furniture, props and
textures. The master: the knowledge sweep.
