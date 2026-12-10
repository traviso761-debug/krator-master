#!/usr/bin/env python3
"""The as-built blueprint: read a settlement's page as it is DRAWN, storey by storey, and write a labelled plan of every
storey of every building plus a findings report (volume no room claims, unfurnished rooms, blind doors, height mismatches,
pieces over a void, overlapping rooms). Read tools/asbuilt/README.md.

    python tools/harness.py lock --lane rtx -- python tools/asbuilt/asbuilt.py settlements/longsong/dist/longsong.html \
        --adapter longsong --out settlements/longsong/asbuilt          (with $env:KRATOR_GL='gpu')

    --units white-palace,red-palace   only these units (the adapter's ids)
    --skip-units '_arcology$'         leave out the units whose id matches (a room-less cutaway volume can outrun the
                                      harness's 25-minute stall watchdog: Torus's arcology)
    --no-snap                         no top-down pictures (the plans still draw the cut walls)
    --ppm 10                          the pictures' pixels a metre (capped so a sheet stays under 2400 px)

The page is read, never changed: the tool serves the page's folder, injects tools/asbuilt/probe.js and the adapter, and
evaluates them. Writes <out>/<unit>/<NN>-y<level>.svg (and .jpg, the snapshot it lays under the plan), <out>/FINDINGS.md
and <out>/findings.json. The checks never read a pixel: the pictures are pictures only.
"""
import argparse, asyncio, base64, contextlib, html, json, os, re, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..'))
import harness as H

try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass

CATS = [(r'stair', '#c3b2e0'), (r'corridor|passage|gallery|kora|loggia|landing|porch|walk', '#e6e2d8'),
        (r'cell|dormitor|bed|guest|quarters', '#bcd3ea'), (r'store|granary|cistern|cold|firewood|oil|butter|treasury|armoury', '#dcc6a0'),
        (r'library|archive|stack|reading|scriptor|bindery|catalogue|record|map|illuminat|copy', '#a3d6ca'),
        (r'chapel|shrine|founders|stillness|meditation|altar|thangka|hours|observ|watch', '#eaa99e'),
        (r'kitchen|bath|laundry|latrine|tea|scullery|bake|refectory|infirmary|dairy', '#c7dfb2'),
        (r'office|master|clerk|study|secretary|seal|council|abbot|antechamber|vestibule', '#d3e5a6'),
        (r'workshop|restoration|lab|forge|smith|press|mill|carpent|dye|model|drawing', '#ebc3a3'),
        (r'hall|assembly|lecture|court|testimony|drill|pillars|chronicle', '#f2d88f')]
KIND_CODE = {'unclaimed': 'U', 'height': 'H', 'door': 'D', 'piece': 'P', 'reach': 'R', 'unfurnished': 'F', 'overlap': 'O', 'sparse': 'S'}
ORDER = ['unclaimed', 'height', 'door', 'piece', 'reach', 'overlap', 'unfurnished', 'sparse']


def reach(info, results):
    """Which rooms a walker can reach. The graph: a room's doors to another room, and the adapter's links (r.links: stairs,
    open edges between decks), both ways; a door the probe found not opened or running into a wall is no way through, nor is a
    locked one. The walker starts in every room with a way out that is not blocked (a door out, or r.entry). A room no
    start reaches gets a finding, with the size of the cut-off group it is in. Roof records are left out."""
    rooms = {r['id']: r for r in info['rooms']}
    bad = set()
    for _, R in results:
        for rr in R['rooms']:
            for f in rr['findings']:
                if f['kind'] == 'door' and f.get('sub') in ('not opened', 'into a wall', 'barred by decoration'):
                    bad.add((rr['id'], f.get('id')))
    adj = {i: set() for i in rooms}
    starts = set()
    for i, r in rooms.items():
        if r.get('entry'):
            starts.add(i)
        for d in r.get('doors') or []:
            if (i, d['id']) in bad or d.get('locked'):
                continue
            if d.get('out'):
                starts.add(i)
            elif d.get('to') in rooms:
                adj[i].add(d['to'])
                adj[d['to']].add(i)
        for L in r.get('links') or []:
            t = L.get('to') if isinstance(L, dict) else L
            if t in rooms and not (isinstance(L, dict) and L.get('locked')):
                adj[i].add(t)
                adj[t].add(i)
    seen, q = set(starts), list(starts)
    while q:
        for t in adj[q.pop()]:
            if t not in seen:
                seen.add(t)
                q.append(t)
    lost = [i for i, r in rooms.items() if i not in seen and not r.get('roof')]
    group, comp = {}, 0
    for i in lost:
        if i in group:
            continue
        comp += 1
        st = [i]
        group[i] = comp
        while st:
            for t in adj[st.pop()]:
                if t not in group and t not in seen:
                    group[t] = comp
                    st.append(t)
    size = {}
    for g in group.values():
        size[g] = size.get(g, 0) + 1
    by = {rr['id']: rr for _, R in results for rr in R['rooms']}
    n = 0
    for i in lost:
        rr = by.get(i)
        if rr is None:
            continue
        r = rooms[i]
        nd = len(r.get('doors') or [])
        blocked = [d['id'] for d in r.get('doors') or [] if (i, d['id']) in bad or d.get('locked')]
        rr['findings'].append({'kind': 'reach', 'sub': 'cut off', 'room': i, 'x': r['cx'], 'y': r['y'], 'z': r['cz'],
                               'text': 'no way in from any entrance: one of %d rooms cut off together; %d door%s, %d link%s%s'
                                       % (size[group[i]], nd, '' if nd == 1 else 's', len(r.get('links') or []), '' if len(r.get('links') or []) == 1 else 's',
                                          ('; blocked: ' + ', '.join(blocked[:4])) if blocked else '')})
        n += 1
    return {'rooms': len(rooms), 'starts': len(starts), 'reached': len(seen), 'cut_off': n, 'groups': comp}


