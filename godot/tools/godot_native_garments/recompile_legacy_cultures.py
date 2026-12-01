"""Zero-Rewrite Legacy Culture Recompiler (`godot/tools/godot_native_garments/recompile_legacy_cultures.py`).

Intercepts `garments.core.assemble_garment` (and module-level `assemble_garment` imports across
`core/charactermodels/tools/garments/cultures/*.py`) and compiles existing procedural culture scripts
directly through `compiler.py` **v2** into `godot/data/characters/`:
  - `1024x1024` JPEG Q95 sRGB Albedo (`keep >= 0.68` true hue/value drift; RGBA PNG only when `alpha_cut > 0`)
  - `1024x1024` JPEG Q95 OpenGL Normal Map (library + auto-inferred cultural pattern + micro-relief)
  - `512x512` JPEG Q95 (4:4:4) Packed ORM (`R = Baked 3D Multi-Part AO`, `G = Roughness`, `B = Metallic`)
  - `TEXCOORD_1` (`UV2`) signed `[-1..+1]` strip/band/rim bevel coordinates + auto `solidify_plate_grid`
  - Analytical Lengyel `TANGENT`s + `mip_var_lo/hi` M2 specular AA + `CLEARCOAT`/`ANISOTROPY`/`BACKLIGHT` metadata
  - Direct `GSH1` `.gshapes.bin` blend-shape emission and `kit_godot_native.json` merge
  - Zero files written or dirtied inside `core/charactermodels/`!

Usage:
  # Run full Phase 1 Pilot Recompile (legacy pilot cultures + v2 re-encode of scyvoi/zeijani/shumari + merge):
  python -u godot/tools/godot_native_garments/recompile_legacy_cultures.py --pilot --reencode-v1

  # Or compile arbitrary culture module(s) (e.g. for Phase 2 sharded workers):
  python -u godot/tools/godot_native_garments/recompile_legacy_cultures.py --modules iziz iziz_subjects --no-merge
"""
from __future__ import annotations

import argparse
from contextlib import contextmanager
import gc
import importlib
import subprocess
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CORE_CHAR_DIR = REPO_ROOT / "core" / "charactermodels"
CHAR_TOOLS = CORE_CHAR_DIR / "tools"
CULTURES_DIR = CHAR_TOOLS / "garments" / "cultures"

for p_str in (str(HERE), str(CHAR_TOOLS)):
    if p_str not in sys.path:
        sys.path.insert(0, p_str)

import compiler as gnat
import merge_native_overlay
from garments import core as gcore
from garments import paint as gpaint


PHASE1_PILOT_MODULES: List[str] = [
    "iziz",
    "iziz_subjects",
    "xanadu",              # Includes base `xanadu` + `xanadu_prismarchy` + `xanadu_society` (all 26 tiers!)
    "historians",          # Includes `historians` + `historians_core_high` + `historians_outer_nodes`!
    "northern_caravaneers",
]

V1_NATIVE_SCRIPTS: List[str] = [
    "scyvoi_native.py",
    "zeijani_native.py",
    "shumari_native.py",
]


@contextmanager
def _protect_core_charactermodels_writes():
    """Block any legacy script `main()` from writing `*_manifest.json` inside `core/charactermodels/`."""
    orig_wt = Path.write_text
    orig_wb = Path.write_bytes
    core_resolved = CORE_CHAR_DIR.resolve()

    def _safe_wt(self: Path, data: str, *args: Any, **kwargs: Any) -> int:
        try:
            if self.resolve().is_relative_to(core_resolved):
                return len(data)
        except Exception:
            pass
        return orig_wt(self, data, *args, **kwargs)

    def _safe_wb(self: Path, data: bytes, *args: Any, **kwargs: Any) -> int:
        try:
            if self.resolve().is_relative_to(core_resolved):
                return len(data)
        except Exception:
            pass
        return orig_wb(self, data, *args, **kwargs)

    Path.write_text = _safe_wt  # type: ignore[assignment]
    Path.write_bytes = _safe_wb  # type: ignore[assignment]
    try:
        yield
    finally:
        Path.write_text = orig_wt  # type: ignore[assignment]
        Path.write_bytes = orig_wb  # type: ignore[assignment]


