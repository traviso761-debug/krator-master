#!/usr/bin/env python3
"""Bring the clothes that are already built up to today's rules, without rebuilding them: the back pieces above all.

Rebuilding a piece means running its culture's whole builder. This puts three things right in the finished files of a
back piece built before 2026-12-25, and the second of them in every other piece of clothing built before 2026-12-26.
In gloves built before then it also shuts the fingertips, which ended in a hole of up to 5 mm (`_shut_tip`, same file):

  1. Where its small parts lie. The assembler used to slide a basket's lid, a quiver's rim or an arrow onto the nearest
     corner of another part, so a basket's wall came out through its lid (`_seat_small_parts` in
     core/charactermodels/tools/garments/core.py leaves them where their builder put them). `back_part_moves.json` says
     for each piece, and for each way its builders make it, which vertices slid and the way back. It was made by
     assembling every back piece under both rules (its "about"). Only those vertices of the `.glb` move; a piece that is
     built another way keeps its small parts where they are, and is named if one of them has slid.
  2. Which way its closed parts face. One in five on the back faced in, and nearly every glove thumb; Godot draws what
     faces in as a dark lining, so they came out black (`_space_held`, same file). Their triangles, normals and tangents
     are turned round, and their normals under each body shape.
  3. Its body shapes, in its `.gshapes.bin`. The rigid parts of a back piece ride the back as one body and never lean or
     turn to a side (`_eval_back_ride_deltas`, same file). A rigid part is one that hangs whole from one joint and that
     every shape in the old file moves as one stiff body. Straps, capes and cloth keep their shapes byte for byte.

The pieces can be hard links shared by several worktrees, so a new file replaces the old one and is never written into
it: run this once in every worktree. A second run changes nothing.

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
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
REPO_ROOT = HERE.parents[2]
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
for d in (HERE, CHAR_TOOLS):
    if str(d) not in sys.path:
        sys.path.insert(0, str(d))

import glbio
from refresh_base_cover import merged_items, read_gsh

MOVES_LIST = HERE / "back_part_moves.json"
CLOTHES = ("back", "torso", "legs", "head", "gloves", "feet")
NEAR = 1e-3         # metres: a small part lies where the list has it when it is this close
STIFF = 3e-4        # metres: a part that keeps its shape this closely under every body shape is rigid
BEHIND = 5e-4       # metres: a rigid part further than this from today's rule is behind it
LEAST = 2e-4        # metres: a body shape that moves nothing further than this is left out (make_mpfb.godot_shapes)


def grids(P: np.ndarray, T: np.ndarray) -> np.ndarray:
    """which part each vertex is of: a part is one grid, and its triangles hold together"""
    e = np.concatenate([T[:, [0, 1]], T[:, [1, 2]]])
    return connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(len(P), len(P))), directed=False)[1]


def slid_parts(P: np.ndarray, builds: List[Dict[str, Any]]) -> Optional[List[Tuple[int, int, np.ndarray]]]:
    """the parts that still lie where the old assembler slid them: (first vertex, end, the way back); None when the piece
    is built like none of `builds`. A part's place is its middle, seen from the middle of the one part the list measures
    from, which nothing moved."""
    for built in builds:
        if len(P) != built["n"]:
            continue
        first, end = built["pack"]
        home = P[first:end].astype(np.float64).mean(axis=0)
        out: List[Tuple[int, int, np.ndarray]] = []
        alike = True
        for a, b, *at in built["parts"]:
            here = P[a:b].astype(np.float64).mean(axis=0) - home
            slid, back = np.array(at[:3]), np.array(at[3:])
            off, done = float(np.linalg.norm(here - slid)), float(np.linalg.norm(here - slid - back))
            alike = alike and min(off, done) <= NEAR
            if off < done:
                out.append((a, b, back))
        if alike:
            return out
    return None


def has_slid(P: np.ndarray, T: np.ndarray, part: np.ndarray) -> bool:
    """does a small part lie where the old assembler slid it: one of its corners exactly 1.5 mm from another part's"""
    used = np.unique(T)
    count = np.bincount(part[used])
    for k in np.nonzero(count)[0]:
        ix, rest = used[part[used] == k], used[part[used] != k]
        if k == count.argmax() or np.ptp(P[ix], axis=0).max() > 0.241:
            continue
        for i, near in zip(ix, cKDTree(P[rest]).query_ball_point(P[ix], 0.00151)):
            if near and np.abs(np.linalg.norm(P[rest[near]].astype(np.float64) - P[i], axis=1) - 0.0015).min() < 1e-5:
                return True
    return False


