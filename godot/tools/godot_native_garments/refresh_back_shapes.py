#!/usr/bin/env python3
"""Give the back pieces that are already built the body shapes of today's rule, without rebuilding them.

The rigid parts of a back piece (a basket, its lid, the arrows of a quiver) ride the back as one body and never lean or
turn to a side (`_eval_back_ride_deltas` in core/charactermodels/tools/garments/core.py). A piece built before
2026-12-25 still holds the old shapes in its `.gshapes.bin`. Rebuilding it means running its culture's whole builder;
this rewrites its rigid parts' shapes from the finished piece. A rigid part is one that hangs whole from one joint and
that every shape in the old file moves as one stiff body. Straps, capes and cloth keep their shapes byte for byte, and
the `.glb` is only read. The pieces can be hard links shared by several worktrees, so a new file replaces the old one
and is never written into it.

    python godot/tools/godot_native_garments/refresh_back_shapes.py [--check] [--body mpfb_male] [--only isl2_]
                                                                    [--data <godot/data>] [--workers 4]
--check reports and exits 1 when a piece is behind, writing nothing.
"""
from __future__ import annotations

import argparse
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
import json
import os
from pathlib import Path
import struct
import sys
from typing import Any, Dict, List, Optional, Tuple

import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

HERE = Path(__file__).resolve().parent
REPO_ROOT = HERE.parents[2]
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
for d in (HERE, CHAR_TOOLS):
    if str(d) not in sys.path:
        sys.path.insert(0, str(d))

import glbio
from refresh_base_cover import merged_items, read_gsh

STIFF = 3e-4        # metres: a part that keeps its shape this closely under every body shape is rigid
BEHIND = 5e-4       # metres: a rigid part further than this from today's rule is behind it
MOVES = 2e-4        # metres: a body shape that moves nothing further than this is left out (make_mpfb.godot_shapes)


def stiff_fit(P: np.ndarray, Q: np.ndarray) -> Tuple[np.ndarray, float]:
    """(the rotation that best carries P onto each of Q, how far the worst point stays from it)"""
    a = P - P.mean(axis=0)
    b = Q - Q.mean(axis=1, keepdims=True)
    U, _, Vt = np.linalg.svd(np.einsum("mi,tmj->tij", a, b))
    U[:, :, 2] *= np.sign(np.linalg.det(U @ Vt))[:, None]
    R = np.swapaxes(U @ Vt, 1, 2)
    return R, float(np.abs(np.einsum("tij,mj->tmi", R, a) - b).max()) if len(Q) else 0.0


def write_shapes(head: Dict[str, Any], arrays: List[np.ndarray]) -> bytes:
    """make_mpfb.godot_shapes' layout: the header, padded, then the arrays its surface points at"""
    js = json.dumps(head, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    return b"GSH1" + struct.pack("<I", len(js)) + js + b"".join(a.tobytes() for a in arrays)


def rigid_parts(P: np.ndarray, T: np.ndarray, J: np.ndarray, W: np.ndarray, names: List[str], pos: np.ndarray) -> Dict[int, np.ndarray]:
    """the vertices of the rigid parts, by the joint they hang from"""
    n = len(P)
    e = np.concatenate([T[:, [0, 1]], T[:, [1, 2]]])
    _, part = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n)), directed=False)
    top = W.argmax(axis=1)
    joint = J[np.arange(n), top].astype(int)
    whole = W[np.arange(n), top] >= 0.99 * W.sum(axis=1)
    out: Dict[int, List[np.ndarray]] = {}
    for k in range(part.max() + 1):
        ix = np.nonzero(part == k)[0]
        jn = joint[ix[0]]
        if len(ix) < 3 or not whole[ix].all() or (joint[ix] != jn).any() or names[jn].startswith(("c_", "cloth")):
            continue
        if stiff_fit(P[ix], pos[:, ix])[1] <= STIFF:
            out.setdefault(int(jn), []).append(ix)
    return {jn: np.concatenate(v) for jn, v in out.items()}


