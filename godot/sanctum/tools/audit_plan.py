#!/usr/bin/env python3
"""The numbers behind the Sanctum's interior plan (kits/ancients/targets/sanctum/PLAN-INTERIORS.md), checked by hand
arithmetic before a wall is drawn: does the light reach, do the suites have a front, can the people get out, does the stalk
stand, how long is the walk. Runs in under a second, reads nothing, writes nothing. `python3 godot/sanctum/tools/audit_plan.py`
The measures are 8ar0-sanctum-plan.js's (SANCTUM.DIM). Copy it for the next great building: a plan's faults are cheapest here."""
import math as m

SH, RP, YP = 5.0, 400.0, 30.0
TIERS = [(266.7, 24, 16.0), (246.7, 18, 12.0), (226.7, 12, 12.0)]   # points' radius, storeys, prow cut
Q, CLEFT, WC, WR = 0.7, 8.0, 120.0, 28.0
RK, YS0, YS1 = 66.7, 75.0, 345.0
SIN60 = m.sin(m.pi / 3)


def star(R, tip, cleft=CLEFT):
    vx, vz = Q * R * m.cos(m.pi / 6), Q * R * m.sin(m.pi / 6)
    beta = m.atan2(vz, R - vx)
    face = m.hypot(R - vx, vz) - tip / (2 * m.sin(beta)) - cleft / (2 * m.sin(beta + m.pi / 6))
    area = 3 * Q * R * R - 6 * (tip / 2) ** 2 / m.tan(beta)   # the six cut points off (the seams' fill left out: walls)
    return {"beta": m.degrees(beta), "face": face, "area": area, "d": R * vz / m.hypot(vz, R - vx), "valley": Q * R}


def hexa(R):
    return 1.5 * m.sqrt(3) * R * R


def svf_centre(R, h):
    """the share of an unobstructed horizontal plane's sky light that falls down a shaft of radius R onto its floor's middle"""
    return R * R / (R * R + h * h)


def head(t):
    print("\n== " + t)


head("floors (m2 a storey, storeys, total)")
tot = 0.0
for (R, n, tip) in TIERS:
    s = star(R, tip)
    a = s["area"] - 6 * hexa(WR)
    tot += a * n
    print(f"  tier R {R:5.1f}: {a:9,.0f} x {n:2d} = {a*n/1e6:5.2f} M   long face {s['face']:5.1f} m, point half angle {s['beta']:.1f} deg, valley at {s['valley']:.1f} m")
print(f"  the solid: {tot/1e6:.2f} M m2")

head("the front: lancets and suites (C to G)")
gold, silver, bronze, gun = 250, 750, 1500, 2500
lan = 0
for name, t, mods in (("C D", 0, 2), ("E F G", 1, 3)):
    s = star(TIERS[t][0], TIERS[t][2])
    n = max(3, round(s["face"] / 24.5))
    lan += 12 * n * mods
    print(f"  modules {name}: 12 faces x {n} lancets x {mods} = {12*n*mods}")
G = 12 * star(TIERS[1][0], TIERS[1][2])["face"]
print(f"  lancets in the Houses: {lan} for {gold+silver+bronze+gun:,} suites = one to {5000/lan:.1f}")
print(f"  module G's front: {G:,.0f} m; 250 gold suites, three storeys each, two layers a module = {G/(gold/2):.1f} m of front a suite (a lancet's pitch is 24.5 m)")
wells = 6 * 6 * WR
print(f"  G's wells: {wells:,.0f} m of front more: with both, {(G+wells)/(gold/2):.1f} m a suite")

head("light down a well (48.5 m across, 270 m deep, open at both ends)")
R = WR * 0.95
for lab, y in (("Houses, top (G, 285)", 285), ("Houses, middle (E, 225)", 225), ("the Forum (C, 135)", 135), ("the Works (A, 75)", 75)):
    h = YS1 - y
    f = svf_centre(R, h)
    print(f"  {lab:26s} {h:4.0f} m down: {100*f:5.2f}% of the sky, {f*12000:6.0f} lx overcast (12 klx), sun straight in only within {m.degrees(m.atan(2*R/h)):4.1f} deg of the zenith")
