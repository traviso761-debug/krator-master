#!/usr/bin/env python3
"""A 2-second preflight for a checkout or worktree (HANDOFF-SKILLS-AND-EFFICIENCY-2026-12-12.md E4): the five things that
cost sessions hours of false bug-chasing, checked before anything is built or verified.

    python tools/doctor_worktree.py                                   # this checkout
    python tools/doctor_worktree.py biomes/rift                       # LFS check scoped to what that build reads
    python tools/doctor_worktree.py godot/xanadu_open.tscn            # LFS check scoped to godot/
    python tools/doctor_worktree.py C:/path/to/other/checkout         # another checkout (its root)
    python tools/doctor_worktree.py --fix --donor C:/Users/travi/Documents/krator-godot-exe --dry-run   # what it would link
    python tools/doctor_worktree.py --fix --donor C:/Users/travi/Documents/krator-godot-exe             # hard-link them
    python tools/doctor_worktree.py --crlf-safe | git checkout --pathspec-from-file=-   # LF again where only EOLs drifted
    python tools/doctor_worktree.py --deep                            # also every pieces/ file the kit*.json name (~13 s)
    python tools/doctor_worktree.py --self-test [DIR]                 # builds a throwaway repo and donor in DIR (or a temp dir)

Checks, one line per finding, then a summary line; exit 1 when anything is wrong, 0 when nothing is:
  disk    free space on the checkout's drive (C: here) under 20 GB.
  crlf    a tracked file whose .gitattributes says eol=lf (`* text=auto eol=lf`) but whose working copy has CRLF
          (`git ls-files --eol` says i/lf w/crlf). git status hides it (it compares after normalising), but node tests,
          hash baselines and Godot read the bytes. Found without reading the tree: a file is a candidate only when its
          working size (the index's cached stat, or a fresh lstat for the stat-dirty files `git diff-files` lists)
          differs from its blob size; only candidates are read.
  lfs     a Git LFS pointer stub (a ~130-byte `version https://git-lfs...` file) where a build reads the real file:
          tex/ folders, core/materials/, dist/ (and godot/ for a Godot scene). With a build folder, the scope is that
          build's tex/ and dist/ plus every input its build-inputs.json recorded (tools/lfs_needs.py does the full job,
          `build.py --list-sources` included, but is slower). Prints the one `git lfs pull --include=...` that fixes it.
  kits    the gitignored Godot kit packs: every kit in godot/data/kits/kits-manifest.json has <kit>.glb AND
          <kit>.glb.json, no pack is half a pair, none is an LFS stub (the `*_kit_tris = 0` symptom).
  pieces  godot/data/characters/pieces/ (gitignored, ~80 MB, tools/sync_core.py) is present, with a non-empty folder for
          every body that has a godot/data/characters/<body>/kit.json, and props/ when props.json is there.
          `--deep` also reads every kit*.json and checks each `pieces/...` file they name (slow: ~13 s).

--fix --donor <checkout> hard-links (os.link, zero extra disk; the donor must be on the same volume) every missing kit pack
and every pieces/ file the donor has and this checkout lacks. It never overwrites a file; a kit pack that is half present
is left alone and reported. --dry-run prints what it would link. LFS stubs and CRLF are only reported, with the fix.
"""
import json, os, re, shutil, struct, subprocess, sys, time

MIN_FREE_GB = 20
LFS_HEAD = b'version https://git-lfs'
SCOPE_DEFAULT = re.compile(r'(^|/)tex/|^core/materials/|^godot/')
BODY_SKIP = {'pieces', 'heroes', 'clip-packs'}


# ---------------------------------------------------------------- git and the index

def git(root, *args, binary=False):
    r = subprocess.run(['git', '-C', root, '-c', 'core.quotepath=off'] + list(args), capture_output=True)
    if r.returncode != 0:
        raise RuntimeError('git %s: %s' % (' '.join(args[:2]), r.stderr.decode('utf-8', 'replace').strip()))
    return r.stdout if binary else r.stdout.decode('utf-8', 'replace')


def start(root, *args):
    return subprocess.Popen(['git', '-C', root, '-c', 'core.quotepath=off'] + list(args), stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE)


def finish(p):
    out, err = p.communicate()
    if p.returncode != 0:
        raise RuntimeError('git: %s' % err.decode('utf-8', 'replace').strip())
    return out


