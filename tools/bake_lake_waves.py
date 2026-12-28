#!/usr/bin/env python3
"""Bake the lakes' wind waves (water_still's waves_k, shaders/lib/water_sierra.gdshaderinc) into two looping atlases.

    python tools/bake_lake_waves.py            # writes godot/shaders/tex/lake_waves.png, lake_waves_curv.png, lake_waves.json

The wave field follows Sierra Water's two-band lake spectrum (src/spectrum.js, "Sierra Water" by Rehan, MIT licence,
https://patch.gg/rehan/sierra-water; see godot/ADDON-EVAL-SIERRA-WATER.md and godot/THIRD_PARTY_NOTICES.md): a directional k^-4
tail with a soft low-k cutoff and a short-wave taper, its density exp(-1.28 (kp/k)^2) / k^4, cos^spread spreading round the
heading, capillary dispersion w = sqrt(9.81 k + 7.4e-5 k^3), each band normalised to a target RMS slope. Krator's changes:
- tiles of 32 m and 6.4 m (Sierra's 26.4 m and 5.82 m): both divide the floating origin's 64 m snap and the shaders' 512 m camera
  tile, so a rebase never shifts the pattern;
- the heading is +x for both bands (the shader turns the field to Atmos's wind by blending an x-heading and a z-heading read);
- the frequencies are rounded to whole cycles of an 8 s loop, so 64 frames loop without a seam (the shader blends frames);
- the bimodal short-wave spreading (Grainger et al. 2023) and the reversed-wind seed set are left out: plain cos^spread.

lake_waves.png: an 8 x 8 grid of 128 px frames, RGBA = the long band's slope (dh/dx, dh/dz) and the short band's, each mapped
from [-smax, smax] to [0, 255]. lake_waves_curv.png: the same grid, RGB = the short band's second derivatives (hxx, hzz, hxz)
from [-hmax, hmax] (for the caustics), A = 255. lake_waves.json: the scales, tiles and loop.
"""
import json
import os
import struct
import sys
import zlib

import numpy as np

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
OUT = os.path.join(ROOT, "godot", "shaders", "tex")

N = 128            # texels a frame side
FRAMES = 64        # frames a loop
GRID = 8           # frames a row of the atlas
LOOP_S = 8.0       # seconds a loop
CUTOFF = 0.45      # Sierra's radial cutoff, a fraction of the grid
BANDS = [          # Sierra's waveBands, the tiles changed (see above)
    {"tile": 32.0, "peak": 4.6, "spread": 3.9, "rms": 0.081},
    {"tile": 6.4, "peak": 0.96, "spread": 2.25, "rms": 0.051},
]
TAU = 2.0 * np.pi
SEED = 3847103


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def dispersion(k):
    return np.sqrt(9.81 * k + 0.000074 * k ** 3)


def band_amplitudes(band, rng):
    """One-sided complex amplitudes a(k) on the N x N grid of wavenumbers (rad/m), and the grids kx, kz."""
    f = np.fft.fftfreq(N, d=1.0 / N)                 # integer spatial frequencies, Sierra's spatialFrequency
    ix, iz = np.meshgrid(f, f, indexing="xy")        # [z, x]
    m = np.hypot(ix, iz)
    kx = TAU / band["tile"] * ix
    kz = TAU / band["tile"] * iz
    k = np.hypot(kx, kz)
    kp = TAU / band["peak"]
    with np.errstate(divide="ignore", invalid="ignore"):
        ca = np.where(m > 0, ix / np.maximum(m, 1e-9), 0.0)   # cos of the angle to the heading (+x)
        directional = 0.012 + 0.96 * np.maximum(ca, 0.0) ** band["spread"] + 0.08 * np.maximum(-ca, 0.0) ** (band["spread"] * 0.53)
        taper = 1.0 - smooth(0.24, CUTOFF, m / N)
        density = np.where((m > 0) & (m < N * CUTOFF),
                           directional * taper * taper * np.exp(-1.28 * (kp / np.maximum(k, 1e-9)) ** 2) / np.maximum(k, 1e-9) ** 4, 0.0)
    u = rng.random((N, N))
    ph = rng.random((N, N))
    amp = np.sqrt(-2.0 * np.log(np.maximum(1e-7, u)) * density)
    a = amp * np.exp(1j * TAU * ph)
    return a, kx, kz, k


