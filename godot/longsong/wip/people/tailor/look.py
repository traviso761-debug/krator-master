"""a quick look at triangles: no Godot, no lane. pictures of meshes with a sun, a sky and the folds' own shade"""
import numpy as np
from numba import njit, prange
from PIL import Image


@njit(cache=True, fastmath=True)
def raster(P, N, C, T, w, h, Z, I, both):
    for t in range(len(T)):
        a, b, c = T[t]
        x0, y0, z0 = P[a]; x1, y1, z1 = P[b]; x2, y2, z2 = P[c]
        ar = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
        if ar == 0 or (ar > 0 and not both):
            continue
        X0 = max(0, int(min(x0, x1, x2))); X1 = min(w - 1, int(max(x0, x1, x2)) + 1); Y0 = max(0, int(min(y0, y1, y2))); Y1 = min(h - 1, int(max(y0, y1, y2)) + 1)
        for y in range(Y0, Y1 + 1):
            for x in range(X0, X1 + 1):
                u = ((x1 - x) * (y2 - y) - (x2 - x) * (y1 - y)) / ar; v = ((x2 - x) * (y0 - y) - (x0 - x) * (y2 - y)) / ar; s = 1 - u - v
                if u < 0 or v < 0 or s < 0:
                    continue
                z = u * z0 + v * z1 + s * z2
                if z < Z[y, x]:
                    Z[y, x] = z
                    for k in range(3):
                        I[y, x, k] = u * N[a, k] + v * N[b, k] + s * N[c, k]; I[y, x, 3 + k] = u * C[a, k] + v * C[b, k] + s * C[c, k]


def normals(P, T):
    n = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]); o = np.zeros_like(P)
    for k in range(3):
        np.add.at(o, T[:, k], n)
    return o / np.maximum(np.linalg.norm(o, axis=1, keepdims=True), 1e-12)


def view(parts, yaw, size=(520, 860), mid=(0, .92, 0), span=2.0, pitch=8, ss=2, bg=(.80, .80, .78)):
    """parts: (P, T, colour or colours[, N]); an orthographic look from yaw (0: from the front), pitch degrees down"""
    w, h = size[0] * ss, size[1] * ss; Z = np.full((h, w), 1e9); I = np.zeros((h, w, 6)); y, p = np.radians(yaw), np.radians(pitch)
    R = np.array([[np.cos(y), 0, -np.sin(y)], [0, 1, 0], [np.sin(y), 0, np.cos(y)]]); Q = np.array([[1, 0, 0], [0, np.cos(p), -np.sin(p)], [0, np.sin(p), np.cos(p)]]); M = Q @ R; k = h / span
    for q in parts:
        P, T, C = q[:3]; N = q[3] if len(q) > 3 else normals(P, T); C = np.broadcast_to(np.asarray(C, 'f8'), P.shape).copy()
        V = (P - np.array(mid)) @ M.T; n = N @ M.T; S = np.stack([w / 2 + V[:, 0] * k, h / 2 - V[:, 1] * k, -V[:, 2] * k], 1); raster(S, n.copy(), C, T.astype('i8'), w, h, Z, I, True)
    on = Z < 1e8; n = I[..., :3]; n = n / np.maximum(np.linalg.norm(n, axis=2, keepdims=True), 1e-9); n = np.where(n[..., 2:3] < 0, -n, n)
    # the shade in the folds: how much nearer the neighbourhood is
    from scipy.ndimage import gaussian_filter, minimum_filter
    z = np.where(on, Z, np.nan); f = np.where(on, Z, 0.); wt = on.astype(float); ao = np.ones_like(Z)
    for s in (6, 16, 34):
        m = gaussian_filter(f, s * ss / 2) / np.maximum(gaussian_filter(wt, s * ss / 2), 1e-3); ao *= np.clip(1 - np.clip((Z - m) / (k * .035) * (12 / (s + 6)), 0, .55), .35, 1)
    sun = np.array([-.50, .55, .67]); sun /= np.linalg.norm(sun); d = np.clip((n * sun).sum(2), 0, 1); sky = .5 + .5 * n[..., 1]
    c = I[..., 3:] * ((.95 * d)[..., None] * np.array([1, .95, .86]) + (.42 * sky * ao)[..., None] * np.array([.85, .93, 1.05]) + .10 * ao[..., None]); c = np.where(on[..., None], c, np.array(bg) ** 2.2)
    c = np.clip(c, 0, 1) ** (1 / 2.2); im = Image.fromarray((c * 255).astype('u1')); return im.resize(size, Image.LANCZOS)


def sheet(ims, f, cols=None):
    cols = cols or len(ims); w, h = ims[0].size; r = -(-len(ims) // cols); o = Image.new('RGB', (w * cols, h * r), (200, 200, 196))
    for i, a in enumerate(ims):
        o.paste(a, (i % cols * w, i // cols * h))
    o.save(f, quality=92); return o.size
