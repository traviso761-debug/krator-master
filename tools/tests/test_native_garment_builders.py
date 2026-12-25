#!/usr/bin/env python3
"""The Godot-native clothes builders (godot/tools/godot_native_garments) still fit the compiler they share.

A builder swaps functions of compiler.py for its own while it compiles a piece. When the compiler began to pass
precomputed_D= and slot= to _write_direct_gshapes, four builders whose own version took three arguments could build
nothing, and no test said so. Two checks:

  1. Every swap in the folder takes the arguments the compiler passes today. Read from the source, so it runs anywhere.
  2. A plain vest compiled through each of the four, for real, into a temporary folder. It builds; its body shapes are
     byte for byte the ones the compiler makes without the builder, so the arguments were passed on and the builder's
     weight clean-up (which must have had something to clean) moved no shape; and where the old piece was a hard link,
     the other worktree's file keeps its bytes. Needs scipy and the base body, which git ignores: SKIP without them.
"""
import ast, copy, importlib, importlib.util, os, re, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FOLDER = os.path.join(ROOT, 'godot', 'tools', 'godot_native_garments')
BODY = os.path.join(ROOT, 'core', 'charactermodels', 'pieces', 'mpfb_male')
NEEDS = ['base.glb', 'base.morph.bin', 'dalab_m_trade_cap.glb']      # what garments/core.py loads when it is imported
FOUR = {'islanders_full_native': ('islander_pbr_scope', 'compile_v2_piece', 'islanders'),
        'cflit_qbon_native': ('fleetborn_pbr_scope', 'compile_piece', 'cflit_qbon'),
        'eternian_native': ('eternian_bti_pbr_scope', 'compile_piece', 'eternian'),
        'ring_sea_mariners_native': ('maritime_pbr_scope', 'compile_maritime_piece', 'ring_sea_mariners')}
GID = 'zz_test_vest'


# ---- 1. the swaps, read from the source

def read(name):
    with open(os.path.join(FOLDER, name), encoding='utf-8') as fh:
        return fh.read()


def stand_in(fn):
    """a function that takes what `fn` takes and does nothing (its annotations and defaults name things not loaded here)"""
    a = copy.deepcopy(fn.args)
    for x in a.posonlyargs + a.args + a.kwonlyargs + [a.vararg, a.kwarg]:
        if x is not None:
            x.annotation = None
    a.defaults = [ast.Constant(None) for _ in a.defaults]
    a.kw_defaults = [d and ast.Constant(None) for d in a.kw_defaults]
    return eval('lambda %s: None' % ast.unparse(a))


def check_swaps():
    """(how many swaps, what is wrong with them)"""
    tree = ast.parse(read('compiler.py'))
    own = {n.name for n in tree.body if isinstance(n, ast.FunctionDef)}
    calls = {}
    for n in ast.walk(tree):
        if isinstance(n, ast.Call) and isinstance(n.func, ast.Name) and n.func.id in own:
            calls.setdefault(n.func.id, []).append(n)
    swap = re.compile(r'^\s*\w+\.(%s)\s*=' % '|'.join(sorted(own)), re.M)      # only the files with one are worth parsing
    count, bad = 0, []
    for name in sorted(os.listdir(FOLDER)):
        src = read(name) if name.endswith('.py') and name != 'compiler.py' else ''
        if not swap.search(src):
            continue
        nodes = list(ast.walk(ast.parse(src, name)))
        alias = {a.asname or a.name for n in nodes if isinstance(n, ast.Import) for a in n.names if a.name == 'compiler'}
        defs = {}
        for n in nodes:
            if isinstance(n, ast.FunctionDef):
                defs.setdefault(n.name, []).append(n)
        for n in nodes:
            if not (isinstance(n, ast.Assign) and isinstance(n.value, ast.Name)):
                continue
            for t in n.targets:
                if not (isinstance(t, ast.Attribute) and isinstance(t.value, ast.Name) and t.value.id in alias and t.attr in own):
                    continue
                for fn in defs.get(n.value.id, []):              # none: the line that puts the compiler's own back
                    count += 1
                    for c in calls.get(t.attr, []):
                        try:
                            stand_in(fn)(*[None] * len(c.args), **{k.arg: None for k in c.keywords})
                        except TypeError as e:
                            bad.append('%s:%d %s does not take the call at compiler.py:%d: %s' % (
                                name, fn.lineno, fn.name, c.lineno, str(e).split(') ', 1)[-1]))
    return count, bad


# ---- 2. a vest through each of the four

