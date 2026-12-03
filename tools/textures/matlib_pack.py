"""The generated library-pack fragment a build inlines (core/materials/PLAN.md, "How a build adopts the library").

    import sys; sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack
    body = matlib_pack.fragment(HERE, 'xanadu')          # KMAT.pack('xanadu', {...}) from <build>/tex/pack.json

It reads the committed tex/ files only (tools/textures/pack.py writes them from materials.json), never the library or an
image encoder, so the build stays deterministic. With no tex/pack.json the fragment registers an empty pack and the build
runs on its procedural maps. `exclude` leaves families out (Iziz's fauna sheets, which another fragment carries). A family marked `"own": true` in
materials.json (pack.py) is left out too, unless the call says `own=True`: the kit's own build.py does, a host does not.
Girder, Yuni, Mav's Refuge, Locus, Voth, Jimjam and Iziz carry their own copies of this function (written before it).

SIDECAR PACKS. A page that carries several packs (Verge, Mungo), is near the gallery's 16 MB per-file limit (Ys), or is
one of many pages of a build that would each carry the same pack (the Ancients kit, the Port: one file for all) keeps
the maps out of the HTML, in files beside it (one per pack), loaded by plain <script src> tags ahead of the page's code (so a page
opened from disk still has its textures; a script tag needs no server, unlike fetch):

    side = {}
    body = matlib_pack.fragment(HERE, 'iziz', side=side)  # KMAT.pack('iziz', KMAT_SIDE.iziz): the maps go into side
    ...
    html = matlib_pack.write_sidecar(side, html, DIST, 'verge.tex.js')   # writes dist/verge.tex.<key>.js, adds the tags

The sidecar sets window.KMAT_SIDE[key] (KMAT need not exist yet, so the pack fragment may sit in any closure). If the
file is missing, the page says so on the console and runs on its procedural maps. Publish the .tex.<key>.js files with the page."""
import base64, json, os, re, sys

_POINTER = b'version https://git-lfs'


def _refuse_pointers(tex, names):
    """Stop the build when a map it would pack is a Git LFS pointer (a checkout without `git lfs pull`): packed, it
    gives a corrupt pack and black surfaces with no error (BUGS-2026-11-15.md K3). tools/build.py's audit hook refuses
    the same read; this one also stops a plain `python3 build.py` and every host that packs another build's tex/."""
    bad = []
    for n in names:
        p = os.path.join(tex, n)
        try:
            if os.path.getsize(p) <= 1024:
                with open(p, 'rb') as fh:
                    if fh.read(len(_POINTER)) == _POINTER:
                        bad.append(p)
        except OSError:
            pass
    if bad:
        root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
        rel = os.path.relpath(os.path.abspath(tex), root).replace(os.sep, '/')
        sys.exit('matlib_pack: %d map(s) in %s are Git LFS pointers, not the files (a checkout without `git lfs pull`); '
                 'a page built from them has black surfaces:\n  %s\nRun: git lfs pull --include="%s/*"'
                 % (len(bad), rel, '\n  '.join([os.path.basename(b) for b in bad[:12]] +
                                               (['... and %d more' % (len(bad) - 12)] if len(bad) > 12 else [])), rel))


def _families(build_dir, exclude, own=False):
    tex = os.path.join(build_dir, 'tex')
    pj = os.path.join(tex, 'pack.json')
    if not os.path.isfile(pj):
        return None
    fams = json.load(open(pj, encoding='utf-8')).get('families', {})
    _refuse_pointers(tex, [n for fam in sorted(fams) if fam not in exclude and (own or not fams[fam].get('own'))
                           for n in sorted(fams[fam]['files'].values())])
    out = []
    for fam in sorted(fams):
        if fam in exclude:
            continue
        e = fams[fam]
        if e.get('own') and not own:   # a family only the kit's own page uses (pack.py `own`)
            continue
        f = {'lib': e['lib'], 'scale': e['scale'], 'metal': e['metal'], 'normalScale': e['normalScale'],
             'specular': e.get('specular', 0.5), 'breakup': e.get('breakup'),
             'tint': e['tint']['keep'], 'mean': e['tint']['mean']}
        if e.get('cell'):
            f['cell'] = e['cell']
        if e.get('base'):
            f['base'] = e['base']
        for k in ('stems', 'rise', 'plants', 'anchor', 'sheet', 'mipVariance', 'pomDepth'):
            if e.get(k) is not None:
                f[k] = e[k]
        for k, name in sorted(e['files'].items()):
            f[k] = 'data:image/webp;base64,' + base64.b64encode(open(os.path.join(tex, name), 'rb').read()).decode()
        out.append(' %s: %s' % (json.dumps(fam), json.dumps(f, sort_keys=True)))
    return '{\n' + ',\n'.join(out) + '\n}'