@contextmanager
def _intercept_garment_compiler(captured_by_body_gid: Dict[Tuple[str, str], Dict[str, Any]]):
    """Redirect `garments.core.assemble_garment` + cultural tex sampling (`keep >= 0.70`) through `compiler.py` v2!"""
    orig_assemble = gcore.assemble_garment
    orig_sample_ctex = gpaint.sample_cultural_tex

    def _v2_sample_cultural_tex(key: str, w: int, h: int, fg: Any, bg: Any, pal_blend: float = 0.30):
        # M8 True Chromaticity Policy (`keep >= 0.68`): cap `pal_blend <= 0.30` so multi-hue pattern scans never grey-wash!
        return orig_sample_ctex(key, w, h, fg, bg, pal_blend=min(float(pal_blend), 0.30))

    def _v2_assemble_garment(
        gid: str,
        label: str,
        slot: str,
        culture: str,
        parts: Any,
        covers_hair: bool = False,
        covers_face: bool = False,
        open_torso: bool = False,
        legged: bool = False,
        allow_floating: bool = False,
        **extra_kw: Any,
    ) -> Dict[str, Any]:
        ent = gnat.compile_godot_garment(
            gid=gid,
            label=label,
            slot=slot,
            parts=parts,
            culture=culture,
            covers_hair=covers_hair,
            covers_face=covers_face,
            legged=legged,
            open_torso=open_torso,
            allow_floating=allow_floating,
            arms=int(extra_kw.get("arms", 2)),
        )
        b_id = str(ent.get("_body") or gcore.BODY_ID)
        captured_by_body_gid[(b_id, gid)] = ent
        return ent

    gcore.assemble_garment = _v2_assemble_garment
    gpaint.sample_cultural_tex = _v2_sample_cultural_tex
    patched_mods = []
    for mod_name, mod_obj in list(sys.modules.items()):
        if mod_obj is not None and mod_name.startswith("garments.") and hasattr(mod_obj, "assemble_garment"):
            if getattr(mod_obj, "assemble_garment") is orig_assemble:
                setattr(mod_obj, "assemble_garment", _v2_assemble_garment)
                patched_mods.append(mod_obj)
    try:
        yield
    finally:
        gcore.assemble_garment = orig_assemble
        gpaint.sample_cultural_tex = orig_sample_ctex
        for mod_obj in patched_mods:
            setattr(mod_obj, "assemble_garment", orig_assemble)


def _run_culture_module_builders(mod: Any, mod_stem: str) -> None:
    """Invoke the canonical M+F wardrobe builder entrypoint on an imported `garments.cultures.<mod_stem>` module."""
    # 1. Special scoped multi-body helper (`northern_caravaneers.py`)
    if hasattr(mod, "northern_caravaneers_motif_scope") and hasattr(mod, "build_northern_caravaneers_body"):
        with mod.northern_caravaneers_motif_scope():
            for b_id in ("mpfb_male", "mpfb_female"):
                mod.build_northern_caravaneers_body(b_id)
        return

    # 2. Exact `build_<mod_stem>_kit()` entrypoint (`iziz`, `iziz_subjects`, `xanadu`, `xanadu_society`, `xanadu_prismarchy`, `historians`, ...)
    exact_kit_fn = getattr(mod, f"build_{mod_stem}_kit", None)
    if callable(exact_kit_fn):
        exact_kit_fn()
        return

    # 3. Any zero-arg `build_*_kit()` function defined in the module
    for attr_nm in dir(mod):
        if attr_nm.startswith("build_") and attr_nm.endswith("_kit"):
            fn = getattr(mod, attr_nm)
            if callable(fn) and getattr(fn, "__module__", "") == mod.__name__:
                fn()
                return

    # 4. Per-body `build_*_body(body_id)` function
    for attr_nm in dir(mod):
        if attr_nm.startswith("build_") and attr_nm.endswith("_body"):
            fn = getattr(mod, attr_nm)
            if callable(fn) and getattr(fn, "__module__", "") == mod.__name__:
                for b_id in ("mpfb_male", "mpfb_female"):
                    fn(b_id)
                return

    # 5. Fallback to `build_all()` or `main()` (with core write protection active)
    if hasattr(mod, "build_all") and callable(mod.build_all):
        mod.build_all()
    elif hasattr(mod, "main") and callable(mod.main):
        mod.main()
    else:
        raise RuntimeError(f"Could not find a wardrobe builder entrypoint in garments.cultures.{mod_stem}")