def inside_out(P: np.ndarray, UV: np.ndarray, T: np.ndarray, part: np.ndarray, gcore: Any) -> List[int]:
    """the closed parts whose triangles face in. A closed part is a grid whose every row ends where it began."""
    out = []
    for k in np.unique(part[T[:, 0]]):
        ix = np.nonzero(part == k)[0]
        ix = ix[np.lexsort((UV[ix, 0], UV[ix, 1]))]
        first = np.nonzero(np.diff(UV[ix, 1], prepend=-1.0))[0]
        last = np.append(first[1:], len(ix)) - 1
        wide = (np.maximum.reduceat(P[ix], first) - np.minimum.reduceat(P[ix], first)).max(axis=1) > 1e-5
        ends = np.abs(P[ix[first]] - P[ix[last]]).max(axis=1)
        if wide.any() and (ends[wide] < 1e-6).all():
            to = np.zeros(len(P), dtype=int)
            to[ix] = np.arange(len(ix))
            if gcore._space_held(P[ix], to[T[part[T[:, 0]] == k]], (P[ix[:last[0] + 1]], P[ix[first[-1]:]])) < 0:
                out.append(int(k))
    return out


def open_tips(P: np.ndarray, UV: np.ndarray, part: np.ndarray, gcore: Any) -> List[Tuple[np.ndarray, float]]:
    """the fingers of a glove that end in a hole: (their vertices, row by row, each row ending where it began; how much
    to draw the last row together)"""
    out = []
    for k in range(part.max() + 1):
        ix = np.nonzero(part == k)[0]
        ix = ix[np.lexsort((UV[ix, 0], UV[ix, 1]))]
        rows = np.unique(UV[ix, 1], return_counts=True)[1]
        if rows.min() != rows.max() or rows[0] < 5:
            continue
        ix = ix.reshape(len(rows), -1)
        if np.abs(P[ix[:, 0]] - P[ix[:, -1]]).max() < 1e-6:
            tip = gcore._shut_tip(P[ix[:, :-1]].astype(np.float64))
            if tip is not None:
                out.append((ix, tip))
    return out


def smooth_normals(P: np.ndarray, T: np.ndarray, weld: np.ndarray) -> np.ndarray:
    """the normals of a part, before they are made one long; `weld` numbers its points, so a seam's halves agree"""
    f = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    n = np.zeros((weld.max() + 1, 3))
    for c in range(3):
        np.add.at(n, weld[T[:, c]], f)
    n = n[weld]
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)


