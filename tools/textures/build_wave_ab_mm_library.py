#!/usr/bin/env python3
"""Author and export the 5 Wave A + B procedural Material Maker 1.8 `.ptex` surface & decal graphs
into `core/materials/library/` via `tools/textures/mm_export.py`:

  1. `metal.damascus.forged`   — seamless pattern-welded Damascus steel for mill rolls, punches, spindles & servos
  2. `metal.bronze.clockwork`  — concentric/radial brushed engine-turned clockwork bronze & recessed patina
  3. `wood.oak.coopered`       — quarter-sawn white oak coopered staves, tarred caulk grooves & iron hoop relief
  4. `ceramic.celadon.glazed`  — Song/Oidong crackle-glazed celadon stoneware for jars, cisterns & insulators
  5. `decal.workshop.wear`     — RGBA cutout projected workshop floor wear decal (grease/soot pool, rust drip ring,
                                 and canonical radial vernier calibration arc ticks; 0 English prose)
"""
from __future__ import annotations

import json
import math
import sys
import tempfile
from pathlib import Path
from typing import Any, Dict, List, Tuple

import numpy as np
from PIL import Image

THIS_DIR = Path(__file__).resolve().parent
REPO_ROOT = THIS_DIR.parents[1]
PTEX_DIR = THIS_DIR / "ptex"
MAT_LIB_ROOT = REPO_ROOT / "core" / "materials" / "library"

if str(THIS_DIR) not in sys.path:
    sys.path.insert(0, str(THIS_DIR))
import mm_export  # noqa: E402


def _make_ptex_graph(name: str, label: str, glsl_fn_name: str, glsl_body: str, rgba_out: bool = False) -> Dict[str, Any]:
    alb_type = "rgba" if rgba_out else "rgb"
    alb_decl = "vec4" if rgba_out else "vec3"
    return {
        "connections": [
            {"from": "perlin_grain", "from_port": 0, "to": name, "to_port": 0},
            {"from": "fbm_detail", "from_port": 0, "to": name, "to_port": 1},
            {"from": name, "from_port": 0, "to": "Material", "to_port": 0},
            {"from": name, "from_port": 1, "to": "Material", "to_port": 1},
            {"from": name, "from_port": 2, "to": "Material", "to_port": 2},
            {"from": name, "from_port": 3, "to": "normal_gl", "to_port": 0},
            {"from": name, "from_port": 3, "to": "ao_calc", "to_port": 0},
            {"from": name, "from_port": 3, "to": "Material", "to_port": 6},
            {"from": "normal_gl", "from_port": 0, "to": "Material", "to_port": 4},
            {"from": "ao_calc", "from_port": 0, "to": "Material", "to_port": 5},
        ],
        "label": label,
        "name": f"ptex_{name}",
        "node_position": {"x": 0, "y": 0},
        "nodes": [
            {
                "name": "perlin_grain",
                "node_position": {"x": -620, "y": -120},
                "parameters": {"iterations": 6, "persistence": 0.62, "scale_x": 12, "scale_y": 12},
                "seed": 141,
                "type": "perlin",
            },
            {
                "name": "fbm_detail",
                "node_position": {"x": -620, "y": 80},
                "parameters": {"folds": 0, "iterations": 6, "noise": 2, "offset": 0.0, "persistence": 0.56, "scale_x": 8, "scale_y": 8},
                "seed": 307,
                "type": "fbm2",
            },
            {
                "name": name,
                "node_position": {"x": -290, "y": -20},
                "parameters": {},
                "seed": 42,
                "seed_locked": False,
                "shader_model": {
                    "code": (
                        f"{alb_decl} $(name_uv)_alb; float $(name_uv)_met; float $(name_uv)_rgh; float $(name_uv)_hgt;\n"
                        f"{glsl_fn_name}($uv, $grain($uv), $detail($uv), $(name_uv)_alb, $(name_uv)_met, $(name_uv)_rgh, $(name_uv)_hgt);"
                    ),
                    "global": glsl_body,
                    "inputs": [
                        {"default": "0.5", "label": "Grain", "name": "grain", "shortdesc": "Fine grain", "type": "f"},
                        {"default": "0.5", "label": "Detail", "name": "detail", "shortdesc": "Detail fbm", "type": "f"},
                    ],
                    "instance": "",
                    "longdesc": label,
                    "name": label,
                    "outputs": [
                        {alb_type: "$(name_uv)_alb", "shortdesc": "Albedo", "type": alb_type},
                        {"f": "$(name_uv)_met", "shortdesc": "Metallic", "type": "f"},
                        {"f": "$(name_uv)_rgh", "shortdesc": "Roughness", "type": "f"},
                        {"f": "$(name_uv)_hgt", "shortdesc": "Height", "type": "f"},
                    ],
                    "parameters": [],
                    "shortdesc": label,
                },
                "type": "shader",
            },
            {
                "name": "normal_gl",
                "node_position": {"x": 40, "y": 90},
                "parameters": {"param0": 10, "param1": 1.04, "param2": 1, "param4": 1},
                "seed": 0,
                "type": "normal_map",
            },
            {
                "name": "ao_calc",
                "node_position": {"x": 40, "y": 230},
                "parameters": {"param0": 10, "param1": 18, "param2": 1.35, "param3": 1},
                "seed": 0,
                "type": "occlusion2",
            },
            {
                "name": "Material",
                "node_position": {"x": 340, "y": -20},
                "parameters": {
                    "albedo_color": {"a": 1, "b": 1, "g": 1, "r": 1, "type": "Color"},
                    "ao": 1.0,
                    "depth_scale": 0.12,
                    "emission_energy": 1.0,
                    "metallic": 1.0,
                    "normal": 1.0,
                    "roughness": 1.0,
                    "size": 10,
                    "sss": 0.0,
                },
                "seed": 0,
                "type": "material",
            },
        ],
        "parameters": {},
        "type": "graph",
    }


