# Character, Garment & Arsenal Rules (`core/charactermodels/`)

Activate `.agents/skills/character-modeling/SKILL.md` (and read `references/garments-and-armor.md` or `references/arms-props-and-godot-native.md`) before editing bodies, `tools/garments/`, armor, weapons, or `data/*.json`.

1. **Zero Regression & RGB Layer Audits**:
   - Single-wall trunks only (`faulds=0` on `torso`; mount tassets on `legs`, capes/packs on `back`). Always run `_pre_expand_trunk_for_sleeves(trunk, slvs)` before conforming sashes, gorgets (`role='band'`), or belts.
   - Anchor rigid `slot='back'` gear onto a two-surface `_dorsal_pad` (`+12 mm` inner face, `+52..55 mm` outer face, `.no_conform=True`, `role='drape'`) with a flush `5×7` `closed=False` patch (`Rule D_back` bypass) and zero front chest straps in `back`.
   - Run an RGB layer-segmentation visual check (`Idle`, `Walk`, `Turn`) + `check_garment_regressions.py` + `check_twin.py` before finishing.
2. **Sculpted 3D Armor, Spherical Helmets & Livery Harmony**:
   - Use double-sided `solidify_plate_grid` (`plate_forge.py`) with `fabric='metal.*'`, smooth female sternum-cleavage bridging, spherical `forged_skull_bowl` domes (`f_brow >= 0.62`, `f_low = -0.09`, zero ogive apex bulbs), and **outside-in** facial/visor raycasts (`0.035 < r < 0.190`, `+19 mm` nose clearance).
   - Coordinate armor trim/plumes/sashes with the culture's existing weapons and shields in `data/props.json`, and enforce strict lore material taboos (Kimr `0.00` metalness; Lizardmen/Zeijani `0x0` ferrous iron; zero cross-cultural glyph borrowing).
3. **Non-Destructive Arms Intake & `peoples.json` Invariants**:
   - Never call `import_arms.import_all()`; merge additive `*_manifest.json` batches only. Respect `LeftHand` pinky-vs-thumb (`-Y` thumb) vs `RightHand` (`+Y` thumb, `+Z` knuckles) and `"grip": "trigger"` (`+Z` barrel) frames, and strip static Meshy bowstrings before grip centering.
   - In `data/peoples.json`, positive crowd tier shares must sum to `1.000000`, all `0.0`-share bosses/PCs must sit strictly last, and `hair` arrays must be non-empty.
   - Sample outward-facing chest/sleeve UV text stencils at `1.0 - u` (avoid clockwise mirror flip), author cultural body paint (`Painted Men`, `Beast Riders`) as `skin_detail` shader masks rather than tight mesh shells, and never invoke paid Meshy APIs without explicit owner sign-off.
