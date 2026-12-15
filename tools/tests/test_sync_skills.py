#!/usr/bin/env python3
"""tools/sync_skills.py on scratch folders: --check catches drift, a BOM and CRLF (negative controls); fan-out normalises;
pull/push copy one-sided changes, keep destination-only changes and refuse two-sided ones without --force."""
import contextlib, io, os, shutil, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import sync_skills as S  # noqa: E402

fails = 0


def ok(cond, what):
    global fails
    print(('PASS  ' if cond else 'FAIL  ') + what)
    fails += 0 if cond else 1


def put(root, rel, data):
    p = os.path.join(root, *rel.split('/'))
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, 'wb') as fh:
        fh.write(data)


def get(root, rel):
    with open(os.path.join(root, *rel.split('/')), 'rb') as fh:
        return fh.read()


def run(fn, *a):
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        rc = fn(*a)
    return rc, buf.getvalue()


tmp = tempfile.mkdtemp(prefix='sync_skills_')
try:
    S.ROOT = tmp
    S.CANON = os.path.join(tmp, '.claude', 'skills')
    S.MIRRORS = [os.path.join(tmp, '.agents', 'skills'), os.path.join(tmp, '.codex', 'skills')]
    S.GLOBAL = os.path.join(tmp, 'gemini', 'skills')
    S.STATE = os.path.join(tmp, 'gemini', 'state.json')
    put(S.CANON, 'a/SKILL.md', b'# A\nline\n')
    put(S.CANON, 'a/references/r.md', b'\xef\xbb\xbfref\r\nmore\r\n')   # a BOM and CRLF, normalised by the fan-out

    rc, out = run(S.check)
    ok(rc == 1 and 'missing from .agents/skills' in out, 'check: a file missing from a mirror fails')
    ok('BOM or CR' in out, 'check: a BOM / CRLF in the canonical copy fails')
    run(S.fan_out, False)
    rc, out = run(S.check)
    ok(rc == 0, 'check: passes after the fan-out')
    ok(get(S.CANON, 'a/references/r.md') == b'ref\nmore\n', 'fan-out: the canonical copy normalised to LF, no BOM')
    put(S.MIRRORS[1], 'a/SKILL.md', b'# A\nedited in codex\n')
    rc, out = run(S.check)
    ok(rc == 1 and '.codex/skills differs' in out, 'check: a mirror edited on its own fails')
    run(S.fan_out, False)

    # first push: no state, global empty -> everything new, copied
    rc, out = run(S.sync, S.CANON, S.GLOBAL, 'repo', 'global', False, False)
    ok(rc == 0 and get(S.GLOBAL, 'a/SKILL.md') == b'# A\nline\n', 'push: new files copied to the global folder')
    # only the global side changes -> pull copies it
    put(S.GLOBAL, 'a/SKILL.md', b'# A\nline\nfrom gemini\n')
    rc, out = run(S.sync, S.GLOBAL, S.CANON, 'global', 'repo', False, False)
    ok(rc == 0 and get(S.CANON, 'a/SKILL.md').endswith(b'from gemini\n'), 'pull: a global-only change is copied')
    # only the repo side changes -> pull leaves it
    put(S.CANON, 'a/references/r.md', b'ref\nmore\nrepo edit\n')
    rc, out = run(S.sync, S.GLOBAL, S.CANON, 'global', 'repo', False, False)
    ok(rc == 0 and get(S.CANON, 'a/references/r.md').endswith(b'repo edit\n') and 'kept:' in out,
       'pull: a repo-only change is kept and named')
    # both change -> refused with a diff, then --force
    put(S.CANON, 'a/SKILL.md', b'# A\nrepo side\n')
    put(S.GLOBAL, 'a/SKILL.md', b'# A\nglobal side\n')
    rc, out = run(S.sync, S.GLOBAL, S.CANON, 'global', 'repo', False, False)
    ok(rc == 1 and 'REFUSED' in out and '-repo side' in out and '+global side' in out
       and get(S.CANON, 'a/SKILL.md') == b'# A\nrepo side\n', 'pull: a two-sided change is refused, its diff printed')
    rc, out = run(S.sync, S.GLOBAL, S.CANON, 'global', 'repo', True, False)
    ok(get(S.CANON, 'a/SKILL.md') == b'# A\nglobal side\n', 'pull --force: the two-sided change is taken')
    # dry run writes nothing
    put(S.GLOBAL, 'a/SKILL.md', b'# A\nlater\n')
    run(S.sync, S.GLOBAL, S.CANON, 'global', 'repo', False, True)
    ok(get(S.CANON, 'a/SKILL.md') == b'# A\nglobal side\n', 'pull --dry-run: nothing written')
finally:
    shutil.rmtree(tmp, ignore_errors=True)

print('test_sync_skills: %d failed' % fails)
sys.exit(1 if fails else 0)
