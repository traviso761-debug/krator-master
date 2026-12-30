"""Generate high-resolution marked-up architectural floor plans & cross-section directly from sbi_plan.gd constants."""
import json
import math
import os
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon, Wedge, Circle, Rectangle, FancyArrowPatch
from matplotlib.lines import Line2D

OUT_DIR = r"C:\Users\travi\.gemini\antigravity\brain\5061078d-0f2e-4f42-9757-8eb80574fc00\scratch\strongbow_plans"
os.makedirs(OUT_DIR, exist_ok=True)
INSIDE_DIR = r"C:\Users\travi\Documents\krator-gemini-strongbow\godot\strongbow\inside"

# Exact constants from sbi_plan.gd (K = 0.6919444 open-world metres)
T3_R_DECK = 48.4
T3_R_OUT = 39.7
T3_R_IN = 27.3
T3_R_CLOISTER = 25.4
T3_R_DRUM = 24.9
T3_NECK_R = 16.6
W0 = 0.66
WSTEP = 12.0

BG = "#111419"
PANEL_BG = "#161b22"
GRID = "#222a35"
INK = "#e8e4da"
MUTED = "#98a2b3"
GOLD = "#e6b85c"
AMBER = "#f08c2e"
TEAL = "#2fa89c"
LIVED = "#293845"
DEVISER = "#3b3528"
RUIN = "#2a1e20"
DELVE_DARK = "#24191b"
HAZARD = "#e05246"
SAFE = "#3ec47c"
CYAN = "#63d2e6"
SUN = "#ffe27a"
WALL_COL = "#c8c2b4"


def wdeg(w):
    return W0 + w * WSTEP


def polar(r, deg):
    a = math.radians(deg)
    return (r * math.cos(a), r * math.sin(a))


def arc_poly(w0, w1, r0, r1, segs=32):
    a0 = wdeg(w0 - 0.5)
    a1 = wdeg(w1 + 0.5)
    ang = np.linspace(a0, a1, segs)
    outer = [(r1 * math.cos(math.radians(a)), r1 * math.sin(math.radians(a))) for a in ang]
    inner = [(r0 * math.cos(math.radians(a)), r0 * math.sin(math.radians(a))) for a in reversed(ang)]
    return outer + inner


def draw_camera(ax, eye_xz, at_xz, label, color="#ffe27a", r_cone=5.5, offset=(0.0, 0.0)):
    ex, ez = eye_xz
    tx, tz = at_xz
    dx, dz = tx - ex, tz - ez
    L = math.hypot(dx, dz) + 1e-6
    ux, uz = dx / L, dz / L
    px, pz = -uz, ux
    # View cone
    tip = (ex, ez)
    left = (ex + ux * r_cone + px * r_cone * 0.48, ez + uz * r_cone + pz * r_cone * 0.48)
    right = (ex + ux * r_cone - px * r_cone * 0.48, ez + uz * r_cone - pz * r_cone * 0.48)
    ax.add_patch(Polygon([tip, left, right], closed=True, facecolor=color, alpha=0.18, edgecolor=color, lw=0.8, zorder=15))
    ax.scatter([ex], [ez], s=26, color=color, edgecolor="#0b0e12", lw=0.9, zorder=16)
    ax.text(ex + offset[0], ez + offset[1], label, color=color, fontsize=7.5, fontweight="bold",
            ha="center", va="center", zorder=17,
            bbox=dict(boxstyle="round,pad=0.15", facecolor="#0d1117", edgecolor=color, lw=0.6, alpha=0.9))


def add_compass(ax, x, y, size=4.5):
    # +x = South, +z = West (up on plot!), -x = North, -z = East (down)
    ax.annotate("", xy=(x, y + size), xytext=(x, y - size * 0.4),
                arrowprops=dict(arrowstyle="-|>", color=GOLD, lw=1.3))
    ax.annotate("", xy=(x - size, y), xytext=(x + size * 0.4, y),
                arrowprops=dict(arrowstyle="-|>", color=MUTED, lw=1.1))
    ax.text(x, y + size + 1.2, "W (Plain / +Z)", color=GOLD, fontsize=7.5, ha="center", fontweight="bold")
    ax.text(x - size - 1.0, y, "N (-X)", color=MUTED, fontsize=7.2, ha="right", va="center")
    ax.text(x + size * 0.55, y, "S (+X)", color=MUTED, fontsize=7.2, ha="left", va="center")
    ax.text(x, y - size * 0.7, "E (Cliff / -Z)", color=MUTED, fontsize=7.0, ha="center", va="top")


def style_axes(ax, xlim, ylim, title, subtitle=""):
    ax.set_facecolor(PANEL_BG)
    ax.set_xlim(*xlim)
    ax.set_ylim(*ylim)
    ax.set_aspect("equal")
    ax.grid(True, color=GRID, lw=0.5, ls="--", alpha=0.6)
    ax.tick_params(colors=MUTED, labelsize=7.5)
    for sp in ax.spines.values():
        sp.set_color("#303846")
    ax.set_xlabel("Mount-local X (m)   [ ← North (-X) | South (+X) → ]", color=MUTED, fontsize=8)
    ax.set_ylabel("Mount-local Z (m)   [ ← East/Cliff (-Z) | West/Plain (+Z) → ]", color=MUTED, fontsize=8)
    ax.set_title(title, color=INK, fontsize=11.0, fontweight="bold", pad=22, loc="left")
    if subtitle:
        ax.text(0.0, 1.012, subtitle, transform=ax.transAxes, color=GOLD, fontsize=8.0, va="bottom", ha="left")


def load_views(fname):
    with open(os.path.join(INSIDE_DIR, fname), "r", encoding="utf-8") as f:
        return json.load(f)


