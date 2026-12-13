# `core/roof` — Weighted Straight-Skeleton Roof Solver

Engine-neutral `[G data]` procedural roof geometry solver (`10-core-roof.js`) paired with optional `core/engine` and Three.js draw adapters (`32-core-roof-draw.js`) and the Godot 4.7.2 twin `KratorRoof` (`godot/krator/kroof.gd`).

## API

- `KROOF.straightSkeleton(poly, weights, o)` (`[G data]`):
  - `poly`: `[[x, z], ...]` simple 2D building wall-top polygon in XZ (auto-normalized to 2D CCW).
  - `weights`: optional `[w_0, w_1, ...]` per-edge inward speed divisor (`1.0` = base `pitch`; `> 1.0` = steeper; `< 1.0` = shallower).
  - `o`: `{ eaveY, pitch, overhang, fasciaH }`.
  - Solves both **Edge-Collapse** and **Reflex-Split** LAV wavefront events on convex, angled trapezoid, `L`-, `T`-, and `U`-shaped footprints, returning `{ faces, soffitQuads, fasciaQuads, arcs, eavePoly, wallPoly, faceCount, ridgeCount, valleyCount, apexY }`.
- `KROOF.lFootprint(mainW, mainD, wingW, wingD, side)`, `KROOF.tFootprint(...)`, `KROOF.uFootprint(...)`: canonical multi-wing footprint helpers.
- `KROOF_DRAW.drawEngine(sol, o)` / `KROOF_DRAW.drawThree(THREE, sol, mats, o)` (`[draw]`): emits outward-wound roof slopes, `-0.045 m` inset underside soffit linings, hollow perimeter eave soffits/fascia, and 3D ridge/hip/valley caps.

## Test

```bash
node core/roof/test-roof.js
```
