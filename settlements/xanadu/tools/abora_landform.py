"""Mount Abora's island at 1:1: scale-model edit 49's features drawn on the station's ground (sub-session 01, 2026-12-04).

Edit 49 (5.1e49, tools/scale-model/edit_549_abora_ridges.py, the owner: "make the rest of Mt Abora's island more hilly / ridge
lines") gave the long isle spurs, gullies between them, a parasitic east cone and a lava ridge on the model's 2 km cells, and
wrote the same lines into the record lf_abora (spurs, gullies, flank_cones, ridges; px and metres). The station's base is the
lake-shore raster (500 m), cut before edit 49, so the isle under it is still the old platform. This module draws the edit's
own closed forms, continuously, on that base: the same lines, at 1:1 instead of smeared over 2 km cells.

  - read from lf_abora (landforms.json), at the worktree's model or, while the edit is on its own branch, at a commit
    (XA_MODEL_REV=<rev>: `git show <rev>:tools/scale-model/model/data/landforms.json`; tools/scale-model is never edited);
  - only the isle's dry ground moves (the model's dry component under the summit, and the base over the lake): no water,
    so the shore and the 6 km strait to Phēr stay as they are;
  - held as the edit holds them: the summit's core, the Dream Road's corridor (px 844-846 x 1499-1503), every seat;
  - off by itself once the base carries edit 49 (the raster re-cut: its east cone's crest stands within 150 m of crest_m),
    so the re-cut is never drawn twice.
The numbers the record does not carry (the gullies' peak, ramp, floor) are the edit's own (GULLY_DEFAULTS).
"""
import json, os, subprocess
import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
LF_REL = 'tools/scale-model/model/data/landforms.json'
M = 2000.0
LAKE = -520.0
GULLY_DEFAULTS = dict(r_peak_m=4500.0, off_deg=25.0, ramp_deg=10.0, floor_over_lake_m=60.0, min_over_lake_m=100.0)
SPUR_DEFAULTS = dict(r0_m=2800.0, r_full_m=4000.0, toe_m=2500.0)
PLATFORM_M = -260.0
CORRIDOR = (844, 846, 1499, 1503)            # the Dream Road's cells, x0, x1, y0, y1 inclusive (edit 49's)
HOLD_SEATS = [(845.075, 1502.493), (844.545, 1499.98), (834.72, 1498.14), (851.48, 1499.2), (856.16, 1501.75)]
SEAT_HOLD_M = (500.0, 1100.0)               # a seat's ground held inside the first, eased out by the second
CORE_HOLD_M = (2600.0, 2800.0)              # the summit's own cone (the spurs begin at 2.8 km)
ISLE_SEED = (845, 1499)