def shut_tips(tips: List[Tuple[np.ndarray, float]], P: np.ndarray, N: np.ndarray, T: np.ndarray, pos: np.ndarray, nrm: np.ndarray) -> np.ndarray:
    """draw these fingertips together, on the piece and under each body shape, and shade them anew as a new build does;
    everything in place. The vertices whose shading changed."""
    near = []
    for ix, tip in tips:
        for A in (P, *pos):
            end = A[ix[-1]].astype(np.float64)
            mid = end[:-1].mean(axis=0)
            if np.abs(end - mid).max() > 2e-4:                      # not shut yet by a run that was cut short
                A[ix[-1]] = mid + tip * (end - mid)
        rows, cols = ix.shape
        to = np.full(len(P), -1)
        to[ix.reshape(-1)] = np.arange(ix.size)
        t = to[T[(to[T] >= 0).all(axis=1)]]
        weld = (np.arange(rows)[:, None] * cols + np.arange(cols) % (cols - 1)).reshape(-1)
        end = ix[-2:].reshape(-1)                                   # only the last two rows touch what moved
        flat = smooth_normals(P[ix.reshape(-1)].astype(np.float64), t, weld)
        N[end] = flat[-2 * cols:]
        for A, S in zip(pos, nrm):
            n = N[end] + smooth_normals(A[ix.reshape(-1)].astype(np.float64), t, weld)[-2 * cols:] - flat[-2 * cols:]
            S[end] = n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
        near.append(end)
    return np.concatenate(near)


def with_data(j: Dict[str, Any], b: bytes, new: Dict[int, np.ndarray]) -> bytes:
    """the .glb again, with new numbers for some of its accessors"""
    b = bytearray(b)
    for i, A in new.items():
        a = j["accessors"][i]
        v = j["bufferViews"][a["bufferView"]]
        data = A.astype(glbio.CT[a["componentType"]]).tobytes()
        if "byteStride" in v or a.get("normalized") or len(data) != a["count"] * glbio.NC[a["type"]] * np.dtype(glbio.CT[a["componentType"]]).itemsize:
            raise ValueError("it does not store its mesh as plain numbers")
        o = v.get("byteOffset", 0) + a.get("byteOffset", 0)
        b[o:o + len(data)] = data
        if "min" in a:
            A = A.reshape(a["count"], -1)
            a["min"], a["max"] = A.min(axis=0).tolist(), A.max(axis=0).tolist()
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    return struct.pack("<4sII", b"glTF", 2, 28 + len(js) + len(b)) + struct.pack("<I4s", len(js), b"JSON") + js + struct.pack("<I4s", len(b), b"BIN\0") + bytes(b)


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


def rigid_parts(P: np.ndarray, part: np.ndarray, J: np.ndarray, W: np.ndarray, names: List[str], pos: np.ndarray) -> Dict[int, np.ndarray]:
    """the vertices of the rigid parts, by the joint they hang from"""
    n = len(P)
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


