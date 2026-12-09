# The Rift war: Lizardmen and Xanadu war props (scope, 2026-12-07)

This scope covers the war gear of both sides of the Rift. On one side are the Lizardmen (LORE.md §6.20,
`kits/lizardmen/DESIGN.md`). On the other are the Sultanate's frontier: Strongwall and its assay fort, the Marches and their
posts, the House of the Tempest, the Golden Tears' escorts, and the Flashing Eye's scouts. It lists only what does not exist
yet. The inventory it was checked against is in section 5.

The two sides are opposites. Their gear should show it.

| | Lizardmen | Xanadu |
|---|---|---|
| Metal | bronze, never iron; black and oxblood lacquer; bone, reed, cane, hide | steel, bronze guns, brass, lacquer and silk |
| Signals | **none**: no banners, drums, horns, gongs or fires. They coordinate in silence (the Interpreters "remember" the plan) | banners turned to their monastery, drums, horns, the mirror line, beacons |
| Captives | none: the dead of both sides are butchered for hide and bone | ransom, prisoners, the dead buried |
| Relics | Ancient relics used fumblingly, "almost making sense" | Ancient salvage licensed by the Rare Devisers |
| Counts and marks | odd counts; one deliberate flaw in every band (the Lie); the squared spiral; caste-sized gear (×1.25 a caste) | the eight-spoked wheel; the Prismarchy's colours |
| Why they fight | raids for livestock, tools and valuables; the tunnel wars; fury when a reliquary is touched | the Decree forbids the clergy war-making; the Violet Storm only chases raids; the Sultan's garrison and hired guns hold the line |

Ids are `lzw_` for the Lizardmen and `xw_` for Xanadu. Hand props are palm-centred in `pieces/props/`, registered in
`godot_native_props.json`, and bound in both `activities.json` twins. Stations go on `KratorHeroStationRig` and are built
like `godot/tools/build_xanadu_frontier_assets.py`. `FURN` pieces go in the catalog's lizardmen and xanadu files and are
wired into `kits/interiors`. Cargo follows `godot/krator/CARGO.md`.

## 1. War activities (both sides; prerequisite)

`activities.json` has 176 activities and none of them is about combat. Add these keys, each with a clip and prop binding:
- `DRILL`, `GUARD`, `PATROL`, `SPAR` and `ARCHERY`
- `SIGNAL` (Xanadu only)
- `RAID_DRIVE`: driving off livestock
- `CHASE_RAID`: the Violet Storm's one licensed sortie
- `FIELD_TREAT`
- `BUTCHER_FALLEN` (Lizardmen only; off-screen or by implication, never shown in close-up)
- `MEND_ARMS`
- `SAP`: tunnel digging and countermining

Without these keys, every prop below is idle.

## 2. Lizardmen

### 2.1 Fits (tiers)

The native set has 10 tiers. `core/charactermodels/data/peoples.json` and its Godot twin still have 6. Bring the four
missing ones across (`calamine_crucible_founder`, `atlatl_dart_skirmisher`, `ge_halberd_phalanx`,
`jade_jian_reborn_champion`). New tiers:

| Tier | Caste | Pieces |
|---|---|---|
| `interpreter_war_seer` | Interpreter (3.03 m) | spiral-pupil crest, bronze coil collar, a turned-stele pectoral. The war's "general" who carries no weapon: it remembers |
| `bulwark_breacher` | Bulwark (3.80 m) | overlapping bronze-and-carapace slabs, a ram harness, horn tusk guards |
| `tunnel_sapper` | Maker (1.53 m) | close-fitting bone lamellae, a reed knee pad, a bronze pick on the back. The tunnel wars |
| `raid_drover` | Drover (1.92 m) | light lamellar, a catch-pole, a coil of rawhide. Steals livestock |
| `tender_field_carrier` | Tender (1.22 m) | a woven carrying frame for the fallen (who are kin reborn: carried home, not left) |

The fits builder is editing peoples.json today (the Xanadu guilds), so do this pass after that work is in.

### 2.2 Hand props (`lzw_`)

| Id | What | Binding |
|---|---|---|
| `lzw_bronze_ji` | a halberd: spear tip and crescent blade on one haft (the rack holds ge and ji, and only the ge exists) | DRILL, GUARD |
| `lzw_bulwark_ram_log` | a bronze-shod log with odd-count grips, two-handed (`support`) | the breach |
| `lzw_catch_pole` | a reed pole with a rawhide noose, for livestock | RAID_DRIVE |
| `lzw_bronze_bolas` | three weights (odd), one cast deliberately wrong | RAID_DRIVE |
| `lzw_tunnel_pick` | a short bronze pick with a lacquered haft | SAP |
| `lzw_tunnel_pavise` | a low, wide carapace shield for crouching in a gallery | SAP, GUARD |
| `lzw_relic_club` | an Ancient object lashed with bronze bands and reed and carried as a weapon: a dead hand-tool's housing, a length of conduit | "almost making sense"; GUARD |
| `lzw_coil_rod` | the Interpreter's spiral-headed bronze rod. It does not point or signal; the seer holds it while remembering | idle (the seer's stillness) |
| `lzw_flaying_cleaver` | a wide bronze cleaver | BUTCHER_FALLEN |
| `lzw_lacquer_wound_pot` | a pot of black lacquer and a bone spatula, to seal wounds | FIELD_TREAT |
| `lzw_bolt_case` | a lacquered case of venom bolts for the existing crossbow | ARCHERY |
| `lzw_plunder_sack` | a rawhide net sack of raided tools (iron, which they cannot mend) | RAID_DRIVE; carried home |

