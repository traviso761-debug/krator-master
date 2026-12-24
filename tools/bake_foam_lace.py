"""Bake the river foam's lace: godot/shaders/tex/foam_lace.png (512 x 512, tileable, RGB).

The method is Sierra Water's tools/foam_field.py (Rehan, MIT; godot/THIRD_PARTY_NOTICES.md): seeded noise is stirred by a
stack of incompressible vortex fields (one stream function per band, back-traced with a midpoint step), so its contours
stretch into filaments the way froth does on moving water. This is Krator's own code; no reference pixels are sampled.

Channels (each equalised: a flat histogram over 0..255, so a threshold is an area covered):
  r  density  - the broad patches (where froth gathers)
  g  strands  - the lace itself: the stirred field's edges, the threads froth draws between patches
  b  flecks   - fine bubbles and beads

shaders/water_flow.gdshader reads it twice along the current (the two phases it already uses for its noise) when lace_k > 0
(KWaterBake.sierra_material). Requires NumPy, SciPy and Pillow.

Usage: python tools/bake_foam_lace.py [--out godot/shaders/tex/foam_lace.png] [--seed 8347402]
"""
from __future__ import annotations

import argparse
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.ndimage import map_coordinates

N = 512


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=str(Path(__file__).resolve().parents[1] / "godot/shaders/tex/foam_lace.png"))
    ap.add_argument("--seed", type=int, default=8347402)
    a = ap.parse_args()
    rng = np.random.default_rng(a.seed)
    y, x = np.mgrid[0:N, 0:N].astype(np.float64)
    kx, ky = np.meshgrid(np.fft.rfftfreq(N), np.fft.fftfreq(N))
    rad = np.hypot(kx, ky)

    def norm(f: np.ndarray) -> np.ndarray:
        return (f - f.mean()) / max(1e-4, f.std())

    def band(size: float) -> np.ndarray:
        # Gaussian-filtered white noise: features about `size` texels across, periodic in both axes
        c = np.fft.rfft2(rng.normal(size=(N, N)))
        return norm(np.fft.irfft2(c * np.exp(-12.5 * (rad * size) ** 2), s=(N, N)))

    def at(f: np.ndarray, px: np.ndarray, py: np.ndarray) -> np.ndarray:
        return map_coordinates(f, [py, px], order=1, mode="grid-wrap")

    # back-trace every texel through the vortex bands, coarse to fine (size in texels, steps, step length)
    px, py = x.copy(), y.copy()
    for size, steps, dt in [(46, 12, 0.089), (24, 6, 0.111), (11, 5, 0.104), (5, 4, 0.091), (2.4, 2, 0.095)]:
        psi = band(size)
        vx = norm(np.roll(psi, 1, 0) - np.roll(psi, -1, 0)) * dt * size     # u = d psi / dy: divergence-free
        vy = norm(np.roll(psi, -1, 1) - np.roll(psi, 1, 1)) * dt * size     # v = -d psi / dx
        for _ in range(steps):
            mx = px + 0.5 * at(vx, px, py)
            my = py + 0.5 * at(vy, px, py)
            px = px + at(vx, mx, my)
            py = py + at(vy, mx, my)

    def grad_mag(f: np.ndarray) -> np.ndarray:
        return np.hypot(np.roll(f, -1, 0) - np.roll(f, 1, 0), np.roll(f, -1, 1) - np.roll(f, 1, 1))

    r = at(band(39) + 0.48 * band(20) + 0.16 * band(7), px, py)
    s = at(band(24) + 0.38 * band(12) + 0.12 * band(4), px, py)
    t = 0.68 * band(5) + 0.41 * band(2.1) + 0.24 * band(0.52)
    edges = norm(np.log(0.05 + grad_mag(r) + 0.7 * grad_mag(s)))
    density = norm(r + 0.44 * s + 0.38 * edges + 0.25 * t)
    strands = norm(0.67 * edges + 0.28 * s + 0.35 * t - 0.23 * band(11))
    flecks = norm(0.54 * band(5.3) + 0.57 * band(1.8) + 0.42 * band(0.57) + 0.29 * edges)
    # each channel equalised to a flat histogram (its rank over the texels), so a threshold t on it covers 1 - t of the area
    # whatever the stirring did to its spread (after Swash's foam notes, MIT: godot/THIRD_PARTY_NOTICES.md)
    def flat(f: np.ndarray) -> np.ndarray:
        r = np.empty(f.size)
        r[np.argsort(f, axis=None)] = np.arange(f.size)
        return (r / (f.size - 1)).reshape(f.shape)

    img = np.uint8(np.clip(np.rint(255.0 * np.stack((flat(density), flat(strands), flat(flecks)), axis=2)), 0, 255))
    out = Path(a.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(img, "RGB").save(out, optimize=True)
    print(f"foam lace: {out} {N}x{N}; strands mean {img[..., 1].mean():.1f} sd {img[..., 1].std():.1f}")


if __name__ == "__main__":
    main()
