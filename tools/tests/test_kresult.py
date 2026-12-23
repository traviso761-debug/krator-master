#!/usr/bin/env python3
"""tools/kresult.py and how test_all.py reports by it: each outcome by an injected case, and each with its negative.

    python3 tools/tests/test_kresult.py
    python3 tools/tests/test_kresult.py --godot=<binary>   # also the real exit codes: godot/tests/kresult_test.gd, a process a
                                                           # case, and the converted tests with an input taken away (on a GPU lane)
"""
import io, os, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import harness, kresult, test_all  # noqa: E402

PY = sys.executable
R = kresult.Result('test_kresult')
ok = R.ok
P, F, C = kresult.PASS, kresult.FAIL, kresult.COULDNT


def line(outcome, checked=3, failed=0, why=()):
    import json
    return 'KRESULT ' + json.dumps({'name': 't', 'outcome': outcome, 'checked': checked, 'failed': failed, 'why': list(why)}) + '\nKTEST-END code=%d\n' % kresult.CODE[outcome]


def run_main(argv, plan):
    old_out, old_steps = sys.stdout, test_all.steps
    sys.stdout = io.StringIO()
    test_all.steps = lambda nightly, build: plan
    try:
        code = test_all.main(argv)
        return code, sys.stdout.getvalue()
    finally:
        sys.stdout, test_all.steps = old_out, old_steps


def step(name, code, text):
    return (name, [PY, '-c', 'print(%r); raise SystemExit(%d)' % (text, code)])


def main():
    cl = kresult.classify
    ok('a pass with its count passes', cl(0, line('pass')) == (P, '3 checked'))
    ok('a pass over nothing is refused', cl(0, line('pass', 0))[0] == F)
    ok('a fail is a fail', cl(1, line('fail', 3, 1))[0] == F)
    ok("couldn't check keeps its reason", cl(77, line('couldnt-check', 0, 0, ['no pack'])) == (C, 'no pack'))
    ok('a line that says pass and an exit of 1 is a fail', cl(1, line('pass'))[0] == F)
    ok("a line that says couldn't check and an exit of 0 is a fail, not a pass", cl(0, line('couldnt-check', 0, 0, ['no pack']))[0] == F)
    ok('a test on the shared result that ends with no line is a fail, though it exits 0', cl(0, 'PASS one\n', True)[0] == F)
    ok('negative: a test not on it that exits 0 still passes', cl(0, 'all passed\n') == (P, ''))
    ok('...and one that prints SKIP passes with a note', cl(0, 'SKIP  no character pieces\n')[0] == P and 'SKIP' in cl(0, 'SKIP  no character pieces\n')[1])
    ok('an old test that exits 1 or 2 is still a fail', cl(1, 'FAIL x')[0] == F and cl(2, 'usage')[0] == F)
    ok("exit 77 with no line is couldn't check", cl(77, 'SKIP  no pack\n') == (C, 'SKIP  no pack'))
    crash = 'CrashHandlerException: Program crashed with signal 11\nGDScript backtrace (most recent call first):\n    [0] _stamp (res://a.gd:64)\n'
    ok("a crash for want of memory is couldn't check", cl(3221225477, 'ERROR: Parameter "mem" is null.\n' + crash)[0] == C)
    ok("...and so is a silent death after it, but not a test's own fail", cl(1, 'ERROR: Parameter "mem_new" is null.\n')[0] == C and cl(1, 'ERROR: Parameter "mem" is null.\n' + line('fail', 3, 1))[0] == F)
    ok('negative: any other crash is a fail that says where', cl(3221225477, crash) == (F, 'Godot crashed (exit 3221225477) in _stamp (res://a.gd:64)'))

    with tempfile.TemporaryDirectory() as d:
        ptr, real, empty = (os.path.join(d, n) for n in ('p.glb', 'r.glb', 'e.glb'))
        for p, t in ((ptr, 'version https://git-lfs.github.com/spec/v1\noid sha256:%s\nsize 9\n' % ('ab' * 32)), (real, 'glTF' + 'x' * 99), (empty, '')):
            with open(p, 'w', encoding='utf-8', newline='\n') as f:
                f.write(t)
        for p, want in ((ptr, C), (empty, C), (os.path.join(d, 'none'), C), (real, P)):
            r = kresult.Result('x', out=lambda s: None)
            if r.need_file(p):
                r.ok('read', True)
            ok('Result on %s: %s' % (os.path.basename(p), kresult.WORD[want]), r.finish() == want)
    ok('Result with no check is refused as a pass', kresult.Result('x', out=lambda s: None).finish() == C)

    # the runner
    plan = [step('good', 0, line('pass')), step('no pack', 77, line('couldnt-check', 0, 0, ['dasri.glb is still a Git LFS pointer'])), ('no tool', None)]
    code, out = run_main(['--no-build'], plan)
    ok("test_all: a couldn't-check step is no pass and no fail", code == 0 and "COULDN'T CHECK  no pack" in out and 'PASS  no pack' not in out and '0 failed' in out)
    ok('...and is listed at the end with its reason, beside the missing tool', "couldn't check: no pack: dasri.glb is still" in out and "couldn't check: no tool" in out)
    ok("...--strict exits 77 for it", run_main(['--no-build', '--strict'], plan)[0] == C)
    ok('negative: --strict on passes alone exits 0', run_main(['--no-build', '--strict'], plan[:1])[0] == 0)
    code, out = run_main(['--no-build', '--strict'], plan + [step('bad', 1, line('fail', 2, 1))])
    ok('a fail outranks them: exit 1', code == 1 and 'FAIL  bad' in out)
    code, out = run_main(['--no-build'], [step('empty pass', 0, line('pass', 0))])
    ok('test_all refuses a pass over nothing', code == 1 and 'FAIL  empty pass' in out)
    godot = [('godot res://tests/kresult_test.gd', [PY, '-c', 'print("cut short")', '--script', 'res://tests/kresult_test.gd'])]
    ok('test_all fails a shared-result test that ends without its line', run_main(['--no-build'], godot)[0] == 1)

    # the lane's exit grace keeps the outcome of a job it has to kill
    for c in (P, F, C):
        w = harness.ExitWatch()
        w.feed('out', b'KTEST-END code=%d\n' % c)
        ok('the harness reads KTEST-END code=%d as %d' % (c, c), int(w.summary[2]) == c)

    g = next((a.split('=', 1)[1] for a in sys.argv[1:] if a.startswith('--godot=')), None)
    if g:
        real_codes(g)
    return R.finish()


def real_codes(g):
    def run(script, *args):
        cmd = [g, '--headless', '--path', os.path.join(ROOT, 'godot'), '--script', script] + (['--'] + list(args) if args else [])
        p = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding='utf-8', errors='replace', timeout=900)
        return p.returncode, p.stdout, kresult.classify(p.returncode, p.stdout, kresult.wants_result(cmd))
    for case, want in (('pass', P), ('fail', F), ('zero', C), ('pointer', C), ('missing', C), ('empty', C), ('scene', C), ('both', F), ('partly', C)):
        code, _, (res, note) = run('res://tests/kresult_test.gd', '--case=' + case)
        ok('godot, case %s: exit %d and read as %s' % (case, want, kresult.WORD[want]), code == want and res == want, 'exit %s, %s' % (code, note))
    code, _, (res, note) = run('res://tests/kresult_test.gd', '--case=cut')
    ok('godot, cut short: it exits 0 and is still read as a fail', code == 0 and res == F, note)


if __name__ == '__main__':
    sys.exit(main())