def fold(uid):
    """A unit's folder: its id with the characters a Windows path refuses (a lot's 'boatwrights:0') made '_'."""
    return re.sub(r'[<>:"/\\|?*]', '_', str(uid))


KIND_COL = {'unclaimed': '#d0219b', 'height': '#e07b00', 'door': '#d81b1b', 'piece': '#8a1bd8', 'reach': '#008a7a', 'unfurnished': '#555555', 'overlap': '#0050d0', 'sparse': '#7a7a3a'}


def colour(r):
    if r['outdoor']:
        return '#d6edc8'
    u = (r.get('use') or '') + ' ' + r['id']
    for pat, c in CATS:
        if re.search(pat, u, re.I):
            return c
    return '#efe8da'


def short(name):
    s = re.split(r' \(|: the |; ', name or '', maxsplit=1)[0]
    return re.sub(r'^The ', '', s)


def slug(y):
    return ('%.2f' % y).rstrip('0').rstrip('.').replace('-', 'm').replace('.', '_')


async def run(a):
    from playwright.async_api import async_playwright
    page = os.path.abspath(a.page)
    folder = os.path.dirname(page)
    build = os.path.dirname(folder) if os.path.basename(folder) == 'dist' else folder
    out = os.path.abspath(a.out or os.path.join(build, 'asbuilt'))
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(HERE, 'probe.js'), encoding='utf-8') as fh:
        probe = fh.read()
    with open(os.path.join(HERE, 'adapters', a.adapter + '.js'), encoding='utf-8') as fh:
        adapter = fh.read()
    # an adapter may name the page's query (a line `// asbuilt-query: ?interiors=1`) and bring a script that runs before
    # the page's own (adapters/<name>.init.js: to keep what the page builds and then throws away, Erewhon's room plans)
    # (adapters/<name>.init.js, or the one a line `// asbuilt-init: <name>` names, which a line `// asbuilt-keep: <regex>`
    # configures through window.__ASB_CFG)
    hdr = lambda k: (re.search(r'^// asbuilt-%s: (.+?)\s*$' % k, adapter, re.M) or [None, None])[1]
    query = hdr('query') or ''
    if hdr('base'):   # a shared adapter body (adapters/<base>.base.js) the adapter configures, run after it
        with open(os.path.join(HERE, 'adapters', hdr('base') + '.base.js'), encoding='utf-8') as fh:
            adapter = adapter + '\n' + fh.read()
    init = [f for f in [os.path.join(HERE, 'adapters', (hdr('init') or a.adapter) + '.init.js')] if os.path.exists(f)]
    if init and hdr('keep'):
        cfg = os.path.join(out, '_cfg.js')
        with open(cfg, 'w', encoding='utf-8', newline='\n') as fh:
            fh.write('window.__ASB_CFG=%s;\n' % json.dumps({'keep': hdr('keep')}))
        init.insert(0, cfg)
    t0 = time.time()
    async with async_playwright() as p:
        b = await H.launch_chromium(p)
        try:
            # `// asbuilt-root: repo`: a page that loads its sources by path from outside its folder (the Voth catalog's
            # colony-interiors.html reads core/ and kits/ in place) is served from the repo root
            root = H.ROOT if hdr('root') == 'repo' else None
            with H.serve(root or folder) as port:
                pg, errs, ready = await H.open_page(b, page, port, size='1280x800', here=build, query=query, init=init, root=root)
                for f in init:
                    if os.path.basename(f) == '_cfg.js':
                        os.remove(f)
                print('asbuilt: page %s ready=%s errors=%d (%.0f s)' % (os.path.relpath(page), ready, len(errs), time.time() - t0), flush=True)
                if errs:
                    print('  page errors:', errs[:3])
                await pg.wait_for_timeout(1500)
                # K3: the furnishing floor's targets (furnish_targets.json), for an adapter with no sparseTarget of its own
                with open(os.path.join(HERE, 'furnish_targets.json'), encoding='utf-8') as fh:
                    await pg.add_script_tag(content='window.ASBUILT_TARGETS=' + json.dumps(json.load(fh)) + ';')
                await pg.add_script_tag(content=adapter)
                await pg.add_script_tag(content=probe)
                info = await pg.evaluate('()=>ASBUILT.begin()')
                units = [u for u in info['units'] if (not a.units or u['id'] in a.units.split(','))
                         and not (a.skip_units and re.search(a.skip_units, u['id']))]
                print('asbuilt: %s, %d units, %d rooms' % (info['name'], len(units), len(info['rooms'])), flush=True)
                if not units or not info['rooms']:
                    # nothing to read (the Highlands without ?interiors=1): the index's bounds would be empty, and it fails
                    sys.exit('asbuilt: the adapter found no rooms; check the page query (// asbuilt-query) and its interiors switch')
                snaps = {}
                if not a.no_snap:   # with each storey's furniture: before the shells-only export build
                    for u in units:
                        for L in u['levels']:
                            snaps[(u['id'], L['y'])] = await snap(pg, out, u, L['y'], a, show=True)
                    print('asbuilt: %d snapshots (%.0f s)' % (len(snaps), time.time() - t0), flush=True)
                prep = await pg.evaluate('(p)=>ASBUILT.prepare(p)', bool(a.index_per_unit))
                print('asbuilt: index %s (%.0f s)' % (json.dumps(prep['index']), time.time() - t0), flush=True)
                results = []
                for u in units:
                    if a.index_per_unit:
                        ix = await pg.evaluate('(id)=>ASBUILT.indexUnit(id,30)', u['id'])
                        for k in ('tris', 'arch', 'shell', 'ground', 'meshes'):
                            prep['index'][k] = max(prep['index'].get(k, 0), ix.get(k, 0))
                    R = await pg.evaluate('([id,o])=>ASBUILT.unit(id,o)', [u['id'], {'probe': 1.5}])
                    for P in R['planes']:
                        if P['real'] or P['parts']:
                            P['section'] = await pg.evaluate('([id,y])=>ASBUILT.section2(id,y,1.2)', [u['id'], P['y']])
                            if not a.no_snap and (u['id'], P['y']) not in snaps:
                                snaps[(u['id'], P['y'])] = await snap(pg, out, u, P['y'], a, show=False)
                    nf = sum(len(r['findings']) for r in R['rooms']) + sum(len(P['parts']) for P in R['planes'])
                    print('  %-16s %2d planes, %3d rooms, %3d findings, top %.1f (%.1f s)' % (u['id'], len(R['planes']), len(R['rooms']), nf, R['top'], R['ms'] / 1000), flush=True)
                    results.append((u, R))
                overlaps = await pg.evaluate('()=>ASBUILT.overlaps()')
            sheets = write(out, info, results, overlaps, snaps, prep, a, page)
        finally:
            with contextlib.suppress(Exception):
                await asyncio.wait_for(b.close(), 60)
            H._forget_browsers(kill=True)
        if not a.no_png:
            await pngs(p, [os.path.join(out, fold(u['id']), name) for u, P, name, F in sheets])
            print('asbuilt: %d sheets as PNG (%.0f s)' % (len(sheets), time.time() - t0), flush=True)
    print('asbuilt: wrote %s (%.0f s)' % (out, time.time() - t0))


