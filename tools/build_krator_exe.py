#!/usr/bin/env python3
"""Build `Krator.exe` — a McAfee/Defender-safe, zero-console Windows launcher for the Krator Gallery & Studio Labs.

Why this never triggers antivirus false positives:
  Instead of compiling an unsigned C#/C++ wrapper `.exe` that antivirus heuristics flag as a
  process-spawning dropper, `Krator.exe` is an unmodified copy/hardlink of the official Godot 4.7.2
  GUI binary (`Godot_v4.7.2-stable_win64.exe`), paired with a tiny ~3 KB `Krator.pck` bootstrapper
  pack right beside it (and a pack-less hardlink `godot/.godot/KratorHost.exe` for the live project).

Double-clicking `Krator.exe` (or pinning/shortcutting it to your Desktop or Taskbar from any working
directory) opens `res://gallery.tscn` in the live `godot/` checkout with zero console window.

CLI flags supported directly on `Krator.exe` (both `Krator.exe <flag>` and `Krator.exe -- <flag>` work,
as well as `godot --path godot res://gallery.tscn -- <flag>` and `res://character_lab.tscn -- <flag>`):

  Gallery & Labs Hub:
    Krator.exe                  -> Krator Home: four areas and the character button (`res://home.tscn`)
    Krator.exe --gallery        -> Krator Worlds — Godot Gallery, everything in one list (`res://gallery.tscn -- --gallery`)
    Krator.exe --labs           -> Gallery pre-filtered to `Labs & Tools` (`res://gallery.tscn -- --labs`)

  5-Tab Character Studio (`res://character_lab.tscn`):
    Krator.exe --studio         -> Tab 1: Character & Wardrobe Studio (`--tab=wardrobe`)
    Krator.exe --wardrobe       -> Tab 1: Character & Wardrobe Studio (`--tab=wardrobe`)
    Krator.exe --anim           -> Tab 2: Animation & 6-Body Posture Lab (`--tab=anim`)
    Krator.exe --arms           -> Tab 3: Arsenal, Grip & Livery Lab (`--tab=arms`)
    Krator.exe --combat         -> Tab 4: Kenshi+ Combat & Extraplanar Arena (`--tab=combat`)
    Krator.exe --trade          -> Tab 5: Jobs, Hero Stations & Caravan Trade Lab (`--tab=trade`)

  Shaders, World Inspectors & Playable Worlds:
    Krator.exe --look           -> Material, Bevel & Weathering Look Lab (`res://look_lab.tscn`)
    Krator.exe --kits           -> Walkable 3D Building Kits Inspector (`res://kits_inspector.tscn`)
    Krator.exe --objects        -> Krator Objects, Furniture & Trade Cargo Inspector (`res://vehicles_inspector.tscn`)
    Krator.exe --biomes         -> 33-Biome Godot Look Testbed (`res://biome_testbed.tscn`)
    Krator.exe --demo           -> Vertical Slice Playable Demo Hub (`res://demo_launcher.tscn`)
    Krator.exe --skywatch       -> Skywatch Priory & Karavan-Pet (`res://skywatch.tscn`)
    Krator.exe --oidong         -> Oidong Valley & Longsong Open World (`res://walk.tscn`)
    Krator.exe --ehighlands     -> Eastern Highlands Plateau Open World (`res://ehighlands.tscn`)
    Krator.exe --greater-xanadu -> Greater Xanadu (`res://xanadu_open.tscn -- --drawn`)
    Krator.exe --xanadu         -> Greater Xanadu (`res://xanadu_open.tscn -- --drawn`)
    Krator.exe --citadel        -> The Citadel of Erehwon (`res://citadel.tscn`)
    Krator.exe --catch-bowl     -> Catch & Bowl Open World (`res://catch_bowl.tscn`)
    Krator.exe --guari          -> Guari Silver-Assay Capital (`res://guari.tscn`)
    Krator.exe --viejo          -> Tiguantin Viejo Archive Monastery (`res://tiguantin_viejo.tscn`)
    Krator.exe --qoripata       -> Qoripata Toll Bridge & Smelter (`res://qoripata.tscn`)
    Krator.exe --umapampa       -> Umapampa Seven-Monolith Sanctuary (`res://umapampa.tscn`)
    Krator.exe --kallpamarca    -> Kallpamarca Quarry & Wool Depot (`res://kallpamarca.tscn`)
    Krator.exe --chakipunku     -> Chakipunku Eastern Rim Gate (`res://chakipunku.tscn`)
    Krator.exe --airuna         -> Airuna Hill Talei Forge Capital (`res://airuna.tscn`)
    Krator.exe --furtxa         -> Furtxa Bloomery & Tumak Plateau (`res://furtxa.tscn`)
    Krator.exe --samarfera      -> Samarfera Bofedal Drove Village (`res://samarfera.tscn`)
    Krator.exe --nurzkeita      -> Nurzkeita High-Pass Checkpoint (`res://nurzkeita.tscn`)
    Krator.exe --uintarfera     -> Uintarfera Southern Salt-Pan Village (`res://uintarfera.tscn`)
    Krator.exe --creator        -> Standalone 3D Character Creator (`res://character_creator.tscn` or Studio Wardrobe)
    Krator.exe --party          -> Party Yard: the twin sisters, inventory, equipment, hauling and carts (`res://party_yard.tscn`)
    Krator.exe --thunderdome    -> The Thunderdome: working post-apocalyptic fight arena (`res://thunderdome_arena.tscn -- --ready-bout`)
    Krator.exe --esper          -> Esper, the caravan town (`res://esper.tscn`)
    Krator.exe --mantis         -> Mantis, the oasis town (`res://mantis.tscn`)
    Krator.exe --mavs-refuge    -> Mav's Refuge — Maabin Erepyuj Canopy City (`res://mavs_refuge.tscn`)
    Krator.exe --wait           -> Wait for the Gallery/World/Lab process to exit and forward its exit code
"""
import argparse
import json
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]

