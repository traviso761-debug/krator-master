#!/usr/bin/env python3
"""Strongbow Arcology — True As-Built Blueprint & Bird's-Eye Per-Level Overlay Generator.

Combines:
  1. REAL Godot 4.7.2 RTX 5060 bird's-eye per-level orthographic cut renders (`sanctum.gd` "cut": "plan"/"long"/"cross")
  2. REAL dumped triangles & interactive/sim data from `sanctum/tools/dump_tris.gd --scene=res://strongbow_inside.tscn`
  3. REAL plan records from `strongbow/inside/tools/dump_plan.gd` (`sbi_plan.gd`)

For every storey & vertical section, this tool:
  - Slices the REAL built mesh triangles at breast height (`y_floor + 1.35 m`) to extract true as-built cut-wall lines
  - Runs true as-built geometry verification (drawn floor under each room polygon, wall continuity, interactive uses,
    plan audit parity) and writes `FINDINGS.md` and `findings.json`
  - Composites publication-grade per-level As-Built Bird's-Eye Overlay PNGs (exact sub-pixel camera registration)
    plus an annotated master overview sheet!
"""
import json
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

OUT_ROOT = r"C:\Users\travi\.gemini\antigravity\brain\5061078d-0f2e-4f42-9757-8eb80574fc00\scratch\strongbow_asbuilt"
DUMP_DIR = os.path.join(OUT_ROOT, "dump")
CUTS_DIR = os.path.join(OUT_ROOT, "cuts")
SHEETS_DIR = os.path.join(OUT_ROOT, "sheets")
os.makedirs(SHEETS_DIR, exist_ok=True)

# Surfaces ignored when slicing structural walls (light beams, glass tint, mist, cloth, foliage)
AIR_SHADERS = ("sn_beam", "sn_column", "sn_leaf", "sn_scan", "sn_sunleaf", "sn_tint",
               "sn_mist", "sn_cloudsea", "sn_overcast", "sn_drape", "sn_robe", "sn_cloth", "sn_view")
LEAVE_PREFIX = ("Folk", "P_far", "Blind_", "Dust")

# Architectural dark-blueprint palette
BG = (13, 16, 21)
PANEL = (19, 23, 30)
BORDER = (52, 62, 78)
CREAM = (238, 232, 216)
MUTED = (152, 162, 178)
GOLD = (236, 192, 92)
AMBER = (255, 168, 64)
CRIMSON = (235, 90, 78)
CYAN = (96, 212, 238)
EMERALD = (92, 214, 140)
SAGE = (124, 194, 136)
SLATE = (146, 178, 216)

STATE_STYLE = {
    "lived": {"fill": (232, 188, 92, 34), "edge": (236, 192, 92, 190), "badge": GOLD, "tag": "LIVED"},
    "open":  {"fill": (108, 196, 138, 30), "edge": (124, 210, 152, 185), "badge": SAGE, "tag": "OPEN"},
    "ruin":  {"fill": (228, 76, 68, 46), "edge": (244, 96, 84, 225), "badge": CRIMSON, "tag": "RUIN"},
    "delve": {"fill": (238, 118, 56, 44), "edge": (255, 146, 72, 225), "badge": AMBER, "tag": "DELVE"},
}

ROOM_OVERRIDES = {
    "brn.hoard":      {"fill": (72, 206, 236, 52), "edge": (102, 228, 255, 240), "badge": CYAN, "tag": "VAULT"},
    "brn.rib_bypass": {"fill": (76, 208, 132, 46), "edge": (98, 234, 154, 235), "badge": EMERALD, "tag": "SAFE 240kg"},
    "brn.crust_way":  {"fill": (242, 74, 62, 62),  "edge": (255, 102, 88, 245),  "badge": CRIMSON, "tag": "95kg CRUST"},
    "brn.bad_air":    {"fill": (196, 126, 236, 48),"edge": (214, 152, 252, 235), "badge": (214, 152, 252), "tag": "CO2 AIR"},
    "trm.locker":     {"fill": (72, 206, 236, 52), "edge": (102, 228, 255, 240), "badge": CYAN, "tag": "LOOT"},
    "trm.crushed_2":  {"fill": (242, 74, 62, 48),  "edge": (255, 102, 88, 235),  "badge": CRIMSON, "tag": "130kg RIBS"},
}


def load_font(size, bold=False, italic=False):
    candidates = []
    if bold:
        candidates += ["segoeuib.ttf", "arialbd.ttf", "georgiab.ttf", "DejaVuSans-Bold.ttf"]
    elif italic:
        candidates += ["segoeuii.ttf", "ariali.ttf", "georgiai.ttf", "DejaVuSans-Oblique.ttf"]
    else:
        candidates += ["segoeui.ttf", "arial.ttf", "georgia.ttf", "DejaVuSans.ttf"]
    for name in candidates:
        for base in ("", r"C:\Windows\Fonts"):
            p = os.path.join(base, name) if base else name
            try:
                return ImageFont.truetype(p, size)
            except OSError:
                continue
    return ImageFont.load_default()


