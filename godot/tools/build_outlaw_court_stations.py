#!/usr/bin/env python3
"""
godot/tools/build_outlaw_court_stations.py
W6 part 1 of core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md (section 3.3 item 1): one animated boss court hero station
per bandit / pirate band, 1K PBR, driven by `godot/krator/hero_station_rig.gd` through its `Pivot_*` nodes.

  godot/data/stations/outlaw_courts/<sid>.glb, 14 stations:
    BF-04 Red-Chalk Reivers   bdt_rv_arrears_wall_court_rig        the arrears wall being chalked
    BF-05 Salt-Thirsters      bdt_sth_sluice_wheel_court_rig       Dry-Tongue's sluice wheel and headgate
    BF-06 Glass-Eaters        bdt_ge_cullet_quern_court_rig        the swearing-in quern that grinds retort cullet
    BF-07 Tin-Skulls          bdt_ts_dead_cell_court_rig           Zero-Nine's dead-cell rank carousel and weigh beam
    BF-08 Fellgang (Wildcat)  bdt_fg_boast_court_rig               Black Annis's boast bell before the Deeds wall
    BF-11 Black Ninth         bdt_xb_backward_wheel_court_rig      the black wheel turned widdershins
    BF-12 Dust-Devils         bdt_ddv_hand_rock_council_rig        Old Woman Crow's council at the painted hand rock
    BF-13 Goldclaws           bdt_lf_tally_bone_weigh_court_rig    the Tally-Bone scratching a train's weight
    BF-14 Ifrilen             bdt_ifr_clutch_hatchery_court_rig    the clutch hatchery
    BF-16 Fourth Dynasty      bdt_fdy_court_of_torque_rig          the chancery seal press of the Court of Torque
    BF-17 the Halved          bdt_khv_shade_drum_court_rig         Ashkara's shade drum and nitre vat
    PF-02 Tei Lete            bdt_kr_chart_house_court_rig         Manu'a's chart house and lantaka swivel
    PF-07 Lake Reavers        bdt_lr_oar_tenth_court_rig           the oar-tenth steelyard and net reel
    PF-08 Bargewreckers       bdt_bw_thing_ring_court_rig          the Thing ring: oar and net, ballast and windlass

Every station: a `Base` with complete load paths, 2-3 `Pivot_*` nodes that each engage the base (journal, trunnion,
fork, sheave), Op_0 / Anchor_Operator_0 / Anchor_Player and a convex collider child, min_y == 0, no English (band marks
are painted shapes and tallies, no script). Each passes `audit_station_16_phases_connected` (asserted here).
    python godot/tools/build_outlaw_court_stations.py
"""
from __future__ import annotations

import math
import os
import sys
from pathlib import Path
from typing import Callable, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageDraw

TOOLS_DIR = Path(__file__).resolve().parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from _trailside_pbr import (
    TAU,
    MultiMatMeshBuilder,
    PBRMatSpec,
    REPO_ROOT,
    SceneNodeSpec,
    assert_glb_100pct_pbr,
    build_convex_box_collider,
    export_pbr_setpieces_glb,
    rot_x,
    rot_y,
    rot_z,
)
from _station_joint_audit import audit_station_16_phases_connected

OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "outlaw_courts"
Vec3 = Tuple[float, float, float]


# ----------------------------------------------------------------------------------------------------------------------
# Painted band marks (shapes and tallies only: no letters)
# ----------------------------------------------------------------------------------------------------------------------
class _Paint:
    """Draw in unit coordinates (0..1, y down) into a colour layer, a coverage mask and a height layer."""

    def __init__(self, S: int) -> None:
        self.S = S
        self.col = Image.new("RGB", (S, S), (0, 0, 0))
        self.msk = Image.new("L", (S, S), 0)
        self.hm = Image.new("L", (S, S), 128)
        self.dc, self.dm, self.dh = ImageDraw.Draw(self.col), ImageDraw.Draw(self.msk), ImageDraw.Draw(self.hm)

    def _pts(self, pts: Sequence[Tuple[float, float]]) -> List[Tuple[float, float]]:
        return [(x * self.S, y * self.S) for x, y in pts]

    def rect(self, x0: float, y0: float, x1: float, y1: float, col, a: int = 225, hgt: int = 150) -> None:
        box = [x0 * self.S, y0 * self.S, x1 * self.S, y1 * self.S]
        self.dc.rectangle(box, fill=col)
        self.dm.rectangle(box, fill=a)
        self.dh.rectangle(box, fill=hgt)

    def ellipse(self, cx: float, cy: float, rx: float, ry: float, col, a: int = 225, hgt: int = 150) -> None:
        box = [(cx - rx) * self.S, (cy - ry) * self.S, (cx + rx) * self.S, (cy + ry) * self.S]
        self.dc.ellipse(box, fill=col)
        self.dm.ellipse(box, fill=a)
        self.dh.ellipse(box, fill=hgt)

    def ring(self, cx: float, cy: float, r: float, w: float, col, a: int = 225, hgt: int = 160) -> None:
        box = [(cx - r) * self.S, (cy - r) * self.S, (cx + r) * self.S, (cy + r) * self.S]
        wd = max(1, int(w * self.S))
        self.dc.ellipse(box, outline=col, width=wd)
        self.dm.ellipse(box, outline=a, width=wd)
        self.dh.ellipse(box, outline=hgt, width=wd)

    def poly(self, pts: Sequence[Tuple[float, float]], col, a: int = 225, hgt: int = 150) -> None:
        p = self._pts(pts)
        self.dc.polygon(p, fill=col)
        self.dm.polygon(p, fill=a)
        self.dh.polygon(p, fill=hgt)

    def line(self, pts: Sequence[Tuple[float, float]], col, w: float, a: int = 225, hgt: int = 110) -> None:
        p = self._pts(pts)
        wd = max(1, int(w * self.S))
        self.dc.line(p, fill=col, width=wd, joint="curve")
        self.dm.line(p, fill=a, width=wd, joint="curve")
        self.dh.line(p, fill=hgt, width=wd, joint="curve")


def _mk_painter(draw: Callable[[_Paint], None], bg: Optional[Tuple[int, int, int]] = None, bg_mix: float = 0.0):
    def painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        S = alb.shape[0]
        lum = alb.mean(axis=-1, keepdims=True)
        grain = np.clip(lum / max(float(lum.mean()), 0.05), 0.72, 1.25)
        if bg is not None:
            alb[:] = alb * (1.0 - bg_mix) + (np.asarray(bg, np.float32) / 255.0) * grain * bg_mix
        P = _Paint(S)
        draw(P)
        m = np.asarray(P.msk, np.float32)[..., None] / 255.0
        c = np.asarray(P.col, np.float32) / 255.0 * grain
        alb[:] = np.clip(alb * (1.0 - m) + c * m, 0.0, 1.0)
        h[:] += (np.asarray(P.hm, np.float32) / 255.0 - 0.5) * 0.55
    return painter


RADDLE = (172, 50, 38)
SOOT = (34, 30, 28)
LIME = (226, 220, 204)
OCHRE_RED = (158, 52, 32)


def _draw_rv_arrears(P: _Paint) -> None:
    # rows of ten red-chalk tallies, each ten struck through: the employer's arrears, growing at the last row
    rows = [10, 10, 10, 10, 10, 10, 7]
    for r_i, n in enumerate(rows):
        y0 = 0.08 + r_i * 0.12
        for grp in range(2 if r_i < len(rows) - 1 else 1):
            gx = 0.06 + grp * 0.47
            cnt = n if r_i < len(rows) - 1 else n
            for k in range(cnt):
                x = gx + k * 0.036
                P.line([(x, y0), (x + 0.006, y0 + 0.085)], RADDLE, 0.010, a=215)
            if cnt == 10:
                P.line([(gx - 0.012, y0 + 0.07), (gx + 0.35, y0 + 0.015)], RADDLE, 0.008, a=200)
    for hx in (0.80, 0.90):
        P.ellipse(hx, 0.88, 0.034, 0.040, RADDLE, a=200)
        for f in range(4):
            P.line([(hx - 0.024 + f * 0.016, 0.85), (hx - 0.030 + f * 0.018, 0.78)], RADDLE, 0.011, a=200)
        P.line([(hx + 0.030, 0.88), (hx + 0.062, 0.84)], RADDLE, 0.011, a=200)


def _draw_sth_waterskin(P: _Paint) -> None:
    ochre = (182, 132, 70)
    P.ellipse(0.50, 0.58, 0.27, 0.30, ochre, a=215)
    P.poly([(0.42, 0.32), (0.58, 0.32), (0.55, 0.16), (0.45, 0.16)], ochre, a=215)
    P.rect(0.40, 0.12, 0.60, 0.17, SOOT, a=215)
    P.line([(0.50, 0.30), (0.46, 0.42), (0.55, 0.52), (0.44, 0.63), (0.53, 0.74), (0.47, 0.86)], SOOT, 0.020, a=230, hgt=70)
    for k in range(5):
        P.ellipse(0.47 + 0.03 * (k % 2), 0.90 + 0.02 * k, 0.012, 0.016, SOOT, a=170)


def _draw_ge_cracked_retort(P: _Paint) -> None:
    sulfur = (214, 196, 104)
    P.ring(0.40, 0.60, 0.24, 0.045, sulfur)
    P.poly([(0.55, 0.42), (0.86, 0.18), (0.90, 0.24), (0.61, 0.48)], sulfur)
    P.line([(0.30, 0.38), (0.38, 0.52), (0.31, 0.62), (0.42, 0.74), (0.36, 0.86)], LIME, 0.022, a=230, hgt=70)
    P.rect(0.12, 0.88, 0.70, 0.92, sulfur, a=190)


def _draw_ts_rank_plate(P: _Paint) -> None:
    pale = (214, 212, 204)
    # a stencilled tin skull and the four-and-one serial blocks (blocks, not figures)
    P.ellipse(0.22, 0.34, 0.14, 0.15, pale)
    P.rect(0.15, 0.40, 0.29, 0.52, pale)
    for ex in (0.17, 0.27):
        P.ellipse(ex, 0.33, 0.035, 0.04, (150, 36, 28), a=255)
    for k in range(5):
        P.rect(0.45 + k * 0.10, 0.22, 0.52 + k * 0.10 + (0.03 if k == 4 else 0.0), 0.44, pale)
    # rows of cell rings: one per rank held
    for r in range(2):
        for k in range(7):
            P.ring(0.12 + k * 0.125, 0.66 + r * 0.17, 0.045, 0.014, pale)


def _draw_fg_deeds(P: _Paint) -> None:
    white = (228, 226, 214)
    for r in range(4):
        for k in range(8):
            x, y = 0.06 + k * 0.105, 0.08 + r * 0.16
            if (r * 3 + k * 5) % 7 in (2, 5):
                P.line([(x, y), (x + 0.07, y + 0.08)], OCHRE_RED, 0.016, a=225)
                P.line([(x + 0.07, y), (x, y + 0.08)], OCHRE_RED, 0.016, a=225)
            else:
                P.rect(x, y, x + 0.07, y + 0.08, white, a=215)
            for t in range((r + k) % 4 + 1):
                P.line([(x + 0.012 + t * 0.016, y + 0.095), (x + 0.012 + t * 0.016, y + 0.125)], white, 0.006, a=190)
    # the Wildcat's feather, red ochre, notched with the year's tally
    P.poly([(0.30, 0.94), (0.86, 0.72), (0.88, 0.76), (0.34, 0.97)], OCHRE_RED, a=225)
    for k in range(6):
        x = 0.42 + k * 0.07
        P.line([(x, 0.90 - k * 0.028), (x + 0.015, 0.93 - k * 0.028)], (60, 30, 20), 0.008, a=200)


