# Catalog Furniture & Modular Prop Rules (`kits/catalog/`)

Activate `.agents/skills/krator-props-and-furniture/SKILL.md` before authoring or editing `FURN({...})` entries, generic goods, or interior sets.

1. **Wave 1/3 Sculpted Silhouette Bar & Zero Untextured Surfaces (No `F.box` Soup)**:
   - **Nothing may ever be untextured**: every `F.*` primitive MUST pass a valid `family` mapped in `kits/catalog/materials.json` (using `FAMILY_SPLITS` in `core/catalog/krator-furniture-core.js` where needed), and every `.glb` prop/setpiece must carry `TEXCOORD_0` + `TANGENT` + PBR `baseColor`/`normal`/`metallicRoughness` textures (never bare `COLOR_0` vertex color).
   - Every common/court piece must combine turned `F.lathe` profiles, curved `F.tube` legs/ribs/frames, articulated architectural joinery, hardware bosses, and `128 px/m` `F.decal` canonical script/dials (`0` English text), respecting `SPEC.md` origins/anchors, `FURN_HEM = 1.1 m` wall-hanging clearance (`test-hems.js`), and `0` coaxial or coplanar Z-fighting (`kits/catalog/verify.py --assert`).
   - Pre-Cataclysm English markings are permitted *only* on salvaged Ancient chassis/Vault/radio plates paired with local scripts (`lore/tongues-of-krator.html`); everyday items use `0` English.
2. **Cultural Material Laws & Modular Cargo**:
   - Enforce strict cultural material taboos (e.g. Kimr `0.00` metalness; Lizardmen/Zeijani zero ferrous iron). Keep bulk trade containers pan-cultural (`min_y = 0.000 m` in `godot/data/props/trade/`) with swappable `Socket_Emblem` / `Socket_Seal` / `Socket_Flourish` attachments rather than duplicating containers per town.
3. **Zero Orphaned Assets**:
   - Wire `100%` of new indoor/both `FURN` keys into `kits/interiors/src/30-programs.js` + `kits/interiors/sets/<culture>.js`, rebuild `kits/catalog` and `kits/interiors` (`0` audit errors), and re-export `godot/data/vehicles/catalog-props.glb` + `godot/data/kits/kits-manifest.json` when syncing to Godot.
