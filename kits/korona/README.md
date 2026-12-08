# kits/korona: the Korona & Silkhead Building Kit

20 architectural `ASSET` buildings across the 4 sub-traditions of **Korona (`KT7`, `K7`, `K4`/`K5`)** and **`Silkhead` (`KH6`)** (`PLAN.md`):
- **`KT7` Tepui Quartzite & Liana (`7` defs)**: `kor_tepui_house`, `kor_tepui_longhouse`, `kor_reagent_dryer`, `kor_silk_span_anchor`, `kor_hum_shrine`, `kor_obsidian_knapping_shelter`, `kor_lacefan_lantern_post` (`0` tribal iron/copper, `0` alphabet letters, carved 6-tone *Hām* resonance grooves).
- **`K7` Hoar-Table Cold-Turf (`+3,825 m`, `4` defs)**: `kor_hoar_lodge`, `kor_hoar_storehouse`, `kor_orchil_shed`, `kor_peat_smokehouse`.
- **`K4`/`K5` Inner-Lake Toad-Men Stilt & Reed (`4` defs)**: `kor_toad_pile_hall`, `kor_toad_stilt_hut`, `kor_guide_canoe_stage`, `kor_reed_fish_weir`.
- **`KH6` `Silkhead` Guild Entrepôt (`5` defs)**: `sh_silk_loft`, `sh_magnet_assay` (`0` iron fasteners!), `sh_potash_works`, `sh_highway_customs_gate`, `sh_spider_smudge_arbor`.

## Build and Verify

```powershell
Set-Location C:\Users\travi\Documents\krator-garments
python tools/textures/pack.py kits/korona
python kits/korona/build.py
node kits/korona/verify.js
python kits/korona/verify.py kits/korona/dist/korona.html --assert
```

## The Order's chapterhouse at Silkhead (HM-14)

`core/hall/PLAN-CHAPTERHOUSES.md` (C4) owed Silkhead a kit ("timber galleries on a stone drum, palisaded court, a press house"); the
`KH6` set is it. `extra/61-sh-chapter.js` draws core/hall's record (`SHHALL.hall({node:'HM-14', seed:39761})`: a regional chapter of
140 monks, its ward with the workshop and the mule stable across a lane, its own room the expedition yard store for the Ria Valley
parties' kit) with `KHALL.drawChapter` through the catalog engine's adapter (`core/hall/host/91-hall-catalog-chapter.js`, `hccDraw`)
in Silkhead's dress: an ashlar ground storey under a cedar-framed, potash-limewashed upper storey; `shHipRoof` terracotta hips on
crimson-lacquer fascias; cedar galleries (piers and parabolic arches) under a terracotta pent roof with dyed spider-silk veils; the
drum hall in dressed ashlar under the Order's cone and lantern; the tower a fortified timber watch tower (ashlar base, braced cedar
shaft, a jettied fighting gallery carrying the Order's bell frame); stake palisades on the street wall, two timber corner bastions and
a palisaded expedition yard before the ward; an open press house with a bronze-screwed press; a bronze-and-jade lodestone
benchmark in the gate passage. No ferrous family in the structure (Silkhead is iron-poor: the drawer's 'metal' is cast bronze). One
`ASSET`, `sh_order_chapter`, variants whole, ground cut and upper cut; the cuts carry the Order's Oidong catalog pieces (`F.furn`).
It is on its own page, so `dist/korona.html` is unchanged:

```
python3 tools/build.py kits/korona --chapters                                   # dist/korona-chapters.html
python3 kits/korona/verify.py kits/korona/dist/korona-chapters.html --assert     # the sheet's checks + hall-records, hall-layouts, chapterhouses
```

`--shots DIR` also takes seven close views (gate and palisade, court and drum, watch tower, expedition yard, press house, both cuts).
