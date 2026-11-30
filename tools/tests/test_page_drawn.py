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


def run(build, argv, row=None):
    """matlib_pack as the build command `argv` sees it, from the build folder: (fragment body, sidecar files written)."""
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
        html = mp.write_sidecar(side, '<html><script>x</script></html>', dist, 'kit.tex.js', prune=False)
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
    try:
        run(b, ['build.py', '--station', 'st'])
        stopped = False
    except SystemExit as e:
        stopped = 'gone' in str(e)
    ok('negative: a row keeping a family the pack no longer has stops the build', stopped)

ent = {'packs': {'kit': ['bark']}, 'record': {'mode': 'drawn', 'drawn': {'kit': ['bark']}}}
ok('page_pack.check takes a drawn row as its record', page_pack.check(ent, 'kit', ['bark', 'leaf'], set()) == [])
bad = {'packs': {'kit': ['bark']}, 'record': {'mode': 'drawn', 'drawn': {'kit': ['bark', 'leaf']}}}
ok('negative: ...and refuses one that keeps less than it drew', any('leaf' in e for e in page_pack.check(bad, 'kit', ['bark', 'leaf'], set())))

fails = [n for n, c in checks if not c]
for n, c in checks:
    print(('PASS  ' if c else 'FAIL  ') + n)
print('%d of %d passed' % (len(checks) - len(fails), len(checks)))
sys.exit(1 if fails else 0)
