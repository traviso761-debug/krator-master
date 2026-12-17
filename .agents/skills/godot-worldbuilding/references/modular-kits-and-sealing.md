# Modular Building Kits, Multi-Lineage GLB Sealing & Godot Visual Parity

Distilled from sealing and auditing all 85 Krator settlement building kits (`tools/kit_pack.py`), fixing multi-lineage GLB visual regressions (`marr`, `hykkousoi`, `dasri`, `abyss-salvage`, `highlands-rustic`, `flashing-eye`, `azure-dream`, `qiblai`, `dilihan`, `eastern-abyssal`, `gila`, `tungang`), and shipping the Modular Showcases gallery.

---

## 1. Per-Prototype Registry Reset Across Sealed Closures (`hykkousoi` Swiss-Cheese Shells)

- **Symptom**: Later prototypes in a sealed kit (`hyk_farmhouse_1`, curved barnacle shells) export with missing/chewed-out triangles and floating synthetic doors around `(0, 0, 0)`.
- **Root Cause**: `HYKB.proto` (`settlements/isle-demo/bundles.py`) reset `HYK_PLACED.length = 0` after each prototype *without* clearing companion arrays (`MARKS`, `ROOMS`, `SPOTS`, `WET_DOORS`, `NAV_EXTRA`). Because `HYK.place` assigned `cur.id = HYK_PLACED.length` (`0` on every call!), `MARKS` accumulated `150+` `m.bld === 0` doorway records from every earlier piece in the kit, and `hykCutDoorways(HYK.cur)` punched all previous buildings' doorways out of subsequent curved shells.
- **Fix & Rule**:
  1. Any per-prototype wrapper (`hykProto`, `_ceProto`, `_vProto`, `_ykProto`) that resets a placement counter **must** clear every companion mark, room, spot, door, hollow, and nav array both before and after `place()`.
  2. Pass `{ keepInterior: true }` for walk-up Godot GLBs on hollow shell kits (`hykkousoi`) so inner shell linings (`hkIn`) and floors (`hkFloor`) remain visible through open portals.
  3. In `VERN.build` / `69e-vern-hollow.js` and `tools/kit_pack.py`, assert `C.hollow.length === 0` after `proto()` completes and never silently swallow exceptions inside `VERN.place` (`mar_artisan_court` lost all four walls when an uncaught error aborted before `vnHollowFlush(C)`).

---

## 2. Fallback Daylight Portals vs. Synthetic `KratorKitDoors` Leaves

- **Symptom**: Narrow brown or blue-grey synthetic doors spawn in the middle of wide open bazaar arches (`dasri` `ds_jabal_bakery`), curved shell lips (`hykkousoi`), or ground-level swamp stairs (`abyss-salvage` `swamp_canopy_platform`, `swamp_corduroy_dock`), OR elevated wooden vestibule doors turn into pale-blue `izGlass` window panes.
- **Root Cause**:
  1. `tools/anchor_kit_lighting.py` re-anchored or synthesized fallback daylight portals without preserving `'archway': True`, causing `KratorKitDoors.add_building_doors` to spawn a default hinged leaf inside open arches and stair approaches.
  2. Before raycast anchoring, `habY0 = 0`; on elevated stilt kits (`abyss-salvage`), `F.door` emits a `'dark'` reveal box behind a real `'plank'` door at `y = 1.65–2.85 m`, which `upgradeProtoOpeningsAndGlass` (`y0 > habY0 + 1.45`) misclassified as an upper-storey window void and converted into `izGlass`!
- **Fix & Rule**:
  - Always preserve `'archway': True` on raycast-anchored and fallback portals in `tools/anchor_kit_lighting.py` and propagate `archway: !!(rd.archway || kitMeta.archway_only_doors)` in `computeProtoLighting` (`tools/kit_pack.py`).
  - Set `'archway_only_doors': True` on kits that already bake ornate/plank leaves or tent flaps (`dasri`, `abyss-salvage`, `hykkousoi`, `kimr`, `scyvoi`, `ash-nomads`, `desert-nomads`, `tents`).
  - Set `'no_void_synth': True` whenever a stilt kit already emits explicit glass (`YOPEN.glass`) and uses `'dark'` door reveals above `y = 1.5 m`.