def head_weights(glbio, path):
    """how many vertices of the piece hang on a head or face joint"""
    j, b = glbio.read_glb(open(path, 'rb').read())
    at = j['meshes'][0]['primitives'][0]['attributes']
    names = [j['nodes'][k].get('name', '').split(':')[-1] for k in j['skins'][0]['joints']]
    bad = [i for i, n in enumerate(names) if n.startswith(('Head', 'face_')) or 'Jaw' in n or 'Eye' in n]
    J, W = glbio.accessor(j, b, at['JOINTS_0']), glbio.accessor(j, b, at['WEIGHTS_0'])
    return int(sum(any(q in bad and w > 0 for q, w in zip(r, s)) for r, s in zip(J.tolist(), W.tolist())))


def vest(name, tmp):
    """run in a process of its own: a builder changes the compiler it imports"""
    from pathlib import Path
    sys.path.insert(0, FOLDER)
    m = importlib.import_module(name)
    scope, compile_piece, culture = FOUR[name]
    made = {}
    with getattr(m, scope)():
        m.set_body('mpfb_male')
        part = m.torso_tube('vest', m.core.TOP - 0.013, m.core.WAIST - 0.048, 0.0165, m.P((0.45, 0.42, 0.36)), n=52, rows=22)
        m.clamp_non_head_parts_z([part], 'torso')
        for who in ('builder', 'compiler'):
            m.GODOT_CHAR_DIR = m.gnat.GODOT_CHAR_DIR = Path(tmp) / who
            out = Path(tmp) / who / 'pieces' / 'mpfb_male'
            theirs = Path(tmp) / who / 'theirs'
            out.mkdir(parents=True), theirs.mkdir()
            files = [GID + '.glb', GID + '.gshapes.bin']
            for f in files:                                      # the piece as another worktree shares it
                (theirs / f).write_bytes(b'theirs')
                os.link(theirs / f, out / f)
            if who == 'builder':
                getattr(m, compile_piece)(culture, GID, 'Test vest', 'torso', [copy.deepcopy(part)])
            else:
                m.gnat.compile_godot_garment(gid=GID, label='Test vest', slot='torso', culture=culture, parts=[copy.deepcopy(part)])
            for f in files:
                assert (theirs / f).read_bytes() == b'theirs', '%s was written in place, through the hard link' % f
            made[who] = out / GID
    glb = {w: head_weights(m.glbio, str(p) + '.glb') for w, p in made.items()}
    assert glb['compiler'] > 0, 'the vest gives the weight clean-up nothing to do, so this proves nothing about it'
    assert glb['builder'] == 0, '%d vertices still hang on the head' % glb['builder']
    shapes = {w: Path(str(p) + '.gshapes.bin').read_bytes() for w, p in made.items()}
    assert shapes['builder'] == shapes['compiler'], 'its body shapes are not the ones the compiler makes: were precomputed_D and slot passed on?'
    print('ok: %s builds a vest (%d KB of shapes, %d vertices taken off the head)' % (name, len(shapes['builder']) // 1024, glb['compiler']))


def main():
    count, bad = check_swaps()
    assert count, 'found no swap of a compiler function in %s: this test reads nothing' % FOLDER
    for b in bad:
        print('FAIL: ' + b)
    print('%d swaps of a compiler function read, %d calls they do not take' % (count, len(bad)))
    lack = [os.path.relpath(os.path.join(BODY, f), ROOT) for f in NEEDS if not os.path.exists(os.path.join(BODY, f))]
    lack += [] if importlib.util.find_spec('scipy') else ['scipy']
    if lack:
        print('SKIP: no vest was compiled; not here: ' + ', '.join(lack))
    else:
        with tempfile.TemporaryDirectory() as tmp:
            env = dict(os.environ, OPENBLAS_NUM_THREADS='1', OMP_NUM_THREADS='1', PYTHONIOENCODING='utf-8')
            runs = {n: subprocess.Popen([sys.executable, os.path.abspath(__file__), n, os.path.join(tmp, n)], env=env, text=True,
                                        encoding='utf-8', errors='replace', stdout=subprocess.PIPE, stderr=subprocess.STDOUT) for n in FOUR}
            for n, p in runs.items():
                out = p.communicate()[0].strip().splitlines() or ['no output']
                print(out[-1] if p.returncode == 0 else 'FAIL: %s: %s' % (n, out[-1]))
                if p.returncode:
                    bad.append(n)
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    vest(sys.argv[1], sys.argv[2]) if len(sys.argv) > 2 else main()