def _draw_xb_nine_strokes(P: _Paint) -> None:
    violet = (112, 52, 150)
    for k in range(9):
        x = 0.04 + k * (1.0 / 9.0)
        P.poly([(x, 0.12), (x + 0.035, 0.10), (x + 0.052, 0.88), (x + 0.012, 0.91)], violet, a=230)
    P.rect(0.0, 0.0, 1.0, 0.05, (150, 120, 60), a=200)
    P.rect(0.0, 0.95, 1.0, 1.0, (150, 120, 60), a=200)


def _draw_ddv_horns_hand(P: _Paint) -> None:
    red = (170, 44, 30)
    P.ellipse(0.50, 0.70, 0.13, 0.14, red, a=225)
    for f, (dx, top) in enumerate(((-0.11, 0.42), (-0.04, 0.36), (0.03, 0.37), (0.10, 0.43))):
        P.line([(0.50 + dx, 0.64), (0.50 + dx * 1.1, top)], red, 0.045, a=225)
    P.line([(0.62, 0.72), (0.74, 0.60)], red, 0.045, a=225)
    # the horns over the hand
    P.line([(0.50, 0.30), (0.36, 0.26), (0.24, 0.16), (0.20, 0.05)], red, 0.040, a=225)
    P.line([(0.50, 0.30), (0.64, 0.26), (0.76, 0.16), (0.80, 0.05)], red, 0.040, a=225)
    P.ellipse(0.50, 0.30, 0.05, 0.035, red, a=225)


def _draw_lf_oracle_bone(P: _Paint) -> None:
    sc = (88, 62, 40)
    # the train's weight: five groups of scratched strokes, an odd count, the last group one short (the flaw)
    for g in range(5):
        n = 5 if g < 4 else 4
        for k in range(n):
            x = 0.10 + g * 0.16 + k * 0.022
            P.line([(x, 0.14), (x + 0.008, 0.36)], sc, 0.007, a=230, hgt=60)
    # the spiral sign of the band
    pts = []
    for i in range(70):
        t = i / 69.0
        a = t * 3.2 * TAU
        r = 0.02 + 0.20 * t
        pts.append((0.50 + r * math.cos(a), 0.68 + r * math.sin(a) * 0.9))
    P.line(pts, sc, 0.008, a=230, hgt=60)


def _draw_ifr_red_scale(P: _Paint) -> None:
    crimson = (164, 26, 30)
    P.poly([(0.50, 0.12), (0.80, 0.30), (0.74, 0.70), (0.50, 0.90), (0.26, 0.70), (0.20, 0.30)], crimson, a=235)
    P.line([(0.50, 0.18), (0.50, 0.84)], (90, 14, 16), 0.020, a=230)
    for k in range(4):
        y = 0.30 + k * 0.13
        P.line([(0.30, y), (0.50, y + 0.08), (0.70, y)], (90, 14, 16), 0.012, a=220)
    for side in (-1.0, 1.0):
        for k in range(5):
            y = 0.20 + k * 0.13
            P.poly([(0.5 + side * 0.30, y), (0.5 + side * 0.44, y - 0.04), (0.5 + side * 0.40, y + 0.06)], crimson, a=225)


def _draw_fdy_seal(P: _Paint) -> None:
    verd = (64, 150, 118)
    bronze = (150, 106, 52)
    P.ring(0.50, 0.42, 0.30, 0.035, verd)
    P.ring(0.50, 0.42, 0.22, 0.016, verd)
    P.ellipse(0.50, 0.42, 0.13, 0.13, bronze, a=225)
    P.line([(0.38, 0.55), (0.62, 0.29)], verd, 0.030, a=235)  # the struck coin
    for k in range(5):
        P.rect(0.10 + k * 0.165, 0.80, 0.22 + k * 0.165, 0.94, LIME, a=200)
        P.ring(0.16 + k * 0.165, 0.87, 0.035, 0.012, verd)


def _draw_khv_halved_finial(P: _Paint) -> None:
    dark = (52, 36, 26)
    P.line([(0.38, 0.92), (0.38, 0.22)], dark, 0.030)
    P.poly([(0.38, 0.06), (0.44, 0.22), (0.32, 0.22)], dark)
    P.line([(0.62, 0.92), (0.62, 0.40)], dark, 0.030)
    P.poly([(0.60, 0.40), (0.66, 0.36), (0.63, 0.32), (0.65, 0.28), (0.59, 0.34)], dark)  # snapped shaft
    P.rect(0.30, 0.66, 0.70, 0.70, dark)


def _draw_kr_white_moon(P: _Paint) -> None:
    white = (236, 234, 226)
    red = (176, 34, 30)
    P.ellipse(0.50, 0.30, 0.26, 0.17, white, a=240)
    P.poly([(0.46, 0.44), (0.54, 0.44), (0.60, 0.62), (0.52, 0.80), (0.56, 0.95), (0.44, 0.80), (0.50, 0.62)], red, a=235)


def _draw_lr_fir_oar(P: _Paint) -> None:
    white = (238, 236, 228)
    bronze = (170, 120, 58)
    for k, (w, y) in enumerate(((0.10, 0.08), (0.16, 0.18), (0.22, 0.28), (0.28, 0.38))):
        P.poly([(0.50, y), (0.50 + w, y + 0.14), (0.50 - w, y + 0.14)], white, a=235)
    P.rect(0.47, 0.52, 0.53, 0.58, white, a=235)
    P.line([(0.12, 0.80), (0.70, 0.66)], bronze, 0.028, a=235)
    P.poly([(0.68, 0.62), (0.92, 0.56), (0.94, 0.66), (0.72, 0.72)], bronze, a=235)


# ----------------------------------------------------------------------------------------------------------------------
# Materials
# ----------------------------------------------------------------------------------------------------------------------
def _m(name: str, lib: str, tint, keep=0.56, rough=0.05, metal=0.0, tile=0.6, **kw) -> PBRMatSpec:
    return PBRMatSpec(name, lib, tint=tint, keep=keep, rough_bias=rough, metallic=metal, tile_m=tile, out_res=1024, **kw)


def _plaque(name: str, lib: str, draw, bg=None, bg_mix=0.0, metal=0.0) -> PBRMatSpec:
    return PBRMatSpec(name, lib, tint=(0.85, 0.85, 0.85), keep=0.55, rough_bias=0.04, metallic=metal, wrap_repeat=False,
                      out_res=1024, painter=_mk_painter(draw, bg, bg_mix))


def build_materials() -> Dict[str, PBRMatSpec]:
    return {
        # stone & earth
        "granite": _m("granite", "rock.granite.tor", (0.50, 0.50, 0.49), tile=0.9),
        "drystone": _m("drystone", "rock.old_stone_wall", (0.46, 0.44, 0.40), tile=1.0),
        "basalt": _m("basalt", "stone.flag.basalt", (0.22, 0.22, 0.23), tile=0.8),
        "basalt_rough": _m("basalt_rough", "rock.basalt.vesicular", (0.24, 0.23, 0.23), tile=0.7),
        "concrete": _m("concrete", "concrete.ancient", (0.58, 0.56, 0.52), tile=1.0),
        "halite": _m("halite", "rock.halite.cut", (0.86, 0.84, 0.80), keep=0.6, rough=-0.05, tile=0.5),
        "fireclay": _m("fireclay", "ceramic.terracotta.sooty", (0.56, 0.36, 0.26), tile=0.6),
        "pale_brick": _m("pale_brick", "brick.buff", (0.78, 0.70, 0.56), tile=0.9),
        "lime": _m("lime", "plaster.white_stucco_02", (0.86, 0.84, 0.78), tile=0.9),
        "mudbrick": _m("mudbrick", "brick.mud.coursed", (0.62, 0.46, 0.32), tile=0.9),
        "packed_earth": _m("packed_earth", "earth.floor.packed", (0.52, 0.42, 0.32), tile=1.0),
        "warm_sand": _m("warm_sand", "ground.coast_sand_01", (0.80, 0.68, 0.50), tile=1.0),
        "salt_stone": _m("salt_stone", "ground.salt", (0.90, 0.88, 0.84), tile=0.5),
        # timber & plant
        "oak": _m("oak", "wood.medieval_wood", (0.50, 0.38, 0.26), tile=0.75),
        "tarred": _m("tarred", "wood.tarred", (0.28, 0.24, 0.20), tile=0.8),
        "lye_plank": _m("lye_plank", "wood.silver", (0.70, 0.68, 0.62), tile=0.9),
        "juniper": _m("juniper", "bark.juniper", (0.46, 0.34, 0.26), tile=0.6),
        "poplar": _m("poplar", "bark.poplar.euphrates", (0.56, 0.50, 0.42), tile=0.6),
        "mangrove": _m("mangrove", "bark.mangrove", (0.44, 0.34, 0.26), tile=0.6),
        "bamboo": _m("bamboo", "wood.bamboo001c", (0.68, 0.60, 0.38), tile=0.55),
        "cane": _m("cane", "fibre.cane", (0.70, 0.60, 0.40), tile=0.4),
        "deck": _m("deck", "wood.weathered_brown_planks", (0.48, 0.40, 0.32), tile=0.9),
        "thatch": _m("thatch", "roof.thatch", (0.62, 0.52, 0.34), tile=0.9),
        "black_lacquer": _m("black_lacquer", "wood.lacquer", (0.06, 0.05, 0.05), keep=0.35, rough=-0.05, tile=0.6),
        "abysslac": _m("abysslac", "wood.kundal.abysslac", (0.60, 0.10, 0.10), keep=0.5, rough=-0.06, tile=0.5),
        # fibre & cloth & hide
        "rope": _m("rope", "fibre.rope", (0.60, 0.52, 0.38), tile=0.3),
        "net": _m("net", "fibre.rope.twist", (0.52, 0.46, 0.36), tile=0.25),
        "wicker": _m("wicker", "fibre.wicker", (0.62, 0.50, 0.32), tile=0.4),
        "felt": _m("felt", "cloth.felt", (0.34, 0.31, 0.28), tile=0.6),
        "striped_canvas": _m("striped_canvas", "cloth.canvas.striped", (0.76, 0.66, 0.50), tile=0.9),
        "burlap": _m("burlap", "cloth.weave.burlap", (0.66, 0.56, 0.40), tile=0.5),
        "goathair": _m("goathair", "cloth.tent.brown", (0.30, 0.24, 0.20), tile=0.9),
        "yakhair": _m("yakhair", "cloth.tent.black", (0.10, 0.09, 0.09), tile=0.9),
        "orange_sail": _m("orange_sail", "cloth.canvas.sail", (0.90, 0.46, 0.12), keep=0.15, tile=1.0),
        "hide": _m("hide", "hide.leather033c", (0.62, 0.48, 0.34), tile=0.6),
        "buckskin": _m("buckskin", "leather.buckskin", (0.66, 0.52, 0.36), tile=0.5),
        "bone": _m("bone", "organic.bone", (0.86, 0.82, 0.70), tile=0.45),
        "skull": _m("skull", "bone.skull", (0.86, 0.82, 0.72), tile=0.45),
        "horn": _m("horn", "bone.horn", (0.40, 0.34, 0.28), tile=0.4),
        "shell": _m("shell", "shell.nacre", (0.90, 0.86, 0.80), keep=0.6, rough=-0.1, tile=0.3),
        "eggshell": _m("eggshell", "organic.gourd", (0.90, 0.86, 0.76), keep=0.3, rough=-0.04, tile=0.3),
        "machine_wax": _m("machine_wax", "wax.machine", (0.62, 0.54, 0.38), keep=0.5, rough=-0.12, tile=0.4),
        # metal & glass (bronze where a band shuns iron)
        "bronze": _m("bronze", "metal.bronze.cast", (0.70, 0.50, 0.26), keep=0.5, rough=-0.06, metal=0.92, tile=0.5),
        "verdigris": _m("verdigris", "metal.bronze.verdigris", (0.36, 0.56, 0.46), keep=0.6, metal=0.55, tile=0.5),
        "rust": _m("rust", "metal.rust.heavy", (0.52, 0.30, 0.18), keep=0.6, rough=0.08, metal=0.5, tile=0.5),
        "rail": _m("rail", "metal.rail.rusted", (0.42, 0.30, 0.22), keep=0.6, metal=0.6, tile=0.5),
        "iron": _m("iron", "metal.iron.pitted", (0.30, 0.31, 0.33), keep=0.55, metal=0.85, tile=0.5),
        "scrap": _m("scrap", "metal.scrap", (0.44, 0.40, 0.36), keep=0.6, metal=0.7, tile=0.6),
        "hullplate": _m("hullplate", "metal.plate.riveted.painted", (0.40, 0.38, 0.35), keep=0.12, metal=0.6, tile=0.9),
        "gold": _m("gold", "metal.gold", (0.92, 0.72, 0.30), keep=0.5, rough=-0.1, metal=0.95, tile=0.3),
        "gilt": _m("gilt", "metal.gilt.leaf", (0.84, 0.66, 0.30), keep=0.5, metal=0.9, tile=0.4),
        "smoked_glass": _m("smoked_glass", "glass.bottle", (0.30, 0.26, 0.18), keep=0.45, rough=-0.2, tile=0.4),
        "ember_glow": _m("ember_glow", "ground.mushroom.glow", (0.96, 0.46, 0.14), keep=0.35, rough=-0.1,
                         emissive_factor=[1.70, 0.56, 0.14], tile=0.4),
        "brine": _m("brine", "ground.salt", (0.74, 0.72, 0.62), keep=0.4, rough=-0.3, tile=0.6),
        # painted plaques
        "plaque_rv": _plaque("plaque_rv", "rock.granite.tor", _draw_rv_arrears),
        "plaque_sth": _plaque("plaque_sth", "concrete.ancient", _draw_sth_waterskin),
        "plaque_ge": _plaque("plaque_ge", "wood.tarred", _draw_ge_cracked_retort),
        "plaque_ts": _plaque("plaque_ts", "metal.plate.riveted.painted", _draw_ts_rank_plate, bg=(150, 36, 28), bg_mix=0.85, metal=0.3),
        "plaque_fg": _plaque("plaque_fg", "rock.old_stone_wall", _draw_fg_deeds),
        "plaque_xb": _plaque("plaque_xb", "wood.lacquer", _draw_xb_nine_strokes, bg=(14, 12, 12), bg_mix=0.92),
        "plaque_ddv": _plaque("plaque_ddv", "rock.granite.tor", _draw_ddv_horns_hand),
        "plaque_lf": _plaque("plaque_lf", "organic.bone", _draw_lf_oracle_bone, bg=(220, 208, 178), bg_mix=0.5),
        "plaque_ifr": _plaque("plaque_ifr", "brick.mud.coursed", _draw_ifr_red_scale),
        "plaque_fdy": _plaque("plaque_fdy", "plaster.white_stucco_02", _draw_fdy_seal),
        "plaque_khv": _plaque("plaque_khv", "hide.leather033c", _draw_khv_halved_finial, bg=(196, 170, 130), bg_mix=0.5),
        "plaque_kr": _plaque("plaque_kr", "wood.weathered_brown_planks", _draw_kr_white_moon, bg=(34, 30, 28), bg_mix=0.8),
        "plaque_lr": _plaque("plaque_lr", "wood.silver", _draw_lr_fir_oar, bg=(176, 174, 166), bg_mix=0.65),
    }


