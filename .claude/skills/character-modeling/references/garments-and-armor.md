# Procedural Garments, RGB Layer Audit & 3D Forged Armor (`tools/garments/`)

## 1. Helper API & Coordinate Traps
- **`assemble_garment(gid, label, slot, culture, parts, **kw)`**: Exact positional order; call directly with literal `culture` at `args[3]` so AST culture inference works. Custom `_assemble()` wrappers MUST emit `"made_by": "garments"` and `"_body": body`, and only add `'Human.nipple'` to `hide_parts` when `not open_torso`.
- **`head_frame()` & `head_landmarks_exact()`**: Unpack `a, b, up, bk, left = head_frame()` (forward is `-bk`; zero `a[0]`/`b[0]` `+2.5 mm` asymmetry for sagittal badges). `head_landmarks_exact()` is a 10-tuple `(a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, x_eye)`.
- **`first_hit(o, d, maxd)`**: Returns a **scalar `float` distance** (or `None`), NEVER a 3D point (`pt = o + d * (float(d_hit) + clearance)`).
- **`P(base, weave=0.07, bands=(), panels=(), fabric=None)`**: Pass `fabric=` and `panels=[PN(...)]` by keyword; register any new `core/materials/` texture set in `paint.py:FABRIC` or its grain map is silently ignored; guard unpulled Git LFS pointer stubs (`os.path.getsize(p) > 2048`).
- **Return shapes & dynamic body landmarks**: `crossed_sash` returns a single `Part` (one diagonal baldric, not an X); `sleeves`, `trousers`, `boots`, `sandal`, `full_gloves`, `pack_straps`, `turban`, and `cuirass_plate` return `list[Part]`. Read `core.TOP`, `core.WAIST`, `core.CROTCH`, `core.KNEE`, `core.ANKLE` dynamically *after* `set_body(body_id)`. Pass `'wrist'` or `'elbow'` (never floats) to `sleeves(gid, end, ...)`, and `f0=0.0` so `start_back = 0.048` seals the armpit.

## 2. Layer-Audit Intersection Windows (Zero Clipping & Zero Floating)
Run an **RGB Layer-Segmentation Audit** (distinct solid RGB per skin/under-layer/outer-layer in `Idle`, `Walk`, and `Turn`) plus `tests/check_garment_regressions.py` on every new wardrobe:

1. **Single-Wall Trunks Only (`Rule A` / `Check #5`)**: Never stack two concentric closed `torso_tube`s (`Rule A` expands inner sleeved trunks `+12.5 mm` at armscyes straight through outer vests) and never stack two full-length concentric cloth skirts. Build one multi-band trunk (`TOP - 0.004 .. WAIST - 0.058`) + `stand_collar` + proud `52`-col gorget/yoke + proud `52`-col belt (`z_top >= WAIST + 0.020`).
2. **Pre-Expand Armscyes Before Conforming Overlays**: Always call `_pre_expand_trunk_for_sleeves(trunk, slvs)` *before* conforming sashes, baldrics, gorgets, or belts against `[trunk]` (never include `slvs` in `_dense_surface_pts` or overlays pull onto outstretched forearms and fail `|x| > 0.36` `Hips` weight checks).
3. **Two-Surface `_dorsal_pad` + `5×7` Open Patch (`Rule D_back` vs. `18 mm` Float Cap)**:
   - `Rule D_back` pulls closed rigid `slot='back'` items inward to `30 mm` (inside `40 mm` coats), while bare-body float checks fail if `_dorsal_pad`'s inner face exceeds `18.0 mm` off bare skin.
   - **Recipe**: Build a contoured 3D `_dorsal_pad` (`out=np.array([0.0, 1.0, 0.0])`, `role='drape'`, `.no_conform=True` on every `back` `Part`) with **inner face at `+12 mm`** off bare back and **outer mounting face at `+52..55 mm`**, add a flush `5×7` `closed=False` lashing-mat patch (`has_back_cape = True`), weld rigid packs `-2.5 mm` into the outer face (`blob()` rear hemisphere sits at `-0.125 * size[1]`, not `-0.5 * size[1]`!), and keep front chest straps in `slot='torso'`, never `slot='back'`.
4. **`Idle` Clavicle-Dive & Lumbar Cape Suck-In**:
   - Wide collars/gorgets/shawls must use **`role='band'`** (never `role='collar'`, which pitches downward with `Neck` in `Idle`) clamped medial to `abs(J('LeftArm')[0]) - 0.006`.
   - Dorsal cloth capes (`slot='back'`) keep scapular rows `0..3` at `+14..22 mm` (`< 36 mm` `Gate 5B`) with a monotonic posterior slope (`dip <= 4 mm`, `Gate 5D`/`5F`) down to `+84 mm` at `CROTCH` and **zero** rigid sub-parts in the same `.glb`.
5. **Wrist-in-Glove & Trouser-in-Boot Tucks (`Gate 7` / `7B`)**:
   - Taper `28`-col wrist sleeves (`ease_end = 0.0078`) inside `+6.5..8.0 mm` proud body-skinned cuffs/vambraces (`< 17.5 mm` off bare wrist); always use `full_gloves()` for articulated finger joints.
   - Taper trouser ankles (`ease_end = 0.0078`) inside `+6.5..8.5 mm` proud boots (`flare <= 0.008`, sole `y >= 0.000 m`). Never include `'_foot_'` in a sandal GID without setting `pt.role = 'band'` on straps.
