"""Parametric Tailoring DSL (`PyGarment` OOP panels/seams + `FreeSewing`-style body-measurement blocks)
bridged directly to `MeshTailor` (`garment_core.js`) PBD draping and Krator's `.mhclo` morph/cross-sex compiler.

License: Clean-room MIT-compatible implementation for Krator (`core/charactermodels/tools/`).
"""
from dataclasses import dataclass, field
import math
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np


@dataclass
class BodyMeasurements:
    """Standard tailoring measurements extracted directly from an MPFB2 (`hm08`) body mesh & rig (in meters)."""
    height: float
    neck_y: float
    shoulder_y: float
    bust_y: float
    waist_y: float
    hip_y: float
    knee_y: float
    ankle_y: float
    shoulder_width: float
    shoulder_slope_rad: float
    neck_circ: float
    chest_circ: float
    waist_circ: float
    hip_circ: float
    bicep_circ: float
    wrist_circ: float
    arm_length: float


def _slice_perimeter(V_gl: np.ndarray, y_level: float, band: float = 0.018, trunk_mask: Optional[np.ndarray] = None) -> float:
    """Estimate horizontal trunk cross-section perimeter at `y_level` via 2D convex-hull perimeter in `(X, Z)`."""
    pts = V_gl[trunk_mask] if trunk_mask is not None else V_gl
    sl = pts[np.abs(pts[:, 1] - y_level) <= band]
    if len(sl) < 8:
        sl = pts[np.abs(pts[:, 1] - y_level) <= band * 2.5]
    if len(sl) < 4:
        return 0.90
    xz = sl[:, [0, 2]]
    ctr = xz.mean(axis=0)
    ang = np.arctan2(xz[:, 1] - ctr[1], xz[:, 0] - ctr[0])
    n_bins = 36
    bins = np.linspace(-math.pi, math.pi, n_bins + 1)
    ring = []
    for bi in range(n_bins):
        m = (ang >= bins[bi]) & (ang < bins[bi + 1])
        if m.any():
            sub = xz[m]
            r = np.linalg.norm(sub - ctr, axis=1)
            ring.append(sub[int(np.argmax(r))])
    if len(ring) < 6:
        return 0.90
    R = np.asarray(ring, dtype=np.float64)
    diffs = np.roll(R, -1, axis=0) - R
    return float(np.linalg.norm(diffs, axis=1).sum())


def measure_mpfb_body(V_gl: np.ndarray, jpos_map: Dict[str, Sequence[float]], trunk_mask: Optional[np.ndarray] = None) -> BodyMeasurements:
    """Extract real anatomical tailoring measurements (`FreeSewing` block inputs) directly from `BP_GL` and `RIG`."""
    V_f = np.asarray(V_gl, dtype=np.float64)
    height = float(V_f[:, 1].max() - V_f[:, 1].min())
    neck_y = float(jpos_map["Neck"][1])
    l_arm = np.asarray(jpos_map["LeftArm"], dtype=np.float64)
    r_arm = np.asarray(jpos_map["RightArm"], dtype=np.float64)
    l_fore = np.asarray(jpos_map["LeftForeArm"], dtype=np.float64)
    l_hand = np.asarray(jpos_map["LeftHand"], dtype=np.float64)

    shoulder_y = float(0.5 * (l_arm[1] + r_arm[1]))
    shoulder_w = float(abs(l_arm[0] - r_arm[0]))
    dy_sh = max(0.015, neck_y - shoulder_y)
    dx_sh = max(0.08, 0.5 * shoulder_w - 0.055)
    sh_slope = math.atan2(dy_sh, dx_sh)

    bust_y = float(jpos_map["Spine2"][1]) + 0.035
    waist_y = float(jpos_map["Spine"][1]) + 0.025
    hip_y = float(jpos_map["Hips"][1]) - 0.015
    knee_y = float(jpos_map["LeftLeg"][1])
    ankle_y = float(jpos_map["LeftFoot"][1])

    chest_c = _slice_perimeter(V_f, bust_y, 0.020, trunk_mask)
    waist_c = _slice_perimeter(V_f, waist_y, 0.020, trunk_mask)
    hip_c = _slice_perimeter(V_f, hip_y, 0.020, trunk_mask)
    neck_c = max(0.34, min(0.46, _slice_perimeter(V_f, neck_y - 0.01, 0.016, trunk_mask)))

    arm_len = float(np.linalg.norm(l_fore - l_arm) + np.linalg.norm(l_hand - l_fore))
    return BodyMeasurements(
        height=height,
        neck_y=neck_y,
        shoulder_y=shoulder_y,
        bust_y=bust_y,
        waist_y=waist_y,
        hip_y=hip_y,
        knee_y=knee_y,
        ankle_y=ankle_y,
        shoulder_width=shoulder_w,
        shoulder_slope_rad=sh_slope,
        neck_circ=neck_c,
        chest_circ=chest_c,
        waist_circ=waist_c,
        hip_circ=hip_c,
        bicep_circ=max(0.28, 0.33 * chest_c),
        wrist_circ=max(0.16, 0.18 * chest_c),
        arm_length=arm_len,
    )


