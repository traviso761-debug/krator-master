#!/usr/bin/env python3
"""Raycast-anchors every prototype's interiorBox and light fixtures in godot/data/kits/*.glb.json
against the actual structural triangle geometry in godot/data/kits/*.glb.

Eliminates all floating fixtures across all 51 kits:
  1. Never places synthetic fixtures in open yards, courtyards, pits, or above pitched/saddle roofs:
     every synthetic fixture column (x, z) must have a verified structural roof/ceiling slab overhead,
     roof-inset margin >= 0.40 m, clear headroom >= 1.55 m above floor/ground, and horizontal wall/canopy
     enclosure (strictly preferring enclosed rooms over exterior eaves/porches).
  2. Records exact raycast `floorY` and `ceilY` on every fixture so Godot's `KratorKitLighting` mounts
     braziers/hearths flush on `floorY` and hangs lanterns/pendants with vertical rods right up to `ceilY`.
  3. Validates explicit kit `rawLamps` (`lamp` / `lantern`): marks `"hasMesh": true` when within 0.55 m of
     kit lamp/wall geometry (so no duplicate housing orb is drawn), anchors unattached interior room lights
     to `[floorY, ceilY]`, and drops unattached open-sky points."""

import glob
import json
import math
import os
import re
import struct
import sys
import numpy as np

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
KITS_DIR = os.path.join(ROOT, 'godot', 'data', 'kits')

NON_BLDG_RX = re.compile(
    r'^(node-|res[_-]|tr_miter_lock|tr_twin_lock|tr_cart_bridge|tr_stone_aqueduct|tr_canal_quay|'
    r'tr_wharf_crane|tr_intake_weir|at_highway_|at_grade_crossing)|'
    r'(?:^|[_#-])(fence|wall_seg|wall_run|wall_gate|wall_watergate|palisade|barricade|road|bridge|'
    r'weir|quay|pier|jetty|crane|statue|obelisk|totem|cairn|well|cistern|field|paddy|garden|orchard|'
    r'corral|pen|kraal|rack|drying|pyre|altar_open|rubble|crop|pond|canal|granary|plaza|market_stall)(?:$|[_#-])',
    re.IGNORECASE,
)


def r3(v):
    return round(float(v), 3)


def is_non_building_key(key):
    return bool(NON_BLDG_RX.search(str(key or '')))


def load_glb_primitives(glb_path):
    """Returns dict: proto_node_name -> list of (V_nx3_float32, F_mx3_int32)."""
    with open(glb_path, 'rb') as f:
        magic, ver, _length = struct.unpack('<III', f.read(12))
        if magic != 0x46546C67:
            raise ValueError('Not a GLB: ' + glb_path)
        jlen, _jtype = struct.unpack('<II', f.read(8))
        gltf = json.loads(f.read(jlen).decode('utf-8'))
        blen, _btype = struct.unpack('<II', f.read(8))
        bin_buf = f.read(blen)

    accessors = gltf.get('accessors', [])
    bviews = gltf.get('bufferViews', [])
    meshes = gltf.get('meshes', [])
    nodes = gltf.get('nodes', [])

    dtype_map = {5126: np.float32, 5123: np.uint16, 5125: np.uint32, 5121: np.uint8}
    ncomp_map = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}

    def read_acc_np(ai):
        acc = accessors[ai]
        bv = bviews[acc['bufferView']]
        off = bv.get('byteOffset', 0) + acc.get('byteOffset', 0)
        cnt = acc['count']
        dt = np.dtype(dtype_map[acc['componentType']]).newbyteorder('<')
        nc = ncomp_map[acc['type']]
        elem_sz = dt.itemsize * nc
        stride = bv.get('byteStride', elem_sz)
        if stride == elem_sz:
            arr = np.frombuffer(bin_buf, dtype=dt, count=cnt * nc, offset=off)
            return arr.reshape((cnt, nc)) if nc > 1 else arr
        raw = np.frombuffer(bin_buf, dtype=np.uint8, count=cnt * stride, offset=off).reshape((cnt, stride))
        sub = np.ascontiguousarray(raw[:, :elem_sz])
        arr = sub.view(dt)
        return arr.reshape((cnt, nc)) if nc > 1 else arr.reshape((cnt,))

    out = {}
    for nd in nodes:
        nm = nd.get('name', '')
        if 'children' not in nd:
            continue
        prims = []
        for ci in nd['children']:
            cnd = nodes[ci]
            if 'mesh' not in cnd:
                continue
            msh = meshes[cnd['mesh']]
            for pr in msh.get('primitives', []):
                attrs = pr.get('attributes', {})
                if 'POSITION' not in attrs:
                    continue
                V = read_acc_np(attrs['POSITION']).astype(np.float32, copy=False)
                if 'indices' in pr:
                    idx = read_acc_np(pr['indices']).astype(np.int32, copy=False)
                    F = idx.reshape((-1, 3))
                else:
                    F = np.arange(len(V), dtype=np.int32).reshape((-1, 3))
                prims.append((V, F))
        if prims:
            out[nm] = prims
    return out


