#!/usr/bin/env python3
"""Per-page packs by what the page draws (tools/textures/matlib_pack.py page_row / page_exclude / write_sidecar; rows
from tools/textures/page_pack.py record-drawn), on a made-up build in a temporary folder:
  - the build command a row names gets only the families its page draws; the families it leaves out are gone from the
    fragment, and a pack the row does not list is carried whole;
  - its sidecars go by the page's name when the build passed its siblings' shared name (the Throne's throne.tex.js),
    and keep the name when it is the page's own (a per-page build);
  - negatives: another command (a station with no row), --no-page-packs, and a row in Xanadu's own mode leave the pack
    whole; a row keeping a family the pack no longer has stops the build;
  - page_pack.check accepts a drawn row and still refuses one that lacks what it drew.

    python3 tools/tests/test_page_drawn.py
"""
import importlib, json, os, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
import matlib_pack  # noqa: E402
import page_pack  # noqa: E402

checks = []


def ok(name, cond, got=None):
    checks.append((name + ('' if cond or got is None else '  (got %r)' % (got,)), bool(cond)))


def put(p, data):
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, 'wb') as fh:
        fh.write(data)


def run(build, argv, title=None):
    """matlib_pack as the build command `argv` sees it, from the build folder, writing a page titled `title`: (fragment body,
    sidecar files written, the page's html)."""
    mp = importlib.reload(matlib_pack)
    cwd, av = os.getcwd(), sys.argv
    os.chdir(build)
    sys.argv = argv
    try:
        side = {}
        mp.fragment(build, 'kit', side=side)
        mp.fragment(os.path.join(build, 'other'), 'other', side=side)
        dist = os.path.join(build, 'dist')
        before = set(os.listdir(dist)) if os.path.isdir(dist) else set()
        page = '<html>' + ('<title>%s</title>' % title if title else '') + '<script>x</script></html>'
        html = mp.write_sidecar(side, page, dist, 'kit.tex.js', prune=False)
        return side, sorted(set(os.listdir(dist)) - before), html
    finally:
        os.chdir(cwd)
        sys.argv = av