@dataclass
class EdgeSpec:
    """Single boundary segment of a 2D sewing panel (`PyGarment` `Edge` abstraction)."""
    kind: str
    points: List[Tuple[float, float]]
    is_seam: bool = False
    dart_depth: float = 0.0


@dataclass
class SewingPanel:
    """Parametric 2D flat pattern panel (`PyGarment` `Panel` abstraction)."""
    name: str
    edges: List[EdgeSpec] = field(default_factory=list)

    def to_svg_path(self, scale: float = 320.0, ox: float = 200.0, oy: float = 480.0) -> str:
        cmds = []
        first = True
        for e in self.edges:
            for x, y in e.points[:-1]:
                sx = ox + x * scale
                sy = oy - y * scale
                cmds.append(f"{'M' if first else 'L'}{sx:.1f},{sy:.1f}")
                first = False
        cmds.append("Z")
        return " ".join(cmds)


@dataclass
class TailoredBlockSpec:
    """High-level garment style parameters driving a measurement-graded block (`FreeSewing` + `PyGarment` style)."""
    style_id: str = "xanadu_scholar_kaftan"
    chest_ease: float = 0.10
    waist_ease: float = 0.10
    hip_ease: float = 0.20
    hem_flare: float = 0.14
    hem_drop_ratio: float = 0.50  # 0 = hip, 1 = ankle (0.50 = knee-to-mid-calf tailored kaftan)
    sleeve_span_ratio: float = 0.42  # fraction of arm length (clean elbow-length tailored sleeve)
    cuff_half_width: float = 0.108
    neck_drop: float = 0.046
    neck_half_width: float = 0.064
    waist_dart_intake: float = 0.022