def build_sheet1_t3(views_main, views_ruins):
    fig, (ax, ax_lo) = plt.subplots(1, 2, figsize=(20, 10.5), dpi=160, gridspec_kw={"width_ratios": [1.35, 1.0]})
    fig.patch.set_facecolor(BG)

    # -------- LEFT PANEL: T3 UPPER RING (y = 0.0 m) + SUNKEN GARDEN (y = -3.18 m) --------
    style_axes(ax, (-54, 54), (-52, 54),
               "SHEET 1A · TERRACE THREE — UPPER RING (y = 0.0 m) & SUNKEN GARDEN (y = -3.18 m)",
               "Measured Shell K = 0.6919444 · Lived Sultanate Wedges 0–17 vs Gutted Ruin Arc 18–24")

    # Western Deck
    ax.add_patch(Polygon(arc_poly(0, 17, T3_R_OUT, T3_R_DECK, 72), closed=True,
                         facecolor="#2c2920", edgecolor=GOLD, lw=1.0, alpha=0.85, zorder=2))
    # East Cloister
    ax.add_patch(Polygon(arc_poly(0, 17, T3_R_CLOISTER, T3_R_IN, 64), closed=True,
                         facecolor="#26332f", edgecolor=TEAL, lw=0.9, alpha=0.85, zorder=2))
    # Sunken Garden crescent
    ax.add_patch(Polygon(arc_poly(1, 17, T3_NECK_R, T3_R_CLOISTER, 64), closed=True,
                         facecolor="#1c2721", edgecolor="#486653", lw=0.9, zorder=2))
    # Leaning Neck core
    ax.add_patch(Circle((0, 0), T3_NECK_R, facecolor="#262c34", edgecolor=WALL_COL, lw=1.6, zorder=3))
    ax.text(0, 0, "LEANING ANCIENT NECK\n(r = 16.6 m · Sealed Above T3)\nBolted Door @ +Z",
            color=MUTED, fontsize=8.2, ha="center", va="center", fontweight="bold", zorder=6)

    # Bean beds (bright mirror strip) vs Shade Ferns
    for bw in [7.3, 8.4, 9.5, 10.6]:
        bx, bz = polar(21.2, wdeg(bw))
        ax.scatter([bx], [bz], s=65, marker="s", color="#68c254", edgecolor="#1a3314", lw=0.8, zorder=5)
    for fw in [3.5, 4.8, 11.4, 12.8, 14.2]:
        fx, fz = polar(21.4, wdeg(fw))
        ax.scatter([fx], [fz], s=55, marker="D", color="#3a7d5c", edgecolor="#10241b", lw=0.8, zorder=5)
    # Garden stair at wedge 6.5
    gx0, gz0 = polar(20.0, wdeg(6.5))
    gx1, gz1 = polar(25.4, wdeg(6.5))
    ax.plot([gx0, gx1], [gz0, gz1], color=GOLD, lw=4.0, zorder=6)
    ax.text((gx0 + gx1) * 0.5 - 6.8, (gz0 + gz1) * 0.5 + 0.5, "Garden Stair\n(0 -> -3.18 m)", color=GOLD, fontsize=6.8, ha="center",
            bbox=dict(boxstyle="round,pad=0.15", facecolor="#14181e", edgecolor=GOLD, lw=0.6, alpha=0.88), zorder=11)

    # Upper Ring Rooms (exact wedges!)
    rooms_t3 = [
        (0, 0, "0: South Way", LIVED),
        (1, 2, "1–2: Garrison\nPermit Post", LIVED),
        (3, 3, "3: Licence Gate\n(9 Lamps · Mask)", DEVISER),
        (4, 4, "4: Sorting", DEVISER),
        (5, 5, "5: Assay Hall\n(3 Balances · Furnace)", DEVISER),
        (6, 6, "6: Register", DEVISER),
        (7, 8, "7–8: HALL OF THE DEVICE\n(Glass Dome · Frost Vessel)", "#4a4326"),
        (9, 9, "9: Vitrines", DEVISER),
        (10, 11, "10–11: Devising\nWorkshop", DEVISER),
        (12, 12, "12: Factor's\nRoom", DEVISER),
        (13, 14, "13–14: Millstone\nTea House", LIVED),
        (15, 17, "15–17: Lift Crew\n& Toll", LIVED),
        (18, 24, "18–24: GUTTED RUIN ARC\n(Unlit Concrete · Dead Strips · Ash)", RUIN),
        (25, 29, "25–29: Sealed\nUnder Outcasts'", "#171419"),
    ]
    for w0, w1, label, col in rooms_t3:
        ec = HAZARD if w0 == 18 else (GOLD if 3 <= w0 <= 12 else WALL_COL)
        lw = 1.6 if w0 in (7, 18) else 0.9
        ax.add_patch(Polygon(arc_poly(w0, w1, T3_R_IN, T3_R_OUT, 24), closed=True,
                             facecolor=col, edgecolor=ec, lw=lw, zorder=3))
        wm = (w0 + w1) * 0.5
        rm = 35.8 if w0 == 18 else (33.8 if w0 == 7 else 33.6)
        lx, lz = polar(rm, wdeg(wm + (0.8 if w0 == 18 else 0.0)))
        ax.text(lx, lz, label, color=INK if w0 != 25 else MUTED,
                fontsize=6.7 if (w1 - w0) == 0 else 7.3, fontweight="bold" if w0 in (7, 18) else "normal",
                ha="center", va="center", zorder=8)

    # Hall of the Device glass dome circle + frost rings + morning 9-mirror sunbeam!
    hx, hz = polar(33.5, wdeg(7.5))
    ax.add_patch(Circle((hx, hz), 5.95, facecolor="none", edgecolor=CYAN, lw=1.4, ls="--", zorder=6))
    ax.add_patch(Circle((hx, hz), 2.1, facecolor=CYAN, alpha=0.22, edgecolor=CYAN, lw=1.0, zorder=6))
    ax.annotate("", xy=(hx, hz), xytext=(hx + 17.5, hz - 17.5),
                arrowprops=dict(arrowstyle="-|>", color=SUN, lw=2.2, ls="-"), zorder=10)
    ax.text(hx + 19.5, hz - 20.5, "Morning 9-Mirror Beam\n(47° from SSE Brink)", color=SUN, fontsize=7.0, fontweight="bold", ha="center",
            bbox=dict(boxstyle="round,pad=0.18", facecolor="#1c1910", edgecolor=SUN, lw=0.7, alpha=0.92), zorder=11)

    # Last Lamp border marker at wedge 17.5!
    llx, llz = polar(33.5, wdeg(17.5))
    ax.scatter([llx], [llz], s=140, marker="*", color=AMBER, edgecolor="#ffffff", lw=0.8, zorder=12)
    ax.text(llx - 4.0, llz - 5.2, "LAST LAMP T3\n(Border: Lived -> Ruin)", color=AMBER, fontsize=7.3, fontweight="bold", ha="center",
            bbox=dict(boxstyle="round,pad=0.2", facecolor="#1c140e", edgecolor=AMBER, lw=0.9), zorder=13)

    # Western Deck label
    dx, dz = polar(44.2, wdeg(10.5))
    ax.text(dx, dz, "WESTERN DECK (Cable Rail)", color=GOLD, fontsize=7.5, fontweight="bold", rotation=32, ha="center", va="center")

    # Plot T3 camera pins!
    cam_t3_offsets = {
        "01": (3.2, 2.2), "02": (2.6, 2.0), "03": (-3.0, -1.8), "05": (3.2, -1.6),
        "06": (3.2, 1.8), "07": (-3.2, 2.0), "08": (3.0, -2.0), "10": (-3.2, 2.2),
        "11": (-3.5, 2.0), "R01": (-3.5, -2.5), "R02": (-3.5, 4.2), "R14": (-3.2, 2.4),
    }
    for v in views_main + views_ruins:
        if v["zone"] != "t3":
            continue
        code = v["out"].split("_")[0]
        if code in ("04", "09", "12", "R03", "R04"):
            continue
        col = "#ff8552" if code.startswith("R") else "#ffe27a"
        draw_camera(ax, (v["eye"][0], v["eye"][2]), (v["at"][0], v["at"][2]), code, color=col, r_cone=5.2, offset=cam_t3_offsets.get(code, (2.5, 2.0)))

    add_compass(ax, 42, -40, 5.0)

    # -------- RIGHT PANEL: LOWER STOREY (y = -3.18 m) & CELLAR BREACH (y = -5.90 m) --------
    style_axes(ax_lo, (-34, 34), (10, 48),
               "SHEET 1B · LOWER STOREY (y = -3.18 m) & CELLAR BREACH (y = -5.90 m)",
               "Flush with Sunken Garden · Strongroom Stair Hatch -> Cellar -> Burned Run Breach")

    ax_lo.add_patch(Polygon(arc_poly(3, 13, T3_NECK_R, 25.9, 48), closed=True,
                            facecolor="#1c2721", edgecolor="#486653", lw=0.8, zorder=2))
    ax_lo.add_patch(Circle((0, 0), T3_NECK_R, facecolor="#262c34", edgecolor=WALL_COL, lw=1.4, zorder=3))
    ax_lo.text(0, 14.2, "Leaning Neck (r = 16.6 m) · Bolted Door", color=MUTED, fontsize=7.5, ha="center")

    lower_rooms = [
        (4, 5, "4–5: Sealed Store\n(y = -3.18 m)", DEVISER),
        (6, 6, "6: Archive of\nOld Books", DEVISER),
        (7, 8, "7–8: Members' Hall & Kitchen\n(2.6 m Central Plastered Shaft)", "#3d3322"),
        (9, 9, "9: Strongroom\n(Stair Hatch -> Cellar)", "#422b26"),
        (10, 12, "10–12: Apprentices'\nDormitory (12 Beds)", LIVED),
    ]
    for w0, w1, label, col in lower_rooms:
        ax_lo.add_patch(Polygon(arc_poly(w0, w1, 25.9, 41.3, 24), closed=True,
                                facecolor=col, edgecolor=GOLD, lw=1.0, zorder=3))
        rr = 38.2 if w0 == 7 else (37.5 if w0 == 9 else 33.8)
        lx, lz = polar(rr, wdeg((w0 + w1) * 0.5))
        ax_lo.text(lx, lz, label, color=INK, fontsize=7.1, ha="center", va="center", zorder=8)

    # Central 2.6 m shaft in Members' Hall
    sx, sz = polar(32.8, wdeg(7.5))
    ax_lo.add_patch(Circle((sx, sz), 1.35, facecolor="#554d40", edgecolor=GOLD, lw=1.2, zorder=7))

    # Cellar overlay (y = -5.90 m, wedges 7..9, r = 24.8..34.6)
    ax_lo.add_patch(Polygon(arc_poly(6.9, 9.1, 24.8, 34.6, 28), closed=True,
                            facecolor=RUIN, edgecolor=HAZARD, lw=1.8, ls="--", alpha=0.72, zorder=9))
    ax_lo.text(0.4, 28.6, "THE CELLAR (y = -5.90 m)\nBeneath Members' Hall & Strongroom", color="#ffb8a8",
               fontsize=7.2, fontweight="bold", ha="center",
               bbox=dict(boxstyle="round,pad=0.2", facecolor="#1d1112", edgecolor=HAZARD, lw=0.8, alpha=0.92), zorder=11)

    # Timber stair from Strongroom down to Cellar (wedge 9, r = 33.4 -> 28.6)
    cx0, cz0 = polar(33.4, wdeg(9.0))
    cx1, cz1 = polar(28.6, wdeg(9.0))
    ax_lo.annotate("", xy=(cx1, cz1), xytext=(cx0, cz0),
                   arrowprops=dict(arrowstyle="-|>", color=AMBER, lw=2.6), zorder=12)
    ax_lo.text((cx0 + cx1) * 0.5 - 3.6, (cz0 + cz1) * 0.5 + 1.4, "Cellar Stair\n(-3.18 -> -5.90 m)", color=AMBER, fontsize=7.0, fontweight="bold", ha="center", zorder=12)

    # Breached Drum 4.0 Doorway at (0, +24.95) leading into Burned Run Plank Bridge!
    ax_lo.scatter([0.0], [24.95], s=150, marker="*", color=AMBER, edgecolor="#ffffff", lw=0.9, zorder=14)
    ax_lo.annotate("", xy=(0.0, 17.5), xytext=(0.0, 24.95),
                   arrowprops=dict(arrowstyle="-|>", color=HAZARD, lw=2.8), zorder=13)
    ax_lo.text(0.0, 21.5, "BREACHED DRUM WALL\nLastLamp_Cellar -> Burned Run Plank Bridge (z=24.8 -> 3.0)",
               color="#ffd27d", fontsize=7.2, fontweight="bold", ha="center",
               bbox=dict(boxstyle="round,pad=0.22", facecolor="#1d120e", edgecolor=HAZARD, lw=1.0), zorder=14)

    for v in views_main + views_ruins:
        if v["zone"] != "t3":
            continue
        code = v["out"].split("_")[0]
        if code not in ("09", "12", "R03", "R04"):
            continue
        col = "#ff8552" if code.startswith("R") else "#ffe27a"
        lo_offs = {"09": (2.2, 1.5), "12": (-4.5, 2.4), "R03": (2.4, -1.6), "R04": (2.2, 1.6)}
        draw_camera(ax_lo, (v["eye"][0], v["eye"][2]), (v["at"][0], v["at"][2]), code, color=col, r_cone=4.2, offset=lo_offs.get(code, (2.2, 1.5)))

    # Legend bar across bottom
    legend_els = [
        Line2D([0], [0], marker="s", color="w", markerfacecolor=DEVISER, markersize=10, label="Rare Devisers Guildhouse (Lived)"),
        Line2D([0], [0], marker="s", color="w", markerfacecolor=RUIN, markersize=10, label="Gutted Ruin / Unlit Delve (Player Exploration)"),
        Line2D([0], [0], marker="*", color="w", markerfacecolor=AMBER, markersize=12, label="Tended Last Lamp Border"),
        Line2D([0], [0], marker="o", color="w", markerfacecolor="#ff8552", markersize=8, label="New Ruin Exploration Shot (R01–R15)"),
        Line2D([0], [0], marker="o", color="w", markerfacecolor="#ffe27a", markersize=8, label="Pass 3 Showcase Shot (01–23)"),
    ]
    fig.legend(handles=legend_els, loc="lower center", ncol=5, frameon=True, facecolor=PANEL_BG, edgecolor="#303846",
               labelcolor=INK, fontsize=8.5, bbox_to_anchor=(0.5, 0.01))
    plt.tight_layout(rect=[0, 0.05, 1, 1])
    out = os.path.join(OUT_DIR, "PLAN_01_T3_Guildhouse_and_Cellar.png")
    fig.savefig(out, dpi=160, facecolor=BG)
    plt.close(fig)
    print("Saved:", out)


