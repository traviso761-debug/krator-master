# 3D Hero Setpieces, Props, Fauna & Animation Requests (`godot/data/ASSETS-NEEDED.md`)

Companion queue to `core/materials/PROMPTS-NEEDED.md` tracking **net-new** Meshy/3D props, hero station rigs, fauna clip packs, and humanoid animation loops owed after wiring all existing repo GLBs across R0–R2 and scoping upcoming Labyrinth / South Rift / East Rift Frontier scenes.

---

## A. Hero Setpieces (`tools/` & `godot/data/`)

**Delivered 2026-12-07** (`godot/tools/build_xanadu_frontier_assets.py` -> `godot/data/stations/xanadu_frontier/<id>.glb`, every one an
animated `KratorHeroStationRig` station passing `audit_station_16_phases_connected` and `assert_glb_100pct_pbr`; test
`godot/tests/xanadu_frontier_assets_test.gd`). Placed: the balloon on Strongbow's `NockBalloonPad`, the pump & still between
Qiblai's derrick rows, the kiln in Lightwall's Glassworks & Assay Hall, the crane on Gihon's Lake Gate quay, the toll gate in
the `dalab` world placements. Pivot names differ from the specs where the rig needs a motion token: `Pivot_WalkBeamTilt`,
`Pivot_KilnFireboxDoor` (+ `Pivot_AnnealingCounterweightBlock`), `Pivot_GateBeamTilt` (+ `Pivot_PortcullisPullRope`),
`Pivot_MastTurretYaw` (the jib rides the slewing mast) and `Pivot_TreadWheel`; `Pivot_BasketSway` swings the boarding ladder
and ballast, as the moored basket rests on the pad. Still open: Kirstabal's harbour has no crane placed, and the toll gate has
no Firebliss / Copper Glacier / Barricade placement of its own (those scenes take stations through the biome testbed).

| ID | Target Scene(s) | Summary & Functional Anchors | Dimensions & Collider Contract |
|---|---|---|---|
| `strongbow_nock_balloon_rig` | `godot/strongbow.tscn` (`Z5` Nock Landing Pad) | Moored hot-air signal balloon of stitched saffron & azure oiled silk, timber/wicker observation basket, brass pressurized oil-burner rig, 4 guy-rope mooring cleats. Child pivots: `Pivot_BurnerFlame`, `Pivot_BasketSway`. | `7.5 m` dia × `11.5 m` H; volumetric `BoxShape3D` basket (`2.2 x 1.8 x 2.2 m`) + `0` trimesh. |
| `qiblai_oilfield_pump_and_still` | `godot/qiblai.tscn` (West Gate Oilfield) | Multi-node rig (`KratorHeroStationRig`): brick-and-slate bitumen boiling firebox (`PitchStillVat`), copper condenser coil, timber A-frame walking-beam pump (`Pivot_WalkBeam` nodding cycle). | `6.4 x 4.2 x 7.5 m`; `BoxShape3D` base (`6.2 x 3.6 x 4.0 m`). |
| `lightwall_moonglass_kiln` | `godot/lightwall.tscn` (Glazier Glassworks & Assay Hall) | Arched alabaster & basalt annealing oven with glowing amber furnace mouth, wrought-iron blowpipe rack, moonglass pane annealing bed (`Pivot_KilnDoor`, `Slot_GlowBatch`). | `4.2 x 3.0 x 3.2 m`; `BoxShape3D` (`4.0 x 3.0 x 2.8 m`). |
| `frontier_barricade_toll_gate` | Eastern Firebliss / Copper Glacier / Barricade | Heavy basalt-and-log split portcullis gatehouse (`Pivot_GateBeam`, `Pivot_Brazier`), spiked timber chevaux-de-frise wing wings, Dalab customs booth table. | `12.0 x 4.6 x 6.4 m`; dual pillar `BoxShape3D` + raised center clearance `4.2 m`. |
| `gihon_opal_barge_wharf_crane` | `godot/gihon.tscn`, Kirstabal harbor | Waterfront oak-and-bronze treadmill dock crane (`Pivot_Mast`, `Pivot_BoomJib`, `Slot_CargoSling`) straddling Lower Lake masonry quays. | `4.5 x 5.2 x 7.8 m`; `BoxShape3D` base plinth (`4.2 x 4.2 x 2.6 m`). |

### Paste-Ready Meshy Prompts (Hero Setpieces)

#### 1. `strongbow_nock_balloon_rig`
```
Game-ready low-poly stylized realism 3D prop on a flat stone mooring deck: an ornate pre-industrial mountain reconnaissance hot-air balloon moored at rest on guy ropes, inflated ovoid envelope of alternating ochre-gold and cobalt-blue quilted silk panels with brass Meridian grommet bands, woven cane-and-cedar gondola basket below suspended on hemp rigging lines, heavy riveted bronze pressure-oil burner mounted on four iron struts above the basket rim, matte textured fabrics and tarnished metal, grounded base at y=0, clean quad topology, PBR textures, no floating parts.
```

#### 2. `qiblai_oilfield_pump_and_still`
```
Game-ready 3D industrial folk machine: an antique mountain oilfield timber walking-beam pump connected beside a brick-and-slate bitumen pitch distillation still, weathered cedar A-frame trestle supporting a counterweighted oak rocking beam with forged iron horsehead and sucker rod, squat stone firebox furnace with copper goose-neck condenser pipe dripping into a banded wooden pitch vat, soot-darkened mortar and oiled timber, centered at y=0, clean modular sub-parts, PBR textures.
```

