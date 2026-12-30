"""WHERE PEOPLE ARE in the citadel, room by room: read by make_walk.py, which finds the floor under every one of these and the way to it, and writes them to
data/walk.json for cd_sim_plan.gd. All in the axes of the zone, on its own floor. A place is a list of spots; the first of a place are taken first where the act says so
(a keeper's own, the head of a line).
    at(x, z, tx, tz, how, y)         stands there and looks at (tx, tz); y: which floor, over the zone's own level, where there are several
    row(n, x0, z0, x1, z1, fx, fz, how, y)     n of them from the one place to the other, all looking along (fx, fz)
    ring(n, x, z, r, how, first, out)       n round a middle, looking in (or out), the first at `first` degrees (0: +x, 90: +z)
    seat(x, z, fx, fz, how, h)       sits there, looking along (fx, fz), on whatever is drawn there up to .72 over the floor, or h over the zone's own level
    seats(n, x0, z0, x1, z1, fx, fz, how, h)
    lie(x, z, fx, fz, h)             lies there, the feet along (fx, fz)
    wheel(x, z, fx, fz, y)           walks where he is, y over the floor
    sits(pattern, how)               a seat for everything of the zone that can be sat on and whose id fits
`how` is a movement of cd_folk.gd, or several with | between them: one is taken by who it is and by the hour."""
Z = {}


def at(x, z, tx, tz, how='stand', y=None):
    return [('at', x, z, tx - x, tz - z, how, y)]


def row(n, x0, z0, x1, z1, fx, fz, how='stand', y=None):
    return [('at', x0 + (x1 - x0) * i / max(1, n - 1), z0 + (z1 - z0) * i / max(1, n - 1), fx, fz, how, y) for i in range(n)]


def sits(pattern, how='sit'):
    return [('thing', pattern, 0, 0, 0, how, None)]


def ring(n, x, z, r, how='stand', first=0, out=False, seat=False, h=None):
    import math
    o = []
    for i in range(n):
        a = math.radians(first + 360 * i / n)
        c, s = math.cos(a), math.sin(a)
        o.append(('seat' if seat else 'at', x + r * c, z + r * s, c if out else -c, s if out else -s, how, h))
    return o


def seat(x, z, fx, fz, how='sit|sittalk', h=None):
    return [('seat', x, z, fx, fz, how, h)]


def seats(n, x0, z0, x1, z1, fx, fz, how='sit|sittalk', h=None):
    return [('seat', x0 + (x1 - x0) * i / max(1, n - 1), z0 + (z1 - z0) * i / max(1, n - 1), fx, fz, how, h) for i in range(n)]


def about(c, pts, how='cross', h=None):
    """seats at these points, all turned to the middle c"""
    return [('seat', x, z, c[0] - x, c[1] - z, how, h) for x, z in pts]


def lie(x, z, fx, fz, h=None):
    return [('lie', x, z, fx, fz, 'sleep', h)]


def wheel(x, z, fx, fz, y):
    return [('wheel', x, z, fx, fz, 'walk', y)]


def _but(spots, *no):
    """all but these: where a way or a trunk is in the row"""
    return [q for i, q in enumerate(spots) if i not in no]


def pair(x, z, dx, dz, d=1.05, how='talk|folded|tell', y=None):
    """two who talk: the middle between them, and the line they stand on"""
    import math
    l = math.hypot(dx, dz)
    ux, uz = dx / l * d / 2, dz / l * d / 2
    return at(x - ux, z - uz, x, z, how, y) + at(x + ux, z + uz, x, z, how, y)


def up(y, spots):
    """the same, one floor or more higher"""
    return [(k, a, b, c, d, how, y if k == 'at' else h) for k, a, b, c, d, how, h in spots]


# ------------------------------------------------------------------------------------------------- the household below
Z['under'] = {
    'hall.table': seats(32, 30.1, -13.75, 58.0, -13.65, 0, 1, 'sitdrink|sit|sittalk') + seats(32, 30.1, -11.22, 58.0, -11.42, 0, -1, 'sitdrink|sit|sittalk'),
    'hall.urns': at(48.4, -4.2, 48.4, -3, 'stir') + at(50.3, -4.2, 50.3, -3, 'water') + at(55.4, -4.2, 55.4, -3, 'knead') + at(53.2, -4.2, 53.2, -3, 'tend'),
    'hall.stand': pair(37.5, -18.4, 1, .2) + pair(49.8, -18.2, -.2, 1) + pair(38.6, -7.0, 1, -.3) + pair(56.4, -8.0, .6, 1) + at(50.9, -20.9, 51.2, -22, 'behind') + at(52.3, -20.7, 51.2, -22, 'folded') + pair(31.0, -8.2, .3, 1),
    'men.wash': row(6, 47.6, -.62, 57.4, -.62, 0, -1, 'tend|knead'),
    'men.game': seats(2, 35.8, 16.95, 37.0, 16.95, 0, 1, 'count|sittalk') + seats(2, 35.8, 18.38, 37.0, 18.38, 0, -1, 'sittalk|clap') + at(38.6, 18.9, 36.6, 17.8, 'folded') + at(34.4, 16.4, 36.2, 17.6, 'behind'),
    'men.stove': seats(3, 46.62, 17.85, 46.62, 19.35, 1, 0, 'sitdrink|sit|sittalk') + seats(3, 51.42, 17.85, 51.42, 19.35, -1, 0, 'sit|sittalk|sitdrink') + at(49.0, 16.9, 49, 19, 'sweep'),
    'men.loft': pair(33.2, 1.6, 1, .1) + pair(42.6, 9.4, .2, 1) + pair(53.6, 1.8, 1, -.2) + at(31.6, 9.0, 40, 9, 'sweep') + at(57.6, 9.6, 50, 9, 'folded') + pair(55.0, 17.0, .5, 1),
    'women.wash': row(6, -38.6, -.62, -28.9, -.62, 0, -1, 'tend|knead'),
    'women.sewing': seats(4, -32.0, 8.95, -32.0, 10.45, -1, 0, 'sew|sittalk'),
    'women.loft': pair(-55.6, 3.0, 1, .2) + pair(-46.4, 2.4, .3, 1) + pair(-39.4, 16.6, 1, .1) + pair(-50.6, 16.8, -.4, 1) + at(-56.4, 9.8, -53.6, 9.8, 'folded') + at(-36.0, 3.0, -36.0, 8, 'sweep') + pair(-31.0, 15.8, 1, 1),
    'linen.fold': row(2, -57.5, -18.3, -57.5, -16.9, 1, 0, 'tend|knead') + row(2, -55.75, -18.3, -55.75, -16.9, -1, 0, 'tend|knead') + row(2, -55.5, -8.1, -55.5, -6.7, 1, 0, 'tend|knead') + row(2, -53.72, -8.1, -53.72, -6.7, -1, 0, 'tend|knead'),
    'linen.press': at(-32.45, -12.5, -31.2, -12.5, 'crank') + at(-30.75, -12.5, -32, -12.5, 'mend'),
    'linen.lines': at(-57.18, -9.04, -56.8, -8.0, 'paint') + at(-58.78, -6.64, -56.8, -6.2, 'paint') + at(-57.9, -13.1, -59.1, -12.6, 'mend'),
    'linen.keeper': seat(-43.4, -12.0, -.55, -.8, 'write|count'),
    'linen.walls': row(2, -46.5, -18.35, -38.6, -18.35, 0, -1, 'paint|count') + row(1, -52.6, -13.0, -52.6, -13.0, 1, 0, 'paint'),
    'lamps.bench': row(3, -24.78, -39.6, -24.78, -36.4, 1, 0, 'water|tend') + row(2, -23.22, -39.0, -23.22, -37.2, -1, 0, 'tend|water'),
    'lamps.book': at(-24.78, -45.0, -24, -45, 'folded') + at(-23.22, -46.4, -24, -46.4, 'tend'),
    'lamps.tiers': at(-42.95, -43.0, -45, -43, 'lamp') + at(-39.6, -45.95, -39.6, -48, 'lamp') + at(-37.4, -40.9, -36, -39.8, 'lamp'),
    'lamps.oil': at(-54.95, -45.3, -56, -45.3, 'draw') + at(-54.95, -38.4, -56, -38.4, 'draw'),
    'winch.wheel': wheel(-20.45, -13.6, 0, 1, .42) + wheel(-20.45, -12.3, 0, 1, .42),
    'winch.shoulder': at(-19.3, -13.6, -20.4, -13.6, 'crank') + at(-19.3, -12.2, -20.4, -12.2, 'crank'),
    'winch.wait': pair(-17.8, -15.8, 1, .3) + at(-15.2, -20.6, -14.9, -22, 'behind'),
    'long.wait': at(-3.2, -26.2, -3, -30, 'behind') + at(4.8, -29.2, 6, -26, 'folded') + pair(17.4, -26.4, 1, .1),
}

# ------------------------------------------------------------------------------------------------- the kitchens
Z['kitchen'] = {
    'fires': row(5, 16.95, -16.6, 16.95, 1.8, 1, 0, 'stir') + seat(-9.56, -6.24, .25, -1.16, 'sit', .72),
    'spit': at(18.50, -9.72, 19.1, -9.95, 'crank'),
    'table': at(-5.6, -8.66, -5.6, -7.66, 'knead|tend') + at(-2.4, -8.66, -2.4, -7.66, 'tend|knead') + at(0.8, -8.66, 0.8, -7.66, 'knead|tend') + at(4, -8.58, 4, -7.58, 'tend|knead') + at(7.2, -8.66, 7.2, -7.66, 'knead|tend') + row(6, -7.7, -6.22, 9.4, -6.22, 0, -1, 'tend|knead'),
    'oven': at(3.8, -16.63, 3.8, -18, 'knead') + at(1.22, -17.44, 1.6, -18.4, 'mend') + at(-2.6, -17.75, -2.6, -19, 'mend'),
    'pans': at(-18.0, -10.0, -19, -10, 'paint') + at(-18.0, -13.2, -19, -13.2, 'mend'),
    'small': row(2, -6.0, -3.72, -3.2, -3.72, 0, 1, 'tend|knead') + row(2, 2.0, -3.72, 4.6, -3.72, 0, 1, 'knead|tend') + at(9.3, -1.75, 9.3, -2.8, 'draw'),
    'trays': row(8, -8.2, 3.15, 6.2, 3.15, 0, 1, 'wait|tend'),
    'head': at(14.2, -9.6, 17, -8, 'behind') + at(-1.4, -10.4, -1.4, -7, 'behind') + at(8.2, -4.4, 6, -7, 'folded') + at(-9.4, 1.0, -4, -6, 'behind') + at(-2.6, 2.4, -2.6, 4.4, 'folded'),
    'stand': pair(-14.6, 1.2, 1, .2) + pair(12.4, 2.4, .2, 1) + pair(-15.2, -12.0, 1, 1),
    'sweet': at(-13.05, 12.6, -11, 12.6, 'paint') + at(-8.92, 12.0, -11, 12, 'stir') + at(-14.6, 17.35, -14.6, 18.6, 'knead') + at(-6.4, 7.87, -6.4, 7, 'tend'),
    'wash': row(3, 7.0, 11.56, 10.0, 11.56, 0, 1, 'tend|stir') + at(-.32, 8.5, -1, 8.5, 'stir|tend') + at(7.9, 13.64, 7.9, 12.6, 'stir|tend') + at(9.4, 13.64, 9.4, 12.6, 'tend|stir') + at(-.32, 16.8, -1, 16.8, 'stir|tend') + at(12.4, 18.13, 12.4, 19, 'tend') + at(10.4, 18.42, 10.4, 19, 'paint') + at(-.32, 12.6, -1, 12.6, 'tend') + at(1.9, 18.13, 1.9, 19, 'paint|tend') + at(6.4, 8.9, 5, 8.9, 'mend'),
    'taste': seat(-16.6, 30.1, 0, -1, 'read|sitdrink|read'),
    'store': at(-15.0, 25.9, -13.6, 26, 'folded') + at(.2, 30.0, 1.6, 29.6, 'mend') + at(1.9, 22.0, 3.2, 22, 'mend') + at(9.88, 21.4, 10.6, 21.4, 'draw') + at(-6.2, 24.8, -6.2, 26, 'mend') + at(-8.4, 30.85, -8.4, 32, 'paint'),
    'hoist': at(10.5, 26.0, 12, 26, 'wait') + at(11.8, 25.0, 11.8, 26, 'mend'),
}