def refreshed(glb: Path, gcore: Any, builds: Optional[List[Dict[str, Any]]] = None, unseen: bool = False, slot: str = "back") -> Tuple[Dict[str, Any], Optional[bytes], Optional[bytes]]:
    """(what was behind in a piece, its new .glb, its new shapes file); None for a file that is right as it is. `builds`:
    what the list of moves has of it. `unseen`: it could not be built when the list was made, so nothing is known of its
    small parts. `slot`: where it is worn; only a back piece gets all of this"""
    j, b = glbio.read_glb(glb.read_bytes())
    head, blob = read_gsh(glb.with_name(glb.stem + ".gshapes.bin"))
    prims = [p for m in j["meshes"] for p in m["primitives"]]
    surfs = [s for m in head["meshes"].values() for s in m["surfaces"]]
    if len(prims) != 1 or len(surfs) != 1 or not head.get("whole") or "skins" not in j or surfs[0].get("keep") is not None:
        return {"other": True}, None, None
    at, sf, mesh = prims[0]["attributes"], surfs[0], next(iter(head["meshes"].values()))
    P = glbio.accessor(j, b, at["POSITION"]).astype(np.float32)
    N = glbio.accessor(j, b, at["NORMAL"]).astype(np.float32)
    if sf["n"] != len(P):
        raise ValueError(f"the shapes are for {sf['n']} vertices, the piece has {len(P)}")
    T = glbio.accessor(j, b, prims[0]["indices"]).reshape(-1, 3).astype(int)
    J, W = glbio.accessor(j, b, at["JOINTS_0"]), glbio.accessor(j, b, at["WEIGHTS_0"]).astype(np.float64)
    names = [j["nodes"][k].get("name", "") for k in j["skins"][0]["joints"]]
    part = grids(P, T)

    def arrays(key: str) -> np.ndarray:
        return np.stack([np.frombuffer(blob, "<f4", 3 * len(P), o).reshape(-1, 3) for o in sf[key]]) if sf[key] else np.zeros((0, len(P), 3), np.float32)

    old_pos, old_nrm = arrays("pos"), arrays("nrm")
    was: Dict[str, Any] = {}
    new: Dict[int, np.ndarray] = {}
    slid = slid_parts(P, builds) if builds else []
    if slid:
        was["slid"], new[at["POSITION"]] = len(slid), P
        for first, end, back in slid:
            P[first:end] += back.astype(np.float32)
            old_pos[:, first:end] += back.astype(np.float32)
    if (unseen or slid is None) and has_slid(P, T, part):
        was["rebuild"] = True
    UV = glbio.accessor(j, b, at["TEXCOORD_0"])
    turn = inside_out(P, UV, T, part, gcore)
    if turn:
        was["inside out"] = len(turn)
        T = np.where(np.isin(part[T[:, 0]], turn)[:, None], T[:, [0, 2, 1]], T)
        N[np.isin(part, turn)] *= -1
        new[prims[0]["indices"]], new[at["NORMAL"]] = T, N
        if "TANGENT" in at:
            new[at["TANGENT"]] = glbio.accessor(j, b, at["TANGENT"]).copy()
            new[at["TANGENT"]][np.isin(part, turn), 3] *= -1
    # a part's shading under a body shape looks the way it does on the piece itself
    away = np.stack([np.bincount(part, (nr * N).sum(axis=1)) < 0 for nr in old_nrm]) if len(old_nrm) else np.zeros((0, part.max() + 1), bool)
    old_nrm[away[:, part]] *= -1
    tips = open_tips(P, UV, part, gcore) if slot == "gloves" else []
    if tips:
        was["open tips"] = len(tips)
        end = shut_tips(tips, P, N, T, old_pos, old_nrm)
        new[at["POSITION"]], new[at["NORMAL"]] = P, N
        if "TANGENT" in at:
            G = new.setdefault(at["TANGENT"], glbio.accessor(j, b, at["TANGENT"]).copy())
            G[end] = glbio.compute_lengyel_tangents(P, N, UV, T)[end]
    if slot != "back":
        sf["pos"], sf["nrm"] = ([12 * len(P) * (k + m) for k in range(len(old_pos))] for m in (0, len(old_pos)))
        return was, with_data(j, b, new) if new else None, write_shapes(head, [old_pos, old_nrm]) if tips or away.any() else None
    n_t = gcore.BASE_MORPH_D.shape[0]
    pos, nrm = np.repeat(P[None], n_t, 0), np.repeat(N[None], n_t, 0)
    pos[mesh["shapes"]], nrm[mesh["shapes"]] = old_pos, old_nrm
    then = pos.copy()
    for ix in rigid_parts(P, part, J, W, names, old_pos).values():
        pos[:, ix] = P[ix] + gcore._eval_back_ride_deltas(P[ix])
        nrm[:, ix] = np.einsum("tij,mj->tmi", stiff_fit(P[ix].astype(np.float64), pos[:, ix].astype(np.float64))[0], N[ix])
    off = float(np.abs(pos - then).max())
    if off > BEHIND:
        was["off"] = off
    glb_data = with_data(j, b, new) if new else None
    if not ("slid" in was or "off" in was or away.any()):
        return was, glb_data, None
    keep = np.nonzero(np.abs(pos - P).max(axis=(1, 2)) > LEAST)[0]
    size = 12 * len(P)
    mesh["shapes"] = [int(t) for t in keep]
    sf["pos"] = [size * k for k in range(len(keep))]
    sf["nrm"] = [size * (len(keep) + k) for k in range(len(keep))]
    return was, glb_data, write_shapes(head, [pos[keep], nrm[keep]])