async def pngs(p, files):
    """Each sheet as a PNG beside it, in a fresh plain browser: the sheet in an HTML page of its own size (a full-page
    screenshot of a bare SVG document never finishes in headless Chromium)."""
    b2 = await H.launch_chromium(p)
    try:
        pv = await b2.new_page(viewport={'width': 800, 'height': 600})
        for f in files:
            with open(f, encoding='utf-8') as fh:
                m = re.search(r'width="(\d+)" height="(\d+)"', fh.read(400))
            W, Hh = int(m.group(1)), int(m.group(2))
            wrap_html = os.path.join(os.path.dirname(f), '_sheet.html')
            with open(wrap_html, 'w', encoding='utf-8', newline='\n') as fh:
                fh.write('<!DOCTYPE html><html><body style="margin:0"><img src="%s" width="%d" height="%d"></body></html>' % (os.path.basename(f), W, Hh))
            try:
                await pv.set_viewport_size({'width': W, 'height': Hh})
                await pv.goto('file:///' + wrap_html.replace(os.sep, '/'))
                await pv.wait_for_load_state('load')
                await pv.screenshot(path=f[:-4] + '.png', timeout=60000)
            except Exception as ex:
                print('  no PNG for %s: %s' % (f, str(ex).splitlines()[0]), flush=True)
            finally:
                os.remove(wrap_html)
            print('  png %s' % os.path.relpath(f[:-4] + '.png'), flush=True)
    finally:
        with contextlib.suppress(Exception):
            await asyncio.wait_for(b2.close(), 60)
        H._forget_browsers(kill=True)