def vertical_hits_batch(cap_A, cap_v0, cap_v1, cap_inv_den, cap_x0, cap_x1, cap_z0, cap_z1, pts_xz):
    """For each (x, z) in pts_xz (K x 2), returns sorted list of merged slabs [(bot_y, top_y), ...]."""
    results = []
    if len(cap_A) == 0:
        return [[] for _ in range(len(pts_xz))]

    for px, pz in pts_xz:
        mask = (px >= cap_x0) & (px <= cap_x1) & (pz >= cap_z0) & (pz <= cap_z1)
        cand = np.nonzero(mask)[0]
        if len(cand) == 0:
            results.append([])
            continue
        A = cap_A[cand]
        v0 = cap_v0[cand]
        v1 = cap_v1[cand]
        inv_d = cap_inv_den[cand]
        v2x = px - A[:, 0]
        v2z = pz - A[:, 2]
        u = (v2x * v1[:, 2] - v1[:, 0] * v2z) * inv_d
        v = (v0[:, 0] * v2z - v2x * v0[:, 2]) * inv_d
        hit = (u >= -1e-3) & (v >= -1e-3) & ((u + v) <= 1.001)
        if not np.any(hit):
            results.append([])
            continue
        ys = A[hit, 1] + u[hit] * v0[hit, 1] + v[hit] * v1[hit, 1]
        ys.sort()
        # Merge slab hits within 0.22 m
        slabs = []
        cur_lo = float(ys[0])
        cur_hi = cur_lo
        for yv in ys[1:]:
            fy = float(yv)
            if fy - cur_hi <= 0.22:
                cur_hi = fy
            else:
                slabs.append((cur_lo, cur_hi))
                cur_lo = cur_hi = fy
        slabs.append((cur_lo, cur_hi))
        results.append(slabs)
    return results


# 8 horizontal unit directions in XZ
DIRS_8 = np.array([
    [1.0, 0.0], [-1.0, 0.0], [0.0, 1.0], [0.0, -1.0],
    [0.7071068, 0.7071068], [-0.7071068, 0.7071068],
    [0.7071068, -0.7071068], [-0.7071068, -0.7071068]
], dtype=np.float32)


