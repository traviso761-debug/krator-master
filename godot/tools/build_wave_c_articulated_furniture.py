#!/usr/bin/env python3
"""
godot/tools/build_wave_c_articulated_furniture.py
Wave C Masterwork Articulated Interactive Furniture Builder (`godot/data/furniture/*.glb`).

Builds 4 multi-node interactive 1K PBR Godot furniture `.glb` assets combining:
  - Watertight 2-manifold `manifold3d` CSG carcasses & dovetailed drawers (`add_hollow_box_csg`)
  - Pierced architectural *jali* / *mashrabiya* lattice doors & screens (`add_pierced_jali_screen`)
  - Outward-CCW PBD-inflated tufted mattresses & closed-end bolsters (`add_tufted_cushion`)
  - Material Maker 1.8 procedural 1K PBR sets (`wood.oak.coopered`, `ceramic.celadon.glazed`,
    `metal.bronze.clockwork`, `metal.damascus.forged`)
  - Connected hinge/runner load paths on articulated `Pivot_DoorL`, `Pivot_DoorR`, `Pivot_Lid`,
    and `Slide_Drawer*` child nodes (`min_y == 0.00000`, `assert_glb_100pct_pbr`, cultural taboos).
"""
from __future__ import annotations

import json
import math
import struct
import sys
from pathlib import Path
from typing import Dict, List, Tuple

import numpy as np

TOOLS_DIR = Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parents[1]
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from _trailside_pbr import (  # noqa: E402
    MultiMatMeshBuilder,
    PBRMatSpec,
    SceneNodeSpec,
    assert_glb_100pct_pbr,
    export_pbr_setpieces_glb,
    rot_x,
    rot_y,
    rot_z,
)

OUT_DIR = REPO_ROOT / "godot" / "data" / "furniture"


def build_furniture_materials() -> Dict[str, PBRMatSpec]:
    return {
        "rosewood": PBRMatSpec("rosewood", "wood.oak.coopered", tint=(0.36, 0.16, 0.12), keep=0.58, rough_bias=-0.08, metallic=0.0, tile_m=0.55),
        "walnut": PBRMatSpec("walnut", "wood.oak.coopered", tint=(0.30, 0.20, 0.13), keep=0.62, rough_bias=-0.04, metallic=0.0, tile_m=0.55),
        "coopered_oak": PBRMatSpec("coopered_oak", "wood.oak.coopered", tint=(0.56, 0.42, 0.27), keep=0.74, rough_bias=0.0, metallic=0.0, tile_m=0.50),
        "lacquer_red": PBRMatSpec("lacquer_red", "wood.oak.coopered", tint=(0.55, 0.11, 0.09), keep=0.35, rough_bias=-0.22, metallic=0.0, tile_m=0.60),
        "celadon": PBRMatSpec("celadon", "ceramic.celadon.glazed", tint=(0.74, 0.84, 0.78), keep=0.80, rough_bias=-0.04, metallic=0.0, tile_m=0.32),
        "clock_bronze": PBRMatSpec("clock_bronze", "metal.bronze.clockwork", tint=(0.84, 0.68, 0.38), keep=0.78, rough_bias=-0.02, metallic=0.94, tile_m=0.32),
        "damascus": PBRMatSpec("damascus", "metal.damascus.forged", tint=(0.76, 0.78, 0.82), keep=0.82, rough_bias=0.0, metallic=0.95, tile_m=0.28),
        "brocade_saffron": PBRMatSpec("brocade_saffron", "cloth.brocade.damask", tint=(0.80, 0.52, 0.16), keep=0.64, rough_bias=0.04, metallic=0.0, tile_m=0.35, wrap_repeat=True),
        "brocade_indigo": PBRMatSpec("brocade_indigo", "cloth.brocade.damask", tint=(0.18, 0.28, 0.50), keep=0.64, rough_bias=0.04, metallic=0.0, tile_m=0.35, wrap_repeat=True),
        "kimr_bone": PBRMatSpec("kimr_bone", "bone.horn", tint=(0.83, 0.77, 0.65), keep=0.68, rough_bias=0.05, metallic=0.0, tile_m=0.38),
        "kimr_carapace": PBRMatSpec("kimr_carapace", "leather.chitin.carapace", tint=(0.54, 0.45, 0.34), keep=0.68, rough_bias=0.08, metallic=0.0, tile_m=0.34),
        "kimr_hide": PBRMatSpec("kimr_hide", "leather.buckskin", tint=(0.42, 0.28, 0.18), keep=0.66, rough_bias=0.08, metallic=0.0, tile_m=0.40),
        "obsidian": PBRMatSpec("obsidian", "stone.obsidian", tint=(0.12, 0.13, 0.15), keep=0.55, rough_bias=-0.22, metallic=0.0, tile_m=0.30),
    }


def _patch_kimr_zero_metal(glb_path: Path) -> None:
    raw = glb_path.read_bytes()
    jlen = struct.unpack_from("<I", raw, 12)[0]
    gltf = json.loads(raw[20 : 20 + jlen].decode("utf-8"))
    for gmat in gltf.get("materials", []):
        gmat.setdefault("pbrMetallicRoughness", {})["metallicFactor"] = 0.0
    jb = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
    if len(jb) % 4:
        jb += b" " * (4 - (len(jb) % 4))
    tail = raw[20 + jlen :]
    tot = 12 + 8 + len(jb) + len(tail)
    glb_path.write_bytes(raw[:8] + struct.pack("<I", tot) + struct.pack("<I", len(jb)) + b"JSON" + jb + tail)