# ----------------------------------------------------------------------------------------------------------------------
# Shared parts
# ----------------------------------------------------------------------------------------------------------------------
def _slab(mb: MultiMatMeshBuilder, mat: str, w: float, d: float, h: float = 0.14) -> float:
    mb.add_box(mat, (w, h, d), (0.0, 0.5 * h, 0.0))
    return h


def _post(mb: MultiMatMeshBuilder, mat: str, x: float, z: float, y0: float, y1: float, w: float = 0.12) -> None:
    mb.add_box(mat, (w, y1 - y0, w), (x, 0.5 * (y0 + y1), z))


def _pole(mb: MultiMatMeshBuilder, mat: str, x: float, z: float, y0: float, y1: float, r: float = 0.05) -> None:
    mb.add_cylinder(mat, r, r * 0.9, y1 - y0, n_seg=10, center=(x, 0.5 * (y0 + y1), z))


def _tripod(mb: MultiMatMeshBuilder, mat: str, apex: Vec3, cx: float, cz: float, rad: float, y0: float,
            angles_deg: Sequence[float], r: float = 0.04) -> None:
    for a_d in angles_deg:
        a = math.radians(a_d)
        mb.add_tube_between(mat, (cx + rad * math.cos(a), y0, cz + rad * math.sin(a)), apex, r, r * 0.8, n_seg=8)
    mb.add_torus(mat, 0.06, 0.022, n_maj=12, n_min=6, offset=(apex[0], apex[1] - 0.01, apex[2]))


def _fork_z(mb: MultiMatMeshBuilder, mat: str, x: float, y: float, z: float, gap: float = 0.035, h: float = 0.14) -> None:
    """Two fork cheeks either side (in z) of a z-axis pin at (x, y, z): the cheek tops rise 0.06 above the pin."""
    for s in (-1.0, 1.0):
        mb.add_box(mat, (0.10, h, 0.03), (x, y + 0.06 - 0.5 * h + 0.0, z + s * (gap + 0.015)))


def _cheeks_x(mb: MultiMatMeshBuilder, mat: str, xs: Sequence[float], y0: float, y_axle: float, z: float,
              d: float = 0.16, w: float = 0.08) -> None:
    """Trestle cheeks (thin in x) carrying an x-axis axle at y_axle: each rises 0.07 above the axle."""
    for x in xs:
        top = y_axle + 0.07
        mb.add_box(mat, (w, top - y0, d), (x, 0.5 * (y0 + top), z))


def _hung_bell(pv: MultiMatMeshBuilder, mat_yoke: str, mat_bell: str, r_mouth: float, depth: float) -> None:
    """A bell on its yoke, hung from (0, 0, 0): the yoke rides the hanger, the bell swings below y = -0.095."""
    pv.add_box(mat_yoke, (0.18, 0.05, 0.06), (0.0, -0.01, 0.0))
    pv.add_cylinder(mat_yoke, 0.02, 0.02, 0.10, n_seg=8, center=(0.0, -0.07, 0.0))
    top = -0.11
    pv.add_lathe(mat_bell, [(0.0, top), (r_mouth * 0.45, top), (r_mouth * 0.55, top - depth * 0.35),
                            (r_mouth * 0.78, top - depth * 0.80), (r_mouth, top - depth), (r_mouth * 0.88, top - depth),
                            (r_mouth * 0.70, top - depth * 0.75)], n_seg=18)
    pv.add_sphere(mat_yoke, r_mouth * 0.18, center=(0.0, top - depth * 0.82, 0.0))


def _op_children(sid: str, op_pos: Vec3, col_size: Vec3, col_c: Tuple[float, float] = (0.0, 0.0)) -> List[SceneNodeSpec]:
    col = build_convex_box_collider(col_size, 0.0, col_c[0], col_c[1])
    return [
        SceneNodeSpec(name=f"{sid}-convcolonly", collider=col),
        SceneNodeSpec(name="Op_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Operator_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Player", translation=(op_pos[0], op_pos[1], op_pos[2] + 0.35)),
    ]


Station = Tuple[str, str, SceneNodeSpec]


# ----------------------------------------------------------------------------------------------------------------------
# The 14 courts
# ----------------------------------------------------------------------------------------------------------------------
def st_rv_arrears_wall(mats) -> Station:
    """BF-04: a dressed stretch of grey stone chalked with red tallies in rows of ten; the chalker rides a bosun's
    chair from a gallows arm, the muster bell and the bronze steelyard toll stand by."""
    sid = "bdt_rv_arrears_wall_court_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    t = _slab(st, "granite", 3.1, 1.9)
    st.add_box("granite", (2.7, 2.3, 0.42), (0.0, t + 1.15, -0.62))           # the arrears wall, front face z = -0.41
    st.add_quad_panel("plaque_rv", 2.2, 1.25, (-0.05, 1.25, -0.405))
    for dx in (-1.05, 1.05):                                                    # clan discs set upside down
        st.add_cylinder("bronze", 0.12, 0.12, 0.025, n_seg=16, axis="z", center=(dx, 2.12, -0.398))
        st.add_box("bronze", (0.03, 0.09, 0.012), (dx, 2.08, -0.38))
    # gallows arm on the wall top and its sheave block
    st.add_box("oak", (0.14, 0.14, 0.92), (0.55, 2.51, -0.30))
    st.add_box("oak", (0.12, 0.10, 0.12), (0.55, 2.39, 0.10))
    st.add_cylinder("bronze", 0.045, 0.045, 0.13, n_seg=12, axis="x", center=(0.55, 2.38, 0.10))
    # muster bell post (studded with discs) and its bracket
    _post(st, "oak", -1.20, 0.25, t, 2.16, 0.14)
    st.add_box("oak", (0.58, 0.10, 0.10), (-0.96, 2.09, 0.25))
    for yy in (1.10, 1.45):
        st.add_cylinder("bronze", 0.06, 0.06, 0.02, n_seg=14, axis="z", center=(-1.20, yy, 0.33))
    # steelyard post and fork
    _post(st, "oak", 1.10, 0.45, t, 1.66, 0.12)
    _fork_z(st, "bronze", 1.10, 1.72, 0.45)
    st.add_cylinder("bronze", 0.012, 0.012, 0.16, n_seg=8, axis="z", center=(1.10, 1.72, 0.45))
    # a chalk tub at the wall foot
    st.add_cylinder("felt", 0.16, 0.14, 0.26, n_seg=14, center=(-0.55, t + 0.13, -0.20))

    chair = MultiMatMeshBuilder("Mesh_ChalkerChair", mats)
    chair.add_box("oak", (0.52, 0.05, 0.30), (0.0, 0.0, 0.0))
    for sx in (-0.22, 0.22):
        for sz in (-0.11, 0.11):
            chair.add_tube_between("rope", (sx, 0.02, sz), (0.0, 0.60, 0.0), 0.010, 0.010, n_seg=6)
    chair.add_torus("bronze", 0.035, 0.010, n_maj=10, n_min=5, axis="z", offset=(0.0, 0.62, 0.0))
    chair.add_tube_between("rope", (0.0, 0.64, 0.0), (0.0, 1.245, 0.0), 0.014, 0.014, n_seg=6)
    chair.add_cylinder("felt", 0.07, 0.06, 0.10, n_seg=10, center=(0.14, 0.075, 0.0))

    bell = MultiMatMeshBuilder("Mesh_MusterBell", mats)
    _hung_bell(bell, "oak", "bronze", 0.16, 0.26)

    yard = MultiMatMeshBuilder("Mesh_SteelyardToll", mats)
    yard.add_cylinder("bronze", 0.015, 0.015, 0.06, n_seg=8, axis="z", center=(0.0, 0.0, 0.0))
    yard.add_box("bronze", (0.74, 0.035, 0.03), (0.05, 0.0, 0.0))
    yard.add_sphere("bronze", 0.045, center=(0.34, -0.06, 0.0))
    yard.add_tube_between("bronze", (-0.30, -0.015, 0.0), (-0.30, -0.30, 0.0), 0.008, 0.008, n_seg=6)
    yard.add_torus("bronze", 0.03, 0.008, n_maj=10, n_min=5, axis="z", offset=(-0.30, -0.32, 0.0))
    yard.add_box("felt", (0.16, 0.14, 0.14), (-0.30, -0.42, 0.0))

    return ("BF-04", sid, SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_BosunChair", translation=(0.55, 1.10, 0.10), visual=chair),
        SceneNodeSpec(name="Pivot_MusterBellYoke", translation=(-0.80, 2.015, 0.25), visual=bell),
        SceneNodeSpec(name="Pivot_SteelyardBalanceBeam", translation=(1.10, 1.72, 0.45), visual=yard),
    ] + _op_children(sid, (0.0, 0.0, 1.30), (3.1, 2.6, 1.9))))


