"""Meshes baked straight into Godot's surface layout (4.7 format v2), so loading is a file read and an upload.

A surface: positions (3 floats) for every vertex, then octahedral normals (2 x 16 bit), then colour, uv and custom0
interleaved, then 16-bit indices. Grids are cut into chunks small enough to cull."""
import numpy as np

V2 = 1 << 35
VERTEX, NORMAL, TANGENT, COLOR, UV, CUSTOM0, INDEX = 1, 2, 4, 8, 16, 64, 4096


def oct16(n):
    n = np.asarray(n, np.float64)
    n = n / np.maximum(np.abs(n).sum(-1, keepdims=True), 1e-12)
    s = np.where(n[:, :2] >= 0, 1.0, -1.0)
    o = np.where(n[:, 2:3] >= 0, n[:, :2], (1 - np.abs(n[:, 1::-1])) * s)
    return np.clip(np.floor((o * 0.5 + 0.5) * 65535), 0, 65535).astype('<u2')


def surface(pos, nrm, idx, col=None, uv=None, c0=None, quant=128, tan=False):
    """one surface's buffers; idx counter-clockwise seen from outside (it is turned here: Godot's front faces are clockwise)"""
    n = len(pos)
    assert n <= 65535
    p = pos if quant is None else np.round(pos * quant) / quant
    p = np.asarray(p, '<f4')
    f = V2 | VERTEX | NORMAL | INDEX
    o = oct16(nrm)
    if tan:
        f |= TANGENT
        raise NotImplementedError
    a = []
    if col is not None:
        f |= COLOR
        a.append(np.asarray(col, np.uint8).reshape(n, 4))
    if uv is not None:
        f |= UV
        a.append(np.asarray(uv, '<f4').reshape(n, 2).view(np.uint8).reshape(n, 8))
    if c0 is not None:
        f |= CUSTOM0
        a.append(np.asarray(c0, np.uint8).reshape(n, 4))
    att = np.concatenate(a, 1) if a else np.zeros((0,), np.uint8)
    lo, hi = p.min(0), p.max(0)
    m = dict(format=int(f), n=n, i=int(idx.size), aabb=[float(q) for q in lo] + [float(q) for q in hi - lo])
    return m, dict(v=np.concatenate([p.tobytes() and np.frombuffer(p.tobytes(), np.uint8), np.frombuffer(o.tobytes(), np.uint8)]),
                   a=att.reshape(-1), i=np.asarray(idx, '<u2')[:, [0, 2, 1]].reshape(-1))


def grid_chunks(ny, nx, cy, cx):
    """(row slice, column slice) of a grid's chunks, sharing their edge rows"""
    rows = list(range(0, ny - 1, cy)) + [ny - 1]
    cols = list(range(0, nx - 1, cx)) + [nx - 1]
    if len(rows) > 2 and rows[-1] - rows[-2] < cy // 4:
        rows.pop(-2)
    if len(cols) > 2 and cols[-1] - cols[-2] < cx // 4:
        cols.pop(-2)
    return [(slice(a, b + 1), slice(c, d + 1)) for a, b in zip(rows[:-1], rows[1:]) for c, d in zip(cols[:-1], cols[1:])]