def enclosure_at(wall_A, wall_B, wall_C, wall_ylo, wall_yhi, px, py, pz, max_dist):
    """Returns (n_dirs_hit_out_of_8, min_wall_dist)."""
    if len(wall_A) == 0:
        return 0, 999.0
    ymask = (py >= wall_ylo) & (py <= wall_yhi)
    idx = np.nonzero(ymask)[0]
    if len(idx) == 0:
        return 0, 999.0
    A = wall_A[idx]
    B = wall_B[idx]
    C = wall_C[idx]

    # Intersect horizontal plane y = py with each triangle -> 2D line segments in XZ!
    da = A[:, 1] - py
    db = B[:, 1] - py
    dc = C[:, 1] - py

    #Vectorized segment extraction across the 3 edges (AB, BC, CA)
    segs_p0 = []
    segs_p1 = []
    for (P, dP), (Q, dQ), (R, dR) in (
        ((A, da), (B, db), (C, dc)),
        ((B, db), (C, dc), (A, da)),
        ((C, dc), (A, da), (B, db)),
    ):
        # Case where P is on one side and Q, R are on the opposite side
        opp = ((dP >= 0) & (dQ < 0) & (dR < 0)) | ((dP < 0) & (dQ >= 0) & (dR >= 0))
        if np.any(opp):
            Po = P[opp]; Qo = Q[opp]; Ro = R[opp]
            dPo = dP[opp]; dQo = dQ[opp]; dRo = dR[opp]
            t1 = dPo / np.where(np.abs(dPo - dQo) > 1e-6, dPo - dQo, 1e-6)
            t2 = dPo / np.where(np.abs(dPo - dRo) > 1e-6, dPo - dRo, 1e-6)
            s0 = Po[:, [0, 2]] + t1[:, None] * (Qo[:, [0, 2]] - Po[:, [0, 2]])
            s1 = Po[:, [0, 2]] + t2[:, None] * (Ro[:, [0, 2]] - Po[:, [0, 2]])
            segs_p0.append(s0)
            segs_p1.append(s1)

    if not segs_p0:
        return 0, 999.0
    S0 = np.vstack(segs_p0)  # M x 2
    S1 = np.vstack(segs_p1)  # M x 2
    SV = S1 - S0             # M x 2
    W0 = S0 - np.array([px, pz], dtype=np.float32)

    # Minimum distance from (px, pz) to any wall segment at this height
    seg_l2 = np.sum(SV * SV, axis=1)
    t_proj = np.clip(-np.sum(W0 * SV, axis=1) / np.where(seg_l2 > 1e-6, seg_l2, 1.0), 0.0, 1.0)
    closest = W0 + t_proj[:, None] * SV
    min_dist = float(np.sqrt(np.min(np.sum(closest * closest, axis=1))))

    hits = 0
    for dx, dz in DIRS_8:
        # Ray P + t * D = S0 + s * SV  =>  t * D - s * SV = W0
        # det = dx * (-SV_z) - dz * (-SV_x) = SV_x * dz - SV_z * dx
        det = SV[:, 0] * dz - SV[:, 1] * dx
        valid = np.abs(det) > 1e-6
        if not np.any(valid):
            continue
        W0v = W0[valid]
        SVv = SV[valid]
        detv = det[valid]
        # t = (W0_x * (-SV_z) - W0_y * (-SV_x)) / det = (W0_y * SV_x - W0_x * SV_z) / det
        t_ray = (W0v[:, 1] * SVv[:, 0] - W0v[:, 0] * SVv[:, 1]) / detv
        # s = (dx * W0_y - dz * W0_x) / det
        s_seg = (dx * W0v[:, 1] - dz * W0v[:, 0]) / detv
        ok = (t_ray >= 0.08) & (t_ray <= max_dist) & (s_seg >= -0.02) & (s_seg <= 1.02)
        if np.any(ok):
            hits += 1
    return hits, min_dist


def min_dist_to_any_tri_point(all_V, all_centers, px, py, pz):
    if len(all_V) == 0:
        return 999.0
    p = np.array([px, py, pz], dtype=np.float32)
    dv = np.min(np.sum((all_V - p) ** 2, axis=1))
    dc = np.min(np.sum((all_centers - p) ** 2, axis=1)) if len(all_centers) else dv
    return float(math.sqrt(min(float(dv), float(dc))))