def st_sth_sluice_wheel(mats) -> Station:
    """BF-05: the culvert headwall with Dry-Tongue's sluice handwheel and the headgate it lifts, his cracked
    waterskin hung over the salt-block seat under a striped canvas."""
    sid = "bdt_sth_sluice_wheel_court_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    t = _slab(st, "concrete", 3.0, 2.0, 0.16)
    st.add_box("concrete", (2.8, 1.9, 0.40), (0.0, t + 0.95, -0.75))            # headwall, face z = -0.55
    st.add_quad_panel("plaque_sth", 0.46, 0.46, (-0.02, 1.80, -0.548))
    # gate guides (rebar channel), the crosshead, the gate opening
    for gx in (0.19, 0.91):
        st.add_box("rust", (0.06, 1.20, 0.10), (gx, t + 0.60, -0.50))
    st.add_box("rust", (0.86, 0.10, 0.12), (0.55, t + 1.25, -0.49))
    # the sluice handwheel's bearing boss
    st.add_cylinder("rust", 0.09, 0.09, 0.12, n_seg=14, axis="z", center=(-0.55, 1.20, -0.49))
    st.add_box("rust", (0.30, 0.30, 0.03), (-0.55, 1.20, -0.535))
    # the seat: halite blocks on a concrete dais, canopy on two poles, a ridge, an arm for the skin
    st.add_box("concrete", (1.0, 0.12, 0.8), (0.95, t + 0.06, 0.40))
    st.add_box("halite", (0.62, 0.36, 0.44), (0.95, t + 0.30, 0.35))
    for px in (0.40, 1.32):
        _pole(st, "rust", px, 0.0, t, 2.12, 0.035)
    st.add_tube_between("rust", (0.40, 2.10, 0.0), (1.32, 2.10, 0.0), 0.03, 0.03, n_seg=8)
    st.add_tube_between("rust", (0.40, 1.995, 0.0), (1.32, 1.995, 0.0), 0.025, 0.025, n_seg=8)
    st.add_box("striped_canvas", (1.10, 0.02, 0.84), (0.86, 2.14, 0.0))
    for sx in (-1.10, -0.85):
        st.add_sphere("burlap", 0.20, center=(sx, t + 0.17, -0.30), scale_xyz=(1.0, 0.85, 0.9))

    wheel = MultiMatMeshBuilder("Mesh_SluiceHandwheel", mats)
    wheel.add_cylinder("rust", 0.035, 0.035, 0.26, n_seg=10, axis="z", center=(0.0, 0.0, -0.07))
    wheel.add_cylinder("rust", 0.07, 0.07, 0.12, n_seg=12, axis="z", center=(0.0, 0.0, 0.0))
    wheel.add_torus("rust", 0.36, 0.028, n_maj=24, n_min=6, axis="z")
    for k in range(6):
        a = k * TAU / 6.0
        wheel.add_tube_between("rust", (0.0, 0.0, 0.0), (math.cos(a) * 0.35, math.sin(a) * 0.35, 0.0), 0.018, 0.016, n_seg=6)
    wheel.add_cylinder("oak", 0.025, 0.025, 0.14, n_seg=8, axis="z", center=(0.36 * math.cos(0.5), 0.36 * math.sin(0.5), 0.07))

    gate = MultiMatMeshBuilder("Mesh_Headgate", mats)
    gate.add_box("tarred", (0.60, 0.70, 0.05), (0.0, 0.0, 0.0))
    for yy in (-0.25, 0.0, 0.25):
        gate.add_box("rust", (0.58, 0.05, 0.06), (0.0, yy, 0.0))
    gate.add_cylinder("rust", 0.02, 0.02, 0.62, n_seg=8, center=(0.0, 0.66, 0.0))

    skin = MultiMatMeshBuilder("Mesh_CrackedWaterskin", mats)
    skin.add_torus("bronze", 0.03, 0.008, n_maj=10, n_min=5, axis="z", offset=(0.0, -0.005, 0.0))
    skin.add_tube_between("buckskin", (0.0, -0.03, 0.0), (0.0, -0.18, 0.0), 0.012, 0.012, n_seg=6)
    skin.add_sphere("buckskin", 0.13, center=(0.0, -0.38, 0.0), scale_xyz=(1.0, 1.5, 0.7))
    skin.add_cylinder("buckskin", 0.04, 0.03, 0.08, n_seg=8, center=(0.0, -0.20, 0.0))

    return ("BF-05", sid, SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_SluiceWindlassCrank", translation=(-0.55, 1.20, -0.30), visual=wheel),
        SceneNodeSpec(name="Pivot_SluiceHeadgate", translation=(0.55, t + 0.06 + 0.35, -0.49), visual=gate),
        SceneNodeSpec(name="Pivot_WaterskinBasketSway", translation=(0.95, 1.97, 0.0), visual=skin),
    ] + _op_children(sid, (-0.55, 0.0, 0.40), (3.0, 2.2, 2.0))))


def st_ge_cullet_quern(mats) -> Station:
    """BF-06: the swearing-in at Cracked Davo's hold: retort cullet ground on a quern, riddled, and chewed."""
    sid = "bdt_ge_cullet_quern_court_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    t = _slab(st, "fireclay", 2.8, 1.9)
    # quern bed stone and gutter
    st.add_cylinder("granite", 0.42, 0.44, 0.62, n_seg=18, center=(-0.35, t + 0.31, 0.0))
    st.add_annulus("granite", 0.44, 0.50, t + 0.50, t + 0.62, n_seg=18, offset=(-0.35, 0.0, 0.0))
    st.add_box("granite", (0.12, 0.05, 0.10), (-0.35, t + 0.56, 0.52))
    # riddle trestles and rail-iron rails
    for z in (-0.45, 0.45):
        st.add_box("tarred", (0.62, 0.62, 0.08), (0.80, t + 0.31, z))
    for x in (0.55, 1.05):
        st.add_box("rail", (0.06, 0.04, 1.10), (x, t + 0.64, 0.0))
    # back board with the cracked-retort mark and the retort shelf
    for x in (-1.15, 1.15):
        _post(st, "tarred", x, -0.78, t, 1.96, 0.10)
    st.add_box("tarred", (2.40, 1.0, 0.05), (0.0, 1.42, -0.78))
    st.add_quad_panel("plaque_ge", 0.62, 0.62, (0.40, 1.42, -0.752))
    st.add_box("tarred", (2.30, 0.04, 0.22), (0.0, 0.90, -0.65))
    for x in (-0.75, -0.25, 0.55, 0.95):
        st.add_lathe("smoked_glass", [(0.0, 0.0), (0.08, 0.02), (0.09, 0.08), (0.05, 0.15), (0.022, 0.17), (0.02, 0.30), (0.0, 0.30)],
                     n_seg=12, offset=(x, 0.92, -0.64))
    # a heap of cullet by the quern
    for k in range(7):
        a = k * 2.3
        st.add_crystal_prism("smoked_glass", (-1.0 + 0.10 * math.cos(a), t, 0.45 + 0.10 * math.sin(a)),
                             (0.3 * math.cos(a), 1.0, 0.3 * math.sin(a)), 0.03, 0.10 + 0.02 * (k % 3), n_sides=5)

    runner = MultiMatMeshBuilder("Mesh_QuernRunner", mats)
    runner.add_cylinder("iron", 0.03, 0.03, 0.40, n_seg=10, center=(0.0, 0.10, 0.0))
    runner.add_cylinder("granite", 0.36, 0.36, 0.16, n_seg=20, center=(0.0, 0.10, 0.0))
    runner.add_annulus("granite", 0.06, 0.12, 0.18, 0.21, n_seg=14)
    runner.add_cylinder("oak", 0.025, 0.025, 0.22, n_seg=8, center=(0.28, 0.28, 0.0))
    for k in range(4):
        a = k * TAU / 4.0 + 0.3
        runner.add_crystal_prism("smoked_glass", (0.20 * math.cos(a), 0.18, 0.20 * math.sin(a)), (0.0, 1.0, 0.2), 0.025, 0.07)

    riddle = MultiMatMeshBuilder("Mesh_CulletRiddle", mats)
    riddle.add_box("tarred", (0.56, 0.08, 0.60), (0.0, 0.05, 0.0))
    riddle.add_box("rail", (0.50, 0.012, 0.54), (0.0, 0.095, 0.0))
    for k in range(6):
        riddle.add_crystal_prism("smoked_glass", (-0.15 + 0.06 * k, 0.10, -0.10 + 0.04 * (k % 3)), (0.2, 1.0, 0.0), 0.025, 0.06)
    riddle.add_tube_between("tarred", (0.0, 0.06, 0.30), (0.0, 0.20, 0.46), 0.022, 0.022, n_seg=8)
    riddle.add_tube_between("tarred", (-0.12, 0.20, 0.46), (0.12, 0.20, 0.46), 0.02, 0.02, n_seg=8)

    return ("BF-06", sid, SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_QuernStoneWheelShaft", translation=(-0.35, t + 0.64, 0.0), visual=runner),
        SceneNodeSpec(name="Pivot_CulletRiddleShaker", translation=(0.80, t + 0.67, 0.0), visual=riddle),
    ] + _op_children(sid, (-0.35, 0.0, 0.95), (2.8, 2.0, 1.9))))


def st_ts_dead_cell(mats) -> Station:
    """BF-07: Unit Zero-Nine's Bridge: dead cells hung as rank badges on a turning carousel, the red rank plate,
    and the Declaration Post's weighing beam."""
    sid = "bdt_ts_dead_cell_court_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    t = _slab(st, "hullplate", 3.0, 2.0)
    for x in (-1.05, 1.05):
        _post(st, "poplar", x, -0.70, t, 2.04, 0.12)
    st.add_box("hullplate", (2.0, 1.1, 0.05), (0.0, 1.45, -0.70))
    st.add_quad_panel("plaque_ts", 1.7, 0.95, (0.0, 1.45, -0.674))
    st.add_box("hullplate", (2.0, 0.06, 0.16), (0.0, 0.87, -0.62))            # cell shelf under the plate
    for k in range(9):
        st.add_cylinder("scrap", 0.035, 0.035, 0.11, n_seg=10, center=(-0.80 + k * 0.20, 0.955, -0.60))
    # declaration post and fork
    _post(st, "poplar", -0.85, 0.20, t, 1.68, 0.14)
    _fork_z(st, "scrap", -0.85, 1.76, 0.20)
    st.add_cylinder("scrap", 0.014, 0.014, 0.16, n_seg=8, axis="z", center=(-0.85, 1.76, 0.20))
    # carousel pedestal
    st.add_cylinder("hullplate", 0.22, 0.24, 0.80, n_seg=16, center=(0.75, t + 0.40, 0.15))
    st.add_cylinder("machine_wax", 0.10, 0.10, 0.02, n_seg=14, center=(0.75, t + 0.81, 0.15))
    # wax pot on a stand
    st.add_cylinder("scrap", 0.18, 0.15, 0.30, n_seg=14, center=(0.20, t + 0.15, -0.30))
    st.add_cylinder("machine_wax", 0.16, 0.16, 0.02, n_seg=14, center=(0.20, t + 0.29, -0.30))

    beam = MultiMatMeshBuilder("Mesh_DeclarationBeam", mats)
    beam.add_cylinder("scrap", 0.014, 0.014, 0.06, n_seg=8, axis="z")
    beam.add_box("scrap", (1.0, 0.04, 0.03), (0.0, -0.035, 0.0))
    for sx in (-0.45, 0.45):
        for dz in (-0.07, 0.07):
            beam.add_tube_between("iron", (sx, -0.05, 0.0), (sx, -0.36, dz), 0.006, 0.006, n_seg=5)
            beam.add_tube_between("iron", (sx, -0.05, 0.0), (sx + dz, -0.36, 0.0), 0.006, 0.006, n_seg=5)
        beam.add_cylinder("scrap", 0.13, 0.11, 0.04, n_seg=14, center=(sx, -0.38, 0.0))
    beam.add_cylinder("scrap", 0.03, 0.03, 0.08, n_seg=10, center=(-0.45, -0.32, 0.0))

    car = MultiMatMeshBuilder("Mesh_DeadCellCarousel", mats)
    car.add_cylinder("iron", 0.035, 0.035, 0.84, n_seg=10, center=(0.0, 0.30, 0.0))
    car.add_cylinder("hullplate", 0.32, 0.32, 0.03, n_seg=20, center=(0.0, 0.025, 0.0))
    for k in range(3):
        a = k * TAU / 3.0
        car.add_cylinder("iron", 0.012, 0.012, 0.62, n_seg=6, center=(0.26 * math.cos(a), 0.34, 0.26 * math.sin(a)))
        car.add_tube_between("iron", (0.0, 0.66, 0.0), (0.26 * math.cos(a), 0.65, 0.26 * math.sin(a)), 0.010, 0.010, n_seg=5)
    for yy in (0.34, 0.56):
        car.add_torus("iron", 0.26, 0.010, n_maj=20, n_min=5, offset=(0.0, yy, 0.0))
        for k in range(9):
            a = (k + 0.5) * TAU / 9.0
            cx, cz = 0.26 * math.cos(a), 0.26 * math.sin(a)
            car.add_tube_between("iron", (cx, yy, cz), (cx, yy - 0.05, cz), 0.004, 0.004, n_seg=4)
            car.add_cylinder("scrap" if k % 3 else "machine_wax", 0.028, 0.028, 0.08, n_seg=8, center=(cx, yy - 0.09, cz))

    return ("BF-07", sid, SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_DeclarationBalanceBeam", translation=(-0.85, 1.76, 0.20), visual=beam),
        SceneNodeSpec(name="Pivot_CellCarouselCrowngear", translation=(0.75, t + 0.82, 0.15), visual=car),
    ] + _op_children(sid, (0.20, 0.0, 1.20), (3.0, 2.1, 2.0))))