# ------------------------------------------------------------------------------------------------- the Hall of the Decree
Z['decree'] = {
    'throne': seat(0, 18.15, 0, -1, 'cross', 1.72),
    'beside': at(-4.3, 15.6, 0, 7, 'behind') + at(4.3, 15.6, 0, 7, 'wait'),
    'stone': at(0, 6.2, 0, 14, 'pray') + at(-.75, 4.4, 0, 9, 'wait'),
    'desks': at(-6.42, 7.6, -5, 7.6, 'folded') + at(6.42, 7.6, 5, 7.6, 'folded'),
    'staffs': at(-3.6, 10.2, 0, 6, 'stand') + at(3.6, 10.2, 0, 6, 'stand') + at(-1.6, -20.6, 0, -16, 'stand') + at(1.6, -20.6, 0, -16, 'stand'),
    'guards': at(-11.2, 12.3, -6, 0, 'spear') + at(11.2, 12.3, 6, 0, 'spear') + at(-3.4, -21.3, 0, 0, 'spear') + at(3.4, -21.3, 0, 0, 'spear'),
    'places.w': seats(13, -7.75, 3.0, -7.75, -11.75, 1, 0, 'cross|chant'),
    'places.e': seats(13, 7.75, 3.0, 7.75, -11.75, -1, 0, 'cross|chant'),
    'walk': pair(-12.4, -9.0, .3, 1) + pair(12.4, 1.2, 1, .2) + at(-13.6, 8.6, -16, 8.6, 'behind') + at(13.6, -11.6, 16, -11.6, 'behind') + at(2.6, -14.0, 0, -8, 'wait') + at(-13.2, 16.2, -16, 16.2, 'folded'),
    'dust': at(-14.9, -16, -15.9, -16, 'mend') + at(-14.9, 9.4, -15.9, 9.4, 'sweep') + at(14.9, -8, 15.9, -8, 'sweep') + at(14.9, 11, 15.9, 11, 'mend') + at(.9, -6.0, 0, -6, 'scour') + at(-.9, -11.0, 0, -11, 'scour'),
    # (behind the western screens, on their cushions: the Valide at the tray with the beans in it, who keeps the bank, and whoever of the household has come along)
    'gal.bank': [q for x, z, tx, tz in ((-13.05, -9.27, -13.10, -8.75), (-13.05, -8.06, -13.10, -8.75), (-13.05, -10.47, -12, -10.2), (-13.05, -6.96, -12, -7.2)) for q in seat(x, z, tx - x, tz - z, 'cross', 9.15)] + at(-14.3, -9.6, -13, -9.0, 'behind'),
    'gal.w': [q for x, z, tx, tz in ((-13.05, -.59, -12, -.4), (-13.05, .64, -12, .5), (-13.05, 8.15, -13.10, 8.85), (-13.05, 9.35, -13.10, 8.85), (-13.05, 1.81, -12, 1.5), (-13.05, -1.78, -12, -1.5)) for q in seat(x, z, tx - x, tz - z, 'cross', 9.15)] + at(-13.0, 4.4, -12, 4.4, 'peer|folded', 9.0) + at(-13.0, 5.4, -12, 5.2, 'folded|behind', 9.0),
    'gal.e': row(6, 13.0, -10.0, 13.0, 17.0, -1, 0, 'folded|wait|behind', 9.0),
    'bearers': at(-1.95, 25.6, 0, 20, 'behind') + at(1.95, 25.6, 0, 20, 'behind') + seat(-4.5, 28.6, 1, 0, 'sit') + seat(4.5, 25.4, -1, 0, 'sittalk'),
    'robing': at(-11.4, 29.38, -11.4, 30, 'paint') + at(-13.0, 25.7, -13, 24.4, 'mend'),
    'closet': seat(9.1, 25.2, -1, -.4, 'sit|doze'),
    'gong': at(13.5, 25.95, 13.5, 25, 'beat') + seat(14.6, 27.3, -1, .25, 'sit|doze'),
}

# ------------------------------------------------------------------------------------------------- the Hall of the Two Horns, its balcony and servery
_t = [(z0, z1) for z0, z1 in ((-10.0, -5.15), (-3.35, 1.55), (3.35, 8.3))]
Z['feast'] = {
    'tables': [q for x, f in ((-7.2, -1), (3.3, 1), (-9.2, 1), (5.2, -1)) for z0, z1 in _t for q in seats(6, x, z0, x, z1, f, 0, 'cross')],
    'rounds': [q for x, z in ((-14.9, .6), (-14.9, 6.3), (-14.9, 12.6), (10.9, -3.4), (10.9, 3.2), (10.9, 13.0)) for q in ring(5, x, z, 1.28, 'cross', 20, seat=True)],
    'sun': seat(-2.0, 16.0, 0, -1, 'cross'),
    'high': seats(4, -4.85, 16.0, -8.65, 16.0, 0, -1, 'cross') + seats(4, .65, 16.0, 4.6, 16.0, 0, -1, 'cross'),
    'serve': at(-10.2, -11.6, -8, -9, 'bear') + at(5.9, -11.6, 4, -9, 'water|bear') + at(-5.4, 11.6, -4, 14, 'bear') + at(1.4, 11.6, 0, 14, 'water|bear') + at(12.0, -11.4, 13, -11.4, 'tend') + at(-10.6, 11.2, -8, 14, 'bear') + at(-5.9, 2.4, -7.2, 1, 'water') + at(1.9, 2.4, 3.3, 1, 'water'),
    'rub': at(-18.2, -4.0, -19, -4.0, 'mend') + at(14.2, 6.4, 15, 6.4, 'mend') + at(-5.6, 9.4, -8, 7, 'sweep') + at(2.4, -9.6, 4, -12, 'sweep'),
    'staffs': at(-3.6, -18.2, -2, -10, 'stand') + at(-.6, -18.2, -2, -10, 'stand'),
    'guards': at(-10.9, 14.9, -2, 0, 'spear') + at(6.9, 14.9, -2, 0, 'spear'),
    'music': ring(6, -2.0, -17.4, 1.5, 'cross|clapon', 30, seat=True, h=6.42),
    'blow': seat(-5.2, -17.69, 0, 1, 'horn|horn|cross', 6.61) + seat(1.2, -17.69, 0, 1, 'horn|cross|horn', 6.61),
    'dance': ring(6, -2.0, 0.0, 2.35, 'round|whirl|round|vow', 0),
    'balcony': seats(4, 16.62, -17.0, 16.62, -12.0, 1, 0, 'sit|sittalk') + seats(4, 16.62, -4.0, 16.62, 3.8, 1, 0, 'sittalk|sit') + seats(4, 16.62, 12.0, 16.62, 17.0, 1, 0, 'sit|sittalk') + at(19.4, -5.2, 24, -5, 'behind') + at(19.4, 6.0, 24, 7, 'folded'),
    'servery': row(3, -7.8, 21.66, 3.9, 21.66, 0, -1, 'stir|tend') + row(2, -7.0, 23.95, -4.4, 23.95, 0, -1, 'tend') + row(2, 2.0, 23.95, 4.6, 23.95, 0, -1, 'tend') + at(7.0, 28.45, 7.0, 27.6, 'folded') + at(-11.4, 27.80, -11.4, 28.6, 'tend'),
    'hoist': at(10.55, 25.4, 12, 26, 'wait') + at(10.55, 26.8, 12, 26, 'tend'),
    'line': row(6, -16.6, 23.6, -10.6, 23.6, 0, -1, 'bear|bear|folded'),
}

# ------------------------------------------------------------------------------------------------- the Divan and the Library
Z['divan'] = {
    'seat': at(-11.05, -9.05, -5, -12, 'folded|behind'),      # (beside the seat that is kept, not on it)
    'council': about((-5, -12), [(-5.7, -16.1), (-3.0, -15.7), (-1.15, -13.45), (-1.1, -10.6), (-2.9, -8.45), (-5.7, -7.85), (-8.1, -9.25), (-8.1, -14.8)], 'sit|sittalk'),
    'minutes': seats(4, -10.4, -2.6, -2.0, -2.6, 0, -1, 'write'),
    'staffs': at(3.6, -13.6, -4, -12, 'stand') + at(3.6, -10.4, -4, -12, 'stand'),
    'realm': at(-7.55, -11.0, -5, -12, 'folded') + at(-7.55, -13.0, -5, -12, 'mend'),
    'clerks': seat(10.35, -17.4, 1, 0, 'write') + seat(10.35, -12.0, 1, 0, 'write') + seat(10.35, -6.6, 1, 0, 'write|count'),
    'bench': seats(6, 6.95, -20.8, 6.95, -14.8, 1, 0, 'sit|sittalk|sit|doze'),
    'ante': pair(8.8, -9.4, .3, 1) + pair(13.6, -4.0, 1, .1) + at(14.4, -14.2, 16, -14.2, 'folded'),
    'lattice': at(-11.75, -19.6, -5, -12, 'behind', 6.6) + at(-12.9, -20.8, -5, -12, 'wait', 6.6),
    'song': about((.7, 10.3), [(.7, 7.9), (2.6, 9.0), (2.7, 11.4), (.7, 12.6), (-1.2, 11.5), (-1.3, 9.1)], 'cross|chant'),
    'readers': seat(-2.75, 15.35, .55, -.85, 'read') + seat(-3.8, 20.66, 0, -1, 'read', .52) + seat(11.4, 20.66, 0, -1, 'read', .52) + seat(-13.0, 10.0, 1, 0, 'read', .50) + seat(4.1, 15.35, -.55, -.85, 'read') + seat(3.8, 20.66, 0, -1, 'read|sit', .52),
    'copy': seat(.7, 4.38, 0, 1, 'write', .13),
    'bind': at(-10.62, 15.67, -9.6, 15.57, 'tend') ,
    'wheels': at(-5.75, 9.6, -7.3, 10.3, 'folded') + at(7.1, 9.6, 8.7, 10.3, 'behind'),
    'shelves': row(3, -9.2, .55, 4.8, .55, 0, -1, 'paint|count') + at(12.9, 10.4, 14.6, 10.4, 'mend') + at(-14.2, 2.4, -16, 2.4, 'paint') + at(14.9, 4.8, 16, 4.8, 'paint'),
}

# ------------------------------------------------------------------------------------------------- the Wheel House
Z['wheel'] = {
    'hub': ring(5, 0, 0, 5.35, 'behind|folded|wait', 18) + at(-6.4, -1.0, 0, 0, 'folded') + at(6.4, 1.0, 0, 0, 'behind'),
    'hub.wipe': at(7.25, 2.62, 8, 2.62, 'paint') + at(-2.62, -7.25, -2.62, -8, 'paint') + at(-4.1, 4.1, -5.6, 2.4, 'sweep'),
    'gold.take': at(0, -20.4, 0, -14, 'stand') + at(-1.3, -20.9, 0, -14, 'wait') + at(1.3, -20.9, 0, -14, 'behind') + at(-2.4, -20.2, 0, -14, 'behind') + at(2.7, -20.2, 0, -14, 'behind'),
    'gold.give': at(0, -16.6, 0, -20, 'give|wait') + at(-1.2, -15.6, 0, -20, 'wait') + at(1.2, -15.6, 0, -20, 'wait') + at(-2.4, -15.0, 0, -20, 'wait') + at(-.4, -14.4, 0, -20, 'wait') + at(.9, -13.6, 0, -20, 'folded'),
    'gold': at(-4.6, -17.1, -4.6, -19.4, 'behind') + at(4.4, -17.9, 4.4, -19.4, 'folded') + at(4.0, -12.4, 4.4, -10.8, 'behind'),
    'maps': at(12.55, -14.8, 14, -14.8, 'folded') + at(15.55, -14.0, 14, -14, 'folded') + at(14.0, -12.75, 14, -14, 'behind') + at(16.55, -12.4, 18, -12.4, 'behind'),
    'maps.look': seat(19.70, -14.35, -1, 0, 'sit') + at(18.9, -17.6, 21.9, -18.8, 'behind') + at(11.6, -12.6, 8.6, -11.9, 'folded'),
    'maps.mend': at(8.79, -20.4, 8.5, -20.42, 'paint'),
    'tea.make': at(15.7, .42, 15.7, 1.6, 'water') + at(17.2, .2, 15.7, 1.2, 'wait'),
    'tea': about((11.9, -4.3), [(11.2, -5.1), (12.7, -5.1), (11.2, -3.6), (12.7, -3.6)], 'sup|gab|cross|sup') + about((19.2, -4.3), [(18.5, -5.1), (20.0, -5.1), (18.5, -3.6), (20.0, -3.6)], 'sup|gab|cross|sup') + about((11.9, 4.3), [(11.2, 3.55), (12.7, 3.55), (11.2, 5.1), (12.7, 5.1)], 'sup|gab|cross|sup')
        + about((19.2, 4.3), [(18.5, 3.55), (20.0, 3.55), (18.5, 5.1), (20.0, 5.1)], 'sup|gab|cross|sup') + seat(14.85, 2.3, 0, -1, 'sitdrink') + seat(16.65, 2.3, 0, -1, 'sitdrink'),
    'opal': at(14.25, 15.2, 15.3, 15.2, 'peer') + at(17.2, 15.2, 15.3, 15.2, 'folded') + at(12.07, 19.08, 11.2, 20.4, 'mend') + seats(2, 12.9, 21.05, 14.0, 21.05, 0, -1, 'sit') + seats(2, 16.4, 21.05, 17.5, 21.05, 0, -1, 'sittalk'),
    'dreams': about((0, 15.75), [(2.19, 16.59), (-2.19, 16.59), (-2.19, 14.91), (2.19, 14.91)], 'cross', .17),
    'dreams.desk': seat(4.45, 19.45, .87, .50, 'write', .70),
    'strings': about((-15.2, 15.0), [(-16.7, 12.65), (-14.2, 12.45), (-18.1, 14.8), (-12.5, 14.4), (-17.4, 17.2), (-12.9, 16.9), (-15.1, 18.15)], 'clap|cross|chant'),
    'strings.tune': at(-18.4, 20.8, -18.4, 22, 'mend') + at(-10.06, 20.44, -9.5, 21.4, 'mend') + at(-12.1, 20.8, -12.1, 22, 'mend'),
    'physic': seat(-11.1, -5.28, 0, -1, 'write|count') + at(-15.3, -5.7, -15.3, -7, 'mend') + at(-19.92, 1.6, -22, 1.6, 'behind') + at(-19.92, -2.2, -22, -2.2, 'mend'),
    'robes': at(-13.0, -20.85, -13, -22, 'paint') + at(-13.1, -13.4, -13.1, -12.2, 'mend') + at(-20.18, -10.2, -21, -10.2, 'paint'),
}

