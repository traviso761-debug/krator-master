# kits/iziz-ancient: Procedural Ancient Iziz Modular Kit (`IZANC_MOD`)

Procedural Ancient Iziz architecture on `KMODHOUSE` (`core/modhouse/10-core-modhouse.js`) and the Iziz Vernacular contract (`VERN.def`, seed block `10201–10399`, prefix `ancm` / `IZANC_MOD`), spanning three urban scale tiers and four lifecycle states:

1. **`anc_mod_low`** (`wealth: 'poor'` / `'low'`, `2–3` storeys, `8–14 m`, `14–24 m` lot):
   - `fluted_drum`, `parabolic_vault`, `piloti_bridge`, `undulant_villa`, `saffron_pod_shell`
2. **`anc_mod_midrise`** (`wealth: 'middle'` / `'midrise'`, `4–8` storeys, `16–32 m`, `18–28 m` lot):
   - `lobed_shaft`, `sharkfin_arc`, `brut_frustum`, `stepped_trays`
3. **`anc_mod_sky_sm`** (`wealth: 'rich'` / `'sky_sm'`, `9–18` storeys, `34–68 m`, `22–36 m` lot):
   - `telescoping_setback`, `ribbed_canopy_spire`, `undulant_flatiron`, `room_column_cluster`, `mini_tripod_tower` (with Iziz-orange `tripodMarket` awnings & stalls in `rehab`/`reclaimed` mode)

Lifecycle modes (`o.mode`, default `'rehab'`):
- `'rehab'`: weathered ceramic-white/sand/saffron shell, timber/corrugate patches, pole-mounted Iziz-orange awnings/tarps, rooftop planters, operable street lobby door, and hollow walkable lower-storey interiors.
- `'reclaimed'`: squatter shanties, hanging laundry/tarps, night braziers (`vEmber`), rooftop crops, hollow lower rooms.
- `'intact'`: seamless Ancient white/sand/saffron shell, clean dark mullioned glazing, cyan/amber luminary strips.
- `'ruined'`: jagged broken upper storeys, exposed floor slabs/ribs, hanging vines, rubble talus at the foot.

```bash
KRATOR_ALLOW_PLAIN_BUILD=1 python build.py
node tests/test-modular.js
node tests/test-modular-interiors.js
```
