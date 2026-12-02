# The Korona & Silkhead Building Kit (`kits/korona/PLAN.md`)

Architectural building kit (`20` `ASSET` definitions across `4` socio-ecological sub-traditions) for **the Korona Sphere** (`rmuqm3urh0mo6` — **`KT7` Interior, Eastern & Northern Korona Tribes** and **`KH6` `Silkhead` Guild Entrepôt & Western Imperial Highway Bench**). Grounded in `biomes/korona/PLAN.md` (Showcase Station #7 `89x-host-silkhead.js`), `core/simulation/PROPOSAL-COYOTE-OUTLANDS.md` (§1–§4), and `lore/tongues-of-krator.html` (*Hām* 6-tone contour carvings).

---

## 1. Architecture & Engine Contract

- **Engine Lineage**: Master Catalog `ASSET({...})` contract (`core/catalog/krator-furniture-core.js`, matching `kits/beast-riders/` and `tools/kit_pack.py` Lineage 5 `_seal_catalog`).
- **Frame & Grounding**: Origin `(0, 0, 0)` at footprint centre on the ground (`min_y = 0.00 m` across 100% of assets and variants), `+z` facing front (`front` threshold / boarding ramp / gateway approach).
- **Walkable Envelope & Openings**: Every habitable building cuts real wall openings (`korWalls` / `korRun`) with trimmed corner joints (`0` coplanar corner Z-fighting), walkable thresholds/ramps (`riser <= 0.24 m`), swung-open 3D door leaves (`72°`), `KDOOR` records where loaded, and `>= 2.4 m` interior headroom.
- **Zero Untextured / Lambert Surfaces**: 100% of geometry uses `MeshStandardMaterial` via `mat(color, family)` where every `family` (`texFamily/renderFamily` or base key) is valid in **both** `kits/korona/materials.json` (`tex/` packed via `tools/textures/pack.py`) and the shared `kits/catalog/materials.json`.

---

## 2. Four Sub-Traditions & `20` Canonical `ASSET` Definitions

### 2.1 `KT7` — Tepui Quartzite & Liana Rim/Mesa (`0` Tribal Iron/Copper, `0` Alphabet Letters, 6-Tone *Hām* Grooves)
Pre-metallic mesa-rim clans (`+1,500..+3,620 m`) building in cross-bedded pink-buff orthoquartzite (`rock.quartzite.tepui`), black summit pavement (`ground.quartzite.black`), coin-tree hardwood, braided liana cordage, and `1.3 GPa` wild-silk cables. Every inscribed lintel or stele carries geometric **6-tone *Hām* resonance grooves** (`˥ ˧˥ ˥˧ ˩ ˩˧ ˧˩` above/below the moss line + vowel-colour cupules + nasal hooks; `0` consonants / `0` alphabet letters).
1. `kor_tepui_house` — Dry-coursed orthoquartzite & braided-liana mesa dwelling with Hām-grooved lintel and stone hearth.
2. `kor_tepui_longhouse` — Multi-bay clan whistle-rim longhouse with twin portals, liana roof trusses, and continuous Hām melody frieze.
3. `kor_reagent_dryer` — Open-sided coin-tree & wild-silk rack pavilion drying carnivorous pitcher and sundew enzymatic cakes.
4. `kor_silk_span_anchor` — Counterweighted quartzite bollard-house, lashed timber A-frame jib, and wild-silk cable winch (`89x-host-silkhead.js`).
5. `kor_hum_shrine` — Stepped black-quartzite acoustic whistle court with six tuned 6-tone Hām resonance steles and central water-bowl.
6. `kor_obsidian_knapping_shelter` — Lean-to work shelter flaking trench-dome `stone.obsidian.pancake_flaked` cores into blades and mirrors.
7. `kor_lacefan_lantern_post` — Quartzite cairn-socle & twin-arm liana way-post suspending oiled wild-silk and lace-pitcher mist lanterns.

### 2.2 `K7` — Hoar-Table High-Altitude Cold-Turf (`+3,825 m`, `0.99 atm`, `0` Fumarolic Sulfur)
Cold-hardy mountaineer clans of the frosty summit tables (`frostoat`, `orchil` lichen, `ground.peat.black` mires):
8. `kor_hoar_lodge` — Thick battered quartzite berm-wall lodge with wind-baffled entry vestibule and stone-weighted sod/sphagnum cold-turf roof.
9. `kor_hoar_storehouse` — Double-walled quartzite & cold-turf larder storing `frostoat`, `cloudberry`, and Guided Silk-Trail pack loads.
10. `kor_orchil_shed` — Turf-roofed lichen dye shed and lee-court quartzite steeping vats fermenting purple-crimson `orchil` dye cakes.
11. `kor_peat_smokehouse` — Battered stone & turf curing house with covered black-peat drying ricks, smouldering peat fire-box, and stone louver flue.

### 2.3 `K4` / `K5` — Inner-Lake Toad-Men Stilt & Reed Pile Architecture (`-430..-382 m`, `1.60+ atm`)
Amphibious batrachian therians of the warm inner-ring lakes (`Ràv Rìv`, `Hau-Kē`) and Guided Silk-Trail river-pilots:
12. `kor_toad_pile_hall` — Grounded hardwood pile-hall with broad amphibious boarding ramp, bundled-reed (`reed.bundle`) arched vault, and duet croak-gallery.
13. `kor_toad_stilt_hut` — Elevated lakeside stilt dwelling with woven `reed.mat.woven` cane screens, flared reed-thatch hip roof, and waterside landing stage.
14. `kor_guide_canoe_stage` — Pile-supported boat-shed & slipway housing twin reed-lashed guide canoes and an upper pilot watch-deck.
15. `kor_reed_fish_weir` — V-wing wattled reed funnel fence leading to a woven heart-trap and pile-mounted net-tender platform.

### 2.4 `KH6` — `Silkhead` Guild Entrepôt (`932,425`, `-122 m` — Carved Stone, Timber & Non-Ferrous Bronze/Cordage)
Chartered merchant-guild gateway linking Spider Lake silk, `Ham-Tsek` lodestone magnets, local evaporite potash/alkali pans, and the revived `Shell <-> Silkhead` Tentative Imperial Highway:
16. `sh_silk_loft` — Two-storey carved ashlar silk godown with exterior stone/cedar stair to an open-rafter spider-silk reeling & wind-veil loft.
17. `sh_magnet_assay` — Non-ferrous octagonal/square carved-stone lodestone & compass assay hall (**`0` iron/steel fasteners** — 100% cast bronze, jade counterweights, wooden tenons & silk cordage).
18. `sh_potash_works` — Stone furnace-bench with cast bronze evaporating pans, timber ash-leaching hoppers, and crystallized white potash/alkali bays.
19. `sh_highway_customs_gate` — Twin-bastion carved stone customs gatehouse spanning the `Shell <-> Silkhead` Imperial Highway (`3.8 m` clear wagon arch, bronze steelyard gantry, clerk office & upper watch gallery).
20. `sh_spider_smudge_arbor` — Carved stone & cedar trellis arbor draped in catenary `cloth.silk.spider` canopies with terracotta/bronze herbal smudge pots calming live silk colonies.
