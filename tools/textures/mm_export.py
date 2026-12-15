#!/usr/bin/env python3
"""Export Material Maker 1.8+ `.ptex` procedural node graphs directly into Krator's 1K PBR material library format.

    python3 tools/textures/mm_export.py --mm /path/to/material_maker.x86_64 --out /tmp/mm_lib graph1.ptex [graph2.ptex ...]

Drives Material Maker's native Godot 4 CLI (`--export-material --target "Godot/Godot 4 ORM"`) — automatically
wrapping in `xvfb-run -a` on headless Linux when `DISPLAY` is unset — and converts each exported
`(<slug>_albedo.png, <slug>_normal.png, <slug>_orm.png)` triplet into a ready-to-pack Krator material-library
directory `<out>/<lib_id>/`:
  - `albedo.jpg`     (1024x1024 sRGB 4:4:4 Q95, or `albedo.png` RGBA when cutout opacity is present)
  - `normal.jpg`     (1024x1024 OpenGL `+Y` tangent-space normal, unit-renormalized, 4:4:4 Q95)
  - `roughness.png`  (1024x1024 linear 8-bit `ORM.g`)
  - `metallic.png`   (1024x1024 linear 8-bit `ORM.b` — per-texel metal vs non-metal separation!)
  - `ao.jpg`         (1024x1024 linear 8-bit `ORM.r` cavity occlusion)
  - `meta.json`      (canonical Krator `core/materials/library` record + SHA1 provenance of `.ptex`)
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Dict, List, Optional
import numpy as np
from PIL import Image

SIZE = 1024


def find_mm_binary(explicit: Optional[str] = None) -> Path:
    candidates = []
    if explicit:
        candidates.append(Path(explicit))
    env_mm = os.environ.get("MATERIAL_MAKER_BIN")
    if env_mm:
        candidates.append(Path(env_mm))
    candidates.extend([
        Path("/tmp/mm18/material_maker_1_8_linux/material_maker.x86_64"),
        Path(shutil.which("material_maker") or ""),
        Path(shutil.which("material_maker.x86_64") or ""),
    ])
    for c in candidates:
        if str(c) and c.is_file():
            return c.resolve()
    raise FileNotFoundError("Material Maker binary not found; pass --mm /path/to/material_maker.x86_64")


def ensure_steam_appid(mm_bin: Path) -> None:
    """Material Maker 1.8 checks `steam_appid.txt` beside its binary to avoid Steam self-relaunch."""
    appid = mm_bin.parent / "steam_appid.txt"
    if not appid.exists():
        try:
            appid.write_text("4110830\n", encoding="utf-8", newline="\n")
        except OSError:
            pass


def run_mm_export(mm_bin: Path, ptex_files: List[Path], raw_dir: Path, timeout_s: int = 120) -> None:
    import signal
    import time

    ensure_steam_appid(mm_bin)
    raw_dir.mkdir(parents=True, exist_ok=True)
    cmd: List[str] = []
    if sys.platform.startswith("linux") and not os.environ.get("DISPLAY"):
        xvfb = shutil.which("xvfb-run")
        if xvfb:
            cmd.extend([xvfb, "-a", "-s", "-screen 0 1280x1024x24"])
    cmd.extend([
        str(mm_bin),
        "--export-material",
        "--target",
        "Godot/Godot 4 ORM",
        "-o",
        str(raw_dir),
        *[str(p.resolve()) for p in ptex_files],
    ])
    expected = []
    for p in ptex_files:
        for suf in ("_albedo.png", "_normal.png", "_orm.png"):
            expected.append(raw_dir / f"{p.stem}{suf}")

    proc = subprocess.Popen(
        cmd,
        cwd=str(mm_bin.parent),
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        start_new_session=True,
    )
    t0 = time.monotonic()
    try:
        while proc.poll() is None:
            if all(ep.is_file() and ep.stat().st_size > 256 for ep in expected):
                # Give Material Maker 0.6s to flush final PNG chunks, then close cleanly
                time.sleep(0.6)
                break
            if (time.monotonic() - t0) > timeout_s:
                break
            time.sleep(0.35)
    finally:
        if proc.poll() is None:
            try:
                os.killpg(proc.pid, signal.SIGTERM)
                proc.wait(timeout=3)
            except Exception:
                try:
                    os.killpg(proc.pid, signal.SIGKILL)
                except Exception:
                    pass



def ingest_mm_set(
    ptex_path: Path,
    raw_dir: Path,
    out_root: Path,
    lib_id: Optional[str] = None,
    scale_m: float = 0.24,
    family: str = "armor",
) -> Dict[str, object]:
    stem = ptex_path.stem
    target_id = lib_id or stem.replace("__", ".")
    alb_p = raw_dir / f"{stem}_albedo.png"
    nrm_p = raw_dir / f"{stem}_normal.png"
    orm_p = raw_dir / f"{stem}_orm.png"
    if not (alb_p.is_file() and nrm_p.is_file() and orm_p.is_file()):
        raise RuntimeError(f"Material Maker export missing outputs for {stem} in {raw_dir}")

    ldir = out_root / target_id
    ldir.mkdir(parents=True, exist_ok=True)

    alb_im = Image.open(alb_p).convert("RGBA")
    if alb_im.size != (SIZE, SIZE):
        alb_im = alb_im.resize((SIZE, SIZE), Image.LANCZOS)
    alb_np = np.asarray(alb_im, dtype=np.float32) / 255.0
    has_cutout = bool(float(alb_np[..., 3].min()) < 0.94)
    if has_cutout:
        alb_im.save(ldir / "albedo.png", format="PNG")
        map_name = "albedo.png"
    else:
        alb_im.convert("RGB").save(ldir / "albedo.jpg", format="JPEG", quality=95, subsampling=0)
        map_name = "albedo.jpg"

    nrm_im = Image.open(nrm_p).convert("RGB")
    if nrm_im.size != (SIZE, SIZE):
        nrm_im = nrm_im.resize((SIZE, SIZE), Image.LANCZOS)
    n_xyz = np.asarray(nrm_im, dtype=np.float32) / 255.0 * 2.0 - 1.0
    n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
    n_u8 = np.clip((n_xyz * 0.5 + 0.5) * 255.0, 0.0, 255.0).astype(np.uint8)
    Image.fromarray(n_u8).save(ldir / "normal.jpg", format="JPEG", quality=95, subsampling=0)

    orm_im = Image.open(orm_p).convert("RGB")
    if orm_im.size != (SIZE, SIZE):
        orm_im = orm_im.resize((SIZE, SIZE), Image.LANCZOS)
    orm_u8 = np.asarray(orm_im, dtype=np.uint8)
    ao_u8 = orm_u8[..., 0]
    rgh_u8 = orm_u8[..., 1]
    met_u8 = orm_u8[..., 2]

    Image.fromarray(ao_u8, mode="L").save(ldir / "ao.jpg", format="JPEG", quality=94)
    Image.fromarray(rgh_u8, mode="L").save(ldir / "roughness.png", format="PNG")
    Image.fromarray(met_u8, mode="L").save(ldir / "metallic.png", format="PNG")

    sha1 = hashlib.sha1(ptex_path.read_bytes()).hexdigest()
    mean_rgh = round(float(rgh_u8.mean() / 255.0), 3)
    mean_met = round(float(met_u8.mean() / 255.0), 3)
    metal_frac = round(float((met_u8 > 128).mean()), 3)
    nonmetal_frac = round(float((met_u8 < 32).mean()), 3)

    meta = {
        "maps": {
            "map": map_name,
            "normalMap": "normal.jpg",
            "roughnessMap": "roughness.png",
            "metallicMap": "metallic.png",
            "aoMap": "ao.jpg",
        },
        "processing": {
            "script": "tools/textures/mm_export.py",
            "version": 1,
            "stats": {
                "size": [SIZE, SIZE],
                "mean_roughness": mean_rgh,
                "mean_metallic": mean_met,
                "metallic_texel_fraction": metal_frac,
                "dielectric_texel_fraction": nonmetal_frac,
                "has_cutout_alpha": has_cutout,
            },
        },
        "record": {
            "colour": "#ffffff",
            "family": family,
            "id": target_id,
            "metal": mean_met,
            "pattern": True,
            "roughness": mean_rgh,
            "scale": [scale_m, scale_m],
            "tint": False,
        },
        "source": {
            "file": ptex_path.name,
            "generator": "Material Maker 1.8 CLI (--export-material --target 'Godot/Godot 4 ORM')",
            "licence": "CC0 / procedural .ptex authored for Krator",
            "sha1": sha1,
        },
    }
    with open(ldir / "meta.json", "w", encoding="utf-8", newline="\n") as f:
        json.dump(meta, f, indent=1, sort_keys=True)
        f.write("\n")
    return meta["processing"]["stats"]  # type: ignore[return-value]


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--mm", default=None, help="Path to Material Maker binary")
    ap.add_argument("--out", required=True, help="Output material-library root directory")
    ap.add_argument("--scale", type=float, default=0.24, help="Physical tile scale in meters")
    ap.add_argument("--family", default="armor", help="Material family tag")
    ap.add_argument("ptex", nargs="+", help="Input .ptex graph file(s)")
    args = ap.parse_args()

    mm_bin = find_mm_binary(args.mm)
    ptex_paths = [Path(p) for p in args.ptex]
    out_root = Path(args.out)
    with tempfile.TemporaryDirectory(prefix="krator_mm_raw_") as td:
        raw_dir = Path(td)
        run_mm_export(mm_bin, ptex_paths, raw_dir)
        for p in ptex_paths:
            st = ingest_mm_set(p, raw_dir, out_root, scale_m=args.scale, family=args.family)
            print(f"[mm_export] {p.stem} -> {out_root / p.stem.replace('__', '.')}: {st}")


if __name__ == "__main__":
    main()