def bake():
    rng = np.random.default_rng(SEED)
    w_step = TAU / LOOP_S
    slopes = []   # per band: array [FRAMES, N, N, 2]
    curv = None   # short band: [FRAMES, N, N, 3]
    meta = {"frames": FRAMES, "grid": GRID, "n": N, "loop_s": LOOP_S, "bands": []}
    for bi, band in enumerate(BANDS):
        a, kx, kz, k = band_amplitudes(band, rng)
        w = np.round(dispersion(k) / w_step) * w_step   # whole cycles of the loop
        sx = np.zeros((FRAMES, N, N))
        sz = np.zeros((FRAMES, N, N))
        hxx = np.zeros((FRAMES, N, N))
        hzz = np.zeros((FRAMES, N, N))
        hxz = np.zeros((FRAMES, N, N))
        for fi in range(FRAMES):
            t = LOOP_S * fi / FRAMES
            h = a * np.exp(-1j * w * t)
            # the height is Re(sum h e^{i k.x}): its derivatives are the real parts of the inverse transforms of ik h, -kk h
            sx[fi] = np.real(np.fft.ifft2(1j * kx * h)) * N * N
            sz[fi] = np.real(np.fft.ifft2(1j * kz * h)) * N * N
            if bi == 1:
                hxx[fi] = np.real(np.fft.ifft2(-kx * kx * h)) * N * N
                hzz[fi] = np.real(np.fft.ifft2(-kz * kz * h)) * N * N
                hxz[fi] = np.real(np.fft.ifft2(-kx * kz * h)) * N * N
        rms = float(np.sqrt(np.mean(sx ** 2 + sz ** 2)))
        g = band["rms"] / rms
        sx *= g
        sz *= g
        smax = 4.0 * band["rms"]
        slopes.append(np.stack([sx, sz], axis=-1))
        bm = {"tile": band["tile"], "peak": band["peak"], "rms": band["rms"], "smax": smax,
              "clipped": float(np.mean(np.abs(np.stack([sx, sz])) > smax))}
        if bi == 1:
            hxx *= g
            hzz *= g
            hxz *= g
            hr = float(np.sqrt(np.mean(hxx ** 2 + hzz ** 2 + 2.0 * hxz ** 2)))
            hmax = 4.0 * hr
            curv = np.stack([hxx, hzz, hxz], axis=-1)
            bm["hmax"] = hmax
            bm["hrms"] = hr
            bm["hclipped"] = float(np.mean(np.abs(curv) > hmax))
        meta["bands"].append(bm)
    return slopes, curv, meta


def to_u8(v, vmax):
    return np.clip(np.round((v / vmax * 0.5 + 0.5) * 255.0), 0, 255).astype(np.uint8)


def atlas(frames_rgba):
    """[FRAMES, N, N, 4] uint8 -> [GRID*N, GRID*N, 4], frame f at column f % GRID, row f // GRID."""
    rows = FRAMES // GRID
    out = np.zeros((rows * N, GRID * N, 4), dtype=np.uint8)
    for f in range(FRAMES):
        r, c = divmod(f, GRID)
        out[r * N:(r + 1) * N, c * N:(c + 1) * N] = frames_rgba[f]
    return out


def write_png(path, rgba):
    h, w, _ = rgba.shape
    raw = b"".join(b"\x00" + rgba[y].tobytes() for y in range(h))
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    with open(path, "wb") as fh:
        fh.write(png)


def main():
    slopes, curv, meta = bake()
    L, S = slopes
    sm_l = meta["bands"][0]["smax"]
    sm_s = meta["bands"][1]["smax"]
    rgba = np.stack([to_u8(L[..., 0], sm_l), to_u8(L[..., 1], sm_l), to_u8(S[..., 0], sm_s), to_u8(S[..., 1], sm_s)], axis=-1)
    hm = meta["bands"][1]["hmax"]
    crgba = np.stack([to_u8(curv[..., 0], hm), to_u8(curv[..., 1], hm), to_u8(curv[..., 2], hm),
                      np.full(curv.shape[:3], 255, dtype=np.uint8)], axis=-1)
    os.makedirs(OUT, exist_ok=True)
    write_png(os.path.join(OUT, "lake_waves.png"), atlas(rgba))
    write_png(os.path.join(OUT, "lake_waves_curv.png"), atlas(crgba))
    meta["source"] = "Sierra Water by Rehan (MIT), src/spectrum.js; baked by tools/bake_lake_waves.py"
    with open(os.path.join(OUT, "lake_waves.json"), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(meta, fh, indent=1)
        fh.write("\n")
    print(json.dumps(meta, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
