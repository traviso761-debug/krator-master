# Hand-off: the asset packs, for Antigravity (2026-12-17)

You are picking up work that a Claude Code session did from 2026-12-15 to 2026-12-17. You have none of that conversation, so
this file holds what you need and says where the rest is. It replaces `HANDOFF-ASSET-PACKS-2026-12-15.md` wherever the
two disagree.

**The goal:** sellable asset packs, made by renaming, cleaning and adding to what the Krator repo already holds. Nothing
in a pack may be recognisable as Krator: no names, lore, sign writing or sigils.

## Where things are

| What | Where |
|---|---|
| Open this folder | `C:\Users\travi\Documents\krator-master\.claude\worktrees\handoff-asset-packs-review-42d97e` |
| Branch | `claude/handoff-asset-packs-review-42d97e`, six commits of its own, none of them on `claude/merge-1205`. **Local only: never pushed** |
| The exported packs | `C:\Users\travi\Documents\krator-packs\`: `Cargo`, `Caravan`, and `mycelia-shots` (14 pictures) |
| Godot 4.7.2 | `C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe` |
| Blender 4.5 | `C:\Users\travi\Tools\blender-4.5\blender.exe` (not on the PATH) |

**Work in that folder, not in the main checkout** (`C:\Users\travi\Documents\krator-master`): the packs are not in it.

**Everything is committed on that branch, but nothing is pushed**, so this machine holds the only copy. Other sessions read
`HANDOFF-PACK-LESSONS-2026-12-16.md` from that folder: leave it in place, and do not switch the folder to another branch.

## Read, in this order

1. This file.
2. `ASSET-PACK-PLANS.md`: the plan for all five packs, with a "Started" account of packs 1 and 2 and the owner's answers.
3. `tools/pack/README.md`: every pipeline tool, its commands, and what Godot does with a pack file.
4. `godot/mycelia/PLAN.md`, for pack 3.
5. `ASSET-PACK-NOTES.md`, "Ideas for Krator build quality": what the bought packs taught. Read it when a question of
   packaging comes up.
6. `AGENTS.md` and `godot/AGENTS.md` for the repo's rules. They are older than some of the rules below; where they differ,
   these hold.

The skills for this work are in `.agents/skills/`: `krator-props-and-furniture` for props, `godot-worldbuilding` for
Mycelia.

## State of each pack

| Pack | State |
|---|---|
| 1. Cargo and Commodities | Exported: 175 props in 242 files, 178 MB, 0 lint errors, 5 warnings |
| 2. Caravans and Camps | Exported: 142 files, 709,552 triangles, 0 lint errors, 7 warnings; 48 camps and 4 scenes |
| 3. Mycelia (the Rift as a glowing fungal forest) | A working Godot scene: 37 of about 60 species. Not exported |
| 4. Skyroost (one giant tree town, with flight) | Plan only |
| 5. Suvarna (Southeast Asian settlement kit) | Plan only |
| Town Lite (the simplified sim for packs 4 and 5) | Plan only |

The counts for packs 1 and 2 were checked again on 2026-12-17, with the four pipeline tests: 52, 17, 13 and 116 checks, 0
failed. Every file of both packs loaded in Godot when exported. Mycelia's own test last passed on 2026-12-16 (2,151 checks, 0
failed) and its code has not changed since. **No pack is ready to sell**: see the next section.

## What to do next

### 1. Finish Mycelia's first round

Open `mycelia-shots` first. What I see in those pictures:

- **The stems stop short of the caps.** It shows on the green-lit parasol in `mycelia_grove_h01.png` and the top tier of the
  pagoda in `mycelia_giant_h01.png`. `MyMesh.parasol` (`godot/mycelia/my_mesh.gd`) draws the gill surface `0.68 * dome_h -
  0.04` m above the point it is given, with a hole of a tenth of the cap's radius in the middle. The species end their
  stalk at that point. On a full-grown parasol the gap is about 0.8 m. Carry the stalk on into the cap, and add a
  test that finds the gap, because no present check looks for it. The calls to go through are `my_species.gd` lines 217,
  250, 281 and 521, and `my_kin.gd` lines 140, 165, 381, 404 and 521. The pagoda's lower tiers are fine: the stalk runs on
  through them.
- **The glowing undersides look flat**, like cut paper, with a jagged rim. They want shading towards the stem and more
  points round the edge.
- **The ground has sharp, knife-edge crests** near the camera, and the texture stretches on steep walls. The plan's answer is
  a set of modular wall tiles.
- **A hard line crosses the top of the overview**, where the fog meets the sky.

Then the rest of the plan: about 23 more species, two lighter copies of each tree plus a far-distance stand-in, wall and
ground tiles, the export, and four scenes at 60 frames a second.

### 2. Finish the shared pipeline, which every pack needs before it can be sold

None of this is built:

- **FBX**, through Blender. `tools/pack/README.md` says Blender is missing; it is at the path above.
- **Collision shapes and lighter copies (LODs)** inside each file.
- **A licence and credits file.** The owner has to settle the wording first.
- **Store pictures**: a cover, a sheet for each category, a short preview.
- **Unity and Unreal checks.** I found neither on this machine. Until a pack has been opened in one, say only that it ships
  glTF, not that it works there.

### 3. Pack 1's leftovers

- 24 sources are held back because Krator writing or marks are painted into their textures. Rebuild each from its builder in
  `godot/tools/` with a plain plaque. Do not paint over the texture.
- Only each prop's first material was read for painted marks. The second materials still need looking at.
- Three scenes are planned: a warehouse, a dockside, a market row.

### 4. Pack 2's leftovers

- Carts shown loaded with pack 1's goods, and camp gear set inside the tents as well as round them.
- A fresh export of the tents kit: the one used is from 2026-12-08 and lacks one later cloth style.
- The animals and carts are plain, low-poly game models that only hold up at a distance. Better ones mean new models.

## The owner's rulings

- Godot first, then Unity, then Unreal.
- The owner pays for Meshy and Tripo, so models made with them may be sold. **Ask before spending credits.**
- Sacred imagery is fine. Buyers "can remix with credit".
- Mycelia is a scene of its own, the size of the original Rift station. Its canyons were to be "more sinuous and spread
  out", with undergrowth and mycelial grass. Both are done.
- Pack 2 had to include wagons and pack animals that the goods load onto. Done.
- Pack 5 gets a floating market with a scripted market day, and a muay thai arena and martial arts school with a scripted
  fight.
- Every pack gets a private fingerprint file (`packs/<pack>/fingerprints-*.json`), so copies can be recognised. Never ship it.

**Still for the owner to decide:** the pack names; the licence wording; whether the drawn marks without writing may stay (15
entries in pack 1's `marks` list and 6 in pack 2's).

## Rules

**Bought packs** (Sandial, V2KID and others; the archives are in the owner's Downloads folder):

- Take ideas only. Never copy their code, models or textures into the repo or a pack. Sandial's licence forbids use in
  competing packs, and V2KID's forbids training AI on the files.
- Never commit them or anything rendered from them. Do not run their scripts.

**What may not go in a pack:** the CMU motion-capture clips, any audio, and `kits/arcoforte` or `kits/cascade`. Credit the 38
CC-BY hair and beard items if they are used. The store page must say that AI was used.

**Writing painted into a texture is the hard part of the clean-up.** A name check cannot find it. Look at the sheets from
`tools/pack/sheet.py` after every export.

**The repo:**

- Godot is the only target. HTML is retired: build no pages and republish no gallery.
- Exported packs go to `krator-packs`, never into the repo.
- Commit only when the owner asks, with `python tools/commit.py -F msg.txt`. Never `git add -A`, never a bare `git stash`, and
  never commit `.uid` or `.import` files. Do not push or open a pull request unless asked.
- Run the targeted tests, not the full `tools/test_all.py`.
- The owner's shell is PowerShell.

**The machine:**

- Other sessions share the two graphics cards. Every Godot run, headless too, goes through `tools/harness.py lock`, at most
  two at once. `python tools/harness.py lanes` shows the queue.
- Keep at least 20 GB free on C: (34.7 GB free on 2026-12-17).
- Most binaries in this folder are small Git LFS pointers. The exporters read the real files from the LFS store. The 26
  texture sets Mycelia uses are already here in full. Pull others one at a time with `git lfs pull --include="<path>"`.
- **Do not judge looks from a headless run.** Make pictures on a graphics card and look at them.

## Commands

Run these from the folder above.

Pipeline tests:

```powershell
foreach ($t in 'glb_lint','finish','fingerprint','camp') { python "tools/pack/test_$t.py" }
```

Read back an exported pack:

```powershell
python tools/glb_lint.py C:\Users\travi\Documents\krator-packs\Cargo --pack packs/cargo/pieces.json
```

```powershell
python tools/glb_lint.py C:\Users\travi\Documents\krator-packs\Caravan --pack packs/caravan/pieces.json
```

A trial export. The exporter **deletes the pack folder at `--out` before it writes**, and it replaces the fingerprint file
unless it is told not to. So use a new folder and `--no-fingerprints` until you mean to release:

```powershell
python tools/pack/export.py cargo --no-fingerprints --out C:\Users\travi\Documents\krator-packs\try
```

```powershell
python tools/pack/export_rigs.py caravan --no-fingerprints --out C:\Users\travi\Documents\krator-packs\try
```

Export Cargo first: Caravan's loading tables are only written when Cargo is in the same folder.

Test Mycelia:

```powershell
python tools/harness.py lock --lane auto --stall 30 -- C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe --headless --path godot -s res://tests/mycelia_test.gd
```

Take Mycelia's pictures at 01:30 (use `--hour=19` for dusk):

```powershell
python tools/harness.py lock --lane rtx --stall 15 -- C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe --path godot res://mycelia.tscn -- --hour=1.5 --shots=C:/Users/travi/Documents/krator-packs/mycelia-shots
```

## Merging later

`claude/merge-1205` has taken over part of this pipeline and changed it. A trial merge on 2026-12-17 conflicted in five files:
`tools/glb_lint.py`, and in `tools/pack/`: `glb.py`, `godot_check.py`, `test_glb_lint.py` and `engines/godot/check_pack.gd`. Both
sides have real changes, so join them by hand and run the tests above. Do not take one side whole. The longer it waits, the
harder it gets; ask the owner when to merge.

## What is running elsewhere

Four jobs that grew out of the pack study are with other sessions: arena seats, a furnished teahouse and street, a Thunderdome
arena, and a street check. They are game work, not pack work. Leave them alone.

## To start

Paste this into Antigravity with the folder open:

> Read HANDOFF-ASSET-PACKS-2026-12-17.md and follow it. Start with "What to do next", part 1: look at the pictures in
> C:\Users\travi\Documents\krator-packs\mycelia-shots, then fix the gap between the stems and the caps in Mycelia and add a
> test for it. Show me new pictures before you go further. Do not commit or push unless I ask.
