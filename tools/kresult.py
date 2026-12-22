#!/usr/bin/env python3
"""The three outcomes of a check, on the Python side (godot/tests/kresult.gd is the Godot side).

    pass            0    every check ran and held, and it says how many ran (never 0)
    fail            1    a check ran and did not hold, or the run broke
    couldn't check  77   an input is missing (a kit pack, an LFS pointer, a scene that never loads): never a pass

    python3 tools/kresult.py run -- <command...>     run a command, print which of the three it was, exit with that code
    python3 tools/kresult.py survey [--all]          the Godot tests still on hand-written exit codes; first those whose
                                                     own skip ends in exit 0, so they pass having checked nothing
    python3 tools/kresult.py --help

tools/test_all.py reads every step through classify(). A Python check can use Result, the twin of kresult.gd.
"""
import json, os, re, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PASS, FAIL, COULDNT = 0, 1, 77
WORD = {PASS: 'pass', FAIL: 'fail', COULDNT: 'couldnt-check'}
CODE = {v: k for k, v in WORD.items()}
LFS_HEAD = b'version https://git-lfs.github.com/spec/'
LEGACY_SKIP = re.compile(r"^\s*(?:\S+:?\s+)?SKIP(?:PED)?\b.*$", re.M)


def is_pointer(path):
    """True when the file is still a Git LFS pointer."""
    with open(path, 'rb') as f:
        return f.read(len(LFS_HEAD)) == LFS_HEAD


class Result:
    """The twin of kresult.gd: ok() a check, couldnt() a reason, need_file() an input, finish() -> the exit code."""

    def __init__(self, name, out=print):
        self.name, self.checked, self.failed, self.why, self.out = name, 0, 0, [], out

    def ok(self, what, good, detail=''):
        self.checked += 1
        self.failed += 0 if good else 1
        self.out('%s  %s%s' % ('PASS' if good else 'FAIL', what, '  (%s)' % detail if detail else ''))
        return bool(good)

    def couldnt(self, reason):
        if reason not in self.why:
            self.why.append(reason)
            self.out("COULDN'T CHECK  " + reason)

    def need_file(self, path, hint=''):
        tail = ': ' + hint if hint else ''
        if not os.path.isfile(path):
            self.couldnt('%s is not here%s' % (path, tail))
        elif os.path.getsize(path) == 0:
            self.couldnt('%s is empty%s' % (path, tail))
        elif is_pointer(path):
            self.couldnt('%s is still a Git LFS pointer%s' % (path, tail))
        else:
            return True
        return False

    def outcome(self):
        if self.failed:
            return FAIL
        return COULDNT if self.why or not self.checked else PASS

    def finish(self):
        if not self.checked and not self.why:
            self.why.append('no check ran')
        c = self.outcome()
        self.out('%s: %s, %d checked%s' % (self.name, WORD[c], self.checked, ': ' + '; '.join(self.why) if self.why else ''))
        self.out('KRESULT ' + json.dumps({'name': self.name, 'outcome': WORD[c], 'checked': self.checked, 'failed': self.failed, 'why': self.why}))
        self.out('KTEST-END code=%d' % c)
        return c


def parse(out):
    """The last KRESULT record in a run's output, or None."""
    for ln in reversed(out.splitlines()):
        if ln.startswith('KRESULT '):
            try:
                d = json.loads(ln[8:])
            except ValueError:
                return None
            return d if isinstance(d, dict) and d.get('outcome') in CODE else None
    return None


def wants_result(cmd):
    """True when a command runs a Godot test that uses kresult.gd: it must end with its KRESULT line."""
    for i, a in enumerate(cmd or []):
        if a in ('--script', '-s') and i + 1 < len(cmd):
            p = os.path.join(ROOT, str(cmd[i + 1]).replace('res://', 'godot/'))
            if os.path.isfile(p):
                with open(p, encoding='utf-8', errors='replace') as f:
                    return bool(re.search(r'preload\("[^"]*kresult\.gd"\)', f.read()))
    return False