def draft_tailored_kaftan_block(m: BodyMeasurements, spec: Optional[TailoredBlockSpec] = None) -> Dict[str, Any]:
    """Draft a measurement-graded 2-panel tailored surcoat/kaftan block and emit both:
    - `meshtailor_m`: direct input record for `MeshTailor` `GarmentCore.tunicOutline` / `dress` PBD solver,
    - `panels`: explicit 2D `PyGarment`-style `SewingPanel` geometry + waist dart markers for 2D/SVG inspection.
    """
    if spec is None:
        spec = TailoredBlockSpec()

    # Quarter-girth -> flat half-panel widths (`FreeSewing` Brian/Simon block equations + ease + dart intake)
    w_chest = 0.25 * (m.chest_circ + spec.chest_ease) + 0.010
    w_waist = 0.25 * (m.waist_circ + spec.waist_ease) + 0.010 - 0.5 * spec.waist_dart_intake
    w_hip = 0.25 * (m.hip_circ + spec.hip_ease) + 0.016
    hem_y = m.hip_y * (1.0 - spec.hem_drop_ratio) + m.ankle_y * spec.hem_drop_ratio
    w_hem = w_hip + spec.hem_flare

    armhole_y = m.shoulder_y - 0.115
    # Align shoulder tip with `w_chest` (`sleeve.half` in MeshTailor `dress`) so sleeve tubes wrap smoothly from the deltoid cap!
    sh_half = max(0.5 * m.shoulder_width + 0.012, w_chest)
    slv_reach = sh_half + m.arm_length * spec.sleeve_span_ratio
    sh_tip_y = m.shoulder_y - 0.010
    cuff_top_y = sh_tip_y - 0.035 * spec.sleeve_span_ratio

    top_pts = [
        [round(spec.neck_half_width, 4), round(m.neck_y + 0.010, 4)],
        [round(sh_half, 4), round(sh_tip_y, 4)],
        [round(slv_reach, 4), round(cuff_top_y, 4)],
    ]
    sides_table = [
        [round(armhole_y, 4), round(w_chest, 4)],
        [round(0.5 * (armhole_y + m.waist_y), 4), round(0.5 * (w_chest + w_waist) + 0.004, 4)],
        [round(m.waist_y, 4), round(w_waist, 4)],
        [round(m.hip_y, 4), round(w_hip, 4)],
        [round(0.5 * (m.hip_y + hem_y), 4), round(0.5 * (w_hip + w_hem), 4)],
        [round(hem_y, 4), round(w_hem, 4)],
    ]

    meshtailor_m = {
        "top": top_pts,
        "sides": sides_table,
        "hemY": round(hem_y, 4),
        "armholeY": round(armhole_y, 4),
        "yRef": round(armhole_y, 4),
        "neckDepth": round(spec.neck_drop, 4),
        "sleeve": {"width": round(spec.cuff_half_width, 4)},
    }

    # Build explicit 2D SewingPanel + waist fish-eye dart polygons for pattern inspection & SVG export
    dart_x = 0.46 * w_waist
    dart_half_w = 0.5 * spec.waist_dart_intake
    dart_top_y = m.bust_y - 0.035
    dart_bot_y = m.hip_y + 0.035
    darts_2d = [
        [
            [s * dart_x, dart_top_y],
            [s * (dart_x + dart_half_w), m.waist_y],
            [s * dart_x, dart_bot_y],
            [s * (dart_x - dart_half_w), m.waist_y],
        ]
        for s in (-1.0, 1.0)
    ]

    panel_front = SewingPanel(
        name=f"{spec.style_id}_front",
        edges=[
            EdgeSpec("hem", [(-w_hem, hem_y), (w_hem, hem_y)], is_seam=False),
            EdgeSpec("side_r", [(w_hem, hem_y), (w_hip, m.hip_y), (w_waist, m.waist_y), (w_chest, armhole_y)], is_seam=True),
            EdgeSpec("underarm_r", [(w_chest, armhole_y), (slv_reach, cuff_top_y - spec.cuff_half_width)], is_seam=True),
            EdgeSpec("cuff_r", [(slv_reach, cuff_top_y - spec.cuff_half_width), (slv_reach, cuff_top_y)], is_seam=False),
            EdgeSpec("shoulder_r", [(slv_reach, cuff_top_y), (sh_half, sh_tip_y), (spec.neck_half_width, m.neck_y + 0.008)], is_seam=True),
            EdgeSpec("neck_v", [(spec.neck_half_width, m.neck_y + 0.008), (0.0, m.neck_y - spec.neck_drop), (-spec.neck_half_width, m.neck_y + 0.008)], is_seam=False),
            EdgeSpec("shoulder_l", [(-spec.neck_half_width, m.neck_y + 0.008), (-sh_half, sh_tip_y), (-slv_reach, cuff_top_y)], is_seam=True),
            EdgeSpec("cuff_l", [(-slv_reach, cuff_top_y), (-slv_reach, cuff_top_y - spec.cuff_half_width)], is_seam=False),
            EdgeSpec("underarm_l", [(-slv_reach, cuff_top_y - spec.cuff_half_width), (-w_chest, armhole_y)], is_seam=True),
            EdgeSpec("side_l", [(-w_chest, armhole_y), (-w_waist, m.waist_y), (-w_hip, m.hip_y), (-w_hem, hem_y)], is_seam=True),
        ],
    )

    return {
        "style_id": spec.style_id,
        "measurements": m.__dict__,
        "meshtailor_m": meshtailor_m,
        "darts_2d": darts_2d,
        "front_svg_path": panel_front.to_svg_path(),
    }