async def png_only(a):
    from playwright.async_api import async_playwright
    files = sorted(os.path.join(d, f) for d, _, fs in os.walk(a.out) for f in fs if f.endswith('.svg'))
    async with async_playwright() as p:
        await pngs(p, files)
    print('asbuilt: %d sheets as PNG' % len(files))


async def snap(pg, out, u, y, a, show):
    r = u['rect']
    ppm = min(a.ppm, 2400.0 / max(r['x1'] - r['x0'], r['z1'] - r['z0']))
    if show:
        await pg.evaluate('([id,y])=>ASBUILT_ADAPTER.showFloor(id,y)', [u['id'], y])
    s = await pg.evaluate('([r,y,p])=>ASBUILT.snapshot(r,y,p,.8)', [r, y + 2.0, ppm])
    d = os.path.join(out, fold(u['id']))
    os.makedirs(d, exist_ok=True)
    name = 'y%s.jpg' % slug(y)
    with open(os.path.join(d, name), 'wb') as fh:
        fh.write(base64.b64decode(s['url'].split(',', 1)[1]))
    return {'file': name, 'ppm': ppm, 'W': s['W'], 'H': s['H']}


# ------------------------------------------------------------------------------------------------ the sheets
def write(out, info, results, overlaps, snaps, prep, a, page):
    rooms = {r['id']: r for r in info['rooms']}
    rs = reach(info, results)
    print('asbuilt: reach: %(reached)d of %(rooms)d rooms from %(starts)d entrances; %(cut_off)d cut off in %(groups)d groups' % rs, flush=True)
    allf = []   # every finding, numbered per sheet
    sheets = []
    for u, R in results:
        # which plane a room's findings go on: the plane at its floor
        planes = R['planes']
        def plane_of(y):
            best = min(planes, key=lambda P: abs(P['y'] - y) if P['y'] <= y + .3 else 1e9)
            return best
        per = {id(P): [] for P in planes}
        for P in planes:
            for i, q in enumerate(P['parts']):
                f = {'kind': 'unclaimed', 'sub': 'enclosed', 'x': q['cx'], 'y': P['y'], 'z': q['cz'], 'unit': u['id'], 'plane': P['y'], 'part': q,
                     'text': 'about %d m² enclosed and claimed by no room (x %.1f..%.1f, z %.1f..%.1f); under %s %.1f m over the probe, over %s %.1f m under it%s; beside %s'
                             % (q['area'], q['x0'], q['x1'], q['z0'], q['z1'], q['over'], q['up'], q['under'], q['down'],
                                ' (a room\'s ceiling: closed off from the rooms, an attic)' if q['under'].startswith("The rooms' walls") and abs(q['down'] - 1.5) > .25 else
                                ' (a drawn room floor at this storey that no record claims)' if q['under'].startswith("The rooms' walls") else '',
                                ', '.join(q['beside']) or 'no room')}
                per[id(P)].append(f)
        for rr in R['rooms']:
            r = rooms[rr['id']]
            P = plane_of(r['y'])
            for f in rr['findings']:
                f['unit'] = u['id']
                f['plane'] = P['y']
                per[id(P)].append(f)
        for o in overlaps:
            ra = rooms[o['a']]
            if ra['unit'] == u['id']:
                P = plane_of(max(ra['y'], rooms[o['b']]['y']))
                o2 = dict(o, unit=u['id'], plane=P['y'], room=o['a'])
                per[id(P)].append(o2)
        for n, P in enumerate(planes):
            F = per[id(P)]
            order = ORDER
            F.sort(key=lambda f: (order.index(f['kind']), f.get('room', ''), f['x'], f['z']))
            cnt = {}
            for f in F:
                c = KIND_CODE[f['kind']]
                cnt[c] = cnt.get(c, 0) + 1
                f['code'] = '%s%d' % (c, cnt[c])
            if not P['real'] and not P['parts']:
                continue
            name = '%02d-y%s.svg' % (n, slug(P['y']))
            for f in F:
                f['sheet'] = '%s/%s' % (fold(u['id']), name)
            allf.extend(F)
            svg = sheet_svg(u, P, F, info, rooms, snaps.get((u['id'], P['y'])), a)
            d = os.path.join(out, fold(u['id']))
            os.makedirs(d, exist_ok=True)
            with open(os.path.join(d, name), 'w', encoding='utf-8', newline='\n') as fh:
                fh.write(svg)
            sheets.append((u, P, name, F))
    with open(os.path.join(out, 'findings.json'), 'w', encoding='utf-8', newline='\n') as fh:
        slim = [{k: v for k, v in f.items() if k != 'part'} | ({'area': f['part']['area'], 'bbox': [f['part'][k] for k in ('x0', 'x1', 'z0', 'z1')], 'beside': f['part']['beside'],
                 'up': f['part']['up'], 'down': f['part']['down']} if f.get('part') else {}) for f in allf]
        json.dump({'page': os.path.relpath(page, H.ROOT).replace(os.sep, '/') if page.startswith(H.ROOT) else os.path.basename(page),
                   'adapter': a.adapter, 'index': prep['index'], 'findings': slim,
                   'rooms': {rr['id']: {k: rr.get(k) for k in ('floor', 'ceiling', 'pieces', 'floorWhat', 'ceilWhat', 'floorTri', 'ceilTri', 'ceilAt')} for _, R in results for rr in R['rooms']}},
                  fh, indent=0, ensure_ascii=False)
    report(out, info, results, sheets, allf, prep, a, page)
    return sheets