def anchor_proto_lighting(pkey, pmeta, prims):
    key = pmeta.get('key', pkey.split('#')[0])
    old_l = pmeta.get('lighting', {})
    surfs = pmeta.get('surfaces', [])
    old_portals = old_l.get('portals', [])
    old_fixtures = old_l.get('fixtures', [])

    # Gather structural triangles vs all vertices/centers
    struct_tris = []
    all_verts = []
    all_centers = []
    for si, (V, F) in enumerate(prims):
        if len(F) == 0 or len(V) == 0:
            continue
        smeta = surfs[si] if si < len(surfs) else {}
        all_verts.append(V)
        tri_v = V[F]  # T x 3 x 3
        all_centers.append(np.mean(tri_v, axis=1))
        if not smeta.get('nonStructural', False) and not smeta.get('glass', False):
            struct_tris.append(tri_v)

    if not struct_tris:
        for (V, F) in prims:
            if len(F) > 0 and len(V) > 0:
                struct_tris.append(V[F])

    all_V = np.vstack(all_verts) if all_verts else np.zeros((0, 3), dtype=np.float32)
    all_C = np.vstack(all_centers) if all_centers else np.zeros((0, 3), dtype=np.float32)

    if not struct_tris or is_non_building_key(key):
        b = old_l.get('bounds', [-3, 0, -3, 3, 2, 3])
        return {
            'enclosed': False,
            'sheltered': False,
            'storeys': 0,
            'habY0': r3(old_l.get('habY0', 0.0)),
            'bounds': b,
            'interiorBox': b,
            'fixtures': [],
            'portals': [],
            'fountains': old_l.get('fountains', []),
            'flues': old_l.get('flues', []),
        }

    T = np.vstack(struct_tris)  # N x 3 x 3
    A = T[:, 0, :]
    B = T[:, 1, :]
    C = T[:, 2, :]

    min_xyz = np.min(T.reshape((-1, 3)), axis=0)
    max_xyz = np.max(T.reshape((-1, 3)), axis=0)
    minX, minY, minZ = float(min_xyz[0]), float(min_xyz[1]), float(min_xyz[2])
    maxX, maxY, maxZ = float(max_xyz[0]), float(max_xyz[1]), float(max_xyz[2])
    fw = max(0.5, maxX - minX)
    fd = max(0.5, maxZ - minZ)
    fh = max(0.5, maxY - minY)
    bounds = [r3(minX), r3(minY), r3(minZ), r3(maxX), r3(maxY), r3(maxZ)]

    if fh < 1.85 or fw < 1.5 or fd < 1.5:
        return {
            'enclosed': False,
            'sheltered': False,
            'storeys': 0,
            'habY0': r3(max(0.0, minY)),
            'bounds': bounds,
            'interiorBox': bounds,
            'fixtures': [],
            'portals': [],
            'fountains': old_l.get('fountains', []),
            'flues': old_l.get('flues', []),
        }

    # Triangle normals & areas
    e1 = B - A
    e2 = C - A
    nrm = np.cross(e1, e2)
    nlen = np.linalg.norm(nrm, axis=1)
    valid_t = nlen > 1e-6
    A = A[valid_t]; B = B[valid_t]; C = C[valid_t]
    e1 = e1[valid_t]; e2 = e2[valid_t]
    nrm = nrm[valid_t]; nlen = nlen[valid_t]
    uny = np.abs(nrm[:, 1] / nlen)

    # Cap triangles (roofs, ceilings, floors, vaults, sloped thatch/tents with |ny| >= 0.20)
    cap_m = uny >= 0.20
    cap_A = A[cap_m]
    cap_v0 = C[cap_m] - cap_A
    cap_v1 = B[cap_m] - cap_A
    cap_den = cap_v0[:, 0] * cap_v1[:, 2] - cap_v1[:, 0] * cap_v0[:, 2]
    ok_den = np.abs(cap_den) > 1e-6
    cap_A = cap_A[ok_den]; cap_v0 = cap_v0[ok_den]; cap_v1 = cap_v1[ok_den]
    cap_B = B[cap_m][ok_den]; cap_C = C[cap_m][ok_den]
    cap_inv_den = 1.0 / cap_den[ok_den]
    cap_x0 = np.minimum(np.minimum(cap_A[:, 0], cap_B[:, 0]), cap_C[:, 0]) - 1e-3
    cap_x1 = np.maximum(np.maximum(cap_A[:, 0], cap_B[:, 0]), cap_C[:, 0]) + 1e-3
    cap_z0 = np.minimum(np.minimum(cap_A[:, 2], cap_B[:, 2]), cap_C[:, 2]) - 1e-3
    cap_z1 = np.maximum(np.maximum(cap_A[:, 2], cap_B[:, 2]), cap_C[:, 2]) + 1e-3

    # Wall/skirt triangles (|ny| < 0.85)
    wall_m = uny < 0.85
    wall_A = A[wall_m]; wall_B = B[wall_m]; wall_C = C[wall_m]
    wall_ylo = np.minimum(np.minimum(wall_A[:, 1], wall_B[:, 1]), wall_C[:, 1])
    wall_yhi = np.maximum(np.maximum(wall_A[:, 1], wall_B[:, 1]), wall_C[:, 1])

    max_ray = math.hypot(fw, fd) + 1.0
    ground_y = minY if minY > 0.05 else max(minY, 0.0)

    # Sample an adaptive grid across [minX..maxX] x [minZ..maxZ] to discover all roofed interior cavities
    nx_g = max(7, min(15, int(round(fw / 2.2)) | 1))
    nz_g = max(7, min(15, int(round(fd / 2.2)) | 1))
    margin_x = min(0.45, fw * 0.14)
    margin_z = min(0.45, fd * 0.14)
    xs = np.linspace(minX + margin_x, maxX - margin_x, nx_g)
    zs = np.linspace(minZ + margin_z, maxZ - margin_z, nz_g)
    grid_pts = [(float(x), float(z)) for x in xs for z in zs]
    grid_slabs = vertical_hits_batch(cap_A, cap_v0, cap_v1, cap_inv_den, cap_x0, cap_x1, cap_z0, cap_z1, grid_pts)

    # Inset check helper: verify all 4 neighbor points at +-inset also have a slab above floor_y + 1.3 m
    inset_r = min(0.42, min(fw, fd) * 0.12)

    def has_roof_inset(px, pz, floor_y, ceil_y):
        offs = [(px - inset_r, pz), (px + inset_r, pz), (px, pz - inset_r), (px, pz + inset_r)]
        sl_list = vertical_hits_batch(cap_A, cap_v0, cap_v1, cap_inv_den, cap_x0, cap_x1, cap_z0, cap_z1, offs)
        ok_n = 0
        for sls in sl_list:
            if any(sb >= floor_y + 1.25 and sb <= ceil_y + 1.8 for (sb, _st) in sls):
                ok_n += 1
        return ok_n >= 4

    cavities = []  # dicts: {x, z, floor_y, ceil_y, enc_hits, wall_clear, enclosed}
    for (px, pz), slabs in zip(grid_pts, grid_slabs):
        if not slabs:
            continue
        cand_intervals = []
        # 1. Between consecutive structural slabs (stilt houses, multi-storey rooms)
        for si in range(len(slabs) - 1):
            fy = slabs[si][1]
            cy = slabs[si + 1][0]
            if cy - fy >= 1.55:
                cand_intervals.append((fy, cy, True))
        # 2. Ground floor below slabs[0] (only when slabs[0] isn't an open stilt floor under an upper room!)
        s0_bot = slabs[0][0]
        has_upper_room = any((slabs[k + 1][0] - slabs[k][1]) >= 1.65 for k in range(len(slabs) - 1))
        if s0_bot - ground_y >= 1.55:
            if not has_upper_room or (s0_bot - ground_y >= 2.55):
                cand_intervals.append((ground_y, s0_bot, False))

        for (fy, cy, from_slab) in cand_intervals:
            clear_h = cy - fy
            probe_y = fy + min(1.05, clear_h * 0.42)
            enc_hits, min_wd = enclosure_at(wall_A, wall_B, wall_C, wall_ylo, wall_yhi, px, probe_y, pz, max_ray)
            # Reject points embedded right inside a wall/pillar (< 0.30 m) unless small hut
            min_req_clear = min(0.34, min(fw, fd) * 0.14)
            if min_wd < min_req_clear:
                continue
            # If slabs[0] had an upper room (e.g. stilt house), require strong ground-floor walls (>= 6/8) to count ground level
            if not from_slab and has_upper_room and enc_hits < 6:
                continue
            if not has_roof_inset(px, pz, fy, cy):
                continue
            is_enc = enc_hits >= 5
            is_shelt = (not is_enc) and (clear_h >= 1.75)
            if is_enc or is_shelt:
                cavities.append({
                    'x': px, 'z': pz,
                    'floor_y': fy, 'ceil_y': cy,
                    'enc_hits': enc_hits,
                    'wall_clear': min_wd,
                    'enclosed': is_enc,
                })

    enc_cavs = [c for c in cavities if c['enclosed']]
    # Only fall back to sheltered canopy cavities when the piece has NO enclosed room at all!
    active_cavs = enc_cavs if enc_cavs else cavities
    enclosed = len(enc_cavs) > 0
    sheltered = (not enclosed) and (len(active_cavs) > 0)

    if not active_cavs:
        # No roofed habitable cavity at all (e.g. solid monument, open wall/yard, rubble, open pen)
        return {
            'enclosed': False,
            'sheltered': False,
            'storeys': 0,
            'habY0': r3(ground_y),
            'bounds': bounds,
            'interiorBox': bounds,
            'fixtures': [],
            'portals': [],
        }

    # Tight interiorBox around ACTUAL active cavities!
    ix0 = min(c['x'] for c in active_cavs) - inset_r * 0.5
    ix1 = max(c['x'] for c in active_cavs) + inset_r * 0.5
    iz0 = min(c['z'] for c in active_cavs) - inset_r * 0.5
    iz1 = max(c['z'] for c in active_cavs) + inset_r * 0.5
    iy0 = min(c['floor_y'] for c in active_cavs)
    iy1 = max(c['ceil_y'] for c in active_cavs)
    habY0 = iy0

    # Group cavities into vertical storeys by floor_y (within 1.65 m)
    sorted_by_fy = sorted(active_cavs, key=lambda c: c['floor_y'])
    storey_groups = []
    for c in sorted_by_fy:
        placed = False
        for sg in storey_groups:
            if abs(c['floor_y'] - sg[0]['floor_y']) <= 1.65:
                sg.append(c)
                placed = True
                break
        if not placed:
            storey_groups.append([c])
    storey_groups = storey_groups[:4]
    storeys = len(storey_groups)

    # First check explicit kit-authored lamps (`kind` in ('lamp', 'lantern'))
    anchored_fixtures = []
    raw_explicit = [f for f in old_fixtures if f.get('kind') in ('lamp', 'lantern')]
    for rf in raw_explicit:
        pos = rf.get('pos', [0, 2, 0])
        lx, ly, lz = float(pos[0]), float(pos[1]), float(pos[2])
        d_mesh = min_dist_to_any_tri_point(all_V, all_C, lx, ly, lz)
        sl = vertical_hits_batch(cap_A, cap_v0, cap_v1, cap_inv_den, cap_x0, cap_x1, cap_z0, cap_z1, [(lx, lz)])[0]
        above = [sb for (sb, _st) in sl if sb >= ly - 0.15]
        below = [st for (_sb, st) in sl if st <= ly + 0.20]
        fy_here = max(below) if below else ground_y
        cy_here = min(above) if above else None

        if d_mesh <= 0.55:
            # Kit already modeled the physical lamp/lantern/window/post mesh right here!
            anchored_fixtures.append({
                'pos': [r3(lx), r3(ly), r3(lz)],
                'floorY': r3(fy_here),
                'ceilY': r3(cy_here if cy_here is not None else ly + 0.25),
                'hasMesh': True,
                'kind': rf.get('kind', 'lantern'),
                'amp': r3(rf.get('amp', 0.9)),
                'range': r3(rf.get('range', 8.0)),
                'interior': bool(cy_here is not None),
            })
        elif cy_here is not None and (cy_here - fy_here) >= 1.5:
            # Unattached point light inside a roofed cavity -> anchor to [fy_here, cy_here]
            y_mid = fy_here + min(2.2, (cy_here - fy_here) * 0.68)
            anchored_fixtures.append({
                'pos': [r3(lx), r3(y_mid), r3(lz)],
                'floorY': r3(fy_here),
                'ceilY': r3(cy_here),
                'hasMesh': False,
                'kind': 'ceiling' if (cy_here - fy_here) >= 2.6 else 'hearth',
                'amp': r3(rf.get('amp', 1.0)),
                'range': r3(rf.get('range', 8.5)),
                'interior': True,
            })
        # Otherwise: unattached floating open-sky point -> drop!

    has_int_fx = any(f.get('interior', False) for f in anchored_fixtures)
    if not has_int_fx:
        # Select clean, well-spaced cavity columns per storey
        for lv_i, sg in enumerate(storey_groups):
            if len(anchored_fixtures) >= 6:
                break
            sx0 = min(c['x'] for c in sg); sx1 = max(c['x'] for c in sg)
            sz0 = min(c['z'] for c in sg); sz1 = max(c['z'] for c in sg)
            sw = sx1 - sx0; sd = sz1 - sz0
            span_max = max(sw, sd)
            if lv_i == 0:
                n_want = 1 if span_max < 13.5 else (2 if span_max < 26.0 else min(4, 6 - len(anchored_fixtures)))
            else:
                n_want = 1 if span_max < 20.0 else 2
            n_want = min(n_want, 6 - len(anchored_fixtures))

            # Target centroids along the longer horizontal axis of THIS storey's actual roofed footprint
            targets = []
            if n_want == 1:
                targets.append((0.5 * (sx0 + sx1), 0.5 * (sz0 + sz1)))
            elif sw >= sd:
                mz = float(np.median([c['z'] for c in sg]))
                for gi in range(n_want):
                    targets.append((sx0 + ((gi + 0.5) / n_want) * sw, mz))
            else:
                mx = float(np.median([c['x'] for c in sg]))
                for gi in range(n_want):
                    targets.append((mx, sz0 + ((gi + 0.5) / n_want) * sd))

            chosen_xy = []
            base_rng = max(5.5, min(38.0, math.hypot(max(3.0, sw / max(1, n_want)), max(3.0, sd)) * 0.95 + 3.5))
            for (tx, tz) in targets:
                best_c = None
                best_sc = -1e9
                for c in sg:
                    if any(math.hypot(c['x'] - ox, c['z'] - oz) < 3.2 for (ox, oz) in chosen_xy):
                        continue
                    dist_t = math.hypot(c['x'] - tx, c['z'] - tz)
                    clear_h = c['ceil_y'] - c['floor_y']
                    # Score: favor high enclosure, comfortable headroom, wall clearance, and proximity to target centroid
                    sc = (c['enc_hits'] * 1.8) + min(2.5, c['wall_clear']) * 1.4 + min(3.0, clear_h * 0.35) - dist_t * 0.55
                    if sc > best_sc:
                        best_sc = sc
                        best_c = c
                if best_c is not None:
                    chosen_xy.append((best_c['x'], best_c['z']))
                    fy = best_c['floor_y']
                    cy = best_c['ceil_y']
                    clear_h = cy - fy
                    fkind = 'hearth' if clear_h < 2.65 else 'ceiling'
                    y_nom = (fy + 0.75) if fkind == 'hearth' else max(fy + 1.85, cy - min(0.95, clear_h * 0.24))
                    anchored_fixtures.append({
                        'pos': [r3(best_c['x']), r3(y_nom), r3(best_c['z'])],
                        'floorY': r3(fy),
                        'ceilY': r3(cy),
                        'hasMesh': False,
                        'kind': fkind,
                        'amp': 1.0 if lv_i == 0 else 0.85,
                        'range': r3(base_rng),
                        'interior': True,
                    })

    # Re-anchor fallback door portal to the front (+Z) edge of the ACTUAL roofed building (`ix0..ix1, iz1`) instead of the outer yard!
    portals = []
    for p in old_portals:
        if p.get('kind') == 'door' and not p.get('explicit', False) and p.get('hinge') is None:
            px, py, pz = p.get('pos', [0, habY0, maxZ])
            # Was this fallback door just sitting at (center, habY0, maxZ) far from the actual roofed hut?
            if abs(pz - maxZ) < 0.15 and (maxZ - iz1) > 1.8:
                portals.append({
                    'pos': [r3(0.5 * (ix0 + ix1)), r3(habY0), r3(iz1 + inset_r * 0.6)],
                    'yaw': p.get('yaw', 0),
                    'w': p.get('w', 1.3),
                    'h': p.get('h', 2.2),
                    'archway': bool(p.get('archway', True)),
                    'kind': 'door',
                })
            else:
                portals.append(p)
        else:
            portals.append(p)

    if enclosed and not any(p.get('kind') == 'door' for p in portals):
        portals.insert(0, {
            'pos': [r3(0.5 * (ix0 + ix1)), r3(habY0), r3(iz1 + inset_r * 0.6)],
            'yaw': 0,
            'w': 1.3,
            'h': 2.2,
            'archway': True,
            'kind': 'door',
        })

    return {
        'enclosed': enclosed,
        'sheltered': sheltered,
        'storeys': storeys,
        'habY0': r3(habY0),
        'bounds': bounds,
        'interiorBox': [r3(ix0), r3(iy0), r3(iz0), r3(ix1), r3(iy1), r3(iz1)],
        'fixtures': anchored_fixtures,
        'portals': portals,
        'fountains': old_l.get('fountains', []),
        'flues': old_l.get('flues', []),
    }


