#!/usr/bin/env python3
"""
godot/tools/build_native_civic_law.py -- the `civic-law` native building pack: six magistrate's gaols.

Each gaol (Ruling #110, CONTRABAND-LAW-PENAL-SCOPE s4; ALL-BUILDS-REBUILD-PLAN Queue 3 row 5: "4-tier court hall +
warrant docket + holding cells + Amber-Seal bail/ransom desk") is one placeable prototype with:
  * a COURT HALL entered from the street, its floor rising in four tiers (public floor, the bar and dock, the clerks'
    table, the magistrate's bench on the dais), the bar (rail) across the hall with the dock wicket;
  * a WARRANT / DOCKET OFFICE (pigeonholes of warrants, ledger presses, the clerk's desk);
  * the AMBER-SEAL BAIL / RANSOM DESK (AS-01..12 escrow: a grilled counter with a pass slot and the escrow strongbox),
    with its own street door so families can pay bail without entering the court;
  * HOLDING CELLS (barred fronts with barred gates, each cell a bench) off a cell corridor behind the court;
  * a YARD (walled; the Voth tribunal's is the captive stockade, a log palisade) reached from the cell corridor, with
    a street gate for transfers.
Cultures: iziz-vernacular, highlands-republican (Cantonal Court), voth (Tribunal & Captive Stockade), talia, pylon,
dalab (giant-scale, doors >= 3.6 m). The highlands bore stockade and the pylon slag-pit camp are penal, not here.

Run:  python godot/tools/build_native_civic_law.py        (writes godot/data/buildings/civic-law.glb + .glb.json and
                                                           merges the kits-manifest.json entry)
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _native_building_kit import Opening, Piece, style  # noqa: E402

SRC = ("KIT-RIDE-ALONG-BUILDINGS.md ({key}); core/region/CONTRABAND-LAW-PENAL-SCOPE.md s4 Ruling #110, s4.3 Amber-Seal "
       "Ransom/Bail Escrow AS-01..12; settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3 row 5")
IO = {"ruling": "Ruling #110 (CONTRABAND-LAW-PENAL-SCOPE s4); Amber-Seal escrow AS-01..12 (s4.3)",
      "inputs": ["warrants", "detainees", "bail_coin", "ransom_coin"],
      "outputs": ["rulings", "released_detainees", "sentenced_detainees", "escrow_receipts"],
      "station": "court_dais"}


def tiered_dais(p: Piece, x0: float, z0: float, x1: float, z_front: float, y: float, sc: float, role: str = "trim",
                bench_role: str = "plank") -> None:
    """The court's four tiers, rising toward the back wall (z0): tier 1 the dock/bar floor (+0.17), tier 2 the clerks'
    table (+0.34), tier 3 the advocates' step (+0.51), tier 4 the magistrate's bench (+0.68 x sc). Each tier is a solid
    step block spanning x0..x1 (so walkers climb it); the clerks' table and the magistrate's bench and chair stand on
    their tiers."""
    rise = 0.17 * sc
    depth = (z_front - z0)
    tiers = [0.34, 0.24, 0.2, 0.22]           # fractions of the depth, front to back
    zz = z_front
    tops = []
    for k, f in enumerate(tiers):
        zb = zz - depth * f
        top = y + rise * (k + 1)
        p.box(role, ((x0 + x1) / 2, top / 2, (zz + zb) / 2), (x1 - x0, top, zz - zb))   # solid from the ground
        tops.append((zb, zz, top))
        zz = zb
    # clerks' table on tier 2, magistrate's bench (a long high desk) + chair on tier 4
    zb2, zf2, t2 = tops[1]
    p.table((x0 + x1) / 2, (zb2 + zf2) / 2, min(3.2, (x1 - x0) * 0.55), 0.7, 0.76 * sc, y=t2)
    zb4, zf4, t4 = tops[3]
    bw = min(4.0, (x1 - x0) * 0.7)
    p.box(bench_role, ((x0 + x1) / 2, t4 + 0.55 * sc, zf4 - 0.25), (bw, 1.1 * sc, 0.12), chamfer=True)
    p.box(bench_role, ((x0 + x1) / 2, t4 + 1.08 * sc, zf4 - 0.42), (bw + 0.1, 0.06, 0.5), chamfer=True, collide=False)
    p.bench((x0 + x1) / 2, (zb4 + zf4) / 2 - 0.1, bw * 0.8, 0.5, 0.48 * sc, y=t4, back=True)


def gaol(key: str, culture: str, *, name: str, W: float, Dc: float, Db: float, Yw: float, court_h: float,
         cell_h: float, court_roof: str, court_axis: str = "x", hall_w: float = 8.0, n_cells: int = 3,
         sc: float = 1.0, corridor: float = 2.3, stockade: bool = False, loggia: float = 0.0, dome: bool = False,
         style_over: dict | None = None, extra=None) -> Piece:
    st = style(culture, **(style_over or {}))
    p = Piece(key, st, "magistrate_court", SRC.format(key=key), name=name, family="gaol",
              types=["magistrate_court", "gaol"], wealth=0.6)
    p.io = dict(IO)
    t = st.wall_t
    tp = max(0.2, t * 0.6)                     # interior partitions
    y0 = p.ground_slab(-W / 2 - 0.2, -Db - 0.2, W / 2 + 0.2, Dc + 0.2 + loggia)
    dh = st.door_h

    # ---- block A: the court (outer x -W/2..W/2, z 0..Dc) --------------------------------------------------------
    hx0, hx1 = -hall_w / 2, hall_w / 2
    bail_door_u = (W / 2 + hall_w / 2) / 2 + tp / 2       # street door of the bail office (front wall u = x)
    front = [Opening(0.0, kind="door", w=max(st.door_w, 1.8 * sc), pair=True, style="banded", approach=2.4),
             Opening(bail_door_u, kind="door", w=st.door_w, approach=2.4, inside=1.6),
             Opening(-bail_door_u, kind="window", grille=True)]
    side_win = [Opening(-Dc / 4, kind="window", grille=True), Opening(Dc / 4, kind="window", grille=True)]
    hall_door_x = hx1 - 1.3 * sc                              # dock door in the back wall, beside the dais
    back = [Opening(-hall_door_x, kind="door", w=st.door_w, approach=1.15, inside=1.8, out=1, style="iron")]
    # (back wall runs +x -> -x so u = -x)
    cA = t / 2
    p.rect_walls(-W / 2 + cA, 0 + cA, W / 2 - cA, Dc - cA, court_h,
                 sides={"front": front, "back": back, "left": side_win, "right": side_win})
    yA = y0 + court_h
    # partitions (full storey height) with doors into the hall
    iz0, iz1 = t, Dc - t
    p.wall((hx0 - tp / 2, iz0), (hx0 - tp / 2, iz1), court_h, t=tp, role="wall_in", probe=False,
           openings=[Opening((iz1 - iz0) / 2 - 2.2 * sc, kind="door", w=st.door_w, approach=1.3, inside=1.3)])
    p.wall((hx1 + tp / 2, iz1), (hx1 + tp / 2, iz0), court_h, t=tp, role="wall_in", probe=False,
           openings=[Opening(-((iz1 - iz0) / 2 - 2.6 * sc), kind="door", w=st.door_w, approach=1.3, inside=1.3)])
    # ---- court hall fittings ----
    zbar = iz0 + (iz1 - iz0) * 0.5
    tiered_dais(p, hx0 + 0.05, iz0, hx1 - 2.0 * sc, zbar - 0.9 * sc, y0, sc)
    p.court_bar((hx0, zbar), (hx1, zbar), gap_u=-0.2 * sc, gap_w=1.1 * sc, h=1.0 * sc)
    # the dock: a railed pen on the right of the bar, beside the dock door
    dk = hx1 - 1.0 * sc
    p.balustrade((dk - 0.9 * sc, zbar - 0.15), (dk - 0.9 * sc, iz0 + 2.3 * sc), y0, h=1.05 * sc, spacing=0.18)
    # public benches either side of the central aisle (aisle >= 2.2 m clear from the main door)
    for row in range(3):
        zz = zbar + 1.1 * sc + row * 1.15 * sc
        if zz > iz1 - 2.4:
            break
        for sx in (-1, 1):
            bx = sx * (1.4 * sc + (hall_w / 2 - 1.6 * sc) / 2)
            p.bench(bx, zz, hall_w / 2 - 1.9 * sc, 0.42 * sc, 0.45 * sc, back=True)
    p.room("court_hall", hx0, iz0, hx1, iz1, y0, yA - 0.05, fixtures=2)
    # ---- docket office (left) ----
    dx0, dx1 = -W / 2 + t, hx0 - tp
    p.pigeonholes((dx0 + dx1) / 2, iz0 + 0.25, min(2.4, dx1 - dx0 - 0.4), 1.4 * sc, y_base=0.9 * sc)
    p.shelves(dx0 + 0.25, (iz0 + iz1) / 2 + 0.2, min(3.0, iz1 - iz0 - 3.5), 0.4, 2.1 * sc, ry=math.pi / 2, goods="ledgers")
    p.desk((dx0 + dx1) / 2 - 0.2, iz1 - 1.0 * sc, 1.4 * sc, 0.7 * sc, ry=math.pi)
    p.room("warrant_docket", dx0, iz0, dx1, iz1, y0, yA - 0.05, fixtures=1)
    # ---- Amber-Seal bail / ransom office (right): grilled counter across, strongbox behind ----
    bx0, bx1 = hx1 + tp, W / 2 - t
    zc = iz0 + (iz1 - iz0) * 0.42
    cw = (bx1 - bx0) - 1.1 * sc
    p.counter(bx0 + cw / 2, zc, cw, 0.65, 1.05 * sc, ry=0.0, grille=True, grille_h=1.0 * sc)
    p.strongbox(bx0 + 0.7, iz0 + 0.8, s=0.7 * sc)
    p.strongbox(bx0 + 1.6 * sc, iz0 + 0.7, s=0.55 * sc)
    p.shelves(bx1 - 0.25, iz0 + 1.6 * sc, 1.6, 0.4, 2.0 * sc, ry=-math.pi / 2, goods="ledgers", n=4)
    p.bench(bx1 - 0.35, iz1 - 2.6 * sc, 1.8 * sc, 0.42 * sc, 0.45 * sc, ry=math.pi / 2)
    p.room("amber_seal_bail_desk", bx0, iz0, bx1, iz1, y0, yA - 0.05, fixtures=1)

    # ---- block B: holding cells (outer x -W/2..W/2, z -Db..0, side walls butt A's back wall) ----------------------
    # centre-line z range: the skipped front line sits inside A's back wall, so the side walls end on A's back face
    # (z = 0). The right wall runs +z -> -z, its u counted from its middle; the yard door opens on the corridor.
    cB = t / 2
    rz0, rz1 = -Db + cB, cB
    right_mid = (0.0 + (-Db + t)) / 2
    yard_door = [Opening(right_mid + corridor / 2, kind="door", w=st.door_w, approach=2.4, inside=1.6, style="iron")]
    p.rect_walls(-W / 2 + cB, rz0, W / 2 - cB, rz1, cell_h, skip=("front",),
                 sides={"right": yard_door, "back": [Opening(-W / 2 + 2.0 + i * (W - 4.0) / max(1, n_cells - 1),
                                                             kind="window", w=0.5 * sc, h=0.4 * sc, sill=cell_h - 0.75 * sc,
                                                             grille=True, arch="flat") for i in range(n_cells)]})
    yB = y0 + cell_h
    # cells: partitions from the back wall to the bar line, barred fronts with gates
    cz_front = -corridor
    cx0, cx1 = -W / 2 + t, W / 2 - t
    cw_ = (cx1 - cx0 - (n_cells - 1) * tp) / n_cells
    for i in range(n_cells):
        a = cx0 + i * (cw_ + tp)
        b = a + cw_
        if i > 0:
            p.wall((a - tp / 2, -Db + t), (a - tp / 2, cz_front), cell_h, t=tp, role="wall_in", probe=False)
        p.cell_front((a, cz_front), (b, cz_front), min(cell_h - 0.05, (dh + 0.3)), gate_u=0.0, gate_w=0.95 * sc,
                     cell=f"cell{i}")
        p.bench((a + b) / 2, -Db + t + 0.3 * sc, cw_ - 0.3, 0.5 * sc, 0.45 * sc)
        p.barrel(b - 0.4, cz_front - 0.5, r=0.2, h=0.45)
        p.room(f"cell{i}", a, -Db + t, b, cz_front - 0.06, y0, yB - 0.05, fixtures=1)
    # bar over the cell row (the bars' collider spans the full front, the gate is drawn closed)
    p.room("cell_corridor", cx0, cz_front + 0.06, cx1, 0.0, y0, yB - 0.05, fixtures=2)

    # ---- roofs ----------------------------------------------------------------------------------------------------
    if court_roof == "gable":
        p.roof_gable(-W / 2, 0.0, W / 2, Dc, yA, axis=court_axis)
        oh, pa = st.overhang, math.radians(st.pitch_deg)
        a_low = yA - oh * math.tan(pa)
    elif court_roof == "hip":
        p.roof_hip(-W / 2, 0.0, W / 2, Dc, yA)
        oh, pa = st.overhang, math.radians(st.pitch_deg)
        a_low = yA - oh * math.tan(pa)
    else:
        p.roof_flat(-W / 2, 0.0, W / 2, Dc, yA)
        if st.cornice:
            p.cornice(-W / 2, 0.0, W / 2, Dc, yA - 0.3)
        a_low = yA
        if dome:
            p.roof_dome(0.0, (iz0 + zbar) / 2 + 0.5, min(hall_w, Dc) * 0.3, yA + 0.25, drum_h=0.9)
    if court_roof in ("gable", "hip"):
        # the cell block's lean-to rises toward the court, its high edge under the court's back eave
        tB = 0.14
        avail = a_low - 0.12 - tB / math.cos(math.radians(8)) - yB
        pitch_b = math.degrees(math.atan(max(0.06, avail) / Db))
        pitch_b = max(4.0, min(pitch_b, 22.0))
        p.roof_shed(-W / 2, -Db, W / 2, 0.0, yB, pitch=pitch_b, high="front", high_fill=False, oh_high=0.0)
        assert yB + Db * math.tan(math.radians(pitch_b)) < a_low + 0.02, f"{key}: cell-block lean-to above the court eave"
    else:
        p.roof_flat(-W / 2, -Db, W / 2, 0.0, yB, parapet_sides=("back", "left", "right"))
        assert yB + 0.25 + 0.3 < yA, f"{key}: cell block roof not clearly below the court roof"

    # ---- ornament ----
    if st.ornament:
        p.band(-W / 2, 0.0, W / 2, Dc, yA - (0.75 if court_roof == "flat" else 0.45), 0.3)

    # ---- yard ------------------------------------------------------------------------------------------------------
    gate = Opening(0.0, kind="gate", w=2.4 * sc, approach=2.4, inside=1.8)
    yx0, yx1 = W / 2, W / 2 + Yw
    if stockade:
        r = 0.14
        p.box("paving", ((yx0 + 0.2 + yx1 - 2 * r) / 2, 0.03, -Db / 2), (yx1 - 2 * r - yx0 - 0.2, 0.06, Db - 4 * r), collide=False)
        p.palisade((yx0 + 0.05, -r), (yx1 - r, -r), h=3.4 * sc, r=r, gates=[Opening(0.3, kind="gate", w=2.4 * sc)])
        p.palisade((yx1 - r, -r), (yx1 - r, -Db + r), h=3.4 * sc, r=r)
        p.palisade((yx1 - r, -Db + r), (yx0 + 0.05, -Db + r), h=3.4 * sc, r=r)
        p.post(yx1 - 1.6, -Db + 1.4, 1.8, 0.2, y0=0.06)          # tether post
    else:
        tc = t * 0.8
        p.box("paving", ((yx0 + 0.2 + yx1 - tc) / 2, 0.03, -Db / 2), (yx1 - tc - yx0 - 0.2, 0.06, Db - 2 * tc), collide=False)
        p.compound_wall(yx0 + tc / 2, -Db + tc / 2, yx1 - tc / 2, -tc / 2, 3.2 * sc, t=tc,
                        gates={"front": [gate]}, skip=("left",))
    p.trough((yx0 + yx1) / 2 + 0.8, -Db + 1.2, 1.4)
    p.room("yard", yx0, -Db, yx1, 0.0, 0.0, 3.0, enclosed=False, fixtures=0)

    # ---- loggia / porch on the street front ----
    if loggia > 0:
        h_l = court_h * 0.72
        n_b = 5
        ty = 0.3
        p.arcade((-W / 2 + 0.2, Dc + loggia - 0.25), (W / 2 - 0.2, Dc + loggia - 0.25), n_b, h_l, t=0.5, y0=None)
        p.roof_flat(-W / 2 + 0.2 - 0.25, Dc, W / 2 - 0.2 + 0.25, Dc + loggia, y0 + h_l, t=ty, parapet=0.5,
                    parapet_sides=("front", "left", "right"))
    if extra:
        extra(p)
    return p


def vern_extra(p: Piece) -> None:
    # striped awning over the bail-office street door, a lantern bracket at the main door
    st = p.style
    W = 16.0
    x = (W / 2 + 4.0) / 2
    p.awning(x - 1.1, 10.0 + 0.02, x + 1.1, 10.0 + 1.3, p.y0 + st.door_h + 0.35, p.y0 + st.door_h + 0.75)


def build() -> list:
    pieces = [
        gaol("vern_magistrate_gaol", "iziz-vernacular", name="Iziz magistrate's court and gaol", W=16.0, Dc=10.0, Db=7.0,
             Yw=7.0, court_h=4.2, cell_h=3.0, court_roof="gable", court_axis="x", extra=vern_extra),
        gaol("hl_rep_magistrate_gaol", "highlands-republican", name="Cantonal Court", W=15.0, Dc=11.0, Db=7.0, Yw=6.5,
             court_h=4.6, cell_h=3.2, court_roof="gable", court_axis="x"),
        gaol("voth_magistrate_gaol", "voth", name="Voth Tribunal and Captive Stockade", W=17.0, Dc=11.0, Db=7.5, Yw=9.0,
             court_h=4.8, cell_h=3.3, court_roof="flat", stockade=True, n_cells=4),
        gaol("tal_magistrate_gaol", "talia", name="Talian magistracy and gaol", W=17.0, Dc=11.0, Db=7.0, Yw=7.0,
             court_h=5.2, cell_h=3.4, court_roof="flat", dome=True, loggia=3.0, n_cells=3),
        gaol("pyl_magistrate_gaol", "pylon", name="Pylon magistrate's court and gaol", W=16.0, Dc=10.0, Db=7.0, Yw=7.0,
             court_h=4.4, cell_h=3.26, court_roof="flat", n_cells=4,
             style_over={"window": (1.2, 1.2, 1.2, False)}),
        gaol("dalab_gaol", "dalab", name="Dalab gaol", W=21.0, Dc=13.0, Db=9.0, Yw=9.0, court_h=5.6, cell_h=4.4,
             court_roof="hip", hall_w=10.5, n_cells=3, sc=1.4, corridor=3.0),
    ]
    return pieces


def check(pieces, meta_path: Path) -> None:
    import json
    doc = json.loads(meta_path.read_text(encoding="utf-8"))
    for p in pieces:
        pm = doc["prototypes"][f"{p.key}#0"]
        doors = [x for x in pm["lighting"]["portals"] if x["kind"] == "door"]
        assert len(doors) >= 5, f"{p.key}: {len(doors)} doors"
        min_h = 3.6 if p.culture == "dalab" else 2.2
        for d_ in doors:
            if d_.get("archway"):
                continue
            assert d_["h"] >= min_h - 1e-3, f"{p.key}: door {d_['id']} only {d_['h']} m (min {min_h})"
            assert d_["w"] >= 0.9, f"{p.key}: door {d_['id']} only {d_['w']} m wide"
        assert pm["tris"] <= 40000, f"{p.key}: {pm['tris']} tris"
        assert pm["lighting"]["bounds"][1] == 0.0 or abs(pm["lighting"]["bounds"][1]) < 0.005
        names = {r["name"] for r in pm["rooms"]}
        for need in ("court_hall", "warrant_docket", "amber_seal_bail_desk", "cell_corridor", "yard"):
            assert need in names, f"{p.key}: no {need} room"
        assert len(pm["cellGates"]) >= 3, f"{p.key}: {len(pm['cellGates'])} cells"
        assert pm["venue"] == "magistrate_court" and "gaol" in pm["types"]
        print(f"  ok {p.key}: {pm['w']}x{pm['d']}x{pm['h']} m, {pm['tris']} tris, {len(doors)} doors, "
              f"{len(pm['cellGates'])} cells, rooms {sorted(names)}")


if __name__ == "__main__":
    ps = build()
    if "--dry" in sys.argv:
        for p in ps:
            c = p.compile()
            m = c["meta"]
            print(f"  {p.key}: {m['w']}x{m['d']}x{m['h']} m, {sum(len(x['idx']) // 3 for x in c['prims'])} tris, "
                  f"{len([q for q in p.portals if q['kind'] == 'door'])} doors, {len(p.rooms)} rooms")
        sys.exit(0)
    glb, meta = K.write_pack("civic-law", ps, title="Civic law: magistrate's courts and gaols", culture="mixed")
    check(ps, meta)
    print("civic-law OK")