# ------------------------------------------------------------------------------------------------- the Sultan's floor
Z['sultan'] = {
    'ring': at(-10.6, -1.4, 0, 0, 'behind') + at(10.6, 1.4, 0, 0, 'behind') + seat(-8.2, -8.2, .7, .7, 'sit') + seat(8.2, -8.2, -.7, .7, 'sittalk') + seat(8.2, 8.2, -.7, -.7, 'sit') + seat(-8.2, 8.2, .7, -.7, 'sit'),
    'staffs': at(-2.1, -13.9, 0, -20, 'stand') + at(2.1, -13.9, 0, -20, 'stand'),
    'guards': at(12.6, -16.4, 16, -16, 'spear') + at(-1.95, -11.2, 0, -16, 'spear') + at(1.95, -11.2, 0, -16, 'spear') + at(12.6, -13.2, 16, -14, 'spear'),
    'ante': about((5.6, -17.3), [(6.0, -18.6), (6.75, -16.95), (5.1, -16.35), (4.6, -17.8)]) + seats(5, 3.0, -21.45, 9.6, -21.45, 0, 1, 'sit|sittalk') + at(1.3, -14.9, 1.3, -16, 'folded'),
    'stair': seat(14.1, -14.2, 1, 0, 'sit|doze') + at(15.6, -10.9, 17, -9.8, 'behind'),
    'hoist': at(-17.2, -18.8, -17.4, -17, 'behind') + seat(-13.66, -13.2, -1, 0, 'sit|doze') + at(-20.8, -11.2, -21, -10, 'mend'),
    'dice': seat(17.6, 4.86, 0, -1, 'sitdrink|sit', .55) + seat(17.6, -3.8, 0, 1, 'sit', .38) + at(15.9, -6.3, 17.6, -3.8, 'wait') + at(14.5, 4.4, 17.6, 4.4, 'behind') + at(18.34, -6.12, 18, -7.4, 'mend') + seat(15.72, .9, 1, 0, 'sit|sittalk', .48) + seat(19.48, .9, -1, 0, 'sit|sittalk', .48) + seat(15.68, -.5, 1, 0, 'sit|sittalk', .48) + seat(19.52, -.5, -1, 0, 'sit|sittalk', .48),
    'robes': at(-20.9, -4.0, -22, -4, 'paint') + at(-16.75, -1.4, -17.6, -1.4, 'mend') + at(-14.75, -4.9, -13.6, -4.9, 'paint') + at(-15.61, 4.71, -15, 5.4, 'mend') + at(-18.9, 2.6, -17, 3.1, 'paint'),
    'levee': at(1.6, 14.4, 0, 20, 'stand') + at(0.94, 14.29, 1.6, 14.4, 'mend') + at(2.9, 14.6, 1.6, 14.4, 'give|wait') + at(-2.6, 14.3, 1, 14.4, 'wait') + at(4.6, 14.9, 1.6, 14.4, 'folded') + at(-4.6, 14.2, 1, 14.4, 'behind'),
    'chair': seat(7.42, 18.76, -.94, .34, 'sit', .47),      # (on the day bed, cd_cabinet.gd takht)
    'bay': seat(1.80, 23.52, 1, .12, 'cross', .47),
    'bath': at(-14.4, 13.0, -18, 15, 'wait') + at(-15.4, 19.6, -18, 17, 'scour'),
    'plain': seat(16.65, 20.25, 1, -.2, 'sit|read'),
    'linen': at(18.9, 12.75, 19, 11.6, 'knead') + seat(17.8, 12.3, .5, -.8, 'sew') + at(15.4, 13.1, 15.4, 14.4, 'paint'),
}

# ------------------------------------------------------------------------------------------------- the Court of Cups, the valets, what was given
Z['cups'] = {
    'court': about((9.2, -10.65), [(8.45, -11.5), (9.75, -11.6), (10.35, -10.4), (9.35, -9.4), (8.2, -10.15)]) + seats(2, -14.95, -15.3, -14.95, -14.2, 1, 0) + seats(2, -14.95, -9.2, -14.95, -8.1, 1, 0) + pair(-6.6, -11.8, 1, .4) + at(1.0, -5.2, 1, -8, 'behind') + at(6.0, -17.4, 1.2, -12, 'folded'),
    'boots': seat(-9.98, 7.62, 1, .05, 'sew|rub') + seat(-8.02, 7.84, -1, -.05, 'sew') + seat(-9.98, 9.0, 1, 0, 'sitdrink|sit') + seat(-8.02, 9.1, -1, 0, 'sittalk|sitdrink') + seat(-8.02, 6.95, -1, 0, 'rub|sit'),
    'valets': at(-10.3, 18.7, -9.3, 20.4, 'stand|folded') + at(-7.8, 18.75, -8.8, 20.4, 'folded|talk') + at(-11.57, 13.12, -10.95, 13.2, 'tend') + at(-6.2, 11.4, -7.05, 12.8, 'folded') + at(-14.7, 12.6, -16, 12.9, 'stand') + at(-3.2, 7.0, -2, 7.0, 'scour'),
    'given': seat(7.2, 11.8, 0, -1, 'sew', .374) + at(2.97, 13.91, 1.1, 14.0, 'paint') + at(11.69, 16.08, 13.0, 16.7, 'paint') + at(6.6, 6.2, 7.2, 11.8, 'behind'),
}

def _carpet():
    """on the two banks of the Hall of Tiles' stream: who sells behind their tables, who buys across the water (make_garden_carpet.py sets them there)"""
    import json
    import os
    o, n = [], [0, 0]
    for what, x, z, fx, fz in json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'garden.json'), encoding='utf-8'))['seats']:
        s = what == 'sells'
        how = (['gab|count', 'nod', 'gab|scribe', 'cross|count', 'gab'] if s else ['cross|sup', 'gab', 'sup|cross', 'nod', 'gab|cross', 'cross'])[n[s] % (5 if s else 6)]
        n[s] += 1
        o += seat(x, z, fx, fz, how, .115)
    return o


# ------------------------------------------------------------------------------------------------- the waiting wing
Z['waiting'] = {
    'loggia': seats(2, -18.15, -14.1, -18.15, -12.9, -1, 0, 'sit|sittalk|doze') + seats(2, -18.15, -11.0, -18.15, -10.0, -1, 0) + seats(2, -18.15, -7.1, -18.15, -6.1, -1, 0) + seats(2, -20.4, 5.0, -20.4, 6.0, 1, 0) + seats(2, -20.4, 8.4, -20.4, 9.4, 1, 0) + pair(-19.6, 1.0, .1, 1) + at(-20.2, -17.0, -24, -17, 'behind'),
    'felt': about((-9.35, -17.5), [(-9.55, -19.6), (-8.15, -19.35), (-7.3, -18.1), (-7.4, -16.6), (-8.35, -15.75), (-9.8, -15.45), (-11.0, -16.3), (-11.4, -17.65), (-10.85, -19.0)], 'cross|sitdrink'),
    'tile': _carpet(),
    'cabinet': about((-10.8, 11.1), [(-10.75, 9.05), (-9.0, 10.05), (-9.0, 12.05), (-10.7, 13.15), (-12.45, 12.1), (-12.5, 10.15)]) + seats(4, -16.25, 9.0, -16.25, 14.2, 1, 0),
    'glass': seats(3, -15.6, 17.65, -13.2, 17.65, 0, 1) + seats(3, -8.4, 17.65, -6.0, 17.65, 0, 1) + seats(3, -8.2, 25.5, -5.6, 25.5, 0, -1, 'sit|sittalk|doze') + at(-12.9, 21.6, -10.7, 21.6, 'behind'),
    'ushers': about((13.9, -17.6), [(12.75, -18.95), (12.75, -17.6), (12.75, -16.3), (15.05, -18.95), (15.05, -17.6), (15.05, -16.3)], 'sit|sitdrink|sittalk') + at(7.6, -17.5, 6.6, -17.5, 'folded') + at(17.4, -21.0, 19, -22.4, 'wait') + at(4.12, -15.5, 3.4, -15.5, 'crank'),
    'stair': at(17.35, -4.98, 17.35, -6.0, 'knead') + at(18.75, -4.98, 18.75, -6.0, 'knead') + at(9.5, -9.35, 9.5, -10.3, 'paint'),
    'corridor': at(1.4, -.9, 2.2, -.9, 'behind') + at(-.3, 20.0, 1, 12, 'behind') + at(1.6, -18.0, 0, -12, 'folded'),
    'silver': seat(9.85, 6.95, 0, 1, 'rub') + seat(11.25, 9.2, -.3, -1, 'rub') + seat(12.6, 6.95, .5, 1, 'rub') + seat(13.95, 9.2, 0, -1, 'rub|sittalk') + seat(15.3, 6.95, -.4, 1, 'rub') + seat(8.5, 9.2, 0, -1, 'rub') + at(18.55, 10.7, 19.6, 10.7, 'read|folded'),
    'tree': at(10.95, 19.35, 12.4, 18.2, 'water') + at(16.2, 23.35, 16.95, 24.02, 'sweep'),
    'ledge': at(9.6, 22.4, 12, 24, 'spear'),
}

# ------------------------------------------------------------------------------------------------- the Pleasure Dome
_o = [(4.15, 11.86), (6.68, 10.63), (8.88, 8.88), (10.63, 6.68), (11.86, 4.15)]
_i = [(4.34, 8.52), (6.76, 6.76), (8.52, 4.34)]
_q = lambda l: [(sx * x, sz * z) for sx, sz in ((1, -1), (-1, -1), (1, 1), (-1, 1)) for x, z in l]
Z['dome'] = {
    'couch': seat(0, 16.9, 0, -1, 'cross', 1.36),
    'by': at(-3.0, 14.3, 0, 0, 'wait') + at(3.0, 14.3, 0, 0, 'wait') + at(-4.4, 17.2, 0, 10, 'behind') + at(4.4, 17.2, 0, 10, 'behind'),
    'inner': about((0, 0), _q(_i), 'cross|sitdrink|clap'),
    'outer': about((0, 0), _q(_o), 'cross|clap|sitdrink'),
    'damsel': seat(-.32, 0, 1, 0, 'cross', -1.16),
    'serve': at(-9.4, -.7, -4, 0, 'wait') + at(9.4, .7, 4, 0, 'wait') + ring(6, 0, 0, 16.6, 'wait', 10),
    'guards': at(18.9, -5.3, 14, -4, 'spear') + at(18.9, 5.3, 14, 4, 'spear') + at(-8.6, 18.8, 0, 0, 'spear') + at(8.9, 18.8, 0, 0, 'spear'),
    'hall': pair(-15.6, -11.2, 1, .4) + pair(15.8, 11.0, .3, 1) + at(-15.0, -15.2, -17, -17, 'behind') + at(15.2, 15.0, 17, 17, 'folded') + at(0, -14.6, 0, 0, 'behind'),
    'mop': at(-11.2, -16.2, -6, -18, 'sweep') + at(12.2, -16.6, 8, -18, 'sweep') + at(-16.6, 9.8, -16, 4, 'sweep') + at(9.2, 13.4, 4, 15, 'sweep'),
    'lattice': seats(3, -22.85, -7.4, -22.85, -4.6, 1, 0, 'sit|sittalk', .62) + seats(3, -22.85, 4.6, -22.85, 7.4, 1, 0, 'sit|sittalk', .62),
    'gallery': about((-24.4, -6.0), [(-24.6, -7.1), (-26.5, -6.8), (-26.3, -5.0), (-24.5, -4.95)]) + about((-24.4, 6.0), [(-24.6, 4.9), (-26.5, 5.2), (-26.2, 7.0), (-24.5, 7.1)]),
    'servery': row(3, -9.65, 23.4, -9.65, 26.2, -1, 0, 'tend|knead') + row(3, 9.65, 23.4, 9.65, 26.2, 1, 0, 'tend|knead') + at(-5.4, 25.52, -5.4, 24.6, 'tend') + at(5.4, 25.52, 5.4, 24.6, 'tend') + at(9.40, 29.03, 10.4, 29.2, 'stir'),
    'servery.sit': seat(-4.0, 29.0, 0, -1, 'sit') + seat(4.4, 29.15, -.3, -1, 'sitdrink'),
    'door': at(24.8, 2.3, 24, -4, 'stand') + at(24.8, -2.3, 24, 4, 'stand'),
    'rotunda': ring(4, 37.5, 0, 5.3, 'behind|folded', 45),
}

# ------------------------------------------------------------------------------------------------- the household
Z['harem'] = {
    'lodge.desk': seat(11.4, -14.75, 0, -1, 'write|count') + at(16.9, -16.4, 17.7, -16.1, 'mend') + at(13.4, -16.9, 12, -15.8, 'folded'),
    'lodge': at(8.6, -20.4, 6, -20.4, 'behind') + pair(13.6, -20.6, 1, .3) + at(18.4, -18.8, 21, -18.8, 'stand'),
    'golden': at(24.4, -20.2, 30, -22, 'stand') + at(24.4, -17.9, 30, -22, 'stand'),
    'court': seats(2, 3.35, -.92, 5.15, -.92, 0, 1, 'sittalk|sit') + seat(-.18, -3.5, -1, 0, 'sittalk') + seat(-1.88, -6.2, 1, 0, 'sit') + seats(2, 2.55, .88, 4.3, .88, 0, -1, 'sittalk|clap')
        + seats(2, -8.05, -.92, -5.45, -.92, 0, 1, 'sit|sittalk') + seats(3, -7.95, .88, -6.3, .88, 0, -1, 'sit|sittalk')[::2] + seat(-1.88, 1.7, 1, 0, 'sit') + seat(-.18, 3.5, -1, 0, 'sit'),
    'court.dice': seat(4.6, 9.6, .3, 1, 'sittalk') + seat(5.3, 11.05, -.3, -1, 'sit|sittalk'),
    'court.walk': pair(7.8, 0.2, .1, 1) + pair(-1.0, -8.5, 1, .1) + at(8.2, 2.9, 4, 2, 'folded') + at(8.3, -6.6, 0, -5, 'behind') + pair(-9.9, -9.4, .3, 1) + pair(8.2, 9.6, .2, 1) + at(-10.2, 4.6, -5, 4, 'folded') + at(.4, 10.4, 0, 0, 'wait'),
    'court.beds': at(7.95, -3.0, 6, -3, 'plant') + at(-4.4, -8.85, -4.4, -7, 'plant') + at(-9.85, 5.8, -8, 5.8, 'water'),
    'school.music': about((14.4, 0), [(11.2, -9.9), (11.2, -8.0), (11.2, -6.1), (11.2, -4.25), (11.2, 4.2), (11.2, 6.1), (11.2, 8.0), (11.2, 9.9)], 'clap|cross|chant'),
    'school.dance': at(14.2, -4.6, 13, 0, 'round|tell') + at(15.4, -1.4, 13, 0, 'whirl|round') + at(15.0, 3.6, 13, 0, 'round|vow') + at(13.4, -2.4, 13, 2, 'folded'),
    'school.mistress': at(14.3, 0.4, 11, 0, 'behind') + seat(15.0, 9.5, 0, -1, 'read|cross'),
    'valide.seat': seat(-1.0, 28.3, 0, -1, 'sit', .46),
    'valide': about((-1, 26), [(-3.05, 27.2), (1.05, 27.2), (-3.35, 25.7), (1.35, 25.7)], 'sit|sittalk') + seats(4, -10.45, 22.7, -10.45, 26.2, 1, 0, 'sit|sittalk') + seats(4, 8.55, 21.4, 8.55, 26.8, -1, 0, 'sittalk|sit') + at(-4.6, 24.0, -1, 26, 'wait') + at(3.0, 23.8, -1, 26, 'folded'),
    'night.beans': seat(13.15, 23.95, 0, -1, 'sit') + seat(14.1, 23.95, 0, -1, 'sit'),
    'night': at(16.4, 20.6, 16.4, 17.4, 'sweep') + at(11.9, 21.8, 12, 23, 'scour') + at(13.0, 17.3, 12.2, 15.3, 'folded'),
    'vision': at(-16.7, 18.9, -16.7, 26, 'behind') + at(-15.4, 18.6, -16.7, 26, 'folded') + at(-18.0, 18.6, -16.7, 26, 'wait') + at(-17.4, 17.5, -16.7, 26, 'folded') + at(-16.0, 17.3, -16.7, 26, 'wait') + at(-14.4, 19.9, -16.7, 26, 'folded'),
    'vision.crank': at(-19.7, 22.75, -20.4, 23.3, 'crank'),
    'first': seat(-6.4, -18.2, 1, 0, 'cross|sitdrink') + seat(-4.55, -18.2, -1, 0, 'cross') + seat(-9.5, -25.05, 0, -1, 'sit', .46) + seat(-3.7, -25.05, 0, -1, 'sit', .46) + at(-3.5, -15.7, -2.6, -15.7, 'folded') + at(-4.9, -21.2, -5, -24, 'scour'),
    'second': seat(-.12, -18.2, 1, 0, 'cross|sitdrink') + seat(1.72, -18.2, -1, 0, 'cross') + seat(2.5, -25.05, 0, -1, 'sit', .46) + at(.3, -15.7, -.7, -15.7, 'folded') + at(1.4, -21.6, 0, -23, 'scour'),
    'princes.desks': seat(-13.32, -6.8, 1, 0, 'read|write') + seat(-13.55, -3.15, 1, 0, 'write|read') + seat(-13.32, 6.8, 1, 0, 'read'),
    'princes.drill': at(-15.25, -9.7, -14.4, -9.7, 'strike') + at(-16.4, -8.3, -14.4, -9.7, 'folded') + seat(-14.6, 10.15, 0, -1, 'count'),
    'princes': at(-19.6, -6.75, -19.9, -8.0, 'mend') + at(-17.6, 3.6, -18.8, 3.0, 'sweep') + seat(-14.8, 8.72, 0, 1, 'sittalk|sit') + seat(-14.6, 10.15, 0, -1, 'sit|count') + at(-16.6, 2.8, -12.6, 2.2, 'behind') + at(-15.0, -1.0, -12.4, -2, 'folded'),
    'winter.chairs': seat(-10.05, -36.0, 1, 0, 'sit') + seat(-7.57, -35.75, -.868, .497, 'sit'),
    'winter': pair(-17.4, -30.0, 1, .5) + pair(-1.2, -30.6, .5, 1) + at(-16.6, -40.4, -13, -38, 'behind') + at(-3.0, -43.4, -6, -40, 'folded') + at(-18.6, -36.0, -13, -36, 'wait'),
    'winter.beds': at(-14.6, -30.4, -13, -32, 'water') + at(-3.2, -41.6, -5, -40, 'plant') + at(-13.8, -42.2, -12, -40.5, 'plant') + at(-15.4, -27.75, -15.4, -26.8, 'folded'),
}