def classify(code, out, wants=False):
    """(outcome code, note) for a run that exited `code` having printed `out`. `wants`: it must print a KRESULT line.
    The exit code and the line must agree; where they do not, the run is a fail that says so."""
    r = parse(out)
    if r is None:
        if code == COULDNT:
            m = LEGACY_SKIP.search(out)
            return COULDNT, m.group(0).strip()[:200] if m else 'it gave no reason'
        if code == 0 and wants:
            return FAIL, 'it ended without its result line: a script error cut it short, and exit 0 says nothing'
        if code == 0:
            m = LEGACY_SKIP.search(out)
            return PASS, 'but it says "%s" (not on the shared result yet: tools/kresult.py survey)' % m.group(0).strip()[:140] if m else ''
        # the engine's own words when Windows gives it no more memory: the machine's fault, and nothing was learned. It may die
        # with its crash report or without a word
        if re.search(r'Parameter "mem\w*" is null', out):
            return COULDNT, 'the machine ran out of memory and Godot died (exit %s)' % code
        if 'Program crashed with signal' in out:
            m = re.search(r'GDScript backtrace[^\n]*\n\s*\[0\] ([^\n]+)', out)
            return FAIL, 'Godot crashed (exit %s)%s' % (code, ' in ' + m.group(1).strip() if m else '')
        return FAIL, ''
    said = CODE[r['outcome']]
    n = r.get('checked', 0)
    if said != code:
        return FAIL, 'its result line says %s and it exited %s' % (r['outcome'], code)
    if said == PASS:
        if not isinstance(n, (int, float)) or n < 1:
            return FAIL, 'it claims a pass over nothing checked'
        return PASS, '%d checked' % n
    if said == COULDNT:
        return COULDNT, '; '.join(map(str, r.get('why') or ['it gave no reason']))[:400]
    return FAIL, '%s of %s checks failed' % (r.get('failed'), n)


def survey():
    """(converted, risky, rest): Godot tests under godot/tests. risky: [(path, line, text)], a skip that ends in exit 0."""
    conv, risky, rest = [], [], []
    base = os.path.join(ROOT, 'godot', 'tests')
    for d, _, fs in sorted(os.walk(base)):
        for f in sorted(fs):
            if not (f.endswith('_test.gd') or f == 'town_audit.gd'):
                continue
            p = os.path.join(d, f)
            rel = os.path.relpath(p, ROOT).replace(os.sep, '/')
            with open(p, encoding='utf-8', errors='replace') as fh:
                lines = fh.read().splitlines()
            if any('kresult.gd' in ln and 'preload' in ln for ln in lines):
                conv.append(rel)
                continue
            hit = None
            for i, ln in enumerate(lines):
                if ln.lstrip().startswith('#') or not re.search(r'print\w*\(.*(\bSKIP|\bskip|not checked|not present|not here|MISSING|missing here)', ln):
                    continue
                ind = len(ln) - len(ln.lstrip('\t'))
                for nx in lines[i + 1:i + 6]:
                    if nx.strip() and len(nx) - len(nx.lstrip('\t')) < ind:
                        break
                    if re.search(r'quit\(0?\)|quit\(0 if|quit\(1 if|^\s*return( true)?\s*$', nx):
                        hit = (rel, i + 1, ln.strip()[:150])
                        break
                if hit:
                    break
            (risky if hit else rest).append(hit or rel)
    return conv, risky, rest


def main(argv):
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8', errors='replace')
    if not argv or argv[0] in ('-h', '--help'):
        print(__doc__)
        return 0 if argv else 2
    if argv[0] == 'survey':
        conv, risky, rest = survey()
        print('%d Godot tests: %d on the shared result, %d whose own skip can end in exit 0, %d others on hand-written exit codes' % (
            len(conv) + len(risky) + len(rest), len(conv), len(risky), len(rest)))
        print('\nOn the shared result:\n  ' + '\n  '.join(conv))
        print('\nA skip in these can end in exit 0 (convert these first):')
        for p, n, t in risky:
            print('  %s:%d  %s' % (p, n, t))
        if '--all' in argv:
            print('\nThe others:\n  ' + '\n  '.join(rest))
        return 0
    if argv[0] == 'run' and '--' in argv:
        cmd = argv[argv.index('--') + 1:]
        p = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding='utf-8', errors='replace')
        sys.stdout.write(p.stdout)
        c, note = classify(p.returncode, p.stdout, wants_result(cmd))
        print('kresult: %s%s' % (WORD[c], '  ' + note if note else ''))
        return c
    print('kresult: %s? (--help)' % ' '.join(argv))
    return 2


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