---

## 3. Merged Bucket Material Tagging (`45-kit.js`) & Thin-Sheet Backface Culling

- **Symptom**: Merged surfaces (`MTRI`, `MQUAD`, `SECTOR`, `LATHE`, `ABYSS.sail`, `ABYSS.grid`) export to Godot with `fam: null, lib: null` (rendering flat grey/untextured), and 3-walled open dock sheds look like a single floating wall from across the deck.
- **Root Cause**: `emitBuckets()` in `settlements/locus/src/45-kit.js` stamped `mat.userData.fam = B.fam`, whereas `emitMerged()` only set `mesh.userData.fam = fam` on the `THREE.Mesh`, leaving `mat.userData.fam` undefined when `KCITY.flattenProto` read material metadata. Single-sided `THREE.FrontSide` `F.quad` walls also culled inner backfaces on open-front lean-tos.
- **Fix & Rule**:
  - Stamp `mat.userData.fam = fam` on every material created by `emitMerged()`.
  - Use `THREE.DoubleSide` on thin sheet families (`corrugate`, `canvas`, `cloth`, `rust`, `plank`), build walk-in dockside cabins as enclosed 4-walled structures with framed doorways (`F.box` wall thickness `>= 0.12 m`), and pass `{ faces: 'tios' }` on stepped `SECTOR` amphitheater risers so inner step risers (`'i'`) are never culled.

---

## 4. Multi-Lineage Sealing & Geometry Alignment Traps

1. **`vnHole` / `vnPatchClear` / `vnCorniceBand` Outside `iziz-vernacular`**:
   - Defined in `70-vern-dwellings.js` (not `BUNDLE_BASE`). Always provide shims in `_seal_vernacular` (`tools/kit_pack.py`) and guard `typeof vnHole === 'function'` in vassal helpers (`kits/marr/src/69n-mar-helpers.js`).
2. **`VERN.place` `o.w = 1` Wealth vs. Metre-Width Collision**:
   - `VERN.place` passes `{ w: 1 }` (`0/1/2` wealth tier). Builders that read `o.w` as a footprint width in metres (`flashing-eye`, `azure-dream`, `qiblai`) crush `24–32 m` courtyards into `1 m` corner piles! Always guard with `(o.w == null || o.w <= 2.5) ? defaultWidth : o.w`.
3. **Balcony Brackets Over Pend Archways (`highlands-rustic`)**:
   - Uniformly spaced diagonal struts (`hnABAivani`) and off-center rear galleries drop timber struts straight into open stone pend archways (`hl_rus_pend_tenement`, `hl_rus_burgh_gate`). Pass `avoidSpans` (`[[uLo, uHi], ...]`) so struts snap onto solid flanking piers, and verify **both front (`+D/2`) and rear (`-D/2`) elevations** in Vulkan Forward+.
   - Replace procedural canvas `VPLANE` cutouts (`hLaceB`, `hLaceV`) with real 3D pierced timber `BufferGeometry` at seal time so fretwork never exports as solid black rectangles.
4. **Collinear Pivoted Sweeps (`gila` Shadoof)**:
   - Compute lever/crane beam endpoints along a single unit vector `P_pivot + s * D` (`s in [-L_back, +L_front]`) rather than eye-balled endpoints, and drop counterweight/bucket ropes vertically (`-Y`) from exact tip coordinates.
5. **No Baked Mannequins, Stand-In Box Fauna, or Floating Geometry in Building Kits**:
   - Never emit `figB`/`figH` peg townsfolk, primitive box/ball livestock (`xnYak`, `hnRUBeast`, etc.), or `cls: 'life'` `kits/fauna` meshes into settlement building kits; settlements spawn rigged `KCharFigure` citizens and live `KratorFauna` via `userData.faunaSockets`.
   - Enforce `pieceMinY <= 0.15 m`, zero footprint-escaped world-coordinate leaks, and connected-component grounding (`tools/check_kit_proxies.py` and `tools/check_kit_floating.py`).