def sheet_svg(u, P, F, info, rooms, sn, a):
    r = u['rect']
    w, d = r['x1'] - r['x0'], r['z1'] - r['z0']
    s = sn['ppm'] if sn else min(a.ppm, 2400.0 / max(w, d))
    s = max(s, 4.0)
    ML, MT, PANEL, MB = 30, 96, 560, 50
    W, Hh = int(w * s) + ML + PANEL + 20, int(d * s) + MT + MB
    X = lambda x: ML + (x - r['x0']) * s
    Z = lambda z: MT + (z - r['z0']) * s
    e = html.escape
    o = ['<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif">' % (W, Hh, W, Hh),
         '<rect width="100%" height="100%" fill="#fbfaf6"/>']
    lvl = P['name'] or ''
    o.append('<text x="%d" y="34" font-size="24" font-weight="bold">%s, as built: y %.2f%s</text>' % (ML, e(u['name']), P['y'], (' and ' + ', '.join('%.2f' % q for q in P['also'])) if P['also'] else ''))
    o.append('<text x="%d" y="60" font-size="14" fill="#444">%s%s. Plan cut at y %.2f (walls black, the outer shells grey); rooms from the records, coloured by use; '
             'findings numbered (U unclaimed volume, H height, D door, P piece, R reach, O overlap, F unfurnished, S sparse). Page metres, north up (-z).</text>'
             % (ML, e(lvl), '' if P['real'] else ' (no storey recorded here)', P['y'] + 1.2))
    o.append('<text x="%d" y="80" font-size="12" fill="#777">tools/asbuilt/asbuilt.py, adapter %s; x %.0f..%.0f, z %.0f..%.0f</text>' % (ML, e(a.adapter), r['x0'], r['x1'], r['z0'], r['z1']))
    o.append('<g clip-path="url(#plan)"><clipPath id="plan"><rect x="%d" y="%d" width="%.1f" height="%.1f"/></clipPath>' % (ML, MT, w * s, d * s))
    if sn:
        o.append('<image href="%s" xlink:href="%s" x="%d" y="%d" width="%.1f" height="%.1f" opacity="0.5" preserveAspectRatio="none"/>' % (sn['file'], sn['file'], ML, MT, w * s, d * s))
    # the rooms at this plane (their floor at it, or a taller room from below reaching through)
    yc = P['y'] + 1.2
    here = [q for q in info['rooms'] if q['y'] <= yc + .05 and q['y'] + q['h'] > yc and poly_in(q['poly'], r)]
    here.sort(key=lambda q: (q['outdoor'], -q['area']))
    keyed = []
    for q in here:
        from_below = q['y'] < P['y'] - .5
        pts = ' '.join('%.1f,%.1f' % (X(x), Z(z)) for x, z in q['poly'])
        o.append('<polygon points="%s" fill="%s" fill-opacity="%s" stroke="#5a4a2a" stroke-width="%s"%s><title>%s</title></polygon>'
                 % (pts, colour(q), '0.42' if not from_below else '0.22', '0.8', ' stroke-dasharray="5,3"' if from_below else '',
                    e('%s\n%s\nuse: %s; floor y %.2f, height %.2f; %.1f m²%s' % (q['id'], q['name'], q.get('use') or '?', q['y'], q['h'], q['area'], '; open from the storey below' if from_below else ''))))
    # the unclaimed volume, sample by sample
    for f in F:
        if f['kind'] == 'unclaimed' and f['part'].get('cells') is not None:
            q = f['part']
            nx = P['nx']
            cs = P.get('step') or 1
            runs = {}
            for c in q['cells']:
                runs.setdefault(c // nx, []).append(c % nx)
            path = []
            for jz, xs in runs.items():
                xs.sort()
                st = pv = xs[0]
                for ix in xs[1:] + [None]:
                    if ix is not None and ix == pv + 1:
                        pv = ix
                        continue
                    x0, z0 = r['x0'] + st * cs, r['z0'] + jz * cs
                    path.append('M%.1f %.1fh%.1fv%.1fh%.1fz' % (X(x0), Z(z0), (pv - st + 1) * s * cs, s * cs, -(pv - st + 1) * s * cs))
                    if ix is not None:
                        st = pv = ix
            o.append('<path d="%s" fill="%s" fill-opacity="0.55"/>' % (''.join(path), KIND_COL['unclaimed']))
    # the cut: the drawn walls at y + 1.2
    for kind, col, wd in ((1, '#7a7a7a', 1.6), (2, '#111', 1.1)):
        segs = [g for g in P.get('section', []) if g[4] == kind]
        if segs:
            o.append('<path d="%s" stroke="%s" stroke-width="%s" fill="none" stroke-linecap="round"/>' % (''.join('M%.1f %.1fL%.1f %.1f' % (X(g[0]), Z(g[1]), X(g[2]), Z(g[3])) for g in segs), col, wd))
    # the doors of the rooms whose floor is this plane
    bad_doors = {(f.get('room'), f.get('id')) for f in F if f['kind'] == 'door'}
    for q in here:
        if abs(q['y'] - P['y']) > .5 and not any(abs(q['y'] - y2) < .5 for y2 in P['also']):
            continue
        for dd in q['doors']:
            if dd['inner']:
                continue
            bad = (q['id'], dd['id']) in bad_doors
            o.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" fill-opacity="0.8"><title>%s</title></circle>'
                     % (X(dd['x']), Z(dd['z']), max(2.2, min(5, (dd['w'] or 1) * s / 3)), '#d81b1b' if bad else '#1d8a3a', e('%s -> %s' % (dd['id'], dd['to']))))
    # the labels
    for q in here:
        if q['y'] < P['y'] - .5:
            continue
        bx = [x for x, _ in q['poly']]
        bz = [z for _, z in q['poly']]
        rw, rd = (max(bx) - min(bx)) * s, (max(bz) - min(bz)) * s
        t = short(q['name'])
        fs = min(13.0, rw / max(4, len(t)) * 1.7, rd * .45)
        cx, cz = X(q['cx']), Z(q['cz'])
        if fs >= 6.5:
            o.append('<text x="%.1f" y="%.1f" font-size="%.1f" text-anchor="middle" fill="#222">%s</text>' % (cx, cz + fs * .35, fs, e(t)))
        else:
            keyed.append(q)
            k = len(keyed)
            fs2 = max(5.0, min(9.0, rw / 3.0, rd * .6))
            o.append('<text x="%.1f" y="%.1f" font-size="%.1f" text-anchor="middle" fill="#333">%d</text>' % (cx, cz + fs2 * .35, fs2, k))
    # the findings' marks
    for f in F:
        col = KIND_COL[f['kind']]
        x, z = X(f['x']), Z(f['z'])
        o.append('<g><title>%s</title><circle cx="%.1f" cy="%.1f" r="9" fill="#fff" stroke="%s" stroke-width="2"/><text x="%.1f" y="%.1f" font-size="9" font-weight="bold" text-anchor="middle" fill="%s">%s</text></g>'
                 % (e(f['code'] + ': ' + f['text']), x, z, col, x, z + 3, col, f['code']))
    o.append('</g>')
    o.append('<rect x="%d" y="%d" width="%.1f" height="%.1f" fill="none" stroke="#333" stroke-width="1"/>' % (ML, MT, w * s, d * s))
    # the edges: page coordinates every 10 m, the scale, north
    for x in range(int(r['x0'] // 10 + 1) * 10, int(r['x1']) + 1, 10):
        o.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="#333"/><text x="%.1f" y="%d" font-size="9" text-anchor="middle" fill="#555">%d</text>' % (X(x), MT, X(x), MT - 5, X(x), MT - 8, x))
    for z in range(int(r['z0'] // 10 + 1) * 10, int(r['z1']) + 1, 10):
        o.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="#333"/><text x="%d" y="%.1f" font-size="9" text-anchor="end" fill="#555">%d</text>' % (ML - 5, Z(z), ML, Z(z), ML - 6, Z(z) + 3, z))
    by = MT + d * s + 28
    o.append('<line x1="%d" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#000" stroke-width="3"/><text x="%d" y="%.1f" font-size="11">10 m</text>' % (ML, by, ML + 10 * s, by, int(ML + 10 * s + 6), by + 4))
    o.append('<text x="%.1f" y="%.1f" font-size="12">N &#8593; (-z)</text>' % (ML + 10 * s + 60, by + 4))
    # the panel: the findings, then the numbered rooms
    px, py = ML + w * s + 20, MT
    o.append('<text x="%.1f" y="%.1f" font-size="15" font-weight="bold">Findings on this sheet (%d)</text>' % (px, py + 4, len(F)))
    py += 24
    for f in F:
        line = '%s  %s (x %.1f, z %.1f): %s' % (f['code'], f.get('room') or '', f['x'], f['z'], f['text'])
        for i, chunk in enumerate(wrap(line, 92)):
            o.append('<text x="%.1f" y="%.1f" font-size="10.5" fill="%s">%s</text>' % (px + (0 if i == 0 else 14), py, KIND_COL[f['kind']], e(chunk)))
            py += 13
        if py > Hh - 40:
            o.append('<text x="%.1f" y="%.1f" font-size="10.5">... the rest in FINDINGS.md</text>' % (px, py))
            py += 13
            break
    if keyed:
        py += 12
        o.append('<text x="%.1f" y="%.1f" font-size="15" font-weight="bold">Rooms numbered on the plan</text>' % (px, py))
        py += 18
        for i, q in enumerate(keyed):
            if py > Hh - 20:
                o.append('<text x="%.1f" y="%.1f" font-size="10">... %d more (hover a room for its record)</text>' % (px, py, len(keyed) - i))
                break
            o.append('<text x="%.1f" y="%.1f" font-size="10">%d  %s (%s)</text>' % (px, py, i + 1, e(short(q['name'])[:70]), e(q['id'])))
            py += 12.5
    o.append('</svg>')
    return '\n'.join(o)


def poly_in(poly, r):
    xs = [x for x, _ in poly]
    zs = [z for _, z in poly]
    return min(xs) < r['x1'] and max(xs) > r['x0'] and min(zs) < r['z1'] and max(zs) > r['z0']


def wrap(t, n):
    out, line = [], ''
    for wd in t.split(' '):
        if len(line) + len(wd) + 1 > n and line:
            out.append(line)
            line = wd
        else:
            line = (line + ' ' + wd).strip()
    if line:
        out.append(line)
    return out


def report(out, info, results, sheets, allf, prep, a, page):
    tot = {}
    for f in allf:
        tot[f['kind']] = tot.get(f['kind'], 0) + 1
    L = ['# %s as built: findings' % info['name'], '',
         'Generated by `tools/asbuilt/asbuilt.py` (adapter `%s`) from `%s`. Do not edit: rerun the tool. Page metres; y is height. '
         'Each finding has a code on its sheet (`<unit>/<NN>-y<level>.svg`).' % (a.adapter, os.path.basename(page)), '',
         'Index: %(tris)d triangles (%(arch)d outer shell, %(shell)d interior shell, %(ground)d ground) from %(meshes)d meshes.' % prep['index'], '',
         '| kind | count | what it means |', '|---|---|---|']
    means = {'unclaimed': 'volume enclosed by drawn structure (roof or ceiling above, walls on four sides, 2 m clear each way) that no room claims',
             'height': 'a room whose drawn floor or ceiling is not where its record puts it, or whose walls run on above its top',
             'door': 'a doorway not cut in the drawn wall, running into a wall, or coming out on no room (or another room)',
             'piece': 'a piece over no drawn floor, or outside its room', 'overlap': 'two room records sharing volume',
             'reach': 'a room no entrance reaches through doors that are cut and open, and the adapter\'s links (stairs, open deck edges)',
             'unfurnished': 'a room the record furnishes that holds no piece',
             'sparse': 'a furnished room with more floor per piece than its kind\'s target (the adapter\'s sparseTarget)'}
    for k in ORDER:
        L.append('| %s | %d | %s |' % (k, tot.get(k, 0), means[k]))
    L += ['', '## Sheets', '']
    for u, R in results:
        L.append('- **%s** (`%s`): ' % (u['name'], u['id']) + ', '.join('[%s%s](%s/%s)' % ('y %.2f' % P['y'], '' if P['real'] else ' (unrecorded)', fold(u['id']), nm) for (uu, P, nm, F) in sheets if uu is u))
    for kind in ORDER:
        F = [f for f in allf if f['kind'] == kind]
        if not F:
            continue
        L += ['', '## %s (%d)' % (kind, len(F)), '', '| sheet | code | room | x | y | z | finding |', '|---|---|---|---|---|---|---|']
        for f in F:
            L.append('| %s | %s | %s | %.1f | %.1f | %.1f | %s |' % (f['sheet'], f['code'], f.get('room') or '', f['x'], f['y'], f['z'], f['text'].replace('|', '/')))
    with open(os.path.join(out, 'FINDINGS.md'), 'w', encoding='utf-8', newline='\n') as fh:
        fh.write('\n'.join(L) + '\n')


# ---------------------------------------------------------------- K4 (FIX-PLANS.md plan 3): the tool as a nightly gate
# The real-fault kinds, counted per page: a door not cut or running into a wall, a piece over a void, a floor not where its
# record is, a room no entrance reaches, an unfurnished or a sparse room. The noisier readings (shell inside, taller, shorter,
# unclaimed volume, overlap) are reported, never gated.
GATED = {('door', 'not opened'), ('door', 'into a wall'), ('door', 'barred by decoration'), ('door', 'onto no room'), ('door', 'wrong room'), ('piece', 'over a void'),
         ('height', 'floor'), ('reach', None), ('unfurnished', None), ('sparse', None)}


def gate_counts(findings):
    """{'kind:sub': n} over the gated kinds (a kind gated whole is counted under its kind alone)."""
    c = {}
    for f in findings:
        k, sub = f.get('kind'), f.get('sub')
        if (k, sub) == ('height', 'no floor'):
            sub = 'floor'   # one count: K5's back-face floors move a pod from "no floor" to "floor", which is not a rise
        key = k + ':' + sub if (k, sub) in GATED else k if (k, None) in GATED else None
        if key:
            c[key] = c.get(key, 0) + 1
    return dict(sorted(c.items()))


def assert_budgets(out, budgets, page_key, accept=False):
    """The page's gated counts (out/findings.json) against budgets[page_key]: a count over its budget fails (exit 1), one
    under is reported (lower it: --accept). accept: write this run's counts as the page's budget. -> exit code"""
    with open(os.path.join(out, 'findings.json'), encoding='utf-8') as fh:
        got = gate_counts(json.load(fh)['findings'])
    try:
        with open(budgets, encoding='utf-8') as fh:
            B = json.load(fh)
    except (OSError, ValueError):
        B = {}
    pages = B.setdefault('pages', {})
    keys = sorted(k + ':' + sub if sub else k for k, sub in GATED)
    if accept:
        pages[page_key] = {k: got.get(k, 0) for k in keys}   # every gated kind, 0 too: a kind missing from a budget only warns
        B.setdefault('what', 'K4 (tools/asbuilt/FIX-PLANS.md plan 3): per page (its path and adapter), the gated as-built '
                     'counts of the last accepted run (tools/asbuilt/asbuilt.py --assert <this file> --accept). A count may '
                     'only fall: a run over any one fails the nightly.')
        with open(budgets, 'w', encoding='utf-8', newline='\n') as fh:
            json.dump(B, fh, indent=1, sort_keys=True)
            fh.write('\n')
        print('asbuilt: accepted %s as the budget of %s in %s' % (json.dumps(got), page_key, budgets))
        return 0
    lim = pages.get(page_key)
    if lim is None:
        print('asbuilt: FAIL no budget for %s in %s (accept a first run: --accept): %s' % (page_key, budgets, json.dumps(got)))
        return 1
    loose = sorted(k for k in keys if k not in lim)   # a kind the budget predates (sparse, in budgets seeded from older runs)
    for k in loose:
        print('asbuilt: note %s: %d, not budgeted yet (accept a run: --accept)' % (k, got.get(k, 0)))
    over = {k: (n, lim[k]) for k, n in got.items() if k in lim and n > lim[k]}
    under = {k: (got.get(k, 0), n) for k, n in lim.items() if got.get(k, 0) < n}
    for k, (n, m) in sorted(over.items()):
        print('asbuilt: FAIL %s: %d, over its budget of %d' % (k, n, m))
    for k, (n, m) in sorted(under.items()):
        print('asbuilt: note %s: %d, under its budget of %d (lower it: --accept)' % (k, n, m))
    print('asbuilt: %s %s against %s' % ('FAIL' if over else 'ok', page_key, budgets))
    return 1 if over else 0


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('page')
    ap.add_argument('--adapter', required=True)
    ap.add_argument('--out')
    ap.add_argument('--units')
    ap.add_argument('--skip-units', help='a regex: leave out the units whose id matches')
    ap.add_argument('--index-per-unit', action='store_true', help='index each unit rect (and 30 m round it) before it, not the whole page at once: a city whose index runs out of memory (Voth)')
    ap.add_argument('--no-snap', action='store_true')
    ap.add_argument('--ppm', type=float, default=12)
    ap.add_argument('--no-png', action='store_true', help='write the sheets as SVG only')
    ap.add_argument('--png-only', action='store_true', help='only redraw the PNGs of the sheets already in --out')
    ap.add_argument('--assert', dest='budgets', help='K4: a budgets JSON (tools/asbuilt/budgets.json): fail when a gated count rises over the page budget')
    ap.add_argument('--accept', action='store_true', help='with --assert: write the counts of this run as the page budget')
    ap.add_argument('--gate-only', action='store_true', help='with --assert: read findings.json in --out, open no page')
    a = ap.parse_args()
    if not (a.budgets and a.gate_only):
        asyncio.run(png_only(a) if a.png_only else run(a))
    if a.budgets:
        page = os.path.abspath(a.page)
        folder = os.path.dirname(page)
        build = os.path.dirname(folder) if os.path.basename(folder) == 'dist' else folder
        out = os.path.abspath(a.out or os.path.join(build, 'asbuilt'))
        key = os.path.relpath(page, H.ROOT).replace(os.sep, '/') + ' ' + a.adapter + (' --units ' + a.units if a.units else '') + (' --skip-units ' + a.skip_units if a.skip_units else '')
        sys.exit(assert_budgets(out, a.budgets, key, a.accept))


if __name__ == '__main__':
    main()
