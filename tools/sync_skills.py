#!/usr/bin/env python3
"""Keep the agent skills in step (HANDOFF-SKILLS-AND-EFFICIENCY-2026-12-12.md, E1).

The skills live in four places: the repo's .claude/skills (the canonical copy), its mirrors .agents/skills (Gemini) and
.codex/skills (Codex), and Gemini's global ~/.gemini/config/skills. They drifted apart silently between sessions; this
copies them, normalised to UTF-8 without a BOM and LF line endings, and refuses to overwrite a file both sides changed.

    python3 tools/sync_skills.py --check         # the three repo copies are byte-identical, UTF-8 (no BOM), LF; exit 1 if not
    python3 tools/sync_skills.py                 # fan .claude/skills out to .agents/skills and .codex/skills
    python3 tools/sync_skills.py --pull-global   # ~/.gemini/config/skills -> .claude/skills, then fan out
    python3 tools/sync_skills.py --push-global   # .claude/skills -> ~/.gemini/config/skills
    ... [--force]                                # overwrite files both sides changed (prints their diff either way)
    ... [--dry-run]                              # say what would change, write nothing

Pull and push compare each file with what it was at the last sync (sha1s kept per machine in
~/.gemini/config/skills-sync-state.json, outside every skills folder so the copies stay identical). A file only the source
side changed is copied; one only the destination changed is left (and named: sync the other way); one both changed is
refused without --force, with a unified diff. With no state yet (the first sync on a machine), any file that differs
counts as changed on both sides. Files missing from the source are reported, never deleted.
"""
import argparse, difflib, hashlib, json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CANON = os.path.join(ROOT, '.claude', 'skills')
MIRRORS = [os.path.join(ROOT, '.agents', 'skills'), os.path.join(ROOT, '.codex', 'skills')]
GLOBAL = os.path.join(os.path.expanduser('~'), '.gemini', 'config', 'skills')
STATE = os.path.join(os.path.expanduser('~'), '.gemini', 'config', 'skills-sync-state.json')
SKIP = {'.DS_Store', 'Thumbs.db'}


def rel_files(root):
    out = set()
    if not os.path.isdir(root):
        return out
    for dp, dns, fns in os.walk(root):
        dns[:] = [d for d in dns if not d.startswith('.')]
        for f in fns:
            if f not in SKIP:
                out.add(os.path.relpath(os.path.join(dp, f), root).replace(os.sep, '/'))
    return out


def read(root, rel):
    p = os.path.join(root, *rel.split('/'))
    try:
        with open(p, 'rb') as fh:
            return fh.read()
    except FileNotFoundError:
        return None


def norm(data):
    """UTF-8 without BOM, LF endings (binary files pass through)."""
    if data is None:
        return None
    try:
        text = data.decode('utf-8-sig')
    except UnicodeDecodeError:
        return data
    return text.replace('\r\n', '\n').replace('\r', '\n').encode('utf-8')


def sha(data):
    return hashlib.sha1(data).hexdigest() if data is not None else None


def write(root, rel, data, dry):
    p = os.path.join(root, *rel.split('/'))
    if dry:
        return
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, 'wb') as fh:
        fh.write(data)


def diff(rel, a, b, la, lb):
    try:
        at, bt = a.decode('utf-8').splitlines(True), b.decode('utf-8').splitlines(True)
    except UnicodeDecodeError:
        return '  (binary %s differs)\n' % rel
    return ''.join(difflib.unified_diff(at, bt, '%s/%s' % (la, rel), '%s/%s' % (lb, rel)))


def check():
    bad = []
    files = rel_files(CANON)
    for m in MIRRORS:
        files |= rel_files(m)
    for rel in sorted(files):
        c = read(CANON, rel)
        if c is None:
            bad.append('%s: missing from .claude/skills (present in a mirror)' % rel)
            continue
        if norm(c) != c:
            bad.append('%s: .claude/skills copy has a BOM or CR line endings' % rel)
        for m in MIRRORS:
            mc = read(m, rel)
            name = os.path.relpath(m, ROOT).replace(os.sep, '/')
            if mc is None:
                bad.append('%s: missing from %s' % (rel, name))
            elif mc != c:
                bad.append('%s: %s differs from .claude/skills' % (rel, name))
    for b in bad:
        print(b)
    print('skills: %d files in .claude/skills, %d problems%s' % (len(rel_files(CANON)), len(bad),
          '' if not bad else ' (python3 tools/sync_skills.py to fan out; --pull-global/--push-global for ~/.gemini)'))
    return 1 if bad else 0


