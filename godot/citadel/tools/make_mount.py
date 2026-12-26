"""HOW LOW THE OPEN WORLD'S GROUND MUST LIE UNDER THE CITADEL (2026-12-26): for every corner of its four-metre lattice the lowest floor drawn within a cell of it, in the
plan's metres, as decimetres (int16, -32768: none) -> data/mount.bin, which cd_place.gd reads. (And no higher than the floor of any closed room of the plan as near as that: a
cave has corners where no floor is drawn.) From what tools/dump_plan.gd and tools/drawn.gd wrote, walls and shells with it:
  python3 tools/harness.py lock --lane auto --stall 60 --desc "plan" -- godot --headless --path godot -s res://citadel/tools/dump_plan.gd -- <folder>/plan.json
  python3 tools/harness.py lock --lane auto --stall 90 --desc "what is drawn" -- godot --headless --path godot -s res://citadel/tools/drawn.gd -- --no-gi --out=<folder>/drawn
  python3 tools/harness.py lock --lane auto --stall 90 --desc "what is drawn" -- godot --headless --path godot -s res://citadel/tools/drawn.gd -- --no-gi --zones=walls,shells --out=<folder>/drawn
  cd godot/citadel/tools; CITADEL_RAW=<folder> python3 make_mount.py [--check]       (needs numpy; about a minute. --check writes nothing: it fails if a floor lies lower now)"""
import json, os, sys
import numpy as np
D = os.path.join(os.environ.get('CITADEL_RAW', '.'), 'drawn')
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'mount.bin')
X0, Z0, NX, NZ, STEP = -208, -40, 105, 73, 4.0      # (cd_place.gd FX FZ NX NZ STEP)
FLAT = 0.30                                         # how level a face must be to count as a floor
AIR = ('leaf', 'grow', 'plant', '/wa.mist')


def zone(z, need, who, idx):
    J = json.load(open(os.path.join(D, z + '.json'), encoding='utf-8'))
    raw = np.memmap(os.path.join(D, z + '.bin'), np.uint8, 'r')
    G = np.array(J['xf']).reshape(3, 4)
    for key, off, nv, ni, xs in J['meshes']:
        if any(q in key for q in AIR):
            continue
        v = np.frombuffer(raw[off:off + nv * 12].tobytes(), np.float32).reshape(-1, 3).astype(np.float64)
        ix = np.frombuffer(raw[off + nv * 12:off + nv * 12 + ni * 4].tobytes(), np.int32).reshape(-1, 3)
        for x in xs:
            M = np.array(x).reshape(3, 4)
            w = (v @ M[:, :3].T + M[:, 3]) @ G[:, :3].T + G[:, 3]
            t = w[ix]
            n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0])
            ln = np.linalg.norm(n, axis=1)
            t = t[(ln > 1e-4) & (-n[:, 1] > FLAT * ln)]      # (faces wind clockwise: the normal is the other way)
            for _ in range(14):                             # what is larger than a cell is cut up
                if len(t) == 0:
                    break
                big = np.maximum(np.ptp(t[:, :, 0], axis=1), np.ptp(t[:, :, 2], axis=1)) > STEP
                if not big.any():
                    break
                b = t[big]
                e = np.stack([np.linalg.norm(b[:, (k + 1) % 3][:, [0, 2]] - b[:, k][:, [0, 2]], axis=1) for k in range(3)], 1)
                k = e.argmax(1)
                r = np.arange(len(b))
                p, q, s = b[r, k], b[r, (k + 1) % 3], b[r, (k + 2) % 3]
                m = (p + q) / 2
                t = np.concatenate([t[~big], np.stack([p, m, s], 1), np.stack([m, q, s], 1)])
            if len(t) == 0:
                continue
            lo, hi = t.min(1), t.max(1)
            i0 = np.floor((lo[:, 0] - STEP - X0) / STEP + 1e-6).astype(int) + 1
            i1 = np.ceil((hi[:, 0] + STEP - X0) / STEP - 1e-6).astype(int) - 1
            j0 = np.floor((lo[:, 2] - STEP - Z0) / STEP + 1e-6).astype(int) + 1
            j1 = np.ceil((hi[:, 2] + STEP - Z0) / STEP - 1e-6).astype(int) - 1
            for di in range(4):
                for dj in range(4):
                    a, c = i0 + di, j0 + dj
                    m = (a <= i1) & (c <= j1) & (a >= 0) & (a < NX) & (c >= 0) & (c < NZ)
                    if m.any():
                        old = need.copy()
                        np.minimum.at(need, c[m] * NX + a[m], lo[m, 1])
                        who[need < old] = idx


def rooms(need):
    """the floors of the plan's closed rooms, as far as a cell beyond their walls"""
    for r in json.load(open(os.path.join(D, '..', 'plan.json'), encoding='utf-8'))['rooms']:
        if r.get('open'):
            continue
        p = np.array(r['poly'], float)
        a, b = p, np.roll(p, -1, 0)
        for j in range(NZ):
            for i in range(NX):
                x, z = X0 + STEP * i, Z0 + STEP * j
                if x < p[:, 0].min() - STEP or x > p[:, 0].max() + STEP or z < p[:, 1].min() - STEP or z > p[:, 1].max() + STEP:
                    continue
                q = np.array([x, z])
                t = np.clip(((q - a) * (b - a)).sum(1) / np.maximum(((b - a) ** 2).sum(1), 1e-9), 0, 1)
                near = np.linalg.norm(a + (b - a) * t[:, None] - q, axis=1).min() < STEP
                up = (a[:, 1] > z) != (b[:, 1] > z)
                with np.errstate(divide='ignore', invalid='ignore'):
                    inside = (up & (x < (b[:, 0] - a[:, 0]) * (z - a[:, 1]) / (b[:, 1] - a[:, 1]) + a[:, 0])).sum() % 2 == 1
                if near or inside:
                    need[j * NX + i] = min(need[j * NX + i], r['y'])


def main():
    zs = sorted(q[:-5] for q in os.listdir(D) if q.endswith('.json') and q != 'land.json')
    if not {'walls', 'shells'} <= set(zs):
        sys.exit('make_mount: walls and shells have not been dumped (tools/drawn.gd --zones=walls,shells)')
    need = np.full(NX * NZ, 1e9)
    who = np.full(NX * NZ, -1)
    for k, z in enumerate(zs):
        zone(z, need, who, k)
    rooms(need)
    dm = np.where(need > 1e8, -32768, np.floor(need * 10.0)).astype('<i2')
    if '--check' in sys.argv:
        was = np.fromfile(OUT, '<i2')
        bad = [(int(X0 + STEP * (k % NX)), int(Z0 + STEP * (k // NX)), was[k] / 10, dm[k] / 10, zs[who[k]]) for k in np.nonzero((dm != -32768) & (dm < np.where(was == -32768, 32767, was)))[0]]
        print('make_mount: %d of %d corners have a floor lower than the file knows%s' % (len(bad), NX * NZ, ': ' + '; '.join('(%d, %d) %.1f now %.1f, %s' % b for b in bad[:12]) if bad else ''))
        sys.exit(1 if bad else 0)
    dm.tofile(OUT)
    print('make_mount: %d zones, %d corners with a floor, the lowest %.1f m' % (len(zs), int((dm != -32768).sum()), dm[dm != -32768].min() / 10))


if __name__ == '__main__':
    main()
