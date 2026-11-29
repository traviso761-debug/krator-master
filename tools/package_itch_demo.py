#!/usr/bin/env python3
"""Package the standalone zero-console Windows itch.io demo (< 1 GB for itch.io upload!).

Includes 100% of assets required by the 3 playable demo experiences:
  1. Skywatch Priory & Karavan-Peṭ (`res://skywatch.tscn`, `jimjam.glb`, Skywatch/Longsong/Oidong PBR textures)
  2. Oidong Valley & Longsong Monastery (`res://walk.tscn`, full `world-oidong-highrift`, `xanadu.glb` villages)
  3. Combat Lab — Monk vs Monk (`res://character_lab.tscn`, exact MPFB2 character & prop subset)

Compiles a clean zero-console Windows GUI launcher (`KratorDemo.exe`) at the top level of the folder
using Windows' built-in `.NET` compiler (`csc.exe`), invoking the bundled non-console Godot 4.7.2
runtime (`runtime/bin/GodotRuntime.exe --path runtime/godot res://demo_launcher.tscn`).
"""
import json
import os
import re
import shutil
import subprocess
import sys
import time
import zipfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
GODOT_GUI_EXE = Path(r"C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64.exe")
CSC_CANDIDATES = [
    Path(r"C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe"),
    Path(r"C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe"),
]

# Only `jimjam` (Skywatch Caravan Town) and `xanadu` (Oidong `villages.json`) are loaded at runtime!
NEEDED_KIT_FILES = (
    "kits-manifest.json",
    "jimjam.glb",
    "jimjam.glb.json",
    "xanadu.glb",
    "xanadu.glb.json",
)

DEMO_PEOPLES = ("historians", "jimjam", "xanadu", "izani")
DEMO_BODIES = ("mpfb_male", "mpfb_female")

OMIT_ROOT_SCENES = {
    "gallery.tscn",
    "gallery.gd",
    "gallery.gd.uid",
    "catch_bowl.tscn",
    "catch_bowl.gd",
    "catch_bowl.gd.uid",
    "biome_testbed.tscn",
    "biome_testbed.gd",
    "biome_testbed.gd.uid",
    "kits_inspector.tscn",
    "kits_inspector.gd",
    "kits_inspector.gd.uid",
    "vehicles_inspector.tscn",
    "vehicles_inspector.gd",
    "vehicles_inspector.gd.uid",
    "look_lab.tscn",
    "look_lab.gd",
    "look_lab.gd.uid",
}

LAUNCHER_CS = r"""
using System;
using System.Diagnostics;
using System.IO;
using System.Windows.Forms;

static class KratorDemoLauncher {
    [STAThread]
    static int Main(string[] args) {
        string baseDir = AppDomain.CurrentDomain.BaseDirectory;
        string engineExe = Path.Combine(baseDir, "runtime", "bin", "GodotRuntime.exe");
        string projDir = Path.Combine(baseDir, "runtime", "godot");
        if (!File.Exists(engineExe) || !Directory.Exists(projDir)) {
            MessageBox.Show(
                "Could not find runtime/bin/GodotRuntime.exe or runtime/godot.\nPlease extract the entire zip archive before launching KratorDemo.exe.",
                "Krator Demo",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error
            );
            return 1;
        }
        string extra = args.Length > 0 ? (" " + string.Join(" ", args)) : "";
        var psi = new ProcessStartInfo();
        psi.FileName = engineExe;
        psi.Arguments = "--path \"" + projDir + "\" res://demo_launcher.tscn" + extra;
        psi.WorkingDirectory = projDir;
        psi.UseShellExecute = false;
        psi.CreateNoWindow = true;
        var proc = Process.Start(psi);
        return proc != null ? 0 : 1;
    }
}
"""

README_TXT = """KRATOR — Chronicles of the Ringed Sovereign (Playable Demo)
============================================================

Double-click `KratorDemo.exe` to launch the Demo Hub:

  [1] Skywatch Priory & Karavan-Pet (Six-Moon Night at the Sacred Hearth)
  [2] Oidong Valley & Longsong Monastery (1:1 Streamed Open World)
  [3] Combat Lab — Monk vs Monk (Kenshi+ Tactical Martial Duel)

Core Controls
-------------
  WASD              Move walker / camera
  Shift             Sprint / fast movement
  Mouse Right-Drag  Look around
  Mouse Wheel       Zoom 1st <-> 3rd person (or slew/zoom telescope eyepiece)
  E / Double-Click  Interact (Talk to NPCs, Open/Close Doors, Peer through Telescopes, Spin Prayer Wheels)
  V                 Toggle 1st-Person / 3rd-Person view
  F                 Toggle Grounded Walk / Free-Fly camera
  T                 Cycle Skywatch Telescope Eyepieces
  L                 Cycle Lighting Mode (Skywatch)
  M                 Toggle Minimap
  H                 Show / Hide HUD Chrome
  F2                Return to the 3-Card Demo Hub
"""


