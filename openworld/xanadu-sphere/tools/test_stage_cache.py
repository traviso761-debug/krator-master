"""python openworld/xanadu-sphere/tools/test_stage_cache.py`n`nstage_cache: a stage reruns when a function it called, a constant it read, or a file it opened changes, and not when an
unrelated constant or function changes"""
import importlib, os, sys, tempfile, time
HERE = tempfile.mkdtemp(prefix='stage_cache_test_')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import stage_cache as SC
SC.CACHE = os.path.join(HERE, 'cache')
MOD = os.path.join(HERE, 'fake_mod.py')
DATA = os.path.join(HERE, 'data.txt')
SRC = '''import os
SCALE = 3
OTHER = 5
DERIVED = SCALE * 2
class K:
    lens = True
def helper(x):
    return x * DERIVED
def unused():
    return OTHER
def stage(path):
    v = int(open(path).read())
    return helper(v) + (1 if K.lens else 0)
'''


def write(src):
    open(MOD, 'w').write(src)
    time.sleep(0.02)
    if 'fake_mod' in sys.modules:
        del sys.modules['fake_mod']
    sys.path.insert(0, HERE)
    return importlib.import_module('fake_mod')


fails = 0


def ok(name, good):
    global fails
    print(('PASS  ' if good else 'FAIL  ') + name)
    fails += 0 if good else 1


open(DATA, 'w').write('7')
m = write(SRC)
st = SC.Stage('t', {'k': 1}, watch=(HERE,))
for f in ('t.pkl', 't.json'):
    p = os.path.join(SC.CACHE, f)
    if os.path.exists(p):
        os.remove(p)
ok('a missing cache runs', st.load() is None)
r = st.run(m.stage, DATA)
ok('the result', r == 43)
ok('a fresh cache loads', SC.Stage('t', {'k': 1}, watch=(HERE,)).load() == 43)
ok('another key runs', SC.Stage('t', {'k': 2}, watch=(HERE,)).stale() != '')
m = write(SRC.replace('OTHER = 5', 'OTHER = 6'))
ok('an unread constant leaves it', SC.Stage('t', {'k': 1}, watch=(HERE,)).stale() == '')
m = write(SRC.replace('return OTHER', 'return OTHER + 1'))
ok('an uncalled function leaves it', SC.Stage('t', {'k': 1}, watch=(HERE,)).stale() == '')
m = write(SRC.replace('SCALE = 3', 'SCALE = 4'))
ok('a constant read through another reruns it', 'constant' in SC.Stage('t', {'k': 1}, watch=(HERE,)).stale())
m = write(SRC.replace('lens = True', 'lens = False'))
ok('a class attribute reruns it', 'constant' in SC.Stage('t', {'k': 1}, watch=(HERE,)).stale())
m = write(SRC.replace('return x * DERIVED', 'return x * DERIVED + 0'))
ok('a called function edited reruns it', 'helper' in SC.Stage('t', {'k': 1}, watch=(HERE,)).stale())
m = write(SRC)
ok('put back, it loads again', SC.Stage('t', {'k': 1}, watch=(HERE,)).stale() == '')
time.sleep(0.05)
open(DATA, 'w').write('8')
ok('a file it read changed reruns it', 'data.txt' in SC.Stage('t', {'k': 1}, watch=(HERE,)).stale())
os.environ['KRATOR_STAGE_CACHE'] = '0'
ok('KRATOR_STAGE_CACHE=0 runs it', SC.Stage('t', {'k': 1}, watch=(HERE,)).stale() != '')
print('stage_cache test: %s' % ('all pass' if not fails else '%d FAIL' % fails))
sys.exit(1 if fails else 0)