def refresh(glb: Path, gcore: Any, builds: Optional[List[Dict[str, Any]]] = None, unseen: bool = False, check: bool = False, slot: str = "back") -> Dict[str, Any]:
    was, *data = refreshed(glb, gcore, builds, unseen, slot)
    files = [(dst, dst.with_name(dst.name + ".tmp"), d) for dst, d in zip((glb, glb.with_name(glb.stem + ".gshapes.bin")), data) if d is not None and not check]
    for _, tmp, d in files:
        tmp.write_bytes(d)
    # A run may be cut short between the two: the next can tell that a pack's .glb has been moved, or a glove's is still open.
    for dst, tmp, _ in files if slot == "back" else files[::-1]:
        os.replace(tmp, dst)
    if any(d is not None for d in data):
        was["behind"] = True
    return was


def work(job: Tuple[str, List[Tuple[str, str]], bool]) -> List[Tuple[str, str, Dict[str, Any]]]:
    body, pieces, check = job
    from garments import core as gcore

    gcore.set_body(body)
    listed = json.loads(MOVES_LIST.read_text(encoding="utf-8"))
    moves, unseen = listed["moves"].get(body, {}), set(listed["unseen"].get(body, []))
    out = []
    for slot, glb in ((slot, Path(p)) for slot, p in pieces):
        try:
            was = refresh(glb, gcore, moves.get(glb.stem), glb.stem in unseen, check, slot)
        except Exception as e:
            was = {"failed": f"{type(e).__name__}: {e}"}
        out.append((slot, glb.stem, was))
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
        ids = {it["id"]: (it["slot"], chars / it["glb"]) for it in merged_items(chars, body) if it.get("slot") in CLOTHES and it["id"].startswith(opt.only)}
        here = [(slot, str(p)) for _, (slot, p) in sorted(ids.items()) if p.exists() and p.with_name(p.stem + ".gshapes.bin").exists()]
        base = CHAR_TOOLS.parent / "pieces" / body / "base.glb"
        if here and not base.exists():
            print(f"{body}: nothing done to its {len(here)} pieces of clothing, the body itself is not here ({base})")
            bad += 1
            continue
        jobs = [(body, here[k::opt.workers], opt.check) for k in range(opt.workers) if here[k::opt.workers]]
        rows = []
        if jobs:
            with ProcessPoolExecutor(max_workers=len(jobs)) as pool:
                rows = sorted((r for part in pool.map(work, jobs) for r in part), key=lambda r: r[1])
        for back, what in ((True, "back pieces"), (False, "other pieces of clothing")):
            mine = [was for slot, _, was in rows if (slot == "back") == back]
            n, known = Counter(k for was in mine for k in was), sum((slot == "back") == back for slot, _ in ids.values())
            worst = max((was.get("off", 0.0) for was in mine), default=0.0)
            why = f"{n['slid']} had small parts out of place, {n['inside out']} had parts inside out, {n['off']} had shapes up to {worst * 100:.1f} cm off" if back else f"{n['inside out']} had parts inside out, {n['open tips']} had holes in their fingertips"
            print(f"{body}: {known} {what}, {known - len(mine)} of them not on this machine; {n['behind']} {'behind' if opt.check else 'refreshed'} ({why}), "
                  f"{len(mine) - n['behind'] - n['other'] - n['failed']} already right, {n['other']} made another way, {n['failed']} failed")
            bad += n["failed"] + (n["behind"] if opt.check else 0)
        for _, name, was in rows:
            if "failed" in was:
                print(f"  {name}: failed: {was['failed']}")
        again = [name for _, name, was in rows if "rebuild" in was]
        if again:
            print(f"  {len(again)} have small parts out of place that {MOVES_LIST.name} does not know; only their own builders can put them right: " + ", ".join(again))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