def build_sheet2_burned(views_main, views_ruins):
    fig = plt.figure(figsize=(21, 11.5), dpi=160)
    fig.patch.set_facecolor(BG)
    gs = fig.add_gridspec(2, 2, height_ratios=[1.45, 0.85], hspace=0.28, wspace=0.16)
    ax_up = fig.add_subplot(gs[0, 0])
    ax_lo = fig.add_subplot(gs[0, 1])
    ax_sec = fig.add_subplot(gs[1, :])

    # -------- UPPER BURNED DRUM 4.0 (y = -5.90 m bridge & -19.79 m ash floor) --------
    style_axes(ax_up, (-28, 28), (-28, 29),
               "SHEET 2A · BURNED RUN (DELVE #6) — UPPER DRUM 4.0",
               "Plank Bridge (y = -5.90 m) -> Intact White Stack -> 72-Step Spiral -> Ash Floor (y = -19.79 m)")

    ax_up.add_patch(Circle((0, 0), T3_R_DRUM, facecolor=DELVE_DARK, edgecolor=HAZARD, lw=1.8, zorder=2))
    # Collapsed scorched gallery stubs & slumped mud walls around perimeter
    for gi in range(12):
        ang = math.radians(gi * 30.0 + 12.0)
        rx, rz = math.cos(ang) * 19.5, math.sin(ang) * 19.5
        if gi % 2 == 0:
            ax_up.scatter([rx], [rz], s=70, marker="s", color="#5e4c3e", edgecolor="#2b211a", zorder=4)
    # 42 pairs of burnt iron hinges scattered in ash!
    hxs, hzs = [], []
    for hi in range(42):
        ha = math.radians(hi * 8.4 + 4.0)
        hr = 6.5 + ((hi * 3.7) % 15.8)
        hx, hz = math.cos(ha) * hr, math.sin(ha) * hr
        if math.hypot(hx, hz - 7.2) > 3.2:
            hxs.append(hx)
            hzs.append(hz)
    ax_up.scatter(hxs, hzs, s=14, marker="x", color="#a39b95", alpha=0.85, zorder=5, label="42 Hinge Pairs")

    # Swept timber plank bridge (z = 3.0..24.8, y = -5.90)
    ax_up.add_patch(Rectangle((-1.25, 3.0), 2.5, 21.8, facecolor="#785b3a", edgecolor=GOLD, lw=1.2, zorder=7))
    ax_up.text(0.0, 15.0, "SWEPT PLANK BRIDGE\n(y = -5.90 m · 14 m over ash)", color=INK, fontsize=7.2,
               fontweight="bold", ha="center", va="center", rotation=90, zorder=8)
    ax_up.scatter([0.0], [24.9], s=140, marker="*", color=AMBER, edgecolor="#ffffff", lw=0.8, zorder=12)
    ax_up.text(0.0, 26.8, "Cellar Breach & LastLamp_Cellar", color=AMBER, fontsize=7.5, fontweight="bold", ha="center")

    # Intact 6-floor White Ancient Stack (r = 3.08 m)
    ax_up.add_patch(Circle((0, 0), 3.08, facecolor="#e6e2d8", edgecolor=CYAN, lw=1.8, zorder=9))
    ax_up.add_patch(Circle((0, 0), 0.58, facecolor="#5a6068", edgecolor="#1a1d22", lw=0.8, zorder=10))
    ax_up.text(0.0, -5.8, "INTACT WHITE STACK (Did Not Burn!)\nTable + Inverted Celadon Cup · 72-Step Spiral Stair",
               color=CYAN, fontsize=7.3, fontweight="bold", ha="center",
               bbox=dict(boxstyle="round,pad=0.2", facecolor="#0d141a", edgecolor=CYAN, lw=0.8), zorder=11)

    # Fire-breached Floor Hole & 18.7 m Knotted Rope at (0, +7.2)
    ax_up.add_patch(Circle((0.0, 7.2), 2.0, facecolor="#090708", edgecolor=HAZARD, lw=2.0, ls="--", zorder=9))
    ax_up.text(7.5, 6.2, "FIRE-BREACHED FLOOR HOLE\n18.7 m Knotted Yak-Hair Rope\n(Descend to Drum 4.1)",
               color="#ff998a", fontsize=7.2, fontweight="bold", ha="left",
               bbox=dict(boxstyle="round,pad=0.2", facecolor="#1c0f10", edgecolor=HAZARD, lw=0.9), zorder=12)
    ax_up.annotate("", xy=(2.1, 7.2), xytext=(7.2, 6.6), arrowprops=dict(arrowstyle="-|>", color=HAZARD, lw=1.4), zorder=12)

    # Player exploration path arrows on Upper Drum
    ax_up.annotate("", xy=(0, 3.2), xytext=(0, 24.0), arrowprops=dict(arrowstyle="-|>", color=CYAN, lw=2.0, ls="--"), zorder=11)
    ax_up.annotate("", xy=(0, 5.2), xytext=(0, 3.0), arrowprops=dict(arrowstyle="-|>", color=CYAN, lw=2.0, ls="--"), zorder=11)

    for v in views_main + views_ruins:
        if v["zone"] != "burned":
            continue
        code = v["out"].split("_")[0]
        if code not in ("13", "14", "15", "R05", "R06", "R07"):
            continue
        col = "#ff8552" if code.startswith("R") else "#ffe27a"
        offs = {"13": (-4.0, 1.5), "14": (-4.2, 3.0), "15": (3.2, 2.2), "R05": (4.2, -1.2), "R06": (4.2, -1.6), "R07": (3.2, 2.0)}
        draw_camera(ax_up, (v["eye"][0], v["eye"][2]), (v["at"][0], v["at"][2]), code, color=col, r_cone=4.8, offset=offs.get(code, (2.5, 1.5)))

    # -------- LOWER BURNED DRUM 4.1 (y = -38.47 m — THE WEIGHT & BAD-AIR PUZZLE LOOP!) --------
    style_axes(ax_lo, (-28, 28), (-28, 28),
               "SHEET 2B · BURNED RUN (DELVE #6) — LOWER DRUM 4.1 (y = -38.47 m)",
               "Light Entry (~75 kg) Across 95 kg Crust -> Mask in Stale Air -> Unbar 240 kg Stone Rib for Heavy Return (~166 kg)")

    ax_lo.add_patch(Circle((0, 0), T3_R_DRUM, facecolor="#141012", edgecolor=WALL_COL, lw=1.4, zorder=1))
    # 2.5 m Ash Pit beneath Charred Crust Span
    pit_a = np.linspace(55, 125, 24)
    pit_poly = [(17.8 * math.cos(math.radians(a)), 17.8 * math.sin(math.radians(a))) for a in pit_a] + \
               [(8.4 * math.cos(math.radians(a)), 8.4 * math.sin(math.radians(a))) for a in reversed(pit_a)]
    ax_lo.add_patch(Polygon(pit_poly, closed=True, facecolor="#240e10", edgecolor=HAZARD, lw=1.2, ls=":", zorder=2))
    ax_lo.text(14.8, 15.8, "2.5 m ASH PIT\n(y = -40.97 m)\nClimb-Out Ladder", color="#ff8e80", fontsize=6.8, ha="center",
               bbox=dict(boxstyle="round,pad=0.18", facecolor="#1c0d0e", edgecolor=HAZARD, lw=0.7), zorder=11)
    ax_lo.annotate("", xy=(6.5, 13.0), xytext=(11.5, 14.8), arrowprops=dict(arrowstyle="-|>", color=HAZARD, lw=1.1), zorder=10)

    # Outer gallery sectors
    # Stale Gallery (wedges 8..13.8)
    ax_lo.add_patch(Polygon(arc_poly(8, 13.5, 15.2, T3_R_DRUM, 32), closed=True,
                            facecolor="#332e1a", edgecolor="#d4b84a", lw=1.5, zorder=3))
    # Gihon Refuge Vault (wedges 14..18.5)
    ax_lo.add_patch(Polygon(arc_poly(14, 18.2, 15.2, T3_R_DRUM, 24), closed=True,
                            facecolor="#163038", edgecolor=CYAN, lw=1.8, zorder=3))
    # Intact Stone Rib Return (wedges 18.8..26.5)
    ax_lo.add_patch(Polygon(arc_poly(19, 26.2, 15.2, T3_R_DRUM, 32), closed=True,
                            facecolor="#1a3326", edgecolor=SAFE, lw=1.8, zorder=3))

    # Solid Hearth Hub (r = 8.6)
    ax_lo.add_patch(Circle((0, 0), 8.6, facecolor="#2b2e33", edgecolor=WALL_COL, lw=1.4, zorder=4))
    ax_lo.text(0.0, -1.2, "HEARTH OF THE FIRE\n(Solid Hub · Rope Landing)\nChalk Mark I + Lantern", color=INK, fontsize=7.0, ha="center", fontweight="bold", zorder=6)

    # 95 kg Charred Crust Span (x = -2.2..+2.2, z = 8.5..17.8)
    ax_lo.add_patch(Rectangle((-2.2, 8.5), 4.4, 9.3, facecolor="#4d261c", edgecolor=HAZARD, lw=2.0, zorder=5))
    ax_lo.text(0.0, 13.2, "95 kg CHARRED\nCRUST SPAN\n(Breaks if Loaded!)", color="#ffd2c8", fontsize=6.8, fontweight="bold", ha="center", va="center", zorder=7)

    # Stone Rib Causeway back to Hearth (wedge 25.5)
    cd = wdeg(25.5)
    ca = math.radians(cd)
    p_c0, p_c1 = polar(8.2, cd), polar(15.6, cd)
    nx, nz = -math.sin(ca) * 1.8, math.cos(ca) * 1.8
    ax_lo.add_patch(Polygon([(p_c0[0] - nx, p_c0[1] - nz), (p_c0[0] + nx, p_c0[1] + nz),
                             (p_c1[0] + nx, p_c1[1] + nz), (p_c1[0] - nx, p_c1[1] - nz)],
                            closed=True, facecolor="#254a36", edgecolor=SAFE, lw=1.5, zorder=5))

    # Barred Door at wedge 18.6
    bd0, bd1 = polar(15.2, wdeg(18.6)), polar(24.8, wdeg(18.6))
    ax_lo.plot([bd0[0], bd1[0]], [bd0[1], bd1[1]], color=GOLD, lw=3.8, zorder=9)
    bm = polar(20.0, wdeg(18.6))
    ax_lo.text(bm[0] - 4.0, bm[1] - 4.2, "BARRED IRON DOOR\n(Unbar from INSIDE Vault!)", color=GOLD, fontsize=6.8, fontweight="bold", ha="center",
               bbox=dict(boxstyle="round,pad=0.18", facecolor="#1c160d", edgecolor=GOLD, lw=0.9), zorder=11)

    # Labels inside Lower Drum 4.1 zones
    sgx, sgz = polar(20.2, wdeg(10.8))
    ax_lo.text(sgx, sgz, "CO2 STALE GALLERY\nChalk Mark II · Flame Dims\nDevisers' Mask Required",
               color="#ffe896", fontsize=6.5, fontweight="bold", ha="center", va="center",
               bbox=dict(boxstyle="round,pad=0.16", facecolor="#1c190e", edgecolor="#d4b84a", lw=0.6, alpha=0.88), zorder=11)
    vhx, vhz = polar(20.2, wdeg(16.0))
    ax_lo.text(vhx, vhz, "GIHON REFUGE VAULT\n1 Glowing Strip · 90.5 kg Hoard\n42kg Bullion · 14.5kg Ewer\n22kg Standard · 12kg Cold-Cell",
               color=CYAN, fontsize=6.2, fontweight="bold", ha="center", va="center",
               bbox=dict(boxstyle="round,pad=0.18", facecolor="#0d1b20", edgecolor=CYAN, lw=0.7, alpha=0.92), zorder=11)
    srx, srz = polar(20.0, wdeg(23.5))
    ax_lo.text(srx, srz, "INTACT STONE RIB RETURN\nRated 240 kg Concrete\nSafe Heavy Haul Route!",
               color=SAFE, fontsize=6.6, fontweight="bold", ha="center", va="center",
               bbox=dict(boxstyle="round,pad=0.16", facecolor="#0d1f16", edgecolor=SAFE, lw=0.6, alpha=0.88), zorder=11)

    # Route Arrows: Blue dashed = Light In (~75 kg); Green solid = Smart Heavy Return (~166 kg)
    in_pts = [(0, 6.2), (0, 17.6), (-8.5, 18.2), (-16.8, 10.5), (-19.2, -3.5)]
    for i in range(len(in_pts) - 1):
        ax_lo.annotate("", xy=in_pts[i + 1], xytext=in_pts[i],
                       arrowprops=dict(arrowstyle="-|>", color=CYAN, lw=2.0, ls="--"), zorder=10)
    out_pts = [(-18.2, -8.5), (-12.5, -15.8), (-1.5, -19.8), (11.8, -16.0), (14.2, -11.5), (5.5, -4.5)]
    for i in range(len(out_pts) - 1):
        ax_lo.annotate("", xy=out_pts[i + 1], xytext=out_pts[i],
                       arrowprops=dict(arrowstyle="-|>", color=SAFE, lw=2.4, ls="-"), zorder=10)

    for v in views_main + views_ruins:
        if v["zone"] != "burned":
            continue
        code = v["out"].split("_")[0]
        if code not in ("16", "17", "R08", "R09", "R10", "R11"):
            continue
        col = "#ff8552" if code.startswith("R") else "#ffe27a"
        offs = {"16": (-3.2, -1.6), "17": (-3.6, 2.2), "R08": (3.4, -1.8), "R09": (3.8, 1.8), "R10": (-3.6, 2.2), "R11": (3.6, -2.0)}
        draw_camera(ax_lo, (v["eye"][0], v["eye"][2]), (v["at"][0], v["at"][2]), code, color=col, r_cone=4.6, offset=offs.get(code, (2.5, 1.5)))

    # -------- BOTTOM PANEL: VERTICAL CROSS-SECTION (y = +10 m Dome down to y = -44 m T2 Ring!) --------
    ax_sec.set_facecolor(PANEL_BG)
    ax_sec.set_xlim(-28, 52)
    ax_sec.set_ylim(-44.5, 12.0)
    ax_sec.grid(True, color=GRID, lw=0.5, ls="--", alpha=0.6)
    ax_sec.tick_params(colors=MUTED, labelsize=7.5)
    for sp in ax_sec.spines.values():
        sp.set_color("#303846")
    ax_sec.set_xlabel("Radial Distance West (+Z, metres from T3/Burned Drum Centre)", color=MUTED, fontsize=8.5)
    ax_sec.set_ylabel("Height relative to T3 Ring Floor (m)", color=MUTED, fontsize=8.5)
    ax_sec.set_title("SHEET 2C · VERTICAL SECTION: TERRACE THREE -> BURNED DRUMS 4.0 & 4.1 -> TERRACE TWO CLEARANCE",
                     color=INK, fontsize=11, fontweight="bold", loc="left", pad=8)

    # T3 Deck, Hall of the Device + Glass Dome, East Cloister, Sunken Garden, Leaning Neck
    ax_sec.add_patch(Rectangle((39.7, -0.4), 8.7, 0.4, facecolor="#4c4636", edgecolor=GOLD, lw=1.0))
    ax_sec.add_patch(Rectangle((27.3, 0.0), 12.4, 4.6, facecolor=DEVISER, edgecolor=GOLD, lw=1.2))
    # Glass dome arc over Hall (r = 33.5, radius 5.95)
    da = np.linspace(0, math.pi, 32)
    ax_sec.plot(33.5 + 5.95 * np.cos(da), 4.6 + 4.85 * np.sin(da), color=CYAN, lw=2.2)
    ax_sec.text(33.5, 2.3, "Hall of the Device\n(y = 0..9.4 m)", color=SUN, fontsize=7.5, fontweight="bold", ha="center")
    ax_sec.text(44.0, 1.5, "West\nDeck", color=GOLD, fontsize=7.2, ha="center")

    # Lower Storey & Cellar
    ax_sec.add_patch(Rectangle((25.9, -3.18), 15.2, 3.0, facecolor="#362c22", edgecolor=GOLD, lw=1.0))
    ax_sec.text(33.5, -1.7, "Lower Storey (-3.18 m)", color=INK, fontsize=7.2, ha="center")
    ax_sec.add_patch(Rectangle((24.8, -5.90), 9.8, 2.6, facecolor=RUIN, edgecolor=AMBER, lw=1.4))
    ax_sec.text(29.8, -4.6, "Cellar (-5.90 m)", color=AMBER, fontsize=7.2, fontweight="bold", ha="center")

    # Leaning Neck & Sunken Garden
    ax_sec.add_patch(Rectangle((-16.6, -3.18), 33.2, 14.5, facecolor="#262c34", edgecolor=WALL_COL, lw=1.2))
    ax_sec.text(0.0, 4.2, "Leaning Ancient Neck (Sealed Above T3)", color=MUTED, fontsize=8.0, fontweight="bold", ha="center")
    ax_sec.plot([16.6, 25.4], [-3.18, -3.18], color="#68c254", lw=3.0)
    ax_sec.text(21.0, -2.0, "Sunken Garden\n(Beans)", color="#82e06e", fontsize=7.0, ha="center")

    # Upper Burned Drum 4.0 (-19.79 .. -3.18)
    ax_sec.add_patch(Rectangle((-24.9, -19.79), 49.8, 16.61, facecolor=DELVE_DARK, edgecolor=HAZARD, lw=1.3))
    # Plank bridge
    ax_sec.plot([3.0, 24.8], [-5.90, -5.90], color=GOLD, lw=3.5)
    ax_sec.text(14.0, -4.6, "Plank Bridge (-5.90 m)", color=GOLD, fontsize=7.2, fontweight="bold", ha="center")
    # Intact White Stack
    ax_sec.add_patch(Rectangle((-3.08, -19.79), 6.16, 16.61, facecolor="#dcd8ce", edgecolor=CYAN, lw=1.6))
    ax_sec.text(0.0, -11.5, "Intact\nWhite\nStack\n(72-Step\nSpiral)", color="#111419", fontsize=7.0, fontweight="bold", ha="center", va="center")
    ax_sec.text(-14.0, -12.0, "UPPER BURNED DRUM 4.0\nAsh Floor (-19.79 m) · 42 Hinge Pairs", color="#d8a8a0", fontsize=7.6, ha="center")

    # Knotted Rope down Fire-Breached Hole at z = +7.2
    ax_sec.plot([7.2, 7.2], [-19.79, -38.47], color=AMBER, lw=2.4, ls="--")
    ax_sec.text(10.8, -28.5, "18.7 m Knotted\nYak-Hair Rope", color=AMBER, fontsize=7.3, fontweight="bold", ha="left")

    # Lower Burned Drum 4.1 (-38.47 .. -21.87)
    ax_sec.add_patch(Rectangle((-24.9, -38.47), 49.8, 16.60, facecolor="#181214", edgecolor=WALL_COL, lw=1.2))
    ax_sec.add_patch(Rectangle((8.4, -40.97), 9.4, 2.5, facecolor="#2e1012", edgecolor=HAZARD, lw=1.4))
    ax_sec.plot([8.5, 17.8], [-38.47, -38.47], color=HAZARD, lw=3.2)
    ax_sec.text(13.2, -37.1, "95 kg Charred Crust", color="#ff998a", fontsize=7.0, fontweight="bold", ha="center")
    ax_sec.text(13.2, -40.2, "2.5 m Pit + Ladder", color="#ffb5ab", fontsize=6.6, ha="center")
    ax_sec.add_patch(Rectangle((-24.5, -38.47), 9.3, 4.4, facecolor="#163038", edgecolor=CYAN, lw=1.4))
    ax_sec.text(-19.8, -36.2, "Gihon Vault\n(-38.47 m)", color=CYAN, fontsize=7.0, fontweight="bold", ha="center")
    ax_sec.text(0.0, -35.8, "Hearth", color=INK, fontsize=7.2, fontweight="bold", ha="center")

    # Terrace Two (T2) ring floor clearance line at y = -41.51 m (and headroom -39.63 m)!
    ax_sec.axhline(-41.51, color=SAFE, lw=1.6, ls="-.")
    ax_sec.text(37.0, -40.6, "TERRACE TWO (T2) FLOOR (-41.51 m) · Outer Drum 4.1 Clears +0.61 m Above T2 Headroom!",
                color=SAFE, fontsize=7.6, fontweight="bold", ha="center")

    plt.tight_layout()
    out = os.path.join(OUT_DIR, "PLAN_02_Burned_Run_Delve6_and_Section.png")
    fig.savefig(out, dpi=160, facecolor=BG)
    plt.close(fig)
    print("Saved:", out)