def build_xanadu_apothecary_cabinet(mats: Dict[str, PBRMatSpec]) -> Tuple[str, SceneNodeSpec]:
    sid = "xanadu_rosewood_apothecary_cabinet"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    # 4 turned rosewood feet with bronze ferrules (y = 0.00 .. 0.12)
    for sx in (-0.41, 0.41):
        for sz in (-0.21, 0.21):
            st.add_lathe("clock_bronze", [(0.0, 0.0), (0.042, 0.0), (0.036, 0.03), (0.0, 0.03)], n_seg=14, offset=(sx, 0.0, sz))
            st.add_lathe("rosewood", [(0.0, 0.03), (0.036, 0.03), (0.028, 0.07), (0.044, 0.12), (0.0, 0.12)], n_seg=14, offset=(sx, 0.0, sz))
    # Lower drawer chest housing (y = 0.12 .. 0.50, open +Z front bay via watertight CSG)
    st.add_hollow_box_csg("rosewood", (0.90, 0.38, 0.48), wall_t=0.028, open_face="+z", bevel=0.004, rabbet_lip=True, center=(0.0, 0.31, 0.0))
    st.add_box("rosewood", (0.84, 0.024, 0.44), (0.0, 0.31, 0.01))  # horizontal divider rail between top & bottom drawers
    # Upper apothecary cabinet carcass (y = 0.50 .. 1.46, open +Z front bay via watertight CSG)
    st.add_hollow_box_csg("rosewood", (0.88, 0.96, 0.46), wall_t=0.028, open_face="+z", bevel=0.004, rabbet_lip=True, center=(0.0, 0.98, -0.01))
    # Stepped cornice crown & interior display shelf
    st.add_box("lacquer_red", (0.94, 0.045, 0.52), (0.0, 1.482, -0.005))
    st.add_box("rosewood", (0.82, 0.024, 0.40), (0.0, 0.96, -0.02))
    # 6 Material Maker crackle-glazed celadon stoneware jars on the two interior shelves
    for sy in (0.53, 0.975):
        for kx in (-0.24, 0.0, 0.24):
            st.add_lathe(
                "celadon",
                [(0.0, 0.0), (0.048, 0.0), (0.072, 0.08), (0.064, 0.18), (0.040, 0.22), (0.044, 0.24), (0.0, 0.245)],
                n_seg=16,
                offset=(kx, sy, -0.04),
            )
            st.add_sphere("clock_bronze", 0.014, center=(kx, sy + 0.255, -0.04), n_seg=10, n_rings=6)
    # Fixed hinge barrels on carcass stiles at x = +-0.41, z = +0.22
    for sx in (-0.41, 0.41):
        for hy in (0.64, 1.30):
            st.add_cylinder("clock_bronze", 0.011, 0.011, 0.045, n_seg=10, center=(sx, hy, 0.22))

    # Articulated pierced-jali left & right doors (`Pivot_DoorL`, `Pivot_DoorR`)
    doors = []
    for nm, sx in (("Pivot_DoorL", -1.0), ("Pivot_DoorR", 1.0)):
        dm = MultiMatMeshBuilder(f"Mesh_{nm}", mats)
        # Leaf spans 0.405 m inward from hinge axis at local x = 0
        lx = -sx * 0.2025
        dm.add_pierced_jali_screen("rosewood", width=0.395, height=0.89, thickness=0.024, frame_border=0.038, hex_pitch=0.062, center=(lx, 0.0, 0.0))
        for hy in (-0.34, 0.34):
            dm.add_cylinder("clock_bronze", 0.012, 0.012, 0.038, n_seg=10, center=(0.0, hy, 0.0))
        # Inner brass lock plate & drop pull
        px = -sx * 0.365
        dm.add_cylinder("clock_bronze", 0.028, 0.028, 0.008, n_seg=14, axis="z", center=(px, 0.0, 0.014))
        dm.add_torus("clock_bronze", 0.018, 0.004, n_maj=12, n_min=5, axis="z", offset=(px, -0.02, 0.020))
        doors.append(SceneNodeSpec(name=nm, translation=(sx * 0.41, 0.98, 0.22), visual=dm))

    # Two hollow dovetailed CSG drawers (`Slide_Drawer_Top`, `Slide_Drawer_Bot`)
    drawers = []
    for nm, dy in (("Slide_Drawer_Top", 0.395), ("Slide_Drawer_Bot", 0.225)):
        dr = MultiMatMeshBuilder(f"Mesh_{nm}", mats)
        dr.add_hollow_box_csg("coopered_oak", (0.80, 0.135, 0.41), wall_t=0.018, open_face="+y", bevel=0.003, rabbet_lip=False, center=(0.0, 0.0, 0.0))
        dr.add_box("lacquer_red", (0.82, 0.145, 0.022), (0.0, 0.0, 0.212))
        for px in (-0.22, 0.22):
            dr.add_cylinder("clock_bronze", 0.020, 0.020, 0.008, n_seg=12, axis="z", center=(px, 0.0, 0.225))
            dr.add_torus("clock_bronze", 0.018, 0.0045, n_maj=12, n_min=5, axis="z", offset=(px, -0.014, 0.230))
        drawers.append(SceneNodeSpec(name=nm, translation=(0.0, dy, 0.01), visual=dr))

    return sid, SceneNodeSpec(name=sid, visual=st, children=doors + drawers)


