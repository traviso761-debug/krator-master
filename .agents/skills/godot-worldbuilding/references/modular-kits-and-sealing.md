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