def index_sizes(path):
    """{path: cached working-tree size} from the index file (versions 2-4), or None when it cannot be read."""
    try:
        with open(path, 'rb') as fh:
            b = fh.read()
    except OSError:
        return None
    if b[:4] != b'DIRC':
        return None
    ver, n = struct.unpack('>II', b[4:12])
    if ver not in (2, 3, 4):
        return None
    out, i, prev = {}, 12, b''
    try:
        for _ in range(n):
            mode, = struct.unpack('>I', b[i + 24:i + 28])
            size, = struct.unpack('>I', b[i + 36:i + 40])
            flags, = struct.unpack('>H', b[i + 60:i + 62])
            j = i + 62 + (2 if ver >= 3 and flags & 0x4000 else 0)
            if ver == 4:
                c = b[j]
                j += 1
                strip = c & 127
                while c & 128:
                    c = b[j]
                    j += 1
                    strip = ((strip + 1) << 7) + (c & 127)
                e = b.index(b'\0', j)
                name = prev[:len(prev) - strip] + b[j:e]
                prev, i = name, e + 1
            else:
                e = b.index(b'\0', j)
                name = b[j:e]
                i += ((j - i) + len(name) + 8) & ~7
            if mode >> 12 == 0b1000:   # regular files only (no symlinks, no submodules)
                out[name.decode('utf-8', 'replace')] = size
    except (struct.error, IndexError, ValueError):
        return None
    return out


def tracked(root):
    """[(path, blob size, eolattr)], {path: working size}: three git calls run at once, plus the index."""
    p_ls = start(root, 'ls-files', '-z', '--format=%(objectsize) %(eolattr)|%(path)')
    p_df = start(root, 'diff-files', '--name-only', '-z')
    p_ix = start(root, 'rev-parse', '--git-path', 'index')
    ix = finish(p_ix).decode('utf-8', 'replace').strip()
    sizes = index_sizes(ix if os.path.isabs(ix) else os.path.join(root, ix))
    ents = []
    for rec in finish(p_ls).split(b'\0'):
        if not rec:
            continue
        head, _, path = rec.partition(b'|')
        sz, _, attr = head.partition(b' ')
        ents.append((path.decode('utf-8', 'replace'), int(sz) if sz.isdigit() else -1, attr.decode('ascii', 'replace')))
    dirty = [p.decode('utf-8', 'replace') for p in finish(p_df).split(b'\0') if p]
    if sizes is None:   # an index this cannot parse: stat everything (slower, still right)
        sizes = {}
        dirty = [p for p, _, _ in ents]
    for p in dirty:
        try:
            sizes[p] = os.lstat(os.path.join(root, p)).st_size
        except OSError:
            sizes.pop(p, None)   # deleted in the working tree
    return ents, sizes


# ---------------------------------------------------------------- checks

class Report:
    def __init__(self, quiet=False):
        self.lines, self.counts, self.quiet = [], {}, quiet

    def add(self, check, text):
        self.counts[check] = self.counts.get(check, 0) + 1
        self.lines.append('%-7s %s' % (check, text))
        if not self.quiet:
            print(self.lines[-1])

    def note(self, text):
        if not self.quiet:
            print('        ' + text)


def check_disk(root, R):
    drive = os.path.splitdrive(os.path.abspath(root))[0] or os.path.abspath(root)
    try:
        free = shutil.disk_usage((drive + os.sep) if drive.endswith(':') else drive).free / 2 ** 30   # GB as Windows shows it
    except OSError:
        return
    if free < MIN_FREE_GB:
        R.add('disk', '%s has %.1f GB free (under %d GB): builds, Godot imports and LFS pulls fail half-way'
              % (drive, free, MIN_FREE_GB))
    return free


