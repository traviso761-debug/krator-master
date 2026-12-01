#!/usr/bin/env python3
"""Build `Krator.exe` — a McAfee/Defender-safe, zero-console Windows launcher for the Krator Gallery.

Why this never triggers antivirus false positives:
  Instead of compiling an unsigned C#/C++ wrapper `.exe` that antivirus heuristics flag as a
  process-spawning dropper, `Krator.exe` is an unmodified copy/hardlink of the official Godot 4.7.2
  GUI binary (`Godot_v4.7.2-stable_win64.exe`), paired with a tiny ~2 KB `Krator.pck` bootstrapper
  pack right beside it (and a pack-less hardlink `godot/.godot/KratorHost.exe` for the live project).

Double-clicking `Krator.exe` (or pinning/shortcutting it to your Desktop or Taskbar from any working
directory) opens `res://gallery.tscn` in the live `godot/` checkout with zero console window.

Optional shortcut flags supported by `Krator.exe` (pass after `--`):
  Krator.exe                  -> Krator Worlds — Godot Gallery (`res://gallery.tscn`)
  Krator.exe -- --demo        -> 3-Card Playable Demo Hub (`res://demo_launcher.tscn`)
  Krator.exe -- --skywatch    -> Skywatch Priory & Karavan-Pet (`res://skywatch.tscn`)
  Krator.exe -- --oidong      -> Oidong Valley & Longsong Open World (`res://walk.tscn`)
  Krator.exe -- --catch-bowl  -> Catch & Bowl Open World (`res://catch_bowl.tscn`)
  Krator.exe -- --creator     -> Standalone 3D Character Creator (`res://character_creator.tscn`)
  Krator.exe -- --combat      -> Character & Kenshi+ Combat Lab (`res://character_lab.tscn`)
  Krator.exe -- --kits        -> Walkable 3D Building Kits Inspector (`res://kits_inspector.tscn`)
  Krator.exe -- --biomes      -> 15-Biome Godot Look Testbed (`res://biome_testbed.tscn`)
  Krator.exe -- --objects     -> Krator Objects, Vehicles & Mechs Inspector (`res://vehicles_inspector.tscn`)
  Krator.exe -- --wait        -> Wait for the Gallery/World process to exit and forward its exit code
"""
import argparse
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]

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

func _resolve_project_dir() -> String:
\tvar exe_dir := OS.get_executable_path().get_base_dir()
\tvar candidates := [
\t\texe_dir.path_join("godot"),
\t\texe_dir,
\t\tBAKED_GODOT_DIR,
\t]
\tfor c in candidates:
\t\tif c != "" and FileAccess.file_exists(c.path_join("project.godot")):
\t\t\treturn c
\treturn ""

func _resolve_host_exe(proj_dir: String) -> String:
\tvar candidates := [
\t\tproj_dir.path_join(".godot/KratorHost.exe"),
\t\tBAKED_HOST_EXE,
\t\tBAKED_FALLBACK_EXE,
\t]
\tfor c in candidates:
\t\tif c != "" and FileAccess.file_exists(c):
\t\t\treturn c
\treturn ""

func _ready() -> void:
\tvar proj_dir := _resolve_project_dir()
\tif proj_dir == "":
\t\tOS.alert("Could not locate godot/project.godot.\\nExpected at:\\n  " + BAKED_GODOT_DIR, "Krator — Worlds Gallery")
\t\tget_tree().quit(1)
\t\treturn

\tvar host_exe := _resolve_host_exe(proj_dir)
\tif host_exe == "":
\t\tOS.alert("Could not locate Godot 4.7.2 runtime executable.\\nExpected at:\\n  " + BAKED_FALLBACK_EXE, "Krator — Worlds Gallery")
\t\tget_tree().quit(1)
\t\treturn

\tvar scene := "res://gallery.tscn"
\tvar explicit_scene := false
\tvar wait_for_exit := false
\tvar user_args := PackedStringArray()