def copy_tree_clean(src: Path, dst: Path, ignore_fn=None) -> None:
    if not src.exists():
        return
    if dst.exists():
        shutil.rmtree(dst)
    shutil.copytree(src, dst, ignore=ignore_fn)


def collect_demo_character_triples(gd_src: Path) -> tuple[set[tuple[str, str, str]], set[str]]:
    """Extract every (body, people, tier) triple & prop id used in sim_crowd.gd and character_lab.gd."""
    triples: set[tuple[str, str, str]] = set()
    prop_ids: set[str] = {"scroll", "book", "cup", "lantern", "broom", "sword", "dagger", "staff", "spear", "bow", "arrow"}

    for rel in ("krator/sim_crowd.gd", "character_lab.gd"):
        txt = (gd_src / rel).read_text(encoding="utf-8")
        # Match dictionary blocks containing people, tier, and body
        for m in re.finditer(r"\{[^{}]*?\"people\":\s*\"([^\"]+)\"[^{}]*?\}", txt, flags=re.DOTALL):
            blk = m.group(0)
            pm = re.search(r"\"people\":\s*\"([^\"]+)\"", blk)
            tm = re.search(r"\"tier\":\s*\"([^\"]+)\"", blk)
            bm = re.search(r"\"body\":\s*\"([^\"]+)\"", blk)
            if pm and tm and bm:
                triples.add((bm.group(1), pm.group(1), tm.group(1)))
        for hm in re.finditer(r"\"(?:R|L)\":\s*\"([^\"]+)\"", txt):
            prop_ids.add(hm.group(1))

    return triples, prop_ids