with tempfile.TemporaryDirectory() as tmp:
    b = os.path.join(tmp, 'biomes', 'kit')
    for d, fams in ((b, ('bark', 'leaf', 'ground')), (os.path.join(b, 'other'), ('fern',))):
        pack = {'families': {f: {'lib': 'x.' + f, 'scale': [1, 1], 'metal': 0, 'normalScale': 1, 'tint': {'keep': 0, 'mean': .5},
                                 'files': {'map': f + '.webp'}} for f in fams}}
        put(os.path.join(d, 'tex', 'pack.json'), json.dumps(pack).encode())
        for f in fams:
            put(os.path.join(d, 'tex', f + '.webp'), b'RIFF' + f.encode() * 400)
    rows = {'pages': {'biomes/kit/dist/kit-st.html': {'packs': {'kit': ['bark']}, 'record': {
        'mode': 'drawn', 'command': 'build.py --station st', 'drawn': {'kit': ['bark']}}}}}
    put(os.path.join(b, 'page-packs.json'), json.dumps(rows).encode())

    side, files, html = run(b, ['build.py', '--station', 'st'])
    ok('the station with a row carries only the family its page draws', '"bark"' in side['kit'] and '"leaf"' not in side['kit'] and '"ground"' not in side['kit'])
    ok('...a pack its row does not list is carried whole', '"fern"' in side['other'])
    ok('...and its sidecars go by the page\'s name, not the shared kit.tex.js', files == ['kit-st.tex.kit.js', 'kit-st.tex.other.js'] and 'kit-st.tex.kit.js' in html, files)

    side, files, _ = run(b, ['build.py', '--station', 'other'])
    ok('negative: a station with no row carries the whole pack under the shared name', '"leaf"' in side['kit'] and files == ['kit.tex.kit.js', 'kit.tex.other.js'], files)
    side, _, _ = run(b, ['build.py', '--station', 'st', '--no-page-packs'])
    ok('negative: --no-page-packs carries the whole pack', '"leaf"' in side['kit'] and '"ground"' in side['kit'])

    own = {'pages': {'biomes/kit/dist/kit.html': {'packs': {'kit': ['leaf']}, 'record': {'mode': 'drawn', 'command': 'build.py', 'drawn': {'kit': ['leaf']}}}}}
    put(os.path.join(b, 'page-packs.json'), json.dumps(own).encode())
    side, files, html = run(b, ['build.py'])
    body = open(os.path.join(b, 'dist', 'kit.tex.kit.js'), encoding='utf-8').read()
    ok('a page whose sidecar name is its own keeps it (a per-page build: no rename), cut to what it draws',
       '"leaf"' in body and '"bark"' not in body and 'kit.tex.kit.js' in html and not files, files)

    try:
        run(b, ['build.py', '--station', 'other'])
        stopped = False
    except SystemExit as e:
        stopped = 'record its page' in str(e)
    ok('negative: a station with no row writing the shared files the main page now cuts stops the build', stopped)

    xa = {'pages': {'biomes/kit/dist/kit-st.html': {'packs': {'kit': ['bark']}, 'record': {'decoded': {'kit': ['bark']}, 'command': 'build.py --station st'}}}}
    put(os.path.join(b, 'page-packs.json'), json.dumps(xa).encode())
    side, _, _ = run(b, ['build.py', '--station', 'st'])
    ok('negative: a row in Xanadu\'s decoded mode is not applied here (page_pack.Page reads those)', '"leaf"' in side['kit'])

    stale = {'pages': {'biomes/kit/dist/kit-st.html': {'packs': {'kit': ['bark', 'gone']}, 'record': {'mode': 'drawn', 'command': 'build.py --station st', 'drawn': {'kit': ['bark']}}}}}
    put(os.path.join(b, 'page-packs.json'), json.dumps(stale).encode())
    side, _, _ = run(b, ['build.py', '--station', 'st'])
    ok('a row keeping a family the pack no longer has (a family dropped from materials.json) is passed over, the rest still cut',
       '"bark"' in side['kit'] and '"leaf"' not in side['kit'])

    # the default station's two spellings (crook's 'build.py --station shore' is 'build.py'): the build.py names its default
    put(os.path.join(b, 'build.py'), b"STATION = STATION or 'shore'\n")
    put(os.path.join(b, 'page-packs.json'), json.dumps({'pages': {'biomes/kit/dist/kit.html': {'packs': {'kit': ['leaf']}, 'record': {
        'mode': 'drawn', 'command': 'build.py', 'drawn': {'kit': ['leaf']}}}}}).encode())
    a, _, _ = run(b, ['build.py'])
    s, _, _ = run(b, ['build.py', '--station', 'shore'])
    ok('`--station <default>` finds the plain command\'s row: both spellings write the same pack', a['kit'] == s['kit'] and '"bark"' not in s['kit'])
    try:
        run(b, ['build.py', '--station', 'cove'])
        nomatch = False
    except SystemExit as e:   # no row of its own, writing the shared files the default page cuts
        nomatch = 'has no row' in str(e)
    ok('negative: another station\'s spelling finds no row (and stops before writing the files the default page cuts)', nomatch)
    ok('negative: with no default in build.py, `--station shore` stays its own command', matlib_pack.command(['build.py', '--station', 'shore'], tmp) == 'build.py --station shore')
    os.remove(os.path.join(b, 'build.py'))

    # one command writing two pages (Ys's, Iziz's): the union of their rows, once both are recorded (build-inputs.json says what it writes)
    put(os.path.join(b, 'build-inputs.json'), json.dumps({'runs': {'build.py': {'outputs': {
        'biomes/kit/dist/kit.html': 'x', 'biomes/kit/dist/kit-b.html': 'y', 'biomes/kit/dist/kit.tex.kit.js': 'z'}}}}).encode())
    rw = lambda keep: {'packs': {'kit': keep}, 'record': {'mode': 'drawn', 'command': 'build.py', 'drawn': {'kit': keep}}}
    put(os.path.join(b, 'page-packs.json'), json.dumps({'pages': {'biomes/kit/dist/kit.html': rw(['bark']), 'biomes/kit/dist/kit-b.html': rw(['leaf'])}}).encode())
    side, files, html = run(b, ['build.py'])
    ok('a command writing two pages carries the union of what they draw, under the name it passed',
       '"bark"' in side['kit'] and '"leaf"' in side['kit'] and '"ground"' not in side['kit'] and 'kit.tex.kit.js' in html, files)
    # ...and each page told by its <title> takes its own cut, in its own files (marr and marr-kit, Iziz's seven, Ys's three)
    rt = lambda keep, t: dict(rw(keep), record=dict(rw(keep)['record'], title=t, carried={'kit': 3}))
    put(os.path.join(b, 'page-packs.json'), json.dumps({'pages': {'biomes/kit/dist/kit.html': rt(['bark'], 'Kit A'),
                                                                  'biomes/kit/dist/kit-b.html': rt(['leaf'], 'Kit B')}}).encode())
    rd = lambda f: open(os.path.join(b, 'dist', f), encoding='utf-8').read()
    _, _, ha = run(b, ['build.py'], 'Kit A')
    _, _, hb = run(b, ['build.py'], 'Kit B')
    ka, kb = rd('kit.tex.kit.js'), rd('kit-b.tex.kit.js')
    ok('a command writing two pages gives each, told by its <title>, its own cut in its own files',
       '"bark"' in ka and '"leaf"' not in ka and '"leaf"' in kb and '"bark"' not in kb and 'kit-b.tex.kit.js' in hb and 'kit.tex.kit.js' in ha)
    _, _, hn = run(b, ['build.py'], 'Kit C')
    ok('negative: a page no row\'s title names keeps the union under the name passed', 'kit.tex.kit.js' in hn and '"leaf"' in rd('kit.tex.kit.js') and '"bark"' in rd('kit.tex.kit.js'))
    k2 = {'pages': {'biomes/kit/dist/kit.html': rt(['bark'], 'Kit A'), 'biomes/kit/dist/kit-b.html': dict(rt(['leaf'], 'Kit B'), packs={},
          record=dict(rt(['leaf'], 'Kit B')['record'], carried={}))}}
    put(os.path.join(b, 'page-packs.json'), json.dumps(k2).encode())
    s2, _, _ = run(b, ['build.py'], 'Kit A')
    ok('a page that does not carry a pack does not hold its sibling\'s cut whole', '"leaf"' not in s2['kit'] and '"bark"' in s2['kit'])
    put(os.path.join(b, 'page-packs.json'), json.dumps({'pages': {'biomes/kit/dist/kit.html': rw(['bark'])}}).encode())
    try:
        run(b, ['build.py'])
        stopped = False
    except SystemExit as e:
        stopped = 'record the rest' in str(e)
    ok('negative: ...one of its pages recorded and not the other stops the build', stopped)

ent = {'packs': {'kit': ['bark']}, 'record': {'mode': 'drawn', 'drawn': {'kit': ['bark']}}}
ok('page_pack.check takes a drawn row as its record', page_pack.check(ent, 'kit', ['bark', 'leaf'], set()) == [])
bad = {'packs': {'kit': ['bark']}, 'record': {'mode': 'drawn', 'drawn': {'kit': ['bark', 'leaf']}}}
ok('negative: ...and refuses one that keeps less than it drew', any('leaf' in e for e in page_pack.check(bad, 'kit', ['bark', 'leaf'], set())))

fails = [n for n, c in checks if not c]
for n, c in checks:
    print(('PASS  ' if c else 'FAIL  ') + n)
print('%d of %d passed' % (len(checks) - len(fails), len(checks)))
sys.exit(1 if fails else 0)