def build_yuni_mashrabiya_daybed(mats: Dict[str, PBRMatSpec]) -> Tuple[str, SceneNodeSpec]:
    sid = "yuni_mashrabiya_daybed_divan"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    # 4 turned walnut corner posts & legs (y = 0.00 .. 0.88)
    for sx in (-0.92, 0.92):
        for sz in (-0.42, 0.42):
            st.add_lathe(
                "walnut",
                [(0.0, 0.0), (0.048, 0.0), (0.034, 0.10), (0.045, 0.24), (0.038, 0.84), (0.050, 0.88), (0.0, 0.88)],
                n_seg=14,
                offset=(sx, 0.0, sz),
            )
            st.add_sphere("clock_bronze", 0.034, center=(sx, 0.908, sz), n_seg=12, n_rings=8)
    # Under-seat hollow CSG drawer bay (y = 0.12 .. 0.34, open +Z front) + perimeter seat-cradle molding lip (y = 0.34 .. 0.362)
    st.add_hollow_box_csg("walnut", (1.80, 0.22, 0.82), wall_t=0.026, open_face="+z", bevel=0.004, rabbet_lip=True, center=(0.0, 0.23, 0.0))
    for sz_l in (-0.395, 0.395):
        st.add_box("walnut", (1.80, 0.024, 0.030), (0.0, 0.350, sz_l))
    for sx_l in (-0.885, 0.885):
        st.add_box("walnut", (0.030, 0.024, 0.76), (sx_l, 0.350, 0.0))
    # Pierced mashrabiya back gallery screen & two side arm screens
    st.add_pierced_jali_screen("walnut", width=1.78, height=0.48, thickness=0.028, frame_border=0.042, hex_pitch=0.086, center=(0.0, 0.60, -0.42))
    for sx in (-0.92, 0.92):
        st.add_pierced_jali_screen(
            "walnut", width=0.78, height=0.38, thickness=0.026, frame_border=0.036, hex_pitch=0.080,
            center=(sx, 0.55, 0.0), rot=rot_y(0.5 * math.pi),
        )
    # Outward-CCW PBD-inflated tufted brocade mattress + twin closed-end bolsters seated flush into the walnut deck molding (zero gap!)
    st.add_tufted_cushion(
        "brocade_saffron", width=1.74, depth=0.76, thickness=0.135,
        center=(0.0, 0.378, 0.005), tufts_x=4, tufts_z=2, include_bolsters=True,
    )
    # Center accent cushion resting directly on the mattress & back screen
    st.add_tufted_cushion(
        "brocade_indigo", width=0.52, depth=0.34, thickness=0.09,
        center=(0.0, 0.532, -0.22), tufts_x=2, tufts_z=1, include_bolsters=False, rot=rot_x(0.95),
    )

    # Articulated under-seat bedding drawer (`Slide_Drawer`)
    dr = MultiMatMeshBuilder("Mesh_Slide_Drawer", mats)
    dr.add_hollow_box_csg("coopered_oak", (1.70, 0.155, 0.74), wall_t=0.020, open_face="+y", bevel=0.003, rabbet_lip=False, center=(0.0, 0.0, 0.0))
    dr.add_box("walnut", (1.73, 0.168, 0.024), (0.0, 0.0, 0.378))
    for px in (-0.46, 0.46):
        dr.add_cylinder("clock_bronze", 0.024, 0.024, 0.010, n_seg=14, axis="z", center=(px, 0.0, 0.392))
        dr.add_torus("clock_bronze", 0.022, 0.005, n_maj=14, n_min=5, axis="z", offset=(px, -0.016, 0.398))

    return sid, SceneNodeSpec(name=sid, visual=st, children=[SceneNodeSpec(name="Slide_Drawer", translation=(0.0, 0.23, 0.02), visual=dr)])