# ------------------------------------------------------------------------------------------------- the great court and the houses round it
_m = [-38.1 + 3.05 * j for j in range(8)]
def _stones(numbers):
    """whoever stands on these of the thousand place-stones of the great wheel, laid as cd_z_court.gd lays them (_stones): back and forth along the water, the first by the
    basin; one looks at the back of whoever is before one"""
    import math
    T22, C22, A0, PITCH, LINES, OUT, CH = 0.41421356, 0.92387953, 8.6, 1.8, 7, 20.6, 0.40
    HALVES = [2.4, 1.5, 1.5, 1.5, 1.7]
    of, n = {}, 0
    for e in (-1.0, 1.0):
        for i in range(4):
            th = math.pi / 8 + math.pi / 4 * i
            m, t = (e * math.sin(th), math.cos(th)), (e * math.cos(th), -math.sin(th))
            rows, long = [], 0.0
            for q in range(LINES):
                j = q if i % 2 == 0 else LINES - 1 - q
                a = A0 + PITCH * (j + 0.5) if j < LINES - 1 else (A0 + PITCH * (LINES - 1) + CH * 0.5 + OUT) * 0.5
                lo, hi = -(a * T22 - HALVES[i] / C22) + 0.72, a * T22 - HALVES[i + 1] / C22 - 0.72
                rows.append((a, lo if q % 2 == 1 else hi, hi if q % 2 == 1 else lo))
                long += hi - lo
            gap = long / 125.0
            u, last = gap * 0.5, (0 if e < 0 else 500) + 125 * (i + 1)
            for a, u0, u1 in rows:
                sg = 1.0 if u1 > u0 else -1.0
                while u < abs(u1 - u0) and n < last:
                    n += 1
                    of[n] = (m[0] * a + t[0] * (u0 + sg * u), m[1] * a + t[1] * (u0 + sg * u), -t[0] * sg, -t[1] * sg)
                    u += gap
                u = max(0.0, u - abs(u1 - u0))
            n = last      # (rounding may leave one or two on the last stone: nobody stands there)
    moves = ['wait', 'folded', 'behind', 'wait', 'stand']
    return [q for i, k in enumerate(numbers) for q in at(round(of[k][0], 3), round(of[k][1], 3), of[k][0] + of[k][2], of[k][1] + of[k][3], moves[i * 7 % 5])]


Z['court'] = {
    'stones': _stones([2, 11, 26, 44, 67, 89, 114, 138, 165, 194, 226, 262, 298, 342, 388, 434, 482, 524, 568, 615, 664, 718, 768, 824, 886, 945]),
    'petitions': [q for z in (_m[4], _m[2], _m[5], _m[3], _m[6], _m[1], _m[7], _m[0]) for q in at(-62.12, z, -64, z, 'wait|tell|bow')],
    'petitions.wait': seats(5, -59.4, -40.6, -59.4, -30.6, -1, 0, 'sit|sittalk|doze') + seats(4, -59.4, -25.6, -59.4, -17.4, -1, 0, 'sittalk|sit|doze') + pair(-60.9, -34.4, .3, 1) + pair(-60.8, -21.0, .2, 1),
    'clerks': [q for z in (-25.5, -31.6, -28.5, -22.4, -34.7, -19.4) for q in seat(-63.7, z, 0, 1, 'write')],
    'clerks.stand': at(-65.8, -17.35, -65.8, -16, 'tend') + at(-66.6, -28.0, -68, -28, 'paint') + at(-66.4, -36.5, -68, -36.5, 'count|folded'),
    'arcade.w': [q for z in (-37.5, -22.6, -12.4, 7.1, 12.0, 27.6) for q in seats(2, -57.78, z - .6, -57.78, z + .6, 1, 0, 'sit|sittalk')] + pair(-54.4, -31.0, 1, .2) + at(-53.6, 12.4, -40, 6, 'behind') + pair(-54.6, 22.4, .2, 1),
    'arcade.e': [q for z in (-37.5, -22.6, -12.4, 7.1, 12.0, 27.6) for q in seats(2, 57.78, z - .6, 57.78, z + .6, -1, 0, 'sittalk|sit')] + pair(54.4, 13.4, 1, .2) + at(53.6, -16.4, 40, -6, 'folded') + pair(54.6, -34.4, .2, 1),
    'iwan.w': seats(4, -66.6, -6.6, -61.4, -6.6, 0, 1, 'sit|sittalk') + seats(4, -66.6, 6.6, -61.4, 6.6, 0, -1, 'sit|sittalk') + at(-62.4, -1.4, -69, 0, 'behind'),
    'iwan.e': seats(4, 61.4, -6.6, 66.6, -6.6, 0, 1, 'sittalk|sit') + seats(4, 61.4, 6.6, 66.6, 6.6, 0, -1, 'sit|sittalk') + at(62.4, 1.4, 69, 0, 'folded'),
    'keeper': seat(-62.59, 21.45, .286, .958, 'write') + at(-62.51, 15.09, -62.25, 14.35, 'crank') + at(-64.98, 20.94, -64.2, 20.33, 'behind') + at(-62.33, 19.95, -63.5, 18.4, 'folded'),
    'company.table': seats(4, 62.1, -38.5, 62.1, -35.8, 1, 0, 'sitdrink|sittalk') + seats(4, 63.72, -38.5, 63.72, -35.8, -1, 0, 'sit|sitdrink|count'),
    'company.fire': ring(8, 63.4, -28.0, 1.60, 'sup|cross|gab', 22.5, seat=True),
    'company': at(65.7, -39.7, 66.7, -40.3, 'beat') + at(62.0, -40.7, 62, -42, 'patch') + at(61.0, -31.4, 63, -28, 'spear') + pair(61.4, -20.0, .2, 1),
    'lung': at(-2.2, 33.75, -2.2, 32.6, 'crank') + at(5.6, 33.7, 5, 32.6, 'folded'),
    'guards': at(-5.4, -42.6, 0, -30, 'spear') + at(5.4, -42.6, 0, -30, 'spear') + at(-6.2, 21.2, 0, 0, 'spear') + at(6.2, 21.2, 0, 0, 'spear') + at(-50.2, -6.2, -40, 0, 'spear') + at(50.2, 6.2, 40, 0, 'spear'),
    'fountain': ring(7, 0, .2, 6.1, 'behind|folded|wait', 12),
    'hop': at(-26.4, 7.35, -26.4, 9.2, 'hop') + at(-25.0, 6.1, -26.4, 7.4, 'cheer|wait|talk') + at(-27.95, 8.5, -26.4, 7.3, 'talk|cheer|wait'),
    'stroll': pair(-13.0, -26.4, 1, .4) + pair(14.6, 24.2, .4, 1) + pair(27.6, -13.4, 1, .1) + pair(-27.0, 12.4, .8, 1) + at(-9.2, -36.6, -9.4, -38.6, 'wait') + at(9.6, -36.6, 9.4, -38.6, 'folded') + at(0, -25.6, 0, -31, 'behind') + pair(38.4, -34.0, 1, -.4) + pair(-40.6, 33.0, .2, 1),
    'trees': ring(5, -28.6, -28.5, 5.02, 'sit|sittalk|sit|doze', 22, True, True) + ring(5, 28.6, -28.5, 5.02, 'sittalk|sit', 82, True, True) + _but(ring(5, -28.6, 26.2, 5.02, 'sit|sittalk', -22, True, True), 0, 4) + _but(ring(5, 28.6, 26.2, 5.02, 'sit|sittalk', 112, True, True), 2, 3),
    'garden': at(-22.0, -42.9, -22, -45, 'water') + at(30.4, -42.9, 30.4, -45, 'plant') + at(-36.0, -1.9, -36, -4, 'plant') + at(33.0, 5.0, 33, 3, 'water') + at(-41.6, 5.0, -41.6, 3, 'plant') + at(24.2, -34.6, 26.4, -31.4, 'plant'),
    'sweep': at(-16.4, 21.0, -12, 14, 'sweep') + at(20.6, -20.4, 14, -14, 'sweep') + at(-44.4, -14.0, -38, -14, 'sweep') + at(44.0, 16.4, 38, 16, 'sweep') + at(-54.0, -2.4, -54, 4, 'sweep'),
}

# ------------------------------------------------------------------------------------------------- the temple, its mill and cells
import math as _math
_r = lambda a, r=5.65: (r * _math.cos(_math.radians(a)), r * _math.sin(_math.radians(a)))
Z['temple'] = {
    'abbot': at(0, 5.05, 0, 0, 'wait|orate'),
    'choir': about((0, 0), [_r(a) for a in (75, 105, 60, 120, 42, 138, 28, 152)], 'chant'),
    'core': about((0, 0), [_r(a) for a in (0, 180, 14, 166, -14, 194, -28, 208, -42, 222, -60, 240, -68, 248)], 'chant|cross'),
    'altar': at(-2.15, 5.55, -2.15, 6.6, 'mend') + at(2.15, 5.55, 2.15, 6.6, 'mend') + at(-6.6, -2.4, -8, -2.4, 'lamp'),
    'kora': row(3, -11.2, -3.0, -11.2, 4.0, 1, 0, 'behind') + at(11.2, 2.2, 13, 2.2, 'behind') + at(3.4, 11.2, 3.4, 13, 'folded') + at(-10.47, 1.6, -9.6, 1.6, 'crank'),
    'door': at(-1.7, -12.2, 0, -14, 'folded') + at(1.7, -12.2, 0, -14, 'wait'),
    'mill': at(-11.33, 20.18, -11.9, 20.5, 'stir') + at(-5.45, 22.78, -6.4, 21.4, 'stir') + at(8.92, 20.80, 9.25, 20.1, 'crank') + at(11.7, 20.72, 11.6, 19.9, 'mend') + at(4.7, 19.62, 4.7, 18.9, 'mend') + seat(-4.4, 20.2, -1, .3, 'sit|doze'),
    'cells': seats(2, -30.76, 12.45, -30.76, 13.35, 1, 0, 'sit|read') + seats(2, -30.76, 17.5, -30.76, 18.4, 1, 0, 'read|sittalk') + seats(2, -30.76, 22.65, -30.76, 23.55, 1, 0, 'sit|read') + at(-26.75, 22.2, -28, 22.8, 'mend') + at(-28.8, 25.45, -28.8, 26, 'paint') + at(-26.0, 13.2, -28, 13.2, 'sweep'),
}