a_roof = 6 * 6 * 9.0 * 9.0
print("  the Sunfall (proposed): a ring of heliostats round each well's mouth;")
A_h = 24 * 40.0
flux = A_h * 80000 * 0.9 * 0.92 ** 5
print(f"    24 mirrors x 40 m2 = {A_h:.0f} m2, 80 klx sun, 0.90 and five leaves at 0.92: {flux/1e6:.0f} Mlm a well = {flux*0.35/1800:,.0f} lx mean on the Forum's 1,800 m2 (35% landed)")

head("the stalk: the only ground the solid has")
vol = tot * SH
mass = vol * 0.33          # t/m3 for a heavy masonry-and-metal arcology, contents included
A = 3 * Q * RK * RK
sig = mass * 9.81e3 / (A * 1e6)
print(f"  {vol/1e6:.1f} M m3 at 0.33 t/m3 = {mass/1e6:.1f} Mt on {A:,.0f} m2: {sig:.1f} MPa over the whole star, {sig/0.25:.0f} MPa if a quarter of it is structure, {sig/0.35:.0f} at 35%")
print("  so the Throat's plan leaves at least 30% solid (Ancient material; granite crushes at 150 to 250, C50 concrete works at 25)")

head("ways out")
people = 1500 + 200 + 3000    # residents, court, the Conclave's visitors at a full sitting
stalk_w = 4 * 3.0
print(f"  as planned: one way, through the stalk. {people:,} people, four 3 m stairs at 80 a minute a metre: {people/(stalk_w*80):.1f} min to pass, after up to 270 m of descent (54 storeys, about {270/0.17*0.55/60:.0f} min on foot)")
n_desc = 12; cap = 40; cyc = 2 * 45 / 1.5 + 60
print(f"  the Descents (proposed): two cars a well through its open foot to the podium's garden, 45 m: {n_desc*cap*3600/cyc:,.0f} an hour, and a second way in every sector")

head("walks (m, and minutes at 1.4 m/s; seconds at the game's 6.5 m/s)")
ring = 6 * WC
legs = [("the gate to the Trunk's foot", 346.4 - 20), ("the Trunk to a well's rim (C)", WC - WR * SIN60 - 12), ("the ring concourse, all six wells", ring),
        ("a well to the next", WC), ("a well to its lancet wall, square on", star(*TIERS[1][::2])["d"] - (60 * m.cos(m.radians(41.64 - 90 + 90)) if False else 0) - 0)]
s1 = star(TIERS[1][0], TIERS[1][2])
n = (m.sin(m.radians(s1["beta"])), m.cos(m.radians(s1["beta"])))   # the long face's normal in the point's frame
u, v = WC * m.cos(m.pi / 6), WC * m.sin(m.pi / 6)
legs[-1] = ("a well's centre to the nearest long face (G)", s1["d"] - (u * n[0] + v * n[1]))
s2 = star(TIERS[2][0], TIERS[2][2])
prow = TIERS[2][0] - TIERS[2][2] / (2 * m.tan(m.radians(s2["beta"])))
legs.append(("a well's face to the prow, straight on (H)", WC - WR * SIN60 - (WC * m.sqrt(3) - prow) * 1.0))
for lab, d in legs:
    print(f"  {lab:44s} {d:6.1f} m  {d/1.4/60:4.1f} min  {d/6.5:4.0f} s")
print(f"  the prow stands {prow:.1f} m out, and 120 x root 3 = {WC*m.sqrt(3):.1f}: a straight line out of a well's side face ends in it")

head("the ancestor galleries")
niche = 8000
per_level = 6 * (6 * (WR + 5)) + 12 * 90
print(f"  8,000 niches, one row each side every 3 m: {niche/2*3/1000:.1f} km of gallery; H holds {per_level/1000:.1f} km a level, {3*per_level/1000:.1f} km on its three 10 m levels: too long by half")
print(f"  two rows a side (a figure below, a head above): {niche/4*3/1000:.1f} km: it fits")

head("the Conclave: five thousand seats")
print(f"  0.55 m a seat, 0.95 m a row: {5000*0.55*0.95:,.0f} m2 of seating, {5000*0.55*0.95*1.45:,.0f} with aisles and floor: a hexagon {2*m.sqrt(5000*0.55*0.95*1.45/hexa(1)):.0f} m across its corners; exits at 80 a minute a metre in 8 min: {5000/80/8:.1f} m of door")