6. **Fixed-Size Rigid Geometry Over Stretched Cloth Paint**: Buttons, buckles, medallions (`|x|~0` snapped directly to centerline vertices at `+4 mm` to avoid female sternum-valley float), belts, and dangling sequins/chains should be 3D geometry (`<= 4 mm` gap for buttons, `+9.2..12.5 mm` for pouches) rather than painted onto high-strain midline cloth textures.
7. **Therian, Beast-Head, Fur & `peoples.json` Rules**:
   - Digitigrade peoples (`mod_legs_*`) strip `legged=True` pants at runtime -> use `legged=False` (`hides <= 40`, `"fits_beast": True`) open-seat kilts clearing sacral tails.
   - Beast headpieces set `fits_beast=True, covers_face=False, covers_hair=True`; filter `|x| < 0.25` on `mod_head_frog.glb` (hand webs!) and keep `open_torso=True` on `lizardmen` torsos to preserve neck crests and on furred vests to preserve pelt shells.
   - In `peoples.json`, positive crowd shares MUST sum to **`1.000000`** with all `0.0`-share bosses/PCs placed **strictly last** (`10-rig.js` fallthrough bug), and `hair` hex arrays must never be empty (`[]`).
8. **Un-Mirrored UV Text Stencils & `skin_detail` Body-Paint Masks**:
   - Parametric torso/sleeve tubes whose `u` wraps clockwise mirror glyph/letter stencils horizontally when viewed from the front (`GEOMECH.` trap); sample outward stencils at `1.0 - u` and verify legibility in Vulkan Forward+ screenshots.
   - Author cultural body paint/tattoos (`Painted Men` woad/ochre, `Beast Riders`, ritual ash) as `skin_detail` shader masks on the body skin material rather than tight concentric mesh shells, and register new extraplanar presets (`ls_001..`) with bounds-safe preset mapping in `kchar_extraplanar.gd`.

## 3. Sculpted 3D Armor, Spherical Helmets & Livery Harmony (`plate_forge.py`)
1. **Watertight Forged Thickness & Metallic PBR**: Never leave armor plates as paper-thin 1-sided cloth sheets. Solidify open curved plates via `solidify_plate_grid(..., thick=0.0042, rim_lip=0.0018)` with explicit `fabric='metal.steel' | 'metal.bronze' | 'metal.gold' | 'metal.brass'`. Bridge female cuirasses smoothly across the sternum cleavage valley (no "spandex boob-plate" cave-in), keep `cuirass` single-wall above `WAIST - 0.048`, and mount `forged_tassets` / `hinged_tassets` on `slot='legs'` (`UpLeg`-weighted).
2. **Spherical Helmet Bowls (No Ogive / "Butt-Plug" Spires)**:
   - Never raycast `first_hit` at climbing axis heights *and* multiply by a dome taper, or pull crown zeniths into pointed bulbs.
   - Anchor `c_dome = a + up * (max(f_brow, 0.58) * h_span)` at a fixed mid-cranium spherical center, sweep upper hemisphere rays `0 -> pi/2` at `+17.5..19 mm` skull clearance (`f_brow >= max(f_eyes + 0.09, 0.62)`, `f_low = -0.09` full occiput), cap sagittal comb height (`<= 3.5 mm` unless a seated `host_part=bowl` plume crest is requested), and extrude rear lobster-tail neck guards from `bowl.P[0]` (never `strap()`).
3. **Outside-In Visor & Face-Collar Raycasts (MakeHuman Oral Cavity Trap)**:
   - MakeHuman's `Human.body` has an internal mouth/throat bag at `r ~ 0.0435 m`, and male nose tips reach `r ~ 0.152 m` (rejected by `< 0.145 m` outlier filters!).
   - Always cast facial/visor rays **outside-in** (`t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30); r_skin = 0.30 - t_in` with `0.035 < r_skin < 0.190`) + `>= 19 mm` outer offset before `solidify_plate_grid`, and pass `covers_face=True, covers_hair=True` whenever rims drop below pupil height (`Gate 2E`).
4. **Outfit ↔ Weapon ↔ Shield Color Coordination & Cultural Material Taboos**:
   - Before choosing trim, plume, sash, or shield-boss colors for military tiers, inspect the culture's existing weapons and shields in `data/props.json` / `pieces/props/` and bind matching heraldic accent hexes across armor trim, crests, scabbards, and shield fields.
   - Enforce strict lore taboos across garments, arms, AND props: **Kimr** = `0.00` metalness (bone/ivory/obsidian/chitin/hide only); **Lizardmen & Zeijani** = `0x0` ferrous iron/steel (bronze/jade/obsidian or nacre/chitin/`Ṣilbaru` silver); **Shumari `-ko` cadets** = zero crimson; **zero cross-cultural script/glyph borrowing** (e.g., never stamp Eternian ideograms onto Yuni hazmat gear).