# PER-PAGE PACKS BY WHAT THE PAGE DRAWS (Stage 8, 2026-11-30). A station page of a kit carried every family the kit packs,
# including the ones only another station draws, and core/biome's pack guard (BIO.packUnsampled) failed it. A build's
# page-packs.json (beside its build.py; tools/textures/page_pack.py record-drawn writes it from a run of each page) keeps,
# per page, the families of each pack the page's live materials sample. A build command applies the rows of the pages it
# writes (its last run in build-inputs.json: "build.py --station kipuka"; a command writing several pages, the union of
# theirs, once all are recorded): fragment() leaves out the rest of each listed pack, and a one-page command's
# write_sidecar names the page's files after the page (its families differ from its siblings'). A pack the rows do not
# list is carried whole; a build with no page-packs.json, or a command none of whose pages is recorded, is untouched.
# --no-page-packs turns it off for one run.
_ROW = None


_DEFAULT_STATION = (r"\bSTATION\s*=\s*STATION\s+or\s+['\"]([\w-]+)['\"]", r"\bDEFAULT\s*=\s*['\"]([\w-]+)['\"]",
                    r"['\"]--station['\"]\s+in\s+(?:sys\.argv|_args)\s+else\s+['\"]([\w-]+)['\"]")


def command(argv=None, here=None):
    """This build command as build-inputs.json keys it ('build.py --station kipuka'), '--inline-packs' and '--no-page-packs'
    left out, and `--station <the build's default>` written as the plain command: the two spellings make the same page
    (crook's 'build.py --station shore' is 'build.py'), so they find the same row. The default is read from build.py
    (STATION = STATION or 'shore'; DEFAULT = 'pitfloor'; ... if '--station' in sys.argv else 'pyroduct')."""
    argv = list(sys.argv if argv is None else argv)
    args = [a for a in argv[1:] if a not in ('--inline-packs', '--no-page-packs')]
    if '--kit' in args and args.index('--kit') + 1 < len(args):   # a kit built on a host's build.py (marr on Iziz's): the kit's own command
        i = args.index('--kit')
        args = args[:i] + args[i + 2:]
    if '--station' in args and args.index('--station') + 1 < len(args):
        i = args.index('--station')
        try:
            with open(os.path.join(here or os.getcwd(), os.path.basename(argv[0])), encoding='utf-8') as fh:
                src = fh.read()
        except OSError:
            src = ''
        for pat in _DEFAULT_STATION:
            m = re.search(pat, src)
            if m:
                if m.group(1) == args[i + 1]:
                    args = args[:i] + args[i + 2:]
                break
    return ' '.join([os.path.basename(argv[0])] + args)


def build_dir():
    """The build whose page-packs.json applies: the folder build.py runs in, or the kit a host's build.py builds (--kit <dir>)."""
    a = sys.argv
    if '--kit' in a and a.index('--kit') + 1 < len(a) and os.path.isdir(a[a.index('--kit') + 1]):
        return os.path.abspath(a[a.index('--kit') + 1])
    return os.getcwd()