def recompile_legacy_module(mod_stem: str) -> Path:
    """Compile a single `garments.cultures.<mod_stem>` script directly to Godot-Native v2 1K PBR + `UV2` Bevels."""
    t0 = time.perf_counter()
    print(f"\n>>> Recompiling legacy culture module `garments.cultures.{mod_stem}` -> Godot-Native v2 1K PBR...")
    captured: Dict[Tuple[str, str], Dict[str, Any]] = {}

    with _protect_core_charactermodels_writes(), _intercept_garment_compiler(captured):
        mod = importlib.import_module(f"garments.cultures.{mod_stem}")
        # Ensure module-level `assemble_garment` is bound to our v2 interceptor even if imported earlier
        if hasattr(mod, "assemble_garment"):
            setattr(mod, "assemble_garment", gcore.assemble_garment)
        _run_culture_module_builders(mod, mod_stem)

    male_items = [ent for (b_id, _), ent in captured.items() if b_id == "mpfb_male"]
    female_items = [ent for (b_id, _), ent in captured.items() if b_id == "mpfb_female"]
    if not male_items and not female_items:
        raise RuntimeError(f"Module `{mod_stem}` produced 0 intercepted garments!")

    sample_ent = male_items[0] if male_items else female_items[0]
    culture_id = str(sample_ent.get("culture") or mod_stem)
    dt = time.perf_counter() - t0
    gc.collect()

    # Legacy cultures already have their complete multi-module `peoples.json` records in `godot/data/characters/peoples.json`,
    # so `people_entry=None` updates `kit_godot_native.json` + `base_godot_native.gshapes.bin` non-destructively!
    return gnat.write_culture_manifest(
        culture_id=culture_id,
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=dt,
        manifest_stem=mod_stem,
    )


def reencode_v1_native_cultures() -> None:
    """Re-run `scyvoi_native.py`, `zeijani_native.py`, `shumari_native.py` through `compiler.py` v2!"""
    for script_name in V1_NATIVE_SCRIPTS:
        script_path = HERE / script_name
        print(f"\n>>> Re-encoding Godot-Native culture `{script_name}` with Compiler v2 (`UV2` Bevels + Lean JPEG-Q95/512-ORM)...")
        subprocess.run([sys.executable, "-u", str(script_path)], check=True)


def main() -> None:
    ap = argparse.ArgumentParser(description="Zero-Rewrite Legacy Culture Recompiler (Compiler v2)")
    ap.add_argument("--pilot", action="store_true", help="Compile the Phase 1 pilot legacy culture set")
    ap.add_argument("--modules", nargs="*", default=[], help="Specific `garments.cultures.<module>` stems to compile")
    ap.add_argument("--reencode-v1", action="store_true", help="Re-encode scyvoi, zeijani, and shumari with Compiler v2")
    ap.add_argument("--no-merge", action="store_true", help="Skip running `merge_native_overlay.py` at the end")
    args = ap.parse_args()

    mods_to_run: List[str] = []
    if args.pilot:
        mods_to_run.extend(PHASE1_PILOT_MODULES)
    for m in args.modules:
        if m not in mods_to_run:
            mods_to_run.append(m)

    if not mods_to_run and not args.reencode_v1:
        ap.error("Specify `--pilot`, `--modules <m1> <m2> ...`, and/or `--reencode-v1`.")

    t_all = time.perf_counter()
    for mod_stem in mods_to_run:
        recompile_legacy_module(mod_stem)

    if args.reencode_v1:
        reencode_v1_native_cultures()

    if not args.no_merge:
        print("\n>>> Merging all Godot-Native v2 manifests & rebuilding `base_godot_native.gshapes.bin`...")
        merge_native_overlay.main()

    print(f"\n[PHASE 1 COMPILER v2 COMPLETE] Total wall-clock: {time.perf_counter() - t_all:.2f}s")


if __name__ == "__main__":
    main()
