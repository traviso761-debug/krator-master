#!/usr/bin/env python3
"""The two built sites of Greater Xanadu's SE expansion that existed only as three.js pages, exported for Godot
(openworld/xanadu-sphere/PLAN-SE-EXPANSION.md, "The placed sites"; godot/xanadu/xa_placed_sites_mount.gd stands them):

    python godot/tools/export_gx_sites_godot.py --only=ranger    kits/yuni's sites page: Ranger HQ (YSITES.rangerHQ, 59s)
    python godot/tools/export_gx_sites_godot.py --only=hub01     kits/ancients' hub01 target: the ruin (HB_SITE's d = 1)

Writes godot/data/gx-placed/<key>/{<key>.glb, tex/, site.json} and, for Hub 01, ground.bin (float32 little-endian, metres
over the site's datum: the builder's own ground H(x, z) with the pit sunk under its benches, for the region's cut).
The page's own ground is left out of the glb: the open world's ground is the ground. Same path as
godot/tools/export_arcpile_godot.py (KSPIKE.gltf on the built page, software GL, no GPU lane).
Prerequisite: the built pages (kits/yuni/dist/yuni-sites.html, kits/ancients/dist/hub01.html), pulled from LFS or built.
"""
import asyncio
import base64
import json
import os
import shutil
import struct
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(REPO, 'tools'))
sys.path.insert(0, HERE)
from export_arcpile_godot import NO_RENDER_INIT_JS, SPIKE_INJECT, evaluate_big_async  # noqa: E402

OUT = os.path.join(REPO, 'godot', 'data', 'gx-placed')

RANGER_JS = r"""async () => {
  scene.updateMatrixWorld(true);
  const S = YS_SITES.list.find(s => s.id === 'ranger_hq'), o = YS_SITES.origin.ranger_hq;
  let hidden = 0;
  scene.traverse(q => {
    if (!q.isMesh) return;
    const m = Array.isArray(q.material) ? q.material[0] : q.material;
    if ((q.userData && (q.userData.isGround || q.userData.probeSkip)) || /ground|sky/i.test(q.name || '') || (m && m.isShaderMaterial)) { q.visible = false; hidden++; return; }
    // the sheet's own flat plane, whatever its name
    if (!q.isInstancedMesh && q.geometry) { if (!q.geometry.boundingBox) q.geometry.computeBoundingBox();
      const b = q.geometry.boundingBox.clone().applyMatrix4(q.matrixWorld);
      if ((b.max.x - b.min.x > 400 || b.max.z - b.min.z > 400) && b.max.y - b.min.y < 1) { q.visible = false; hidden++; } }
  });
  const site = { format: 'krator-gx-site', version: 1, key: 'ranger_hq', id: 'sz85a8i5js', name: S.name, people: S.people,
    frame: 'metres east (x) and south (z) of the parade; y 0 the ground', hidden_ground: hidden, problems: YSITES.check(S),
    pieces: S.pieces.map(p => ({ id: p.id, key: p.key, role: p.role, kind: p.kind, x: p.x, z: p.z, y: p.y, ry: p.ry, w: p.w, d: p.d, h: p.h })),
    yards: S.yards };
  scene.position.set(-o[0], 0, -o[1]); scene.updateMatrix(); scene.updateMatrixWorld(true);
  const gltf = await KSPIKE.gltf([-140, -75, 85, 75], { name: 'ranger_hq', maxTextureSize: 1024 });
  return { gltf, site };
}"""

HUB_JS = r"""async () => {
  scene.updateMatrixWorld(true);
  const S = Object.values(HB_SITE).find(s => s && s.x > 0 && s.d === 1);
  let hidden = 0;
  scene.traverse(q => {
    if (!q.isMesh) return;
    const m = Array.isArray(q.material) ? q.material[0] : q.material;
    if (m === MAT.hbTerr || (m && m.isShaderMaterial) || /\b(sky|groundM)\b/i.test(q.name || '')) { q.visible = false; hidden++; }
  });
  groundM.visible = false;
  // the ground for the region's cut: H, and inside the rim the pit under its benches (each bench face runs FR out of its
  // ledge; the surface is kept PIT_UNDER m below the lowest bench edge within a cell, so no drawn triangle stands over one)
  const HALF = 2200, CELL = 8, N = HALF * 2 / CELL + 1, B = new Float32Array(N * N), UNDER = 14;
  const depth = r => { for (let k = S.NB - 1; k >= 0; k--) if (r >= S.RB[k] - 12) return -S.DP + k * S.BH; return -S.DP; };
  for (let j = 0; j < N; j++) for (let i = 0; i < N; i++) {
    const x = -HALF + i * CELL, z = -HALF + j * CELL, r = Math.hypot(x, z);
    let h = r < S.RP + 16 ? depth(r) - UNDER : r < S.RP + 40 ? -1.5 : S.H(x, z);
    B[j * N + i] = h;
  }
  let bin = ''; const U = new Uint8Array(B.buffer);
  for (let i = 0; i < U.length; i += 32768) bin += String.fromCharCode.apply(null, U.subarray(i, i + 32768));
  const site = { format: 'krator-gx-site', version: 1, key: 'hub01', id: 'sodpa02bfv', hidden: true, name: 'Hub 01',
    frame: 'metres east (x) and south (z) of the tower; y 0 the valley floor (the page datum Y0)', hidden_ground: hidden,
    ground: { file: 'ground.bin', n: N, cell: CELL, half: HALF, dtype: 'float32le' },
    pit: { r: S.RP, depth: S.DP, floor_r: S.RFL }, dump: S.DUMP, pond: S.POND, arms: S.AR, portal_r: S.PORT, hangars: S.HG,
    sections: S.SEC, nodes: (S.NODES || []).map(n => ({ x: n.x, z: n.z })) };
  scene.position.set(-S.x, -S.Y0, -S.z); scene.updateMatrix(); scene.updateMatrixWorld(true);
  const gltf = await KSPIKE.gltf([-2100, -2100, 2100, 2100], { name: 'hub01', maxTextureSize: 512 });
  return { gltf, site, ground: btoa(bin) };
}"""