# Canonical CLI shortcut routing table shared between Python tooling and baked Krator.pck boot.gd:
# flag -> (scene_res_path, extra_user_args, description)
SHORTCUTS: dict[str, tuple[str, list[str], str]] = {
    "--home": ("res://home.tscn", [], "Krator Home — four areas and the character button"),
    "--gallery": ("res://gallery.tscn", ["--gallery"], "Krator Worlds — Godot Gallery"),
    "--labs": ("res://gallery.tscn", ["--labs"], "Krator Gallery filtered to Labs & Tools"),
    "--studio": ("res://character_lab.tscn", ["--tab=wardrobe"], "Character & Wardrobe Studio (Tab 1)"),
    "--wardrobe": ("res://character_lab.tscn", ["--tab=wardrobe"], "Character & Wardrobe Studio (Tab 1)"),
    "--anim": ("res://character_lab.tscn", ["--tab=anim"], "Animation & 6-Body Posture Lab (Tab 2)"),
    "--animation": ("res://character_lab.tscn", ["--tab=anim"], "Animation & 6-Body Posture Lab (Tab 2)"),
    "--arms": ("res://character_lab.tscn", ["--tab=arms"], "Arsenal, Grip & Livery Lab (Tab 3)"),
    "--arsenal": ("res://character_lab.tscn", ["--tab=arms"], "Arsenal, Grip & Livery Lab (Tab 3)"),
    "--combat": ("res://character_lab.tscn", ["--tab=combat"], "Kenshi+ Combat & Extraplanar Arena (Tab 4)"),
    "--trade": ("res://character_lab.tscn", ["--tab=trade"], "Jobs, Hero Stations & Caravan Trade Lab (Tab 5)"),
    "--jobs": ("res://character_lab.tscn", ["--tab=trade"], "Jobs, Hero Stations & Caravan Trade Lab (Tab 5)"),
    "--look": ("res://look_lab.tscn", [], "Material, Bevel & Weathering Look Lab"),
    "--kits": ("res://kits_inspector.tscn", [], "Building Kits & Interior Lighting Inspector"),
    "--modular": ("res://gallery.tscn", ["--section=modular"], "Modular Building & Catacomb Showcases"),
    "--objects": ("res://vehicles_inspector.tscn", [], "Props, Furniture & Vehicles Inspector"),
    "--vehicles": ("res://vehicles_inspector.tscn", [], "Props, Furniture & Vehicles Inspector"),
    "--biomes": ("res://biome_testbed.tscn", [], "33-Biome Flora, Wind & Landform Testbed"),
    "--biome-testbed": ("res://biome_testbed.tscn", [], "33-Biome Flora, Wind & Landform Testbed"),
    "--demo": ("res://demo_launcher.tscn", [], "Vertical Slice Playable Demo Hub"),
    "--hub": ("res://demo_launcher.tscn", [], "Vertical Slice Playable Demo Hub"),
    "--skywatch": ("res://skywatch.tscn", [], "Skywatch Priory & Karavan-Pet"),
    "--oidong": ("res://walk.tscn", [], "Oidong Valley & Longsong Open World"),
    "--greater-xanadu": ("res://xanadu_open.tscn", ["--drawn", "--soils"], "Greater Xanadu — Erehwon, Lake Erehwon, Theodiga's Dam, Lake Qiblai & Abora"),
    "--greater-xanadu-k12": ("res://xanadu_open.tscn", ["--drawn", "--soils", "--drawn-dir=res://data/xanadu-drawn-k12/"], "Greater Xanadu (1:12 Scale) — Expanded Lower Lake, Preserved Abora, Theodiga & Strongbow"),
    "--xanadu": ("res://xanadu_open.tscn", ["--drawn", "--soils"], "Greater Xanadu — Erehwon, Lake Erehwon, Theodiga's Dam, Lake Qiblai & Abora"),
    "--xanadu-k12": ("res://xanadu_open.tscn", ["--drawn", "--soils", "--drawn-dir=res://data/xanadu-drawn-k12/"], "Greater Xanadu (1:12 Scale) — Expanded Lower Lake, Preserved Abora, Theodiga & Strongbow"),
    "--xanadu-01": ("res://xanadu_open.tscn", ["--drawn", "--soils"], "Greater Xanadu — Erehwon, Lake Erehwon, Theodiga's Dam, Lake Qiblai & Abora"),
    "--citadel": ("res://citadel.tscn", [], "The Citadel of Erehwon — Sultan's Palace, Throne Complex, Harem & City"),
    "--ehighlands": ("res://ehighlands.tscn", [], "Eastern Highlands Plateau (`e highlands` Open World)"),
    "--guari": ("res://guari.tscn", [], "Guari — Silver-Assay Plateau Capital"),
    "--viejo": ("res://tiguantin_viejo.tscn", [], "Tiguantin Viejo — Archive Monastery & Cloud Saddle"),
    "--tiguantin-viejo": ("res://tiguantin_viejo.tscn", [], "Tiguantin Viejo — Archive Monastery & Cloud Saddle"),
    "--qoripata": ("res://qoripata.tscn", [], "Qoripata — Toll Bridge & Silver Gorge"),
    "--umapampa": ("res://umapampa.tscn", [], "Umapampa — Seven-Monolith Lunar Circle"),
    "--kallpamarca": ("res://kallpamarca.tscn", [], "Kallpamarca — Quarry & Wool Depot"),
    "--chakipunku": ("res://chakipunku.tscn", [], "Chakipunku — Eastern Rim Pass Gate"),
    "--airuna": ("res://airuna.tscn", [], "Airuna — Hill Talei Forge Capital"),
    "--furtxa": ("res://furtxa.tscn", [], "Furtxa — Bloomery & Tumak Plateau"),
    "--samarfera": ("res://samarfera.tscn", [], "Samarfera — Bofedal Drove Village"),
    "--nurzkeita": ("res://nurzkeita.tscn", [], "Nurzkeita — High-Pass Checkpoint"),
    "--uintarfera": ("res://uintarfera.tscn", [], "Uintarfera — Southern Salt-Pan Village"),
    "--catch-bowl": ("res://catch_bowl.tscn", [], "Catch & Bowl Open World"),
    "--se-basins": ("res://se_basins_open.tscn", ["--soils"], "The South-East Basins — Loom Chasms, Siphon Pits & Ricochet Peaks"),
    "--creator": ("res://character_creator.tscn", [], "Standalone 3D Character Creator"),
    "--party": ("res://party_yard.tscn", [], "Party Yard — the twin sisters, inventory, equipment, hauling & carts"),
    "--esper": ("res://esper.tscn", [], "Esper — caravan town on the reg"),
    "--mantis": ("res://mantis.tscn", [], "Mantis — oasis town on the lake, and the Resinmonger Estates"),
    "--mavs-refuge": ("res://mavs_refuge.tscn", [], "Mav's Refuge — Maabin Erepyuj Hyperjungle Canopy Capital"),
    "--mavs": ("res://mavs_refuge.tscn", [], "Mav's Refuge — Maabin Erepyuj Hyperjungle Canopy Capital"),
    "--girder": ("res://girder.tscn", [], "Girder — Gördar Cyclopean Steel-Ruin Refuge, Market & Rural Hub"),
    "--pinnacle-rock": ("res://pinnacle_rock.tscn", [], "Pinnacle Rock — Tsé-Íí'áh Northern Confederacy Seat & 18-Band Moot"),
    "--pinnacle": ("res://pinnacle_rock.tscn", [], "Pinnacle Rock — Tsé-Íí'áh Northern Confederacy Seat & 18-Band Moot"),
    "--pher-fairground": ("res://pher_fairground.tscn", [], "Phēr Great Fairground, Harbour Quays & Cacao Yards"),
    "--landing-dockyards": ("res://landing_dockyards.tscn", [], "The Landing — Cataract Dockyards & Pierhead Lighthouse"),
    "--gihon-mint": ("res://gihon_forbidden_mint.tscn", [], "Gihon — Forbidden City, Royal Qud Mint & Heir's Palace"),
    "--maiti-baths": ("res://maiti_bathhouse.tscn", [], "Māiti-Phāuntan — Mighty Fountain Bathhouse & Aristocratic Retreat"),
    "--gardans-brait": ("res://gardans_brait_shrine.tscn", [], "Gārdans-Brāit — Terrace of the Three Watchers Megalith Shrine"),
    "--thunderdome": ("res://thunderdome_arena.tscn", ["--ready-bout"], "The Thunderdome — Working Post-Apocalyptic Fight Arena"),
    "--arena": ("res://thunderdome_arena.tscn", ["--ready-bout"], "The Thunderdome — Working Post-Apocalyptic Fight Arena"),
}

