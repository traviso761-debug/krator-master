# Weapons, Shields, Hand Props & Godot-Native 1K PBR Pipeline

## 1. Hand Grip Frames & Weapon / Prop Pitfalls (`skeleton.json`)
- **Never Run `import_arms.import_all()`**: Its cleanup loop deletes existing `pieces/props/*.glb` and `props.json` entries absent from temp folders. Always write additive per-batch `*_manifest.json` scripts merged non-destructively.
- **`RightHand` vs. `LeftHand` Mirror Basis Trap (`Pinky` vs. `Thumb`)**:
  - Both `hands.R.grip` and `hands.L.grip` have `+X` out of the palm and `+Z` along curled knuckles. By right-hand rule (`X × Y = Z`), **`+Y` points past the THUMB on `R`, whereas `+Y` points past the PINKY on `L` (`-Y` is thumb-side on `L`)**!
  - **Melee Blades (`R`, `+Y` blade)**: Inward-curving sabres/cutlasses/talwars/machetes place the **convex cutting edge toward `+Z`** (knuckles); forward-curving falxes/kukris/kopises place the **concave inner belly toward `+Z`**. Scabbards (`kind: "sheath"`, `hand: "L"`) place the mouth near `[0, 0.04, 0]` and chape down `-Y` curving toward `+Z`, linked two-way via `"sheath"` and `"for_weapon"`.
  - **Shields (`L`, `"low_turn": 90`)**: Never use `ptp(Z) > ptp(Y)` aspect-ratio auto-rotation (turns wide bucklers/barrel shields `90°` sideways!). Map front artwork `+Z -> -X` (outward from left forearm), splice a rear handle on `+X` if absent, and apply `rot_x(180)` so top maps to `-Y` thumb-side, with slight external forearm clearance angle so rims never clip `LeftForeArm`.
  - **Upright Cups, Lota & Bowls (`upright: [0, 1, 0]`)**: Keep `50-figure.js` and `kchar_figure.gd` symmetric (`m.rotation.x = PI` + negated `upright[1]`/`point[1]` on `'L'`) so left-handed vessels never twist the wrist `180°` upside down. For snouted species (`lizardmen`), offset edible/drinkable `point` targets `+0.268 m` forward to clear the maxilla.
- **Firearms (`rifle` / `pistol`), `crossbow`, & Bows**:
  - `"grip": "trigger"` weapons orient **muzzle/barrel along `+Z`** (NOT `+Y`!), top sights `+Y`, buttstock `-Z`, with `"stock"` and two-hand `"support"` vectors in `props.json`.
  - **Meshy Bows**: Strip static molded bowstring vertices along the chord *before* centering `[0,0,0]` on the wooden riser (limbs `±Y`, string side `-Z`), then emit live `"string"`, `"arrow"`, and `"arrow_arm": 1.65`.
- **Dynamic 3-Node Verlet Tassels & Flails (`Tassel_0 -> Tassel_0_tip`)**:
  - Node `0`: rigid prop (`[0,0,0]` at grip) -> Child `Tassel_0` at socket with `extras: {"l1": L1, "l2": L2}` and geometry `[0,0,0]..[0,0,+L1]` -> Grandchild `Tassel_0_tip` at `[0,0,+L1]` with geometry `[0,0,0]..[0,0,+L2]`.

## 2. Godot-Native 1K PBR Character Pipeline (`godot/tools/godot_native_garments/`)
When building Godot-only kits (`scyvoi_native.py`, `zeijani_native.py`, `shumari_native.py` -> `merge_native_overlay.py`):
1. **Zero Core Drift**: Write exclusively to `godot/tools/godot_native_garments/` and `godot/data/characters/{godot_native_peoples.json,godot_native_props.json,mpfb_*/kit_godot_native.json,pieces/...}`. Never touch `core/charactermodels/` so `check_twin.py` and `sync_core.py --check` remain untouched.
2. **Per-Pixel Multi-Material Single-Wall Garments (`kchar_push.gdshader`)**:
   - Sample `core/materials/patterns/*/normal.jpg` + procedural height-field relief (quilted *kazaghand*, *kozane* lames, scales, pleats, glyphs) into OpenGL tangent-space `normalTexture` (`+Y` up, Lengyel `TANGENT` attribute required!).
   - Pack per-material zones into `orm_tex` (`R = baked crease/cavity AO`, `G = Roughness`, `B = Metallic`) so a single watertight garment simultaneously renders glossy lacquer (`rough=0.18`), hammered metal (`metal=0.92`), and matte felted cloth (`rough=0.86` with cloth-only velvet `RIM`), plus optional `etex` `EMISSION` for bioluminescence/cybernetics.
3. **Texture Encoding & RAM Eviction Budget**:
   - Never embed three lossless `1024×1024` PNGs per `.glb` (`~1.5 MiB`/file on disk, `~12 MiB` uncompressed `Image` RAM per cached `GLTFDocument` piece). Encode `1024×1024` Albedo + Normal as **JPEG Q95** and `ORM` at **`512×512`** (or import to VRAM-compressed `.scn`/`.ctex`), and evict `KCharFigure._cache` between culture sweeps in headless tests.
4. **Headless Preload & Quaternion Normalization**:
   - Preload `kchar_native_kits.gd` explicitly in `kchar_figure.gd` and `sim_crowd.gd` so `--headless -s` tests resolve without prior `--import`, and normalize `_bf_clip` / `_bf_kept` quaternions in `kchar_figure.gd`.