def check_crlf(root, ents, sizes, R):
    """(drifted paths, the ones among them that differ from git only in line endings)"""
    def lf_attr(a):
        return 'eol=lf' in a and '-text' not in a
    cand = [p for p, bsz, a in ents if lf_attr(a) and bsz >= 0 and p in sizes and sizes[p] != bsz]
    hits = []
    for p in cand:
        try:
            with open(os.path.join(root, p), 'rb') as fh:
                if b'\r\n' in fh.read():
                    hits.append(p)
        except OSError:
            pass
    if not hits:
        return [], []
    eol = {}
    for k in range(0, len(hits), 200):
        for line in git(root, 'ls-files', '--eol', '-z', '--', *hits[k:k + 200]).split('\0'):
            if line:
                info, _, path = line.partition('\t')
                eol[path] = ' '.join(info.split()[:2])
    drift = [p for p in hits if eol.get(p, '').startswith('i/lf') and ('w/crlf' in eol[p] or 'w/mixed' in eol[p])]
    if not drift:
        return [], []
    real = set()   # files with a change beyond line endings (git diff normalises, so EOL-only drift shows no diff)
    for k in range(0, len(drift), 200):
        real.update(p for p in git(root, 'diff', '--name-only', '-z', '--', *drift[k:k + 200]).split('\0') if p)
    for p in drift:
        R.add('crlf', '%s (%s)%s' % (p, eol[p], ', also really edited' if p in real else ''))
    safe = [p for p in drift if p not in real]
    if safe:
        R.note('fix: %d of them differ from git only in line endings; rewrite those with LF (nothing is lost):' % len(safe))
        R.note('     python tools/doctor_worktree.py --crlf-safe | git checkout --pathspec-from-file=-')
    if len(safe) < len(drift):
        R.note('     the %d also really edited: convert to LF in the editor (a checkout would lose the edit)' % (len(drift) - len(safe)))
    return drift, safe


def build_scope(root, target):
    """(predicate over repo paths, label) for the LFS check."""
    if not target:
        return (lambda p: bool(SCOPE_DEFAULT.search(p))), 'godot/, tex/, core/materials/ (dist/ stays pointers per .lfsconfig)'
    rel = os.path.relpath(os.path.abspath(target), root).replace(os.sep, '/')
    if rel == '.':
        return (lambda p: bool(SCOPE_DEFAULT.search(p))), 'godot/, tex/, core/materials/ (dist/ stays pointers per .lfsconfig)'
    if rel.startswith('godot/') or rel == 'godot' or rel.endswith(('.tscn', '.gd')):
        return (lambda p: p.startswith('godot/') or p.startswith('core/materials/')), 'godot/ (a Godot scene), core/materials/'
    d = rel if os.path.isdir(os.path.join(root, rel)) else os.path.dirname(rel)
    want = set()
    man = os.path.join(root, d, 'build-inputs.json')
    if os.path.isfile(man):
        try:
            with open(man, encoding='utf-8') as fh:
                for run in json.load(fh).get('runs', {}).values():
                    want.update(run.get('inputs', {}))
        except (OSError, ValueError, AttributeError):
            pass
    own = re.compile(r'^%s/(.*/)?(tex|dist)/' % re.escape(d))
    label = '%s tex/ and dist/%s' % (d, ' plus its build-inputs.json inputs (%d)' % len(want) if want else
                                      ' (no build-inputs.json: run tools/lfs_needs.py %s for the full list)' % d)
    return (lambda p: p in want or bool(own.match(p))), label


def check_lfs(root, ents, sizes, scope, label, R):
    stubs = []
    for p, bsz, a in ents:
        if 0 < bsz < 1024 and '-text' in a and sizes.get(p) == bsz and scope(p):
            try:
                with open(os.path.join(root, p), 'rb') as fh:
                    if fh.read(len(LFS_HEAD)) == LFS_HEAD:
                        stubs.append(p)
            except OSError:
                pass
    if not stubs:
        return 0
    by_dir = {}
    for p in stubs:
        by_dir.setdefault(p.rsplit('/', 1)[0] if '/' in p else '.', []).append(p)
    for d in sorted(by_dir):
        fs = by_dir[d]
        R.add('lfs', '%s/: %d LFS pointer stub%s (%s%s)' % (d, len(fs), '' if len(fs) == 1 else 's',
                                                           ', '.join(f.rsplit('/', 1)[-1] for f in fs[:3]), ', ...' if len(fs) > 3 else ''))
    pats = sorted(d + '/*' for d in by_dir)
    if len(pats) > 40:   # too many folders: keep the top two levels and the folder's own name (godot/data/**/tex/*)
        pats = sorted({('/'.join(d.split('/')[:2]) + '/**/' + d.rsplit('/', 1)[-1] + '/*') if d.count('/') > 1 else d + '/*'
                       for d in by_dir})
    R.note('scope: %s' % label)
    R.note('fix: git lfs pull --include="%s" --exclude=""' % ','.join(pats))
    return len(stubs)


