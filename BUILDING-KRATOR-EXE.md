# Reconstructing the Latest `Krator.exe` (Godot 4.7.2 Windows Launcher)

`Krator.exe` (paired with `Krator.pck` beside it and `godot/.godot/KratorHost.exe` inside `godot/`) is a zero-console, Defender/McAfee-safe Windows launcher for the Godot 4.7.2 Krator Home Screen (`res://home.tscn`), Worlds Gallery, Character Studio, Thunderdome, and playable Open Worlds.

Instead of compiling an unsigned C/C# wrapper executable that triggers antivirus dropper heuristics, `tools/build_krator_exe.py` hardlinks (or copies) the unmodified official **Godot 4.7.2 Windows 64-bit GUI binary** (`Godot_v4.7.2-stable_win64.exe`) and generates a ~9 KB `Krator.pck` bootstrapper beside it that launches `godot/` directly.

---

## 1. Prerequisites

1. **Git + Git LFS** (`git lfs install` once per machine so packed `.glb`, `.bin`, and `.webp` assets download cleanly).
2. **Python 3.11+** (`py -3` on Windows).
3. **Node.js 18+** *(only needed on a brand-new clone when exporting git-ignored building/vehicle/character GLB packs from `kits/` and `core/charactermodels/`)*.
4. **Official Godot 4.7.2 Windows GUI executable** (`Godot_v4.7.2-stable_win64.exe`, *not* the `_console.exe` binary):
   - Place `Godot_v4.7.2-stable_win64.exe` in `%USERPROFILE%\Downloads\`, `C:\Tools\Godot\`, or the repo root, **or** set `KRATOR_GODOT_EXE=C:\path\to\Godot_v4.7.2-stable_win64.exe`.

---

## 2. Quick Rebuild (Existing Checkout Already Has `godot/data/` Packs)

Because `Krator.exe` boots the live `godot/` project directory beside it, `.gd` and `.gdshader` updates pulled from `origin/main` take effect immediately on next launch. Run `tools/build_krator_exe.py` whenever pulling new CLI shortcuts, setting up a checkout, or refreshing `Krator.exe` + `Krator.pck` (this works even while `KratorHost.exe` is currently running):

```powershell
# 1. Pull latest main and LFS blobs
git fetch origin main
git merge --ff-only origin/main
git lfs pull

# 2. Rebuild Krator.exe + Krator.pck (via the GPU/Godot lane lock if running alongside test lanes)
py -3 tools\harness.py lock --desc "rebuild Krator.exe" --lane auto --stall 2 -- py -3 tools\build_krator_exe.py
```

If no other Godot lane jobs are running on the machine, you can also invoke the builder directly:

```powershell
py -3 tools\build_krator_exe.py
```

To write the launcher to a custom output path:

```powershell
py -3 tools\build_krator_exe.py --out C:\path\to\Krator.exe
```

### Updating a Detached Standalone Launcher Checkout (e.g. `krator-godot-exe`)

If you keep a dedicated launcher folder (such as `C:\Users\<you>\Documents\krator-godot-exe`) detached on a commit with local git-ignored `godot/data/` packs:

```powershell
cd C:\Users\<you>\Documents\krator-godot-exe
git fetch origin main

# If any tracked files were previously synced by hand and match origin/main, reset only matching ones before checkout:
git checkout origin/main
git lfs pull

py -3 tools\harness.py lock --desc "rebuild Krator.exe" --lane auto --stall 2 -- py -3 tools\build_krator_exe.py
```

> **Important:** Never run `git clean -fdx` or `git checkout -- godot` in your launcher checkout, as generated asset packs (`godot/data/kits/`, `godot/data/vehicles/`, `godot/data/characters/`, `godot/data/xanadu-drawn/`, etc.) live under `godot/data/` and are `.gitignore`d.

---

## 3. Full Reconstruction From a Brand-New Clone

On a brand-new clone of `https://github.com/traviso761-debug/krator-master`, reconstruct the `.gitignore`d runtime packs once before launching `Krator.exe`:

```powershell
# 1. Clone and pull Git LFS files
git lfs install
git clone https://github.com/traviso761-debug/krator-master.git
cd krator-master
git lfs pull

# 2. (Optional) Initialize private licensed third-party asset packs if you have access
git submodule update --init godot/assets/third-party/licensed

# 3. Export cultural building kits & vehicles/fauna/props GLB packs into godot/data/
py -3 tools\kit_pack.py --export-glb --out godot/data/kits
py -3 tools\vehicles_pack.py --export-glb --out godot/data/vehicles

# 4. Build MPFB2 character body & garment pieces for crowds, Character Creator, Studio & Thunderdome
py -3 core\charactermodels\tools\make_mpfb.py
py -3 godot\tools\sync_core.py

# 5. (Optional) Export the 33-biome look testbed
py -3 godot\tools\export_biome_testbed.py

# 6. Build Krator.exe + Krator.pck
py -3 tools\build_krator_exe.py
```

---

## 4. Launching & CLI Shortcuts

Double-click **`Krator.exe`** (or pin a shortcut to your Desktop / Taskbar) to open the 4-quadrant **Krator Home Screen** (`res://home.tscn`).

You can also launch directly into any world, arena, or studio tab from PowerShell / Command Prompt:

```powershell
.\Krator.exe                       # Krator Home Screen (Characters + Combat, Biomes + World, Kits, Lore)
.\Krator.exe --gallery             # Full searchable Godot Worlds Gallery
.\Krator.exe --thunderdome         # The Thunderdome fight arena (combatants walk out immediately)
.\Krator.exe --greater-xanadu      # Greater Xanadu open world
.\Krator.exe --citadel             # The Citadel of Erehwon
.\Krator.exe --ehighlands          # Eastern Highlands open world
.\Krator.exe --catch-bowl          # Catch & Bowl open world
.\Krator.exe --se-basins           # South-East Basins open world
.\Krator.exe --creator             # 3D Character & Party Origin Creator
.\Krator.exe --studio              # 5-Tab Character & Wardrobe Studio
.\Krator.exe --combat              # Kenshi+ Combat & Extraplanar Arena Lab
py -3 tools\build_krator_exe.py --list-shortcuts   # Print every supported Krator.exe CLI flag
```