def page_row():
    """The page-packs.json row (mode 'drawn') of the build command this process is, or None."""
    global _ROW
    if _ROW is None:
        _ROW = False
        pf = os.path.join(build_dir(), 'page-packs.json')
        if not os.path.isfile(pf):
            # read when it exists (tools/build.py records it as an input); when it does not, the build's folder is listed, so the
            # manifest notes its absence and check_stale calls the page stale once a page-packs.json appears beside build.py
            os.listdir(build_dir())
        elif '--no-page-packs' not in sys.argv:
            me = command()
            with open(pf, encoding='utf-8') as fh:
                rows = {p: r for p, r in json.load(fh).get('pages', {}).items() if (r.get('record') or {}).get('mode') == 'drawn'}
            # the pages this command writes: the rows recorded under it, else its last run in build-inputs.json. A command that
            # writes several (Ys's, Iziz's, dambasins') carries the union of what they draw, and only once every one is recorded
            try:
                with open(os.path.join(build_dir(), 'build-inputs.json'), encoding='utf-8') as fh:
                    outs = sorted(p for p in ((json.load(fh).get('runs', {}).get(me) or {}).get('outputs') or {})
                                  if p.endswith('.html') and '/dist/' in p)
            except (OSError, ValueError):
                outs = []
            # both: a page recorded under its own command ('build.py --target roketstad') is still this command's when it writes it
            # too (Highlands' plain build.py writes highlands.html and roketstad.html: Stage 8, 2026-12-01, roketstad carried all
            # 61 nhighlands families after the consolidated rebuild, since only highlands.html's row was read)
            got = sorted(set(p for p, r in rows.items() if r['record'].get('command') == me) | set(p for p in outs if p in rows))
            lack = [p for p in outs if p not in rows]
            if got and lack:
                sys.exit('matlib_pack: this command writes %s, but page-packs.json records only %s: record the rest too '
                         '(python3 tools/textures/page_pack.py record-drawn <page>) or remove the rows'
                         % (', '.join(outs), ', '.join(got)))
            if got:   # a pack is cut only where every page that carries it lists it (one carrying it with no list keeps it whole)
                packs = {}
                for k in sorted({k for p in got for k in (rows[p].get('packs') or {})}):
                    bear = [p for p in got if k in (rows[p].get('packs') or {}) or 'carried' not in rows[p]['record']
                            or rows[p]['record']['carried'].get(k, 0) > 0]
                    if all(k in (rows[p].get('packs') or {}) for p in bear):
                        packs[k] = sorted(set().union(*(rows[p]['packs'][k] for p in bear)))
                _ROW = {'packs': packs, 'page': got[0] if len(got) == 1 else None, 'pages': got,
                        'rows': {p: rows[p] for p in got}, 'root': os.path.dirname(os.path.dirname(build_dir()))}
    return _ROW or None


def page_exclude(build_dir, key):
    """The families of pack `key` (build_dir/tex/pack.json) this page leaves out by its row: () when none applies. A
    kept family the pack no longer has is said and passed over (a family dropped from materials.json, as swlowlands' rock)."""
    row = page_row()
    keep = row and (row.get('packs') or {}).get(key)
    if keep is None or not row:
        return ()
    pj = os.path.join(build_dir, 'tex', 'pack.json')
    fams = sorted(json.load(open(pj, encoding='utf-8')).get('families', {})) if os.path.isfile(pj) else []
    stale = sorted(set(keep) - set(fams))
    if stale:
        print('matlib_pack: page-packs.json keeps %s of pack %s for %s, which tex/pack.json no longer has (passed over; '
              'record-drawn the page again to tidy the row)' % (', '.join(stale), key, ', '.join(row['pages'])))
    row.setdefault('_applied', {})[key] = (len(set(keep) & set(fams)), len(fams))
    return tuple(f for f in fams if f not in keep)


def loader(key):
    """The inline half of a sidecar pack: register KMAT_SIDE[key] (a build with its own pack writer puts its '{...}'
    body in side[key] itself and inlines this)."""
    return ('/* ============================== LIBRARY PACK (generated, sidecar) ==============================\n'
            '   The maps are in the page\'s .tex.<key>.js beside it (tools/textures/matlib_pack.py write_sidecar). Do not edit. */\n'
            "KMAT.pack('%s', (typeof KMAT_SIDE !== 'undefined' && KMAT_SIDE[%s]) || "
            "(console.warn('KMAT: the %s maps are missing (the page\\'s .tex.%s.js did not load): procedural maps'), {}));\n"
            % (key, json.dumps(key), key, key))