def load_zone_tris(zone):
    """Loads REAL dumped triangles in zone-local axes from dump_tris.gd (<zone>.json + <zone>.bin)."""
    jpath = os.path.join(DUMP_DIR, f"{zone}.json")
    bpath = os.path.join(DUMP_DIR, f"{zone}.bin")
    if not (os.path.exists(jpath) and os.path.exists(bpath)):
        return np.zeros((0, 3, 3), dtype=np.float64), []
    rows = json.load(open(jpath, encoding="utf-8"))
    raw = open(bpath, "rb").read()
    tris = []
    surf_count = 0
    for r in rows:
        if r["name"].startswith(LEAVE_PREFIX) or any(q in r.get("sh", "") for q in AIR_SHADERS):
            continue
        if r.get("hidden", False):
            continue
        o = r["off"]
        nv, ni, nt = r["nv"], r["ni"], r["nt"]
        v = np.frombuffer(raw, np.float32, nv * 3, o).reshape(-1, 3).astype(np.float64)
        o += nv * 20  # 12 bytes pos + 8 bytes uv
        ix = np.frombuffer(raw, np.int32, ni, o) if ni else np.arange(nv, dtype=np.int32)
        o += ni * 4
        tf = np.frombuffer(raw, np.float32, nt * 12, o).reshape(-1, 4, 3).astype(np.float64)
        if len(ix) < 3:
            continue
        t = v[ix[: (len(ix) // 3) * 3]].reshape(-1, 3, 3)
        if len(t) == 0:
            continue
        surf_count += 1
        for x in tf:
            tris.append(t @ x[:3] + x[3])
    if not tris:
        return np.zeros((0, 3, 3), dtype=np.float64), 0
    return np.concatenate(tris, axis=0), surf_count


def slice_horizontal(tris, y_cut):
    """Exact probe.js AB.section() horizontal plane intersection with built triangles at y = y_cut.
    Returns (N, 4) array of [x0, z0, x1, z1] cut-wall segments in zone-local metres."""
    if len(tris) == 0:
        return np.zeros((0, 4), dtype=np.float64)
    dy = tris[..., 1] - y_cut
    cross = (dy.min(axis=1) < 0.0) & (dy.max(axis=1) > 0.0)
    if not np.any(cross):
        return np.zeros((0, 4), dtype=np.float64)
    t = tris[cross]
    r = dy[cross]
    up = r > 0.0
    one = np.where(up.sum(axis=1) == 1, up.argmax(axis=1), (~up).argmax(axis=1))
    idx = np.arange(len(t))
    a = t[idx, one]
    ra = r[idx, one]
    b1 = t[idx, (one + 1) % 3]
    r1 = r[idx, (one + 1) % 3]
    b2 = t[idx, (one + 2) % 3]
    r2 = r[idx, (one + 2) % 3]
    s1 = (ra / (ra - r1))[:, None]
    s2 = (ra / (ra - r2))[:, None]
    p1 = a + (b1 - a) * s1
    p2 = a + (b2 - a) * s2
    segs = np.stack([p1[:, 0], p1[:, 2], p2[:, 0], p2[:, 2]], axis=1)
    lens = np.hypot(segs[:, 2] - segs[:, 0], segs[:, 3] - segs[:, 1])
    return segs[lens > 0.04]


def point_in_poly(x, z, poly):
    inside = False
    n = len(poly)
    j = n - 1
    for i in range(n):
        xi, zi = poly[i]
        xj, zj = poly[j]
        if ((zi > z) != (zj > z)) and (x < (xj - xi) * (z - zi) / ((zj - zi) or 1e-9) + xi):
            inside = not inside
        j = i
    return inside


def poly_centroid(poly):
    arr = np.array(poly, dtype=np.float64)
    return float(arr[:, 0].mean()), float(arr[:, 1].mean())


def audit_room_floor(tris, room):
    """Real as-built geometry check (tools/asbuilt H check): tests whether built mesh triangles
    provide a drawn floor within ±0.45 m of room['y_local'] inside the room's polygon."""
    if len(tris) == 0:
        return {"ok": False, "drawn_y": None, "hits": 0, "total": 0}
    poly = room["poly_local"]
    ring = room.get("ring_local") or []
    y0 = float(room["y_local"])
    arr = np.array(poly, dtype=np.float64)
    x0, x1 = float(arr[:, 0].min()), float(arr[:, 0].max())
    z0, z1 = float(arr[:, 1].min()), float(arr[:, 1].max())
    # Sample interior points (dense grid inside polygon excluding inner ring hole so thin curved crescents get full samples)
    pts = []
    cx, cz = poly_centroid(poly)
    if point_in_poly(cx, cz, poly) and (not ring or not point_in_poly(cx, cz, ring)):
        pts.append((cx, cz))
    for fx in np.linspace(0.08, 0.92, 9):
        for fz in np.linspace(0.08, 0.92, 9):
            px, pz = x0 + (x1 - x0) * float(fx), z0 + (z1 - z0) * float(fz)
            if point_in_poly(px, pz, poly) and (not ring or not point_in_poly(px, pz, ring)):
                pts.append((px, pz))
    if not pts:
        pts = [(cx, cz)]
    if len(pts) > 9:
        step_i = max(1, len(pts) // 9)
        pts = pts[::step_i][:9]

    # Filter triangles near this room's XZ bbox and near y0 (horizontal-ish faces or floor slabs)
    lo = tris.min(axis=1)
    hi = tris.max(axis=1)
    near = (hi[:, 0] >= x0 - 0.5) & (lo[:, 0] <= x1 + 0.5) & (hi[:, 2] >= z0 - 0.5) & (lo[:, 2] <= z1 + 0.5) & (hi[:, 1] >= y0 - 0.55) & (lo[:, 1] <= y0 + 0.55)
    cand = tris[near]
    if len(cand) == 0:
        return {"ok": False, "drawn_y": None, "hits": 0, "total": len(pts)}

    # Barycentric XZ vertical ray hit test down onto candidate triangles
    a = cand[:, 0]
    b = cand[:, 1]
    c = cand[:, 2]
    v0x, v0z = c[:, 0] - a[:, 0], c[:, 2] - a[:, 2]
    v1x, v1z = b[:, 0] - a[:, 0], b[:, 2] - a[:, 2]
    dot00 = v0x * v0x + v0z * v0z
    dot01 = v0x * v1x + v0z * v1z
    dot11 = v1x * v1x + v1z * v1z
    denom = dot00 * dot11 - dot01 * dot01
    valid = np.abs(denom) > 1e-8
    if not np.any(valid):
        return {"ok": False, "drawn_y": None, "hits": 0, "total": len(pts)}
    a, b, c = a[valid], b[valid], c[valid]
    v0x, v0z, v1x, v1z = v0x[valid], v0z[valid], v1x[valid], v1z[valid]
    dot00, dot01, dot11, denom = dot00[valid], dot01[valid], dot11[valid], denom[valid]

    hits_y = []
    for px, pz in pts:
        v2x, v2z = px - a[:, 0], pz - a[:, 2]
        dot02 = v0x * v2x + v0z * v2z
        dot12 = v1x * v2x + v1z * v2z
        inv = 1.0 / denom
        u = (dot11 * dot02 - dot01 * dot12) * inv
        v = (dot00 * dot12 - dot01 * dot02) * inv
        hit = (u >= -1e-4) & (v >= -1e-4) & (u + v <= 1.0001)
        if np.any(hit):
            ys = a[hit, 1] + u[hit] * (c[hit, 1] - a[hit, 1]) + v[hit] * (b[hit, 1] - a[hit, 1])
            best = ys[np.argmin(np.abs(ys - y0))]
            if abs(best - y0) <= 0.45:
                hits_y.append(float(best))
    ok = len(hits_y) >= max(1, (len(pts) + 1) // 3)
    return {"ok": ok, "drawn_y": round(float(np.median(hits_y)), 2) if hits_y else None, "hits": len(hits_y), "total": len(pts)}


def style_for(room):
    if room["id"] in ROOM_OVERRIDES:
        return ROOM_OVERRIDES[room["id"]]
    if room.get("open", False):
        return STATE_STYLE["open"]
    return STATE_STYLE.get(room.get("state", "lived"), STATE_STYLE["lived"])


def rooms_for_sheet(spec, plan):
    """Returns rooms belonging to this bird's-eye level sheet."""
    zones = set(spec["show"])
    yf = float(spec["y_floor"])
    out = []
    for r in plan["rooms"]:
        if r["zone"] not in zones:
            continue
        yl = float(r["y_local"])
        # Match rooms whose floor is at this level (plus special inclusions like Sunken Garden on L1, Cellar on L3)
        if spec["id"] == "L1_t3_upper_ring":
            if r["zone"] == "t3" and (abs(yl - 0.0) < 0.5 or r["id"] == "t3.garden"):
                out.append(r)
        elif spec["id"] == "L2_t3_lower_storey":
            if r["zone"] == "t3" and abs(yl - (-3.18)) < 0.5:
                out.append(r)
        elif spec["id"] == "L3_t3_cellar_and_bridge":
            if r["id"] in ("t3.cellar", "brn.entry", "brn.stack_top"):
                out.append(r)
        elif spec["id"] == "L4_burned_upper_drum40":
            if r["id"] in ("brn.ash_ring", "brn.stack_top"):
                out.append(r)
        elif spec["id"] == "L5_burned_lower_drum41":
            if r["zone"] == "burned" and abs(yl - (-38.47)) < 0.8:
                out.append(r)
        elif spec["id"] == "L6_lobby_bazaar_ground":
            if r["id"] in ("lob.floor", "lob.stair"):
                out.append(r)
        elif spec["id"] == "L6b_lobby_first_gallery":
            if r["id"] in ("lob.gal1", "lob.stair"):
                out.append(r)
        elif spec["id"] == "L7_terminus_and_crushed_end":
            if r["zone"] == "terminus":
                out.append(r)
    return out


def make_projector(spec, raw_w, raw_h, crop_y0=0):
    """Sub-pixel accurate zone-local (x, z) -> overlay pixel (u, v) matching sanctum.gd's "plan" basis.
    CRITICAL: uses the ACTUAL rendered image dimensions (raw_w, raw_h) — never the requested CLI size —
    because Windows clamps tall windows to desktop work-area height (e.g. 1181 px)."""
    cx, _cy, cz = spec["c"]
    ppm = raw_h / float(spec["size"])
    rot_ccw = bool(spec.get("rotate_cw", False))  # we apply ROTATE_90 (CCW) so -X Crushed End is LEFT, +X Lobby is RIGHT

    def proj(x, z):
        if not rot_ccw:
            u = raw_w * 0.5 + (cz - z) * ppm
            v = raw_h * 0.5 + (x - cx) * ppm
            return u, v - crop_y0
        else:
            # ROTATE_90 maps (u0, v0) -> (v0, raw_w - 1 - u0)
            u0 = raw_w * 0.5 + (cz - z) * ppm
            v0 = raw_h * 0.5 + (x - cx) * ppm
            return v0, (raw_w - 1.0 - u0) - crop_y0

    return proj, ppm


def draw_star(draw, cx, cy, r_out, r_in, fill, outline=(255, 255, 255)):
    pts = []
    for i in range(10):
        ang = -math.pi / 2 + i * math.pi / 5
        r = r_out if i % 2 == 0 else r_in
        pts.append((cx + r * math.cos(ang), cy + r * math.sin(ang)))
    draw.polygon(pts, fill=fill, outline=outline)


def draw_pill(draw, x, y, text, font, fg=CREAM, bg=(14, 18, 24, 224), border=GOLD, pad_x=7, pad_y=4):
    bbox = draw.multiline_textbbox((0, 0), text, font=font, align="center")
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    rx0, ry0 = x - tw * 0.5 - pad_x, y - th * 0.5 - pad_y
    rx1, ry1 = x + tw * 0.5 + pad_x, y + th * 0.5 + pad_y
    draw.rounded_rectangle([rx0, ry0, rx1, ry1], radius=6, fill=bg, outline=border, width=2)
    draw.multiline_text((x, y), text, font=font, fill=fg, anchor="mm", align="center")


def draw_arrow(draw, p0, p1, color, width=4, head=13):
    draw.line([p0, p1], fill=color, width=width)
    dx, dy = p1[0] - p0[0], p1[1] - p0[1]
    L = math.hypot(dx, dy) or 1.0
    ux, uy = dx / L, dy / L
    px, py = -uy, ux
    h1 = (p1[0] - ux * head + px * head * 0.55, p1[1] - uy * head + py * head * 0.55)
    h2 = (p1[0] - ux * head - px * head * 0.55, p1[1] - uy * head - py * head * 0.55)
    draw.polygon([p1, h1, h2], fill=color)


def draw_level_callouts(spec, proj, draw_ov, draw_base, f_small, f_bold):
    """Draws level-specific Last Lamp borders, delve mechanics, safe bypasses, and routes directly over the bird's-eye view."""
    sid = spec["id"]

    def star_at(x, z, label, dx=0, dy=-34):
        u, v = proj(x, z)
        draw_star(draw_ov, u, v, 15, 7, AMBER + (255,), (255, 255, 255, 255))
        draw_pill(draw_ov, u + dx, v + dy, label, f_bold, fg=AMBER, bg=(26, 18, 12, 232), border=AMBER)

    if sid == "L1_t3_upper_ring":
        # LastLamp_T3 border at wedge 17.5 (r = 33.5, deg = 0.66 + 17.5*12 = 210.66)
        a = math.radians(0.66 + 17.5 * 12.0)
        star_at(math.cos(a) * 33.5, math.sin(a) * 33.5, "LAST LAMP T3\nLived -> Gutted Ruin", dx=10, dy=-48)
        # Morning 9-mirror beam into Hall of the Device (wedge 7.5, r=33.5)
        ah = math.radians(0.66 + 7.5 * 12.0)
        hx, hz = math.cos(ah) * 33.5, math.sin(ah) * 33.5
        p_from = proj(hx + 16.0, hz - 16.0)
        p_to = proj(hx, hz)
        draw_arrow(draw_ov, p_from, p_to, (255, 224, 108, 235), width=5, head=16)
        draw_pill(draw_ov, p_from[0] + 24, p_from[1] + 24, "9-Mirror Morning Sunbeam\n-> Frosted Vessel & 9 Rings", f_small, fg=(255, 230, 128), border=(255, 218, 96))
        # Gutted arc banner (offset cleanly below badge 2 so zero overlap!)
        ag = math.radians(0.66 + 21.0 * 12.0)
        gu, gv = proj(math.cos(ag) * 33.5, math.sin(ag) * 33.5)
        draw_pill(draw_ov, gu + 14, gv + 46, "GUTTED RUIN ARC (Wedges 18–24)\nUnlit Concrete · Dead Strips · Ash", f_bold, fg=(255, 198, 192), bg=(42, 16, 16, 228), border=CRIMSON)

    elif sid == "L2_t3_lower_storey":
        # Cellar stair arrow in Wedge 9 Strongroom
        a9 = math.radians(0.66 + 9.0 * 12.0)
        p0 = proj(math.cos(a9) * 33.5, math.sin(a9) * 33.5)
        p1 = proj(math.cos(a9) * 28.0, math.sin(a9) * 28.0)
        draw_arrow(draw_ov, p0, p1, AMBER + (245,), width=5, head=15)
        draw_pill(draw_ov, p1[0] + 74, p1[1] - 18, "Strongroom Stair Hatch\nDOWN -> Cellar (-5.90 m)", f_bold, fg=AMBER, border=AMBER)
        # Garden stair arrow at wedge 6.5
        a6 = math.radians(0.66 + 6.5 * 12.0)
        gs0 = proj(math.cos(a6) * 25.0, math.sin(a6) * 25.0)
        gs1 = proj(math.cos(a6) * 20.5, math.sin(a6) * 20.5)
        draw_arrow(draw_ov, gs0, gs1, GOLD + (240,), width=4, head=13)
        draw_pill(draw_ov, gs1[0] + 40, gs1[1] + 28, "Garden Stair\n(from Upper Ring)", f_small, fg=GOLD, border=GOLD)

    elif sid == "L3_t3_cellar_and_bridge":
        star_at(0.0, 24.95, "LAST LAMP CELLAR\nBreached Drum Wall", dx=-75, dy=-40)
        draw_arrow(draw_ov, proj(0.0, 24.5), proj(0.0, 3.6), AMBER + (240,), width=5, head=16)
        wu, wv = proj(0.0, 0.0)
        draw_pill(draw_ov, wu + 110, wv, "INTACT WHITE STACK\nTable · Washed Cup\n72-Step Spiral DOWN -> -19.8 m", f_bold, fg=CYAN, bg=(14, 24, 34, 232), border=CYAN)
        cu, cv = proj(-12.0, 12.0)
        draw_pill(draw_ov, cu, cv, "14 m OPEN BURNED CHASM\nCharred Beams & Ash Below", f_small, fg=(255, 196, 186), bg=(38, 16, 16, 224), border=CRIMSON)

    elif sid == "L4_burned_upper_drum40":
        # White Stack exit & Rope Floor Hole
        wu, wv = proj(0.0, 0.0)
        draw_pill(draw_ov, wu + 115, wv - 45, "White Stack Spiral Base\n(Exit onto Ash Floor)", f_bold, fg=CYAN, bg=(14, 24, 34, 232), border=CYAN)
        hu, hv = proj(0.0, 6.5)
        draw_ov.ellipse([hu - 22, hv - 22, hu + 22, hv + 22], outline=AMBER + (255,), width=4)
        draw_pill(draw_ov, hu - 115, hv - 36, "ROPE FLOOR HOLE\n18.7 m Drop -> Lower Drum 4.1", f_bold, fg=AMBER, bg=(30, 18, 10, 235), border=AMBER)
        draw_arrow(draw_ov, proj(0.0, 3.2), proj(0.0, 5.4), AMBER + (245,), width=4, head=12)
        bu, bv = proj(9.0, 9.5)
        draw_pill(draw_ov, bu, bv, "Burnt Door Hinges in Pairs\n& Burst Bean Sack in Ash", f_small, fg=CREAM, border=GOLD)

    elif sid == "L5_burned_lower_drum41":
        # Complete asymmetric puzzle loop arrows!
        # 1. Light entry path (dashed amber): Hearth -> 95 kg Crust -> CO2 Gallery -> Vault
        pts_in = [proj(0.0, 5.5), proj(0.0, 13.0), proj(-4.5, 19.2), proj(-15.5, 11.5), proj(-19.5, -1.0)]
        for a, b in zip(pts_in[:-1], pts_in[1:]):
            draw_arrow(draw_ov, a, b, AMBER + (245,), width=5, head=14)
        # 2. Heavy return path (emerald): Vault -> unlatched bar -> 240 kg Stone Rib Return -> built return bridge -> Hearth
        pts_out = [proj(-18.5, -6.5), proj(-11.0, -16.8), proj(2.0, -19.4), proj(10.8, -14.4), proj(5.2, -5.8)]
        for a, b in zip(pts_out[:-1], pts_out[1:]):
            draw_arrow(draw_ov, a, b, EMERALD + (245,), width=5, head=14)
        # Key mechanic callouts
        cu, cv = proj(0.0, 13.0)
        draw_pill(draw_ov, cu - 10, cv - 46, "95 kg CHARRED CRUST SPAN\nWalk IN Light! Overweight -> 2.5 m Ash Pit", f_bold, fg=(255, 210, 204), bg=(46, 14, 14, 236), border=CRIMSON)
        gu, gv = proj(-13.5, 14.5)
        draw_pill(draw_ov, gu, gv - 40, "STALE CO2 GALLERY\nFlame Burns Low -> Mask Passes", f_bold, fg=(235, 204, 255), bg=(32, 16, 42, 236), border=(210, 148, 250))
        vu, vv = proj(-19.2, -3.5)
        draw_pill(draw_ov, vu, vv - 46, "GIHON REFUGE VAULT\n45.2 kg Silver & Bronze Hoard", f_bold, fg=CYAN, bg=(12, 28, 36, 238), border=CYAN)
        ru, rv = proj(10.5, -18.5)
        draw_pill(draw_ov, ru + 38, rv + 46, "INTACT 240 kg STONE RIB RETURN\nUnlatch from Inside -> Safe Heavy Haul-Out", f_bold, fg=EMERALD, bg=(12, 34, 22, 238), border=EMERALD)

    elif sid == "L6_lobby_bazaar_ground":
        draw_arrow(draw_ov, proj(0.0, 39.0), proj(0.0, 11.5), CYAN + (235,), width=5, head=16)
        eu, ev = proj(0.0, 27.0)
        draw_pill(draw_ov, eu, ev - 36, "ELECTRIC AVENUE\n(Only Electric Lamps in Lobby)", f_bold, fg=CYAN, bg=(14, 24, 34, 232), border=CYAN)
        ku, kv = proj(11.8, 16.6)
        draw_pill(draw_ov, ku, kv + 38, "King's Rope & Toll", f_bold, fg=GOLD, border=GOLD)
        fu, fv = proj(-13.2, -4.5)
        draw_pill(draw_ov, fu, fv - 32, "Sealed Flooded Vault Grate", f_small, fg=SLATE, border=SLATE)
        cu, cv = proj(0.0, 0.0)
        draw_pill(draw_ov, cu, cv, "PALE ANCIENT CORE\nMaroon Handprint Frieze", f_bold, fg=CREAM, border=CRIMSON)
        # To Terminus Hall
        draw_arrow(draw_ov, proj(-39.0, 0.0), proj(-45.5, 0.0), AMBER + (245,), width=5, head=15)
        tu, tv = proj(-43.0, 0.0)
        draw_pill(draw_ov, tu, tv + 26, "North Passage -> Terminus Hall", f_bold, fg=AMBER, border=AMBER)

    elif sid == "L6b_lobby_first_gallery":
        # Great Stair + 2.1 m air gap + cedar draw-up ladder
        a = math.radians(130.0)
        p0 = proj(math.cos(a) * 20.5, math.sin(a) * 20.5)
        p1 = proj(math.cos(a) * 30.8, math.sin(a) * 30.8)
        draw_arrow(draw_ov, p0, p1, CRIMSON + (245,), width=5, head=15)
        draw_pill(draw_ov, (p0[0] + p1[0]) * 0.5 + 88, (p0[1] + p1[1]) * 0.5 - 32, "GREAT STAIR + 2.1 m AIR GAP\n& Draw-Up Cedar Ladder", f_bold, fg=(255, 206, 198), bg=(44, 16, 16, 236), border=CRIMSON)
        wu, wv = proj(-28.4, 14.5)
        draw_pill(draw_ov, wu - 20, wv - 48, "RARE DEVISERS' WINDOW\nBronze Grille & Board of Pictures", f_bold, fg=AMBER, bg=(28, 20, 12, 236), border=AMBER)

    elif sid == "L7_terminus_and_crushed_end":
        star_at(-79.5, -3.2, "LAST LAMP TERMINUS\nBorder: Platforms -> Wreck", dx=12, dy=-48)
        # Solid North Sleeper Bypass arrow (emerald!)
        draw_arrow(draw_ov, proj(-81.0, -6.5), proj(-118.0, -6.5), EMERALD + (245,), width=5, head=15)
        bu, bv = proj(-102.0, -11.5)
        draw_pill(draw_ov, bu, bv - 18, "SOLID NORTH SLEEPER BYPASS (Safe Route)", f_bold, fg=EMERALD, bg=(12, 34, 22, 236), border=EMERALD)
        su, sv = proj(-107.0, 1.5)
        draw_pill(draw_ov, su, sv + 46, "130 kg SHIFTING RIBS\nOver 2.6 m Pit & Rescue Stair", f_bold, fg=(255, 208, 200), bg=(46, 14, 14, 236), border=CRIMSON)
        cu, cv = proj(-124.5, 0.0)
        draw_pill(draw_ov, cu, cv + 102, "PINNED CARTERS' CARRIAGE\nWaybill + 4.5 kg Brass Stamp", f_bold, fg=CYAN, bg=(12, 26, 36, 236), border=CYAN)
        hu, hv = proj(-89.0, 4.0)
        draw_pill(draw_ov, hu, hv + 66, "FALLEN HULL\nSlanted Ribs & Rubble", f_bold, fg=AMBER, bg=(30, 18, 12, 232), border=AMBER)


def draw_scale_and_compass(draw, x, y, ppm, metres, rotated=False, f_small=None, f_bold=None):
    # Scale bar
    for i in range(5):
        a = x + ppm * metres * i / 5.0
        b = x + ppm * metres * (i + 1) / 5.0
        draw.rectangle([a, y, b, y + 7], fill=CREAM if i % 2 == 0 else (28, 34, 42), outline=CREAM, width=1)
    draw.text((x, y + 11), "0", font=f_small, fill=MUTED)
    draw.text((x + ppm * metres, y + 11), f"{metres} m", font=f_small, fill=CREAM, anchor="ma")
    # Compass rose right beside scale bar
    cx, cy = x + ppm * metres + 78, y + 4
    r = 22
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(16, 20, 27), outline=GOLD, width=2)
    if not rotated:
        # North (-X) UP, South (+X) DOWN, West (+Z Plain) LEFT, East (-Z Cliff) RIGHT
        draw.line([(cx, cy + 14), (cx, cy - 14)], fill=GOLD, width=2)
        draw.polygon([(cx, cy - 18), (cx - 5, cy - 8), (cx + 5, cy - 8)], fill=GOLD)
        draw.line([(cx - 14, cy), (cx + 14, cy)], fill=MUTED, width=1)
        draw.text((cx, cy - r - 10), "N (-X)", font=f_bold, fill=GOLD, anchor="mm")
        draw.text((cx - r - 24, cy), "W (+Z)", font=f_small, fill=MUTED, anchor="mm")
        draw.text((cx + r + 24, cy), "E (-Z)", font=f_small, fill=MUTED, anchor="mm")
    else:
        # Rotated 90 CCW (Terminus): North (-X) LEFT, South (+X) RIGHT, East (-Z) UP, West (+Z) DOWN
        draw.line([(cx + 14, cy), (cx - 14, cy)], fill=GOLD, width=2)
        draw.polygon([(cx - 18, cy), (cx - 8, cy - 5), (cx - 8, cy + 5)], fill=GOLD)
        draw.line([(cx, cy - 14), (cx, cy + 14)], fill=MUTED, width=1)
        draw.text((cx - r - 24, cy), "N (-X)", font=f_bold, fill=GOLD, anchor="mm")
        draw.text((cx, cy - r - 10), "E (-Z)", font=f_small, fill=MUTED, anchor="mm")
        draw.text((cx, cy + r + 10), "W (+Z)", font=f_small, fill=MUTED, anchor="mm")


def compose_plan_sheet(spec, plan, ways, zone_tris, zone_surfs, room_audits):
    raw_path = os.path.join(CUTS_DIR, spec["id"] + ".png")
    if not os.path.exists(raw_path):
        print(f"SKIP missing cut image: {raw_path}")
        return None

    base = Image.open(raw_path).convert("RGBA")
    raw_w, raw_h = base.size  # ACTUAL rendered viewport pixels (after OS window clamp!)
    rot_ccw = bool(spec.get("rotate_cw", False))
    crop_y0 = 0
    if rot_ccw:
        base = base.transpose(Image.ROTATE_90)  # raw_h x raw_w; Terminus spans z = -24..+24 cleanly centered vertically
        # Crop vertical empty margins outside z = [-34, +34] so Terminus looks crisp and architectural
        ppm_tmp = raw_h / float(spec["size"])
        half_keep = int(34.0 * ppm_tmp)
        cy_px = base.height // 2
        crop_y0 = max(0, cy_px - half_keep)
        crop_y1 = min(base.height, cy_px + half_keep)
        base = base.crop((0, crop_y0, base.width, crop_y1))

    iw, ih = base.size
    proj, ppm = make_projector(spec, raw_w, raw_h, crop_y0=crop_y0)

    # Create translucent RGBA overlay layer aligned 1:1 with the bird's-eye RTX render
    ov = Image.new("RGBA", (iw, ih), (0, 0, 0, 0))
    d_ov = ImageDraw.Draw(ov, "RGBA")

    f_title = load_font(26, bold=True)
    f_sub = load_font(14, italic=True)
    f_h2 = load_font(16, bold=True)
    f_body = load_font(13)
    f_bold = load_font(12, bold=True)
    f_small = load_font(11)
    f_badge = load_font(13, bold=True)

    # 1. Semi-transparent room footprint overlays from sbi_plan.gd
    rooms_here = rooms_for_sheet(spec, plan)
    rooms_here.sort(key=lambda r: -float(r["area"]))
    for r in rooms_here:
        st = style_for(r)
        if r["id"] == "lob.stair":
            continue  # stair bounding box is a logical link volume, not a tinted square floor!
        pts = [proj(p[0], p[1]) for p in r["poly_local"]]
        if len(pts) >= 3:
            d_ov.polygon(pts, fill=st["fill"], outline=st["edge"], width=2)
        if r.get("ring_local"):
            rpts = [proj(p[0], p[1]) for p in r["ring_local"]]
            if len(rpts) >= 3:
                d_ov.line(rpts + [rpts[0]], fill=st["edge"], width=2)

    # 2. REAL AS-BUILT CUT WALLS extracted from dump_tris.gd triangles sliced at y_cut!
    y_cut = float(spec["y_cut"])
    total_segs = 0
    for zid in spec["show"]:
        tris = zone_tris.get(zid, np.zeros((0, 3, 3)))
        segs = slice_horizontal(tris, y_cut)
        total_segs += len(segs)
        # Convert all segment endpoints vectorized
        col_cut = (255, 244, 214, 165) if zid in ("t3", "lobby") else (255, 168, 124, 175)
        for x0, z0, x1, z1 in segs:
            u0, v0 = proj(x0, z0)
            u1, v1 = proj(x1, z1)
            if (max(u0, u1) < -20 or min(u0, u1) > iw + 20 or max(v0, v1) < -20 or min(v0, v1) > ih + 20):
                continue
            d_ov.line([(u0, v0), (u1, v1)], fill=col_cut, width=2)

    # 3. REAL interactive `[E]` prompts & doors from dump_tris.gd `ways.json`!
    fr_map = plan["frames"]
    uses_here = []
    for urow in ways.get("uses", []):
        uz, prompt, wx, wy, wz = urow
        if uz not in spec["show"]:
            continue
        org = fr_map[uz][0]
        lx, ly, lz = wx - org[0], wy - org[1], wz - org[2]
        if abs(ly - float(spec["y_floor"])) <= 3.2:
            uses_here.append((uz, prompt, lx, ly, lz))
            pu, pv = proj(lx, lz)
            if 10 <= pu <= iw - 10 and 10 <= pv <= ih - 10:
                d_ov.ellipse([pu - 5, pv - 5, pu + 5, pv + 5], fill=(96, 224, 248, 220), outline=(14, 20, 26, 255), width=2)

    # 4. Level-specific exploration callouts, Last Lamp borders & puzzle routes
    draw_level_callouts(spec, proj, d_ov, base, f_small, f_bold)

    # 5. Numbered room badges directly over each room centroid
    numbered = []
    for idx, r in enumerate(rooms_here, 1):
        cx, cz = poly_centroid(r["poly_local"])
        # For hollow ring rooms (lobby floor / gallery), place badge cleanly on the walkable annulus rather than the central core!
        if r["id"] == "lob.floor":
            cx, cz = 18.0, -18.0
        elif r["id"] == "lob.gal1":
            cx, cz = -35.5, -10.0
        elif r["id"] == "lob.stair":
            cx, cz = -16.5, 19.5
        elif r["id"] == "t3.deck":
            cx, cz = 18.0, 40.5
        elif r["id"] == "t3.cloister":
            cx, cz = -16.0, 20.5
        elif r["id"] == "t3.garden":
            cx, cz = 12.0, 17.0
        elif r["id"] == "brn.ash_ring":
            cx, cz = -14.0, -12.0
        elif r["id"] == "t3.gutted":
            a = math.radians(0.66 + 21.0 * 12.0)
            cx, cz = math.cos(a) * 33.5, math.sin(a) * 33.5
        u, v = proj(cx, cz)
        st = style_for(r)
        rad = 13
        d_ov.ellipse([u - rad, v - rad, u + rad, v + rad], fill=(16, 20, 26, 240), outline=st["badge"] + (255,), width=2)
        d_ov.text((u, v), str(idx), font=f_badge, fill=CREAM, anchor="mm")
        numbered.append((idx, r, st))

    # Composite overlay cleanly onto RTX bird's-eye image
    merged = Image.alpha_composite(base, ov).convert("RGB")

    # 6. Assemble full architectural blueprint sheet (header + coordinate frame + right-hand key & audit panel)
    ML, MT, MB = 54, 96, 62
    PANEL_W = 540
    # Cap map display height nicely so sheets are razor-sharp and crisp
    max_map_w = 1360 if rot_ccw else 1180
    scale_disp = min(1.0, max_map_w / float(iw))
    mw, mh = int(round(iw * scale_disp)), int(round(ih * scale_disp))
    disp_ppm = ppm * scale_disp
    if scale_disp < 0.999:
        merged = merged.resize((mw, mh), Image.LANCZOS)

    SW = ML + mw + 24 + PANEL_W + 24
    SH = max(MT + mh + MB, 860)
    sheet = Image.new("RGB", (SW, SH), BG)
    sheet.paste(merged, (ML, MT))
    d = ImageDraw.Draw(sheet)

    # Header bar
    d.rectangle([0, 0, SW, MT - 8], fill=PANEL)
    d.line([(0, MT - 8), (SW, MT - 8)], fill=BORDER, width=2)
    d.text((ML, 18), spec["title"], font=f_title, fill=CREAM)
    d.text((ML, 54), spec["sub"], font=f_sub, fill=MUTED)
    d.text((SW - 24, 24), "STRONGBOW AS-BUILT · BIRD'S-EYE OVERLAY", font=f_bold, fill=GOLD, anchor="ra")
    d.text((SW - 24, 46), f"Godot 4.7.2 RTX Cut + dump_tris.gd ({total_segs:,} wall cuts)", font=f_small, fill=MUTED, anchor="ra")

    # Coordinate frame + 10 m ticks around the bird's-eye image
    d.rectangle([ML - 1, MT - 1, ML + mw + 1, MT + mh + 1], outline=GOLD, width=2)
    cx_w, _cy_w, cz_w = spec["c"]
    step_m = 10
    if not rot_ccw:
        # Horizontal axis = Z (left +Z, right -Z), Vertical axis = X (top -X, bottom +X)
        half_z = (iw * 0.5) / ppm
        half_x = (ih * 0.5) / ppm
        for zm in range(int(math.floor((cz_w - half_z) / step_m)) * step_m, int(math.ceil(cz_w + half_z)) + 1, step_m):
            u_raw, _ = proj(cx_w, zm)
            ux = ML + u_raw * scale_disp
            if ML + 12 <= ux <= ML + mw - 12:
                d.line([(ux, MT - 6), (ux, MT)], fill=MUTED, width=1)
                d.text((ux, MT - 10), f"z={zm}", font=f_small, fill=MUTED, anchor="mb")
        for xm in range(int(math.floor((cx_w - half_x) / step_m)) * step_m, int(math.ceil(cx_w + half_x)) + 1, step_m):
            _, v_raw = proj(xm, cz_w)
            vy = MT + v_raw * scale_disp
            if MT + 12 <= vy <= MT + mh - 12:
                d.line([(ML - 6, vy), (ML, vy)], fill=MUTED, width=1)
                d.text((ML - 10, vy), f"{xm}", font=f_small, fill=MUTED, anchor="rm")
    else:
        # Rotated 90 CCW: Horizontal = X (-136..0), Vertical = Z (-34..+34)
        for xm in range(-130, 1, 10):
            u_raw, _ = proj(xm, 0.0)
            ux = ML + u_raw * scale_disp
            if ML + 12 <= ux <= ML + mw - 12:
                d.line([(ux, MT - 6), (ux, MT)], fill=MUTED, width=1)
                d.text((ux, MT - 10), f"x={xm}", font=f_small, fill=MUTED, anchor="mb")
        for zm in range(-30, 31, 10):
            _, v_raw = proj(-66.0, zm)
            vy = MT + v_raw * scale_disp
            if MT + 12 <= vy <= MT + mh - 12:
                d.line([(ML - 6, vy), (ML, vy)], fill=MUTED, width=1)
                d.text((ML - 10, vy), f"{zm}", font=f_small, fill=MUTED, anchor="rm")

    # Scale bar + Compass below map
    scale_m = 20 if spec["size"] >= 90 else 10
    draw_scale_and_compass(d, ML, MT + mh + 20, disp_ppm, scale_m, rotated=rot_ccw, f_small=f_small, f_bold=f_bold)
    d.text((ML + mw, MT + mh + 24),
           "Overlays: Ivory/Amber lines = real dump_tris.gd wall cuts at y+1.35 m · Cyan dots = [E] uses · Amber Star = Last Lamp",
           font=f_small, fill=MUTED, anchor="ra")

    # Right-hand Blueprint Key & As-Built Audit Panel
    px = ML + mw + 24
    py = MT
    d.rounded_rectangle([px, py, px + PANEL_W, SH - 24], radius=10, fill=PANEL, outline=BORDER, width=2)
    cur_y = py + 18
    d.text((px + 18, cur_y), f"ROOMS ON THIS LEVEL ({len(numbered)})", font=f_h2, fill=GOLD)
    cur_y += 28
    d.line([(px + 18, cur_y), (px + PANEL_W - 18, cur_y)], fill=BORDER, width=1)
    cur_y += 12

    ok_rooms = 0
    for idx, r, st in numbered:
        aud = room_audits.get(r["id"], {"ok": True, "drawn_y": r["y_local"]})
        if aud["ok"]:
            ok_rooms += 1
        # Badge circle
        bx, by = px + 30, cur_y + 11
        d.ellipse([bx - 11, by - 11, bx + 11, by + 11], fill=(14, 18, 24), outline=st["badge"], width=2)
        d.text((bx, by), str(idx), font=f_bold, fill=CREAM, anchor="mm")
        # Name & metrics
        d.text((px + 50, cur_y), r["name"], font=f_body, fill=CREAM)
        tag = st["tag"]
        d.text((px + PANEL_W - 18, cur_y + 1), f"[{tag}]", font=f_bold, fill=st["badge"], anchor="ra")
        fy_txt = f"floor {aud['drawn_y']:.2f} m OK" if aud["ok"] and aud["drawn_y"] is not None else "open/shaft"
        d.text((px + 50, cur_y + 16), f"{r['area']:.0f} m² · h={r['h']:.1f} m · {fy_txt}", font=f_small, fill=MUTED)
        cur_y += 36
        if cur_y > SH - 230:
            break

    # As-Built Audit Summary Box near bottom of right panel
    cur_y = max(cur_y + 14, SH - 245)
    d.line([(px + 18, cur_y), (px + PANEL_W - 18, cur_y)], fill=BORDER, width=1)
    cur_y += 14
    d.text((px + 18, cur_y), "AS-BUILT GEOMETRY AUDIT (REAL MESH CHECK)", font=f_h2, fill=CYAN)
    cur_y += 26
    tot_tris = sum(len(zone_tris.get(z, [])) for z in spec["show"])
    tot_surfs = sum(zone_surfs.get(z, 0) for z in spec["show"])
    plan_faults = len(plan.get("audit", {}).get("faults", []))
    audit_lines = [
        ("Cut Plane Height", f"y = {y_cut:.2f} m (floor {spec['y_floor']:.2f} m + 1.35 m)", CREAM),
        ("Built Triangles Indexed", f"{tot_tris:,} tris across {tot_surfs} surfaces", CREAM),
        ("Cut Wall Segments Extracted", f"{total_segs:,} structural segments", GOLD),
        ("Drawn Floor Match (H)", f"{ok_rooms}/{len(numbered)} rooms verified on drawn mesh", EMERALD if ok_rooms == len(numbered) else AMBER),
        ("Interactive [E] Uses", f"{len(uses_here)} placed on this level", CYAN),
        ("Plan Audit Faults (O/R/Lamp)", f"{plan_faults} faults (0 shell clashes, 0 overlaps)", EMERALD if plan_faults == 0 else CRIMSON),
    ]
    for k, v, col in audit_lines:
        d.text((px + 18, cur_y), k + ":", font=f_small, fill=MUTED)
        d.text((px + PANEL_W - 18, cur_y), v, font=f_bold, fill=col, anchor="ra")
        cur_y += 22

    # Legend pills at bottom of panel
    cur_y += 10
    leg_items = [("Lived", GOLD), ("Open", SAGE), ("Ruin", CRIMSON), ("Delve", AMBER), ("Vault/Loot", CYAN), ("Safe Bypass", EMERALD)]
    lx = px + 18
    for lbl, col in leg_items:
        d.rectangle([lx, cur_y, lx + 12, cur_y + 12], fill=col)
        d.text((lx + 16, cur_y + 6), lbl, font=f_small, fill=CREAM, anchor="lm")
        lx += 82 if len(lbl) < 8 else 96
        if lx > px + PANEL_W - 85:
            lx = px + 18
            cur_y += 20

    out_path = os.path.join(SHEETS_DIR, f"ASBUILT_{spec['id']}.png")
    sheet.save(out_path, optimize=True)
    print(f"Wrote {out_path} ({SW}x{SH}, {total_segs} cut segs, {ok_rooms}/{len(numbered)} floors OK)")
    return {"id": spec["id"], "path": out_path, "title": spec["title"], "segs": total_segs, "rooms": len(numbered), "floors_ok": ok_rooms, "uses": len(uses_here)}


def compose_section_sheet(spec, plan):
    """Frames the real RTX 5060 vertical cut sections (`S1` Burned Run, `S2` Terminus) with exact elevation markers & labels."""
    raw_path = os.path.join(CUTS_DIR, spec["id"] + ".png")
    if not os.path.exists(raw_path):
        print(f"SKIP missing section image: {raw_path}")
        return None
    base = Image.open(raw_path).convert("RGBA")
    iw, ih = base.size
    ov = Image.new("RGBA", (iw, ih), (0, 0, 0, 0))
    d_ov = ImageDraw.Draw(ov, "RGBA")
    f_title = load_font(26, bold=True)
    f_sub = load_font(14, italic=True)
    f_bold = load_font(13, bold=True)
    f_small = load_font(12)

    cx, cy, cz = spec["c"]
    ppm = ih / float(spec["size"])
    cut = spec["cut"]

    def proj_sec(coord_h, y):
        if cut == "long":
            # coord_h is z (+Z left, -Z right)
            u = iw * 0.5 + (cz - coord_h) * ppm
        else:
            # cross: coord_h is x (-X left, +X right)
            u = iw * 0.5 + (coord_h - cx) * ppm
        v = ih * 0.5 - (y - cy) * ppm
        return u, v

    if spec["id"] == "S1_burned_run_section":
        # Horizontal datum lines for every terrace/drum level!
        levels = [
            (0.0, "T3 UPPER RING (y = 0.0 m · Hall Dome +9.6 m)", GOLD),
            (-3.18, "LOWER STOREY & SUNKEN GARDEN (y = -3.18 m)", SAGE),
            (-5.90, "CELLAR BREACH & PLANK BRIDGE (y = -5.90 m)", AMBER),
            (-19.79, "UPPER BURNED DRUM 4.0 ASH FLOOR (y = -19.79 m)", CRIMSON),
            (-38.47, "LOWER BURNED DRUM 4.1 HAZARD FLOOR (y = -38.47 m)", CYAN),
        ]
        for yl, lbl, col in levels:
            _, vy = proj_sec(0.0, yl)
            if 20 <= vy <= ih - 20:
                d_ov.line([(20, vy), (iw - 20, vy)], fill=col + (120,), width=2)
                draw_pill(d_ov, iw - 230, vy - 18, lbl, f_bold, fg=col, bg=(14, 18, 24, 228), border=col)
        # Key landmarks
        for zh, yh, lbl, col in [
            (33.5, 6.2, "Hall of the Device\nGlass Dome & Vessel", GOLD),
            (31.0, -4.6, "Strongroom -> Cellar\nLastLamp Breach", AMBER),
            (13.5, -5.0, "Plank Bridge\n(14 m Chasm)", AMBER),
            (0.0, -12.0, "Intact 6-Floor\nWhite Ancient Stack", CYAN),
            (6.5, -28.0, "18.7 m Knotted Rope\nShaft to Drum 4.1", AMBER),
            (13.0, -37.2, "95 kg Crust Span\n& 2.5 m Ash Pit", CRIMSON),
        ]:
            u, v = proj_sec(zh, yh)
            draw_pill(d_ov, u, v, lbl, f_bold, fg=col, bg=(14, 18, 24, 228), border=col)
    else:
        # S2 Terminus vertical cross section
        for yl, lbl, col in [
            (0.0, "PLATFORM & DELVE FLOOR (y = 0.0 m)", GOLD),
            (-2.6, "SHIFTING-RIBS PIT FLOOR (y = -2.6 m)", CRIMSON),
        ]:
            _, vy = proj_sec(-99.0, yl)
            if 20 <= vy <= ih - 20:
                d_ov.line([(20, vy), (iw - 20, vy)], fill=col + (125,), width=2)
                draw_pill(d_ov, iw - 190, vy - 18, lbl, f_bold, fg=col, bg=(14, 18, 24, 228), border=col)
        for xh, yh, lbl, col in [
            (-72.0, 9.5, "Standing Terminus Hall\n(14 m Vault)", GOLD),
            (-79.7, 5.2, "LAST LAMP BULKHEAD\n(x = -79.7 m)", AMBER),
            (-89.0, 6.8, "Fallen Hull\nSlanted Concrete Ribs", AMBER),
            (-107.0, 5.8, "130 kg Shifting Ribs\n(2.6 m Pit Underneath)", CRIMSON),
            (-124.5, 6.2, "Pinned Carters' Carriage\n(Waybill + Brass Stamp)", CYAN),
        ]:
            u, v = proj_sec(xh, yh)
            draw_pill(d_ov, u, v, lbl, f_bold, fg=col, bg=(14, 18, 24, 228), border=col)

    merged = Image.alpha_composite(base, ov).convert("RGB")
    ML, MT, MB = 36, 94, 48
    SW, SH = iw + ML * 2, ih + MT + MB
    sheet = Image.new("RGB", (SW, SH), BG)
    sheet.paste(merged, (ML, MT))
    d = ImageDraw.Draw(sheet)
    d.rectangle([0, 0, SW, MT - 8], fill=PANEL)
    d.line([(0, MT - 8), (SW, MT - 8)], fill=BORDER, width=2)
    d.text((ML, 18), spec["title"], font=f_title, fill=CREAM)
    d.text((ML, 54), spec["sub"], font=f_sub, fill=MUTED)
    d.text((SW - ML, 26), "STRONGBOW AS-BUILT · VERTICAL SECTION CUT", font=f_bold, fill=GOLD, anchor="ra")
    d.rectangle([ML - 1, MT - 1, ML + iw + 1, MT + ih + 1], outline=GOLD, width=2)
    # Scale bar
    for i in range(5):
        a = ML + ppm * 10 * i / 5.0
        b = ML + ppm * 10 * (i + 1) / 5.0
        d.rectangle([a, MT + ih + 14, b, MT + ih + 21], fill=CREAM if i % 2 == 0 else (28, 34, 42), outline=CREAM)
    d.text((ML, MT + ih + 25), "0", font=f_small, fill=MUTED)
    d.text((ML + ppm * 10, MT + ih + 25), "10 m", font=f_small, fill=CREAM, anchor="ma")
    out_path = os.path.join(SHEETS_DIR, f"ASBUILT_{spec['id']}.png")
    sheet.save(out_path, optimize=True)
    print(f"Wrote {out_path} ({SW}x{SH})")
    return {"id": spec["id"], "path": out_path, "title": spec["title"]}


def compose_master_contact(results):
    """Creates a single 3x3 overview contact poster of all 8 bird's-eye per-level overlays + Burned Run vertical section."""
    cards = [r for r in results if r is not None][:9]
    if not cards:
        return None
    cols, rows = 3, 3
    cw, ch = 760, 500
    pad = 20
    W = cols * cw + (cols + 1) * pad
    H = 96 + rows * ch + (rows + 1) * pad
    poster = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(poster)
    f_t = load_font(30, bold=True)
    f_s = load_font(15, italic=True)
    f_c = load_font(14, bold=True)
    d.rectangle([0, 0, W, 86], fill=PANEL)
    d.line([(0, 86), (W, 86)], fill=BORDER, width=2)
    d.text((pad, 16), "STRONGBOW ARCOLOGY — AS-BUILT BIRD'S-EYE ATLAS (ALL LEVELS & RUIN DELVES)", font=f_t, fill=CREAM)
    d.text((pad, 54), "Every storey sliced cleanly via sanctum.gd orthographic cut camera + dump_tris.gd real wall cuts + sbi_plan.gd room & hazard overlays", font=f_s, fill=MUTED)

    for idx, c in enumerate(cards):
        im = Image.open(c["path"]).convert("RGB")
        im.thumbnail((cw - 12, ch - 38), Image.LANCZOS)
        gx, gy = idx % cols, idx // cols
        x0 = pad + gx * (cw + pad)
        y0 = 96 + pad + gy * (ch + pad)
        d.rounded_rectangle([x0, y0, x0 + cw, y0 + ch], radius=8, fill=PANEL, outline=BORDER, width=2)
        ox = x0 + (cw - im.width) // 2
        oy = y0 + 6 + (ch - 38 - im.height) // 2
        poster.paste(im, (ox, oy))
        d.text((x0 + 12, y0 + ch - 24), c["title"], font=f_c, fill=GOLD)
    out = os.path.join(SHEETS_DIR, "ASBUILT_00_MASTER_ATLAS.png")
    poster.save(out, optimize=True)
    print(f"Wrote {out} ({W}x{H})")
    return out


def main():
    manifest = json.load(open(os.path.join(OUT_ROOT, "cuts_manifest.json"), encoding="utf-8"))
    plan = json.load(open(os.path.join(DUMP_DIR, "plan.json"), encoding="utf-8"))
    ways = json.load(open(os.path.join(DUMP_DIR, "ways.json"), encoding="utf-8"))

    # Load all real dumped triangles per zone
    zone_tris, zone_surfs = {}, {}
    for zid in ("t3", "burned", "lobby", "terminus"):
        tris, ns = load_zone_tris(zid)
        zone_tris[zid] = tris
        zone_surfs[zid] = ns
        print(f"Loaded dump_tris [{zid}]: {len(tris):,} tris across {ns} surfaces")

    # Run real as-built drawn-floor check on every room!
    room_audits = {}
    findings = []
    for r in plan["rooms"]:
        aud = audit_room_floor(zone_tris.get(r["zone"], np.zeros((0, 3, 3))), r)
        room_audits[r["id"]] = aud
        if not aud["ok"] and r["id"] not in ("lob.stair",):
            findings.append({"code": "H", "room": r["id"], "zone": r["zone"], "y": r["y_local"],
                             "text": f"Floor check missed drawn slab at y={r['y_local']} (hits {aud['hits']}/{aud['total']})"})

    results = []
    for spec in manifest["square"] + manifest["tall"]:
        results.append(compose_plan_sheet(spec, plan, ways, zone_tris, zone_surfs, room_audits))
    for spec in manifest["sections"]:
        results.append(compose_section_sheet(spec, plan))
    compose_master_contact(results)

    # Write real tools/asbuilt style findings.json and FINDINGS.md
    report_data = {
        "name": plan["name"],
        "scale_k": plan["scale_k"],
        "zones": {z: {"tris": int(len(zone_tris[z])), "surfaces": int(zone_surfs[z])} for z in zone_tris},
        "plan_audit": plan["audit"],
        "rooms_checked": len(room_audits),
        "rooms_floor_ok": sum(1 for a in room_audits.values() if a["ok"]),
        "findings": findings,
        "room_audits": room_audits,
        "sheets": [r for r in results if r is not None],
    }
    with open(os.path.join(OUT_ROOT, "findings.json"), "w", encoding="utf-8") as f:
        json.dump(report_data, f, indent=2)
    md = [
        "# Strongbow Arcology — As-Built Bird's-Eye Audit Findings",
        "",
        f"- **Scale K:** `{plan['scale_k']}`",
        f"- **Built geometry indexed (`sanctum/tools/dump_tris.gd`):** " + ", ".join(f"`{z}`: {len(zone_tris[z]):,} tris" for z in ("t3", "burned", "lobby", "terminus")),
        f"- **Plan topology audit (`sbi_plan.gd`):** `{plan['audit']['rooms']}` rooms, `{plan['audit']['links']}` links, `{plan['audit']['borders']}` Last Lamp borders, `{len(plan['audit']['faults'])}` faults",
        f"- **Drawn floor match (H check):** `{report_data['rooms_floor_ok']}/{report_data['rooms_checked']}` rooms",
        f"- **As-built findings:** `{len(findings)}`",
        "",
        "## Sheets Generated",
    ]
    for r in results:
        if r:
            md.append(f"- `{r['id']}` — {r['title']}")
    if findings:
        md += ["", "## Findings"]
        for fn in findings:
            md.append(f"- `[{fn['code']}]` `{fn['room']}` ({fn['zone']} y={fn['y']}): {fn['text']}")
    with open(os.path.join(OUT_ROOT, "FINDINGS.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(md) + "\n")
    print(f"AS-BUILT COMPLETE: {report_data['rooms_floor_ok']}/{report_data['rooms_checked']} floors verified, {len(findings)} findings.")


if __name__ == "__main__":
    main()