BOOT_PROJECT_GODOT = """\
; Engine configuration file.
config_version=5

[application]

config/name="Krator Launcher"
run/main_scene="res://boot.tscn"
config/features=PackedStringArray("4.7", "GL Compatibility")
boot_splash/show_image=false
boot_splash/fullsize=false
boot_splash/bg_color=Color(0, 0, 0, 0)

[display]

window/size/viewport_width=16
window/size/viewport_height=16
window/size/mode=1
window/size/borderless=true
window/size/no_focus=true

[rendering]

renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
"""

BOOT_TSCN = """\
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://boot.gd" id="1"]

[node name="Boot" type="Node"]
script = ExtResource("1")
"""

BOOT_GD_TEMPLATE = """\
extends Node

const BAKED_GODOT_DIR := "__BAKED_GODOT_DIR__"
const BAKED_HOST_EXE := "__BAKED_HOST_EXE__"
const BAKED_FALLBACK_EXE := "__BAKED_FALLBACK_EXE__"
const SHORTCUTS_JSON := '__SHORTCUTS_JSON__'

const ENGINE_FLAGS_NO_VAL := [
	"--headless", "--verbose", "-v", "--quiet", "-q",
	"--quit", "--single-window", "--always-on-top",
	"--windowed", "--fullscreen", "--maximized", "--minimized", "--no-focus",
]
const ENGINE_FLAGS_WITH_VAL := [
	"--rendering-driver", "--rendering-method", "--audio-driver",
	"--display-driver", "--resolution", "--position", "--quit-after",
]
const ENGINE_FLAG_PREFIXES := [
	"--rendering-driver=", "--rendering-method=", "--audio-driver=",
	"--display-driver=", "--resolution=", "--position=", "--quit-after=",
]

func _resolve_project_dir() -> String:
	var exe_dir := OS.get_executable_path().get_base_dir()
	var candidates := [
		exe_dir.path_join("godot"),
		exe_dir,
		BAKED_GODOT_DIR,
	]
	for c in candidates:
		if c != "" and FileAccess.file_exists(c.path_join("project.godot")):
			return c
	return ""

func _resolve_host_exe(proj_dir: String) -> String:
	var candidates := [
		proj_dir.path_join(".godot/KratorHost.exe"),
		BAKED_HOST_EXE,
		BAKED_FALLBACK_EXE,
	]
	for c in candidates:
		if c != "" and FileAccess.file_exists(c):
			return c
	return ""

func _is_engine_flag(arg: String) -> bool:
	if arg in ENGINE_FLAGS_NO_VAL:
		return true
	for pref in ENGINE_FLAG_PREFIXES:
		if arg.begins_with(pref):
			return true
	return false

func _ready() -> void:
	var proj_dir := _resolve_project_dir()
	if proj_dir == "":
		OS.alert("Could not locate godot/project.godot.\\nExpected at:\\n  " + BAKED_GODOT_DIR, "Krator — Worlds Gallery")
		get_tree().quit(1)
		return

	var host_exe := _resolve_host_exe(proj_dir)
	if host_exe == "":
		OS.alert("Could not locate Godot 4.7.2 runtime executable.\\nExpected at:\\n  " + BAKED_FALLBACK_EXE, "Krator — Worlds Gallery")
		get_tree().quit(1)
		return

	var shortcuts_raw: Variant = JSON.parse_string(SHORTCUTS_JSON)
	var shortcuts: Dictionary = shortcuts_raw as Dictionary if shortcuts_raw is Dictionary else {}

	var scene := "res://home.tscn" if FileAccess.file_exists("res://home.tscn") or ResourceLoader.exists("res://home.tscn") else "res://gallery.tscn"
	var explicit_scene := false
	var wait_for_exit := false
	var engine_args := PackedStringArray()
	var user_args := PackedStringArray()

	var seen := {}
	var combined := PackedStringArray()
	for raw_c in OS.get_cmdline_args():
		var sc := String(raw_c)
		if sc == "--":
			continue
		combined.append(sc)
		seen[sc] = true
	for raw_u in OS.get_cmdline_user_args():
		var su := String(raw_u)
		if not seen.has(su):
			combined.append(su)
			seen[su] = true

	var take_next_engine_val := false
	for raw in combined:
		var a := String(raw)
		if take_next_engine_val:
			engine_args.append(a)
			take_next_engine_val = false
			continue
		if a == "--" or a == "res://boot.tscn":
			continue
		if a == "--wait":
			wait_for_exit = true
			continue
		if a in ENGINE_FLAGS_WITH_VAL:
			engine_args.append(a)
			take_next_engine_val = true
			continue
		if _is_engine_flag(a):
			engine_args.append(a)
			continue
		if shortcuts.has(a):
			var spec: Dictionary = shortcuts[a] as Dictionary
			var target_scene := String(spec.get("scene", "res://gallery.tscn"))
			var extra_args: Array = spec.get("args", []) as Array
			if a == "--creator" and not FileAccess.file_exists(proj_dir.path_join("character_creator.tscn")):
				target_scene = "res://character_lab.tscn"
				extra_args = ["--tab=wardrobe"]
			scene = target_scene
			explicit_scene = true
			for ea in extra_args:
				var eas := String(ea)
				if not user_args.has(eas):
					user_args.append(eas)
			continue
		if not explicit_scene and a.begins_with("res://") and a.ends_with(".tscn"):
			scene = a
			explicit_scene = true
			continue
		if a.begins_with("--tab=") and not explicit_scene:
			scene = "res://character_lab.tscn"
			explicit_scene = true
		user_args.append(a)

	const DIRECT_UI_SCENES := [
		"res://home.tscn", "res://gallery.tscn", "res://demo_launcher.tscn",
		"res://loading.tscn", "res://boot.tscn",
	]
	var wants_direct := engine_args.has("--headless") or (scene in DIRECT_UI_SCENES)
	for ua in user_args:
		if ua == "--no-load-screen" or ua == "--sync-load" or ua.begins_with("--shot=") or ua.begins_with("--shot-batch=") or ua.begins_with("--load="):
			wants_direct = true
			break
	if scene != "" and not wants_direct and FileAccess.file_exists(proj_dir.path_join("loading.tscn")):
		var wrapped := PackedStringArray(["--load=" + scene])
		for ua in user_args:
			wrapped.append(ua)
		user_args = wrapped
		scene = "res://loading.tscn"

	var launch_args := PackedStringArray(["--path", proj_dir])
	for ega in engine_args:
		launch_args.append(ega)
	launch_args.append(scene)
	if user_args.size() > 0:
		launch_args.append("--")
		for ua in user_args:
			launch_args.append(ua)

	if wait_for_exit:
		var out := []
		var rc := OS.execute(host_exe, launch_args, out, true, false)
		for line in out:
			if String(line).strip_edges() != "":
				print(String(line).strip_edges())
		get_tree().quit(rc if rc >= 0 else 1)
		return

	var pid := OS.create_process(host_exe, launch_args, false)
	get_tree().quit(0 if pid > 0 else 1)
"""