def sstep(a, b, x):
    t = np.clip((np.asarray(x, float) - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def load_lf(rev=None):
    """lf_abora, at the worktree's model or at `rev` (XA_MODEL_REV)"""
    rev = rev if rev is not None else os.environ.get('XA_MODEL_REV') or None
    if rev:
        txt = subprocess.run(['git', 'show', '%s:%s' % (rev, LF_REL)], cwd=ROOT, capture_output=True, check=True).stdout.decode('utf-8')
    else:
        txt = open(os.path.join(ROOT, *LF_REL.split('/')), encoding='utf-8').read()
    return next(l for l in json.loads(txt)['landforms'] if l['id'] == 'lf_abora')


class AboraIsle:
    """edit 49's lines as a height delta on a base (px, py: the model's full px; b: the base's heights there)"""

    def __init__(self, whas, base_at_px, rev=None):
        self.lf = load_lf(rev)
        self.on = bool(self.lf.get('spurs'))
        self.why = 'lf_abora has no spurs (edit 49 not in this model)' if not self.on else ''
        self.cx, self.cy = float(self.lf['px']), float(self.lf['py'])
        if self.on:
            fc = self.lf['flank_cones'][0]
            got = float(np.asarray(base_at_px(np.array([fc['px']]), np.array([fc['py']])))[0])
            if got > fc['crest_m'] - 150.0:
                self.on = False
                self.why = 'the base carries edit 49 already (%s at %.0f m against its crest %.0f m)' % (fc['name'], got, fc['crest_m'])
            else:
                self.why = 'drawn: the base is the old platform under %s (%.0f m; its crest %.0f m)' % (fc['name'], got, fc['crest_m'])
        # the isle: the model's dry component under the summit, as a weight eased over half a cell
        lab, _ = ndimage.label(~whas)
        isle = (lab == lab[ISLE_SEED[1], ISLE_SEED[0]]).astype(float)
        self.isle = ndimage.uniform_filter(isle, 2)          # 1 on the isle, falling to 0 a cell out
        self.y0, self.x0 = 1470, 815                         # a window round the isle for speed
        self.win = self.isle[self.y0:1530, self.x0:875]

    def isle_w(self, px, py):
        w = ndimage.map_coordinates(self.win, [py - self.y0 - 0.5, px - self.x0 - 0.5], order=1, mode='constant', cval=0.0)
        return np.clip((w - 0.35) / 0.4, 0.0, 1.0)

    def hold_w(self, px, py):
        """1 where the edit holds the ground (the summit's core, the corridor, the seats), easing to 0"""
        r = np.hypot(px - self.cx, py - self.cy) * M
        h = 1.0 - sstep(CORE_HOLD_M[0], CORE_HOLD_M[1], r)
        x0, x1, y0, y1 = CORRIDOR
        dx = np.maximum(np.maximum(x0 - px, px - (x1 + 1)), 0.0) * M
        dy = np.maximum(np.maximum(y0 - py, py - (y1 + 1)), 0.0) * M
        h = np.maximum(h, 1.0 - sstep(0.0, 600.0, np.hypot(dx, dy)))
        for sx, sy in HOLD_SEATS:
            h = np.maximum(h, 1.0 - sstep(SEAT_HOLD_M[0], SEAT_HOLD_M[1], np.hypot(px - sx, py - sy) * M))
        return h

    def shaped(self, b, px, py):
        """the edit's new ground where b is its old ground (edit_549.shape's lines, continuous)"""
        lf = self.lf
        dx, dy = (px - self.cx) * M, (py - self.cy) * M
        r = np.hypot(dx, dy)
        brg = np.degrees(np.arctan2(dx, -dy)) % 360.0
        En = b.copy()
        for s in lf['spurs']:
            br = np.radians(s['bearing_deg'])
            ux, uy = np.sin(br), -np.cos(br)
            along = dx * ux + dy * uy
            across = np.abs(-dx * uy + dy * ux)
            L = float(s['len_m'])
            a = sstep(SPUR_DEFAULTS['r0_m'], SPUR_DEFAULTS['r_full_m'], along) * (1.0 - sstep(L - SPUR_DEFAULTS['toe_m'], L, along))
            En = np.maximum(En, b + float(s['rise_m']) * a * np.exp(-(across / float(s['w_m'])) ** 2))
        g = dict(GULLY_DEFAULTS)
        r0, r1 = lf['gullies']['r_m']
        off = np.min(np.stack([np.abs((brg - s['bearing_deg'] + 180.0) % 360.0 - 180.0) for s in lf['spurs']]), axis=0)
        prof = np.where(r < g['r_peak_m'], (r - r0) / (g['r_peak_m'] - r0), (r1 - r) / (r1 - g['r_peak_m']))
        gw = np.clip((off - g['off_deg']) / g['ramp_deg'], 0, 1) * np.clip(prof, 0, 1)
        low = np.maximum(b - float(lf['gullies']['depth_m']) * gw, LAKE + g['floor_over_lake_m'])
        En = np.where((gw > 0) & (b > LAKE + g['min_over_lake_m']), np.minimum(En, low), En)
        for c in lf['flank_cones']:
            rr = np.hypot(px - c['px'], py - c['py']) * M
            base = np.maximum(b, PLATFORM_M)
            cz = base + (c['crest_m'] - base) * np.clip(1.0 - rr / c['r_m'], 0, 1) ** c['exp']
            En = np.maximum(En, np.where(rr < c['r_m'], cz, -1e9))
        for rd in lf['ridges']:
            pts = [(p[0], p[1], h) for p, h in zip(rd['path_px'], rd['crest_m'])]
            best_d = np.full(np.shape(b), 1e18)
            best_h = np.zeros(np.shape(b))
            for (ax, ay, ah), (bx, by, bh) in zip(pts[:-1], pts[1:]):
                vx, vy = bx - ax, by - ay
                t = np.clip(((px - ax) * vx + (py - ay) * vy) / (vx * vx + vy * vy), 0, 1)
                d = np.hypot(px - (ax + vx * t), py - (ay + vy * t)) * M
                better = d < best_d
                best_d = np.where(better, d, best_d)
                best_h = np.where(better, ah + (bh - ah) * t, best_h)
            rise = np.clip(best_h - b, 0, None) * np.exp(-(best_d / float(rd['w_m'])) ** 2)
            En = np.maximum(En, np.where(rise > 0.5, b + rise, -1e9))
        return En

    def apply(self, b, px, py):
        """b with the edit drawn on the isle's dry ground (unchanged everywhere else, and when off)"""
        b = np.asarray(b, float)
        if not self.on:
            return b
        px, py = np.asarray(px, float), np.asarray(py, float)
        near = (np.abs(px - self.cx) < 20.0) & (np.abs(py - self.cy) < 9.0)
        if not near.any():
            return b
        out = b.copy()
        bn, xn, yn = b[near], px[near], py[near]
        w = self.isle_w(xn, yn) * (1.0 - self.hold_w(xn, yn)) * sstep(LAKE + 2.0, LAKE + 40.0, bn)
        out[near] = bn + (self.shaped(bn, xn, yn) - bn) * w
        return out

def check(rev=None):
    """the checks, each with a negative (python settlements/xanadu/tools/abora_landform.py --check [--rev=<rev>])"""
    import importlib.util
    s = importlib.util.spec_from_file_location('erehwon_station', os.path.join(ROOT, 'settlements', 'xanadu', 'tools', 'bake_erehwon_station.py'))
    ST = importlib.util.module_from_spec(s)
    if rev:
        os.environ['XA_MODEL_REV'] = rev
    s.loader.exec_module(ST)
    G = ST.ErehwonGround()
    A = G.isle49
    fails = [0]

    def ok(name, good, detail=''):
        fails[0] += 0 if good else 1
        print(('PASS  ' if good else 'FAIL  ') + name + ('  (%s)' % detail if detail else ''))

    print('edit 49 on the isle: %s' % A.why)
    raw = lambda px, py: ST.V1.sample_edit7(G.ras, px, py, G.fb)
    # a 100 m grid over the isle and the strait to Pher
    PY_, PX_ = np.mgrid[1488.0:1508.0:0.05, 826.0:866.0:0.05]
    b0 = raw(PX_.ravel(), PY_.ravel())
    b1 = A.apply(b0, PX_.ravel(), PY_.ravel())
    d = b1 - b0
    ok('edit 49 is drawn (lf_abora has its lines and the base predates them)', A.on, A.why)
    fc = A.lf['flank_cones'][0]
    c0 = float(raw(np.array([fc['px']]), np.array([fc['py']]))[0])
    c1 = float(A.apply(np.array([c0]), np.array([fc['px']]), np.array([fc['py']]))[0])
    ok('%s stands at its crest (%.0f m)' % (fc['name'], fc['crest_m']), abs(c1 - fc['crest_m']) < 30.0, '%.0f m, the base %.0f m' % (c1, c0))
    ok('negative: the base alone is the old platform there (the check catches a stamp left off)', abs(c0 - fc['crest_m']) >= 30.0, '%.0f m' % c0)
    wet = b0 <= LAKE + 2.0
    ok('no water moves: every point of the lake (%d) keeps its height' % int(wet.sum()), float(np.abs(d[wet]).max()) < 1e-6, 'worst %.2e m' % float(np.abs(d[wet]).max()))
    # the strait: the water between the cone's north foot and Pher's shore stays open (a wet run along every column)
    st = (PX_ >= 838.0) & (PX_ <= 846.0) & (PY_ >= 1491.5) & (PY_ <= 1496.5)
    cols = np.unique(PX_[st])

    def open_cols(h):
        n = 0
        for c in cols:
            col = st & (PX_ == c)
            n += int((h.reshape(PX_.shape)[col] < LAKE).any())
        return n
    n0, n1 = open_cols(b0), open_cols(b1)
    ok('the strait to Pher stays open water (%d columns across it with water before, %d after)' % (n0, n1), n1 == n0 and n0 > 0, '')
    # negative: the edit's lines drawn with no isle mask and no dry gate (the model's cells, 2 km, would do this at 1:1)
    bn = A.shaped(b0, PX_.ravel(), PY_.ravel()) * (1.0 - A.hold_w(PX_.ravel(), PY_.ravel())) + b0 * A.hold_w(PX_.ravel(), PY_.ravel())
    ok('negative: drawn on the water too, the lines would raise the lake floor (the check catches it)', float(np.abs((bn - b0)[wet]).max()) > 1.0,
       '%.0f m at worst' % float(np.abs((bn - b0)[wet]).max()))
    # held: the summit, the corridor's middle and every seat on the isle
    hp = [(A.cx, A.cy, 'the summit')] + [(x, y, 'seat %.1f,%.1f' % (x, y)) for x, y in HOLD_SEATS] + [(845.5, 1501.0, 'the Dream Road')]
    hx, hy = np.array([p[0] for p in hp]), np.array([p[1] for p in hp])
    hb = raw(hx, hy)
    hd = np.abs(A.apply(hb, hx, hy) - hb)
    ok('held: the summit, the Dream Road and the isle\'s seats keep their ground', float(hd.max()) < 1.0, 'worst %.2f m (%s)' % (float(hd.max()), hp[int(hd.argmax())][2]))
    hn = np.abs(A.shaped(hb, hx, hy) - hb)
    ok('negative: unheld, the lines move some of them (the check catches it)', float(hn.max()) >= 1.0, '%.0f m at %s' % (float(hn.max()), hp[int(hn.argmax())][2]))
    # the relief the edit asks for: the isle's ground more than 5 km from the summit
    r = np.hypot(PX_.ravel() - A.cx, PY_.ravel() - A.cy) * M
    out = (A.isle_w(PX_.ravel(), PY_.ravel()) > 0.99) & (r > 5000.0) & (b0 > LAKE + 2.0)
    ok('the isle more than 5 km out is hillier (std of its heights up)', float(b1[out].std()) > float(b0[out].std()) * 1.3,
       'std %.0f m (was %.0f m), range %.0f m (was %.0f m), raised to %.0f m, cut to %.0f m' % (float(b1[out].std()), float(b0[out].std()),
       float(np.ptp(b1[out])), float(np.ptp(b0[out])), float(d.max()), float(-d.min())))
    # off by itself once the base carries the edit (a stand-in base: the crest already there, or the platform)
    NOWATER = np.zeros(A.isle.shape, bool)
    A2 = AboraIsle(NOWATER, lambda px, py: np.full(np.shape(px), fc['crest_m'] - 20.0), rev)
    ok('off once the base carries edit 49 (a re-cut raster: never drawn twice)', not A2.on, A2.why)
    A3 = AboraIsle(NOWATER, lambda px, py: np.full(np.shape(px), PLATFORM_M), rev)
    ok('negative: on a base still at the platform it is on (the check catches it)', A3.on, A3.why)
    print('abora_landform --check: %s' % ('all pass' if fails[0] == 0 else '%d failed' % fails[0]))
    return 1 if fails[0] else 0


if __name__ == '__main__':
    import sys
    rv = [a.split('=', 1)[1] for a in sys.argv if a.startswith('--rev=')]
    if '--check' in sys.argv:
        sys.exit(check(rv[0] if rv else None))