def st_fg_boast(mats) -> Station:
    """BF-08: Black Annis's boast court: the Deeds wall (white squares made good, red crosses not), the boast bell
    rung on a scrap gallows, and the drum-brazier slung from a tripod."""
    sid = "bdt_fg_boast_court_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    t = _slab(st, "drystone", 3.0, 2.2, 0.16)
    st.add_box("drystone", (2.6, 1.6, 0.45), (0.0, t + 0.80, -0.80))            # Deeds wall, face z = -0.575
    st.add_quad_panel("plaque_fg", 2.1, 1.05, (0.0, 1.0, -0.573))
    # an aurochs skull on the wall top
    st.add_sphere("skull", 0.16, center=(0.0, t + 1.60 + 0.10, -0.80), scale_xyz=(0.9, 0.7, 1.3))
    for s in (-1.0, 1.0):
        st.add_polyline_taper("horn", [(s * 0.10, 1.90, -0.80), (s * 0.34, 1.98, -0.78), (s * 0.44, 2.16, -0.70)], 0.045, 0.015, n_seg=8)
    # boast-bell gallows
    for x in (0.45, 1.25):
        _post(st, "scrap", x, 0.30, t, 2.16, 0.12)
    st.add_box("oak", (0.94, 0.12, 0.14), (0.85, 2.10, 0.30))
    # brazier tripod
    _tripod(st, "oak", (-0.80, 1.85, 0.35), -0.80, 0.35, 0.85, t, (0.0, 120.0, 240.0), r=0.04)
    st.add_cylinder("scrap", 0.30, 0.34, 0.14, n_seg=14, center=(-0.80, t + 0.07, 0.35))   # ash drum under the cresset
    st.add_cylinder("ember_glow", 0.24, 0.24, 0.02, n_seg=14, center=(-0.80, t + 0.145, 0.35))

    bell = MultiMatMeshBuilder("Mesh_BoastBell", mats)
    _hung_bell(bell, "oak", "scrap", 0.20, 0.36)

    cresset = MultiMatMeshBuilder("Mesh_Cresset", mats)
    cresset.add_torus("iron", 0.03, 0.009, n_maj=10, n_min=5, axis="z", offset=(0.0, 0.005, 0.0))
    for k in range(3):
        a = k * TAU / 3.0
        cresset.add_tube_between("iron", (0.0, -0.02, 0.0), (0.13 * math.cos(a), -0.55, 0.13 * math.sin(a)), 0.006, 0.006, n_seg=5)
    cresset.add_lathe("iron", [(0.13, -0.55), (0.11, -0.66), (0.05, -0.74), (0.0, -0.75)], n_seg=14)
    cresset.add_sphere("ember_glow", 0.10, center=(0.0, -0.58, 0.0), scale_xyz=(1.0, 0.5, 1.0))

    return ("BF-08", sid, SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_BoastBellYoke", translation=(0.85, 2.015, 0.30), visual=bell),
        SceneNodeSpec(name="Pivot_BrazierBasketSway", translation=(-0.80, 1.80, 0.35), visual=cresset),
        SceneNodeSpec(name="Socket_EmberGlow", translation=(-0.80, 1.25, 0.35)),
    ] + _op_children(sid, (0.20, 0.0, 1.35), (3.0, 2.3, 2.2))))


def st_xb_backward_wheel(mats) -> Station:
    """BF-11: the Black Ninth's wheelhouse: a great black prayer wheel with nine violet strokes on four juniper posts,
    turned widdershins, and the eight-spoked wheel hung inverted and blacked."""
    sid = "bdt_xb_backward_wheel_court_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    t = _slab(st, "basalt", 2.8, 2.4, 0.16)
    for x in (-0.85, 0.85):
        for z in (-0.75, 0.75):
            _pole(st, "juniper", x, z, t, 2.56, 0.07)
    for z in (-0.75, 0.0, 0.75):
        st.add_box("juniper", (1.86, 0.12, 0.14), (0.0, 2.62, z))
    for x in (-0.85, 0.85):
        st.add_box("juniper", (0.14, 0.12, 1.64), (x, 2.62, 0.0))
    st.add_lathe("yakhair", [(1.42, 0.0), (0.05, 0.55), (0.0, 0.56)], n_seg=4, smooth_radial=False, theta0=math.pi / 4.0,
                 theta1=math.pi / 4.0 + TAU, offset=(0.0, 2.68, 0.0))
    # the floor pintle stone
    st.add_cylinder("basalt", 0.30, 0.32, 0.22, n_seg=16, center=(0.0, t + 0.11, 0.0))
    st.add_annulus("gilt", 0.30, 0.33, t + 0.20, t + 0.22, n_seg=16)
    # the eight-spoked wheel hung upside down, blacked, its jewel finial at the bottom
    wc = (0.0, 2.05, -0.75)
    st.add_torus("iron", 0.28, 0.022, n_maj=24, n_min=6, axis="z", offset=wc)
    st.add_cylinder("iron", 0.06, 0.06, 0.05, n_seg=12, axis="z", center=wc)
    for k in range(8):
        a = k * TAU / 8.0 + TAU / 16.0
        st.add_tube_between("iron", wc, (wc[0] + 0.27 * math.cos(a), wc[1] + 0.27 * math.sin(a), wc[2]), 0.014, 0.012, n_seg=6)
    st.add_lathe("gilt", [(0.0, 0.0), (0.04, -0.03), (0.0, -0.10)], n_seg=10, offset=(0.0, wc[1] - 0.30, wc[2]))
    for dx in (-0.20, 0.20):
        st.add_tube_between("rope", (dx, wc[1] + 0.20, wc[2]), (dx, 2.56, wc[2]), 0.008, 0.008, n_seg=5)

    drum = MultiMatMeshBuilder("Mesh_BlackPrayerWheel", mats)
    drum.add_cylinder("iron", 0.04, 0.04, 2.36, n_seg=10, center=(0.0, 1.08, 0.0))
    drum.add_cylinder("plaque_xb", 0.45, 0.45, 1.50, n_seg=24, center=(0.0, 0.85, 0.0), cap_bot=False, cap_top=False)
    for yy in (0.10, 1.60):
        drum.add_cylinder("black_lacquer", 0.46, 0.46, 0.04, n_seg=24, center=(0.0, yy, 0.0))
        drum.add_annulus("gilt", 0.46, 0.48, yy - 0.025, yy + 0.025, n_seg=24)
    for k in range(8):
        a = k * TAU / 8.0
        drum.add_tube_between("juniper", (0.47 * math.cos(a), 0.22, 0.47 * math.sin(a)),
                              (0.60 * math.cos(a), 0.22, 0.60 * math.sin(a)), 0.022, 0.022, n_seg=6)

    bell = MultiMatMeshBuilder("Mesh_EaveBell", mats)
    _hung_bell(bell, "juniper", "iron", 0.09, 0.16)

    return ("BF-11", sid, SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_BlackPrayerWheelShaft", translation=(0.0, t + 0.24, 0.0), visual=drum),
        SceneNodeSpec(name="Pivot_EaveBellYoke", translation=(0.45, 2.535, 0.75), visual=bell),
    ] + _op_children(sid, (0.0, 0.0, 1.05), (2.8, 3.24, 2.4))))


def st_ddv_hand_rock(mats) -> Station:
    """BF-12: Old Woman Crow's council at the painted hand rock: red horns over an open hand, tribute on the ledge,
    a smudge basket on a juniper tripod and a crow-feather vane on the council pole."""
    sid = "bdt_ddv_hand_rock_council_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    t = _slab(st, "packed_earth", 2.9, 2.1, 0.12)
    st.add_box("granite", (1.5, 1.7, 0.7), (-0.45, t + 0.85, -0.55), rot=rot_y(0.05))
    st.add_quad_panel("plaque_ddv", 1.05, 1.05, (-0.45 + 0.352 * math.sin(0.05), 1.12, -0.55 + 0.352 * math.cos(0.05)), rot=rot_y(0.05))
    st.add_rock_boulder("granite", (0.34, 0.30, 0.30), t, cx=-1.10, cz=0.30, seed=7)
    st.add_rock_boulder("granite", (0.30, 0.22, 0.28), t, cx=0.25, cz=-0.75, seed=11)
    st.add_box("granite", (0.9, 0.08, 0.30), (-0.45, t + 0.46, -0.05))       # tribute ledge
    st.add_box("granite", (0.20, 0.42, 0.20), (-0.75, t + 0.21, -0.05))
    st.add_box("granite", (0.20, 0.42, 0.20), (-0.15, t + 0.21, -0.05))
    st.add_sphere("buckskin", 0.12, center=(-0.62, t + 0.56, -0.05), scale_xyz=(1.4, 0.6, 0.9))
    st.add_polyline_taper("horn", [(-0.30, t + 0.52, -0.05), (-0.18, t + 0.56, 0.0), (-0.10, t + 0.66, 0.02)], 0.03, 0.01, n_seg=8)
    # smudge tripod and hearth ring
    _tripod(st, "juniper", (0.75, 1.75, 0.20), 0.75, 0.20, 0.85, t, (60.0, 180.0, 300.0), r=0.035)
    for k in range(9):
        a = k * TAU / 9.0
        st.add_sphere("granite", 0.07, center=(0.75 + 0.30 * math.cos(a), t + 0.04, 0.20 + 0.30 * math.sin(a)), n_seg=8, n_rings=5, scale_xyz=(1.0, 0.6, 1.0))
    # council pole
    _pole(st, "juniper", -1.25, 0.85, t, 2.33, 0.04)

    basket = MultiMatMeshBuilder("Mesh_SmudgeBasket", mats)
    basket.add_torus("horn", 0.03, 0.009, n_maj=10, n_min=5, axis="z", offset=(0.0, 0.005, 0.0))
    for k in range(3):
        a = k * TAU / 3.0
        basket.add_tube_between("buckskin", (0.0, -0.02, 0.0), (0.11 * math.cos(a), -0.45, 0.11 * math.sin(a)), 0.006, 0.006, n_seg=5)
    basket.add_lathe("hide", [(0.11, -0.45), (0.10, -0.55), (0.05, -0.61), (0.0, -0.62)], n_seg=12)
    basket.add_sphere("ember_glow", 0.07, center=(0.0, -0.47, 0.0), scale_xyz=(1.0, 0.4, 1.0))

    vane = MultiMatMeshBuilder("Mesh_CrowVane", mats)
    vane.add_cylinder("horn", 0.065, 0.065, 0.12, n_seg=12, center=(0.0, 0.0, 0.0))
    vane.add_cylinder("horn", 0.07, 0.04, 0.10, n_seg=12, center=(0.0, 0.11, 0.0))
    vane.add_tube_between("juniper", (0.06, 0.03, 0.0), (0.62, 0.05, 0.0), 0.016, 0.012, n_seg=6)
    for k in range(5):
        x = 0.20 + k * 0.10
        vane.add_tube_between("buckskin", (x, 0.03, 0.0), (x, -0.08, 0.0), 0.004, 0.004, n_seg=4)
        vane.add_box("yakhair", (0.03, 0.20, 0.006), (x + 0.01, -0.18, 0.0), rot=rot_z(0.12))

    return ("BF-12", sid, SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_SmudgeBasketSway", translation=(0.75, 1.72, 0.20), visual=basket),
        SceneNodeSpec(name="Pivot_CrowVaneJib", translation=(-1.25, 2.26, 0.85), visual=vane),
    ] + _op_children(sid, (0.10, 0.0, 1.20), (2.9, 2.4, 2.1))))