# ------------------------------------------------------------------------------------------------- the Envoys' house
Z['envoys'] = {
    'chairs': seat(.5, 0, -1, 0, 'sit|sittalk') + seat(-3.5, 0, 1, 0, 'sittalk|sit'),
    'hall': seats(2, -9.4, -6.65, -7.4, -6.65, 0, 1, 'sit|sittalk') + seats(2, -3.7, 6.65, -1.7, 6.65, 0, -1, 'sittalk|sit') + seats(1, 5.6, 6.65, 5.6, 6.65, 0, -1) + pair(11.0, 1.8, 1, .3) + at(-17.6, .4, -21, 0, 'behind') + at(6.6, -1.4, 1.6, -1.4, 'folded'),
    'porch': seats(3, 19.52, -7.6, 19.52, -3.6, 1, 0, 'sit|sittalk') + seats(3, 19.52, 3.6, 19.52, 7.6, 1, 0, 'sittalk|sit') + at(22.2, .6, 28, 0, 'behind'),
    'iron': seat(-13.2, -15.68, 0, 1, 'write|sit') + seat(-14.95, -14.4, 1, 0, 'sit|count') + seat(-13.2, -13.18, 0, -1, 'sit') + at(-7.2, -14.6, -5, -14.6, 'behind') + at(-10.4, -10.2, -11, -14, 'folded'),
    'school': seat(-1.55, -12.20, 1, -.35, 'cross', .18) + seat(2.55, -14.30, -1, .5, 'cross', .18) + at(1.55, -11.62, 1.35, -12.5, 'plant') + at(.8, -15.9, .8, -17.4, 'folded') + at(3.6, -11.2, 5, -12.6, 'folded'),
    'monk': at(12.2, -17.6, 12.2, -18.8, 'folded') + seat(10.85, -11.85, 0, -1, 'chant|cross') + at(16.8, -15.0, 18.6, -15, 'behind'),
    'god': at(4.0, 13.0, 4.9, 13.6, 'mend') + at(1.6, 17.6, 0, 20, 'folded') + at(3.4, 10.2, 2, 8, 'folded'),
    'voth': at(13.1, 17.2, 13.1, 20.6, 'behind') + seat(10.36, 14.75, 1, .35, 'sit', .42) + at(11.90, 14.5, 13.1, 14.6, 'mend') + at(15.0, 11.4, 13.1, 20.0, 'folded'),
    'pot': at(1.5, -24.0, 1.5, -22.8, 'stir'),
    'table': seat(1.0, -29.65, 0, 1, 'sitdrink|sit') + seat(2.7, -29.65, 0, 1, 'sit|sitdrink') + seat(.8, -27.68, 0, -1, 'sitdrink') + seat(2.5, -27.62, 0, -1, 'sittalk') + seat(4.2, -27.68, 0, -1, 'sitdrink|sit') + seat(6.55, -28.5, -1, 0, 'sit'),
    'pantry': at(-2.98, -28.2, -3.8, -28.2, 'tend') + at(-2.9, -31.2, -3.8, -31.2, 'paint') + at(16.8, -24.6, 18, -24.6, 'patch') + at(9.6, -26.2, 6, -28, 'sweep'),
    'sand': row(2, 8.6, 3.2, -8.2, 3.4, 1, 0, 'sweep'),
    # (on the stools before the horns, with an ear to the wall)
    'horns': seat(8.161, -19.203, .444, .896, 'hark', .44) + seat(8.359, -13.730, .444, .896, 'hark|doze', .44),
}

# ------------------------------------------------------------------------------------------------- the Biwer's house
Z['guard'] = {
    'fire': seats(9, -16.62, -26.6, -16.62, -11.4, 1, 0, 'sit|sittalk|sitdrink') + seats(9, -6.42, -27.4, -6.42, -11.6, -1, 0, 'sittalk|sit|sitdrink'),
    'barrack': at(-11.5, -28.05, -11.5, -30, 'mend') + at(-9.6, -7.35, -9.6, -6.2, 'patch') + pair(-9.4, -14.0, .2, 1) + pair(-13.4, -21.6, .2, 1),
    'arms': seat(14.2, -18.68, .1, 1, 'sew|rub') + seat(15.5, -18.6, -.2, 1, 'sew') + at(14.6, -28.4, 14.6, -29.6, 'mend') + at(1.2, -17.15, 1.2, -16.2, 'mend') + at(9.6, -24.0, 7, -22, 'behind'),
    'drill': row(5, 2.2, -11.6, 8.6, -11.6, 0, 1, 'spear') + row(5, 2.2, -9.2, 7.2, -9.2, 0, 1, 'spear') + row(5, 2.2, -4.2, 8.6, -4.2, 0, -1, 'spear'),
    'drill.captain': at(5.4, -6.6, 5.4, -12, 'orate') + at(10.9, -6.0, 6, -8, 'behind'),
    'butts': row(3, 13.6, -11.2, 18.9, -11.2, 0, 1, 'sight') + at(11.8, -12.4, 16, -6, 'folded'),
    'drum': at(-2.3, -8.1, -2.3, -6.5, 'beat'),
    'bench': seats(3, 2.6, -14.15, 4.3, -14.15, 0, 1, 'sit|sittalk') + seats(2, 15.0, -14.15, 16.2, -14.15, 0, 1, 'sittalk'),
    'gates': at(8.5, -14.9, 9, -8, 'spear') + at(-24.6, -11.0, -28, -9.2, 'spear') + at(-24.6, -7.4, -28, -9.2, 'spear') + at(20.2, -5.4, 14, -8, 'spear'),
    'stable': at(-15.2, 11.95, -17.6, 14, 'mend') + at(1.95, 7.96, 1.85, 9, 'paint') + at(-0.74, 9.80, 0.6, 9.7, 'paint') + at(4.37, 9.24, 3.8, 9.7, 'mend') + at(5.1, 3.9, 3.7, 3.6, 'mend') + at(-12.0, 8.8, -4, 8.8, 'sweep') + at(-18.4, 1.67, -18.4, .4, 'draw') + at(11.0, 2.4, 13, 1.6, 'paint'),
    'hay': at(-19.8, -11.6, -20.6, -12.6, 'patch') + at(-14.6, -3.0, -16, -3.6, 'folded'),
}

# ------------------------------------------------------------------------------------------------- the Treasury
Z['mint'] = {
    'hall.pay': at(-7.1, 13.3, -7.1, 14.6, 'give|count') + at(-4.4, 13.3, -4.4, 14.6, 'count|give'),
    'hall.payees': row(6, -10.0, 16.2, -8.6, 9.9, .4, 1, 'wait|folded|wait') + at(-5.8, 16.3, -5.8, 14.8, 'give|wait'),
    'hall.counter': seat(-17.75, 13.75, 0, 1, 'count|write', .70) + seat(-15.1, 13.75, 0, 1, 'write|count', .70),
    'hall.scale': seat(-17.8, -3.9, .20, .90, 'write|count', .70) + seat(-4.2, -3.9, -.20, .90, 'count|write', .70) + at(-10.0, 10.2, -9.5, 9.0, 'behind'),
    'hall.boards': at(-14.8, 8.2, -13, 6, 'mend') + at(-12.0, 9.9, -12, 8, 'behind') + at(-15.4, 11.6, -15.4, 10.6, 'count|folded'),
    'hall.guard': at(-2.6, 16.6, -5, 15, 'spear') + at(-1.6, -.9, -6, 0, 'spear') + at(-12.4, 17.1, -11, 16, 'spear'),
    'office.desk': seat(-18.0, -15.1, 1, 0, 'write|read|count'),
    'office.game': seat(-4.76, -13.33, -1, 0, 'squat', .13),
    'office': seat(-12.7, -12.6, .6, .75, 'read|sit') + at(-9.8, -9.2, -8, -8, 'folded') + seat(-11.4, -10.35, 0, -1, 'sit|doze') + seat(-9.7, -11.2, -1, -.2, 'sit'),
    'strong': at(1.6, .2, 4, 0, 'behind') + at(2.9, -2.9, 1.4, -2.0, 'count'),
    'press.screw': at(4.35, 14.14, 5.6, 12.8, 'crank') + at(7.03, 11.37, 6.0, 12.4, 'crank') + at(4.17, 11.35, 5.0, 12, 'mend'),
    'press.furnace': at(13.4, 11.12, 13.4, 9.6, 'stir') + at(17.8, 11.12, 17.8, 9.6, 'stir') + at(11.2, 9.4, 12.4, 9.6, 'folded'),
    'press.table': at(15.8, 13.13, 15.8, 14, 'tend') + at(15.0, 15.2, 15.0, 14.4, 'tend') + at(9.0, 15.7, 8.2, 17, 'count') + at(18.13, 14.32, 17.4, 14.2, 'tend'),
}

# ------------------------------------------------------------------------------------------------- the Chancellery of Seals
Z['seals'] = {
    'hall.book': seat(-14.62, -5.65, 1, 0, 'write|read'),
    'hall.wax': at(-6.2, -6.77, -6.2, -5.7, 'tend') + at(-7.28, -5.48, -6.2, -5.7, 'folded|tend'),
    'hall.desks': seat(-13.3, -13.2, -1, 0, 'write|read') + seat(-13.3, -3.15, -1, 0, 'read|write') + seat(-13.3, 1.85, -1, 0, 'write'),
    'hall': at(1.6, -8.6, 2.9, -8.6, 'mend') + at(.4, 3.0, 1, 1.9, 'folded') + at(-10.6, -7.2, -6, -7, 'behind') + at(-1.4, -11.4, -3.6, -8.6, 'folded|behind') + at(-4.0, -3.4, -6, -5.7, 'wait'),
    'wax.kettles': at(-2, 11.72, -2.0, 10.4, 'stir') + at(0.8, 11.67, .8, 10.4, 'stir'),
    'wax.table': seat(-5.4, 15.2, 0, 1, 'count|write') + at(-8.6, 15.0, -8.8, 16.2, 'paint') + at(-3.2, 15.2, -3.2, 16.3, 'paint') + at(-11.6, 9.0, -11.6, 7.6, 'folded'),
    'maps.table': at(8.0, 6.4, 9.6, 6.4, 'paint|peer') + at(11.35, 3.8, 9.6, 3.8, 'peer|sight') + at(8.0, .4, 9.6, .4, 'sight') + at(11.4, 9.2, 9.6, 9.2, 'paint') + at(8.13, -5.38, 9.4, -5.2, 'peer') + at(11.4, -9.4, 9.6, -9.4, 'folded'),
    'maps.stools': seat(12.95, -8.0, 1, 0, 'sit|read') + seat(12.9, -2.1, 1, 0, 'read|read|doze') + seat(12.95, 3.2, 1, 0, 'read|sit') + seat(12.75, 9.5, 1, 0, 'read|sit'),
    'maps': at(5.9, -13.2, 4.8, -13.4, 'paint') + at(5.87, 7.2, 4.8, 7.2, 'mend') + at(9.6, 15.53, 9.6, 16.6, 'crank') + at(12.6, 14.4, 14, 14.4, 'behind'),
}

# ------------------------------------------------------------------------------------------------- the Grand Vizier's house
_dx, _dz = (6.3, 9.5, 12.7, 15.9), (-1.4, 2.1, 5.5)
_v7w = lambda j: 5.80 * .936 ** j                         # (cd_vizier_seven.gd: half as wide, where it begins, its bench)
_v7z = lambda j: -21.6 + 11.1 * (1 - .88 ** j) / (1 - .88 ** 7)
_v7 = []
for _j in (4, 3, 2, 1, 0):                                # (the last bench first: whoever has the first place sits nearest the paper)
    for _s in (1, -1):
        _a, _b = _v7z(_j) + (1.05 if _j == 0 and _s < 0 else .12), _v7z(_j + 1) - .06
        _n = int((_b - _a) / .56)
        _v7 += [seat(-12 + _s * (_v7w(_j) - .2 * .93 ** _j - .02), _a + (_b - _a) * (_i + .5) / _n, -_s * .55, 1, 'sit|sittalk|sit|doze' if _j < 2 else 'squat|squattalk|squat') for _i in range(_n - 1, -1, -1)]
Z['vizier'] = {
    'ledgers.desks': [q for z in _dz for x in _dx for q in seat(x + .72, z, -1, 0, 'write|count|read')],
    'ledgers.aloud': at(-4.05, 3.15, 6, 3.1, 'orate', 1.78),
    'ledgers.seat': seat(-13.45, 3.2, 1, 0, 'sit|read', 2.39),
    'ledgers.below': at(.4, .2, -3, 2.8, 'wait|folded') + at(.6, 6.2, -3, 3.4, 'folded') + at(1.8, 3.2, -3, 3.1, 'behind') + at(-6.8, 8.18, -6.8, 8.8, 'tend') + at(3.2, 8.18, 3.2, 8.8, 'tend') + at(17.6, -3.0, 17.6, -4.2, 'folded'),
    'ante': seats(2, -12.3, -34.35, -10.4, -34.35, 0, 1, 'sit|sittalk|doze') + seats(2, -9.8, -23.65, -8.0, -23.65, 0, -1, 'sittalk|sit|doze') + at(-8.2, -31.0, -6.6, -32, 'behind') + at(-14.0, -24.7, -14.0, -26, 'folded') + at(-15.8, -30.8, -17.4, -30.8, 'wait'),
    'divan': [q for s in _v7 for q in s] + at(-12.1, -13.32, -12.2, -10.4, 'tell|folded'),
    'divan.stand': at(-8.3, -13.5, -11, -13.6, 'folded|behind'),
    'court': seats(2, 6.1, -12.95, 7.0, -12.95, 0, -1, 'sit|sittalk') + seats(2, -3.4, -18.2, -3.4, -17.0, 1, 0, 'sittalk|sit') + at(1.2, -26.2, 2.4, -22, 'behind') + pair(6.6, -28.6, .2, 1) + at(-1.4, -14.2, 2, -18, 'sweep') + at(5.6, -24.4, 2.4, -22, 'water'),
    'study': seat(15.4, -15.0, -1, 0, 'write|read|sit'),
    'study.stand': at(12.9, -14.2, 15, -15, 'folded|wait') + at(12.8, -16.4, 15, -15, 'wait') + at(14.2, -19.2, 14.2, -20.8, 'behind'),
    'table': seat(-6.95, 15.7, -1, 0, 'sitdrink|sit'),
    'table.server': at(-6.0, 17.4, -8, 16, 'behind|folded') + at(-9.4, 16.92, -9.4, 16.2, 'tend'),
    'bed.stand': at(-.9, 13.3, -.9, 11.8, 'mend') + at(4.4, 16.4, 6.4, 16.6, 'folded') + at(.6, 17.4, 2, 19, 'folded'),
    'clerks.table': seats(4, 12.85, 19.7, 12.85, 25.7, 1, 0, 'sitdrink|sit|read') + seats(4, 14.45, 19.7, 14.45, 25.7, -1, 0, 'sit|sitdrink|write'),
    'clerks': at(13.57, 33.28, 13.6, 33.4, 'stir') + at(10.26, 32.94, 9.6, 33.6, 'mend') + pair(11.2, 14.4, .2, 1),
}