\tvar all_args := OS.get_cmdline_args() + OS.get_cmdline_user_args()
\tfor raw in all_args:
\t\tvar a := String(raw)
\t\tif a == "--" or a == "res://boot.tscn":
\t\t\tcontinue
\t\tif a == "--wait":
\t\t\twait_for_exit = true
\t\t\tcontinue
\t\tif a == "--demo" or a == "--hub":
\t\t\tscene = "res://demo_launcher.tscn"
\t\t\texplicit_scene = true
\t\t\tcontinue
\t\tif a == "--gallery":
\t\t\tscene = "res://gallery.tscn"
\t\t\texplicit_scene = true
\t\t\tcontinue
\t\tif a == "--skywatch":
\t\t\tscene = "res://skywatch.tscn"
\t\t\texplicit_scene = true
\t\t\tcontinue
\t\tif a == "--oidong":
\t\t\tscene = "res://walk.tscn"
\t\t\texplicit_scene = true
\t\t\tcontinue
\t\tif a == "--catch-bowl":
\t\t\tscene = "res://catch_bowl.tscn"
\t\t\texplicit_scene = true
\t\t\tcontinue
\t\tif a == "--creator":
\t\t\tscene = "res://character_creator.tscn"
\t\t\texplicit_scene = true
\t\t\tcontinue
\t\tif a == "--combat":
\t\t\tscene = "res://character_lab.tscn"
\t\t\texplicit_scene = true
\t\t\tcontinue
\t\tif a == "--kits":
\t\t\tscene = "res://kits_inspector.tscn"
\t\t\texplicit_scene = true
\t\t\tcontinue
\t\tif a == "--biomes":
\t\t\tscene = "res://biome_testbed.tscn"
\t\t\texplicit_scene = true
\t\t\tcontinue
\t\tif a == "--objects" or a == "--vehicles":
\t\t\tscene = "res://vehicles_inspector.tscn"
\t\t\texplicit_scene = true
\t\t\tcontinue
\t\tif not explicit_scene and a.begins_with("res://") and a.ends_with(".tscn"):
\t\t\tscene = a
\t\t\texplicit_scene = true
\t\t\tcontinue
\t\tuser_args.append(a)

\tvar launch_args := PackedStringArray(["--path", proj_dir, scene])
\tif user_args.size() > 0:
\t\tlaunch_args.append("--")
\t\tfor ua in user_args:
\t\t\tlaunch_args.append(ua)

\tif wait_for_exit:
\t\tvar out := []
\t\tvar rc := OS.execute(host_exe, launch_args, out, true, false)
\t\tfor line in out:
\t\t\tif String(line).strip_edges() != "":
\t\t\t\tprint(String(line).strip_edges())
\t\tget_tree().quit(rc if rc >= 0 else 1)
\t\treturn

\tvar pid := OS.create_process(host_exe, launch_args, false)
\tget_tree().quit(0 if pid > 0 else 1)
"""

PACK_BUILDER_GD = """\
extends SceneTree

func _init() -> void:
\tvar uargs := OS.get_cmdline_user_args()
\tif uargs.size() < 2:
\t\tpush_error("Expected <src_dir> <out_pck>")
\t\tquit(1)
\t\treturn
\tvar src_dir := uargs[0]
\tvar out_pck := uargs[1]
\tvar packer := PCKPacker.new()
\tvar err := packer.pck_start(out_pck)
\tif err != OK:
\t\tpush_error("pck_start failed: %d" % err)
\t\tquit(1)
\t\treturn
\tfor fn in ["project.godot", "boot.tscn", "boot.gd"]:
\t\terr = packer.add_file("res://" + fn, src_dir.path_join(fn))
\t\tif err != OK:
\t\t\tpush_error("add_file failed for %s: %d" % [fn, err])
\t\t\tquit(1)
\t\t\treturn
\terr = packer.flush(false)
\tif err != OK:
\t\tpush_error("flush failed: %d" % err)
\t\tquit(1)
\t\treturn
\tquit(0)
"""


def find_godot_gui_exe() -> Path:
    env_p = os.environ.get("KRATOR_GODOT_EXE", "").strip()
    if env_p and Path(env_p).exists():
        return Path(env_p).resolve()
    dl = Path(os.environ.get("USERPROFILE", r"C:\Users\travi")) / "Downloads"
    exact = dl / "Godot_v4.7.2-stable_win64.exe"
    if exact.exists():
        return exact.resolve()
    cands = sorted(
        [p for p in dl.glob("Godot_v4.7*-stable_win64.exe") if "console" not in p.name.lower()],
        reverse=True,
    )
    if cands:
        return cands[0].resolve()
    raise FileNotFoundError(
        f"Could not find Godot_v4.7.2-stable_win64.exe in {dl}. Set KRATOR_GODOT_EXE if located elsewhere."
    )


def link_or_copy_official_binary(src: Path, dst: Path) -> str:
    dst.parent.mkdir(parents=True, exist_ok=True)
    if dst.exists():
        dst.unlink()
    try:
        os.link(src, dst)
        return "hardlinked"
    except OSError:
        shutil.copy2(src, dst)
        return "copied"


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
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument(
        "--out",
        default=str(REPO / "Krator.exe"),
        help="Output .exe path (defaults to <repo>/Krator.exe; writes matching .pck beside it)",
    )
    args = ap.parse_args()
    exe_p, pck_p, mode = build_exe(Path(args.out))
    print(f"Built McAfee/Defender-safe Krator launcher ({mode} official Godot 4.7.2 binary):")
    print(f"  EXE: {exe_p} ({exe_p.stat().st_size:,} bytes)")
    print(f"  PCK: {pck_p} ({pck_p.stat().st_size:,} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