def ls(d):
    try:
        with os.scandir(d) as it:
            return {e.name: e for e in it}
    except OSError:
        return None


def is_stub(path):
    try:
        if os.path.getsize(path) > 1024:
            return False
        with open(path, 'rb') as fh:
            return fh.read(len(LFS_HEAD)) == LFS_HEAD
    except OSError:
        return False


def check_kits(root, R):
    kdir = os.path.join(root, 'godot', 'data', 'kits')
    man = os.path.join(kdir, 'kits-manifest.json')
    if not os.path.isfile(man):
        return 0, []
    try:
        with open(man, encoding='utf-8') as fh:
            want = set(json.load(fh).get('kits', {}))
    except (OSError, ValueError):
        R.add('kits', 'godot/data/kits/kits-manifest.json does not parse')
        return 1, []
    have = ls(kdir) or {}
    glbs = {n[:-4] for n in have if n.endswith('.glb')}
    jsons = {n[:-9] for n in have if n.endswith('.glb.json')}
    n, links = 0, []
    missing = sorted(k for k in want if k not in glbs and k not in jsons)
    if missing:
        R.add('kits', '%d of %d kit packs missing from godot/data/kits/ (gitignored; tools/kit_pack.py --export-glb, or '
                      '--fix --donor): %s' % (len(missing), len(want), ' '.join(missing[:12]) + (' ...' if len(missing) > 12 else '')))
        n += 1
        links += [(f, 'kit') for k in missing for f in (k + '.glb', k + '.glb.json')]
    for k in sorted((glbs ^ jsons)):
        R.add('kits', 'godot/data/kits/%s: half a pack (%s without %s); a .glb needs its .glb.json and the reverse'
              % (k, (k + '.glb') if k in glbs else (k + '.glb.json'), (k + '.glb.json') if k in glbs else (k + '.glb')))
        n += 1
    for k in sorted(glbs):
        if is_stub(os.path.join(kdir, k + '.glb')):
            R.add('kits', 'godot/data/kits/%s.glb is an LFS pointer stub, not a pack (`%s_kit_tris = 0`)' % (k, k))
            n += 1
    return n, links


def check_pieces(root, R, deep):
    cdir = os.path.join(root, 'godot', 'data', 'characters')
    if not os.path.isdir(cdir):
        return 0
    pdir = os.path.join(cdir, 'pieces')
    if not os.path.isdir(pdir):
        R.add('pieces', 'godot/data/characters/pieces/ is missing (gitignored, ~80 MB): godot/tools/sync_core.py, or --fix --donor')
        return 1
    n = 0
    top = ls(cdir) or {}
    bodies = sorted(b for b, e in top.items() if e.is_dir() and b not in BODY_SKIP and os.path.isfile(os.path.join(cdir, b, 'kit.json')))
    if 'props.json' in top:
        bodies.append('props')
    for b in bodies:
        try:
            with os.scandir(os.path.join(pdir, b)) as it:   # the first entry is enough (a body folder holds ~16k)
                state = 'empty' if next(it, None) is None else None
        except OSError:
            state = 'missing'
        if state:
            R.add('pieces', 'godot/data/characters/pieces/%s/ is %s' % (b, state))
            n += 1
    if deep:
        refs = set()
        for b in bodies:
            for f in ('kit.json', 'kit_godot_native.json'):
                try:
                    with open(os.path.join(cdir, b, f), encoding='utf-8', errors='replace') as fh:
                        refs.update(re.findall(r'"(pieces/[^"]+\.(?:glb|bin))"', fh.read()))
                except OSError:
                    pass
        lists = {}
        miss = []
        for r in sorted(refs):
            d, _, name = r.rpartition('/')
            if d not in lists:
                lists[d] = set(ls(os.path.join(cdir, d)) or ())
            if name not in lists[d]:
                miss.append(r)
        if miss:
            R.add('pieces', '%d of %d files the kit*.json name are missing (%s%s)' % (len(miss), len(refs), ', '.join(miss[:4]),
                                                                                    ', ...' if len(miss) > 4 else ''))
            n += 1
    return n


# ---------------------------------------------------------------- --fix