# ------------------------------------------------------------------------------------------------- the bath and its fire
Z['bath'] = {
    'dress': seats(3, -25.0, 3.4, -22.2, 3.4, 0, -1, 'sit|sittalk') + seats(3, -19.4, 3.4, -16.9, 3.4, 0, -1, 'sittalk|sit') + seats(3, -20.2, 7.62, -15.4, 7.62, 0, -1, 'sit|sittalk'),
    'dress.stand': at(-26.9, .4, -28, 2.8, 'scour') + at(-15.3, 1.9, -14.3, 3.4, 'patch') + at(-22.4, -5.8, -22.4, -7.2, 'scour') + at(-19.0, 5.2, -21, 3.4, 'folded'),
    'rest': seat(-26.9, -18.2, 1, 0, 'cross|sitdrink') + seat(-26.9, -15.0, 1, 0, 'cross') + seat(-26.9, -11.8, 1, 0, 'cross|sittalk') + seats(2, -24.2, -20.35, -23.0, -20.35, 0, 1, 'cross') + seat(-20.4, -20.35, 0, 1, 'cross') + seat(-17.2, -20.35, 0, 1, 'cross')
        + ring(6, -20, -14.4, 1.25, 'cross|sitdrink', 15, seat=True),
    'rest.server': at(-17.2, -12.4, -19, -13.4, 'folded|give') + at(-15.8, -18.4, -15.2, -19.8, 'folded'),
    'cold': seats(3, -2.42, -19.6, -2.42, -17.4, -1, 0, 'sit|sittalk') + at(-11.3, -14.0, -8, -14, 'folded') + at(-3.8, -13.0, -7, -13, 'behind') + at(-7.4, -10.0, -7.4, -13, 'folded'),
    'warm': seat(-12.0, -4.3, 1, .4, 'sit|sittalk', .54) + seat(-12.1, -2.6, 1, 0, 'sit', .54) + seat(-3.0, -4.3, -1, .4, 'sittalk|sit', .54) + seat(-2.9, -2.6, -1, 0, 'sit|doze', .54) + seat(-3.1, 4.6, -1, -.4, 'sit', .54) + seat(-12.0, 4.6, 1, -.4, 'doze|sit', .54) + seat(-10.0, 6.35, 0, -1, 'sittalk', .54) + seat(-5.6, 6.35, 0, -1, 'sit', .54),
    'navel': [q for a in range(8) for q in seat(7 + 1.9 * _math.cos(_math.radians(a * 45 + 20)), .2 + 1.9 * _math.sin(_math.radians(a * 45 + 20)), _math.cos(_math.radians(a * 45 + 20)), _math.sin(_math.radians(a * 45 + 20)), 'sit|sittalk')],
    'navel.wash': at(11.0, -3.4, 12.6, -5.2, 'scour') + at(3.1, -3.4, 1.4, -5.2, 'scour') + at(12.9, 1.8, 15, .2, 'scour') + at(4.0, 5.6, 7, 2, 'folded'),
    'pool': seat(.5, -12.5, 1, 0, 'cross') + at(1.0, -20.9, 4, -18, 'folded') + at(14.6, -14.0, 12, -15, 'behind') + at(9.4, -10.4, 9, -13, 'folded') + at(4.6, -21.4, 6, -18, 'behind') + at(14.7, -20.0, 12, -18, 'wait'),
    'fire': at(20.6, .2, 18.4, 0, 'sweep', -1.6) + at(20.2, 1.9, 18.6, .6, 'folded', -1.6) + at(27.3, -3.6, 29.2, -3.6, 'patch', -1.6) + at(22.0, -6.4, 22, -7.6, 'crank', -1.6),
    'fire.bench': seats(3, 25.2, 7.55, 27.4, 7.55, 0, -1, 'sit|sitdrink|doze', -1.12),
    'fire.wood': at(27.2, 5.0, 29.2, 5.0, 'patch', -1.6) + at(23.94, 2.01, 24.6, 2.8, 'beat', -1.6),
}

# ------------------------------------------------------------------------------------------------- the yard
_west = [(-24.0, 12.5), (-24.0, 18.55), (-24.0, 24.0), (-24.0, 29.6), (-24.0, 35.4), (-24.0, 41.2)]
_east = [(-16.0, 12.75), (-16.0, 17.95), (-16.0, 23.4), (-16.0, 30.3), (-16.0, 36.0), (-16.0, 41.0)]


def house(n):
    """the n-th house of the married servants: three cushions round the tray, whoever is at the hearth, a chest one mends things on"""
    west = n < 6
    w = 34 / 6 if west else 16 / 3
    zc = 10 + w * (n + .5) if west else (10 if n < 9 else 28) + w * ((n - 6) % 3 + .5)
    s = 1 if n % 2 == 0 else -1
    to = (lambda x, z: (-21.4 + z, zc - x)) if west else (lambda x, z: (-18.6 - z, zc + x))
    turn = (lambda x, z: (z, -x)) if west else (lambda x, z: (-z, x))
    out = {'table': [], 'hearth': [], 'way': []}
    for i in range(3):
        a = i * 2.1 + n
        c, d = _math.cos(a), _math.sin(a)
        out['table'] += seat(*to(.1 * s + .72 * c, -2.6 + .72 * d), *turn(-c, -d), 'cross')
    p, q = to(-s * (w * .5 - 1.55), -3.1), to(-s * (w * .5 - .6), -3.1)
    out['hearth'] = at(p[0], p[1], q[0], q[1], 'stir')
    p, q = to(s * (w * .5 - 1.45), -1.35), to(s * (w * .5 - .5), -1.35)
    out['chest'] = at(p[0], p[1], q[0], q[1], 'mend')
    # the way in: through the curtain, past the tray, to the two beds and to the hearth
    dx = s * w * .24
    out['way'] = [[to(dx, 1.0), to(dx, .1), to(dx, -.6), to(dx, -1.15), to(s * 1.27, -2.6), to(s * 1.25, -4.1), to(s * w * .245, -5.75)],
                  [to(s * 1.25, -4.1), to(0, -5.2), to(-s * w * .245, -5.75)], [to(0, -5.2), to(-s * (w * .5 - 1.72), -3.9), to(-s * (w * .5 - 1.72), -3.1)]]
    return out


HOUSES = [house(n) for n in range(12)]
_shop = {4: -8.2, 5: 8.2, 6: 14.6, 8: 27.4}      # the counters somebody can get behind

# ways the flood cannot find on its half-metre lattice: (zone, floor, [(x, z), …]); each is joined to whatever it comes near
WAYS = [('yard', 0.0, w) for h in HOUSES for w in h['way']]
WAYS += [('street', 0.3, [(x - 1.15, -6.55), (x - 1.15, -6.9)]) for x in _shop.values()]
WAYS += [('street', 0.02, [(x - 1.15, -6.9), (x - 1.15, -8.35), (x - .25, -9.1)]) for x in _shop.values()]

Z['yard'] = {
    'laundry.tubs': at(-23.7, -34.9, -23.7, -36.2, 'knead') + at(-19.5, -34.9, -19.5, -36.2, 'knead') + at(-15.4, -34.9, -15.4, -36.2, 'knead') + at(-23.7, -32.52, -23.7, -31.7, 'knead') + at(-19.5, -32.52, -19.5, -31.7, 'knead') + at(-15.4, -32.57, -15.4, -31.7, 'knead'),
    'laundry.coppers': at(-26.68, -34.6, -28, -34.6, 'stir') + at(-26.68, -31.2, -28, -31.2, 'stir'),
    'laundry.mangle': at(-13.2, -35.73, -13.2, -36.9, 'crank'),
    'laundry.table': at(-23.5, -27.7, -23.5, -28.8, 'tend') + at(-18.6, -27.7, -18.6, -28.8, 'tend') + at(-16.2, -27.7, -16.2, -28.8, 'tend'),
    'laundry.blue': at(-21.8, -38.6, -21.8, -39.8, 'knead') + at(-15.6, -38.6, -15.6, -39.8, 'knead'),
    'dye': at(-7.67, -26, -6.6, -26, 'stir') + at(-3.2, -32.17, -3.2, -31.2, 'stir') + at(-5.0, -20.4, -5, -22, 'stir') + at(-7.77, -37.4, -6.6, -37.4, 'stir'),
    'dye.curtain': at(-3, -16.38, -3, -14.4, 'paint') + at(5.4, -16.2, 5.4, -14.6, 'folded'),
    'shops.glass': at(-12.2, -20.2, -13.7, -19.9, 'stir') + at(-14.4, -21.0, -14.3, -22.2, 'tend'),
    'shops.smith': at(-12.3, -12.6, -13.8, -12.6, 'beat') + at(-13.8, -14.3, -13.8, -12.6, 'beat'),
    'shops.cooper': at(-13.4, -4.6, -12.2, -4.6, 'mend') + at(-12.4, -1.5, -13.8, -1.5, 'beat'),
    'shops.wheel': at(-14.0, 7.5, -12.6, 7.5, 'mend') + at(-14.9, 6.6, -16.1, 6.6, 'mend'),
    'granary': at(18.6, -26.9, 18.6, -28.2, 'count') + at(16.9, -25.2, 15.8, -24.2, 'patch') + at(17.2, -27.3, 16.4, -27.6, 'folded|mend') + at(20.0, -25.9, 19.0, -26.0, 'folded|talk') + at(13.4, -27.6, 13.4, -26, 'folded|talk'),
    'shed': at(21.2, 41.2, 19.8, 42.2, 'count|folded') + at(20.6, 28.2, 19.2, 30.0, 'patch') + at(16.4, 15.6, 16.6, 17.6, 'patch'),
    'stones': at(8.6, 31.5, 8.6, 30, 'mend') + at(11.4, 31.42, 11.4, 30, 'mend'),
    'balance': at(2.47, 32.8, 1.0, 32.8, 'folded') + at(-0.82, 32.41, 1.0, 32.6, 'mend') + seat(3.9, 30.6, -1, .3, 'sit|sittalk') + seat(3.9, 35.1, -1, -.3, 'sittalk|sit'),
    'boards': at(11.6, 9.0, 9.9, 9.0, 'count|wait') + at(12.0, 14.6, 10.3, 14.6, 'wait|give') + at(11.5, 20.5, 9.8, 20.5, 'give|wait'),
    'boards.front': at(8.3, 8.5, 9.9, 8.8, 'wait|give') + at(8.3, 9.5, 9.9, 9.2, 'folded') + at(8.6, 14.2, 10.3, 14.4, 'give|wait') + at(8.6, 15.3, 10.3, 14.8, 'folded') + at(8.1, 20.0, 9.8, 20.3, 'wait') + at(8.1, 21.1, 9.8, 20.7, 'give'),
    'bench': _but(seats(9, -9.65, 12.8, -9.65, 25.2, 1, 0, 'sit|sittalk|sitdrink|doze'), 8),
    'trough': at(-8.0, 38.4, -9.3, 38.4, 'mend') + at(-8.0, 41.0, -9.3, 41.0, 'mend'),
    'gate': at(-2.6, 44.0, 1, 52, 'spear') + at(4.6, 44.2, 1, 52, 'spear'),
    'gate.boy': at(-4.6, 43.8, -3.4, 45.2, 'wait|behind'),
    'gate.cart': at(2.9, 40.2, 1.0, 36, 'folded|tell') + at(-1.8, 38.6, 1, 34, 'count'),
    'market': at(-3.0, 24.0, 0, 24, 'wait|give') + at(-3.0, 20.2, 0, 20, 'folded|give') + at(-3.0, 27.8, 0, 28, 'wait') + at(4.4, 25.6, 1.4, 25.6, 'wait|give') + at(4.4, 21.4, 1.4, 21.4, 'give|wait') + pair(1.6, 17.2, 1, .3) + pair(.6, 38.8, .3, 1),
    'sweep': at(6.5, 1.5, 4, 4, 'sweep') + at(-5.6, 30.5, -4, 33, 'sweep') + at(3.6, -8.4, 2, -6, 'sweep'),
    'meadow': seats(2, -28.0, -54.5, -28.0, -53.1, 1, 0, 'sit|sittalk') + at(-18.2, -53.6, -20, -55.2, 'give') + at(-6.4, -56.6, -8.6, -56, 'behind') + at(3.4, -53.2, .9, -55.9, 'behind'),
    'fuel.wood': at(10.33, -55.91, 11.8, -56.0, 'mend') + at(9.9, -52.4, 8.8, -53.8, 'beat') + at(15.03, -46.44, 13.4, -48.2, 'mend'),
    'fuel.kettle': at(24.82, -50.61, 23, -50.8, 'stir') + at(20.8, -46.9, 20.8, -48, 'mend') + at(26.8, -51.6, 28.2, -52.2, 'mend'),
}
for _n, _h in enumerate(HOUSES):
    Z['yard']['house.%d' % _n] = _h['table']
    Z['yard']['house.%d.hearth' % _n] = _h['hearth'] + _h['chest']

# ------------------------------------------------------------------------------------------------- the Street of the Ministries, its gardens
Z['street'] = {
    'counters': [q for x in _shop.values() for q in at(x - .25, -9.1, x - .25, -12, 'count|wait|write', 0.02)],
    # (nobody is ever at the third, the one for coin: cd_words_state.gd says so)
    'counters.front': [q for x in (14.6, 8.2, 27.4, -8.2, 21.0, -21.0, -27.4) for q in at(x + .2, -11.55, x, -9.4, 'wait|give|folded')],
    'benches': [q for x in (-25.3, -10.0, 1.0, 12.0, 23.0) for q in seats(2, x - .55, -19.55, x + .55, -19.55, 0, 1, 'sit|sittalk')],
    'talk': pair(-6.4, -15.2, 1, .2) + pair(18.0, -16.4, .4, 1) + pair(33.6, -13.6, 1, -.3) + at(-24.8, -14.2, -23.6, -14.6, 'behind') + at(-1.6, -12.8, 0, -10, 'wait'),
    'sweep': at(5.0, -17.4, 8, -16, 'sweep') + at(-17.6, -13.2, -14, -13, 'sweep'),
    'orchard': seat(9.3, 3.15, 0, 1, 'sit|read') + seat(25.3, 3.15, 0, 1, 'sittalk|sit') + seat(19.2, 7.05, 0, -1, 'sit') + seat(31.2, 7.05, 0, -1, 'sit|sittalk'),
    'orchard.work': at(17.5, -3.7, 16.4, -4.4, 'paint|tend') + at(21.4, -0.3, 20.4, 0.6, 'water|plant') + at(14.6, -4.2, 16.4, -4.4, 'plant|patch') + at(7.0, -4.3, 8.4, -4.4, 'plant') + at(13.6, 9.6, 15.2, 9.8, 'water') + at(-3.0, 9.0, -1.4, 9.0, 'patch'),
    'week': row(4, 47.4, 4.0, 88.0, 4.0, 0, 1, 'plant|water') + row(3, 55.0, 4.2, 80.0, 4.2, 0, -1, 'water|plant'),
    'tower': at(98.6, 8.6, 101.4, 4.0, 'give') + at(98.8, 13.2, 100.6, 14.2, 'behind') + at(97.6, -3.4, 100, 0, 'sweep'),
    'baths': pair(37.6, 44.6, .3, 1) + at(34.57, 33.86, 33.9, 33.9, 'draw') + at(41.4, 47.0, 43, 43.4, 'wait') + at(36.4, 55.0, 38, 52, 'sweep'),
    'smoke': at(14.6, 65.6, 14.6, 67.2, 'patch') + at(28.4, 65.2, 28.4, 63.6, 'sweep'),
}