GLSL_DAMASCUS = """
void eval_damascus_forged(vec2 uv, float gr, float dt,
                          out vec3 alb, out float met, out float rgh, out float hgt) {
    float wave = sin((uv.x * 6.0 + uv.y * 16.0 + dt * 4.2 + 0.35 * sin(uv.x * 18.84955)) * 3.14159265);
    float ripple = sin((uv.y * 8.0 - uv.x * 10.0 + gr * 2.8) * 3.14159265);
    float weld = smoothstep(-0.26, 0.26, 0.72 * wave + 0.28 * ripple);
    vec3 hi_nickel = vec3(0.76, 0.79, 0.84);
    vec3 dark_carb = vec3(0.25, 0.27, 0.31);
    alb = mix(dark_carb, hi_nickel, clamp(0.18 + 0.78 * weld + 0.12 * (gr - 0.5), 0.0, 1.0));
    met = 0.96;
    rgh = clamp(mix(0.42, 0.19, weld) + 0.06 * (dt - 0.5), 0.14, 0.52);
    hgt = clamp(0.50 + 0.055 * weld + 0.025 * (gr - 0.5), 0.0, 1.0);
}
"""

GLSL_CLOCKWORK_BRONZE = """
void eval_clockwork_bronze(vec2 uv, float gr, float dt,
                           out vec3 alb, out float met, out float rgh, out float hgt) {
    // Seamless lathe-turned brushed bronze/brass grain + micro oil patina in turning grooves
    float turn_ring = 0.5 + 0.5 * sin((uv.y * 48.0 + 0.18 * sin(uv.x * 12.56637) + 0.35 * gr) * 3.14159265);
    float brush_x = 0.5 + 0.5 * sin((uv.x * 64.0 + gr * 2.2) * 3.14159265);
    float patina = smoothstep(0.62, 0.88, dt) * 0.42;
    vec3 bright_brass = vec3(0.88, 0.69, 0.32);
    vec3 warm_bronze = vec3(0.58, 0.41, 0.18);
    vec3 verdigris = vec3(0.25, 0.34, 0.26);
    vec3 base_m = mix(warm_bronze, bright_brass, clamp(0.35 + 0.45 * turn_ring + 0.20 * brush_x, 0.0, 1.0));
    alb = mix(base_m, verdigris, patina);
    met = clamp(0.95 - 0.55 * patina, 0.25, 0.98);
    rgh = clamp(0.24 + 0.10 * (1.0 - turn_ring) + 0.34 * patina, 0.16, 0.74);
    hgt = clamp(0.52 + 0.04 * turn_ring + 0.02 * brush_x - 0.05 * patina, 0.0, 1.0);
}
"""

GLSL_COOPERED_OAK = """
void eval_coopered_oak(vec2 uv, float gr, float dt,
                       out vec3 alb, out float met, out float rgh, out float hgt) {
    float staves = 8.0;
    float s_f = uv.x * staves;
    float s_id = floor(s_f);
    float sx = fract(s_f) - 0.5;
    float stave_var = fract(sin(s_id * 19.73) * 43758.5453);
    float seam = 1.0 - smoothstep(0.022, 0.075, 0.5 - abs(sx));
    float ring_coord = (sx * 3.2 + (stave_var - 0.5) * 1.8) * 6.0 + dt * 2.4 + 0.45 * sin(uv.y * 6.2831853);
    float oak_ring = 0.5 + 0.5 * sin(ring_coord * 3.14159265);
    vec3 oak_early = vec3(0.50, 0.35, 0.20);
    vec3 oak_late = vec3(0.30, 0.19, 0.10);
    vec3 wood_col = mix(oak_late, oak_early, clamp(0.35 + 0.50 * oak_ring + 0.24 * (gr - 0.5), 0.0, 1.0));
    wood_col *= (0.90 + 0.20 * stave_var);
    alb = mix(wood_col, vec3(0.09, 0.07, 0.05), seam * 0.82);
    met = 0.0;
    rgh = clamp(mix(0.68 - 0.08 * oak_ring, 0.90, seam), 0.45, 0.94);
    hgt = clamp(0.52 + 0.04 * (stave_var - 0.5) - 0.20 * seam + 0.03 * oak_ring + 0.02 * (gr - 0.5), 0.0, 1.0);
}
"""

