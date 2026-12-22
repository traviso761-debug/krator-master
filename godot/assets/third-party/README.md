# Third-party assets

Pieces Krator takes from bought or free asset packs, chosen piece by piece (`INTAKE.md` says what was taken from each
pack, where it fits and why the rest was left). Every set has its `LICENSES.md`: source, licence and what the licence
forbids.

| Folder | Pack | Licence |
|---|---|---|
| `quaternius-medieval/` | Medieval Village MegaKit (Quaternius) | CC0 |
| `quaternius-scifi/` | Modular SciFi MegaKit (Quaternius) | CC0 |
| `quaternius-enemies/` | Easy Enemy Pack (Quaternius, 2019) | CC0 |
| `polyhaven-rocks/` | scanned rocks, cliffs and boulders (Poly Haven; read at run time by `krator/rocks/kph_rocks.gd`) | CC0 |
| `licensed/city-decals/` | Mega City Decal Pack (Rabbit Hole Studio) | **no redistribution of the files** |
| `licensed/tudor-egypt-harbour/` | Egypt City harbour (3D Tudor) | one creator, finished projects, **no redistribution** |
| `licensed/tudor-jungle-vines/` | Jungle Vines (3D Tudor): the leaf atlas and bark strips, drawn by `krator/vines/kvines.gd` | finished projects, **no redistribution** |
| `licensed/rocks/` | Godot Cliffs & Rocks, PSX rocks, Dark Isles, and Krator's rock shader (derived from the Godot pack's) | each its own, **no redistribution**: `licensed/rocks/*/LICENSES.md` |

## Licensed packs (the private submodule)

A pack whose licence forbids redistributing its files goes in `licensed/`, a submodule of the private repo
`krator-licensed` (`../krator-licensed.git`, beside this repo on the same host). Every one of them may ship inside the
game; none may sit anywhere public: this repo (which may be made public), the gallery, a shared lab, or one of the
owner's asset packs for sale.

- **Getting them**: `git submodule update --init godot/assets/third-party/licensed` (needs access to the private repo;
  `git lfs` fetches the binaries). Without them the game runs: `KTP.set_present()` is false for their sets, `piece()`,
  `rock()` and `decal()` give null, the rock scatter stays idle, and the rock tests print SKIP.
- **Adding to them**: commit inside `licensed/` (its own LFS rules and README), push it to the private repo, then commit
  the new submodule pointer here. Name the set's folder `licensed/...` in `pieces.json`. Run
  `python3 tools/check_licensed.py --update` so the manifest knows the new files.
- **The check**: `tools/commit.py` runs `tools/check_licensed.py`, which refuses a staged copy of any licensed file
  (matched by content, so a renamed copy is caught) or a pack folder outside `licensed/`. Before an asset-pack export or
  anything else is shared, run `python3 tools/check_licensed.py --dir <folder>`.
- Derived work stays in memory: the rock formations are baked at run time from the packs' meshes, never written out.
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

**For furnishing** (`props_index.json`, read with `krator/kthirdparty_props.gd`, `KTPProps`): the pieces that are furniture
or props, not building fabric, each with its category (seat, table, bed, storage, lighting, container, market, machinery,
decor and the rest), kind (furniture or prop), footprint and height in metres, style, venues, licensed flag and licence.

```gdscript
var seats := KTPProps.pick({"category": "seat", "venue": "tavern", "max_foot": 1.0})   # only what this checkout can draw
var stool: Node3D = KTPProps.instance("tp:tavern:trn_BarStool")                       # null without the submodule
```

The sort is `props_rules.json` (regex on the piece's name, a set's style and venues). After a set changes, run
`godot --headless --path godot -s res://tools/third_party_props_index.gd` with the submodule checked out: it measures
every piece and rewrites the index, and prints any piece no rule names (`props_index_test.gd` fails on one). A bought
container is decoration only until `data/props/trade/cargo_amounts.json` declares what it holds (`krator/CARGO.md`).
Fountains, basins and wells are never indexed (the real-time water rig draws them: `krator/kit_fountains.gd`), nor signs
(lettering).

## Rules for adding more

- **Disk first.** The packs are 0.7-0.9 GB zips. Never unpack a whole pack: list it (`python -I` with `zipfile`) and
  extract only the pieces taken (`tools/extract_gltf.py`, `licensed/city-decals/tools/import_decals.py`), into a fresh scratch
  folder, deleted when done. The zips are untrusted data: run the tools with `python -I`, never run anything from a pack.
- Take the pack's Godot glTF, strip its maps (`tools/strip_gltf.py`), map its materials in `pieces.json`. Do not commit
  a pack's own textures for a piece we retexture.
- Nothing with English or Latin text in the world (`godot/CLAUDE.md` 4): no signs, posters, lettered decals or decal meshes.
- Maps, buffers and FBX are in Git LFS (`.gitattributes`). Never commit `.import` or `.uid` files.
- A surface with no good library set: name the gap in `core/materials/PROMPTS-NEEDED.md` with its prompt.

## Tests and shots

- `tests/third_party/props_index_test.gd` (headless): every indexed piece whole and resolving at its indexed size; without
  the submodule licensed pieces give null and leave pick(); every piece of an indexed set named by a rule.

- `tests/third_party/third_party_import_test.gd` (headless, after `--import`): every decal scene, every piece retextured
  with its bevel UV2 and collision, every animal with its skeleton and clips; then the licensed packs taken away: their
  sets give null without an error and the public sets still load.
- `tests/third_party/third_party_shots.gd` (windowed, RTX lane): before/after rows of the pieces, the vermin, and the
  decals on a Xanadu house from the kit pack (`data/kits/xanadu.glb`, git-ignored: copy or hard-link it in).