# ------------------------------------------------------------------------------------------------- the gate, the terrace, the throat
Z['gate'] = {
    'throat': at(-3.05, -9.4, 0, -20, 'spear') + at(3.05, -9.4, 0, -20, 'spear') + at(-3.05, 11.2, 0, 20, 'spear') + at(3.05, 11.2, 0, 20, 'spear'),
    'terrace': at(-6.0, -24.9, 0, -38, 'spear') + at(6.0, -24.9, 0, -38, 'spear') + at(-4.9, -13.9, -3, -20, 'spear') + at(4.9, -13.9, 3, -20, 'spear'),
    'names': at(6.55, 5.95, 5.0, 5.95, 'write|wait'),
    'names.desk': seat(7.0, 11.70, 0, -1, 'write', .46),
    'names.night': seat(7.0, 11.70, 0, -1, 'doze', .46),
    'names.front': at(3.0, 5.9, 4.6, 5.9, 'tell|give|wait') + at(2.55, 7.0, 4.6, 6.2, 'folded') + at(2.4, 8.2, 3.4, 6, 'wait') + at(2.45, 9.4, 3, 7, 'folded'),
    'watch': seat(-9.0, 10.9, 1, 0, 'sit|sitdrink') + at(-7.25, 5.00, -7.3, 4.6, 'crank') + at(-6.9, 11.0, -7.6, 12.4, 'patch') + at(-8.0, 7.2, -9, 8.8, 'folded'),
    # (the first two go round with it: cd_sim_layer.gd `ROUNDS`)
    'wheel.w': at(-13.5, 1.55, -17.2, -.8, 'push') + at(-13.62, -3.23, -17.2, -.8, 'push') + at(-21.4, 2.9, -17.2, -.9, 'behind') + at(-16.2, 4.6, -17.2, -.9, 'folded') + pair(-12.4, 4.6, .3, 1),
    'wheel.e': at(13.5, 1.55, 17.2, -.8, 'push') + at(13.62, -3.23, 17.2, -.8, 'push') + at(21.2, -4.7, 17.2, -.9, 'folded') + at(18.4, 4.6, 17.2, -.9, 'behind') + pair(13.0, -5.4, .2, 1),
    'sofa.w': seats(6, -26.0, -11.7, -13.4, -11.7, 0, -1, 'sit|sittalk'),
    'sofa.e': seats(6, 13.4, -11.7, 26.0, -11.7, 0, -1, 'sittalk|sit'),
    'kiosk.w': seats(2, -27.2, -24.05, -26.0, -24.05, 0, 1, 'sit|sittalk'),
    'kiosk.e': seats(2, 26.0, -24.05, 27.2, -24.05, 0, 1, 'sittalk|sit'),
    'view': row(3, -24.0, -21.6, -13.0, -22.0, 0, -1, 'behind|folded|sight') + row(3, 13.0, -22.0, 24.0, -21.6, 0, -1, 'folded|behind|sight') + pair(-2.4, -32.4, 1, .2) + at(2.6, -35.6, 0, -42, 'behind'),
    'garden': at(-20.6, -13.6, -20.6, -12.4, 'plant') + at(20.6, -13.6, 20.6, -12.4, 'water') + at(9.9, -22.4, 11.6, -23.4, 'plant'),
    'sweep': at(-10.4, -17.6, -7, -16, 'sweep') + at(11.4, -15.6, 14, -17, 'sweep'),
}

# ------------------------------------------------------------------------------------------------- the Talar
Z['talar'] = {
    'gong': at(5.75, 2.55, 5.75, 3.8, 'beat'),
    'book': at(-9.3, 2.15, -10.4, 1.7, 'write|wait'),
    'ewers': at(-5.9, 2.28, -5.9, 3.0, 'tend') + at(-4.4, 2.9, -5.8, 3.1, 'folded'),
    'wheels': at(-15.2, 1.45, -15.2, 3.0, 'crank') + at(15.2, 1.45, 15.2, 3.0, 'crank'),
    'rest': seats(2, 9.3, .8, 10.7, .8, 0, 1, 'sit|sittalk') + seats(2, 9.3, 3.1, 10.7, 3.1, 0, -1, 'sittalk|sit'),
    'wait': row(5, -25.0, 2.0, -20.0, 2.0, 0, -1, 'wait|folded|behind') + pair(-14.2, -2.6, 1, .3) + pair(17.6, -2.8, 1, -.2) + pair(23.0, 1.4, .4, 1) + at(-7.8, -2.6, -7.8, -8, 'behind') + at(8.0, -2.4, 8, -8, 'folded') + at(28.0, 1.6, 30, 0, 'wait'),
    # (his back to the stairs: who is coming up he sees in the water)
    'usher': at(-3.7, -4.75, 0, -4.9, 'folded|behind|stand'),
    'guard': at(-2.7, 3.9, 0, 0, 'spear') + at(2.7, 3.9, 0, 0, 'spear') + at(-5.7, -5.2, 0, -8, 'spear') + at(5.7, -5.2, 0, -8, 'spear'),
    'sweep': at(12.2, -2.2, 9, -2, 'sweep') + at(-18.0, 1.6, -21, 1, 'sweep'),
    # on the great stairs, where one waits for whoever has gone in: always along a step, never across it
    'steps': at(-12.3, -14.83, -11.2, -14.83, 'talk|folded|tell', -4.5) + at(-11.2, -14.83, -12.3, -14.83, 'tell|talk|folded', -4.5) + at(-5.4, -10.83, -4, -10.9, 'folded|behind', -2.5) + at(11.9, -12.83, 13.0, -12.83, 'folded|talk', -3.5)
        + at(13.0, -12.83, 11.9, -12.83, 'talk|tell|folded', -3.5) + at(5.5, -8.83, 7, -8.8, 'behind|wait', -1.5) + at(-12.6, -8.17, -11, -8.2, 'wait|folded', -1.1667),
    # the porters: at the foot, and above by the parapet
    'bundles': at(-13.95, -19.66, -14.1, -18.7, 'mend|folded', -6.0) + at(-17.3, -4.45, -17.3, -5.3, 'mend'),
    # she who waits, on what they have; and the child
    'bundle': seat(-15.95, -19.30, .10, -1, 'sit|sit2|sit', -5.575),
    'little': seat(-16.72, -19.42, .5, -.85, 'cross', -5.99),
    'wave': at(-8.15, 2.7, -8.0, 5.3, 'wave|behind|wave'),
}

# ------------------------------------------------------------------------------------------------- the upper garden, the tower, the Sunless Sea, the caves of ice, the passages
Z['upper'] = {
    'walk': pair(-44.0, -4.6, 1, .1) + pair(24.0, -4.8, 1, -.1) + at(-14.0, -3.2, -14, 2, 'behind') + at(33.6, -3.2, 33, 2, 'folded') + at(-30.0, -3.1, -30, 2, 'sight') + at(9.0, 0, 0, 1, 'behind', 1.1),
    'chair': at(44.0, -4.2, 45.1, -3.5, 'folded|behind') + at(46.4, -4.3, 45.1, -3.5, 'folded') + at(43.6, -5.7, 44.6, -5.9, 'talk|folded') + at(44.7, -5.9, 43.6, -5.7, 'tell|folded') + at(-58.2, -4.4, -59.5, -3.6, 'folded'),
    'work': at(-51.0, -5.2, -51, -7, 'plant') + at(17.6, -5.3, 17.6, -7, 'water') + at(-22.6, -5.2, -22.6, -7, 'plant') + at(2.2, -3.0, 2.2, -1.4, 'plant') + at(-6.4, 3.2, -8.4, 4.4, 'water'),
    'dose': at(57.4, -4.9, 58.6, -5.4, 'plant|write'),
    'sweep': at(-37.0, -4.4, -34, -4, 'sweep') + at(38.4, -4.6, 41, -4, 'sweep'),
}
Z['tower'] = {
    'organ': at(-.1, 3.1, 0, 1.4, 'crank', 10.0) + at(3.2, 0.2, 1.2, 0, 'mend', 10.0) + at(-5.7, 2.95, -6.5, 2.95, 'write|read', 10.0),
    'gate': at(-3.2, 2.8, -4.2, 2.8, 'lamp') + at(-2.6, -3.6, -4, -4, 'folded'),
    'steps': at(6.8, 3.4, 8.6, 2.0, 'folded'),
}
Z['ice'] = {
    'pits': at(-3.33, 6.57, -3.2, 7.3, 'crank') + at(3.9, 6.4, 1, 9, 'behind') + at(11.6, 10.2, 10.2, 10.1, 'mend') + at(11.0, -14.93, 11.0, -16.0, 'tend') + at(8.76, -9.62, 8.76, -10.36, 'crank') + at(12.66, -9.52, 12.66, -10.26, 'crank') + at(-8.6, 8.8, -9.8, 10.0, 'mend'),
    'look': at(-5.2, .4, -9, 0, 'folded') + at(3.6, 1.0, 0, 0, 'behind') + at(1.4, -5.4, 0, -9, 'folded'),
    'garden': at(-12.4, 9.4, -14, 11, 'behind') + at(-11.8, -8.6, -14, -11, 'folded'),
}
Z['sea'] = {
    'book': at(-12.6, 28.3, -12.6, 29.3, 'write|read'),
    'boat': at(-.6, 27.4, .9, 25.4, 'patch|behind') + at(2.6, 27.6, 1.8, 26.6, 'lamp'),
    'dock': at(-6.6, 28.0, -4, 20, 'folded') + at(5.2, 28.2, 2, 20, 'behind') + at(11.6, 28.0, 6, 18, 'folded'),
    'walk': at(-16.6, 12.0, -10, 10, 'behind') + at(-16.6, -8.8, -9, -9, 'folded') + at(16.0, 20.4, 9, 14, 'behind'),
}
Z['way'] = {
    'lamps': at(30.0, -12.9, 30.0, -14.2, 'lamp') + at(79.0, -12.6, 79, -14.2, 'lamp') + at(14.8, 4.0, 13.8, 4.0, 'lamp') + at(-24.0, -12.9, -24.0, -14.2, 'lamp'),
    'lift': at(-55.47, -31.42, -54.4, -31.6, 'crank') + at(-56.4, -29.8, -57.6, -31, 'folded'),
    'cart': at(-46.23, -12.24, -47.4, -11.4, 'mend') + at(-49.4, -12.6, -47.6, -11.4, 'folded'),
}
Z['spine'] = {
    'walls': at(-46.4, -1.35, -46.4, 0, 'folded') + at(-28.0, 1.3, -28.0, 0, 'folded') + at(-3.4, 1.4, 0, 0, 'spear') + at(3.4, 1.4, 0, 0, 'spear') + at(25.6, -1.35, 25.6, 0, 'folded') + at(43.0, 1.3, 43.0, 0, 'behind'),
    'talk': pair(-14.6, -.7, 1, .2) + pair(33.4, .7, 1, -.2) + pair(-52.0, .5, 1, .1),
    'mend': at(29.4, -1.0, 29.4, -2.1, 'scour') + at(-37.0, -.9, -37.0, -2.2, 'scour') + at(9.6, 0.4, 7, 0, 'sweep') + at(-22.6, 0.5, -25, 0, 'sweep'),
}