6. **6-Seed Modular Export & Lighting Test Parity**:
   - Export `6` variants (`v0..v5`) for every modular piece (`_is_modular_piece_key` in `tools/kit_pack.py`, never clamped back down by `pInfo.variants`), expose the `★ Modular Showcase (N×6)` street matrix in `godot/kits_inspector.gd`, and mirror every `KitLighting.ELECTRIFIED_DEFAULT_KITS` addition in `godot/tests/kits/kits_lighting_test.gd` (`--kits=<id>`).
7. **Tetrastyle Porticos, Ring Verandas, Pitched Spandrels & Open Courtyard Galleries (`dalab`, `talovolci`, `xanadu`)**:
   - Widen central intercolumniation on 4-column (`tetrastyle`) porticos (`innerU >= doorW / 2 + colR + 0.18`), half-step circular ring-veranda posts (`(k + 0.5) / n * TAU`) so `k = 0` never lands at `a = 0` in front of the door, and split forecourt pergolas/benches clear of `±(porticoW / 2 + 0.6 m)` (`dalab_healers`, `dalab_noble_b`).
   - Never extend rectangular wall spandrels or pediment backing boxes into pitched gable/hip volumes where eaves drop below `wallTop` (`talovolci`), and recess courtyard room ranges `>= 1.8 m` behind `{ open: true }` arcades with soffit ceilings and upper balustrades (`xa_serai` `riwaq`) so arches never fill with opaque mud backing.

---

## 5. Ruined Skyscraper Host & `KRAND`-Dependent `hykkousoi` Sealing Traps (`export_ys_ruins_glb.py`)

1. **`hykkousoi` Missing `08-core-rand.js` (`KRAND`) in `_seal_vernacular`**:
   - `tools/kit_pack.py`'s `hyk: True` path wraps `settlements/isle-demo/bundles.py` (`bundle_hykkousoi`) without `core/rand/08-core-rand.js`, silently skipping 7 `KRAND`-dependent pieces (`hyk_pearlmongers_guild`, `hyk_house_rich_1..3`, `hyk_shop_pearl`, `hyk_shrine_tides`, `hyk_shrine_seagods`). Export those 7 pieces via `python3 settlements/ys/tools/export_ys_ruins_glb.py --extra-hyk` (`ys-hyk-extra.glb`) without touching `tools/kit_pack.py` (which 14 page builds read).
2. **`KDOOR` / `KGLASS` / `KDOOR_LEAF` Scope for `69e5-iziz-openings.js`**:
   - Any custom sealer concatenating `69e5-iziz-openings.js` must load `core/door/{10-core-door,20-core-glass,30-core-door-leaf}.js` in `pre_core` via `kp._concat_bound(pre_core)` and bind `KDOOR`, `KGLASS`, `KDOOR_LEAF` into the closure, or `KGLASS.pane` throws `ReferenceError`.
3. **6-Registry Material Stamping on Adapted `HOSTSPEC_*` Skyscrapers**:
   - `settlements/ys/src` skyscraper and civic ruin builders draw from `MAT`, `HAC_MAT`, `HBH_MAT`, `HFT_MAT`, `HBS_MAT`, and `HST_MAT`. Stamp `m.userData.fam` across all six tables (remapping clean `white -> whiteWorn` and `concrete -> concreteR` on `d >= 1` ruins) before `_ysrProto()` runs so zero surfaces export with `fam: ""`.
4. **`buildSkyH` `d = 1` Implicit `H * 0.7` Shear, `spireY` Mast & `hkBarnB` Speck Bloat**:
   - At `d = 1` with `cutY == null`, `71-sky-h.js` shears the Warden keep at `H * 0.7 = 231 m` and omits the spire (`if (cut == null)`), while `HOSTSPEC` `crownY = 318` and `spire = 371` float `hyk_pharos_crown` `87 m` above the keep and trigger a `60 m` nacre mast (`74e-hyk-pharos.js` `bw.y < top + 5`). Pass explicit `cutY: 228` and `host.rec.spireY = null` on `d >= 1` ruined hosts, and clear 8-cm `KIT.items.hkBarnB` micro-speck spam (`43,040` tris/host) before `kbake()` (`5.24M -> 1.63M` tris, `327 MB -> 146 MB`).

---

## 6. Porting Web-Only Kits: `NEW_KITS` Sealers, Unstamped Families & Floating-Audit Causes (kit ports, 2026-12-15)