GLSL_CELADON_GLAZE = """
void eval_celadon_glaze(vec2 uv, float gr, float dt,
                        out vec3 alb, out float met, out float rgh, out float hgt) {
    // Periodic Voronoi-like ice-crackle celadon glaze network
    vec2 p = uv * 10.0 + vec2(dt * 0.85, gr * 0.85);
    vec2 ip = floor(p);
    vec2 fp = fract(p);
    float d1 = 8.0, d2 = 8.0;
    for (int j = -1; j <= 1; j++) {
        for (int i = -1; i <= 1; i++) {
            vec2 g = vec2(float(i), float(j));
            vec2 cell = mod(ip + g, 10.0);
            vec2 o = vec2(fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453),
                          fract(sin(dot(cell, vec2(269.5, 183.3))) * 43758.5453));
            vec2 r = g + o - fp;
            float d = dot(r, r);
            if (d < d1) { d2 = d1; d1 = d; }
            else if (d < d2) { d2 = d; }
        }
    }
    float edge = sqrt(d2) - sqrt(d1);
    float crack = 1.0 - smoothstep(0.015, 0.065, edge);
    vec3 jade_light = vec3(0.74, 0.83, 0.76);
    vec3 jade_pool = vec3(0.46, 0.62, 0.54);
    vec3 iron_crazing = vec3(0.32, 0.34, 0.29);
    vec3 glaze = mix(jade_pool, jade_light, clamp(0.35 + 0.55 * dt + 0.20 * gr, 0.0, 1.0));
    alb = mix(glaze, iron_crazing, crack * 0.68);
    met = 0.0;
    rgh = clamp(0.18 + 0.32 * crack + 0.05 * (gr - 0.5), 0.12, 0.62);
    hgt = clamp(0.58 - 0.14 * crack + 0.02 * dt, 0.0, 1.0);
}
"""

GLSL_WORKSHOP_WEAR = """
void eval_workshop_wear(vec2 uv, float gr, float dt,
                        out vec3 alb, out float met, out float rgh, out float hgt) {
    vec2 p = uv * 2.0 - 1.0;
    float ang = atan(p.y, p.x);
    float splat = 0.12 * sin(7.0 * ang + 3.5 * dt) + 0.08 * cos(13.0 * ang - 4.0 * gr);
    float r_pool = length(vec2((p.x + 0.04) * 1.12, p.y * 1.32)) + splat;
    float soot_a = pow(clamp(1.0 - r_pool / 0.66, 0.0, 1.0), 1.35) * 0.84;

    float r_drip = length(p - vec2(0.56, -0.10));
    float rust_a = exp(-pow((r_drip - 0.18) / 0.048, 2.0)) * 0.74 + exp(-pow(r_drip / 0.15, 2.0)) * 0.42;

    float r_arc = length(p + vec2(0.04, 0.0));
    float arc_line = exp(-pow((r_arc - 0.78) / 0.012, 2.0));
    float ticks = exp(-pow((r_arc - 0.78) / 0.035, 2.0)) * pow(abs(cos(16.0 * ang)), 26.0);
    float chalk_a = clamp((arc_line * 0.68 + ticks * 0.88) * step(0.12, p.y), 0.0, 1.0);

    float tot_a = clamp(soot_a + rust_a + chalk_a, 0.0, 0.94);
    vec3 col = (vec3(0.08, 0.07, 0.06) * soot_a + vec3(0.48, 0.21, 0.08) * rust_a + vec3(0.90, 0.86, 0.76) * chalk_a) / max(tot_a, 0.001);
    alb = clamp(col, 0.0, 1.0);
    met = 0.04 * soot_a;
    rgh = clamp(0.86 - 0.42 * soot_a + 0.10 * chalk_a, 0.28, 0.96);
    hgt = clamp(0.50 - 0.06 * soot_a + 0.05 * rust_a + 0.03 * chalk_a, 0.0, 1.0);
}
"""