# ------------------------------------------------------------------------------------------------- the gardens, the Chasm, the Bowl
Z['night'] = {
    'benches': sits('bench'),
    'nooks': sits('nook'),
    'tent': sits('tent', 'cross'),
    'swing': sits('swing'),
    'kiosk': sits('measure'),
    'walk': pair(-18.0, -33.0, 1, .2) + pair(12.0, -22.0, 1, -.6) + at(24.6, -16.6, 24, -14, 'folded') + at(-6.0, -47.0, 0, -51, 'behind') + at(33.0, -30.0, 28, -20, 'behind') + pair(36.0, 4.0, .4, 1) + at(8.2, -28.6, 10, -31, 'behind') + at(-14.0, -38.4, -14, -44, 'folded'),
    'work': at(2.6, -30.4, 4.2, -28.6, 'sweep') + at(-24.0, -44.6, -24, -46, 'plant') + at(20.0, -34.0, 21, -33, 'water') + at(-34.6, -30.6, -36, -30, 'plant') + at(35.0, 14.0, 36, 15, 'plant') + at(30.0, 24.0, 31, 25, 'water'),
}
Z['rills'] = {
    'benches': sits('bench', 'sit|sittalk'),
    'trees': at(0, 7.4, 0, 5.6, 'folded') + at(0, -7.4, 0, -5.6, 'behind') + at(7.4, 7.4, 6.6, 6.6, 'behind'),
    'walk': pair(-24.0, .1, 1, .1) + pair(20.4, .2, 1, -.1) + at(-12.0, 13.0, -27, 13, 'behind') + pair(-42.8, -12.0, .1, 1) + at(3.4, 14.4, 6.7, 13.4, 'folded') + pair(24.6, -14.0, 1, .3),
    'work': at(-31.6, -13.0, -30, -13, 'plant') + at(17.6, -13.0, 19, -13, 'plant') + at(20.0, 6.6, 20, 8, 'water') + at(33.0, 14.4, 33, 15.6, 'plant') + at(-21.8, -18.0, -20, -18, 'water') + at(37.6, -26.0, 39.6, -27, 'mend'),
    'scour': at(3.4, -19.4, 2.4, -19.4, 'sweep') + at(-3.4, -16.0, -2.4, -16, 'sweep') + at(12.4, 5.4, 11.2, 5.4, 'sweep') + at(28.0, .9, 28, 2.2, 'sweep') + at(-20.0, -1.6, -20, -3, 'sweep') + at(9.2, -12.0, 8, -12, 'sweep'),
}
Z['forest'] = {
    'lie': sits(r'lie\.[^4]', 'sit'),      # (the fourth is a hollow stump one climbs into by its own steps)
    'hollow': sits('hollow', 'cross'),
    'walk': at(15.4, -14.8, 14.3, -13.9, 'read|folded') + at(-19.6, -14.9, -18.4, -13.8, 'folded') + pair(6.0, -9.4, 1, -.2) + pair(-24.4, 2.4, .2, 1) + at(28.0, -4.6, 26.7, -5.8, 'behind') + at(18.2, 11.0, 19.5, 9.7, 'folded'),
    'work': at(-12.0, -26.6, -10, -27, 'plant') + at(9.0, -21.0, 7.6, -21, 'sweep') + at(24.0, -14.6, 22.6, -15, 'sweep') + at(16.0, 27.0, 15, 28.4, 'plant') + at(-8.0, -5.6, -6, -7, 'water') + at(33.6, -2.4, 35, -2.6, 'mend'),
    'gate': at(26.0, -29.4, 22, -31, 'folded'),
}
Z['chasm'] = {
    'benches': sits('hill.bench', 'sit|sittalk'),
    'behind': sits('behind', 'cross'),
    'lover': sits('lover'),
    'pans': at(-10.4, -36.8, -11.6, -37, 'mend') + at(-8.4, -26.4, -9.9, -26.6, 'folded') + at(-8.6, -40.0, -10, -41, 'knead'),
    'eaters': at(-3.4, -25.4, -4.6, -22, 'sitdrink'),
    'bridge': pair(-6.0, -19.4, 1, .1) + at(2.4, -18.9, 1, -17, 'behind'),
    'floor': at(-7.0, 20.0, -4, 16, 'behind') + at(1.4, 36.0, 0, 40, 'folded') + pair(-6.6, 6.0, .2, 1) + at(3.0, 14.0, 5, 14, 'patch'),
    'valve': at(6.01, 59.87, 7.2, 60.7, 'crank'),
}
Z['bowl'] = {
    'benches': sits('bench', 'sit|sittalk'),
    'book': at(-21.6, 15.0, -22.7, 14.9, 'write|read'),
    'work': at(-4.6, 26.4, -5, 28.5, 'patch') + at(-25.0, 9.6, -26.8, 8.7, 'water') + at(-19.6, -17.4, -21, -18.9, 'plant') + at(12.4, -23.4, 13.2, -24.9, 'water') + at(24.2, -10.4, 25.8, -11.5, 'plant') + at(25.4, 8.4, 26.7, 9.2, 'water') + at(-5.0, 14.6, -4, 13, 'plant', -4.2),
    'walk': pair(-4.0, -26.6, 1, .1) + at(26.6, -1.4, 28.2, -1.5, 'behind') + at(20.4, -20.4, 22.5, -22.5, 'folded') + at(-14.4, 21.8, -8, 14, 'behind') + at(4.0, 26.7, 4, 14, 'folded'),
}
# the wall's four towers and the walk between them, and the garden behind the Vizier's house (their zones are `walls` and `shells`, in the world's axes)

# ------------------------------------------------------------------ the wall: four towers have their watch. One goes up within them, by the low door at the foot; whoever is
# within a wall is not drawn, but takes as long as a stair takes. (cd_z_walls.gd: walk, inward, _postern)
def _walk(z):
    return 7.0 + 1.5 * min(1.0, max(0.0, z / 244.0))


def _tower(c, inn, ground, foot, flanks=(), within=None):
    """[ways]: from the ground to the door, the stair, the head of the tower, the walk on either hand. Without a foot it is come to from the walk only"""
    x, z = c
    y = _walk(z)
    r = 5.17 + 0.055 * (y - ground)
    P = lambda d, h: (round(x + inn[0] * d, 2), round(h, 2), round(z + inn[1] * d, 2))
    a0 = _math.atan2(inn[1], inn[0])
    turn = lambda h: (round(x + 1.5 * _math.cos(a0 + (h - ground) * 2.3), 2), round(h, 2), round(z + 1.5 * _math.sin(a0 + (h - ground) * 2.3), 2))
    n = 34
    stair = [turn(ground + (y - ground) * i / n) for i in range(n + 1)]
    out = []
    if foot:
        door = foot[-1] if within else P(r + 0.42, ground)
        out.append(('walls', 0.0, foot if within else [*foot, door], {'ends': [0]}))
        out.append(('walls', 0.0, [door, *(within or []), *stair], {'in': True, 'ends': []}))
    hatch = P(1.6, y + 3.38)
    out.append(('walls', 0.0, [*[turn(y + 3.38 * i / 9) for i in range(10)], P(2.4, y + 3.38), hatch], {'in': True, 'ends': []}))
    out.append(('walls', 0.0, [hatch, P(0.2, y + 3.38), P(-2.2, y + 3.38), P(-4.2, y + 3.38)], {'ends': []}))
    side = (-inn[1], inn[0])
    for s in (-1, 1):
        out.append(('walls', 0.0, [P(-2.2, y + 3.38), (round(x - inn[0] * 1.7 + side[0] * s * 4.3, 2), round(y + 3.38, 2), round(z - inn[1] * 1.7 + side[1] * s * 4.3, 2))], {'ends': []}))
    for s, far in flanks:
        q = lambda d: (round(x + inn[0] * 2.25 + side[0] * s * d, 2), round(y, 2), round(z + inn[1] * 2.25 + side[1] * s * d, 2))
        out.append(('walls', 0.0, [stair[-1], q(5.55)], {'in': True, 'ends': []}))
        n = int(_math.ceil((far - 5.55) / 2.0))
        out.append(('walls', 0.0, [q(5.55 + (far - 5.55) * i / n) for i in range(n + 1)], {'ends': []}))
    return out


# the two on either hand of the main gate: one goes up from the company's own room (cd_z_court_rooms.gd _company), and over the gate's vault from the one to the other
WAYS += _tower((61.5, 0.0), (0, 1), -1.5, [(65.1, -1.5, 19.3), (65.15, -1.5, 18.42)], [(1, 34.0), (-1, 28.0)], [(64.6, -1.5, 14.0), (63.0, -1.5, 6.0)])
WAYS += _tower((-61.5, 0.0), (0, 1), -1.5, None, [(-1, 34.0), (1, 28.0)])
for s in (1, -1):
    WAYS.append(('walls', 0.0, [(s * 27.5, 7.0, 2.25), (s * 25.45, 7.0, 1.4)], {'ends': []}))
WAYS.append(('walls', 0.0, [(25.45, 7.0, 1.4), (12.0, 10.0, 1.4), (-12.0, 10.0, 1.4), (-25.45, 7.0, 1.4)], {'in': True, 'ends': []}))
WAYS += _tower((-131.0, 244.0), (0, -1), 0.7, [(-131.0, 0.7, 237.4)], [(1, 12.0), (-1, 20.0)])
WAYS += _tower((185.0, 244.0), (0, -1), 0.33, [(185.0, 0.33, 237.4)], [])      # (the aqueduct's piers stand on the walk there)
_h = lambda z: _walk(z) + 3.38
Z['walls'] = {
    'tower.e': at(61.5, -4.4, 61.5, -20, 'sight|behind', _h(0)) + at(57.3, -1.9, 40, -14, 'spear|folded', _h(0)),
    'tower.w': at(-61.5, -4.4, -61.5, -20, 'behind|sight', _h(0)) + at(-57.3, -1.9, -40, -14, 'spear|folded', _h(0)),
    'walk.e': at(44.0, 1.25, 44, -10, 'folded|behind', 7.0) + at(33.0, 1.25, 30, -10, 'spear', 7.0) + at(84.0, 1.25, 84, -10, 'behind', 7.0),
    'walk.w': at(-44.0, 1.25, -44, -10, 'behind|folded', 7.0) + at(-33.0, 1.25, -30, -10, 'spear', 7.0) + at(-84.0, 1.25, -84, -10, 'folded', 7.0),
    'tower.south': at(-131.0, 248.4, -131, 270, 'sight|behind', _h(244)) + at(-135.2, 245.8, -150, 262, 'spear|folded', _h(244)),
    'tower.loads': at(185.0, 248.4, 185, 270, 'behind|sight', _h(244)) + at(180.8, 245.8, 172, 262, 'spear|folded', _h(244)),
}
# the Grand Vizier's own garden, which is no room of the plan (cd_shell_vizier.gd): what lies in such a plot belongs to a room, for the ways
PLOTS = [('chasm.hill', 98.0, 149.2, 144.0, 158.6), ('sultan.bed', -1.7, 214.9, 1.7, 217.6)]      # (and the bay of the state bedchamber: cd_bay.gd)
Z['shells'] = {
    'garden.house': seat(141.75, 153.59, -1, 0.05, 'sit|read|sitdrink', None),
    'garden.work': at(103.2, 157.4, 104.6, 155.6, 'water', 0.33) + at(115.2, 157.3, 115.9, 155.5, 'plant', 0.33) + at(130.4, 150.6, 131, 152.6, 'water', 0.33) + at(136.4, 157.3, 136.6, 154.6, 'plant', 0.33),
    'garden.walk': at(120.5, 150.9, 120.5, 154.1, 'folded|behind', 0.33) + at(110.0, 150.7, 110.6, 152.6, 'behind', 0.33),
}

# ------------------------------------------------------------------ further ways of its own
# the eight cells of the monks: their doors are narrower than two steps of the lattice
for x0, z0, z1, s in ((-31.35, 8.0, 12.5, -1), (-31.35, 13.0, 17.5, -1), (-31.35, 18.4, 22.9, -1), (-31.35, 23.4, 28.0, -1), (-24.65, 8.0, 12.2, 1), (-24.65, 12.7, 16.7, 1), (-24.65, 19.3, 23.3, 1), (-24.65, 23.8, 28.0, 1)):
    m = (z0 + z1) * 0.5
    WAYS.append(('temple', 0.0, [(x0 - s * 1.2, m), (x0 + s * 0.9, m), (x0 + s * 2.2, m - 0.1), (x0 + s * 2.75, m - 0.75)], {'ends': [0]}))
# along the pipe behind the three bellows; the maze of linen; behind the high table, from either end; the ship of the ledgers, fore and aft; the ledge behind the falling water
WAYS.append(('court', 0.0, [(4.6, 34.05), (3.0, 34.2), (-2.2, 34.2), (-7.4, 34.2), (-10.4, 33.6)], {'ends': [0]}))
WAYS.append(('under', 0.0, [(-42.8, -18.1), (-42.8, -16.65), (-39.05, -16.65), (-39.05, -8.4), (-44.3, -8.4), (-44.3, -10.1), (-46.0, -10.15), (-46.0, -14.85), (-42.8, -14.9), (-42.75, -13.3), (-42.9, -12.6)], {'ends': [0]}))
WAYS.append(('feast', 0.0, [(4.6, 0.0, 12.3), (4.6, 0.17, 13.05), (4.7, 0.34, 13.5), (5.35, 0.34, 14.1), (5.4, 0.34, 15.4), (5.2, 0.34, 16.75), (4.65, 0.34, 16.85), (3.3, 0.34, 17.25), (1.97, 0.34, 17.25), (0.65, 0.34, 17.25)], {'ends': [0]}))
WAYS.append(('feast', 0.0, [(-8.6, 0.0, 12.3), (-8.6, 0.17, 13.05), (-8.7, 0.34, 13.5), (-9.4, 0.34, 14.1), (-9.45, 0.34, 15.4), (-9.2, 0.34, 16.75), (-8.65, 0.34, 16.85), (-7.4, 0.34, 17.25), (-6.1, 0.34, 17.25), (-4.85, 0.34, 17.2), (-3.75, 0.34, 16.6), (-3.2, 0.34, 15.95)], {'ends': [0]}))
# between the second fire and the third, to the wheel of the spit
WAYS.append(('kitchen', 0.0, [(16.3, -9.72), (17.4, -9.72), (18.50, -9.72)], {'ends': [0]}))
WAYS.append(('way', 0.0, [(-55.1, 0.0, -28.5), (-54.6, 0.0, -28.9), (-54.25, 0.36, -29.5)], {'ends': [0]}))
WAYS.append(('way', 0.0, [(-54.12, 7.60, -32.5), (-54.62, 8.0, -32.98), (-55.0, 8.0, -33.3), (-55.1, 8.0, -33.55)], {'ends': [-1]}))
WAYS.append(('vizier', 1.78, [(-8.0, 3.05), (-4.6, 3.1)], {'ends': [0]}))
WAYS.append(('vizier', 1.78, [(-8.8, 3.05), (-12.6, 3.1)], {'ends': [0]}))
WAYS.append(('chasm', -0.9, [(6.6, 50.6), (6.2, 52.6), (5.1, 53.55), (4.2, 54.45), (3.75, 56.0), (4.2, 57.55), (4.95, 58.35), (5.9, 58.95), (6.0, 60.6), (6.3, 62.4), (5.8, 64.3), (4.8, 64.8), (3.0, 65.15), (0.0, 65.2), (-3.0, 65.3), (-3.0, 66.6), (-3.1, 67.7)], {'ends': [0]}))


def _ring(j, bench):
    """along the brink of a ring of the Bowl, from the guests' stair to the seat"""
    r = [28.0, 25.6, 22.4, 19.2, 16.0, 12.8, 9.6][j + 1] + 0.55
    a0, a1 = 139.0, float(bench)
    n = max(2, int(abs(a1 - a0) / 7.0))
    b = [28.0, 25.6, 22.4, 19.2, 16.0][j] - 1.15
    p = lambda a, q: (round(q * _math.cos(_math.radians(a)), 2), round(q * _math.sin(_math.radians(a)), 2))
    return ('bowl', -float(j), [p(a0 + (a1 - a0) * i / n, r) for i in range(n + 1)] + [p(a1, b)], {'ends': [0]})


WAYS += [_ring(1, 200.0), _ring(2, 246.0), _ring(3, 292.0), _ring(4, 62.0)]