### 2.3 Stations

| Station | Pivots | Where |
|---|---|---|
| `lz_lamellae_drying_and_lacing_frame` | `Pivot_LacingBeam` (beam tilt), `Pivot_DryingRack` slide (DESIGN §4: "the armourer's corner") | the bronze hall |
| `lz_tunnel_spoil_windlass` | `Pivot_WindlassCrank` (spin), `Pivot_BucketRope` (hoist) | gallery heads; the Pile's edge |
| `lz_relic_war_sledge_rig` | `Pivot_SledgeDrawbar` (yaw osc), `Pivot_RelicRotor` (spin): a war sledge carrying a relic a Drover team turns, to an end no human can name. The one Lizardmen war engine, a reliquary thing taken to war | the muster; raids on the Marches |

### 2.4 Furniture (catalog, `krator-master-furniture-lizardmen.js`)

- `lizardmen_military_lamellae_drying_rack`
- `lizardmen_military_plunder_shelf`: iron blades laid out, unmended and rusting (DESIGN §4: "a warehouse of plunder")
- `lizardmen_military_hide_stretching_frame`
- `lizardmen_military_bone_sorting_bin`
- `lizardmen_medicine_hut_slab`: a basking slab for the wounded, a lacquer shelf (DESIGN §4)
- `lizardmen_military_caste_shield_wall`: shields racked in six caste sizes

### 2.5 Cargo

- `plunder_iron_tools_bundle` (parcels)
- the raw hide and bone stock the bone hall draws: check that `hide` and `bone` have props

