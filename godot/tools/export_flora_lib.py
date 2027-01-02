#!/usr/bin/env python3
"""Export a biome floralib station page (e.g. biomes/ehighlands/dist/ehighlands-floralib.html)
to a Godot flora library folder (world.json, world.glb, protos.json, tex/, meta.json)
in the shape godot/krator/world_stream.gd `_ensure_flora_lib` reads.

Usage:
    python godot/tools/export_flora_lib.py
    python godot/tools/export_flora_lib.py --page biomes/ehighlands/dist/ehighlands-floralib.html --out godot/data/flora-lib/ehighlands
"""
import argparse
import asyncio
import base64
import json
import os
import shutil
import sys
import time

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools'))


def _copy_library_packs(H, w, page_abs, out_dir):
    packs = sorted({t['pack'] for t in w.get('textures', []) if t.get('from') == 'library'})
    if not packs:
        return 0
    dst = os.path.join(out_dir, 'tex')
    shutil.rmtree(dst, ignore_errors=True)
    os.makedirs(dst, exist_ok=True)
    copied = {}
    for name in packs:
        fams = {t['family'] for t in w['textures'] if t.get('pack') == name}
        src = H._pack_dir(name, page_abs, fams)
        if not src:
            sys.exit('export_flora_lib: no tex/pack.json for library pack %s' % name)
        with open(os.path.join(src, 'pack.json'), encoding='utf-8') as f:
            pj = json.load(f)
        rename = {}
        for fam in sorted(fams):
            for fn in sorted(set(pj['families'].get(fam, {}).get('files', {}).values())):
                to = fn
                if fn in copied and copied[fn] != name:
                    to = rename[fn] = name + '.' + fn
                copied[to] = name
                shutil.copyfile(os.path.join(src, fn), os.path.join(dst, to))
        pjo = os.path.join(dst, 'pack.json' if len(packs) == 1 else name + '.pack.json')
        if rename:
            for e in pj['families'].values():
                e['files'] = {k: rename.get(v, v) for k, v in e.get('files', {}).items()}
            with open(pjo, 'w', encoding='utf-8', newline='\n') as f:
                json.dump(pj, f, indent=1, sort_keys=True)
        else:
            shutil.copyfile(os.path.join(src, 'pack.json'), pjo)
    return sum(os.path.getsize(os.path.join(dst, f)) for f in os.listdir(dst))


EXPORT_FLORALIB_JS = r"""() => {
  if (typeof FLORALIB === 'undefined' || !FLORALIB) {
    throw new Error('export_flora_lib: page has no FLORALIB global');
  }
  FLORALIB.grow();
  if (typeof FLORALIB.registerExport === 'function') FLORALIB.registerExport();
  FLORALIB.exporting = true;
  try {
    const box = FLORALIB.exportBox();
    const opt = { box, sections: ['items', 'materials', 'textures'] };
    const w = EXPORT.world(opt);
    const chk = EXPORT.check(w);
    const g = EXPORT.glb(w);
    return {
      protos: FLORALIB.doc(),
      box,
      world: g.json,
      glb: EXPORT.pack(g.glb).b64,
      glbStats: g.stats,
      check: chk,
    };
  } finally {
    FLORALIB.exporting = false;
  }
}"""


async def export_flora_lib_async(page_rel, out_rel):
    import harness as H
    from playwright.async_api import async_playwright

    page_abs = os.path.abspath(os.path.join(ROOT, page_rel))
    out_dir = os.path.abspath(os.path.join(ROOT, out_rel))
    if not os.path.isfile(page_abs):
        sys.exit('export_flora_lib: missing page %s' % page_abs)

    shutil.rmtree(out_dir, ignore_errors=True)
    os.makedirs(out_dir, exist_ok=True)

    t0 = time.time()
    async with async_playwright() as p:
        b = await H.launch_chromium(p)
        with H.serve(ROOT) as port:
            pg, errs, ready = await H.open_page(
                b, page_abs, port, size='960x600', root=ROOT, init=[H.STAGE_HOOK]
            )
            if not ready:
                sys.exit('export_flora_lib: page never ready (%s)' % page_rel)
            await pg.wait_for_function('!window._texPending', timeout=180000)
            injected = await H.inject_export(pg)
            if not await pg.evaluate("typeof EXPORT !== 'undefined' && typeof EXPORT.sceneReader === 'function'"):
                await pg.add_script_tag(path=os.path.join(ROOT, 'core', 'export', '10-core-export-scene.js'))
                injected.append('core/export/10-core-export-scene.js')
            res = await H.evaluate_big(pg, EXPORT_FLORALIB_JS, [])
            await pg.close()
        await b.close()

    protos_doc = res['protos']
    w = res['world']
    chk = res['check']
    if errs or w.get('errors') or not chk.get('ok') or not w.get('items'):
        sys.exit(
            'export_flora_lib: failed: items=%d errs=%r world_errors=%r problems=%r'
            % (len(w.get('items', [])), errs[:3], w.get('errors'), chk.get('problems', [])[:5])
        )

    files = {}
    _copy_library_packs(H, w, page_abs, out_dir)
    import world_images
    world_images.extract_world_images(w, out_dir)
    tdir = os.path.join(out_dir, 'tex')
    if os.path.isdir(tdir):
        files['tex/'] = sum(os.path.getsize(os.path.join(tdir, fn)) for fn in os.listdir(tdir) if os.path.isfile(os.path.join(tdir, fn)))

    with open(os.path.join(out_dir, 'world.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(w, f, separators=(',', ':'))
    files['world.json'] = os.path.getsize(os.path.join(out_dir, 'world.json'))

    with open(os.path.join(out_dir, 'world.glb'), 'wb') as f:
        f.write(base64.b64decode(res['glb']))
    files['world.glb'] = os.path.getsize(os.path.join(out_dir, 'world.glb'))

    with open(os.path.join(out_dir, 'protos.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(protos_doc, f, separators=(',', ':'))
    files['protos.json'] = os.path.getsize(os.path.join(out_dir, 'protos.json'))

    meta = {
        'case': protos_doc.get('region', 'flora'),
        'page': page_rel.replace('\\', '/'),
        'kind': 'flora-lib',
        'route': 'FLORALIB.exporting (core/export)',
        'box': res.get('box'),
        'sections': w.get('sections'),
        'files': files,
        'injected': injected,
        'stats': w.get('stats'),
        'glb': res.get('glbStats'),
        'check': chk.get('joins'),
        'protos': len(protos_doc.get('protos', [])),
        'page_errors': [],
        'exported': time.strftime('%Y-%m-%d'),
    }
    with open(os.path.join(out_dir, 'meta.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(meta, f, separators=(',', ':'))

    print(
        'exported %s in %.1fs: %d prototypes, %d items, %.2f MB glb, %.2f MB tex'
        % (
            os.path.relpath(out_dir, ROOT).replace(os.sep, '/'),
            time.time() - t0,
            len(protos_doc.get('protos', [])),
            len(w.get('items', [])),
            files['world.glb'] / 1e6,
            tex_sz / 1e6,
        ),
        flush=True,
    )


def main():
    ap = argparse.ArgumentParser(description='Export a floralib station page to Godot flora-lib format.')
    ap.add_argument('--page', default='biomes/ehighlands/dist/ehighlands-floralib.html')
    ap.add_argument('--out', default='godot/data/flora-lib/ehighlands')
    args = ap.parse_args()
    asyncio.run(export_flora_lib_async(args.page, args.out))


if __name__ == '__main__':
    main()