def plan_links(root, donor, kit_links, R):
    """[(src, dst)] for every missing kit pack file and every pieces/ file the donor has and this checkout lacks."""
    out = []
    kdir, dk = os.path.join(root, 'godot', 'data', 'kits'), os.path.join(donor, 'godot', 'data', 'kits')
    dhave = ls(dk) or {}
    for f, _ in kit_links:
        if f in dhave:
            out.append((os.path.join(dk, f), os.path.join(kdir, f)))
        else:
            R.note('donor has no godot/data/kits/%s either' % f)
    pdir, dp = os.path.join(root, 'godot', 'data', 'characters', 'pieces'), os.path.join(donor, 'godot', 'data', 'characters', 'pieces')
    dsub = ls(dp) or {}
    for sub, e in sorted(dsub.items()):
        if not e.is_dir():
            if not os.path.exists(os.path.join(pdir, sub)):
                out.append((e.path, os.path.join(pdir, sub)))
            continue
        mine = ls(os.path.join(pdir, sub)) or {}
        for name, f in sorted((ls(e.path) or {}).items()):
            if name not in mine and f.is_file():
                out.append((f.path, os.path.join(pdir, sub, name)))
    return out


def do_links(links, dry, R, root):
    if not links:
        print('fix: nothing to link')
        return 0
    try:
        dev_src = os.stat(links[0][0]).st_dev
        probe = links[0][1]
        while not os.path.exists(probe):
            probe = os.path.dirname(probe)
        same = os.stat(probe).st_dev == dev_src
    except OSError:
        same = False
    if not same:
        R.add('fix', 'the donor is on another volume: a hard link cannot cross volumes (copy by hand if you mean to)')
        return 0
    n = 0
    for src, dst in links:
        if os.path.exists(dst):
            continue
        if dry:
            print('would link %s  <- %s' % (os.path.relpath(dst, root).replace(os.sep, '/'), src))
            n += 1
            continue
        try:
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            os.link(src, dst)
            n += 1
        except OSError as e:
            R.add('fix', 'could not link %s: %s' % (dst, e))
    print('fix: %s %d file%s from the donor (hard links: no extra disk)' % ('would link' if dry else 'linked', n, '' if n == 1 else 's'))
    return n


# ---------------------------------------------------------------- main

def run(argv):
    t0 = time.time()
    args = [a for a in argv if not a.startswith('--')]
    fix, dry, deep, crlf_safe = '--fix' in argv, '--dry-run' in argv, '--deep' in argv, '--crlf-safe' in argv
    donor = None
    if '--donor' in argv:
        i = argv.index('--donor')
        donor = argv[i + 1] if i + 1 < len(argv) else None
        args = [a for a in args if a != donor]
    if fix and not donor:
        print('--fix needs --donor <checkout>')
        return 2
    target = args[0] if args else None
    if target and not os.path.exists(target):
        print('no such build, scene or checkout: %s' % target)
        return 2
    here = target if target and os.path.isdir(target) else (os.path.dirname(os.path.abspath(target)) if target else os.getcwd())
    try:
        root = os.path.normpath(git(here, 'rev-parse', '--show-toplevel').strip())
    except (RuntimeError, OSError) as e:
        print('not a git checkout: %s (%s)' % (here, e))
        return 2
    R = Report(quiet=crlf_safe)
    if not crlf_safe:
        print('doctor: %s' % root)
    free = check_disk(root, R)
    ents, sizes = tracked(root)
    drift, safe = check_crlf(root, ents, sizes, R)
    ncrlf = len(drift)
    if crlf_safe:
        sys.stdout.write(''.join(p + '\n' for p in safe))
        return 0
    scope, label = build_scope(root, target)
    nlfs = check_lfs(root, ents, sizes, scope, label, R)
    nk, kit_links = check_kits(root, R)
    np_ = check_pieces(root, R, deep)
    if fix:
        do_links(plan_links(root, os.path.abspath(donor), kit_links, R), dry, R, root)
    bad = len(R.lines)
    print('doctor: %s in %.1f s (disk %s GB free, %d tracked files; crlf %d, lfs stubs %d, kits %d, pieces %d)'
          % ('OK' if not bad else '%d finding%s' % (bad, '' if bad == 1 else 's'), time.time() - t0,
             '%.0f' % free if free is not None else '?', len(ents), ncrlf, nlfs, nk, np_))
    return 1 if bad else 0


# ---------------------------------------------------------------- self-test

