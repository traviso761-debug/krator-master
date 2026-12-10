# kits/interiors/sets/ — the building sets' interiors

One file per building set: the interior every building of that set declares, **as data in the
building's own frame**, keyed by the set's registry key. The sets sheet (`dist/interiors-sets.html`,
built by `build.py`, checked by `verify.py --sets --assert`) plans every body into rooms, furnishes
every room from the master catalog (`kits/catalog`) and checks the **residence rule**: every
residence holds, per unit, at least one bed, one food container and one item container.

| File | Set | Building registry | Furniture cultures |
|---|---|---|---|
| `highlands.js` | Highlands (Republican, Rustic, Tribal); the Hall of the Republic and the Fortress room by room on their blueprints (`kits/highlands/hall/`, `kits/highlands/fortress/`: explicit `rooms`, the `shells` the builder's blocks become and the `stairs`, drawn by `kits/highlands/src/72c-hl-plan.js`). Adds the room kinds `chamber committee gallery lobby guard war_room armoury magazine audience signals cell` | `settlements/highlands` `HL.def` keys `hl_rep_* hl_rus_* hl_tri_*` | `republican`, `rustic`, `painted` |
| `post-apoc.js` | Post-Apoc | `kits/post-apoc` `defBuilding` keys | `scrap` (poor), `post-apoc` (the high-value salvage) |
| `beast-rider.js` | Beast Rider (Mav's Refuge, Girder, and all 37 mount/trade/civic/tribal-house defs) | `kits/catalog/krator-master-buildings-beast-rider.js` + `kits/beast-riders/src/50-54` `ASSET` keys `br_bldg_*` (60 items, 119 rooms) | `beast-rider` |
| `beast-rider-rock.js` | Beast Rider, rock-cut (Pinnacle Rock): the rooms behind the rock-cut pieces, Mav's Refuge's carved-tree rooms (the gate baobabs' seven kinds, the levels' apartment, store and workshop) re-cut in sandstone, and a roost cell for the flyers. Carved rooms as `zeijani.js` writes them (vaulted or flat, benches, niches, bed shelves, a hearth with its smoke shaft and an altar left standing as fixtures; the passages and shafts as `voids`). Adds the room kinds `brr_home brr_cell brr_roost brr_vault brr_guard brr_cistern` | `kits/beast-riders/src/55-56` `ASSET` keys `br_bldg_rock_*` (the frame: the piece's back at z = -d/2, the rooms behind its face in the rock, -z) | `beast-rider` |
| `locus.js` | Locus (the Geomancers' oil town) | `settlements/locus` kit `locus` (`LOCUS-KIT-NOTES.md`) | `yuni-common` / `yuni-court` (geomancer), `eastabyss` (abyssal-desert) |
| `abyss.js` | Eastern Abyssal | `settlements/locus` kit `abyss` (`ABYSS-KIT-NOTES.md`) | `eastabyss` |
| `iziz.js` | Iziz Vernacular (Iziz, and Verge's upper city) | `settlements/iziz` `VERN.def` keys `vern_*` (`src/70-74`, `74b-vern-frontier.js`) | `iziz` (the poor tier through the generic chain) |
| `iziz-desert.js` | The Iziz Vernacular's desert tier (`kits/iziz-vernacular`, `PLAN-DESERT.md`): the road post's towers, toll room and travellers' rooms, the well house's keeper's cell, and for now the Vernacular's merchant tower (its counting room: the upper floors wait on a stair) and domed shrines (`vern_shrine`, `#1`, `vern_shrine_small`), whose items belong in `iziz.js` at the next all-builds rebuild. The modular houses (`vern_dz_*`) carry their items in their records. Taken by the desert page only (`build.py --desert`) | `kits/iziz-vernacular` `extra/88v` `vern_desert_post`, `vern_well_house`; `src/72` `vern_merchant_tower`, `vern_shrine*` | `iziz` |
| `iziz-ancient.js` | Iziz's Ancient and foreign civic buildings: the temple's sanctum and priests' offices, the arena's ring of bays, the Voth embassy, the Order's chapterhouse. World metres on the shell's own transform; every item `ancient: true` | `settlements/iziz` defs `iziz_temple_ix`, `iziz_arena_ix` (`src/78t`, `78u`), `port_voth_embassy`, `port_order_chapterhouse` | `iziz` |
| `talia.js` | Talia (`kits/talia`; Iziz's vassal university and caravan city) | `kits/talia` `VERN.def` keys `tal_*` (`src/70t-73t`); faculty variants `tal_uni_faculty#1`, `#2`. Registers the room kinds `lecture` and `studio` | `talia` (then `iziz`, `generic`) |
| `reedlake.js` | Reed Lake (the floating reed village; Reed's Local) | `settlements/reedlake` `RL.def` keys `rl_*` (the mudhif rooms are kept to where the arch is high enough) | `reedlake` |
| `yuni.js` | Yuni (base kit, as built by Locus and Mungo) | `settlements/locus/src/55-mid-example.js` + `56-mid.js` `ASSET` keys `mid_*` (the six middle-class houses; every variant is an item: `key` for variant 0, `key#n` for n > 0) | `yuni-common` |
| `yuni-town.js` | Yuni base kit, the town keys (civic, trade, poor, rich: Lower Verge; the middle-class houses are in `yuni.js`) | `settlements/locus` `56-mid.js` `57-poor.js` `58-rich.js` `59-civic.js` (the same keys as `settlements/yuni`) | `yuni-poor` / `yuni-common` / `yuni-court` by wealth, `order` (the Historians' chapter house) |
| `zeijani.js` | The Zeijani (`kits/zeijani`; Dhelv): wooden huts and houses, the constructed houses, the galleries and estates (carved: their void plans are these items), twelve shop trades in a carved and a constructed front each, the kiva, brewery, alchemist, guard post, catacombs, cistern. Adds the room kinds `kiva brewery lab cell ossuary cistern guardroom court`, and per trade `zjshop_<trade>` (its goods) and `zjwork_<trade>` (its workstation, by role); a carved bed shelf is a fixture with `bed: n`, which the residence rule counts | `kits/zeijani` defs `zj_*` (the carved defs' void plans replace the provisional items in P3) | `zeijani` (its chain: `nomad`, `generic`, `scrap`) |
| `noahs-regret.js` | Noah's Regret's Ancient deck buildings (the grounded floating arcology; Bloody Ruephus's pirates) | `settlements/noahs-regret` defs `nr-anc-*` (`src/56-60`), plus `nr-anc-office-lens-mess` (the mess hall). Adds the room kinds `crew`, `bunkroom`, `mess` | `scrap` (barracks), `post-apoc` (the mess, Ruephus's court tier) |
| `eternian.js` | The Eternians (`kits/eternian`; the Eternal State): every tier of dwelling (the hexagonal houses too), the State's halls, the ancestor gallery, the census trades in both plans (`<key>#1` the hexagon), the land and the harbour, the ministry's offices, the examination hall's cells and the kiln works' sheds; the open or solid pieces skipped with their reasons | `kits/eternian` `defBuilding` keys `et_*` (`src/50-71`) | `eternian` (chained to `generic`) |
| `khaayken.js` | The Khaayken (`kits/yeti`; the High Country): the dome houses (each room a 12-sided circle of the dome's inner face, its sleeping platform a fixture with `bed: n`), the clusters' satellite domes as rooms of their own, the State's halls, the shrine, the works and stores, Leng's bay house (Y6), the forest-steppe's urasa and khoton; the tomb, the open works, the stock, the fort's curtain, the tunnels and the samples skipped. Adds the room kinds `yt_home` (a dome house's: the chest and the food; its bed is the platform) and `yt_sleep` | `kits/yeti` `defBuilding` keys `yt_*` (`src/50-66`) | `khaayken` (chained to `generic`) |
| `xanadu.js` | Xanadu (`kits/xanadu`; the Sultanate: Erewhon and the kit sheet): the dwellings, trades, farms and mills, sacred buildings, guilds, military, baths, the Turkish and Andean houses, the warehouse, each from the builder's own wall blocks (a 2026-11-09 probe of the kit page); the battered and stepped stacks as INSET bodies (every storey on the footprint they share, `inset: true`, which the kits' auto bodies draw hollow round them: kits/iziz-vernacular 69e6); the `_palopo` repaints `like` their base. HELD (the owner, 2026-11-09): the citadel's defs (`xa_palace xa_pleasure_dome xa_pleasure_dome_bay xa_vizier xa_palace_gate`) wait on visual references | `kits/xanadu` `XA.def` keys `xa_*` | `xanadu` (its chain: `eastabyss`, `generic`) |
| `tents.js` | The Tents kit (`kits/tents`; camps and caravans of any people): one item per form and size, each room the inner face of the cover (a small round room an octagon), the poles fixtures; the open forms, the wedge and the wagon skipped. GENERATED from the kit's table (`node kits/tents/tests/test-tents.js --write`). The role is a room kind at placement: `IX.TENTS.item(key, {kind, culture, wealth})`; only a family tent (cottage) is a residence | `kits/tents` defs `tn-<form>-<size>` (`src/33-tn-table.js`) | the dress's (`generic` by default) |
| `tungang.js` | The Tungangs' holds (`kits/tungang`, PLAN.md 3.2): every room poor to rich (berth gallery, cut, a household's set and its worn twin, ring house, carriage house, foreman's set), civic (a bay of the platform, the loj hall in three sizes with the count wall and its lamp row as catalog fixtures, signal box, the doors' guard cut and gear room, lift head, watch cut), works (dark beds, Fixers' shop, wax house, kiln, bait and brew rooms, cistern, fan house, bath, leaper pens, vein working, ore store, refinery, power hall, shaft foot and head), the stoke room, the last stop (its seals fixtures, numbered), a crystal cleft. Carved rooms furnished in their outline, the cut 0.25 m outside it (`voids`); furniture at 0.94 (`core/furnish/scale/54-core-furnish-scale.js`, which the sheet loads); each item's `dress` puts the lamp code, the berth plate, the click-ribs and the enamel signs on its front as catalog pieces with light records (`IX.TGDRESS`). Adds 27 room kinds `tg_*` | `kits/tungang` defs `tg_*` (proposed keys of PLAN.md 3.2; the carved-def layer will carve the `voids`) | `tungang` (chained to `generic`) |

| `xanadu-scrap.js` | Scrap Xanadu (`kits/xanadu` SCRAP, `PLAN-SCRAP.md`): the reclaimed-Ancient houses, row, Lantern House, arcade, serai, garrison, tower, shrine, bridge towers, guildhalls, store, bathhouse, the poor tier (tank, silo, hull, glint, shack houses) and the farm; variant items where the storeys differ (`xa_scrap_house#2`, `xa_scrap_row#1`, `xa_scrap_tower#1`). Every street door stands in the def's own door (`XAK.proto(key, v).userData.doors`, the set's `DOORS`); every item carries `def` and `variants`, and `forDef(key, v)` maps a placed record to its item. The scrap bundle's `XAK.proto(key, v, {unlocked: true})` hands these defs' leaves back unlocked for a host's core/door. Checked by `tests/test-xanadu-scrap.js` (`--xak`: against the built bundle) | `kits/xanadu` `XA.def` keys `xa_scrap_*` (`src/87u-xs-build.js`, `87v-xs-poor.js`) | `xanadu` (common, rich, civic), `scrap` (the poor tier) |
| `xanadu-lake.js` | The Xanadu lake's trades (`kits/xanadu/src/87k-xa-lake-trades.js`; until Stage 8 B9, 2026-11-24, `kits/xanadu/src/87k1-xa-lake-rooms.js`): the serai's four ranges, the tea factory's floor, the latex house's sealing room; the fermentary and the fish racks skipped. A page takes it by name (kit.json `"interiorSets"`: Kirstabal, the lake towns) | `kits/xanadu` `xa_serai`, `xa_tea_factory`, `xa_latex_house`, `xa_fermentary`, `xa_fish_racks` | `xanadu` |
| (`xanadu-fort`, in `kits/xanadu/src/80g-xa-fort.js`) | the Xanadui forts (2026-11-22, `settlements/strongwall/PLAN.md` F4): not a file here. Its items are written from XFORT's plans, which load after this bundle, and the set is added on any page with the interiors core: the keep, the ranges, the strongroom, the magazine, the assay court, the smithy and the wheel house as INSET bodies, as `xanadu.js` writes its stacks; a damaged or ruined fort's item is a skip | `kits/xanadu` `xa_fort_watch`, `xa_fort_march`, `xa_fort_gate` (a skip: no building with a door) | `xanadu` |
| (`xanadu-mine-works`, in `kits/xanadu/src/88l-xa-mine-works.js`) | the mines' works (2026-12-08, `settlements/xanadu/GOLD-PROPS-SCOPE.md`): not a file here, added in the kit's file as `xanadu-fort` is: the stamp mill's clean-up house a `mill_floor`, the sorting shed's searching house a `mine_searching_house`, the bunkhouse two `mine_bunkhouse` rooms, each an INSET body on its battered block | `kits/xanadu` `xa_stamp_mill`, `xa_sorting_shed`, `xa_mine_bunkhouse` | `xanadu` |

| `xanadu-scrap.js` | Scrap Xanadu (`kits/xanadu` SCRAP, `PLAN-SCRAP.md`): the reclaimed-Ancient houses, row, Lantern House, arcade, serai, garrison, tower, shrine, bridge towers, guildhalls, store, bathhouse, the poor tier (tank, silo, hull, glint, shack houses) and the farm; variant items where the storeys differ (`xa_scrap_house#2`, `xa_scrap_row#1`, `xa_scrap_tower#1`). Every street door stands in the def's own door (`XAK.proto(key, v).userData.doors`, the set's `DOORS`); every item carries `def` and `variants`, and `forDef(key, v)` maps a placed record to its item. The scrap bundle's `XAK.proto(key, v, {unlocked: true})` hands these defs' leaves back unlocked for a host's core/door. Checked by `tests/test-xanadu-scrap.js` (`--xak`: against the built bundle) | `kits/xanadu` `XA.def` keys `xa_scrap_*` (`src/87u-xs-build.js`, `87v-xs-poor.js`) | `xanadu` (common, rich, civic), `scrap` (the poor tier) |
| `shumari.js` | The Shumari (`kits/shumari`; Kingdom of Shumar / `Šubaru-šu`): all 59 kit definitions across Cadet `-ko`, Hearth `-ra`, Sword `-šu` and `Gēdu-šu` Free Giant buildings (49 furnished items: dwellings, stepped gorge street, regimental *qubbas*, Hall of Blades, *sabil*, *dīwān*, *Šumaru-kattu* chancery, *wikala* court ranges, *ḥammām*, *bīmāristān*, citadel keep, barracks, armoury, canyon works, town trades, `Ṣūnu-šikaru` spirits still, `Ṣīru-Yāmu` lake jetty and farms; 10 open/solid skips) | `kits/shumari` `defBuilding` keys `sm_*` (`src/45-66`) | `shumari` (chained to `generic`, `scrap`) |
| `dasri.js` | Dasri (`kits/dasri`; Jabal Sana'a/Shibam/Dar al-Hajar tower-houses, souq arcades, salt wakalas, tannur bakeries, qishr & spice khans, rock-palace and wadi oasis houses). Registers `ds_mafraj`, `ds_tannur`, `ds_spice_shop` (shared with `marr.js`) | `kits/dasri` `defBuilding` keys `ds_*` (`src/50-66`) | `dasri` (chained to `eastabyss`, `iziz`, `nomad`, `generic`, `scrap`) |
| `fellgang.js` | The Fellgangs (`kits/tungang` `fg-*`; Wildcat, Blakhed, Chimes-Gorge, Copper-Glacier and Kradz): clan huts, longhouses, Bigun meeting halls, Wildcat pueblo blocks and kivas, malachite cold-smithy, ropewalks, icehouses and Kradz cavern waystation. Registers `fg_hut`, `fg_pueblo_living`, `fg_bigun_hall`, `fg_cold_smithy`, `fg_ropewalk`, `fg_icehouse`, `fg_waystation` (shared with `post-apoc.js`) | `kits/tungang` `fg-*` defs | `fellgang` (chained to `tungang`, `post-apoc`, `scrap`, `generic`) |
| `jimjam.js` | Jimjam & Skywatch (`settlements/jimjam`, `settlements/skywatch`; the Raja's solar capital and high-altitude sanctuary/moot): poor, middle and courtyard/pavilion houses, eight shops, inn, tavern, caravanserai, Handu court, Almanac library & paper press, Solstice Temple, Raja's Palace, barracks, fortress, farms, warehouses, and Skywatch sanctuary/observatory/assay/lodges. Registers `jj_cottage`, `jj_living`, `jj_shop`, `jj_paper_works`, `jj_temple`, `jj_heretic_cellar`, `jj_darbar`, `jj_hammam`, `jj_observatory` | `settlements/jimjam` `jj_*` (`src/70-77`), `settlements/skywatch` `sw_*` | `jimjam` (chained to `order`, `talia`, `iziz`, `generic`, `scrap`) |
| `coyote.js` | Coyote Canyon (`kits/coyote`; Valley Catalhoyuk cells & houses, Peak dry-stone huts & emerald sheds, Sunrise/Sunset herder tipis, Tierhound ledge houses & royal/council megarons, lake quay house, Howl relay station, and Outland Gate towers/toll-gate/citadel). Registers `cy_catal_cell`, `cy_megaron` | `kits/coyote` `defBuilding` keys `cy_*` (`src/50-72`; 74 items, 75 rooms) | `coyote` (chained to `sahelian`, `nomad`, `generic`, `scrap`) |
| `tabisti.js` | Tabisti & East Abyss Khans (`kits/tabisti`; Liikofi Zsolnay villas, ustun bazaar arcades, kashi/lac/potash/rosewater works, Salt-Crystal Altar Temple, Tafalast di Ahedman palace, city gatehouses, periurban estates, and desert rotunda/sweep/cistern khans & qasr forts). Registers `tb_ayvan` | `kits/tabisti` `defBuilding` keys `tb_*` (`src/50-67d`; 62 items, 247 rooms) | `tabisti` (chained to `yuni-court`, `yuni-common`, `eastabyss`, `iziz`, `generic`) |
| `painted-men.js` | Painted Men / Payntja-Tuka (`kits/painted-men`; seep-alcove cells & multi-tier compounds, Seep-Spring Cliff Palace, great malocas, smudge kiva, Lorrkon ossuary, truce-ring pavilion, retractable-ladder gatehouse, and pitch-tus/obsidian/pigment/camas works; 0 bamboo, 0 fired pottery). Registers `pm_maloca` | `kits/painted-men` `defBuilding` keys `pm_*` (`src/50-70`; 35 items, 74 rooms) | `painted` (chained to `rustic`, `beast-rider`, `generic`, `scrap`) |
| `korona.js` | Korona Tribes & Silkhead Entrepot (`kits/korona`; Tepui quartzite & liana dwellings/dryers/hum-shrine, Hoar-Table winter lodges & orchil sheds, Toad-Men pile halls & spawning bowers, and Silkhead silk lofts, reeling hall, lodestone assay, potash works & Broken-Stair customs gate). Registers `kor_tepui_cottage`, `sh_assay` | `kits/korona` `ASSET` keys `kor_*`, `sh_*` (25 items, 56 rooms) | `korona` (chained to `beast-rider`, `islander`, `generic`, `scrap`), `silkhead` (chained to `xanadu`, `qiblai`, `order`, `generic`) |
| `talovolci.js` | The Talovolci (`kits/talovolci`; Highland Cloud Giants of the Western Rim & Godstep): Gaulish roundhouses & *murus gallicus* ramparts, Spirladunon rounded-spiral village hub, Gallo-Izani *fanum* temple, *thermae* bathhouse, forum basilica, Legion-veteran villas, Ogham college, and highland works/farms. Registers `tv_fanum`, `tv_veteran_hall`, `tv_thermae`, `tv_comb_press` | `kits/talovolci` `defBuilding` keys `tv_*` (`src/50-66`; 43 items, 39 furnished, 4 solid skips) | `talovolci` (chained to `iziz`, `rustic`, `generic`, `scrap`) |
| `vrivolci.js` | Free Giants / Vrivolci (`kits/vrivolci`; Tallwalls / *Da-Talwal* on Greenstep): Gaulish thatch/gable-horn/breacan styling over Dalab cyclopean drums and Shumari flood-basalt *ablaq* & *ishigaki* substrates, paired Giant (`4.45 m`) + human freedman (`2.20 m`) dual-scale portals, Hall of the Unchained, Council of Torcs, four-arm rille-forge, and giant-millipede tack barn. Registers `vr_unchained_hall`, `vr_council_hall`, `vr_rille_forge`, `vr_millipede_barn` | `kits/vrivolci` `defBuilding` keys `vr_*` (`src/50-66`; 41 items, 39 furnished, 2 solid skips) | `vrivolci` (chained to `talovolci`, `dalab`, `shumari`, `generic`, `scrap`) |
| `oidong.js` | The Order of Historians' houses at Oidong (Longsong) and its chapterhouses: the signal house (the whisper cell), the scriptorium range, the map house, the chrono-artisans' workshop, the lamp shrine and debating hall, the wardens' lodge, the customs house. NO KIT DRAWS THESE YET: plain rectangular shells sized for the catalog's Oidong pieces (`kits/catalog/krator-master-furniture-oidong.js`), so the sheet places and audits every one; a kit that builds the Order's houses keeps the programmes. Adds the room kinds `oi_whisper_cell oi_scriptorium oi_map_room oi_chrono_works oi_wardens_hall` (`src/30-programs.js`) | none yet (keys `oi_*`) | `oidong` (chained to `order`, `xanadu`, `qiblai`, `yuni-court`, `generic`) |

A world that places one of these buildings at `(x, z, ry)` calls
`IX.sets.instantiate(IX.sets.byName[set].byKey[key], x, z, ry, { baseY })` and gets planned buildings
and registered rooms in world metres, ready for `furnishRoom()` (API.md section 10).

## Writing an item

```js
(function (IX) {
  'use strict';
  const SH = IX.sets.shape, rect = SH.rect;        // rect(w, d, cx, cz)  circle(r, n, cx, cz)  ell(w, d, cw, cd, cx, cz)  offset(poly, dx, dz)
  IX.sets.add({ set: 'highlands', title: 'Highlands: Republican, Rustic, Tribal', culture: 'republican', items: [
    { key: 'hl_rep_house_poor_a', name: 'Log izba', culture: 'republican', wealth: 0.25, types: ['single-family dwelling'], lot: [13, 14],
      bodies: [{ id: 'izba', poly: rect(6.4, 6.8), y: 0.45, levels: [{ h: 2.7 }], wall: 0.28, roof: 'gable', pitch: 1.25,
        doors: [{ at: [3.2, 1.3], w: 0.95 }], program: ['cottage'] }],
      note: 'one log room under a steep gable; the attic is loft space, not planned' },
    { key: 'hl_tri_small_b', name: 'Round bamboo hut', culture: 'painted', wealth: 0.2, types: ['single-family dwelling'], lot: [9, 11],
      rooms: [{ id: 'hut', kind: 'cottage', poly: SH.circle(3.3, 12), y: 0.3, h: 2.4, doors: [{ at: [0, 3.3], w: 0.9, swing: 'none' }] }] },
    { key: 'hl_rep_house_poor_a_reclaimed', name: 'Log izba (reclaimed)', like: 'hl_rep_house_poor_a', wealth: 0.2 },
    { key: 'hl_rep_farm', name: 'Farm field', types: ['farm'], skip: 'open field: nothing enclosed' }
  ] });
})(KratorInteriors);
```

| Field | Meaning |
|---|---|
| `key`, `name` | the set's registry key and its display name, exactly |
| `culture` | the catalog furniture culture (`kits/catalog/README.md` "Furniture by culture"); default the set's |
| `wealth` | 0..1: poor ≈ 0.15–0.3, middle ≈ 0.45–0.6, rich/court ≈ 0.75–0.9 (the catalog's tiers) |
| `types` | the building's type tags as the set declares them. A dwelling type (`single-family dwelling`, `multi-family dwelling`, `dwelling-single`, `dwelling-multi`) makes the item a **residence** |
| `residence`, `units` | override the residence flag; `units` = how many households (a tenement): the rule is checked per unit |
| `lot` | the set's declared `w x d` (sheet spacing only) |
| `bodies` | `planBuilding()` shells (API.md section 7) in the LOCAL frame: `poly` is the OUTER face of the walls; `y` the ground-floor top above the plot (a plinth, a deck on piles); `levels` a count or `[{ h, poly? }]`; `doors` on the footprint edge (`at`, `w`, `hinge`, `swing`); `program` as planBuilding takes it (a name in `IX.BUILDING_PROGRAMS`, kinds for every storey, or kinds per storey); `roof` gable/hip/flat, `pitch`, `wall`, `partition`, `front`, `stair`, `minWidth`, `windows: false` (a container, byre or store the builder draws without openings: no windows, so tall pieces may stand on every wall), and `culture`/`wealth` per body |
| `rooms` | explicit `ROOM()` outlines in the local frame (a door between two of them names the other room as `to: '.<its id>'`, resolved to the placed item's room, and is listed in both, as API.md section 1 says) (a round hut, an open hall, a tent, a bus): `kind`, `poly` (INNER face of the walls), `y`, `h`, `doors`, `windows`, `fixtures`, `level`. **A fixture (a post, a built-in bench, a sitting platform, the builder's own counter) is a WAY IN unless it says `reach: false`**: the placer keeps its front reachable from every door, as for a stair's landing. Give `reach: false` to everything that is not an entrance |
| `key` of a variant | a variant whose rooms differ a lot from variant 0 gets its own item, keyed `<key>#<n>` and named `<name> (variant n+1: ...)` |
| `like` | copy another item's bodies and rooms (a reclaimed or mirrored variant); its own fields override |
| `skip` | **no interior**, with the reason. Use it for open structures (fields, pens, docks, walls, a windmill's open frame) and for **geometry that precludes logical rooms** (a tank lying on its side, a bus too narrow for a bed and a path, a tower whose only floor is a ladder landing). The sheet lists every skip; the kit's author decides what to do |
| `note` | caveats worth keeping (what the plan simplifies, a loft left out, a variant that differs) |

**The frame.** Every kit's builders draw in the same local frame: origin at the plot centre on the
ground, +x right, **+z the front (the door side)**, metres. Read the builder for its body: the wall
block's width (x), depth (z), the floor height (a plinth `F`, a deck on piles), the storey heights,
where its `door()` / `vnDoor` / `ABYSS.vessel(... door)` calls put the doors, how many storeys it
draws. Do not guess from the declared `w x d`: that is the plot, with yards and porches.

**Rooms and programmes.** The room kinds and what each requires are `IX.PROGRAMS` (`src/30-programs.js`):
`hall bedroom kitchen tavern workshop store shrine study library school barracks antechamber`, plus the
sets' own kinds: **`cottage`** (a one-room home: bed, hearth, food container, chest), **`living`** (a
home's main room: hearth, table, seats, food container), **`dormitory`** (beds and a chest: a tenement
floor, a barracks hall), **`shop`** (a counter and goods on display), **`smithy`** (forge and anvil),
**`stable`** (stalls). A bedroom requires a chest, a kitchen a food container. Building programmes
(`IX.BUILDING_PROGRAMS`): `dwelling tavern shop workshop civic temple farm cottage house smithy stable`,
or give the kinds yourself: `['living', 'bedroom']`, `[['shop', 'store'], ['bedroom', 'bedroom']]`.
The first kind of a storey takes the street door (ground) or the stair's top; the planner cuts the
storey perpendicular to its longer side, never under `minWidth` (2.2 m), and fits a straight stair
along an exterior wall (about 6 m of wall for a 3 m storey, else a ladder: `report.warnings` says when
neither fits). A room below about 9 m² seldom holds more than its required pieces.

**The residence rule.** A bed is any `bed`; a FOOD container is a `storage`, `vessel` or `stack` piece
whose catalog role is one of `IX.FOOD_ROLES` (`store` — the kit's jars, sacks and crocks — `larder`,
`pantry`, `bin`, `barrel`, `basket`, `crates`...); an ITEM container is a `storage` piece whose role is
one of `IX.ITEM_ROLES` (`chest`, `cabinet`, `trunk`, `locker`, `coffer`, `wardrobe`...). `cottage`,
`living`, `kitchen` and `bedroom` require them, so a residence whose programme holds a `cottage`, or a
`living`/`kitchen` plus a `bedroom`, passes. The audit counts them over the whole item (every body and
room) against `units`.

## Build, check, look

```
cd kits/interiors && python3 build.py                                          # both sheets
python3 verify.py dist/interiors-sets.html --sets --assert --seeds 2           # the gate for the sets (every set)
python3 verify.py dist/interiors-sets.html --sets --assert --query set=highlands              # one set
python3 verify.py dist/interiors-sets.html --sets --assert --query "set=highlands&only=hl_rep_house_poor_a,hl_rep_tavern_a" --verbose
python3 verify.py dist/interiors-sets.html --sets --out shots --query set=post-apoc --rooms   # a screenshot of every building
# a key with a '#' (a variant item, br_bldg_girder_house#1) goes in a query as %23: only=br_bldg_girder_house%231
python3 verify.py dist/interiors-sets.html --sets --eval "()=>window._interiors.items.map(E=>E.item.key+': '+E.inst.rooms.map(R=>R.kind+' '+R.area.toFixed(0)+'m2').join(', '))"
```

The sheet: one band per set, one lot per building, the planned bodies drawn by `51-building.js` (cut
away, storey selector), explicit rooms in a shell. The label under each building says its rooms,
pieces and residence counts (red when the rule fails); a skipped building's label says why. Keys as
the demo: **O** outlines, **G** walk grid, **C** cut-away, **L** storey, **T** hover tags, **P**
polygon tool, **R** next seed.

`verify.py --sets --assert` runs, for every room: inside, height, overlap, door, clearance, reach,
required, determinism, builds, measured-inside, measured-height; for every body: the building audit and
plan determinism; **residence** for every residence; the light budget; and prints the **no interior**
list for the kit authors. A required piece the catalog lacks for the room's culture and every fallback
(`none-in-catalog`) is reported, not failed: it is catalog work (kits/catalog), listed in
`KNOWN_ISSUES.md`.

## Geometry that precludes rooms

Each set file's `skip` reasons are the list for the kit's author. The build prints it
(`verify.py --sets`, "no interior"). Nothing here changes a kit's geometry: the sets are a reading of
what the builders draw, and where a reading was not possible the item says so and moves on.
