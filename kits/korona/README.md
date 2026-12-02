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