PACK_BUILDER_GD = """\
extends SceneTree

func _init() -> void:
	var uargs := OS.get_cmdline_user_args()
	if uargs.size() < 2:
		push_error("Expected <src_dir> <out_pck>")
		quit(1)
		return
	var src_dir := uargs[0]
	var out_pck := uargs[1]
	var packer := PCKPacker.new()
	var err := packer.pck_start(out_pck)
	if err != OK:
		push_error("pck_start failed: %d" % err)
		quit(1)
		return
	for fn in ["project.godot", "boot.tscn", "boot.gd"]:
		err = packer.add_file("res://" + fn, src_dir.path_join(fn))
		if err != OK:
			push_error("add_file failed for %s: %d" % [fn, err])
			quit(1)
			return
	err = packer.flush(false)
	if err != OK:
		push_error("flush failed: %d" % err)
		quit(1)
		return
	quit(0)
"""


def find_godot_gui_exe() -> Path:
    env_p = os.environ.get("KRATOR_GODOT_EXE", "").strip()
    if env_p and Path(env_p).exists():
        return Path(env_p).resolve()
    search_dirs = [
        REPO,
        Path(os.environ.get("USERPROFILE", r"C:\Users\travi")) / "Downloads",
        Path(r"C:\Tools\Godot"),
        Path(os.environ.get("LOCALAPPDATA", r"C:\Users\travi\AppData\Local")) / "Godot",
    ]
    for d in search_dirs:
        if not d.exists():
            continue
        exact = d / "Godot_v4.7.2-stable_win64.exe"
        if exact.exists():
            return exact.resolve()
        cands = sorted(
            [p for p in d.glob("Godot_v4.7*-stable_win64.exe") if "console" not in p.name.lower()],
            reverse=True,
        )
        if cands:
            return cands[0].resolve()
    raise FileNotFoundError(
        "Could not find Godot_v4.7.2-stable_win64.exe in <repo>, ~/Downloads, or C:\\Tools\\Godot. "
        "Download the official Godot 4.7.2 Windows 64-bit GUI binary or set KRATOR_GODOT_EXE=<path>."
    )