From sealing the web-only building kits into Godot packs (`tools/skipped_kits_sealers.py` `NEW_KITS`: glass-eaters, xanadu-bandits, fellbands, ifrilen, salt-thirsters, tin-skulls, dust-devils, highland-reivers, lake-pirates, archmen, hullfall), wiring their textures (`godot/krator/multikit_city.gd` `KIT_TEX_FALLBACKS`, `FAM_ALIASES`, `KIT_TRIPLANAR`) and clearing every `kit_pack.py --audit-floating` finding at the source.

1. **A New Kit Is a `NEW_KITS` Row and a Sealer, Never a Fork of `kit_pack.py`**:
   - `tools/skipped_kits_sealers.py` imports its own copy of `kit_pack` as `_kp`. Wrap `_kp._load_mod(...)` or a bundle's `files()` to add a kit's extra sources, then call the stock `_kp._seal_*`. Register under the spec id: a sealer that reuses a parent's tail registers as the parent (`fellbands` "did not register" until the `"tungang"` name was replaced).
   - After adding kits run `--manifest` and copy `kits/kits-manifest.json` to `godot/data/kits/` by hand; list faction kits in `godot/krator/gallery_nav.gd` `FACTION_KITS`.
   - `ReferenceError: X is not defined` in `--smoke` means a donor file the web page loads is missing from the seal (`KCAMP`, `KTAGS`, `LOCUS`). The abyss mode of `_seal_yuni_family` needs `kits/locus/src/64-locus-core.js` and `64-locus-plants.js` before `abysskit.FILES`, or every `LOCUS.*` piece aborts (`BUILD_ABORT no such plant salt_rice_stand`). Where else: any lineage that reads a sibling kit's helpers (check a page's `build-inputs.json` against the seal's file list).
2. **Textures: A Surface With No Family Stays Flat in the Exe**:
   - `STAMP_MATS_JS` stamps `userData.fam` only from enumerable MAT tables. A lazy getter (`MP.MAT = function(){...}`) or a kit's closure table (`_TBK.MAT`) stamps nothing, so the glTF material name decides: `mp.panel` matched no family and left 78k triangles (39.5% of metropolis) untextured; tabisti-desert was 100% untextured. Fix at the source (`m.userData.fam = '<family>'`) or stamp the closure table in the sealer. Audit the untextured share of every new pack with a mirror of `_match_family`.
   - UVs not in metres (voth-colony) smear a texture: list the kit in `multikit_city.gd` `KIT_TRIPLANAR` instead of re-UVing.
   - `FAM_ALIASES` applies to every kit that lacks the family: prefer a source stamp to a generic alias such as `panel`.
3. **Floating-Audit Findings, by Cause (Each Recurs Across Kits)**:
   - **Decoration drawn where a door leaf is.** `svLeaf` leaves become moving doors, so anything drawn in the doorway hangs in the air when the leaf is ajar (tin-skulls hatch strip, archmen carved bands). Put it on the lintel or jamb, or use the leaf's own `style` (`core/door/30-core-door-leaf.js` `STYLES`: plank, panel, banded...). Where else: every kit's `*Leaf(` helper that draws after calling `svLeaf`.
   - **Two angle conventions.** Kits mix bearings (x = sin b, z = cos b) and angles (x = cos a, z = sin a). archmen `amA(b) = PI/2 - b` goes negative past PI/2, and a skip test of `a` and `a + TAU` never matched it, so zig-zag strokes were painted across doorways. Compare wrapped differences: `((a - mid) % TAU + 1.5*TAU) % TAU - PI`. Where else: any ring-wall helper with a gap test (`amGapsA` users, other round-house kits).
   - **Hung things with no hanger:** ward discs, shells, scale pans, paddle racks, helmet rails, a shutter on a wall that was never drawn. Every hung item needs its cord, peg or post.
   - **Seated on a nominal height, not the drawn one:** the Reivers' lookouts stood at the record's `cliff` while the gorge draws each stretch at 0.8–1.2 times it (now `RVHOLD.rimAt`); a `flatRoof` top is its parapet (H + .65), not the deck (H + .25); `F.edome` stands on its `ly`; a turned `P.cyl` (rx = PI/2) runs out from its base point, so a gun barrel stood beside its mount.
   - **Supports narrower than their load:** an upturned boat stands on its gunwales at ±beam/2; trestles must span the beam.
   - **Fix the shared helper, not the instance** (one `tsHelmRow` fix cleared 4 pieces in 2 kits). Then re-audit every kit that reads it, rebuild every page whose `build-inputs.json` lists the file, re-export the packs at the variant counts they had (`--variants` defaults to 1; read the `#n` suffixes in the old `.glb.json`), and re-capture any `tools/modhouse` kit whose sources changed (`KCAP_REBUNDLE=1`; `godot/tests/kmod_kits_test.gd -- <kit>`, whose "the index lists the kits" check wants two or more kits and fails when the run is filtered to one).