def fragment(build_dir, key, exclude=(), side=None, own=False):
    exclude = tuple(exclude) + page_exclude(build_dir, key)
    body = _families(build_dir, exclude, own)
    if body is None:
        return "/* no tex/pack.json: %s runs on its procedural textures */\nKMAT.pack('%s', {});\n" % (key, key)
    if side is not None:
        side[key] = body
        return loader(key)
    return ('/* ============================== LIBRARY PACK (generated) ==============================\n'
            '   build.py writes this from tex/ (tools/textures/pack.py from materials.json). Do not edit. */\n'
            "KMAT.pack('%s', " % key + body + ');\n')


PART_LIMIT = 15000000   # bytes a sidecar file holds at most: an artifact takes no text file over 16 MiB (the gallery)


def _split(body):
    """A pack body ('{\n "fam": {...},\n "fam": {...}\n}') as one body, or several of whole families each under
    PART_LIMIT, in order."""
    if len(body) <= PART_LIMIT or not body.startswith('{\n') or not body.endswith('\n}'):
        return [body]
    import re
    parts, cur = [], []
    for e in re.split(r',\n(?= ")', body[2:-2]):
        if cur and sum(len(x) + 2 for x in cur) + len(e) > PART_LIMIT - 8:
            parts.append(cur); cur = []
        cur.append(e)
    parts.append(cur)
    return ['{\n' + ',\n'.join(p) + '\n}' for p in parts]


def _open_w(p, tries=20):
    """open p for writing; on Windows a file just written (a shared sidecar every target of a build rewrites) can be held a
    moment by a scanner and the open fails with Errno 22: wait and try again"""
    import time
    for i in range(tries):
        try:
            return open(p, 'w', encoding='utf-8', newline='\n')
        except OSError as e:
            if e.errno != 22 or i == tries - 1:
                raise
            time.sleep(0.25 * (i + 1))


_TITLE = re.compile(r'<title>(.*?)</title>', re.S)


def which_page(html, row):
    """Which of the command's recorded pages `html` is: the one whose <title> (the row's record.title, else the page on disk)
    is html's and no other's. None when it cannot be told."""
    m = _TITLE.search(html)
    if not m:
        return None
    t, hits = m.group(1).strip(), []
    for p in row['pages']:
        pt = (row['rows'][p].get('record') or {}).get('title')
        if pt is None:
            try:
                with open(os.path.join(row['root'], *p.split('/')), encoding='utf-8', errors='replace') as fh:
                    pm = _TITLE.search(fh.read(65536))
                pt = pm.group(1).strip() if pm else None
            except OSError:
                pt = None
        if pt == t:
            hits.append(p)
    return hits[0] if len(hits) == 1 else None


def cut_body(body, keep):
    """A pack body ('{\\n "fam": {...},\\n "fam": {...}\\n}') with only the families in `keep`, each entry's bytes as they were."""
    if not body.startswith('{\n') or not body.endswith('\n}'):
        return body
    parts = [e for e in re.split(r',\n(?= ")', body[2:-2]) if e.strip()]
    keep = set(keep)
    return '{\n' + ',\n'.join(e for e in parts if json.loads(e.split(': ', 1)[0]) in keep) + '\n}'