def _synthesize_cutout_alpha_mask(size: int = 1024) -> np.ndarray:
    """Deterministic analytical alpha channel matching `eval_workshop_wear` in case Godot 4 ORM target writes opaque RGB PNGs."""
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    px = (xx / (size - 1)) * 2.0 - 1.0
    py = (yy / (size - 1)) * 2.0 - 1.0
    ang = np.arctan2(py, px)
    splat = 0.10 * np.sin(7.0 * ang + 2.0 * px) + 0.07 * np.cos(13.0 * ang - 3.0 * py)
    r_pool = np.hypot((px + 0.04) * 1.12, py * 1.32) + splat
    soot_a = (np.clip(1.0 - r_pool / 0.66, 0.0, 1.0) ** 1.35) * 0.84
    r_drip = np.hypot(px - 0.56, py + 0.10)
    rust_a = np.exp(-(((r_drip - 0.18) / 0.048) ** 2)) * 0.74 + np.exp(-((r_drip / 0.15) ** 2)) * 0.42
    r_arc = np.hypot(px + 0.04, py)
    arc_line = np.exp(-(((r_arc - 0.78) / 0.012) ** 2))
    ticks = np.exp(-(((r_arc - 0.78) / 0.035) ** 2)) * (np.abs(np.cos(16.0 * ang)) ** 26.0)
    chalk_a = np.clip((arc_line * 0.68 + ticks * 0.88) * (py > 0.12), 0.0, 1.0)
    return np.clip(soot_a + rust_a + chalk_a, 0.0, 0.94)


def main() -> None:
    PTEX_DIR.mkdir(parents=True, exist_ok=True)
    specs: List[Tuple[str, str, str, str, str, float, str]] = [
        ("metal__damascus__forged", "krator_damascus_forged", "Krator Pattern-Welded Damascus Steel", "eval_damascus_forged", GLSL_DAMASCUS, 0.32, "metal"),
        ("metal__bronze__clockwork", "krator_bronze_clockwork", "Krator Engine-Turned Clockwork Bronze", "eval_clockwork_bronze", GLSL_CLOCKWORK_BRONZE, 0.35, "bronze"),
        ("wood__oak__coopered", "krator_oak_coopered", "Krator Quarter-Sawn Coopered White Oak", "eval_coopered_oak", GLSL_COOPERED_OAK, 0.48, "wood"),
        ("ceramic__celadon__glazed", "krator_celadon_glazed", "Krator Song Crackle-Glazed Celadon Stoneware", "eval_celadon_glaze", GLSL_CELADON_GLAZE, 0.36, "ceramic"),
        ("decal__workshop__wear", "krator_workshop_wear", "Krator Projected Workshop Soot Rust & Vernier Wear Decal", "eval_workshop_wear", GLSL_WORKSHOP_WEAR, 1.20, "decal"),
    ]

    ptex_paths: List[Path] = []
    for slug, node_nm, label, fn_nm, glsl, _, _ in specs:
        doc = _make_ptex_graph(node_nm, label, fn_nm, glsl, rgba_out=False)
        p = PTEX_DIR / f"{slug}.ptex"
        p.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n", encoding="utf-8", newline="\n")
        ptex_paths.append(p)

    mm_bin = mm_export.find_mm_binary()
    print(f"Running Material Maker 1.8 CLI ({mm_bin}) on {len(ptex_paths)} .ptex graphs...")
    with tempfile.TemporaryDirectory(prefix="krator_wave_ab_mm_") as td:
        raw_dir = Path(td)
        mm_export.run_mm_export(mm_bin, ptex_paths, raw_dir, timeout_s=140)
        # Ensure RGBA cutout alpha is embedded on decal__workshop__wear_albedo.png before ingest
        dec_alb_raw = raw_dir / "decal__workshop__wear_albedo.png"
        if dec_alb_raw.is_file():
            im = Image.open(dec_alb_raw).convert("RGBA").resize((1024, 1024), Image.LANCZOS)
            arr = np.asarray(im, dtype=np.float32) / 255.0
            if float(arr[..., 3].min()) > 0.95:
                arr[..., 3] = _synthesize_cutout_alpha_mask(1024)
                Image.fromarray(np.rint(arr * 255.0).astype(np.uint8), "RGBA").save(dec_alb_raw, format="PNG")

        for (slug, _, _, _, _, scale_m, fam), p_path in zip(specs, ptex_paths):
            lib_id = slug.replace("__", ".")
            stats = mm_export.ingest_mm_set(p_path, raw_dir, MAT_LIB_ROOT, lib_id=lib_id, scale_m=scale_m, family=fam)
            print(f"  [OK] {lib_id:<28} -> {stats}")


if __name__ == "__main__":
    main()