4. **Shared Checkout and the Exe**:
   - A merge in a shared checkout reset uncommitted files twice (edits replayed from the transcript). Commit after each change.
   - A running Godot (the owner's exe) locks `godot/data/kits/*.glb`. Copy the `.glb` before its `.glb.json`, so a failed copy never leaves a new sidecar beside an old pack, and retry in the background rather than stopping a process you did not start.

---

## 7. Native Building Packs From Python, the Shared texDir & Station Water Buckets (sweep 2026-12-16)

1. **Native Buildings From Python, Not JS Kits (`godot/tools/_native_building_kit.py`)**:
   - `Piece` / `write_pack` give every piece its lighting meta (`interiorBox`, portals with `walkFrom`/`walkTo`, fixtures, rooms, `wallProbes`), which `godot/tests/native_buildings_test.gd` walks with the esper capsule (`--pack=<pack>`). The kernel's header is the API doc. One builder file per pack and one agent per pack worked across 16 packs and 223 pieces. (sweep 2026-12-16, rebuild-triage)
   - `furnace(flue=None)` added a second flue beside a builder's own stack, and a crow gable falsely triggered the "own stack" skip; a builder with its own stack opts out with `stack_check` (bf435e6d9, 61604f2f8). (sweep 2026-12-16, rebuild-triage)
2. **One Shared texDir, Files Named by Content**:
   - Write each baked material's maps once to `godot/data/buildings/tex`: `pack.json` families `<culture>.<role>.<hash8>`, files `m<hash8>.{albedo,orm,normal}.jpg`, the packs recorded per family, and orphans pruned on every write. The GLB embeds no images and `extras.fam` names the family; `KratorMultikitCity._upgrade_kit_scene_materials` and `KratorKmat._tex_shared` already resolve it (the library shader reads roughness from `.g`, so an ORM works as roughnessMap). The content hash dedupes across cultures (bronze, fabric, felt, hide, liquid, metal and plank are the same maps everywhere: civic-law went from 291 files to 177), and it is what took the all-packs test from 24.7 GB to 0.63 GB ([pitfalls.md §42](./pitfalls.md)). Check any other pack writer that embeds library maps against it. (sweep 2026-12-16, rebuild-triage)
3. **Station Exports Carry Baked Duplicate Waters**:
   - The page exporter (theodiga-export.js, `world.json` buckets) writes every water twice: the page's own water mesh (`water_still`, `water_flow`, `water_fall`, `water_plunge`) and a copy baked into a material bucket on the library shader. Theodiga's bucket_9 sat 0.2 m over the reservoir with a glossy tiled map: an even lattice of glints and a seam at the lake. `xa_dam.strip_water_buckets` frees every bucket whose parts are all `water:` (e9bd87342). **It could also hide** in any `KratorWorld.build` export with a `water` section (other page exports, testbed stations, towns): audit bucket labels for `water:` wherever water looks doubled, glinty or seamed. (sweep 2026-12-16, water-rollout)
   - A bucket's label lists its parts as `kind:name, kind:name`, and names can hold commas ("water:The lake, at the Notch's sill"): read the parts by their `kind:` prefix with a regex, never split on `", "`, and keep a test negative for it. (sweep 2026-12-16, water-rollout)
- **A pack drops canvas-drawn textures** (post-apoc `TEX.chain`; the Thunderdome, 2026-12-17) and its `plain` family comes
  out dark green. Find a surface's family by `city.protos[...]["surfaces"][i]["fam"]`, not the material's name. Owed:
  `tools/kit_pack.py` carrying alpha-cut canvas textures.