def write_sidecar(side, html, dist_dir, name, prune=True):
    """Write the packs fragment() collected in `side` beside the page, one file per pack (name 'verge.tex.js' gives
    verge.tex.iziz.js, verge.tex.locus.js, ...; a pack over PART_LIMIT is split by family into verge.tex.<key>-2.js and on,
    so no file passes the gallery's 16 MB a file), and return html with a
    <script src> for each ahead of its first script. Stale files of the same name from an earlier build are removed
    (prune=False keeps them: several pages of one build that share the files, as Ys's targets do).
    With nothing collected, writes nothing and returns html unchanged."""
    if not side:
        return html
    row = page_row()
    if row and not row.get('page') and set(row.get('_applied', {})) & set(side):
        # one command writing several pages (Iziz's, Ys's, marr's) packed the union of their rows: the page this html is
        # (its <title> against each recorded page's) takes its own cut of each listed pack, in its own files, so every
        # page carries only what it draws. A page that cannot be told keeps the union under the name passed
        page = which_page(html, row)
        if page:
            mine = (row['rows'][page].get('packs') or {})
            side = {k: (cut_body(b, mine[k]) if k in mine and k in row['_applied'] else b) for k, b in side.items()}
            name, prune = os.path.splitext(os.path.basename(page))[0] + '.tex.js', False
    elif row and row.get('page') and set(row.get('_applied', {})) & set(side):
        # a per-page pack under a name its siblings also load (a station's throne.tex.js): the page's own files. A build
        # whose stations share the main page's files records every page, so no sibling still loads the main page's cut
        own = os.path.splitext(os.path.basename(row['page']))[0] + '.tex.js'
        if name != own:
            name, prune = own, True
    elif not row and '--no-page-packs' not in sys.argv:
        # a page with no row writing the files a recorded sibling cuts to what it draws (the main page's throne.tex.js):
        # whichever built last would win, so stop
        pf = os.path.join(build_dir(), 'page-packs.json')
        if os.path.isfile(pf):
            with open(pf, encoding='utf-8') as fh:
                rows = json.load(fh).get('pages', {})
            # the same file, not only the same name (a kit built on Iziz's build.py writes its own dist/iziz.tex.js); a build
            # folder sits two below the repo's root (biomes/<kit>, settlements/<town>), as the rows' paths count from it
            root = os.path.dirname(os.path.dirname(build_dir()))
            mine = os.path.normcase(os.path.abspath(os.path.join(dist_dir, name)))
            clash = sorted(p for p, r in rows.items() if (r.get('record') or {}).get('mode') == 'drawn'
                           and os.path.normcase(os.path.join(root, *(os.path.splitext(p)[0] + '.tex.js').split('/'))) == mine)
            if clash:
                sys.exit('matlib_pack: this command has no row in page-packs.json but writes %s, which %s cuts to what it '
                         'draws: record its page too (python3 tools/textures/page_pack.py record-drawn <page>)' % (name, clash[0]))
    os.makedirs(dist_dir, exist_ok=True)
    stem = name.rsplit('.js', 1)[0]
    split = {key: _split(side[key]) for key in sorted(side)}
    keep = {('%s.%s.js' % (stem, k)) if n == 0 else ('%s.%s-%d.js' % (stem, k, n + 1)) for k, ps in split.items() for n in range(len(ps))}
    # a file this build writes again is overwritten in place, never deleted first: on Windows a just-deleted file can stay
    # "delete pending" while an indexer or scanner holds it, and reopening its name then fails (Errno 22); only stale ones go
    for f in os.listdir(dist_dir) if prune else ():
        if (f == name or (f.startswith(stem + '.') and f.endswith('.js'))) and f not in keep:
            os.remove(os.path.join(dist_dir, f))
    tags = []
    for key in sorted(side):
        parts = split[key]
        for n, body in enumerate(parts):
            fn = '%s.%s.js' % (stem, key) if n == 0 else '%s.%s-%d.js' % (stem, key, n + 1)
            with _open_w(os.path.join(dist_dir, fn)) as fh:
                fh.write('/* GENERATED by tools/textures/matlib_pack.py: the %s library pack for %s (KMAT_SIDE). Do not edit. */\n'
                         'var KMAT_SIDE = window.KMAT_SIDE = window.KMAT_SIDE || {};\n' % (key, stem.rsplit('.tex', 1)[0]))
                if len(parts) == 1:
                    fh.write('KMAT_SIDE[%s] = %s;\n' % (json.dumps(key), body))
                else:   # one of several files: each adds its families
                    fh.write('KMAT_SIDE[%s] = Object.assign(KMAT_SIDE[%s] || {}, %s);\n' % (json.dumps(key), json.dumps(key), body))
            tags.append('<script src="%s"></script>\n' % fn)
    i = html.find('<script')
    if i < 0:
        raise SystemExit('matlib_pack.write_sidecar: the page has no <script> to load %s ahead of' % name)
    return html[:i] + ''.join(tags) + html[i:]