SITES = {
    'ranger': {'key': 'ranger_hq', 'page': 'kits/yuni/dist/yuni-sites.html', 'js': RANGER_JS,
               'tex': ['settlements/yuni/tex', 'kits/catalog/tex', 'kits/ancients/tex']},
    'hub01': {'key': 'hub01', 'page': 'kits/ancients/dist/hub01.html', 'js': HUB_JS, 'tex': ['kits/ancients/tex']},
}


def copy_tex(raw, srcs, dst):
    """the library families the glb's materials name, from the page's packs, with one pack.json beside the glb"""
    jl = struct.unpack('<I', raw[12:16])[0]
    doc = json.loads(raw[20:20 + jl].decode('utf-8'))
    used = set()
    for m in doc.get('materials', []):
        ex = m.get('extras') or {}
        if isinstance(ex, dict) and ex.get('lib'):
            used.add(ex['lib'] if isinstance(ex['lib'], str) else json.dumps(ex['lib']))
    os.makedirs(dst, exist_ok=True)
    fams, out, found = {}, None, set()
    for s in srcs:
        pj = os.path.join(REPO, s, 'pack.json')
        if not os.path.isfile(pj):
            continue
        with open(pj, encoding='utf-8') as f:
            P = json.load(f)
        out = out or dict(P)
        for fam, info in P.get('families', {}).items():
            if (info.get('lib') in used or fam in used) and fam not in fams:
                found |= {info.get('lib'), fam} & used
                fams[fam] = info
                for fn in set(info.get('files', {}).values()):
                    shutil.copyfile(os.path.join(REPO, s, fn), os.path.join(dst, fn))
    if out is not None:
        out['families'] = fams
        with open(os.path.join(dst, 'pack.json'), 'w', encoding='utf-8', newline='\n') as f:
            json.dump(out, f, indent=1, sort_keys=True)
    return sorted(fams), sorted(used - found)


async def one(name):
    import harness as H
    from playwright.async_api import async_playwright
    t0, C = time.time(), SITES[name]
    page = os.path.join(REPO, C['page'])
    if not os.path.isfile(page) or os.path.getsize(page) < 1000:
        raise SystemExit('%s is missing or an LFS pointer: git lfs pull --include=%s' % (C['page'], C['page']))
    out = os.path.join(OUT, C['key'])
    os.makedirs(out, exist_ok=True)
    init = os.path.join(out, '_norender.js')
    with open(init, 'w', encoding='utf-8', newline='\n') as f:
        f.write(NO_RENDER_INIT_JS)
    try:
        async with async_playwright() as p:
            br = await H.launch_chromium(p, args=['--use-gl=swiftshader', '--enable-webgl', '--ignore-gpu-blocklist'])
            with H.serve(REPO) as port:
                pg, errs, ready = await H.open_page(br, page, port, size='960x600', root=REPO, init=[init])
                if not ready:
                    raise RuntimeError('page never ready: %s' % errs[:3])
                await pg.wait_for_function('!window._texPending', timeout=180000)
                await pg.evaluate('() => { window.requestAnimationFrame = () => 0; }')
                for f in SPIKE_INJECT:
                    await pg.add_script_tag(path=f)
                res = await evaluate_big_async(pg, C['js'], None)
            await br.close()
    finally:
        os.remove(init)
    raw = base64.b64decode(res['gltf']['b64'])
    with open(os.path.join(out, C['key'] + '.glb'), 'wb') as f:
        f.write(raw)
    if res.get('ground'):
        with open(os.path.join(out, 'ground.bin'), 'wb') as f:
            f.write(base64.b64decode(res['ground']))
    fams, lost = copy_tex(raw, C['tex'], os.path.join(out, 'tex'))
    site = dict(res['site'], glb=C['key'] + '.glb', stats=res['gltf']['stats'], dropped=res['gltf'].get('dropped'))
    with open(os.path.join(out, 'site.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(site, f, indent=1)
        f.write('\n')
    print('%s: %.1f MB, %s; dropped %s; %d texture families (%s), not found %s; page errors %d; %.0f s' % (
        C['key'], len(raw) / 1e6, json.dumps(site['stats']), json.dumps(site['dropped']), len(fams), ' '.join(fams), lost, len(errs), time.time() - t0))


if __name__ == '__main__':
    only = [a.split('=', 1)[1] for a in sys.argv[1:] if a.startswith('--only=')]
    for nm in (only or list(SITES)):
        asyncio.run(one(nm))
