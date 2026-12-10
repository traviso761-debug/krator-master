"""A bake's stages cached on disk, reused only while nothing a stage read has changed.

    st = Stage('ground', key={'k': 30, 'box': box})
    D = st.load()                      # None when the cache is missing or stale (it says why)
    if D is None:
        D = st.run(_stage_ground, k, box)

A stage runs under a tracer that records every function it calls in the tools folder (each by file and qualified name) and
every file it opens. Its manifest keeps the source hash of each of those functions, the hash of each traced module's
top-level statements (its constants, its imports, its class bodies' attributes), each opened file's size and mtime, the
key, and the parent stage's manifest hash. load() recomputes them all from the current tree: any change (a called
function edited, a constant, a data file rebuilt, an earlier stage re-run) re-runs the stage. A function the stage did not
call last time cannot change its result without a called function's source changing to call it. Nested functions are
covered by their enclosing function's source.

Not seen: a file read by C code without Python's open (np.fromfile on a path; the bakes here read with open or np.load),
and environment variables (none of the stages reads one). KRATOR_STAGE_CACHE=0 turns the cache off.
"""
import ast
import builtins
import hashlib
import inspect
import json
import os
import pickle
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
CACHE = os.path.join(ROOT, 'openworld', 'xanadu-sphere', '.cache')


def _h(b):
    return hashlib.sha256(b if isinstance(b, bytes) else b.encode('utf-8')).hexdigest()[:20]


def _rel(p):
    return os.path.relpath(os.path.abspath(p), ROOT).replace(os.sep, '/')


_BIND = {}


def _bindings(path):
    """a module's top-level and class-body statements other than functions: [(source, names it binds, names it reads)]"""
    st = os.stat(path)
    hit = _BIND.get(path)
    if hit and hit[0] == (st.st_size, st.st_mtime_ns):
        return hit[1]
    tree = ast.parse(open(path, encoding='utf-8').read())
    out = []

    def add(node, prefix=''):
        binds, reads = set(), set()
        for n in ast.walk(node):
            if isinstance(n, ast.Name):
                (binds if isinstance(n.ctx, ast.Store) else reads).add(n.id)
            elif isinstance(n, ast.Attribute):
                reads.add(n.attr)
            elif isinstance(n, ast.alias):
                binds.add((n.asname or n.name).split('.')[0])
        out.append((prefix + ast.unparse(node), binds, reads))
    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            continue
        if isinstance(node, ast.ClassDef):
            out.append(('class %s(%s)' % (node.name, ','.join(ast.unparse(b) for b in node.bases)), {node.name},
                        {n.id for b in node.bases for n in ast.walk(b) if isinstance(n, ast.Name)}))
            for n in node.body:
                if not isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    add(n, node.name + '.')
            continue
        add(node)
    _BIND[path] = ((st.st_size, st.st_mtime_ns), out)
    return out


def _consts(path, names):
    """the hash of the statements in PATH that bind any of NAMES, closed over the names those statements read"""
    rows = _bindings(path)
    need, seen = set(names), set()
    grew = True
    while grew:
        grew = False
        for q, (_src, binds, reads) in enumerate(rows):
            if q not in seen and binds & need:
                seen.add(q)
                need |= reads
                grew = True
    return _h('\n'.join(rows[q][0] for q in sorted(seen)))


def _code_names(co):
    """every global and attribute name a code object and its nested code read"""
    out = set(co.co_names)
    for c in co.co_consts:
        if hasattr(c, 'co_names'):
            out |= _code_names(c)
    return out


def _module_of(path):
    path = os.path.normcase(os.path.abspath(path))
    for m in list(sys.modules.values()):
        f = getattr(m, '__file__', None)
        if f and os.path.normcase(os.path.abspath(f)) == path:
            return m
    return None


def _func_hash(path, qual):
    """the current source hash of QUAL in the module at PATH, or None when it is gone"""
    m = _module_of(path)
    if m is None:
        return None
    obj = m
    for part in qual.split('.'):
        obj = getattr(obj, part, None)
        if obj is None:
            return None
    if isinstance(obj, property):
        obj = obj.fget
    obj = inspect.unwrap(getattr(obj, '__func__', obj))
    try:
        return _h(inspect.getsource(obj))
    except (OSError, TypeError):
        return None


