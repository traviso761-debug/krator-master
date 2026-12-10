# Modular House Architecture (`KMODHOUSE`) & Cultural Sub-Register Runbook

Distilled from building and verifying 15+ procedural modular building kits (`eternian`, `yusar`, `marr`, `pylon`, `shumari`, `talia`, `dilihan`, `iziz-ancient`, `iziz-vernacular`, `shell`, `chichani`, `voth`, `voth-scrap`, `zeijani`, `dasri`, `tungang`) across `core/modhouse/` and Godot `Kits Inspector`.

---

## 1. Strict 3-Layer `extra/` File Split & Sealing Contract

Keep procedural modular house engines cleanly separated into three fragments under `kits/<kit>/extra/` (or `src/` for standalone modular-first kits like `kits/yusar/`):

1. **`88p-<pfx>-mod-record.js` (`[G data]`) — Pure Grammar & Record Generator**:
   - Calls `KMODHOUSE.create(...)` to map `(archetype, wealth, register, seed, opts)` to a deterministic structural record `H`.
   - **Hard lint invariants**:
     - Zero `THREE`, `document`, or `window` DOM calls (runs in bare Node in `< 1 s`).
     - Zero `x || <non-zero>` numeric defaults on fields where `0` is valid (`ORNUM` in `check_source.py` / `check_port.py` — always write `x == null ? dflt : x`).
     - Declare explicit **`lockedSlots`** so caste, wealth, or ideological taboos cannot drift under random mutation or `detailMix` (e.g., `rich`-only porphyry/gilt/electric lumen on `talia` and `iziz-vernacular`; `0%` hexagons on `yusar`; `0%` Heir-face reliefs on `eternian` Unpainted Exiles).
     - Declare **`graftSlots`** (`roofEdge`, `balcony`, `fenestration`, `threshold`, `signage`, `courtyard`) wired to `core/modhouse/20-modhouse-donors.js` for subtle (`<= 0.20` `detailMix`) cross-cultural boundary grafts.
2. **`88q-<pfx>-mod-parts.js` (`[draw]`) — Socketed 3D Part & Graft Drawers**:
   - Pure geometry emitters consuming `H` sockets (masonry plinths, bay walls, eaves, galleries, dormers, threshold lintels) with every accessory anchored within `<= 0.05 m` of its host wall/beam (zero floating lanterns, plaques, or struts; pass `avoidSpans` around archways and portals).
   - Unique global function prefix per file (`check_assembly.py`).
3. **`88r-<pfx>-mod-houses.js` (`[draw]`) — Kit Piece Registration & `H.interior` Handoff**:
   - Registers `defBuilding` / `VERN.def` modular archetypes (`nv: 6` or `8`), exposes per-seed `variantDims(v)` so lot packers and gallery street matrices space footprints accurately, flushes hollow walls (`C.hollow.length === 0`), and emits seed-qualified `H.interior` (`key: H.key + '@' + H.seed`).
   - **Backwards-compatible `kit_bundle.py`**: Keep `bundle(modular=False)` default-compatible with existing fixed-count kit tests (`test-dasri.js`, etc.), enabling `modular=True` for `dist/<kit>-modular.html` and `tools/kit_pack.py`. **Never** redeclare `var KMODHOUSE = ...` after `core/modhouse/10-core-modhouse.js` (`const KMODHOUSE` `SyntaxError`).

---

## 2. Sub-Registers vs. Standalone Zero-Copy Kits

- **Encode as Sub-Registers Inside One Kit (`kits/eternian`)** when variants share core masonry, carpentry, and material packs:
  - Example (`ETMOD`): `state` (`85%` hexagonal cellular pavilions / `15%` rectilinear canal-front infill), `farport_high` (hybrid stone podium + timber upper), `farport_low` (`100%` pegged-oak knockdown timber cribs on floodable wharves), `yusar_graft` (frontier salvage conduits grafted onto stone shells), and `exile` (**Unpainted Exiles**: `100%` Heir-face-free chiselled blank lintel scars, unpainted lime/timber, secular syndicate/scholar interiors).
- **Split Into a Standalone Zero-Copy Kit (`kits/yusar`)** when silhouette, structural taboo, and lighting diverge completely:
  - Reuse existing `core/materials/` WebPs via `materials.json` `srcTex` pointers (zero duplicated texture blobs, zero backwards dependency edges into `settlements/`), enforce structural taboos (`0%` hexagonal geometry), and register default lighting mode in both `KitLighting.ELECTRIFIED_DEFAULT_KITS` and `godot/tests/kits/kits_lighting_test.gd`.