def fan_out(dry):
    n = 0
    for rel in sorted(rel_files(CANON)):
        c = norm(read(CANON, rel))
        if c != read(CANON, rel):
            write(CANON, rel, c, dry)
            n += 1
        for m in MIRRORS:
            if read(m, rel) != c:
                write(m, rel, c, dry)
                n += 1
    for m in MIRRORS:
        for rel in sorted(rel_files(m) - rel_files(CANON)):
            print('note: %s/%s is not in .claude/skills (left as it is; delete it by hand if it was removed)'
                  % (os.path.relpath(m, ROOT).replace(os.sep, '/'), rel))
    print('%s %d file copies to the mirrors' % ('would write' if dry else 'wrote', n))


def load_state():
    try:
        with open(STATE, encoding='utf-8') as fh:
            return json.load(fh)
    except (FileNotFoundError, ValueError):
        return {}


def save_state(state, dry):
    if dry:
        return
    os.makedirs(os.path.dirname(STATE), exist_ok=True)
    with open(STATE, 'w', encoding='utf-8', newline='\n') as fh:
        json.dump(state, fh, indent=1, sort_keys=True)
        fh.write('\n')


def sync(src, dst, la, lb, force, dry):
    state = load_state()
    copied, ahead, refused, same = [], [], [], 0
    for rel in sorted(rel_files(src)):
        s, d = norm(read(src, rel)), norm(read(dst, rel))
        base = state.get(rel)
        if s == d:
            same += 1
            state[rel] = sha(s)
            continue
        if d is None or (base is not None and sha(d) == base):
            copied.append(rel)                     # only the source changed (or the file is new)
        elif base is not None and sha(s) == base:
            ahead.append(rel)                      # only the destination changed: leave it
            continue
        else:                                      # both changed since the last sync, or no record of one
            sys.stdout.write(diff(rel, d, s, lb, la))
            if not force:
                refused.append(rel)
                continue
            copied.append(rel)
        write(dst, rel, s, dry)
        state[rel] = sha(s)
    for rel in sorted(rel_files(dst) - rel_files(src)):
        print('note: %s/%s is not in %s (left as it is)' % (lb, rel, la))
    for rel in ahead:
        print('kept: %s changed only in %s since the last sync (sync the other way to carry it over)' % (rel, lb))
    for rel in refused:
        print('REFUSED: %s changed in both %s and %s (diff above); merge it by hand, or rerun with --force' % (rel, la, lb))
    if not refused or force:
        save_state(state, dry)
    print('%s -> %s: %d %s, %d kept, %d refused, %d already equal' % (la, lb, len(copied),
          'would be copied' if dry else 'copied', len(ahead), len(refused), same))
    return 1 if refused else 0


def main(argv):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    g = ap.add_mutually_exclusive_group()
    g.add_argument('--check', action='store_true')
    g.add_argument('--pull-global', action='store_true')
    g.add_argument('--push-global', action='store_true')
    ap.add_argument('--force', action='store_true')
    ap.add_argument('--dry-run', action='store_true')
    a = ap.parse_args(argv)
    if a.check:
        return check()
    if a.pull_global:
        if not os.path.isdir(GLOBAL):
            print('no %s on this machine' % GLOBAL)
            return 1
        rc = sync(GLOBAL, CANON, '~/.gemini/config/skills', '.claude/skills', a.force, a.dry_run)
        fan_out(a.dry_run)
        return rc
    if a.push_global:
        return sync(CANON, GLOBAL, '.claude/skills', '~/.gemini/config/skills', a.force, a.dry_run)
    fan_out(a.dry_run)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
