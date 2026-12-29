"""What the rim looks like from the house, all the way round, without the engine: make_rim.py --sheet=<png>. Four strips of ninety degrees by day, then by night
(north by east; each strip 26 degrees high), the light and the haze as shaders/bn_rim.gdshader has them; and beside it <png>_map.png, the land from above."""
import numpy as np


def agx(c):
    c = np.maximum(c, 0)
    a = np.array([[0.842479, 0.0784336, 0.0792237], [0.0423303, 0.8784686, 0.0791661], [0.0423756, 0.0784336, 0.8791430]])
    c = c @ a.T
    x = np.clip((np.log2(np.maximum(c, 1e-10)) + 12.47393) / 16.5, 0, 1)
    x2 = x * x
    x4 = x2 * x2
    y = 15.5 * x4 * x2 - 40.14 * x4 * x + 31.96 * x4 - 6.868 * x2 * x + 0.4298 * x2 + 0.1191 * x - 0.00232
    b = np.array([[1.196879, -0.0980209, -0.0990297], [-0.0528969, 1.1519031, -0.0989612], [-0.0529716, -0.0980434, 1.1510737]])
    return np.clip(y @ b.T, 0, 1)


def sheet(g, P, A, B, path, eye=45.0, e0=-2.5, e1=25.0, px=16):
    from PIL import Image
    H, W = A.shape[:2]
    cols, rows = P.shape[:2]
    # every dot of the picture has its place: between the corners
    i = (np.arange(W) + 0.5) / W * cols
    i0 = np.floor(i).astype(int) % cols
    f = (i - np.floor(i))[None, :, None]
    t = np.linspace(0, rows - 1, H)
    j0 = np.minimum(np.floor(t).astype(int), rows - 2)
    ft = (t - j0)[:, None, None]
    pc = P.transpose(1, 0, 2)
    col = pc[:, i0] * (1 - f) + pc[:, (i0 + 1) % cols] * f
    p = col[j0] * (1 - ft) + col[j0 + 1] * ft                       # [H, W, 3]
    att = np.concatenate([p, A.astype(float) / 255, B.astype(float) / 255], -1)
    r = np.hypot(p[..., 0], p[..., 2])
    e = np.degrees(np.arctan2(p[..., 1] - eye, r))
    ne = int((e1 - e0) * px)
    E = np.repeat((e0 + (np.arange(ne) + 0.5) / px)[:, None], W, 1)
    top = np.full(W, -90.0)
    buf = np.full((ne, W, att.shape[-1]), np.nan)
    top = np.maximum(top, e[0])
    for k in range(1, H):
        m = (E > top) & (E <= e[k]) & (e[k] > e[k - 1])
        if m.any():
            w = np.clip((E - e[k - 1]) / np.maximum(e[k] - e[k - 1], 1e-6), 0, 1)[..., None]
            v = att[k - 1][None] * (1 - w) + att[k][None] * w
            buf[m] = v[m]
        top = np.maximum(top, e[k])
    parts = []
    for sd, sc, amb, hc in [((0.21, 0.54, -0.85), (2.15, 1.9, 1.5), (0.50, 0.60, 0.70), (0.30, 0.36, 0.42)), ((0.49, 0.42, -0.76), (0.30, 0.33, 0.39), (0.19, 0.215, 0.26), (0.036, 0.040, 0.048))]:
        im = agx(shade(buf, sd, sc, amb, hc, eye))[::-1]
        q = W // 4
        parts += [im[:, k * q:(k + 1) * q] for k in range(4)]
    a = (np.concatenate(parts, 0) * 255).astype(np.uint8)
    im = Image.fromarray(a)
    im = im.resize((int(im.width * 90 * px / (W // 4) / 1), im.height), Image.BILINEAR)
    im.save(path)
    h = g['h']
    gz, gx = np.gradient(h, g['d'])
    n = np.stack([-gx, np.ones_like(h), -gz], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    s = np.clip((n * (np.array([-0.5, 0.6, -0.6]) / 0.985)).sum(-1), 0, 1)
    m = np.stack([s, s * (1 - 0.25 * g['scree']), s * (1 - 0.35 * g['fan'])], -1)
    Image.fromarray((np.clip(m, 0, 1) * 255).astype(np.uint8)).save(path.replace('.png', '_map.png'))
    print(path, im.size)


def shade(b, sun, sun_col, amb, haze_col, eye):
    p, nx, nz, op, face, stone, snow, tone, wet = b[..., :3], b[..., 3] * 2 - 1, b[..., 4] * 2 - 1, b[..., 5], b[..., 6], b[..., 7], b[..., 8], b[..., 9], b[..., 10]
    sky = np.isnan(p[..., 0])
    n = np.stack([nx, np.sqrt(np.clip(1 - nx * nx - nz * nz, 0.0, 1)), nz], -1)
    rock = np.array([0.17, 0.15, 0.135]) * (0.55 + 0.9 * tone)[..., None]
    col = rock * (1 - stone[..., None]) + np.array([0.27, 0.245, 0.225]) * stone[..., None]
    flat = np.clip((0.12 - (1 - n[..., 1])) / 0.08, 0, 1) * (1 - stone)
    col = col * (1 - flat[..., None]) + np.array([0.21, 0.17, 0.11]) * flat[..., None]
    s = np.clip((snow - 0.36) / 0.16, 0, 1)[..., None]
    col = col * (1 - s) + np.array([0.80, 0.83, 0.88]) * s
    sd = np.array(sun, float) / np.linalg.norm(sun)
    out = col * (np.array(sun_col) * np.maximum((n * sd).sum(-1), 0)[..., None] + np.array(amb) * op[..., None] ** 1.5)
    d = np.sqrt(p[..., 0] ** 2 + (p[..., 1] - eye) ** 2 + p[..., 2] ** 2)
    hh = 95.0
    a, c = np.exp(-(eye + 36) / hh), np.exp(-np.maximum(p[..., 1] + 36, 0) / hh)
    dy = p[..., 1] - eye
    far = np.abs(dy) >= 2
    m = np.where(far, hh * (a - c) / np.where(far, dy, 1), 0.5 * (a + c))
    k = 1 - np.exp(-d * (3e-5 + 9e-4 * m))
    out = out * (1 - k[..., None]) + np.array(haze_col) * k[..., None]
    out[sky] = np.array(haze_col) * 1.3
    return out
