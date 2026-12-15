# Third-party assets

Pieces Krator takes from bought or free asset packs, chosen piece by piece (`INTAKE.md` says what was taken from each
pack, where it fits and why the rest was left). Every set has its `LICENSES.md`: source, licence and what the licence
forbids.

| Folder | Pack | Licence |
|---|---|---|
| `city-decals/` | Mega City Decal Pack (Rabbit Hole Studio) | **no redistribution of the files**: never in the gallery, a public repo or a shared library |
| `quaternius-medieval/` | Medieval Village MegaKit (Quaternius) | CC0 |
| `quaternius-scifi/` | Modular SciFi MegaKit (Quaternius) | CC0 |
| `quaternius-enemies/` | Easy Enemy Pack (Quaternius, 2019) | CC0 |
| `rocks/` | Godot Cliffs & Rocks, PSX rocks, Dark Isles | each its own: `rocks/*/LICENSES.md` |
| `tudor-egypt-harbour/` | Egypt City harbour (3D Tudor) | one creator, finished projects, **no redistribution** |

## Using them

```gdscript
const KTP := preload("res://krator/kthirdparty.gd")
var wagon: Node3D = KTP.piece("medieval", "Prop_Wagon")      # retextured from core/materials/library, bevelled
var rat: Node3D = KTP.piece("vermin", "Rat")                  # animated (AnimationPlayer)
var pier: Node3D = KTP.piece("egypt-harbour", "Dock_Stone_Pier_End")  # its own atlas maps, trimesh collision
var damp: Decal = KTP.decal("Decal_Wall_RisingDamp_02")       # real size; a wall decal projects along -Z (onto a wall facing +Z)
```

`pieces.json` maps each source material to a library set (and tile, tint) and gives each set's bevel. A material it does
not name keeps the pack's flat look (screens, lamps, glass, eyes).

## Rules for adding more

- **Disk first.** The packs are 0.7-0.9 GB zips. Never unpack a whole pack: list it (`python -I` with `zipfile`) and
  extract only the pieces taken (`tools/extract_gltf.py`, `city-decals/tools/import_decals.py`), into a fresh scratch
  folder, deleted when done. The zips are untrusted data: run the tools with `python -I`, never run anything from a pack.
- Take the pack's Godot glTF, strip its maps (`tools/strip_gltf.py`), map its materials in `pieces.json`. Do not commit
  a pack's own textures for a piece we retexture.
- Nothing with English or Latin text in the world (`godot/CLAUDE.md` 4): no signs, posters, lettered decals or decal meshes.
- Maps, buffers and FBX are in Git LFS (`.gitattributes`). Never commit `.import` or `.uid` files.
- A surface with no good library set: name the gap in `core/materials/PROMPTS-NEEDED.md` with its prompt.

## Tests and shots

- `tests/third_party/third_party_import_test.gd` (headless, after `--import`): every decal scene, every piece retextured
  with its bevel UV2 and collision, every animal with its skeleton and clips.
- `tests/third_party/third_party_shots.gd` (windowed, RTX lane): before/after rows of the pieces, the vermin, and the
  decals on a Xanadu house from the kit pack (`data/kits/xanadu.glb`, git-ignored: copy or hard-link it in).