def self_test(base=None):
    import tempfile
    base = tempfile.mkdtemp(prefix='doctor-', dir=base)
    repo, donor = os.path.join(base, 'repo'), os.path.join(base, 'donor')
    g = lambda *a: subprocess.run(['git', '-C', repo, '-c', 'user.name=doctor', '-c', 'user.email=doctor@localhost'] + list(a),
                                  check=True, capture_output=True)
    os.makedirs(os.path.join(repo, 'kits', 'x', 'tex'))
    os.makedirs(os.path.join(repo, 'godot', 'data', 'kits'))
    os.makedirs(os.path.join(repo, 'godot', 'data', 'characters', 'mpfb_male'))
    os.makedirs(os.path.join(repo, 'godot', 'data', 'characters', 'pieces', 'mpfb_male'))
    w = lambda p, b: open(os.path.join(repo, p), 'wb').write(b)
    w('.gitattributes', b'* text=auto eol=lf\nkits/*/tex/*.webp -text\n')   # no lfs filter: it would re-clean the fake pointer
    w('.gitignore', b'godot/data/kits/*.glb\ngodot/data/kits/*.glb.json\ngodot/data/characters/pieces/\n')
    w('a.js', b'one\ntwo\n')
    w('b.js', b'three\n')
    w('kits/x/tex/wall.webp', LFS_HEAD + b'/spec/v1\noid sha256:' + b'0' * 64 + b'\nsize 1234\n')
    w('godot/data/kits/kits-manifest.json', b'{"kits": {"k1": {}, "k2": {}}}\n')
    w('godot/data/kits/k1.glb', b'glb')
    w('godot/data/characters/mpfb_male/kit.json', b'{}')
    subprocess.run(['git', 'init', '-q', repo], check=True, capture_output=True)
    g('add', '-A')
    g('commit', '-q', '-m', 'base')
    w('a.js', b'one\r\ntwo\r\n')   # CRLF drift
    for p, b in (('godot/data/kits/k2.glb', b'glb2'), ('godot/data/kits/k2.glb.json', b'{}'),
                 ('godot/data/characters/pieces/mpfb_male/hair.glb', b'h')):
        os.makedirs(os.path.dirname(os.path.join(donor, p)), exist_ok=True)
        open(os.path.join(donor, p), 'wb').write(b)
    print('--- self-test repo %s' % repo)
    ents, sizes = tracked(repo)
    assert check_lfs(repo, ents, sizes, build_scope(repo, None)[0], 'default', Report(quiet=True)) == 1
    assert check_crlf(repo, ents, sizes, Report(quiet=True)) == (['a.js'], ['a.js'])
    w('b.js', b'three\r\nfour\r\n')   # CRLF and a real edit: reported, but not safe to check out
    ents, sizes = tracked(repo)
    assert check_crlf(repo, ents, sizes, Report(quiet=True)) == (['a.js', 'b.js'], ['a.js'])
    assert run([repo]) == 1
    assert run([repo, '--fix', '--donor', donor, '--dry-run']) == 1
    assert not os.path.exists(os.path.join(repo, 'godot/data/kits/k2.glb'))
    run([repo, '--fix', '--donor', donor])
    assert os.path.samefile(os.path.join(repo, 'godot/data/kits/k2.glb'), os.path.join(donor, 'godot/data/kits/k2.glb'))
    assert os.path.exists(os.path.join(repo, 'godot/data/characters/pieces/mpfb_male/hair.glb'))
    w('a.js', b'one\ntwo\n')
    w('b.js', b'three\n')
    w('godot/data/kits/k1.glb.json', b'{}')
    w('kits/x/tex/wall.webp', b'RIFF' + b'\0' * 2000)
    R = Report()
    ents, sizes = tracked(repo)
    assert check_crlf(repo, ents, sizes, R) == ([], []) and check_lfs(repo, ents, sizes, lambda p: True, 'all', R) == 0
    assert check_kits(repo, R)[0] == 0 and not R.lines, R.lines
    print('doctor_worktree self-test: ok (%s)' % base)
    return 0


if __name__ == '__main__':
    if '--self-test' in sys.argv:
        rest = [a for a in sys.argv[1:] if a != '--self-test']
        sys.exit(self_test(rest[0] if rest else None))
    sys.exit(run(sys.argv[1:]))
