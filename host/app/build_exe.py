#!/usr/bin/env python3
"""Build host/app/dist/KratorGallery.exe from krator_gallery.py with PyInstaller (pip install pyinstaller).

The exe stands in for python.exe when it runs the repo's scripts (krator_gallery.run_script), so it carries the whole
standard library, not only what krator_gallery.py imports: a build.py that imports a module nothing here does still
runs. It runs in UTF-8 mode and unbuffered, as host/sitectl.py runs the scripts (PYTHONUTF8), since a frozen
Python ignores the PYTHON* environment variables.

It also carries the packages the builds import beyond the standard library (THIRD_PARTY: core/world/world_data.py
needs numpy since the 2026-12 merge, which East Abyss's build reaches; Pillow and scipy.ndimage are used by the
settlement builds), so the Python building the exe must have them installed (pip install numpy pillow scipy).
"""
import importlib.util, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
LEAVE_OUT = {'idlelib', 'turtledemo', 'test', 'lib2to3', 'ensurepip', 'venv', 'pydoc_data', 'antigravity', 'this',
             '__phello__', 'turtle', 'tkinter.test'}
# what a build.py imports that is not the standard library; PyInstaller's own hooks bring their binaries and plugins
THIRD_PARTY = ['numpy', 'PIL', 'PIL.Image', 'scipy.ndimage', 'scipy.spatial']
# what scipy and numpy reach only through optional imports (their array-API and I/O shims): left out, or a Python
# that has them installed puts torch alone (250 MB) into the exe
LEAVE_OUT |= {'torch', 'torchvision', 'tensorflow', 'jax', 'jaxlib', 'cupy', 'dask', 'sparse', 'numba', 'pandas',
              'pyarrow', 'matplotlib', 'IPython', 'sympy', 'tokenizers', 'transformers', 'huggingface_hub', 'hf_xet',
              'cryptography', 'array_api_strict', 'pytest', 'hypothesis', 'mpmath', 'scikit_learn', 'sklearn'}

SPEC = r'''
from PyInstaller.utils.hooks import collect_submodules
hidden = []
for m in %(modules)r:
    hidden += [m] + collect_submodules(m, filter=lambda n: '.test' not in n and '.idle_test' not in n)
hidden += %(third)r
a = Analysis([%(script)r], hiddenimports=hidden, excludes=%(leave_out)r)
pyz = PYZ(a.pure)
exe = EXE(pyz, a.scripts, a.binaries, a.datas,
          [('u', None, 'OPTION'), ('X utf8', None, 'OPTION')],
          name='KratorGallery', console=False, upx=False)
'''


def stdlib():
    out = []
    for m in sorted(sys.stdlib_module_names):
        if m in LEAVE_OUT or m.startswith('_test'):
            continue
        try:
            if importlib.util.find_spec(m) is not None:   # posix-only modules are absent on Windows
                out.append(m)
        except (ImportError, ValueError):
            pass
    return out


def main():
    absent = [m for m in THIRD_PARTY if importlib.util.find_spec(m.split('.')[0]) is None]
    if absent:   # the exe would build, then fail at the first build.py that imports one
        sys.exit('build_exe: %s not installed in this Python: pip install numpy pillow scipy' % ', '.join(absent))
    spec = os.path.join(HERE, 'build', 'KratorGallery.spec')
    os.makedirs(os.path.dirname(spec), exist_ok=True)
    with open(spec, 'w', encoding='utf-8') as f:
        f.write(SPEC % {'modules': stdlib(), 'script': os.path.join(HERE, 'krator_gallery.py'),
                        'leave_out': sorted(LEAVE_OUT), 'third': THIRD_PARTY})
    r = subprocess.call([sys.executable, '-m', 'PyInstaller', '--noconfirm', '--clean',
                         '--distpath', os.path.join(HERE, 'dist'), '--workpath', os.path.join(HERE, 'build'), spec])
    if r == 0:
        exe = os.path.join(HERE, 'dist', 'KratorGallery.exe')
        print('wrote %s (%.1f MB)' % (exe, os.path.getsize(exe) / 1048576))
    return r


if __name__ == '__main__':
    sys.exit(main())