def st_lf_tally_bone(mats) -> Station:
    """BF-13: the Goldclaws' weigh-floor: basalt slabs in a squared spiral under a hide canopy on five bone posts,
    a bronze balance weighing the train's gold, and the Tally-Bone's bronze stylus over an oracle bone.
    Bronze, bone, stone and hide only."""
    sid = "bdt_lf_tally_bone_weigh_court_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    t = _slab(st, "basalt", 3.0, 2.2, 0.12)
    # the squared spiral of raised slabs
    sp = [(0.0, 0.0, 0.5, 0.5), (0.45, 0.10, 0.40, 0.70), (0.10, 0.50, 0.80, 0.30), (-0.45, 0.05, 0.30, 1.0), (0.05, -0.55, 1.10, 0.30)]
    for (x, z, w, d) in sp:
        st.add_box("basalt_rough", (w, 0.03, d), (x - 0.1, t + 0.015, z + 0.35))
    # five bone posts (one short, wedged: the deliberate flaw) and the hide canopy
    posts = [(-1.30, -0.95), (1.30, -0.95), (0.0, -1.0), (-1.30, 0.55), (1.30, 0.55)]
    for i, (x, z) in enumerate(posts):
        top = 2.40 if i != 2 else 2.24
        _pole(st, "bone", x, z, t, top, 0.05)
        if i == 2:
            st.add_box("bone", (0.12, 0.16, 0.12), (x, 2.32, z))
    st.add_box("hide", (2.84, 0.03, 1.70), (0.0, 2.415, -0.20))
    for (x, z) in posts:
        st.add_torus("hide", 0.055, 0.012, n_maj=10, n_min=5, offset=(x, 2.37, z))
    # balance post and bronze fork
    _pole(st, "bone", -0.55, 0.0, t, 1.66, 0.06)
    _fork_z(st, "bronze", -0.55, 1.70, 0.0)
    st.add_cylinder("bronze", 0.012, 0.012, 0.16, n_seg=8, axis="z", center=(-0.55, 1.70, 0.0))
    # three lots of gold in bronze-bound hide trays, an oracle bone pegged beside each
    for k, x in enumerate((-1.05, 0.05, 1.05)):
        z = 0.75
        st.add_box("hide", (0.36, 0.05, 0.26), (x, t + 0.025, z))
        st.add_box("bronze", (0.38, 0.03, 0.02), (x, t + 0.055, z - 0.13))
        st.add_box("bronze", (0.38, 0.03, 0.02), (x, t + 0.055, z + 0.13))
        for g in range(3 + 2 * (k % 2)):
            st.add_sphere("gold", 0.03, center=(x - 0.10 + 0.05 * g, t + 0.07, z + 0.03 * ((g % 3) - 1)), n_seg=8, n_rings=5, scale_xyz=(1.2, 0.7, 1.0))
        st.add_cylinder("bone", 0.012, 0.012, 0.22, n_seg=6, center=(x + 0.24, t + 0.11, z))
        st.add_box("bone", (0.09, 0.14, 0.015), (x + 0.24, t + 0.18, z + 0.02))
    # the Tally-Bone's stone and the stylus cheeks
    st.add_box("basalt_rough", (0.80, 0.50, 0.60), (0.75, t + 0.25, 0.05))
    st.add_quad_panel("plaque_lf", 0.42, 0.30, (0.75, t + 0.502, 0.12), rot=rot_x(-math.pi / 2.0))
    for s in (-1.0, 1.0):
        st.add_box("bone", (0.03, 0.56, 0.08), (0.75 + s * 0.055, t + 0.50 + 0.28, -0.15))
    st.add_cylinder("bronze", 0.012, 0.012, 0.15, n_seg=8, axis="x", center=(0.75, 1.10, -0.15))

    beam = MultiMatMeshBuilder("Mesh_TrainBalance", mats)
    beam.add_cylinder("bronze", 0.012, 0.012, 0.06, n_seg=8, axis="z")
    beam.add_box("bronze", (1.0, 0.035, 0.03), (0.0, -0.032, 0.0))
    for sx in (-0.45, 0.45):
        for dz in (-0.08, 0.08):
            beam.add_tube_between("bronze", (sx, -0.045, 0.0), (sx, -0.38, dz), 0.005, 0.005, n_seg=5)
            beam.add_tube_between("bronze", (sx, -0.045, 0.0), (sx + dz, -0.38, 0.0), 0.005, 0.005, n_seg=5)
        beam.add_cylinder("bronze", 0.14, 0.12, 0.035, n_seg=14, center=(sx, -0.395, 0.0))
        beam.add_cylinder("hide", 0.12, 0.12, 0.01, n_seg=14, center=(sx, -0.374, 0.0))
    for g in range(3):
        beam.add_sphere("gold", 0.028, center=(-0.45 + 0.04 * (g - 1), -0.355, 0.02 * (g - 1)), scale_xyz=(1.2, 0.7, 1.0))
    beam.add_cylinder("basalt", 0.05, 0.05, 0.06, n_seg=10, center=(0.45, -0.345, 0.0))

    stylus = MultiMatMeshBuilder("Mesh_TallyStylus", mats)
    stylus.add_cylinder("bone", 0.025, 0.025, 0.07, n_seg=10, axis="x")
    stylus.add_tube_between("bone", (0.0, -0.01, 0.01), (0.0, -0.26, 0.28), 0.018, 0.015, n_seg=8)
    stylus.add_tube_between("bronze", (0.0, -0.26, 0.28), (0.0, -0.33, 0.34), 0.012, 0.004, n_seg=8)

    return ("BF-13", sid, SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_TrainBalanceBeam", translation=(-0.55, 1.70, 0.0), visual=beam),
        SceneNodeSpec(name="Pivot_StylusArm", translation=(0.75, 1.10, -0.15), visual=stylus),
    ] + _op_children(sid, (0.45, 0.0, 1.25), (3.0, 2.43, 2.2))))


def st_ifr_clutch_hatchery(mats) -> Station:
    """BF-14: the Clutch yard: warm sand, a mud-brick wall, six egg pits ringed with salt stones and flagged with
    crimson rags, a riddle for the warm sand and the orange sail boomed over the back half."""
    sid = "bdt_ifr_clutch_hatchery_court_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    t = _slab(st, "warm_sand", 3.0, 2.2, 0.12)
    st.add_box("mudbrick", (2.8, 0.9, 0.30), (0.0, t + 0.45, -0.90))
    st.add_quad_panel("plaque_ifr", 0.50, 0.50, (0.85, t + 0.50, -0.748))
    for i, (x, z) in enumerate([(x, z) for z in (-0.40, 0.20) for x in (-0.95, -0.40, 0.15)]):
        for k in range(9):
            a = k * TAU / 9.0
            st.add_sphere("salt_stone", 0.045, center=(x + 0.21 * math.cos(a), t + 0.02, z + 0.21 * math.sin(a)), n_seg=7, n_rings=4, scale_xyz=(1.0, 0.7, 1.0))
        for k in range(3):
            a = k * TAU / 3.0 + i
            st.add_sphere("eggshell", 0.07, center=(x + 0.08 * math.cos(a), t + 0.025, z + 0.08 * math.sin(a)), n_seg=10, n_rings=6, scale_xyz=(0.8, 1.0, 0.8))
        st.add_cylinder("poplar", 0.01, 0.01, 0.50, n_seg=6, center=(x + 0.24, t + 0.25, z - 0.12))
        st.add_box("abysslac", (0.12, 0.08, 0.006), (x + 0.30, t + 0.44, z - 0.12))
    # riddle trestles and rails
    for z in (-0.45, 0.45):
        st.add_box("mudbrick", (0.56, 0.56, 0.10), (0.95, t + 0.28, z))
    for x in (0.73, 1.17):
        st.add_box("poplar", (0.05, 0.04, 1.10), (x, t + 0.58, 0.0))
    # the egg-sitter's stool
    st.add_cylinder("abysslac", 0.16, 0.16, 0.04, n_seg=12, center=(-0.40, t + 0.42, 0.75))
    for k in range(3):
        a = k * TAU / 3.0
        st.add_tube_between("poplar", (-0.40 + 0.12 * math.cos(a), t, 0.75 + 0.12 * math.sin(a)), (-0.40, t + 0.40, 0.75), 0.018, 0.018, n_seg=5)
    # the sail mast
    _pole(st, "poplar", -1.25, -0.55, t, 2.40, 0.06)

    riddle = MultiMatMeshBuilder("Mesh_SandRiddle", mats)
    riddle.add_box("poplar", (0.52, 0.08, 0.60), (0.0, 0.05, 0.0))
    riddle.add_box("net", (0.46, 0.012, 0.54), (0.0, 0.095, 0.0))
    riddle.add_sphere("warm_sand", 0.16, center=(0.0, 0.10, 0.0), scale_xyz=(1.3, 0.28, 1.4))
    riddle.add_tube_between("poplar", (0.0, 0.06, 0.30), (0.0, 0.20, 0.46), 0.02, 0.02, n_seg=8)
    riddle.add_tube_between("poplar", (-0.12, 0.20, 0.46), (0.12, 0.20, 0.46), 0.018, 0.018, n_seg=8)

    sail = MultiMatMeshBuilder("Mesh_OrangeSail", mats)
    sail.add_cylinder("abysslac", 0.09, 0.09, 0.12, n_seg=12)
    sail.add_tube_between("poplar", (0.08, 0.0, 0.0), (1.70, 0.0, 0.0), 0.035, 0.025, n_seg=8)
    sail.add_quad_panel("orange_sail", 1.40, 0.80, (0.95, -0.42, 0.0), double_sided=True)
    for x in (0.30, 0.95, 1.60):
        sail.add_tube_between("rope", (x, -0.01, 0.0), (x, -0.03, 0.0), 0.01, 0.01, n_seg=5)

    return ("BF-14", sid, SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_WarmSandRiddleShaker", translation=(0.95, t + 0.62, 0.0), visual=riddle),
        SceneNodeSpec(name="Pivot_SailBoomJib", translation=(-1.25, 2.20, -0.55), visual=sail),
    ] + _op_children(sid, (0.95, 0.0, 1.05), (3.0, 2.4, 2.2))))