def stage_pruned_characters(ch_src: Path, ch_dst: Path, gd_src: Path) -> None:
    """Stage only the MPFB2 bodies, garments, hairs, props & combat SFX used by the 3 demo experiences,
    synchronizing staged `kit.json`, `peoples.json`, and `props.json` so zero missing files can ever be picked."""
    ch_dst.mkdir(parents=True, exist_ok=True)
    triples, needed_props = collect_demo_character_triples(gd_src)

    # Copy top-level JSONs (peoples.json & props.json will be rewritten cleanly below)
    for fn in ("activities.json", "clips.json", "fur.json", "posture.json"):
        if (ch_src / fn).exists():
            shutil.copy2(ch_src / fn, ch_dst / fn)
    if (ch_src / "heroes").exists():
        copy_tree_clean(ch_src / "heroes", ch_dst / "heroes")
    if (ch_src / "pieces" / "sfx_combat").exists():
        copy_tree_clean(ch_src / "pieces" / "sfx_combat", ch_dst / "pieces" / "sfx_combat")

    # Also include any props referenced by activities.json or clips.json
    for jn in ("activities.json", "clips.json"):
        jp = ch_src / jn
        if jp.exists():
            jtxt = jp.read_text(encoding="utf-8")
            for pm in re.finditer(r"\"prop\":\s*\"([^\"]+)\"", jtxt):
                needed_props.add(pm.group(1))

    peoples_doc = json.loads((ch_src / "peoples.json").read_text(encoding="utf-8"))
    peoples_by_id = {p["id"]: p for p in peoples_doc.get("peoples", []) if "id" in p}

    staged_ids_by_body: dict[str, set[str]] = {}
    kept_tiers_by_body_people: dict[tuple[str, str], set[str]] = {}

    for body in DEMO_BODIES:
        sex = body.replace("mpfb_", "")
        b_src = ch_src / body
        b_dst = ch_dst / body
        b_dst.mkdir(parents=True, exist_ok=True)
        shutil.copy2(b_src / "skeleton.json", b_dst / "skeleton.json")

        kit = json.loads((b_src / "kit.json").read_text(encoding="utf-8"))
        items_by_id = {it["id"]: it for it in kit.get("items", [])}
        keep_ids: set[str] = set()

        # Keep 4 universal hairs & 3 universal beards so unstyled fallback always succeeds
        keep_ids.update([it["id"] for it in kit["items"] if it.get("slot") == "hair" and it.get("culture") is None][:4])
        if sex == "male":
            keep_ids.update([it["id"] for it in kit["items"] if it.get("slot") == "beard" and it.get("culture") is None][:3])

        for pid in DEMO_PEOPLES:
            p = peoples_by_id.get(pid, {})
            # Keep cultural hairstyles (capped at 6 per sex per culture)
            for sid in (p.get("styles", {}).get(sex, []) or [])[:6]:
                if sid in items_by_id:
                    keep_ids.add(sid)

            outfits_sex: dict = p.get("outfits", {}).get(sex, {}) or {}
            # Keep every tier used in sim_crowd/combat_lab for this (body, people) + top 2 tiers for Character Lab variety
            top_2 = [t[0] for t in (p.get("tiers", []) or [])[:2] if isinstance(t, list) and len(t) >= 1]
            wanted_tiers = {t for (b_u, p_u, t) in triples if b_u == body and p_u == pid} | set(top_2)
            if not wanted_tiers and outfits_sex:
                wanted_tiers.add(next(iter(outfits_sex.keys())))
            kept_tiers_by_body_people[(body, pid)] = set()

            for tname in wanted_tiers:
                odict = outfits_sex.get(tname)
                if not isinstance(odict, dict):
                    continue
                kept_tiers_by_body_people[(body, pid)].add(tname)
                if isinstance(odict.get("hold"), dict):
                    for hk in ("R", "L"):
                        if isinstance(odict["hold"].get(hk), str):
                            needed_props.add(odict["hold"][hk])
                for val in odict.values():
                    if isinstance(val, str) and val in items_by_id:
                        keep_ids.add(val)
                    elif isinstance(val, list):
                        for vv in val:
                            if isinstance(vv, str) and vv in items_by_id:
                                keep_ids.add(vv)

        for iid in list(keep_ids):
            s2 = items_by_id.get(iid, {}).get("sleeves2")
            if isinstance(s2, str):
                keep_ids.add(s2.replace("pieces/", "").replace(".glb", ""))

        # Stage piece binaries (`base.*`, `anims.glb`, and all kept item `.glb` + `.gshapes.bin`)
        p_src = ch_src / "pieces" / body
        p_dst = ch_dst / "pieces" / body
        p_dst.mkdir(parents=True, exist_ok=True)
        for core_fn in ("base.glb", "base.gshapes.bin", "anims.glb"):
            if (p_src / core_fn).exists():
                shutil.copy2(p_src / core_fn, p_dst / core_fn)

        actual_kept: set[str] = set()
        for iid in sorted(keep_ids):
            glb_f = p_src / f"{iid}.glb"
            gsh_f = p_src / f"{iid}.gshapes.bin"
            if glb_f.exists():
                shutil.copy2(glb_f, p_dst / glb_f.name)
                if gsh_f.exists():
                    shutil.copy2(gsh_f, p_dst / gsh_f.name)
                actual_kept.add(iid)

        staged_ids_by_body[body] = actual_kept
        kit["items"] = [it for it in kit.get("items", []) if it.get("id") in actual_kept]
        (b_dst / "kit.json").write_text(json.dumps(kit, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
        print(f"  - staged characters/{body}: {len(actual_kept)} piece items")

    # Stage filtered props
    props_doc = json.loads((ch_src / "props.json").read_text(encoding="utf-8"))
    pr_src = ch_src / "pieces" / "props"
    pr_dst = ch_dst / "pieces" / "props"
    pr_dst.mkdir(parents=True, exist_ok=True)
    kept_prop_entries = []
    for pr in props_doc.get("props", []):
        pid = pr.get("id", "")
        if pr.get("people") == "general" or pid in needed_props:
            rel_glb = str(pr.get("glb", "")).replace("pieces/props/", "")
            sf = pr_src / rel_glb
            if sf.exists():
                shutil.copy2(sf, pr_dst / sf.name)
                kept_prop_entries.append(pr)
    props_doc["props"] = kept_prop_entries
    (ch_dst / "props.json").write_text(json.dumps(props_doc, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"  - staged characters/pieces/props: {len(kept_prop_entries)} props")

    # Write synchronized peoples.json restricted to DEMO_PEOPLES & staged outfits/styles
    out_peoples = []
    for pid in DEMO_PEOPLES:
        if pid not in peoples_by_id:
            continue
        p = json.loads(json.dumps(peoples_by_id[pid]))
        if isinstance(p.get("styles"), dict):
            for sex_k, body_k in (("male", "mpfb_male"), ("female", "mpfb_female")):
                if sex_k in p["styles"] and isinstance(p["styles"][sex_k], list):
                    p["styles"][sex_k] = [s for s in p["styles"][sex_k] if s in staged_ids_by_body[body_k]]
        if isinstance(p.get("outfits"), dict):
            union_tiers: set[str] = set()
            for sex_k, body_k in (("male", "mpfb_male"), ("female", "mpfb_female")):
                allowed_t = kept_tiers_by_body_people.get((body_k, pid), set())
                old_o = p["outfits"].get(sex_k, {}) or {}
                new_o = {tk: tv for tk, tv in old_o.items() if tk in allowed_t}
                if not new_o and old_o:
                    first_k = next(iter(old_o.keys()))
                    new_o[first_k] = old_o[first_k]
                p["outfits"][sex_k] = new_o
                union_tiers |= set(new_o.keys())
            if isinstance(p.get("tiers"), list):
                filt_t = [t for t in p["tiers"] if isinstance(t, list) and len(t) >= 2 and t[0] in union_tiers]
                if not filt_t and union_tiers:
                    filt_t = [[tk, 1.0] for tk in sorted(union_tiers)]
                w_sum = sum(float(t[1]) for t in filt_t) or 1.0
                p["tiers"] = [[t[0], round(float(t[1]) / w_sum, 4)] for t in filt_t]
        out_peoples.append(p)

    peoples_doc["peoples"] = out_peoples
    (ch_dst / "peoples.json").write_text(json.dumps(peoples_doc, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")


def main() -> int:
    t0 = time.time()
    if not GODOT_GUI_EXE.exists():
        print(f"ERROR: Missing zero-console Godot runtime at {GODOT_GUI_EXE}", file=sys.stderr)
        return 1

    csc = next((p for p in CSC_CANDIDATES if p.exists()), None)
    if csc is None:
        print("ERROR: Missing Windows csc.exe compiler", file=sys.stderr)
        return 1

    out_dir = REPO / "dist" / "krator-itch-demo"
    zip_path = REPO / "dist" / "krator-itch-demo.zip"
    used_temp_stage = False
    if out_dir.exists():
        try:
            shutil.rmtree(out_dir)
        except PermissionError:
            out_dir = REPO / "dist" / "_stage_krator-itch-demo"
            used_temp_stage = True
            if out_dir.exists():
                shutil.rmtree(out_dir)
    rt = out_dir / "runtime"
    bin_dir = rt / "bin"
    gd_dst = rt / "godot"
    bin_dir.mkdir(parents=True, exist_ok=True)
    gd_dst.mkdir(parents=True, exist_ok=True)

    print("[1/5] Copying zero-console Godot 4.7.2 GUI runtime & compiling KratorDemo.exe...", flush=True)
    shutil.copy2(GODOT_GUI_EXE, bin_dir / "GodotRuntime.exe")
    cs_tmp = REPO / "dist" / "_launcher_tmp.cs"
    cs_tmp.write_text(LAUNCHER_CS.strip() + "\n", encoding="utf-8")
    res = subprocess.run([
        str(csc), "/nologo", "/optimize+", "/target:winexe",
        f"/out:{out_dir / 'KratorDemo.exe'}",
        "/r:System.Windows.Forms.dll",
        str(cs_tmp)
    ], capture_output=True, text=True)
    cs_tmp.unlink(missing_ok=True)
    if res.returncode != 0:
        print("CSC ERROR:", res.stdout, res.stderr, file=sys.stderr)
        return 1
    (out_dir / "README.txt").write_text(README_TXT, encoding="utf-8")

    print("[2/5] Staging Godot scripts, scenes, shaders & imported cache...", flush=True)
    gd_src = REPO / "godot"
    for item in gd_src.iterdir():
        nm = item.name
        if nm in ("data", ".godot", "addons", "tools", "shots") or nm in OMIT_ROOT_SCENES:
            continue
        if nm == "tests":
            # Keep all `.gd`/`.uid` global classes inside `godot/tests/` (e.g. `KField`, `KRand`), skipping large image/bin test fixtures
            copy_tree_clean(
                item,
                gd_dst / nm,
                ignore_fn=lambda _d, names: [n for n in names if Path(n).suffix.lower() in (".png", ".jpg", ".webp", ".glb")],
            )
            continue
        if item.is_file():
            shutil.copy2(item, gd_dst / nm)
        elif item.is_dir():
            copy_tree_clean(item, gd_dst / nm)

    proj_file = gd_dst / "project.godot"
    proj_txt = proj_file.read_text(encoding="utf-8")
    proj_txt = proj_txt.replace('config/name="Krator spike"', 'config/name="Krator — Playable Demo"')
    proj_txt = proj_txt.replace('run/main_scene="res://main.tscn"', 'run/main_scene="res://demo_launcher.tscn"')
    proj_file.write_text(proj_txt, encoding="utf-8")

    dot_src = gd_src / ".godot"
    dot_dst = gd_dst / ".godot"
    dot_dst.mkdir(parents=True, exist_ok=True)
    for fn in ("global_script_class_cache.cfg", "uid_cache.bin"):
        if (dot_src / fn).exists():
            shutil.copy2(dot_src / fn, dot_dst / fn)
    for sub in ("imported", "shader_cache"):
        if (dot_src / sub).exists():
            copy_tree_clean(dot_src / sub, dot_dst / sub)

    print("[3/5] Staging pruned data/ directories (Skywatch, Oidong/Longsong, Characters & Kits)...", flush=True)
    data_src = gd_src / "data"
    data_dst = gd_dst / "data"
    data_dst.mkdir(parents=True, exist_ok=True)

    for dname in ("sky", "sfx", "ground_layers", "world-oidong-highrift"):
        if (data_src / dname).exists():
            print(f"  - copying data/{dname} ...", flush=True)
            copy_tree_clean(data_src / dname, data_dst / dname)

    stage_pruned_characters(data_src / "characters", data_dst / "characters", gd_src)

    kits_src = data_src / "kits"
    kits_dst = data_dst / "kits"
    kits_dst.mkdir(parents=True, exist_ok=True)
    for kfn in NEEDED_KIT_FILES:
        if (kits_src / kfn).exists():
            shutil.copy2(kits_src / kfn, kits_dst / kfn)

    oid_tex_src = data_src / "biome-testbed" / "oidong" / "valley" / "tex"
    if oid_tex_src.exists():
        copy_tree_clean(oid_tex_src, data_dst / "biome-testbed" / "oidong" / "valley" / "tex")

    for ext_rel in (
        Path("settlements/jimjam/tex"),
        Path("settlements/longsong/tex"),
        Path("settlements/iziz/tex"),
        Path("kits/xanadu/tex"),
        Path("biomes/nhighlands/tex"),
    ):
        s_ext = REPO / ext_rel
        if s_ext.exists():
            print(f"  - copying runtime/{ext_rel.as_posix()} ...", flush=True)
            copy_tree_clean(s_ext, rt / ext_rel)

    # Only `sky.moon.*` (~2 MB) inside `core/materials/library` is read by Godot (`sky.gd`), saving 1.85 GB!
    mat_lib_src = REPO / "core" / "materials" / "library"
    if mat_lib_src.exists():
        for moon_dir in sorted(mat_lib_src.glob("sky.moon.*")):
            if moon_dir.is_dir():
                copy_tree_clean(moon_dir, rt / "core" / "materials" / "library" / moon_dir.name)

    print("[4/5] Building ZIP archive dist/krator-itch-demo.zip (deflate level 9)...", flush=True)
    if zip_path.exists():
        try:
            zip_path.unlink()
        except PermissionError:
            zip_path = REPO / "dist" / "krator-itch-demo-v2.zip"
            if zip_path.exists():
                zip_path.unlink()
            print(f"  (Note: dist/krator-itch-demo.zip is open in Explorer; writing {zip_path.name} instead.)", flush=True)

    file_count = 0
    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for fpath in sorted(out_dir.rglob("*")):
            if fpath.is_file():
                arcname = fpath.relative_to(out_dir).as_posix()
                comp = zipfile.ZIP_STORED if fpath.suffix.lower() in (".webp", ".png", ".jpg", ".mp3") else zipfile.ZIP_DEFLATED
                zf.write(fpath, arcname, compress_type=comp)
                file_count += 1

    raw_bytes = zip_path.stat().st_size
    mib = raw_bytes / (1024 * 1024)
    dec_mb = raw_bytes / 1_000_000
    if used_temp_stage:
        live_dir = REPO / "dist" / "krator-itch-demo"
        for spath in out_dir.rglob("*"):
            if spath.is_file():
                dpath = live_dir / spath.relative_to(out_dir)
                try:
                    dpath.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(spath, dpath)
                except PermissionError:
                    pass
        shutil.rmtree(out_dir, ignore_errors=True)
        print("  (Note: dist/krator-itch-demo had a locked file in use, so zip was built from clean staging and unlocked files were synced in-place.)")
    print(f"[5/5] Done in {time.time() - t0:.1f}s! {file_count} files -> {zip_path} ({mib:.1f} MiB / {dec_mb:.1f} MB)", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
