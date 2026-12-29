"""the palace's figure tools and the graphics branch's cloth tools, as libraries"""
import importlib.util, os, sys
os.environ.setdefault('OPENBLAS_NUM_THREADS', '2'); os.environ.setdefault('OMP_NUM_THREADS', '2')
S = '/tmp/claude-0/s/204396838936/scratchpad'
R = '/home/user/krator-master'
sys.path.insert(0, S + '/ref/folk'); sys.path.insert(0, S + '/ref/hero/cloth')
src = open(S + '/ref/folk/make_folk.py', encoding='utf-8').read()
src = src.replace("ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))", "ROOT = %r" % R)
import types
mf = types.ModuleType('make_folk_lib'); mf.__file__ = S + '/ref/folk/make_folk.py'
try:
    import make_silk  # noqa
except ImportError:
    ms = types.ModuleType('make_silk'); ms.woven = lambda *a, **k: None; sys.modules['make_silk'] = ms
exec(compile(src, mf.__file__, 'exec'), mf.__dict__)