#### 3. `lightwall_moonglass_kiln`
```
Game-ready 3D artisan workshop station: a stepped dark-basalt and carved alabaster Glazier glassmaking & moonglass annealing kiln, arched brick glory-hole furnace mouth fitted with a hinged bronze inspection shutter, attached long flat brick annealing lehr tunnel with cool opalescent frosted glass sheets resting inside, adjacent iron tool rest holding blowpipes and marvering slab, matte stone and warm fire-brick PBR textures, centered on y=0.
```

---

## B. Props, Containers & Fauna Clips

**Delivered 2026-12-07.** `lightwall_lapidary_wheel` is a station (`Pivot_Flywheel`, `Pivot_Treadle`, `Pivot_LapWheelShaft`) in
Lightwall's Assay Hall; `gihon_mint_qud_trays` and `marches_matchlock_rack` are the roots `Gihon_MintQudCountingTrays` and
`Marches_MatchlockArmoryRack` of `godot/data/props/world/xanadu_frontier_props_kit.glb` (Gihon's Mint; the Mint guard and every
March post's watch hall). `fauna_clips/pack-glyptodont.glb` is `python3 godot/tools/fauna_clips.py pack-glyptodont` (the horse
donor slowed, the shell's trunk turn and the legs' swing damped): `m2m/walk`, `trot`, `idle`, `idle_graze`, `halt_kneel` beside
the six shared clips; the caravan spawner moves the glyptodont on `m2m/walk` and idles it on `m2m/idle_graze`.

| ID | Target Scene(s) | Spec |
|---|---|---|
| `gihon_mint_qud_trays` | `godot/gihon.tscn` (`SultansMintAndFifthHall`) | Stacked cedar counting trays filled with square/hex stamped brass & silver *qud* coins + ingot barrow (`1.6 x 1.2 x 0.9 m`). |
| `lightwall_lapidary_wheel` | `godot/lightwall.tscn` (Assay Hall / Stair Foot) | Treadle-driven hardwood lapidary grinding table (`Pivot_Flywheel`) with water drip-gourd & rough black opal specimen trays (`1.4 x 1.1 x 1.2 m`). |
| `marches_matchlock_rack` | `godot/xanadu_march_post.tscn`, `godot/gihon.tscn` | Slotted oak armory rack holding 6 matchlock muskets, Y-forked firing rests, leather powder flasks (`2.2 x 0.7 x 1.5 m`). |
| `fauna_clips/glyptodont.glb` | `godot/data/vehicles/fauna_clips/`, `godot/erewhon/`, `godot/xanadu_rift.tscn` | Dedicated standalone donor animation pack (`walk`, `idle`, `idle_graze`, `trot`, `halt_kneel`) mapped cleanly to the `pack-glyptodont` rig in `fauna_rigged.glb` so heavy dome-carapace stride weight matches trailer hitch motion. |

---

## C. Humanoid & Mounted Animation Clips (`core/charactermodels/donors/anims/`)

Existing `actions_0..7.glb`, `social_0..1.glb`, `fight_0..2.glb`, and `idles_0..1.glb` cover standard walking, sitting, sleeping (`Sleep Normally`, `Sit Lie Bed`), crate/bucket carrying, bows, fighting, and Highland games. Author the **6 remaining civic/occupation loops** matching donor skeleton `01a125d2-135e-7787-813b-846e3515f442`:

1. **`WalkClockwiseSpinPrayerWheel`** (loop `2.4 s`, upper-body additive or full gait): Steady walking stride at `1.2 m/s` while extending the right forearm outward every cycle in a palm-down push/spin swipe at chest height (`~1.25 m`) for Qiblai & Grēṭ-Āil *Kora* circuits.
2. **`CoinPressStrikeAndWeigh`** (loop `3.6 s`, stationary): Stands facing front, pulls a heavy overhead flywheel/screw lever downward with both hands, pauses to inspect & lift a small stamped disk onto a left-side balance pan.
3. **`CapstanWinchCrank`** (loop `2.8 s`, stationary): Two-handed circular hand-over-hand capstan bar or vertical winch crank push with torso lean (`Strongbow` lift stations, `Chimes` gorge hoist, `Ledge` winch).
4. **`MatchlockAimAndVolley`** (`AimIdle` loop `2.0 s` + `Reload` + `FireRecoil` `1.2 s`): Two-handed matchlock/arquebus level aim braced against right shoulder with subtle slow-match trigger finger readiness (`Gihon` / `Marches` `hired_musketeer`).
5. **`LapidaryTreadlePolish`** (loop `2.2 s`, seated): Seated slightly forward on stool, alternating foot pedal rock + gentle two-handed rotational polishing motion at waist height (`Lāiṭwāl` glassworks & jewelers).
6. **`MountRideWalkAndCanter`** (`RideIdle`, `RideWalk`, `RideTrot`, loop `1.8 s`): Straddle mount posture aligned with `bactrian-camel`, `horse`, `fc_jarnhold_highland_garron`, and `dalab-lizard` saddle offsets in `fauna_rigged.glb`.