class Stage:
    def __init__(self, name, key, parent=None, watch=(ROOT,)):
        self.name, self.key, self.parent = name, key, parent
        self.watch = [os.path.normcase(os.path.abspath(w)) for w in watch]
        self.pkl = os.path.join(CACHE, name + '.pkl')
        self.man = os.path.join(CACHE, name + '.json')
        self.manifest = None

    @property
    def digest(self):
        return _h(json.dumps(self.manifest, sort_keys=True)) if self.manifest else None

    def _parent_digest(self):
        return self.parent.digest if self.parent is not None else ''

    def stale(self):
        """why the cache cannot be used, or '' when it can"""
        if os.environ.get('KRATOR_STAGE_CACHE', '1') == '0':
            return 'the cache is off (KRATOR_STAGE_CACHE=0)'
        if not (os.path.exists(self.pkl) and os.path.exists(self.man)):
            return 'no cache'
        m = json.load(open(self.man, encoding='utf-8'))
        if m.get('key') != json.loads(json.dumps(self.key)):
            return 'its key changed'
        if m.get('parent') != self._parent_digest():
            return 'the stage before it changed'
        for path, hh in m['modules'].items():
            p = os.path.join(ROOT, path)
            if not os.path.exists(p) or _consts(p, m['names']) != hh:
                return 'a constant it reads in %s changed' % path
        for fq, hh in m['funcs'].items():
            path, qual = fq.split('::')
            if _func_hash(os.path.join(ROOT, path), qual) != hh:
                return '%s changed' % fq
        for path, (size, mt) in m['files'].items():
            p = os.path.join(ROOT, path) if not os.path.isabs(path) else path
            if not os.path.exists(p):
                return '%s is gone' % path
            s = os.stat(p)
            if s.st_size != size or s.st_mtime_ns != mt:
                return '%s changed' % path
        self.manifest = m
        return ''

    def load(self):
        why = self.stale()
        if why:
            print('  stage %s: runs (%s)' % (self.name, why), flush=True)
            return None
        t = time.time()
        obj = pickle.load(open(self.pkl, 'rb'))
        print('  stage %s: from the cache (%.0f s)' % (self.name, time.time() - t), flush=True)
        return obj

    def run(self, fn, *a, **kw):
        """FN(*A, **KW) under the tracer; the result cached with its manifest"""
        funcs, files = {}, set()
        watch = self.watch

        def prof(frame, event, arg):
            if event != 'call':
                return
            co = frame.f_code
            fn_ = co.co_filename
            if '<' in co.co_qualname or co.co_name == '<module>':
                return
            nf = os.path.normcase(fn_)
            for w in watch:
                if nf.startswith(w):
                    funcs[(fn_, co.co_qualname)] = co
                    return
        real_open = builtins.open

        def opener(file, *oa, **ok):
            if isinstance(file, (str, bytes, os.PathLike)):
                mode = oa[0] if oa else ok.get('mode', 'r')
                if 'r' in mode and '+' not in mode:
                    files.add(os.path.abspath(os.fsdecode(file)))
            return real_open(file, *oa, **ok)
        builtins.open = opener
        mon = getattr(sys, 'monitoring', None)
        tool = None
        if mon is not None:
            # each code object reported once, then switched off (DISABLE): sys.setprofile's callback on every call made the
            # 15 minute ground stage 5 minutes longer
            for t in range(mon.OPTIMIZER_ID - 1, 0, -1):
                if mon.get_tool(t) is None:
                    tool = t
                    break
        if tool is not None:
            def start(co, offset):
                nf = os.path.normcase(co.co_filename)
                if '<' not in co.co_qualname and co.co_name != '<module>':
                    for w in watch:
                        if nf.startswith(w):
                            funcs[(co.co_filename, co.co_qualname)] = co
                            break
                return mon.DISABLE
            mon.use_tool_id(tool, 'stage_cache')
            mon.register_callback(tool, mon.events.PY_START, start)
            mon.set_events(tool, mon.events.PY_START)
        else:
            sys.setprofile(prof)
        try:
            out = fn(*a, **kw)
        finally:
            if tool is not None:
                mon.set_events(tool, 0)
                mon.register_callback(tool, mon.events.PY_START, None)
                mon.free_tool_id(tool)
                mon.restart_events()
            else:
                sys.setprofile(None)
            builtins.open = real_open
        mods, fh = {}, {}
        names = set()
        for co in funcs.values():
            names |= _code_names(co)
        names = sorted(names)
        # every repo module loaded, not only those whose functions ran: a stage can read another module's constant (by
        # name: the statements binding a name any called function reads, closed over what they read)
        for m in list(sys.modules.values()):
            f = getattr(m, '__file__', None)
            if f and f.endswith('.py') and os.path.isfile(f) and any(os.path.normcase(os.path.abspath(f)).startswith(w) for w in watch):
                mods[_rel(f)] = _consts(f, names)
        for path, qual in funcs:
            if not os.path.exists(path):
                continue
            rp = _rel(path)
            hh = _func_hash(path, qual)
            if hh is not None:
                fh['%s::%s' % (rp, qual)] = hh
        fl = {}
        for p in sorted(files):
            if os.path.isfile(p) and not os.path.normcase(p).startswith(os.path.normcase(CACHE)):
                s = os.stat(p)
                rp = _rel(p) if os.path.normcase(p).startswith(os.path.normcase(ROOT)) else p
                fl[rp] = [s.st_size, s.st_mtime_ns]
        self.manifest = {'stage': self.name, 'key': json.loads(json.dumps(self.key)), 'parent': self._parent_digest(),
                         'modules': mods, 'names': names, 'funcs': fh, 'files': fl}
        if os.environ.get('KRATOR_STAGE_CACHE', '1') != '0':
            os.makedirs(CACHE, exist_ok=True)
            t = time.time()
            with open(self.pkl + '.tmp', 'wb') as f:
                pickle.dump(out, f, protocol=pickle.HIGHEST_PROTOCOL)
            os.replace(self.pkl + '.tmp', self.pkl)
            json.dump(self.manifest, open(self.man, 'w', encoding='utf-8', newline='\n'), indent=1, sort_keys=True)
            print('  stage %s: cached (%d functions, %d files; %.0f s to write)' % (self.name, len(fh), len(fl), time.time() - t), flush=True)
        return out