def build_sheet3_lobby_terminus(views_main, views_ruins):
    fig, (ax_l, ax_t) = plt.subplots(1, 2, figsize=(21, 9.8), dpi=160, gridspec_kw={"width_ratios": [1.0, 1.35]})
    fig.patch.set_facecolor(BG)

    # -------- LEFT PANEL: GRAND LOBBY BAZAAR (83 m Rotunda, y = 0.0 / +6.23 m) --------
    style_axes(ax_l, (-48, 48), (-46, 56),
               "SHEET 3A · GRAND LOBBY BAZAAR (r = 41.5 m, y = 0.0 / +6.23 m)",
               "83 m Rotunda · West Stained-Glass Front · Electric Avenue · Great Stair Gap -> First Gallery")

    ax_l.add_patch(Circle((0, 0), 41.5, facecolor="#24272c", edgecolor=WALL_COL, lw=1.8, zorder=2))
    # Translucent stained glass west arc (45..135 deg)
    ga = np.linspace(45, 135, 40)
    ax_l.plot(41.5 * np.cos(np.radians(ga)), 41.5 * np.sin(np.radians(ga)), color=TEAL, lw=4.5, zorder=5)
    ax_l.text(0.0, 44.0, "WEST STAINED-GLASS FRONT (Sand & Teal) + West Gate Terrace", color=TEAL, fontsize=7.4, fontweight="bold", ha="center")
    # Exterior terrace outside West Gate
    ax_l.add_patch(Rectangle((-12.0, 41.5), 24.0, 11.5, facecolor="#302b22", edgecolor=GOLD, lw=1.1, zorder=2))

    # Central 19.4 m Pale Ancient Core + Maroon Handprint Frieze
    ax_l.add_patch(Circle((0, 0), 9.7, facecolor="#d9d5ca", edgecolor="#9e322a", lw=2.6, zorder=6))
    ax_l.text(0.0, 0.0, "PALE ANCIENT CORE\n(r = 9.7 m)\nMaroon Handprint Frieze\n[E] Lay Hand", color="#181b20",
              fontsize=7.3, fontweight="bold", ha="center", va="center", zorder=8)

    # Electric Avenue axis (gate -> core ONLY!)
    ax_l.plot([0, 0], [10.0, 41.2], color="#a8dcff", lw=2.6, ls="--", zorder=5)
    for ez in [14.5, 21.7, 28.9, 36.1]:
        ax_l.scatter([0], [ez], s=48, color="#bfe8ff", edgecolor="#1e3c54", lw=0.8, zorder=7)
    ax_l.text(0.0, 25.5, "ELECTRIC AVENUE\n(Only Electric Lamps)", color="#bfe8ff", fontsize=6.8, fontweight="bold",
              ha="center", bbox=dict(boxstyle="round,pad=0.16", facecolor="#121e2b", edgecolor="#7cc4ff", lw=0.7), zorder=9)

    # First Gallery mezzanine arc (115..225 deg, r = 30.2..41.5)
    fa = np.linspace(115, 225, 36)
    gal_poly = [(41.5 * math.cos(math.radians(a)), 41.5 * math.sin(math.radians(a))) for a in fa] + \
               [(30.2 * math.cos(math.radians(a)), 30.2 * math.sin(math.radians(a))) for a in reversed(fa)]
    ax_l.add_patch(Polygon(gal_poly, closed=True, facecolor="#363125", edgecolor=GOLD, lw=1.4, alpha=0.82, zorder=4))
    ax_l.text(-35.5, -2.0, "FIRST GALLERY\n(y = +6.23 m)", color=GOLD, fontsize=7.2, fontweight="bold", ha="center", rotation=90, zorder=8)

    # Rare Devisers' Window on First Gallery
    ax_l.scatter([-28.4], [14.5], s=95, marker="s", color=AMBER, edgecolor="#ffffff", lw=0.8, zorder=10)
    ax_l.text(-28.4, 9.5, "Devisers' Window\n& Board of Pictures", color=AMBER, fontsize=6.8, fontweight="bold", ha="center", zorder=11)

    # Great Stair along 130 deg (r = 20.5 -> 28.3) + 2.1 m air gap + cedar ladder!
    s0, s1, s2 = polar(20.5, 130.0), polar(28.3, 130.0), polar(30.4, 130.0)
    ax_l.plot([s0[0], s1[0]], [s0[1], s1[1]], color="#ece8dc", lw=5.5, zorder=8)
    ax_l.plot([s1[0], s2[0]], [s1[1], s2[1]], color=HAZARD, lw=3.0, ls=":", zorder=9)
    ax_l.text(-19.5, 25.0, "GREAT STAIR\n+ 2.1 m Air Gap\n& Cedar Ladder", color="#ffd0c8", fontsize=6.8, fontweight="bold", ha="center",
              bbox=dict(boxstyle="round,pad=0.16", facecolor="#1d1212", edgecolor=HAZARD, lw=0.7, alpha=0.9), zorder=12)

    # 6 Grounded 2-Storey Shops + 10 Market Stalls
    for deg in [18.0, 32.0, 46.0, 126.0, 140.0, 154.0]:
        sx, sz = polar(35.2, deg)
        ax_l.scatter([sx], [sz], s=90, marker="s", color="#9c6a3c", edgecolor=GOLD, lw=0.8, zorder=6)
    stalls = [(8.5, 28.5), (-8.5, 28.5), (16.5, 23.5), (23.5, 15.5), (24.0, 4.5), (-22.5, 6.5), (-19.5, -9.5), (18.5, -11.5), (14.5, 10.5), (-14.0, 22.0)]
    ax_l.scatter([p[0] for p in stalls], [p[1] for p in stalls], s=50, marker="^", color="#d66844", edgecolor="#1e1410", lw=0.7, zorder=7)

    # King's Rope Hoist + Flooded Grate
    ax_l.scatter([11.8], [16.6], s=90, marker="D", color=GOLD, edgecolor="#111", lw=0.8, zorder=8)
    ax_l.text(14.5, 18.5, "King's Rope\n& Toll", color=GOLD, fontsize=6.8, fontweight="bold", ha="left", zorder=9)
    ax_l.scatter([-13.2], [-4.5], s=85, marker="X", color="#5094c4", edgecolor="#ffffff", lw=0.7, zorder=8)
    ax_l.text(-13.2, -8.5, "Sealed Flooded\nVault Grate", color="#85c4f0", fontsize=6.6, ha="center", zorder=9)

    # North Passage -> Terminus Hall
    ax_l.annotate("", xy=(-46.0, 0.0), xytext=(-39.5, 0.0), arrowprops=dict(arrowstyle="-|>", color=AMBER, lw=3.0), zorder=11)
    ax_l.text(-42.5, -4.5, "To Terminus\nHall ->", color=AMBER, fontsize=7.0, fontweight="bold", ha="center", zorder=11)

    for v in views_main + views_ruins:
        if v["zone"] != "lobby":
            continue
        code = v["out"].split("_")[0]
        col = "#ff8552" if code.startswith("R") else "#ffe27a"
        offs = {"18": (0.0, 3.8), "19": (3.8, 2.5), "20": (3.6, -2.2), "R15": (-3.8, 3.2)}
        draw_camera(ax_l, (v["eye"][0], v["eye"][2]), (v["at"][0], v["at"][2]), code, color=col, r_cone=6.5, offset=offs.get(code, (3.0, 2.5)))

    # -------- RIGHT PANEL: TERMINUS HALL (79.7 m) & CRUSHED-END DELVE #1 (51 m) --------
    style_axes(ax_t, (-136, 6), (-28, 28),
               "SHEET 3B · TERMINUS HALL (x = 0..-79.7 m) & CRUSHED-END DELVE #1 (x = -79.7..-130.5 m)",
               "Three Travertine Platforms · Twin Derelict Railbeds · LastLamp_Terminus -> Collapsed Wreck -> Shifting Ribs -> Carters' Carriage")

    # Standing Terminus Hall platforms & sunken railbeds
    ax_t.add_patch(Rectangle((-79.7, -24.0), 79.7, 48.0, facecolor="#1a1c20", edgecolor=WALL_COL, lw=1.4, zorder=1))
    for z0, h in [(-24.0, 12.5), (-5.5, 11.0), (11.5, 12.5)]:
        ax_t.add_patch(Rectangle((-79.7, z0), 79.7, h, facecolor="#2f2c26", edgecolor="#736a5a", lw=0.9, zorder=2))
    # Twin sunken steel rails
    for tz in [-8.5, 8.5]:
        ax_t.plot([-78.0, -1.0], [tz - 1.05, tz - 1.05], color="#8fa0b0", lw=1.4, zorder=3)
        ax_t.plot([-78.0, -1.0], [tz + 1.05, tz + 1.05], color="#8fa0b0", lw=1.4, zorder=3)
    # 3 Cross-walkways
    for bx in [-12.0, -42.0, -72.0]:
        ax_t.add_patch(Rectangle((bx - 2.2, -11.5), 4.4, 6.0, facecolor="#5e4b34", edgecolor=GOLD, lw=0.6, zorder=4))
        ax_t.add_patch(Rectangle((bx - 2.2, 5.5), 4.4, 6.0, facecolor="#5e4b34", edgecolor=GOLD, lw=0.6, zorder=4))
    # 3 Caravan Braziers + 4 Serai Alcove Stalls
    for cx in [-18.0, -42.0, -66.0]:
        ax_t.scatter([cx], [1.8], s=85, marker="o", color="#ff7a29", edgecolor="#ffe08a", lw=1.0, zorder=6)
    for sx in [-14.0, -30.5, -47.0, -63.5]:
        ax_t.add_patch(Rectangle((sx - 3.2, 19.2), 6.4, 4.4, facecolor="#3e3326", edgecolor=GOLD, lw=0.9, zorder=4))
    ax_t.text(-40.0, 21.4, "CARAVANSERAI ALCOVE STALLS (South Platform)", color=GOLD, fontsize=7.4, fontweight="bold", ha="center", zorder=6)
    ax_t.text(-40.0, 0.0, "CENTRAL FREIGHT PLATFORM (3 Caravan Braziers)", color=INK, fontsize=7.8, fontweight="bold", ha="center", zorder=5)
    ax_t.text(-40.0, -17.8, "NORTH PLATFORM · Sunken Twin Steel Railbeds", color=MUTED, fontsize=7.4, ha="center", zorder=5)

    # LastLamp_Terminus bulkhead wall at x = -79.7
    ax_t.plot([-79.7, -79.7], [-24.0, 24.0], color=HAZARD, lw=3.0, zorder=7)
    ax_t.scatter([-79.0], [-3.2], s=140, marker="*", color=AMBER, edgecolor="#ffffff", lw=0.8, zorder=10)
    ax_t.text(-76.5, -14.0, "LAST LAMP\nTERMINUS\n(Border)", color=AMBER, fontsize=7.2, fontweight="bold", ha="center",
              bbox=dict(boxstyle="round,pad=0.2", facecolor="#1c140e", edgecolor=AMBER, lw=0.9), zorder=11)

    # CRUSHED-END DELVE #1 (x = -79.7 .. -130.5)
    # Part 1: Under the Fallen Hull (-79.7 .. -98.5)
    ax_t.add_patch(Rectangle((-98.5, -10.5), 18.8, 21.0, facecolor=RUIN, edgecolor=HAZARD, lw=1.5, zorder=2))
    for fx in [-84.0, -88.2, -92.4, -96.6]:
        ax_t.plot([fx, fx], [-9.8, 9.8], color="#6b5c58", lw=2.8, ls="--", zorder=4)
    ax_t.text(-89.0, 7.6, "PART 1: FALLEN HULL\nCollapsed Ribs & Rubble", color="#ffb5a8", fontsize=7.0, fontweight="bold", ha="center", zorder=7)

    # Part 2: The Shifting Ribs (-98.5 .. -116.5) — 130 kg cracked centre span vs Solid North Bypass!
    ax_t.add_patch(Rectangle((-116.5, -10.5), 18.0, 21.0, facecolor="#1f1214", edgecolor=HAZARD, lw=1.2, zorder=2))
    ax_t.add_patch(Rectangle((-116.5, -10.5), 18.0, 7.1, facecolor="#1b3628", edgecolor=SAFE, lw=1.8, zorder=4))
    ax_t.text(-107.5, -7.2, "SOLID NORTH SLEEPER\nBYPASS (Safe Route!)", color=SAFE, fontsize=6.9, fontweight="bold", ha="center", va="center", zorder=7)
    ax_t.add_patch(Rectangle((-116.0, -3.1), 18.0, 6.2, facecolor="#4d261c", edgecolor=HAZARD, lw=1.8, ls="--", zorder=4))
    ax_t.text(-107.0, 0.0, "130 kg SHIFTING RIBS\n(Dust Tell · 2.6 m Pit Below)", color="#ffd2c8", fontsize=6.8, fontweight="bold", ha="center", va="center", zorder=7)

    # Part 3: Carters' Carriage (-116.5 .. -130.5)
    ax_t.add_patch(Rectangle((-130.5, -10.5), 14.0, 21.0, facecolor="#1b2630", edgecolor=CYAN, lw=1.6, zorder=2))
    ax_t.add_patch(Rectangle((-128.8, -2.35), 8.8, 4.7, facecolor="#d6d2c6", edgecolor=GOLD, lw=1.8, zorder=6))
    ax_t.text(-124.2, 6.8, "PINNED CARTERS' CARRIAGE\nWaybill + 4.5 kg Brass Stamp", color=CYAN, fontsize=6.7, fontweight="bold", ha="center", va="center",
              bbox=dict(boxstyle="round,pad=0.18", facecolor="#0d1820", edgecolor=CYAN, lw=0.7), zorder=9)
    ax_t.annotate("", xy=(-124.2, 2.5), xytext=(-124.2, 4.5), arrowprops=dict(arrowstyle="-|>", color=CYAN, lw=1.2), zorder=9)

    # Smart exploration arrow along North Bypass
    ax_t.annotate("", xy=(-118.0, -5.5), xytext=(-81.0, -5.5), arrowprops=dict(arrowstyle="-|>", color=SAFE, lw=2.2, ls="-"), zorder=9)

    for v in views_main + views_ruins:
        if v["zone"] != "terminus":
            continue
        code = v["out"].split("_")[0]
        col = "#ff8552" if code.startswith("R") else "#ffe27a"
        offs = {"21": (0.0, -5.5), "22": (0.0, 5.5), "23": (2.5, -6.5), "R12": (0.0, -6.0), "R13": (0.0, -7.8)}
        draw_camera(ax_t, (v["eye"][0], v["eye"][2]), (v["at"][0], v["at"][2]), code, color=col, r_cone=7.5, offset=offs.get(code, (0.0, 5.0)))

    plt.tight_layout()
    out = os.path.join(OUT_DIR, "PLAN_03_Lobby_Bazaar_and_Terminus_Delve1.png")
    fig.savefig(out, dpi=160, facecolor=BG)
    plt.close(fig)
    print("Saved:", out)


def main():
    v_main = load_views("views.json")
    v_ruins = load_views("views_ruins.json")
    build_sheet1_t3(v_main, v_ruins)
    build_sheet2_burned(v_main, v_ruins)
    build_sheet3_lobby_terminus(v_main, v_ruins)
    print("ALL 3 ARCHITECTURAL FLOOR PLAN SHEETS GENERATED!")


if __name__ == "__main__":
    main()