def refreshed(glb: Path, gcore: Any) -> Tuple[str, float, Optional[bytes]]:
    """(what is the case, how far the worst rigid vertex was from the rule in metres, the new shapes file)"""
    j, b = glbio.read_glb(glb.read_bytes())
    head, blob = read_gsh(glb.with_name(glb.stem + ".gshapes.bin"))
    prims = [p for m in j["meshes"] for p in m["primitives"]]
    surfs = [s for m in head["meshes"].values() for s in m["surfaces"]]
    if len(prims) != 1 or len(surfs) != 1 or not head.get("whole") or "skins" not in j or surfs[0].get("keep") is not None:
        return "other", 0.0, None
    at, sf, mesh = prims[0]["attributes"], surfs[0], next(iter(head["meshes"].values()))
    P = glbio.accessor(j, b, at["POSITION"]).astype(np.float32)
    N = glbio.accessor(j, b, at["NORMAL"]).astype(np.float32)
    if sf["n"] != len(P):
        raise ValueError(f"the shapes are for {sf['n']} vertices, the piece has {len(P)}")
    T = glbio.accessor(j, b, prims[0]["indices"]).reshape(-1, 3).astype(int)
    J, W = glbio.accessor(j, b, at["JOINTS_0"]), glbio.accessor(j, b, at["WEIGHTS_0"]).astype(np.float64)
    names = [j["nodes"][k].get("name", "") for k in j["skins"][0]["joints"]]

    def arrays(key: str) -> np.ndarray:
        return np.stack([np.frombuffer(blob, "<f4", 3 * len(P), o).reshape(-1, 3) for o in sf[key]]) if sf[key] else np.zeros((0, len(P), 3), np.float32)

    old_pos, old_nrm = arrays("pos"), arrays("nrm")
    rides = rigid_parts(P, T, J, W, names, old_pos)
    if not rides:
        return "nothing rigid", 0.0, None
    n_t = gcore.BASE_MORPH_D.shape[0]
    pos, nrm = np.repeat(P[None], n_t, 0), np.repeat(N[None], n_t, 0)
    pos[mesh["shapes"]], nrm[mesh["shapes"]] = old_pos, old_nrm
    was = pos.copy()
    for ix in rides.values():
        pos[:, ix] = P[ix] + gcore._eval_back_ride_deltas(P[ix])
        nrm[:, ix] = np.einsum("tij,mj->tmi", stiff_fit(P[ix].astype(np.float64), pos[:, ix].astype(np.float64))[0], N[ix])
    off = float(np.abs(pos - was).max())
    if off <= BEHIND:
        return "already right", off, None
    keep = np.nonzero(np.abs(pos - P).max(axis=(1, 2)) > MOVES)[0]
    size = 12 * len(P)
    mesh["shapes"] = [int(t) for t in keep]
    sf["pos"] = [size * k for k in range(len(keep))]
    sf["nrm"] = [size * (len(keep) + k) for k in range(len(keep))]
    return "refreshed", off, write_shapes(head, [pos[keep], nrm[keep]])


def refresh(glb: Path, gcore: Any, check: bool = False) -> Tuple[str, float]:
    what, off, data = refreshed(glb, gcore)
    if data is not None and not check:
        dst = glb.with_name(glb.stem + ".gshapes.bin")
        tmp = dst.with_name(dst.name + ".tmp")
        tmp.write_bytes(data)
        os.replace(tmp, dst)
    return what, off


def work(job: Tuple[str, List[str], bool]) -> List[Tuple[str, str, float]]:
    body, glbs, check = job
    from garments import core as gcore

    gcore.set_body(body)
    out = []
    for glb in map(Path, glbs):
        try:
            what, off = refresh(glb, gcore, check)
        except Exception as e:
            what, off = f"failed: {type(e).__name__}: {e}", 0.0
        out.append((glb.stem, what, off))
    return out


def main(argv: Optional[List[str]] = None) -> int:
    ap = argparse.ArgumentParser(description=(__doc__ or "").split("\n")[0])
    ap.add_argument("--check", action="store_true", help="report only; exit 1 when a piece is behind")
    ap.add_argument("--body", action="append", help="one body (repeatable); all of them without it")
    ap.add_argument("--only", default="", help="only the pieces whose id starts with this")
    ap.add_argument("--data", type=Path, default=REPO_ROOT / "godot" / "data", help="the Godot project's data folder")
    ap.add_argument("--workers", type=int, default=4)
    opt = ap.parse_args(argv)
    chars = opt.data / "characters"
    bad = 0
    for body in opt.body or sorted(p.name for p in chars.iterdir() if (p / "kit.json").exists()):
        ids = {it["id"]: chars / it["glb"] for it in merged_items(chars, body) if it.get("slot") == "back" and it["id"].startswith(opt.only)}
        here = [str(p) for _, p in sorted(ids.items()) if p.exists() and p.with_name(p.stem + ".gshapes.bin").exists()]
        base = CHAR_TOOLS.parent / "pieces" / body / "base.glb"
        if here and not base.exists():
            print(f"{body}: nothing done to its {len(here)} back pieces, the body itself is not here ({base})")
            bad += 1
            continue
        jobs = [(body, here[k::opt.workers], opt.check) for k in range(opt.workers) if here[k::opt.workers]]
        rows = []
        if jobs:
            with ProcessPoolExecutor(max_workers=len(jobs)) as pool:
                rows = sorted(r for part in pool.map(work, jobs) for r in part)
        n = Counter(what.split(":")[0] for _, what, _ in rows)
        worst = max((off for _, what, off in rows if what == "refreshed"), default=0.0)
        print(f"{body}: {len(ids)} back pieces; {n['refreshed']} {'behind' if opt.check else 'refreshed'}"
              f"{f' (a rigid part was up to {worst * 100:.1f} cm off)' if worst else ''}, {n['already right']} already right, "
              f"{n['nothing rigid']} with no rigid part, {n['other']} made another way, {len(ids) - len(here)} not on this machine, {n['failed']} failed")
        for name, what, _ in rows:
            if what.startswith("failed"):
                print(f"  {name}: {what}")
        bad += n["failed"] + (n["refreshed"] if opt.check else 0)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
