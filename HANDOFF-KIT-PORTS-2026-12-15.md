# Kit ports to Godot: lessons and open items (2026-12-14/15)

The web-only building kits sealed into Godot packs (`tools/skipped_kits_sealers.py` NEW_KITS: glass-eaters,
xanadu-bandits, fellbands, ifrilen, salt-thirsters, tin-skulls, dust-devils, highland-reivers, lake-pirates, archmen,
hullfall), their textures wired (`godot/krator/multikit_city.gd` KIT_TEX_FALLBACKS, FAM_ALIASES, KIT_TRIPLANAR), and every
`kit_pack.py --audit-floating` finding in them cleared at the source. Branch `claude/merge-1205`. A fuller session note
with shot paths is in the side-session notes folder (`kit-ports/HANDOVER-kit-ports.md`).

These belong in the godot-worldbuilding skill (`references/modular-kits-and-sealing.md`, a section 6) and its `.agents/`
and `.codex/` copies. The session could not write there (its edits to agent skills were refused by its permission mode),
so they are here for whoever can.

## 1. A new kit is a NEW_KITS row and a sealer, never a fork of kit_pack.py

- `tools/skipped_kits_sealers.py` imports its own copy of `kit_pack` as `_kp`. Wrap `_kp._load_mod(...)` or a bundle's
  `files()` to add a kit's extra sources, then call the stock `_kp._seal_*`. Register under the spec id: a sealer that
  reuses a parent's tail registers as the parent (`fellbands` "did not register" until the `"tungang"` name was replaced).
- After adding kits run `--manifest` and copy `kits/kits-manifest.json` to `godot/data/kits/` by hand; list faction kits
  in `godot/krator/gallery_nav.gd` FACTION_KITS.
- `ReferenceError: X is not defined` in `--smoke` means a donor file the web page loads is missing from the seal (KCAMP,
  KTAGS, LOCUS). The abyss mode of `_seal_yuni_family` needs `kits/locus/src/64-locus-core.js` and `64-locus-plants.js`
  before `abysskit.FILES`, or every `LOCUS.*` piece aborts (`BUILD_ABORT no such plant salt_rice_stand`). Where else:
  any lineage that reads a sibling kit's helpers (check a page's build-inputs.json against the seal's file list).

## 2. Textures: a surface with no family stays flat in the exe

- `STAMP_MATS_JS` stamps `userData.fam` only from enumerable MAT tables. A lazy getter (`MP.MAT = function(){...}`) or a
  kit's closure table (`_TBK.MAT`) stamps nothing, so the glTF material name decides: `mp.panel` matched no family and
  left 78k triangles (39.5% of metropolis) untextured; tabisti-desert was 100% untextured. Fix at the source
  (`m.userData.fam = '<family>'`) or stamp the closure table in the sealer. Audit the untextured share of every new pack
  with a mirror of `_match_family`.
- UVs not in metres (voth-colony) smear a texture: list the kit in `multikit_city.gd` KIT_TRIPLANAR instead of re-UVing.
- FAM_ALIASES applies to every kit that lacks the family: prefer a source stamp to a generic alias such as `panel`.

## 3. Floating-audit findings, by cause (each recurs across kits)

- **Decoration drawn where a door leaf is.** `svLeaf` leaves become moving doors, so anything drawn in the doorway hangs
  in the air when the leaf is ajar (tin-skulls hatch strip, archmen carved bands). Put it on the lintel or jamb, or use the
  leaf's own `style` (`core/door/30-core-door-leaf.js` STYLES: plank, panel, banded...). Where else: every kit's
  `*Leaf(` helper that draws after calling `svLeaf`.
- **Two angle conventions.** Kits mix bearings (x = sin b, z = cos b) and angles (x = cos a, z = sin a). archmen
  `amA(b) = PI/2 - b` goes negative past PI/2, and a skip test of `a` and `a + TAU` never matched it, so zig-zag strokes
  were painted across doorways. Compare wrapped differences: `((a - mid) % TAU + 1.5*TAU) % TAU - PI`. Where else: any
  ring-wall helper with a gap test (`amGapsA` users, other round-house kits).
- **Hung things with no hanger:** ward discs, shells, scale pans, paddle racks, helmet rails, a shutter on a wall that was
  never drawn. Every hung item needs its cord, peg or post.
- **Seated on a nominal height, not the drawn one:** the Reivers' lookouts stood at the record's `cliff` while the gorge
  draws each stretch at 0.8-1.2 times it (now `RVHOLD.rimAt`); a `flatRoof` top is its parapet (H + .65), not the deck
  (H + .25); `F.edome` stands on its `ly`; a turned `P.cyl` (rx = PI/2) runs out from its base point, so a gun barrel stood
  beside its mount.
- **Supports narrower than their load:** an upturned boat stands on its gunwales at +-beam/2; trestles must span the beam.
- Fix the shared helper, not the instance (one `tsHelmRow` fix cleared 4 pieces in 2 kits). Then re-audit every kit that
  reads it, rebuild every page whose build-inputs.json lists the file, re-export the packs at the variant counts they had
  (`--variants` defaults to 1; read the `#n` suffixes in the old `.glb.json`), and re-capture any `tools/modhouse` kit whose
  sources changed (`KCAP_REBUNDLE=1`; `godot/tests/kmod_kits_test.gd -- <kit>`, whose "the index lists the kits" check
  wants two or more kits and fails when the run is filtered to one).

## 4. Shared checkout and the exe

- A merge in a shared checkout reset uncommitted files twice (edits replayed from the transcript). Commit after each change.
- A running Godot (the owner's exe) locks `godot/data/kits/*.glb`. Copy the `.glb` before its `.glb.json`, so a failed copy
  never leaves a new sidecar beside an old pack, and retry in the background rather than stopping a process you did not start.

## Open

- eastern-abyssal: abyss_house_mid's herbs stand 0.19 m off the kits/catalog planter (MED; the planter is the catalog's).
- salt-thirsters: sthf-gate / sthf-culvert HIGH is the wicket on the gate's door leaf (a Godot door), not a fault.
- tools/modhouse/captured.json: its archmen, salt-thirsters and tin-skulls rows carry their own kit_pack spec; kit_pack now
  lists those ids, so the rows could drop `spec` (captures pass either way).
- The exe copies of metropolis, eastern-abyssal, abyss-salvage and tabisti-desert waited on a Godot lock (a background
  retry copies them; check the exe's `.glb` dates).