---

## 3. Mandatory 3-Suite Fast Node Gate (`< 8 s` Total, Before Any Browser/GPU Run)

Every modular kit must ship and pass three headless Node suites in `kits/<kit>/tests/`:
1. **`test-modular.js` (`10,000–30,000` seeds)**: Asserts schema completeness, `lockedSlots`, caste/ideology orthodoxy (`0` forbidden motifs across `10k` seeds), signature diversity (`>= 60%` unique), and `detailMix` donor graft firing.
2. **`test-modular-draw.js`**: Runs headless `THREE` draw across all modular keys × `6+` seeds + donor grafts, checking finite vertex coordinates, `0` `NaN`s, `pieceMinY <= 0.15 m`, footprint containment, `0` unflushed hollows, and `0` unassigned materials.
3. **`test-modular-interiors.js` (`1,000+` seeds)**: Verifies seed-qualified `H.interior` (`<key>@<seed>`), `KWALK` stair/door reachability across all storeys, furniture orthodoxy (`auditOrthodoxy`), and non-clipping room polygon insets (`>= 0.25 m` inside polygonal/hex walls).

## 4. Deploying a Modular Kit in a Settlement (Fulcrum, 2026-12-08)

- Bundling the kit is not deploying it: name its defs in the grammars. Spread each house and shop weight over the fixed
  piece and the frames (`o: {frame}` per piece), and keep some fixed pieces among them.
- Seed each house from its lot, `o.seed = KRAND.child(world, site.id)` and `o.id = site.id`: the def's `nv` variants give
  six houses per frame, so a ward repeats them.
- A modular def's `w`/`d` is its frames' lot with the yard. A fit or footprint check reads the drawn record's frame
  (`REG` record `.etmod.frame`: `hex.R`/`hex.ap`, `rect`, `podium`, plus the stair and a bay), not `DEFS[key]`.
- Test the mix: the modular share of dwellings and shops, and the number of frames used.

---

## 5. Portal, Portico & Veranda Axis Clearance (`dalab_healers`, `dalab_noble_b`, `tallwalls`)

- **4-Column (`Tetrastyle`) Portico Bay Widening**: Uniform spacing (`-half + i * sp` for `nCols = 4`) places the two inner columns at `u = ±half / 3` (`±0.77 m` on a `5.8 m` portico), encroaching into `1.8–2.2 m` central doorways. Explicitly widen the central bay (`inner4 = Math.min(half - (colR * 2 + 0.34), Math.max(half / 3, doorW / 2 + colR + 0.18))` in `dnThracianPortico`).
- **Circular Ring-Veranda Half-Step**: Placing `n` veranda posts around a round house at `a = k / n * TAU` always drops `k = 0` at `a = 0` dead-center in front of the `+Z` portal (`dalab_noble_b`). Offset ring posts by half a bay (`(k + 0.5) / n * TAU`) and align radial exterior stairs to the exact doorway bearing (`tallwalls` roundhall).
- **Clear Forecourt Sightlines**: Never span a continuous sun-pergola, bench row, or awning post pair across `x = 0` in front of a central stair or portico (`dalab_healers`); split forecourt shade structures into symmetric flanking bays outside `±(porticoW / 2 + 0.6 m)`.

---

## 6. Hollow Drum, Vestibule & Inset-Body Doorway Reachability (`DMOD`, `XMOD`)

- **Consistent Hollow Drum Wrapping**: Never bypass a kit's hollowable wrapper (`dnDrum` in `88o-dalab-hollow-drum.js`) with raw `kput('dEarthDrum')` on enterable towers (`dalab_watchtower`), and wire operable `IZDOOR.leaf` + `vaThreshold` + `vnStoop` on modular round-drum dwellings (`88q-dalab-mod-parts.js`).
- **Projecting Vestibules / Dromoi (`dalab_seed_bank`)**: A solid stone vestibule box placed proud of `R_drum` blocks entry into the hollow drum behind it. When `VERN.cur && VERN.cur.hollow`, draw two flanking side piers + overhead lintel instead of a solid block, and extend `hitDrum` + `vaThreshold` across the vestibule depth.
- **Battered / Inset Interior Set Bodies (`xa_rich_c`)**: When an interior set body declares `inset: true` inside a battered outer wall, its planned door `d.at` sits `0.35–0.70 m` inside the outer wall plane, missing `vnFaceOf`'s `0.35 m` tolerance. Probe `0.35..0.75 m` outward along the door normal in `vaPlanDoors` when matching hollow faces.