def build_voth_strongbox_desk(mats: Dict[str, PBRMatSpec]) -> Tuple[str, SceneNodeSpec]:
    sid = "voth_arcology_brass_strongbox_desk"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    # 4 chamfered walnut legs with bronze sabots (y = 0.00 .. 0.74)
    for sx in (-0.54, 0.54):
        for sz in (-0.30, 0.30):
            st.add_box("clock_bronze", (0.068, 0.06, 0.068), (sx, 0.03, sz))
            st.add_box("walnut", (0.062, 0.68, 0.062), (sx, 0.40, sz))
    st.add_box("walnut", (1.06, 0.035, 0.04), (0.0, 0.18, -0.30))
    for sx in (-0.54, 0.54):
        st.add_box("walnut", (0.04, 0.035, 0.58), (sx, 0.18, 0.0))
    # Lower drawer apron bay (y = 0.60 .. 0.76, open +Z)
    st.add_hollow_box_csg("walnut", (1.14, 0.16, 0.66), wall_t=0.024, open_face="+z", bevel=0.004, rabbet_lip=True, center=(0.0, 0.68, 0.0))
    # Upper writing slope well + rear pigeonhole gallery (y = 0.76 .. 0.94, open +Y)
    st.add_hollow_box_csg("walnut", (1.12, 0.16, 0.64), wall_t=0.024, open_face="+y", bevel=0.004, rabbet_lip=True, center=(0.0, 0.84, 0.0))
    # Rear gallery shelf + 4 pigeonhole dividers + celadon inkpot & Damascus letter knife inside
    st.add_box("coopered_oak", (1.06, 0.018, 0.20), (0.0, 0.91, -0.19))
    for dx in (-0.36, -0.12, 0.12, 0.36):
        st.add_box("coopered_oak", (0.014, 0.13, 0.20), (dx, 0.845, -0.19))
    st.add_lathe("celadon", [(0.0, 0.0), (0.032, 0.0), (0.038, 0.04), (0.022, 0.06), (0.0, 0.062)], n_seg=12, offset=(0.26, 0.785, 0.08))
    st.add_box("damascus", (0.20, 0.005, 0.022), (-0.18, 0.788, 0.10), rot=rot_y(0.28))
    # Brass piano-hinge barrel along rear of writing well at y = 0.92, z = -0.08
    st.add_cylinder("clock_bronze", 0.010, 0.010, 1.04, n_seg=12, axis="x", center=(0.0, 0.92, -0.08))

    # Articulated hinged writing lid (`Pivot_Lid` at y = 0.92, z = -0.08)
    lid = MultiMatMeshBuilder("Mesh_Pivot_Lid", mats)
    lid.add_cylinder("clock_bronze", 0.011, 0.011, 0.96, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    lid.add_box("walnut", (1.08, 0.024, 0.40), (0.0, 0.0, 0.20))
    for sx in (-0.52, 0.52):
        lid.add_box("clock_bronze", (0.035, 0.028, 0.40), (sx, 0.0, 0.20))
    lid.add_cylinder("clock_bronze", 0.030, 0.030, 0.008, n_seg=14, axis="y", center=(0.0, 0.015, 0.36))

    # Articulated cash & tally drawer (`Slide_Drawer` at y = 0.68)
    dr = MultiMatMeshBuilder("Mesh_Slide_Drawer", mats)
    dr.add_hollow_box_csg("coopered_oak", (1.04, 0.105, 0.58), wall_t=0.018, open_face="+y", bevel=0.003, rabbet_lip=False, center=(0.0, 0.0, 0.0))
    dr.add_box("walnut", (1.07, 0.118, 0.022), (0.0, 0.0, 0.298))
    for px in (-0.30, 0.30):
        dr.add_cylinder("clock_bronze", 0.022, 0.022, 0.010, n_seg=14, axis="z", center=(px, 0.0, 0.312))
        dr.add_torus("clock_bronze", 0.019, 0.0045, n_maj=12, n_min=5, axis="z", offset=(px, -0.014, 0.318))

    return sid, SceneNodeSpec(
        name=sid,
        visual=st,
        children=[
            SceneNodeSpec(name="Pivot_Lid", translation=(0.0, 0.92, -0.08), visual=lid),
            SceneNodeSpec(name="Slide_Drawer", translation=(0.0, 0.68, 0.01), visual=dr),
        ],
    )


def build_kimr_reliquary_chest(mats: Dict[str, PBRMatSpec]) -> Tuple[str, SceneNodeSpec]:
    sid = "kimr_bone_carapace_reliquary_chest"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    # Carved mammoth-bone sled runners (y = 0.00 .. 0.08, strict 0.00 metalness)
    for sx in (-0.42, 0.42):
        st.add_box("kimr_bone", (0.09, 0.08, 0.58), (sx, 0.04, 0.0))
    # Watertight CSG carapace & bone reliquary chest body (y = 0.08 .. 0.48, open +Y)
    st.add_hollow_box_csg("kimr_carapace", (0.98, 0.40, 0.54), wall_t=0.034, open_face="+y", bevel=0.006, rabbet_lip=True, center=(0.0, 0.28, 0.0))
    # Rawhide exterior wrap-around straps (front, rear, underside only — never slicing the hollow chest interior!)
    for sx in (-0.46, 0.0, 0.46):
        st.add_box("kimr_hide", (0.055, 0.40, 0.012), (sx, 0.28, 0.274))
        st.add_box("kimr_hide", (0.055, 0.40, 0.012), (sx, 0.28, -0.274))
        st.add_box("kimr_hide", (0.055, 0.012, 0.56), (sx, 0.078, 0.0))
    # Interior obsidian blades & carved mammoth-ivory tallies
    for k in range(4):
        st.add_box("kimr_bone", (0.16, 0.018, 0.045), (-0.26 + k * 0.16, 0.13, -0.06), rot=rot_y(0.15 * k))
    st.add_box("obsidian", (0.22, 0.014, 0.055), (0.14, 0.13, 0.10), rot=rot_y(-0.25))
    # Rear bone hinge knuckles at y = 0.48, z = -0.26
    for hx in (-0.30, 0.30):
        st.add_cylinder("kimr_bone", 0.022, 0.022, 0.08, n_seg=12, axis="x", center=(hx, 0.48, -0.26))
        st.add_cylinder("kimr_hide", 0.025, 0.025, 0.03, n_seg=12, axis="x", center=(hx, 0.48, -0.26))

    # Articulated domed carapace lid (`Pivot_Lid` at y = 0.48, z = -0.26)
    lid = MultiMatMeshBuilder("Mesh_Pivot_Lid", mats)
    for hx in (-0.30, 0.30):
        lid.add_cylinder("kimr_bone", 0.020, 0.020, 0.07, n_seg=12, axis="x", center=(hx, 0.0, 0.0))
    lid.add_box("kimr_carapace", (1.00, 0.055, 0.55), (0.0, 0.028, 0.26))
    lid.add_box("kimr_bone", (0.92, 0.040, 0.44), (0.0, 0.068, 0.26))
    for sx in (-0.46, 0.0, 0.46):
        lid.add_box("kimr_hide", (0.058, 0.088, 0.565), (sx, 0.046, 0.26))
    # Front carved mammoth-tusk toggle clasp
    lid.add_cylinder("kimr_bone", 0.016, 0.010, 0.11, n_seg=10, axis="x", center=(0.0, -0.01, 0.545))

    return sid, SceneNodeSpec(
        name=sid,
        visual=st,
        children=[SceneNodeSpec(name="Pivot_Lid", translation=(0.0, 0.48, -0.26), visual=lid)],
    )


def build_republican_oak_dresser(mats: Dict[str, PBRMatSpec]) -> Tuple[str, SceneNodeSpec]:
    sid = "republican_oak_dresser_bureau"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    # 4 turned walnut bun feet (y = 0.00 .. 0.10)
    for sx in (-0.42, 0.42):
        for sz in (-0.21, 0.21):
            st.add_lathe("walnut", [(0.0, 0.0), (0.036, 0.0), (0.048, 0.045), (0.032, 0.085), (0.040, 0.10), (0.0, 0.10)], n_seg=14, offset=(sx, 0.0, sz))
    # Main watertight CSG dresser carcass (y = 0.10 .. 1.06, open +Z)
    st.add_hollow_box_csg("coopered_oak", (0.94, 0.96, 0.50), wall_t=0.028, open_face="+z", bevel=0.004, rabbet_lip=True, center=(0.0, 0.58, 0.0))
    # Horizontal runner dividers between the 4 drawers
    for ry in (0.34, 0.58, 0.82):
        st.add_box("walnut", (0.88, 0.022, 0.45), (0.0, ry, 0.01))
    # Overhanging beveled walnut top + rear gallery splash rail
    st.add_box("walnut", (1.00, 0.040, 0.55), (0.0, 1.08, 0.0))
    st.add_box("walnut", (0.96, 0.090, 0.024), (0.0, 1.145, -0.25))
    # 4 independent hollow CSG drawers (`Slide_Drawer_1` top .. `Slide_Drawer_4` bottom)
    drawers = []
    for idx, dy in enumerate((0.935, 0.695, 0.455, 0.220), start=1):
        dr = MultiMatMeshBuilder(f"Mesh_Slide_Drawer_{idx}", mats)
        dr.add_hollow_box_csg("coopered_oak", (0.84, 0.195, 0.43), wall_t=0.018, open_face="+y", bevel=0.003, rabbet_lip=False, center=(0.0, 0.0, 0.0))
        dr.add_box("walnut", (0.86, 0.210, 0.022), (0.0, 0.0, 0.224))
        # Folded linen/brocade inside top drawers so opening reveals real contents
        if idx in (1, 3):
            dr.add_box("brocade_indigo" if idx == 1 else "brocade_saffron", (0.36, 0.06, 0.28), (-0.16, -0.05, 0.0))
        for px in (-0.24, 0.24):
            dr.add_cylinder("clock_bronze", 0.022, 0.022, 0.008, n_seg=12, axis="z", center=(px, 0.0, 0.238))
            dr.add_torus("clock_bronze", 0.018, 0.0045, n_maj=12, n_min=5, axis="z", offset=(px, -0.014, 0.244))
        drawers.append(SceneNodeSpec(name=f"Slide_Drawer_{idx}", translation=(0.0, dy, 0.015), visual=dr))
    return sid, SceneNodeSpec(name=sid, visual=st, children=drawers)


def build_caravan_travel_trunk(mats: Dict[str, PBRMatSpec]) -> Tuple[str, SceneNodeSpec]:
    sid = "caravan_ironbound_travel_trunk"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    # Iron-shod timber sled skids (y = 0.00 .. 0.06)
    for sx in (-0.44, 0.44):
        st.add_box("damascus", (0.07, 0.02, 0.56), (sx, 0.01, 0.0))
        st.add_box("walnut", (0.08, 0.04, 0.54), (sx, 0.04, 0.0))
    # Lower hidden map/ledger drawer bay (y = 0.06 .. 0.24, open +Z)
    st.add_hollow_box_csg("walnut", (1.02, 0.18, 0.54), wall_t=0.024, open_face="+z", bevel=0.004, rabbet_lip=True, center=(0.0, 0.15, 0.0))
    # Upper main trunk hold (y = 0.24 .. 0.60, open +Y)
    st.add_hollow_box_csg("coopered_oak", (1.02, 0.36, 0.54), wall_t=0.028, open_face="+y", bevel=0.004, rabbet_lip=True, center=(0.0, 0.42, 0.0))
    # Exterior Damascus iron bands (front strips stop at y=0.24 above the base drawer; rear & underside stay strictly outside cavities!)
    for sx in (-0.42, 0.0, 0.42):
        st.add_box("damascus", (0.045, 0.36, 0.010), (sx, 0.42, 0.274))
        st.add_box("damascus", (0.045, 0.54, 0.010), (sx, 0.33, -0.274))
        st.add_box("damascus", (0.045, 0.010, 0.556), (sx, 0.056, 0.0))
    st.add_box("clock_bronze", (0.11, 0.11, 0.014), (0.0, 0.50, 0.278))
    # Interior goods visible when lid opens: folded trade silks & celadon tea flask
    st.add_box("brocade_saffron", (0.42, 0.10, 0.34), (-0.20, 0.32, 0.0))
    st.add_lathe("celadon", [(0.0, 0.0), (0.048, 0.0), (0.065, 0.09), (0.040, 0.18), (0.0, 0.19)], n_seg=14, offset=(0.24, 0.27, 0.0))
    # Rear Damascus hinge barrels at y = 0.60, z = -0.26
    for hx in (-0.34, 0.34):
        st.add_cylinder("damascus", 0.014, 0.014, 0.07, n_seg=10, axis="x", center=(hx, 0.60, -0.26))

    # Articulated domed lid (`Pivot_Lid` at y = 0.60, z = -0.26)
    lid = MultiMatMeshBuilder("Mesh_Pivot_Lid", mats)
    for hx in (-0.34, 0.34):
        lid.add_cylinder("damascus", 0.014, 0.014, 0.06, n_seg=10, axis="x", center=(hx, 0.0, 0.0))
    lid.add_box("coopered_oak", (1.04, 0.065, 0.55), (0.0, 0.032, 0.26))
    lid.add_box("walnut", (0.98, 0.055, 0.44), (0.0, 0.088, 0.26))
    for sx in (-0.42, 0.0, 0.42):
        lid.add_box("damascus", (0.048, 0.118, 0.562), (sx, 0.060, 0.26))
    lid.add_box("clock_bronze", (0.055, 0.07, 0.018), (0.0, -0.01, 0.542))

    # Articulated lower base drawer (`Slide_Drawer_Base` at y = 0.15)
    dr = MultiMatMeshBuilder("Mesh_Slide_Drawer_Base", mats)
    dr.add_hollow_box_csg("coopered_oak", (0.94, 0.125, 0.48), wall_t=0.018, open_face="+y", bevel=0.003, rabbet_lip=False, center=(0.0, 0.0, 0.0))
    dr.add_box("walnut", (0.96, 0.135, 0.022), (0.0, 0.0, 0.248))
    dr.add_cylinder("clock_bronze", 0.022, 0.022, 0.008, n_seg=12, axis="z", center=(0.0, 0.0, 0.262))
    dr.add_torus("clock_bronze", 0.019, 0.0045, n_maj=12, n_min=5, axis="z", offset=(0.0, -0.014, 0.268))

    return sid, SceneNodeSpec(
        name=sid,
        visual=st,
        children=[
            SceneNodeSpec(name="Pivot_Lid", translation=(0.0, 0.60, -0.26), visual=lid),
            SceneNodeSpec(name="Slide_Drawer_Base", translation=(0.0, 0.15, 0.01), visual=dr),
        ],
    )


def build_order_archivist_wardrobe(mats: Dict[str, PBRMatSpec]) -> Tuple[str, SceneNodeSpec]:
    sid = "order_archivist_wardrobe_armoire"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    # Stepped plinth base (y = 0.00 .. 0.10)
    st.add_box("walnut", (1.10, 0.10, 0.56), (0.0, 0.05, 0.0))
    # Lower scroll/ledger drawer bay (y = 0.10 .. 0.36, open +Z)
    st.add_hollow_box_csg("rosewood", (1.04, 0.26, 0.52), wall_t=0.026, open_face="+z", bevel=0.004, rabbet_lip=True, center=(0.0, 0.23, 0.0))
    # Upper tall armoire carcass (y = 0.36 .. 1.72, open +Z)
    st.add_hollow_box_csg("rosewood", (1.04, 1.36, 0.52), wall_t=0.028, open_face="+z", bevel=0.004, rabbet_lip=True, center=(0.0, 1.04, 0.0))
    # Stepped ogee crown cornice (y = 1.72 .. 1.84)
    st.add_box("walnut", (1.08, 0.055, 0.56), (0.0, 1.748, 0.0))
    st.add_box("lacquer_red", (1.14, 0.065, 0.60), (0.0, 1.808, 0.0))
    # Interior shelves + archival volumes & celadon ink jars
    for sy in (0.78, 1.24):
        st.add_box("coopered_oak", (0.98, 0.024, 0.46), (0.0, sy, -0.02))
        for bx in (-0.34, -0.22, -0.10, 0.02):
            st.add_box("brocade_indigo" if int(bx * 10) % 2 == 0 else "lacquer_red", (0.05, 0.24, 0.24), (bx, sy + 0.135, -0.04))
        st.add_lathe("celadon", [(0.0, 0.0), (0.045, 0.0), (0.062, 0.09), (0.036, 0.18), (0.0, 0.19)], n_seg=14, offset=(0.28, sy + 0.015, -0.04))
    for sx in (-0.49, 0.49):
        for hy in (0.56, 1.52):
            st.add_cylinder("clock_bronze", 0.012, 0.012, 0.05, n_seg=10, center=(sx, hy, 0.26))

    # Articulated twin pierced doors (`Pivot_DoorL`, `Pivot_DoorR`)
    doors = []
    for nm, sx in (("Pivot_DoorL", -1.0), ("Pivot_DoorR", 1.0)):
        dm = MultiMatMeshBuilder(f"Mesh_{nm}", mats)
        lx = -sx * 0.242
        dm.add_pierced_jali_screen("rosewood", width=0.475, height=1.29, thickness=0.024, frame_border=0.042, hex_pitch=0.072, center=(lx, 0.0, 0.0))
        for hy in (-0.48, 0.48):
            dm.add_cylinder("clock_bronze", 0.012, 0.012, 0.04, n_seg=10, center=(0.0, hy, 0.0))
        px = -sx * 0.435
        dm.add_cylinder("clock_bronze", 0.026, 0.026, 0.008, n_seg=12, axis="z", center=(px, 0.0, 0.014))
        dm.add_torus("clock_bronze", 0.018, 0.0045, n_maj=12, n_min=5, axis="z", offset=(px, -0.016, 0.020))
        doors.append(SceneNodeSpec(name=nm, translation=(sx * 0.49, 1.04, 0.26), visual=dm))

    # Lower full-width ledger drawer (`Slide_Drawer_Base`)
    dr = MultiMatMeshBuilder("Mesh_Slide_Drawer_Base", mats)
    dr.add_hollow_box_csg("coopered_oak", (0.96, 0.19, 0.46), wall_t=0.018, open_face="+y", bevel=0.003, rabbet_lip=False, center=(0.0, 0.0, 0.0))
    dr.add_box("walnut", (0.98, 0.205, 0.022), (0.0, 0.0, 0.238))
    for px in (-0.28, 0.28):
        dr.add_cylinder("clock_bronze", 0.022, 0.022, 0.008, n_seg=12, axis="z", center=(px, 0.0, 0.252))
        dr.add_torus("clock_bronze", 0.018, 0.0045, n_maj=12, n_min=5, axis="z", offset=(px, -0.014, 0.258))

    return sid, SceneNodeSpec(
        name=sid,
        visual=st,
        children=doors + [SceneNodeSpec(name="Slide_Drawer_Base", translation=(0.0, 0.23, 0.01), visual=dr)],
    )


def build_highland_larder_hutch(mats: Dict[str, PBRMatSpec]) -> Tuple[str, SceneNodeSpec]:
    sid = "highland_larder_hutch_cupboard"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    # 4 turned oak legs (y = 0.00 .. 0.18)
    for sx in (-0.42, 0.42):
        for sz in (-0.21, 0.21):
            st.add_lathe("walnut", [(0.0, 0.0), (0.036, 0.0), (0.028, 0.07), (0.044, 0.14), (0.038, 0.18), (0.0, 0.18)], n_seg=14, offset=(sx, 0.0, sz))
    # Lower spice/cutlery drawer housing (y = 0.18 .. 0.44, open +Z)
    st.add_hollow_box_csg("coopered_oak", (0.94, 0.26, 0.48), wall_t=0.026, open_face="+z", bevel=0.004, rabbet_lip=True, center=(0.0, 0.31, 0.0))
    # Upper ventilated larder cupboard (y = 0.44 .. 1.48, open +Z)
    st.add_hollow_box_csg("coopered_oak", (0.94, 1.04, 0.48), wall_t=0.026, open_face="+z", bevel=0.004, rabbet_lip=True, center=(0.0, 0.96, 0.0))
    st.add_box("walnut", (1.00, 0.050, 0.52), (0.0, 1.505, 0.0))
    # Interior shelf + stoneware crocks
    st.add_box("walnut", (0.88, 0.024, 0.42), (0.0, 0.94, -0.02))
    for sy in (0.47, 0.955):
        for kx in (-0.24, 0.0, 0.24):
            st.add_lathe("celadon", [(0.0, 0.0), (0.055, 0.0), (0.078, 0.10), (0.062, 0.20), (0.068, 0.23), (0.0, 0.235)], n_seg=14, offset=(kx, sy, -0.03))
    for sx in (-0.44, 0.44):
        for hy in (0.62, 1.30):
            st.add_cylinder("damascus", 0.011, 0.011, 0.045, n_seg=10, center=(sx, hy, 0.24))

    doors = []
    for nm, sx in (("Pivot_DoorL", -1.0), ("Pivot_DoorR", 1.0)):
        dm = MultiMatMeshBuilder(f"Mesh_{nm}", mats)
        lx = -sx * 0.218
        if sx > 0:
            # Right door: pierced ventilation screen
            dm.add_pierced_jali_screen("coopered_oak", width=0.428, height=0.97, thickness=0.022, frame_border=0.040, hex_pitch=0.064, center=(lx, 0.0, 0.0))
        else:
            # Left door: raised panel oak door
            dm.add_box("coopered_oak", (0.428, 0.97, 0.022), (lx, 0.0, 0.0))
            dm.add_box("walnut", (0.32, 0.80, 0.012), (lx, 0.0, 0.012))
        px = -sx * 0.385
        dm.add_cylinder("damascus", 0.020, 0.020, 0.008, n_seg=12, axis="z", center=(px, 0.0, 0.016))
        dm.add_torus("damascus", 0.016, 0.004, n_maj=12, n_min=5, axis="z", offset=(px, -0.014, 0.022))
        doors.append(SceneNodeSpec(name=nm, translation=(sx * 0.44, 0.96, 0.24), visual=dm))

    dr = MultiMatMeshBuilder("Mesh_Slide_Drawer_Mid", mats)
    dr.add_hollow_box_csg("coopered_oak", (0.86, 0.19, 0.42), wall_t=0.018, open_face="+y", bevel=0.003, rabbet_lip=False, center=(0.0, 0.0, 0.0))
    dr.add_box("walnut", (0.88, 0.205, 0.022), (0.0, 0.0, 0.218))
    for px in (-0.22, 0.22):
        dr.add_cylinder("damascus", 0.020, 0.020, 0.008, n_seg=12, axis="z", center=(px, 0.0, 0.232))
        dr.add_torus("damascus", 0.016, 0.004, n_maj=12, n_min=5, axis="z", offset=(px, -0.014, 0.238))

    return sid, SceneNodeSpec(
        name=sid,
        visual=st,
        children=doors + [SceneNodeSpec(name="Slide_Drawer_Mid", translation=(0.0, 0.31, 0.01), visual=dr)],
    )


def build_dasri_cedar_spice_chest(mats: Dict[str, PBRMatSpec]) -> Tuple[str, SceneNodeSpec]:
    sid = "dasri_cedar_spice_chest"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    # 4 turned bronze-shod feet (y = 0.00 .. 0.10)
    for sx in (-0.38, 0.38):
        for sz in (-0.21, 0.21):
            st.add_lathe("clock_bronze", [(0.0, 0.0), (0.038, 0.0), (0.032, 0.03), (0.0, 0.03)], n_seg=12, offset=(sx, 0.0, sz))
            st.add_lathe("walnut", [(0.0, 0.03), (0.032, 0.03), (0.044, 0.07), (0.036, 0.10), (0.0, 0.10)], n_seg=12, offset=(sx, 0.0, sz))
    # Lower twin spice-drawer bays (y = 0.10 .. 0.34, open +Z)
    st.add_hollow_box_csg("walnut", (0.86, 0.24, 0.48), wall_t=0.024, open_face="+z", bevel=0.004, rabbet_lip=True, center=(0.0, 0.22, 0.0))
    st.add_box("walnut", (0.024, 0.20, 0.44), (0.0, 0.22, 0.01))  # center mullion separating left & right drawers
    # Upper lidded incense & saffron coffer well (y = 0.34 .. 0.62, open +Y)
    st.add_hollow_box_csg("rosewood", (0.86, 0.28, 0.48), wall_t=0.026, open_face="+y", bevel=0.004, rabbet_lip=True, center=(0.0, 0.48, 0.0))
    # Brass corner brackets & interior spice vials
    for sx in (-0.42, 0.42):
        st.add_box("clock_bronze", (0.030, 0.50, 0.030), (sx, 0.36, 0.23))
    for kx in (-0.22, -0.07, 0.08, 0.23):
        st.add_lathe("celadon", [(0.0, 0.0), (0.036, 0.0), (0.048, 0.07), (0.028, 0.14), (0.0, 0.15)], n_seg=12, offset=(kx, 0.37, 0.0))
    for hx in (-0.28, 0.28):
        st.add_cylinder("clock_bronze", 0.012, 0.012, 0.06, n_seg=10, axis="x", center=(hx, 0.62, -0.23))

    # Articulated hinged top coffer lid (`Pivot_Lid`)
    lid = MultiMatMeshBuilder("Mesh_Pivot_Lid", mats)
    for hx in (-0.28, 0.28):
        lid.add_cylinder("clock_bronze", 0.012, 0.012, 0.055, n_seg=10, axis="x", center=(hx, 0.0, 0.0))
    lid.add_box("rosewood", (0.88, 0.045, 0.49), (0.0, 0.022, 0.23))
    lid.add_box("lacquer_red", (0.76, 0.025, 0.38), (0.0, 0.056, 0.23))
    lid.add_box("clock_bronze", (0.09, 0.05, 0.014), (0.0, -0.005, 0.48))

    # Twin side-by-side spice drawers (`Slide_Drawer_Left`, `Slide_Drawer_Right`)
    drawers = []
    for nm, sx in (("Slide_Drawer_Left", -0.205), ("Slide_Drawer_Right", 0.205)):
        dr = MultiMatMeshBuilder(f"Mesh_{nm}", mats)
        dr.add_hollow_box_csg("coopered_oak", (0.37, 0.175, 0.42), wall_t=0.016, open_face="+y", bevel=0.003, rabbet_lip=False, center=(0.0, 0.0, 0.0))
        dr.add_box("lacquer_red", (0.39, 0.188, 0.020), (0.0, 0.0, 0.218))
        dr.add_cylinder("clock_bronze", 0.020, 0.020, 0.008, n_seg=12, axis="z", center=(0.0, 0.0, 0.230))
        dr.add_torus("clock_bronze", 0.016, 0.004, n_maj=12, n_min=5, axis="z", offset=(0.0, -0.014, 0.236))
        drawers.append(SceneNodeSpec(name=nm, translation=(sx, 0.22, 0.01), visual=dr))

    return sid, SceneNodeSpec(
        name=sid,
        visual=st,
        children=[SceneNodeSpec(name="Pivot_Lid", translation=(0.0, 0.62, -0.23), visual=lid)] + drawers,
    )


def build_iziz_imperial_locker(mats: Dict[str, PBRMatSpec]) -> Tuple[str, SceneNodeSpec]:
    sid = "iziz_imperial_locker_footlocker"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    # Stepped steel plinth (y = 0.00 .. 0.08)
    st.add_box("damascus", (0.96, 0.08, 0.54), (0.0, 0.04, 0.0))
    # Main watertight steel barracks locker carcass (y = 0.08 .. 1.76, open +Z)
    st.add_hollow_box_csg("damascus", (0.92, 1.68, 0.50), wall_t=0.024, open_face="+z", bevel=0.004, rabbet_lip=True, center=(0.0, 0.92, 0.0))
    st.add_box("clock_bronze", (0.96, 0.045, 0.54), (0.0, 1.782, 0.0))
    # Center vertical bulkhead + shelves + brass ration tins inside
    st.add_box("damascus", (0.022, 1.62, 0.46), (0.0, 0.92, -0.01))
    for sy in (0.58, 1.18):
        st.add_box("coopered_oak", (0.86, 0.022, 0.44), (0.0, sy, -0.01))
        for kx in (-0.28, -0.14, 0.16, 0.30):
            st.add_cylinder("clock_bronze", 0.048, 0.048, 0.11, n_seg=12, center=(kx, sy + 0.068, -0.02))
    for sx in (-0.435, 0.435):
        for hy in (0.36, 1.48):
            st.add_cylinder("clock_bronze", 0.012, 0.012, 0.05, n_seg=10, center=(sx, hy, 0.25))

    # Twin louvered locker doors (`Pivot_DoorL`, `Pivot_DoorR`)
    doors = []
    for nm, sx in (("Pivot_DoorL", -1.0), ("Pivot_DoorR", 1.0)):
        dm = MultiMatMeshBuilder(f"Mesh_{nm}", mats)
        lx = -sx * 0.212
        dm.add_box("damascus", (0.420, 1.60, 0.020), (lx, 0.0, 0.0))
        dm.add_box("lacquer_red", (0.34, 0.055, 0.010), (lx, 0.62, 0.012))  # Iziz vermilion squad stripe
        for lv in range(4):
            dm.add_box("obsidian", (0.28, 0.020, 0.010), (lx, 0.48 - lv * 0.06, 0.012))  # ventilation louvers
        px = -sx * 0.370
        dm.add_cylinder("clock_bronze", 0.022, 0.022, 0.008, n_seg=12, axis="z", center=(px, 0.0, 0.015))
        dm.add_torus("clock_bronze", 0.018, 0.0045, n_maj=12, n_min=5, axis="z", offset=(px, -0.016, 0.022))
        doors.append(SceneNodeSpec(name=nm, translation=(sx * 0.435, 0.92, 0.25), visual=dm))

    return sid, SceneNodeSpec(name=sid, visual=st, children=doors)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    mats = build_furniture_materials()
    builders = [
        build_xanadu_apothecary_cabinet,
        build_yuni_mashrabiya_daybed,
        build_voth_strongbox_desk,
        build_kimr_reliquary_chest,
        build_republican_oak_dresser,
        build_caravan_travel_trunk,
        build_order_archivist_wardrobe,
        build_highland_larder_hutch,
        build_dasri_cedar_spice_chest,
        build_iziz_imperial_locker,
    ]
    print(f"=== Building Wave C+ Articulated 1K PBR Multi-Compartment Furniture Suite ({len(builders)} GLBs) ===")
    for fn in builders:
        sid, root = fn(mats)
        out_p = OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(out_p, sid, [root], mats, "build_wave_c_articulated_furniture.py")
        if sid.startswith("kimr_"):
            _patch_kimr_zero_metal(out_p)
            nbytes = out_p.stat().st_size
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]:.5f} != 0.0"
        assert 400 <= tris <= 18000, f"{sid}: tris={tris} outside [400, 18000]"
        assert_glb_100pct_pbr(out_p)
        n_art = sum(1 for c in root.children if c.name.startswith(("Pivot_", "Slide_")))
        print(
            f"  [OK] {out_p.relative_to(REPO_ROOT).as_posix():<56} | {tris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | articulated_nodes={n_art} | {nbytes/1024.0:6.1f} KB"
        )


if __name__ == "__main__":
    main()