The livestock is driven as fauna (`core/camp`'s raid takes, `KCAMP.raidTake`), not drawn as props.

### 2.6 Clean-up found on the way

- The catalog carries `lizardmen_common_banner` and `lizardmen_court_banner` (in `vehicles-manifest.json`), which break the
  design's "no banners" rule. Remove them, or re-dress them as wrapped stelae.
- The catalog file's header cites LORE.md 6.22 (the Frogmen). It should cite 6.20.
- `kits/lizardmen/DESIGN.md` §8 still calls the tent family "not in the kit yet". `57-lc-camp.js` builds it now.

## 3. Xanadu

### 3.1 Fits (tiers)

The five `xnn_` arms tiers (horse archer, sipar fencer, round cataphract, rect shieldbearer, tall warden) are only in
`godot_native_peoples.json`. Add them to `peoples.json` (both twins). New tiers:

| Tier | Who | Pieces |
|---|---|---|
| `strongwall_gunner` | the bronze field guns' crew (Strongwall: two guns on the gorge-wall gun platform, one over the Qiblai Gate) | a quilted coat, a leather powder apron, a felt cap, a linstock |
| `march_rider` | the Marches' 25 mounted men | a mail shirt under a padded khalat, a lance with a pennon, a spiked helm |
| `march_watchman` | a post's sentry | a felt cloak, a rattle, a lantern |
| `war_hakim` | the field surgeon (a White Lily lay brother, or a garrison barber-surgeon) | a white over-robe, a leather instrument roll |
| `garrison_quartermaster` | Strongwall's stores (arms bought from Iziz and Yuni) | a plain robe, a key ring, a tally board |

`monk_violet_storm` holds a lute and a lotus cup today. Once `ord_violet_recurve_bow` and `ord_violet_dao` land (the
orders build in progress), re-point its hold.

### 3.2 Hand props (`xw_`)

| Id | What | Binding |
|---|---|---|
| `xw_powder_flask` | a horn-and-brass priming flask | MEND_ARMS, the musketeers |
| `xw_match_cord_coil` | slow match on the belt | the musketeers |
| `xw_gun_rammer_sponge` | a double-ended rammer and sponge, two-handed | the gunners |
| `xw_linstock` | a forked staff holding the match | the gunners |
| `xw_march_lance` | a lance with a small pennon in the March's colour | PATROL, CHASE_RAID |
| `xw_bulwark_bill` | a long hooked bill, the March's answer to a 3.8 m Bulwark | GUARD, DRILL |
| `xw_caltrop_bag` | a leather bag of caltrops | GUARD (the posts' approaches) |
| `xw_watch_rattle` | a wooden watch rattle | the night alarm |
| `xw_signal_flag_pair` | two short flags for the post-to-post line | SIGNAL |
| `xw_karnay_war_trumpet` | a long brass horn | SIGNAL, DRILL |
| `xw_naqqara_drum_pair` | paired kettle drums for the saddle | DRILL, CHASE_RAID |
| `xw_scout_report_tube` | a lacquered message case for the mirror line's written follow-up | SIGNAL |
| `xw_cautery_iron` | a surgeon's cautery and a brazier pot | FIELD_TREAT |
| `xw_hakim_instrument_roll` | a leather instrument roll | FIELD_TREAT |
| `xw_patrol_lantern` | a pierced brass lantern | PATROL |

### 3.3 Stations

| Station | Pivots | Where |
|---|---|---|
| `xw_bronze_field_gun_carriage` | `Pivot_BarrelElevation` (tilt), `Pivot_Recoil` (slide), `Pivot_Rammer` | Strongwall (three placements) and the Marches' gate tower, which its PLAN marks "Missing: a field gun on its carriage" |
| `xw_powder_magazine_hoist` | `Pivot_WindlassCrank`, `Pivot_BucketRope` (a powder keg in a leather bucket), `Pivot_MagazineDoor` | Strongwall's magazine |
| `xw_horse_archery_popup_target` | `Pivot_TargetFlap` (beam tilt), `Pivot_PullRope` (hoist): a target that rises along the track | the Tempest's horse-archery track |
| `xw_farrier_shoeing_stocks` | `Pivot_HoofStrap` (beam tilt), `Pivot_Bellows` (balance beam): for the Tempest's 446 horses | the Tempest and the March's stables |

### 3.4 Furniture (catalog, `krator-master-furniture-xanadu.js`)

`settlements/strongwall/tempest/FURNITURE.md` already names keys that no catalog file has. Build them first:
- `xanadu_common_weapon_rack`
- `xanadu_common_armour_stand` (35 in the Sword Hall)
- `xanadu_common_banner`
- `xanadu_training_archery_butt`
- `xanadu_training_training_dummy`

New:
- `xanadu_war_powder_keg_rack`
- `xanadu_war_shot_pyramid`: a `stack`, so its shot is a real mass
- `xanadu_war_hakim_cot`
- `xanadu_war_march_map_table`: the post's sector, turned to the Rift
- `xanadu_war_trophy_wall`: taken bronze blades and a Bulwark's horn
- `xanadu_war_barding_stand`: the round cataphract's horse armour on a horse-form stand

### 3.5 Mounts, tack and vehicles

The horse fauna has no tack, and nothing carries a gun. Proposed:
- a riding saddle and bridle set and the cataphract's lamellar barding, as rigged attachments on the horse in
  `fauna_rigged.glb`
- a gun limber, `xw_gun_limber`, in the `carts-sleds` collection, drawn by a pair

### 3.6 Cargo

- powder in kegs (parcels; the powder good, or saltpeter and sulfur already traded)
- round shot (stack)
- arrow sheaves (parcels)
- bought arms in crates (the arms the armourers mend, bought from Iziz and Yuni)

Check `CANONICAL_TRADE_GOOD_MAP` for each before adding.

## 4. Size and order

| | Lizardmen | Xanadu |
|---|---|---|
| tiers | 5, plus 4 to sync | 5, plus 5 to sync |
| hand props | 12 | 15 |
| stations | 3 | 4 |
| `FURN` | 6 | 11 (5 owed to the Tempest, 6 new) |
| tack and vehicles | 0 | 2 |
| cargo | 1 to 2 | 3 to 4 |

Plus about 11 activity keys.

Suggested order:
1. The activity keys (section 1). Nothing fights without them.
2. The five owed Tempest `FURN` keys, and the tier syncs (after the guild fits land).
3. The field gun carriage: one station, five placements, two plans waiting on it.
4. The Lizardmen's raid kit (catch-pole, bolas, plunder sack, the ji) and their clean-up.
5. The rest, by town.

## 5. What exists (do not rebuild)

**Xanadu**
- Fits: `askari`, `icewarden`, `hired_musketeer`, `qib_temple_mountain_warden`, `tears_escort`, the five `xnn_` arms tiers
  (`xanadu_arms_native.py`, 60 pieces).
- Arms: the composite bow, shamshir and scabbard, straight sword, mace, spear, the prism glaive, the toradar matchlock, five
  shields.
- Stations: `flashing_eye_heliograph`, `beacon_shutter_searchlight`, and `tempest_archery_butts_and_target_wheel` (2026-12-07).
  The six generic `war_*` stations belong to the mercenaries.
- Furniture: the arrow bin, bow rack and form, fletching bench, saddle rack, Tempest and Tears arms racks, trade weapon rack
  and armour stand, pell, horse target, stance stones, mounting block, alarm gong, hour drum, the court and order banners.
- `ord_violet_*` arms and the matchlock rack (2026-12-07).

**Lizardmen**
- Fits: ten native tiers (`lizardmen_native.py`, 120 pieces).
- Arms: the crossbow, spear, ge, fang macuahuitl, atlatl dart, dao and jian with scabbards, five shields, the harpoon, the venom
  goad.
- Furniture: the ge and ji rack, the nested armour stand.
- Kit: `lmArmour` and `lmRack` in `56-lz-military.js` (barracks, muster, lookout), the camp tents in `57-lc-camp.js`.
- Raids: `core/camp/55-camp-raid.js` and `66-camp-raid.js`, `core/region/52-region-raid.js`.