def st_fdy_court_of_torque(mats) -> Station:
    """BF-16: the Court of Torque's chancery: a bronze seal press stamping the receipts of the Register of the
    Robbed on a lime-rendered brick bed, the verdigris seal on the wall behind."""
    sid = "bdt_fdy_court_of_torque_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    t = _slab(st, "pale_brick", 2.8, 1.9)
    st.add_box("lime", (1.0, 0.48, 0.60), (0.0, t + 0.24, -0.10))               # press bed, top y = 0.62
    for x in (-0.40, 0.40):
        st.add_box("bronze", (0.12, 0.88, 0.16), (x, 0.62 + 0.44, -0.10))
    st.add_box("bronze", (0.92, 0.16, 0.20), (0.0, 1.58, -0.10))
    st.add_cylinder("bronze", 0.07, 0.07, 0.03, n_seg=12, center=(0.0, 1.675, -0.10))
    # wall with the verdigris seal and the register lectern
    st.add_box("pale_brick", (2.6, 1.9, 0.24), (0.0, t + 0.95, -0.80))
    st.add_box("lime", (1.2, 1.0, 0.02), (0.0, 1.45, -0.67))
    st.add_quad_panel("plaque_fdy", 0.9, 0.9, (0.0, 1.45, -0.659))
    st.add_box("pale_brick", (0.50, 0.86, 0.40), (1.0, t + 0.43, -0.05))
    st.add_box("oak", (0.56, 0.05, 0.46), (1.0, t + 0.90, -0.05), rot=rot_x(-0.25))
    st.add_box("lime", (0.44, 0.05, 0.32), (1.0, t + 0.94, -0.04), rot=rot_x(-0.25))
    st.add_box("pale_brick", (0.50, 0.40, 0.40), (-1.0, t + 0.20, -0.05))
    for k in range(5):
        st.add_box("lime", (0.20, 0.006, 0.14), (-1.0 + 0.01 * k, t + 0.403 + 0.006 * k, -0.05 + 0.005 * k))

    screw = MultiMatMeshBuilder("Mesh_SealPressScrew", mats)
    screw.add_cylinder("bronze", 0.04, 0.04, 0.96, n_seg=12, center=(0.0, 0.48, 0.0))
    for k in range(10):
        screw.add_torus("bronze", 0.042, 0.008, n_maj=12, n_min=4, offset=(0.0, 0.08 + k * 0.05, 0.0))
    screw.add_box("verdigris", (0.36, 0.10, 0.30), (0.0, -0.05, 0.0))
    screw.add_cylinder("bronze", 0.06, 0.06, 0.08, n_seg=12, center=(0.0, 0.94, 0.0))
    screw.add_cylinder("bronze", 0.025, 0.025, 0.80, n_seg=8, axis="x", center=(0.0, 0.94, 0.0))
    for s in (-1.0, 1.0):
        screw.add_sphere("bronze", 0.04, center=(s * 0.42, 0.94, 0.0))

    tray = MultiMatMeshBuilder("Mesh_ReceiptTray", mats)
    tray.add_box("bronze", (0.40, 0.03, 0.34), (0.0, 0.015, 0.0))
    for k in range(4):
        tray.add_box("lime", (0.20, 0.006, 0.14), (0.01 * k - 0.02, 0.034 + 0.006 * k, 0.004 * k))
    tray.add_box("bronze", (0.06, 0.03, 0.10), (0.0, 0.03, 0.19))

    return ("BF-16", sid, SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_SealPlatenScrew", translation=(0.0, 0.96, -0.10), visual=screw),
        SceneNodeSpec(name="Pivot_Tray", translation=(0.0, 0.64, -0.05), visual=tray),
    ] + _op_children(sid, (0.0, 0.0, 0.90), (2.8, 2.0, 1.9))))


def st_khv_shade_drum(mats) -> Station:
    """BF-17: Ashkara's court: the queen's shade drum beaten from a hinged arm, the twin-spear finial with one spear
    broken, and the nitre leaching vat with its dip basket."""
    sid = "bdt_khv_shade_drum_court_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    t = _slab(st, "packed_earth", 2.8, 2.0, 0.12)
    for x in (-1.20, 1.20):
        for z in (-0.80, 0.80):
            _pole(st, "poplar", x, z, t, 2.35, 0.05)
    st.add_box("goathair", (2.5, 0.03, 1.7), (0.0, 2.365, 0.0))
    # the drum in its cradle, heads facing +z / -z
    st.add_cylinder("oak", 0.42, 0.42, 0.40, n_seg=22, axis="z", center=(-0.45, 0.80, -0.30), cap_bot=False, cap_top=False)
    for zz in (-0.10, -0.50):
        st.add_cylinder("hide", 0.425, 0.425, 0.012, n_seg=22, axis="z", center=(-0.45, 0.80, zz))
        st.add_torus("rope", 0.425, 0.014, n_maj=22, n_min=5, axis="z", offset=(-0.45, 0.80, zz))
    for dx in (-0.28, 0.28):
        st.add_box("oak", (0.10, 0.40, 0.42), (-0.45 + dx, 0.32, -0.30))
    # the beater's post, bracket and cheeks
    _post(st, "oak", -0.45, 0.57, t, 1.58, 0.10)
    st.add_box("oak", (0.16, 0.08, 0.24), (-0.45, 1.54, 0.50))
    for s in (-1.0, 1.0):
        st.add_box("oak", (0.025, 0.14, 0.08), (-0.45 + s * 0.055, 1.47, 0.42))
    st.add_cylinder("bronze", 0.012, 0.012, 0.14, n_seg=8, axis="x", center=(-0.45, 1.45, 0.42))
    # twin-spear finial standard (one spear broken) and the hide with the halved mark
    _pole(st, "oak", 0.15, -0.75, t, 1.95, 0.04)
    st.add_box("bronze", (0.30, 0.04, 0.04), (0.15, 1.93, -0.75))
    st.add_cylinder("oak", 0.018, 0.018, 0.30, n_seg=6, center=(0.03, 2.10, -0.75))
    st.add_lathe("bronze", [(0.0, 0.0), (0.035, 0.03), (0.0, 0.10)], n_seg=8, offset=(0.03, 2.24, -0.75))
    st.add_cylinder("oak", 0.018, 0.018, 0.14, n_seg=6, center=(0.27, 2.02, -0.75))
    st.add_quad_panel("plaque_khv", 0.50, 0.70, (0.15, 1.40, -0.708))
    # nitre leaching vat and the gallows over it
    st.add_lathe("fireclay", [(0.0, 0.0), (0.40, 0.0), (0.42, 0.60), (0.36, 0.60), (0.34, 0.18), (0.0, 0.18)], n_seg=18,
                 offset=(0.75, t, -0.15))
    st.add_cylinder("brine", 0.345, 0.345, 0.01, n_seg=18, center=(0.75, t + 0.40, -0.15))
    _post(st, "oak", 1.25, -0.15, t, 2.02, 0.10)
    st.add_box("oak", (0.64, 0.10, 0.10), (0.98, 1.97, -0.15))
    st.add_box("oak", (0.10, 0.10, 0.10), (0.75, 1.87, -0.15))
    st.add_cylinder("bronze", 0.04, 0.04, 0.11, n_seg=10, axis="z", center=(0.75, 1.86, -0.15))

    beater = MultiMatMeshBuilder("Mesh_DrumBeater", mats)
    beater.add_cylinder("oak", 0.03, 0.03, 0.05, n_seg=8, axis="x")
    beater.add_tube_between("oak", (0.0, -0.01, -0.01), (0.0, -0.45, -0.30), 0.022, 0.020, n_seg=8)
    beater.add_sphere("hide", 0.06, center=(0.0, -0.47, -0.31))

    basket = MultiMatMeshBuilder("Mesh_NitreBasket", mats)
    basket.add_tube_between("rope", (0.0, 0.0, 0.0), (0.0, 0.79, 0.0), 0.012, 0.012, n_seg=6)
    for k in range(3):
        a = k * TAU / 3.0
        basket.add_tube_between("rope", (0.0, 0.02, 0.0), (0.17 * math.cos(a), -0.02, 0.17 * math.sin(a)), 0.006, 0.006, n_seg=5)
    basket.add_lathe("wicker", [(0.18, -0.02), (0.16, -0.16), (0.10, -0.24), (0.0, -0.25)], n_seg=14)

    return ("BF-17", sid, SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_BeaterArm", translation=(-0.45, 1.45, 0.42), visual=beater),
        SceneNodeSpec(name="Pivot_NitreDipBasket", translation=(0.75, 1.05, -0.15), visual=basket),
    ] + _op_children(sid, (-0.45, 0.0, 1.10), (2.8, 2.4, 2.0))))


def st_kr_chart_house(mats) -> Station:
    """PF-02: Kapitan Manu'a's chart house: stick charts of split cane and cowries (a black shell for each wreck)
    under a low thatch, the white-moon shield, and the lantaka on its swivel."""
    sid = "bdt_kr_chart_house_court_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    t = _slab(st, "deck", 2.8, 2.0, 0.16)
    for x in (-1.25, 1.25):
        for z in (-0.85, 0.85):
            _pole(st, "mangrove", x, z, t, 2.10, 0.06)
    for z in (-0.85, 0.85):
        st.add_box("bamboo", (2.62, 0.10, 0.10), (0.0, 2.15, z))
    for x in (-1.25, 1.25):
        st.add_box("bamboo", (0.10, 0.10, 1.80), (x, 2.15, 0.0))
    st.add_lathe("thatch", [(1.75, 0.0), (0.05, 0.50), (0.0, 0.51)], n_seg=4, smooth_radial=False, theta0=math.pi / 4.0,
                 theta1=math.pi / 4.0 + TAU, offset=(0.0, 2.20, 0.0))
    # the chart table with a stick chart
    st.add_box("mangrove", (1.20, 0.06, 0.80), (-0.40, 0.86, 0.0))
    for dx in (-0.52, 0.52):
        for dz in (-0.34, 0.34):
            _post(st, "mangrove", -0.40 + dx, dz, t, 0.83, 0.06)
    for k in range(5):
        st.add_cylinder("cane", 0.006, 0.006, 0.70, n_seg=5, axis="x", center=(-0.40, 0.896, -0.26 + 0.13 * k))
        st.add_cylinder("cane", 0.006, 0.006, 0.60, n_seg=5, axis="z", center=(-0.70 + 0.15 * k, 0.902, 0.0))
    for k in range(7):
        st.add_sphere("shell" if k != 4 else "yakhair", 0.018, center=(-0.70 + 0.10 * k, 0.915, -0.26 + 0.09 * ((k * 3) % 6)),
                      scale_xyz=(1.2, 0.6, 0.8))
    # the white-moon shield on the back-left post
    st.add_box("deck", (0.40, 1.00, 0.04), (-1.25, 1.25, -0.77))
    st.add_quad_panel("plaque_kr", 0.38, 0.96, (-1.25, 1.25, -0.749))
    # the swivel post
    _pole(st, "mangrove", 0.85, 0.25, t, 1.00, 0.07)
    st.add_cylinder("bronze", 0.09, 0.09, 0.04, n_seg=12, center=(0.85, 1.00, 0.25))

    gun = MultiMatMeshBuilder("Mesh_Lantaka", mats)
    gun.add_cylinder("bronze", 0.035, 0.035, 0.12, n_seg=10, center=(0.0, 0.0, 0.0))
    gun.add_box("bronze", (0.30, 0.03, 0.05), (0.0, 0.07, 0.0))
    for s in (-1.0, 1.0):
        gun.add_box("bronze", (0.03, 0.16, 0.05), (s * 0.135, 0.15, 0.0))
    gun.add_cylinder("bronze", 0.015, 0.015, 0.30, n_seg=8, axis="x", center=(0.0, 0.22, 0.0))
    gun.add_lathe("bronze", [(0.0, 0.40), (0.07, 0.40), (0.075, 0.30), (0.06, -0.10), (0.05, -0.40), (0.065, -0.45), (0.035, -0.45),
                             (0.035, -0.20)], n_seg=14, axis="z", offset=(0.0, 0.22, -0.05))
    gun.add_tube_between("mangrove", (0.0, 0.22, 0.35), (0.0, 0.18, 0.62), 0.022, 0.018, n_seg=6)

    chart = MultiMatMeshBuilder("Mesh_HungStickChart", mats)
    chart.add_box("bamboo", (0.10, 0.04, 0.05), (0.0, 0.0, 0.0))
    for dx in (-0.22, 0.22):
        chart.add_tube_between("rope", (0.0, -0.01, 0.0), (dx, -0.30, 0.0), 0.005, 0.005, n_seg=4)
    for k in range(5):
        chart.add_cylinder("cane", 0.007, 0.007, 0.60, n_seg=5, axis="x", center=(0.0, -0.30 - 0.15 * k, 0.0))
        chart.add_cylinder("cane", 0.007, 0.007, 0.60, n_seg=5, center=(-0.30 + 0.15 * k, -0.60, 0.0))
    for k in range(6):
        chart.add_sphere("shell" if k != 2 else "yakhair", 0.02, center=(-0.24 + 0.10 * k, -0.40 - 0.07 * ((k * 2) % 5), 0.01),
                         scale_xyz=(1.0, 1.2, 0.6))

    return ("PF-02", sid, SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_LantakaAzimuth", translation=(0.85, 1.08, 0.25), visual=gun),
        SceneNodeSpec(name="Pivot_ChartBasketSway", translation=(-0.40, 2.08, -0.85), visual=chart),
    ] + _op_children(sid, (0.85, 0.0, 1.05), (2.8, 2.71, 2.0))))