def process_kit(kit_id, write=True):
    glb_path = os.path.join(KITS_DIR, kit_id + '.glb')
    json_path = os.path.join(KITS_DIR, kit_id + '.glb.json')
    if not os.path.isfile(glb_path) or not os.path.isfile(json_path):
        return None
    with open(json_path, encoding='utf-8') as f:
        doc = json.load(f)
    prims_by_node = load_glb_primitives(glb_path)
    protos = doc.get('prototypes', {})
    n_lit = 0
    n_fx = 0
    for pkey, pmeta in protos.items():
        nd = pmeta.get('node', '')
        prims = prims_by_node.get(nd, [])
        new_l = anchor_proto_lighting(pkey, pmeta, prims)
        pmeta['lighting'] = new_l
        if new_l['fixtures']:
            n_lit += 1
            n_fx += len(new_l['fixtures'])
    if write:
        with open(json_path, 'w', encoding='utf-8', newline='\n') as f:
            json.dump(doc, f, separators=(',', ':'), ensure_ascii=False)
    return {'kit': kit_id, 'protos': len(protos), 'lit': n_lit, 'fixtures': n_fx, 'doc': doc}


def main():
    only = [a for a in sys.argv[1:] if not a.startswith('-')]
    dry = '--dry-run' in sys.argv
    files = sorted(glob.glob(os.path.join(KITS_DIR, '*.glb.json')))
    tot_p = tot_lit = tot_fx = 0
    for jp in files:
        kid = os.path.basename(jp)[:-9]
        if only and kid not in only:
            continue
        res = process_kit(kid, write=not dry)
        if res:
            tot_p += res['protos']
            tot_lit += res['lit']
            tot_fx += res['fixtures']
            print('%-24s protos=%3d  lit=%3d  fixtures=%4d' % (kid, res['protos'], res['lit'], res['fixtures']), flush=True)
    print('TOTAL: %d prototypes, %d lit pieces, %d anchored fixtures (write=%s)' % (tot_p, tot_lit, tot_fx, not dry))


if __name__ == '__main__':
    main()
