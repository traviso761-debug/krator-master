"""Kyrene's fall: a drag-only re-entry over Krator, to find where each class of debris lands along the track.

Point masses, no lift, an exponential air over a round planet: enough to sort the classes, not to place a piece.
    python3 openworld/kyrene-fall/tools/entry.py
World figures: gravity 7.4 m/s2, 1.6 atm at datum, scale height 8 km (biomes/WORLD.md); radius 4,800 km (the Station,
2,200 km up, is 7,000 km from the centre: core/atmos/SKY-PLAN.md). beta = mass / (Cd x area), kg/m2: ASSUMED per class.
"""
import math

R, G, H = 4.8e6, 7.4, 8000.0
RHO0 = 1.6 * 101325 * 0.029 / (8.314 * 288)      # 1.96 kg/m3
ANGLE = 1.0                                      # degrees below the horizontal at 120 km
HULL = 25000.0                                   # beta of the hull while it holds together
FIRST, LAST = 70e3, 28e3                         # the hull comes apart between these heights, m
FLOOR, REST = 2000.0, 4600.0                     # the ground over most of the track, and at the rest site, m
MAIN = 15000.0                                   # beta of the main wreck, let go last
SKID = 62.0                                      # km the main wreck ploughs over the flat plateau before it stops


def fly(s, beta, stop, dt=0.05):
    """(downrange rad, height, speed, path angle) under drag, down to a height"""
    x, h, v, g = s
    while h > stop:
        q = 0.5 * RHO0 * math.exp(-h / H) * v * v
        grav = G * (R / (R + h)) ** 2
        v, g, h, x = (v + (-q / beta - grav * math.sin(g)) * dt, g + (v / (R + h) - grav / v) * math.cos(g) * dt,
                      h + v * math.sin(g) * dt, x + v * math.cos(g) / (R + h) * dt)
    return x, h, v, g


def hull_at(alt):
    v0 = math.sqrt(G * R * R / (R + 120e3))
    return fly((0.0, 120e3, v0, -math.radians(ANGLE)), HULL, alt)


def main_touch():
    return fly(hull_at(LAST), MAIN, REST)


def land(beta, alt, floor=FLOOR, touch=None):
    """a piece let go at a height: km short of the main wreck's resting place, speed m/s, fall angle deg"""
    touch = touch or main_touch()
    e = fly(hull_at(alt), beta, floor)
    return (touch[0] - e[0]) * R / 1e3 + SKID, e[2], -math.degrees(e[3])


if __name__ == '__main__':
    t = main_touch()
    print('main wreck touches down at %.0f m/s, %.0f deg; a %.0f km skid needs a drag of %.2f of its weight'
          % (t[2], -math.degrees(t[3]), SKID, t[2] ** 2 / (2 * G * SKID * 1e3)))
    for name, beta in (('sheet', 150), ('car', 600), ('house', 2000), ('tower', 7000)):
        a, b = land(beta, FIRST, touch=t), land(beta, LAST, touch=t)
        print('%-6s beta %5d: %5.0f to %4.0f km short of the wreck, %4.0f m/s at %2.0f deg' % (name, beta, a[0], b[0], b[1], b[2]))