def st_lr_oar_tenth(mats) -> Station:
    """PF-07: the Oar-King's oar-tenth weighed on a bronze steelyard under a tarred gallows, the net reel on its
    trestles, the white fir over the bronze oar on lye-grey. No iron: the lake eats it."""
    sid = "bdt_lr_oar_tenth_court_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    t = _slab(st, "lye_plank", 2.8, 2.0)
    for x in (-1.25, 0.15):
        _post(st, "tarred", x, -0.20, t, 2.26, 0.14)
    st.add_box("tarred", (1.62, 0.12, 0.16), (-0.55, 2.20, -0.20))
    for s in (-1.0, 1.0):
        st.add_box("bronze", (0.10, 0.20, 0.03), (-0.55, 2.04, -0.20 + s * 0.05))
    st.add_cylinder("bronze", 0.012, 0.012, 0.16, n_seg=8, axis="z", center=(-0.55, 1.98, -0.20))
    st.add_box("lye_plank", (0.46, 0.66, 0.03), (0.15, 1.30, -0.115))
    st.add_quad_panel("plaque_lr", 0.42, 0.62, (0.15, 1.30, -0.098))
    # the bronze oar-blade nailed to the left post
    st.add_box("bronze", (0.04, 0.60, 0.16), (-1.34, 1.30, -0.20))
    # net reel trestles
    _cheeks_x(st, "tarred", (0.62, 1.38), t, 0.72, 0.35, d=0.30, w=0.08)
    for x in (0.62, 1.38):
        st.add_box("tarred", (0.12, 0.06, 0.50), (x, t + 0.03, 0.35))
    # basalt ballast and a season-notch post
    st.add_rock_boulder("basalt_rough", (0.22, 0.14, 0.20), t, cx=-0.90, cz=0.65, seed=3)
    _post(st, "lye_plank", -1.25, 0.75, t, 1.20, 0.10)

    yard = MultiMatMeshBuilder("Mesh_OarTenthSteelyard", mats)
    yard.add_cylinder("bronze", 0.012, 0.012, 0.06, n_seg=8, axis="z")
    yard.add_box("bronze", (0.85, 0.035, 0.03), (0.125, -0.035, 0.0))
    yard.add_tube_between("bronze", (-0.25, -0.05, 0.0), (-0.25, -0.30, 0.0), 0.007, 0.007, n_seg=5)
    yard.add_torus("bronze", 0.03, 0.008, n_maj=10, n_min=5, axis="z", offset=(-0.25, -0.32, 0.0))
    yard.add_sphere("net", 0.12, center=(-0.25, -0.46, 0.0), scale_xyz=(1.0, 1.1, 0.9))
    yard.add_tube_between("bronze", (0.45, -0.05, 0.0), (0.45, -0.12, 0.0), 0.006, 0.006, n_seg=5)
    yard.add_cylinder("bronze", 0.045, 0.05, 0.08, n_seg=12, center=(0.45, -0.16, 0.0))

    reel = MultiMatMeshBuilder("Mesh_NetReel", mats)
    reel.add_cylinder("bronze", 0.03, 0.03, 0.92, n_seg=10, axis="x", center=(0.04, 0.0, 0.0))
    reel.add_cylinder("tarred", 0.16, 0.16, 0.54, n_seg=16, axis="x")
    reel.add_cylinder("net", 0.22, 0.22, 0.48, n_seg=18, axis="x")
    for s in (-1.0, 1.0):
        reel.add_cylinder("tarred", 0.28, 0.28, 0.025, n_seg=20, axis="x", center=(s * 0.28, 0.0, 0.0))
    reel.add_box("tarred", (0.03, 0.22, 0.05), (0.47, -0.09, 0.0))
    reel.add_cylinder("tarred", 0.02, 0.02, 0.12, n_seg=8, axis="x", center=(0.54, -0.18, 0.0))

    return ("PF-07", sid, SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_TenthSteelyardBalanceBeam", translation=(-0.55, 1.98, -0.20), visual=yard),
        SceneNodeSpec(name="Pivot_NetReelDrum", translation=(1.00, 0.72, 0.35), visual=reel),
    ] + _op_children(sid, (0.20, 0.0, 1.15), (2.8, 2.3, 2.0))))


def st_bw_thing_ring(mats) -> Station:
    """PF-08: the Thing on the sandbar: nine posts round the Lake-Speaker's basalt seat, the oar laid across the hung
    net, a basalt ballast stone on a gallows and the windlass that hauls the boats."""
    sid = "bdt_bw_thing_ring_court_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    t = _slab(st, "warm_sand", 3.0, 2.2, 0.12)
    ring = []
    for k in range(9):
        a = math.radians(200.0 + k * 17.5)
        x, z = 1.0 * math.cos(a), 0.10 + 1.0 * math.sin(a)
        ring.append((x, z))
        _pole(st, "poplar", x, z, t, 1.50 + 0.08 * (k % 3), 0.06)
    st.add_box("basalt_rough", (0.62, 0.42, 0.46), (0.0, t + 0.21, -0.42))
    st.add_box("basalt_rough", (0.62, 0.50, 0.12), (0.0, t + 0.67, -0.62))
    # the hung net between the two middle-back posts and the oar across it
    (xa, za), (xb, zb) = ring[3], ring[5]
    st.add_tube_between("rope", (xa, 1.40, za), (xb, 1.40, zb), 0.012, 0.012, n_seg=6)
    st.add_quad_panel("net", abs(xb - xa) - 0.10, 0.85, (0.5 * (xa + xb), 0.97, 0.5 * (za + zb) + 0.015), double_sided=True)
    st.add_tube_between("oak", (xa - 0.25, 1.46, za + 0.04), (xb + 0.25, 1.46, zb + 0.04), 0.025, 0.025, n_seg=8)
    st.add_box("oak", (0.42, 0.14, 0.025), (xb + 0.42, 1.46, zb + 0.04))
    # ballast gallows
    _post(st, "poplar", -1.25, 0.55, t, 2.05, 0.12)
    st.add_box("poplar", (0.66, 0.10, 0.10), (-0.97, 2.00, 0.55))
    st.add_box("poplar", (0.10, 0.10, 0.10), (-0.75, 1.90, 0.55))
    st.add_cylinder("tarred", 0.04, 0.04, 0.11, n_seg=10, axis="z", center=(-0.75, 1.89, 0.55))
    # windlass cheeks
    _cheeks_x(st, "poplar", (0.55, 1.25), t, 0.62, 0.55, d=0.26, w=0.08)
    for x in (0.55, 1.25):
        st.add_box("poplar", (0.12, 0.06, 0.46), (x, t + 0.03, 0.55))

    stone = MultiMatMeshBuilder("Mesh_BallastStone", mats)
    stone.add_tube_between("rope", (0.0, 0.0, 0.0), (0.0, 0.84, 0.0), 0.014, 0.014, n_seg=6)
    for k in range(3):
        a = k * TAU / 3.0
        stone.add_tube_between("rope", (0.0, 0.02, 0.0), (0.14 * math.cos(a), -0.12, 0.14 * math.sin(a)), 0.008, 0.008, n_seg=5)
    stone.add_rock_boulder("basalt_rough", (0.18, 0.13, 0.16), -0.40, seed=5)

    drum = MultiMatMeshBuilder("Mesh_BoatWindlass", mats)
    drum.add_cylinder("oak", 0.03, 0.03, 0.92, n_seg=10, axis="x", center=(0.03, 0.0, 0.0))
    drum.add_cylinder("poplar", 0.15, 0.15, 0.50, n_seg=14, axis="x")
    drum.add_cylinder("rope", 0.175, 0.175, 0.38, n_seg=16, axis="x")
    for s in (-1.0, 1.0):
        drum.add_cylinder("poplar", 0.22, 0.22, 0.03, n_seg=16, axis="x", center=(s * 0.25, 0.0, 0.0))
    for k in range(4):
        a = k * TAU / 4.0
        drum.add_tube_between("oak", (0.47, 0.0, 0.0), (0.47, 0.30 * math.cos(a), 0.30 * math.sin(a)), 0.018, 0.016, n_seg=6)

    return ("PF-08", sid, SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_BallastCounterweightBlock", translation=(-0.75, 1.00, 0.55), visual=stone),
        SceneNodeSpec(name="Pivot_BallastWindlassDrum", translation=(0.90, 0.62, 0.55), visual=drum),
    ] + _op_children(sid, (0.90, 0.0, 1.20), (3.0, 2.1, 2.2))))


BUILDERS = [
    st_rv_arrears_wall, st_sth_sluice_wheel, st_ge_cullet_quern, st_ts_dead_cell, st_fg_boast, st_xb_backward_wheel,
    st_ddv_hand_rock, st_lf_tally_bone, st_ifr_clutch_hatchery, st_fdy_court_of_torque, st_khv_shade_drum,
    st_kr_chart_house, st_lr_oar_tenth, st_bw_thing_ring,
]


def main() -> None:
    only = set(sys.argv[1:])
    print("=== Building 14 outlaw boss court hero stations (W6 part 1) ===")
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    mats = build_materials()
    fails = []
    for idx, fn in enumerate(BUILDERS, 1):
        band, sid, root = fn(mats)
        if only and sid not in only and band not in only:
            continue
        try:
            joint_gap, min_clr = audit_station_16_phases_connected(sid, root)
        except AssertionError as e:
            fails.append(sid)
            print(f"  [FAIL {idx:2d}/14] {sid}: {e}")
            continue
        out_p = OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(out_p, sid, [root], mats, "build_outlaw_court_stations.py")
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]} != 0"
        assert_glb_100pct_pbr(out_p)
        pivs = ",".join(c.name for c in root.children if c.name.startswith("Pivot_"))
        print(f"  [{idx:2d}/14] {band} {sid:<38} | {tris:5d} tris | {span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | "
              f"joint_gap={joint_gap * 100.0:4.1f} cm | sweep_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:6.0f} KB | {pivs}")
    assert not fails, f"audit failures: {fails}"
    print("[OK] outlaw court stations exported: 1K PBR, min_y 0, 16-phase joint and sweep audit passed")


if __name__ == "__main__":
    main()