def link_or_copy_official_binary(src: Path, dst: Path) -> str:
    dst.parent.mkdir(parents=True, exist_ok=True)
    if dst.exists():
        try:
            dst.unlink()
        except PermissionError:
            if dst.stat().st_size == src.stat().st_size:
                return "kept-running"
            raise
    try:
        os.link(src, dst)
        return "hardlinked"
    except OSError:
        shutil.copy2(src, dst)
        return "copied"


def _shortcuts_payload_json() -> str:
    payload = {
        flag: {"scene": scene, "args": extra_args}
        for flag, (scene, extra_args, _desc) in SHORTCUTS.items()
    }
    return json.dumps(payload, separators=(",", ":"))


def build_exe(out_exe: Path) -> tuple[Path, Path, str]:
    godot_gui = find_godot_gui_exe()
    godot_dir = (REPO / "godot").resolve()
    host_exe = (godot_dir / ".godot" / "KratorHost.exe").resolve()

    # Stage pack-less official Godot binary inside godot/.godot/KratorHost.exe
    link_or_copy_official_binary(godot_gui, host_exe)

    # Stage official Godot binary at out_exe (e.g. <repo>/Krator.exe)
    out_exe = out_exe.resolve()
    mode = link_or_copy_official_binary(godot_gui, out_exe)
    out_pck = out_exe.with_suffix(".pck")

    boot_gd = (
        BOOT_GD_TEMPLATE
        .replace("__BAKED_GODOT_DIR__", godot_dir.as_posix())
        .replace("__BAKED_HOST_EXE__", host_exe.as_posix())
        .replace("__BAKED_FALLBACK_EXE__", godot_gui.as_posix())
        .replace("__SHORTCUTS_JSON__", _shortcuts_payload_json())
    )

    with tempfile.TemporaryDirectory(prefix="krator_pck_") as td:
        td_p = Path(td)
        (td_p / "project.godot").write_text(BOOT_PROJECT_GODOT, encoding="utf-8", newline="\n")
        (td_p / "boot.tscn").write_text(BOOT_TSCN, encoding="utf-8", newline="\n")
        (td_p / "boot.gd").write_text(boot_gd, encoding="utf-8", newline="\n")
        packer_script = td_p / "make_pck.gd"
        packer_script.write_text(PACK_BUILDER_GD, encoding="utf-8", newline="\n")

        cmd = [
            str(host_exe),
            "--headless",
            "--path",
            str(td_p),
            "-s",
            str(packer_script),
            "--",
            td_p.as_posix(),
            out_pck.as_posix(),
        ]
        subprocess.run(cmd, check=True)

    return out_exe, out_pck, mode


def main() -> int:
    ap = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    ap.add_argument(
        "--out",
        default=str(REPO / "Krator.exe"),
        help="Output .exe path (defaults to <repo>/Krator.exe; writes matching .pck beside it)",
    )
    ap.add_argument(
        "--list-shortcuts",
        action="store_true",
        help="Print all supported Krator.exe CLI shortcut flags and exit",
    )
    args = ap.parse_args()
    if args.list_shortcuts:
        print("Krator.exe supported CLI flags:")
        for flag, (scene, extra, desc) in SHORTCUTS.items():
            extra_s = (" -- " + " ".join(extra)) if extra else ""
            print(f"  {flag:<16} -> {scene}{extra_s:<18} ({desc})")
        return 0
    exe_p, pck_p, mode = build_exe(Path(args.out))
    print(f"Built McAfee/Defender-safe Krator launcher ({mode} official Godot 4.7.2 binary):")
    print(f"  EXE: {exe_p} ({exe_p.stat().st_size:,} bytes)")
    print(f"  PCK: {pck_p} ({pck_p.stat().st_size:,} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
