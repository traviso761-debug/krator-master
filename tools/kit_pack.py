#!/usr/bin/env python3
"""Universal 5-lineage building-kit sealer and [G data] footprint/trade manifest builder (Phase 1, MULTI-KIT-SCOPE.md).

    python3 tools/kit_pack.py --list                          # table of all registered kits, lineages, piece & trade counts
    python3 tools/kit_pack.py --manifest                      # rebuild kits/kits-manifest.json from live sealed kits in Node
    python3 tools/kit_pack.py --check-manifest                # verify kits/kits-manifest.json matches live kits (CI test)
    python3 tools/kit_pack.py --smoke [kitId ...]             # load sealed bundle(s) in Node + THREE, check globals & proto()
    python3 tools/kit_pack.py --bundle <kitId> --out <dir>    # write <dir>/<kitId>.bundle.js

Why this exists:
  Krator's cultural building kits span 5 distinct engine lineages (core/engine, Ancients+Vernacular, Xanadu/Qiblai,
  Yuni/Locus/Post-Apoc, Master Catalog) whose raw fragments collide on globals (MAT, KIT, REG, DEFS, F, WORLD, KMAT).
  kit_pack.py reads every kit IN PLACE (never copying src/) and wraps it in a leak-free closure implementing one uniform
  contract for KRATOR_KITS (core/kits/10-core-kits.js):

      { id, name, culture, lineage, pack, dims(), proto(key, v, opt), bind(KMAT), trades, errors }

  And it extracts a single lightweight (~120 KB) [G data] manifest (kits/kits-manifest.json) holding every kit's exact
  building footprints (w, d, h, fw, fd, variants, wealth, family, types, doorH, access) and Voth-census trade mappings
  so KCITY and SIM can lay out settlements with 1..N dynamically unlocked kits without loading 3D bundles up front.
"""
import argparse, glob, importlib.util, json, os, re, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
MANIFEST_OUT = os.path.join(ROOT, 'kits', 'kits-manifest.json')
# core/modhouse's opt-in helpers (README "The opt-in helpers", PROPOSALS.md P1-P11): loaded after 10-core-modhouse.js wherever a
# bundle loads it. Each only adds functions to KMODHOUSE; no record calls one, so a pack's houses are the same (kits/<kit>/tests/test-mod-p.js)
MODHOUSE_HELPERS = ('30-modhouse-lot.js', '40-modhouse-ids.js', '50-modhouse-ix.js', '60-modhouse-states.js', '64-modhouse-layout.js',
                    '66-modhouse-materials.js', '80-modhouse-facade.js', '90-modhouse-stack.js')
NL = '\n'


def rd(p):
    with open(p, encoding='utf-8') as fh:
        return fh.read()


def rel(p):
    return os.path.relpath(p, ROOT).replace(os.sep, '/')


def safe(js):
    return js.replace('</script', '<\\/script').replace('<script', '<\\x73cript')


def find_node():
    n = os.environ.get('NODE') or shutil.which('node')
    if n:
        return n
    for p in ('/usr/local/bin/node', '/usr/bin/node'):
        if os.path.exists(p):
            return p
    raise RuntimeError('node binary not found')


def find_three():
    for cand in ('biomes/sedesert/three.min.js', 'settlements/voth/three.min.js', 'kits/ancients/three.min.js'):
        p = os.path.join(ROOT, *cand.split('/'))
        if os.path.isfile(p) and os.path.getsize(p) > 50000:
            return p
    for p in sorted(glob.glob(os.path.join(ROOT, '**', 'three.min.js'), recursive=True)):
        if os.path.getsize(p) > 50000:
            return p
    raise RuntimeError('local three.min.js not found (Git LFS pointer?)')


def load_trades_map(kit_spec):
    """Read Voth-census *_TRADES table for a kit (via tools/check_trades.py) -> {trade: [keys...]}."""
    tdir = kit_spec.get('trades_dir')
    tfile = kit_spec.get('trades_file')
    if not tdir and not tfile:
        return {}
    if HERE not in sys.path:
        sys.path.insert(0, HERE)
    import check_trades
    path = os.path.join(ROOT, *tfile.split('/')) if tfile else check_trades.find_table(os.path.join(ROOT, *tdir.split('/')))
    if not path or not os.path.isfile(path):
        return {}
    T = check_trades.load_table(path)
    kfilter = kit_spec.get('key_filter')
    out = {}
    for r in T.get('rows', []):
        trade = r.get('trade')
        if not trade or r.get('na'):
            continue
        keys = list(r.get('keys') or [])
        set_field = kit_spec.get('trades_field')
        if set_field and isinstance(r.get(set_field), list):
            keys = list(r[set_field])
        elif not keys:
            for f, v in r.items():
                if f not in ('trade', 'na', 'gap', 'note') and isinstance(v, list) and all(isinstance(x, str) for x in v):
                    keys += v
        if kfilter:
            rx = re.compile(kfilter)
            keys = [k for k in keys if rx.search(k)]
        kmap = kit_spec.get('trades_key_map')
        if kmap:
            keys = [kmap.get(k, k) for k in keys]
        seen = []
        for k in keys:
            if k not in seen:
                seen.append(k)
        if seen:
            out[trade] = seen
    return out


# ==============================================================================
# SEAL HELPERS SHARED BY ALL 5 ENGINE LINEAGES
# ==============================================================================
# Both `window` and `globalThis` inside the IIFE point to the closure's Proxy (_KP_WIN), while _HOST_ROOT holds the
# real host global so _texPending and KRATOR_KITS.register reach the page cleanly with zero leaked globals.
WINDOW_PROXY_HEAD = r'''
var _KP_ERRS = [], _KP_WIN = {}, _KP_TEXRESET = false;
var window = new Proxy(_HOST_ROOT.window || _HOST_ROOT, {
  get: function (t, k) {
    if (k === 'window' || k === 'self' || k === 'globalThis') return window;
    if (k === 'addEventListener' || k === 'removeEventListener') return function () {};
    if (Object.prototype.hasOwnProperty.call(_KP_WIN, k)) return _KP_WIN[k];
    var v = t[k];
    return typeof v === 'function' && !/^[A-Z]/.test(String(k)) ? v.bind(t) : v;
  },
  set: function (t, k, v) {
    if (k === 'onerror' || k === 'onunhandledrejection') return true;
    if (k === '_texPending') {
      if (v === 0 && typeof t._texPending === 'number' && !_KP_TEXRESET) { _KP_TEXRESET = true; return true; }
      t._texPending = v;
      return true;
    }
    _KP_WIN[k] = v;
    return true;
  }
});
var self = window;
var globalThis = window;
var document = (function () {
  var D = _HOST_ROOT.document;
  function mkCtx() {
    return {
      canvas: { width: 64, height: 64 }, fillStyle: '#000', strokeStyle: '#000', lineWidth: 1, globalAlpha: 1,
      globalCompositeOperation: 'source-over', font: '10px sans-serif', textAlign: 'left', textBaseline: 'alphabetic',
      fillRect: function () {}, clearRect: function () {}, strokeRect: function () {}, beginPath: function () {},
      closePath: function () {}, moveTo: function () {}, lineTo: function () {}, bezierCurveTo: function () {},
      quadraticCurveTo: function () {}, arc: function () {}, arcTo: function () {}, ellipse: function () {},
      rect: function () {}, fill: function () {}, stroke: function () {}, clip: function () {}, save: function () {},
      restore: function () {}, translate: function () {}, rotate: function () {}, scale: function () {},
      setTransform: function () {}, transform: function () {}, fillText: function () {}, strokeText: function () {},
      measureText: function (s) { return { width: String(s || '').length * 6 }; },
      drawImage: function () {}, putImageData: function () {}, setLineDash: function () {},
      createLinearGradient: function () { return { addColorStop: function () {} }; },
      createRadialGradient: function () { return { addColorStop: function () {} }; },
      createPattern: function () { return {}; },
      createImageData: function (w, h) { var n = Math.max(4, (w | 0) * (h | 0) * 4); return { width: w | 0, height: h | 0, data: new Uint8ClampedArray(n) }; },
      getImageData: function (x, y, w, h) { var n = Math.max(4, (w | 0) * (h | 0) * 4); return { width: w | 0, height: h | 0, data: new Uint8ClampedArray(n) }; }
    };
  }
  function mkEl(tag) {
    if (String(tag).toLowerCase() === 'canvas') {
      return { width: 64, height: 64, style: {}, getContext: function () { return mkCtx(); }, toDataURL: function () { return 'data:image/png;base64,'; } };
    }
    return { style: {}, textContent: '', innerHTML: '', appendChild: function () {}, removeChild: function () {}, setAttribute: function () {}, addEventListener: function () {}, classList: { add: function () {}, remove: function () {}, toggle: function () {} } };
  }
  return {
    getElementById: function (id) { return (D && D.getElementById && D.getElementById(id)) || mkEl('div'); },
    querySelector: function () { return mkEl('div'); },
    querySelectorAll: function () { return []; },
    createElement: function (n) { return (D && D.createElement) ? D.createElement(n) : mkEl(n); },
    createElementNS: function (_ns, n) { return (D && D.createElementNS) ? D.createElementNS(_ns, n) : mkEl(n); },
    body: mkEl('body'), head: mkEl('head'), documentElement: mkEl('html'),
    addEventListener: function () {}
  };
})();
var location = _HOST_ROOT.location || { search: '', hash: '', pathname: '/', href: 'http://localhost/' };
var URLSearchParams = _HOST_ROOT.URLSearchParams || function () { return { get: function () { return null; }, has: function () { return false; } }; };
'''

IIFE_OPEN = '(function(_HOST_ROOT){' + NL
IIFE_CLOSE = '})(typeof globalThis !== "undefined" ? globalThis : window);' + NL


def _load_mod(name, path):
    sp = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(sp)
    sp.loader.exec_module(m)
    return m


def _bind_core_vars(bn, txt=''):
    """After a core IIFE attaches its namespace onto window (_KP_WIN), bind it as a lexical var inside the closure."""
    binds = {
        '06-core-khook.js': ('KHOOK', 'var KHOOK = _KP_WIN.KHOOK || _HOST_ROOT.KHOOK;'),
        '06b-core-kcolor.js': ('KCOLOR', 'var KCOLOR = _KP_WIN.KCOLOR || _HOST_ROOT.KCOLOR;'),
        '08-core-rand.js': ('KRAND', 'var KRAND = _KP_WIN.KRAND || _HOST_ROOT.KRAND;'),
        '20-core-space.js': ('KSPACE', 'var KSPACE = _KP_WIN.KSPACE || _HOST_ROOT.KSPACE;'),
        '10-core-door.js': ('KDOOR', 'var KDOOR = _KP_WIN.KDOOR;'),
        '20-core-glass.js': ('KGLASS', 'var KGLASS = _KP_WIN.KGLASS;'),
        '30-core-door-leaf.js': ('KDOORLEAF', 'var KDOORLEAF = _KP_WIN.KDOORLEAF;'),
        '23-mat-record.js': ('KMAT', 'var KMAT = _KP_WIN.KMAT;'),
        '24-tex-def.js': ('TEX', 'var TEX = _KP_WIN.TEX;'),
        '39-core-cavern.js': ('KCAVERN', 'var KCAVERN = _KP_WIN.KCAVERN;'),
        '10-camp-cultures.js': ('KCAMP', 'var KCAMP = _KP_WIN.KCAMP;'),
        '10-hamlet-wood.js': ('KHAMLET', 'var KHAMLET = _KP_WIN.KHAMLET;'),
        '10-core-drawn.js': ('KDRAWN', 'var KDRAWN = _KP_WIN.KDRAWN;'),
        '20-core-water.js': ('WATER', 'var WATER = _KP_WIN.WATER;'),
        '50-core-tags.js': ('KTAGS', 'var KTAGS = _KP_WIN.KTAGS;'),
        '10-pueblo-plan.js': ('KPUEBLO', 'var KPUEBLO = _KP_WIN.KPUEBLO;'),
        '20-core-walk.js': ('KWALK', 'var KWALK = _KP_WIN.KWALK;'),
        '35-core-strata.js': ('KSTRATA', 'var KSTRATA = _KP_WIN.KSTRATA;'),
        '37c-core-rubble.js': ('KRUBBLE', 'var KRUBBLE = _KP_WIN.KRUBBLE;'),
        '10-core-mask.js': ('KMASK', 'var KMASK = _KP_WIN.KMASK;'),
        '10-core-sched.js': ('KSCHED', 'var KSCHED = _KP_WIN.KSCHED;'),
        '10-core-modhouse.js': ('KMODHOUSE', 'var KMODHOUSE = _KP_WIN.KMODHOUSE || _HOST_ROOT.KMODHOUSE;'),
        '10-core-hall.js': ('KHALL', 'var KHALL = _KP_WIN.KHALL;'),   # core/hall (a halls pack)
    }
    if bn in binds:
        sym, stmt = binds[bn]
        # core/hall names its namespace inside its own closure (const KHALL), so the file does not bind it at the top
        if sym != 'KHALL' and txt and re.search(r'\b(?:var|let|const)\s+' + re.escape(sym) + r'\b', txt):
            return ''
        return stmt + NL
    if re.match(r'\d+.*ruin.*\.js$', bn):
        if txt and re.search(r'\b(?:var|let|const)\s+KRUINS\b', txt):
            return ''
        return 'var KRUINS = _KP_WIN.KRUINS;' + NL
    return ''


STAMP_MATS_JS = (
    '(function(){ function _st(M){ if(!M||typeof M!=="object")return; Object.keys(M).forEach(function(fk){'
    ' var m=M[fk]; if(m&&m.isMaterial&&m.userData&&!m.userData.fam)m.userData.fam=fk; }); }'
    ' try{_st(MAT);}catch(_e){} try{_st(BMAT);}catch(_e){} try{if(MP)_st(MP.MAT);}catch(_e){}'
    ' try{if(AV)_st(AV.MAT);}catch(_e){} try{if(DASRI)_st(DASRI.MAT);}catch(_e){} try{if(TG)_st(TG.MAT);}catch(_e){}'
    ' try{if(_XAK)_st(_XAK.MAT);}catch(_e){} try{if(_KB)_st(_KB.MAT);}catch(_e){} try{if(HYKB)_st(HYKB.MAT);}catch(_e){}'
    ' try{if(KTRANSIT)_st(KTRANSIT.MAT);}catch(_e){} try{if(_PA)_st(_PA.MAT);}catch(_e){}'
    ' try{if(typeof JMAT!=="undefined"&&JMAT){var _jf=(typeof JJ_LIB_FAMILY!=="undefined"&&JJ_LIB_FAMILY)||{};Object.keys(JMAT).forEach(function(fk){var m=JMAT[fk];if(m&&m.isMaterial&&m.userData&&!m.userData.fam)m.userData.fam=_jf[fk]||fk;});}}catch(_e){}'
    ' try{if(typeof NOMAD!=="undefined"&&NOMAD&&NOMAD.MAT){Object.keys(NOMAD.MAT).forEach(function(fk){var e=NOMAD.MAT[fk],m=e&&(e.m||e);if(m&&m.isMaterial&&m.userData&&!m.userData.fam)m.userData.fam=fk;});}}catch(_e){}'
    ' try{if(typeof FAMMAT!=="undefined"&&FAMMAT)_st(FAMMAT);}catch(_e){} })();' + NL
)


def _concat_bound(files):
    chunks = []
    for f in files:
        txt = rd(f)
        bn = os.path.basename(f)
        chunks.append('/* ---- %s ---- */%s%s%s;%s' % (rel(f), NL, txt, NL, NL))
        b = _bind_core_vars(bn, txt)
        if b:
            chunks.append(b)
        if any(tok in bn.lower() for tok in ('mat', 'kit', 'surf', 'facade')):
            chunks.append(STAMP_MATS_JS)
    return ''.join(chunks)


def _register_tail(kit_id, api_expr):
    return (
        STAMP_MATS_JS +
        'var _API = ' + api_expr + ';' + NL +
        'if (_HOST_ROOT && _HOST_ROOT.KRATOR_KITS && _HOST_ROOT.KRATOR_KITS.register) {' + NL +
        '  _HOST_ROOT.KRATOR_KITS.register(' + json.dumps(kit_id) + ', _API);' + NL +
        '}' + NL +
        'return _API;' + NL
    )


# ==============================================================================
# LINEAGE 1: core/engine (Scyvoi-derived kits + Zeijani fork + Tungang)
# ==============================================================================
CE_SKIP = {
    '00-head.html', '81-sky.js', '89-rows.js', '90-scene.js', '90h-is-shore.js',
    '91-probe.js', '91f-furnish.js', '91i-interiors.js', '91n-night.js', '91t-tn-interiors.js',
    '92-camera.js', '92-world.js', '93-anim.js', '96-views.js', '98-take.js', '98r-host-geomap.js',
    '99-host-take.js', '99-host-tn.js', '99-tail.html'
}


def _seal_core_engine(spec):
    kit_id = spec['id']
    kit_dir = os.path.join(ROOT, *spec['dir'].split('/'))
    src_dir = os.path.join(kit_dir, 'src')
    fork = spec.get('fork', False)

    fs = {}
    extra_core = ('space', 'tags') if (spec.get('needs_pueblo') or spec.get('needs_water') or spec.get('needs_door_tags')) else ()
    base_dirs = ('shader', 'rand', 'materials/record', 'door') + extra_core + (('walk', 'sockets') if fork else ())
    for d in base_dirs:
        cd = os.path.join(ROOT, 'core', *d.split('/'))
        if os.path.isdir(cd):
            for f in sorted(os.listdir(cd)):
                if f[0].isdigit() and f.endswith('.js') and not f.startswith('9'):
                    fs[f] = os.path.join(cd, f)
    if fork:
        fs['39-core-cavern.js'] = os.path.join(ROOT, 'core', 'terrain', '39-core-cavern.js')
    if spec.get('needs_pueblo'):
        pdir = os.path.join(ROOT, 'core', 'pueblo')
        if os.path.isdir(pdir):
            for f in sorted(os.listdir(pdir)):
                if f[0].isdigit() and f.endswith('.js') and not f.startswith('9'):
                    fs[f] = os.path.join(pdir, f)
    if spec.get('needs_water'):
        fs['10-core-drawn.js'] = os.path.join(ROOT, 'core', 'drawn', '10-core-drawn.js')
        for wf in ('20-core-water.js', '22-core-water-flow.js', '50-core-water-draw.js', '51-core-water-kinds.js'):
            fs[wf] = os.path.join(ROOT, 'core', 'water', wf)
    if spec.get('needs_ruins'):
        rd_dir = os.path.join(ROOT, 'core', 'ruins')
        if os.path.isdir(rd_dir):
            for f in sorted(os.listdir(rd_dir)):
                if f[0].isdigit() and f.endswith('.js'):
                    fs[f] = os.path.join(rd_dir, f)
    if spec.get('needs_camp'):
        for d in ('space', 'camp'):
            cd = os.path.join(ROOT, 'core', d)
            if os.path.isdir(cd):
                for f in sorted(os.listdir(cd)):
                    if f[0].isdigit() and f.endswith('.js'):
                        fs[f] = os.path.join(cd, f)
    if kit_id == 'tents':
        for d in ('tags', 'furnish'):
            cd = os.path.join(ROOT, 'core', d)
            if os.path.isdir(cd):
                for f in sorted(os.listdir(cd)):
                    if f[0].isdigit() and f.endswith('.js') and not f.startswith('9'):
                        fs[f] = os.path.join(cd, f)
        fs['40-tk-tentkit.js'] = os.path.join(ROOT, 'kits', 'scyvoi', 'src', '40-tk-tentkit.js')
        fs['38-symbols.js'] = os.path.join(ROOT, 'core', 'sockets', '38-symbols.js')
    if spec.get('needs_covered'):
        fs['36-city-covered.js'] = os.path.join(ROOT, 'core', 'city', '36-city-covered.js')
    if spec.get('needs_hamlet'):
        hdir = os.path.join(ROOT, 'core', 'hamlet')
        for f in sorted(os.listdir(hdir)):
            if re.match(r'\d\d-hamlet-.*\.js$', f) and f < '40' and f != '32-hamlet-platform.js':
                fs[f] = os.path.join(hdir, f)

    if not fork:
        sys.path.insert(0, os.path.join(ROOT, 'core', 'engine'))
        import engine as kengine
        for f, p in kengine.paths().items():
            if f.endswith('.js') and f not in CE_SKIP and not f.startswith('9'):
                fs[f] = p
    else:
        fs['36o-open.js'] = os.path.join(ROOT, 'core', 'engine', '36o-open.js')

    skip_prefixes = ('39-', '89-', '9') if spec.get('skip_39') else ('89-', '9')
    for f in sorted(os.listdir(src_dir)):
        if kit_id == 'tents' and f == '88-tn-emblem.js':
            continue
        if f[0].isdigit() and f.endswith('.js') and f not in CE_SKIP and not f.startswith(skip_prefixes):
            fs[f] = os.path.join(src_dir, f)
    if kit_id == 'tents':
        fs['91f-furnish.js'] = os.path.join(ROOT, 'core', 'engine', '91f-furnish.js')
        fs['91t-tn-interiors.js'] = os.path.join(src_dir, '91t-tn-interiors.js')

    for rf in spec.get('resources', ()):
        fs[rf] = os.path.join(ROOT, 'kits', 'resources', 'src', rf)
    for ef in spec.get('extra_src', ()):
        fs[os.path.basename(ef)] = os.path.join(ROOT, *ef.split('/'))
    extra_dir = os.path.join(kit_dir, 'extra')
    if os.path.isdir(extra_dir):
        mod_js = [f for f in sorted(os.listdir(extra_dir)) if f.startswith('88') and f.endswith('.js')]
        if mod_js:
            fs['20-core-space.js'] = os.path.join(ROOT, 'core', 'space', '20-core-space.js')
            for mf in ('10-core-modhouse.js', '20-modhouse-donors.js') + MODHOUSE_HELPERS:
                fs[mf] = os.path.join(ROOT, 'core', 'modhouse', mf)
            for mf in mod_js:
                fs[mf] = os.path.join(extra_dir, mf)

    ordered = [fs[k] for k in sorted(fs)]
    sources = [rel(p) for p in ordered]

    extra_head = ''
    if spec.get('fauna'):
        fdir = os.path.join(ROOT, 'kits', 'fauna')
        if fdir not in sys.path:
            sys.path.insert(0, fdir)
        import fauna_bundle
        extra_head += '/* ---- kits/fauna ---- */' + NL + fauna_bundle.bundle(spec['fauna']) + NL + 'var KratorFauna = _KP_WIN.KratorFauna || KratorFauna;' + NL
        sources.append('kits/fauna/fauna_bundle.py')
    if spec.get('interiors'):
        ix_bundle = _load_mod('_ix_kit_bundle', os.path.join(ROOT, 'kits', 'interiors', 'kit_bundle.py'))
        extra_head += '/* ---- kits/interiors ---- */' + NL + ix_bundle.bundle(spec['interiors']) + NL + 'var KratorInteriors = _KP_WIN.KratorInteriors || KratorInteriors;' + NL
        sources.append('kits/interiors/kit_bundle.py')
    if fork:
        extra_head += 'var KWALK = _KP_WIN.KWALK;' + NL
    if kit_id == 'tents':
        fb_mod = _load_mod('_tn_furn_bundle', os.path.join(ROOT, 'kits', 'catalog', 'furniture_bundle.py'))
        ix_bundle = _load_mod('_ix_kit_bundle', os.path.join(ROOT, 'kits', 'interiors', 'kit_bundle.py'))
        tn_furn_cultures = ['generic', 'generic-goods', 'scyvoi', 'nomad', 'ashnomad', 'beast-rider', 'iziz',
                            'republican', 'xanadu', 'islander', 'scrap', 'post-apoc', 'eternian',
                            'jimjam', 'rustic', 'kimr', 'dalab', 'fellgang']
        extra_head += (
            '/* ---- kits/catalog ---- */' + NL + fb_mod.bundle(tn_furn_cultures) + NL +
            'var KratorFurniture = _KP_WIN.KratorFurniture || KratorFurniture;' + NL +
            'if (KratorFurniture && KratorFurniture.setForm) KratorFurniture.setForm({ chamfer: 0.006, grain: true });' + NL +
            '/* ---- kits/interiors (tents) ---- */' + NL + ix_bundle.bundle(['tents']) + NL +
            'var KratorInteriors = _KP_WIN.KratorInteriors || KratorInteriors;' + NL +
            'var ROOM = _KP_WIN.ROOM || (typeof ROOM !== "undefined" ? ROOM : null);' + NL +
            'var furnishRoom = _KP_WIN.furnishRoom || (typeof furnishRoom !== "undefined" ? furnishRoom : null);' + NL
        )
        sources.extend(['kits/catalog/furniture_bundle.py', 'kits/interiors/kit_bundle.py'])

    trades = load_trades_map(spec)
    b_only_js = 'if (d.cls === "resource" || /^node-/.test(k) || /^res[_-]/.test(k)) return;' if spec.get('buildings_only') else ''
    furn_stub_js = '' if kit_id == 'tents' else (
        'var SVF = { WEALTH: {}, missing: {}, placed: [] };' + NL +
        'function svfNewBatch() {} function FURNISH() { return null; } function FURNISH_HANG() { return null; }' + NL +
        'function svfH(key, v, dflt) { return dflt; }' + NL +
        'function zjItem(key) { var S = (typeof KratorInteriors !== "undefined" && KratorInteriors && KratorInteriors.sets && KratorInteriors.sets.byName && KratorInteriors.sets.byName.zeijani) || null; var it = S && S.byKey && S.byKey[key]; return it && !it.skip ? it : null; }' + NL +
        'var KratorFurniture = { FURN_BY_KEY: {}, has: function () { return false; }, entryDims: function () { return { w: 1, d: 1, h: 1 }; }, setDetail: function () {} };' + NL
    )
    head = (
        WINDOW_PROXY_HEAD +
        'var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } };' + NL +
        'var KCITY = {}, KCAMP = {}, KHAMLET = { CULTURES: {} }, KRUINS = {}, tkStake, tkGuy;' + NL +
        '_KP_WIN.KCITY = KCITY; _KP_WIN.KCAMP = KCAMP; _KP_WIN.KHAMLET = KHAMLET; _KP_WIN.KRUINS = KRUINS;' + NL +
        'var buildWorld = function () { return null; }, WORLD = new THREE.Group();' + NL +
        'var IS_SEA = { level: -0.9, floor: -3.8, shoreZ: null, beach: 5, slope: 9 };' + NL +
        furn_stub_js
    )
    tents_dress_js = '' if kit_id != 'tents' else (
        'var _TN_DRESS_PROTOS = {' + NL +
        '  "tn-dress-kimr":      { base: "tn-cone-m",     dress: "kimr",      role: "family", name: "Kimr Twsgr-Hide & Mammoth-Bone Lodge" },' + NL +
        '  "tn-dress-dalab":     { base: "tn-marquee-m",  dress: "dalab",     role: "chief",  name: "Dalab Stepped-Fret Expedition Pavilion" },' + NL +
        '  "tn-dress-fellgangs": { base: "tn-roundend-m", dress: "fellgangs", role: "family", name: "Fellgangs Tarred-Oilcloth & Maud-Plaid Tent" },' + NL +
        '  "tn-dress-jimjam":    { base: "tn-marquee-m",  dress: "jimjam",    role: "chief",  name: "Jimjam Monsoon-Cotton Caravan Pavilion" },' + NL +
        '  "tn-dress-freeclans": { base: "tn-bell-m",     dress: "freeclans", role: "family", name: "Free Clans Greased-Wool & Tartan Bell Tent" },' + NL +
        '  "tn-dress-freeland":  { base: "tn-roundend-m", dress: "freeclans", role: "chief",  name: "Freeland Clan-Moot Tartan Long-Tent" },' + NL +
        '  "tn-dress-yuni":      { base: "tn-ridge-m",    dress: "yuni",      role: "family", name: "Yuni Ranger Ochre-Oilskin Ridge Tent" }' + NL +
        '};' + NL
    )
    tail = (
        'reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };' + NL +
        'if (typeof vnHole === "undefined") { _KP_WIN.vnHole = function (x, y, z, ry, w, h, door) { var C = VERN.cur; if (!C || !C.hollow) return false; var F = vnFaceOf(x, y, z, ry); if (!F) return false; F.B.ops.push({ face: F.face, u: F.u, w: w, y0: y - F.B.y, y1: y - F.B.y + h, door: !!door }); if (door) { [0.3, 0.6, 0.9, 1.2].some(function (d) { var q = loc(x, z, 0, -d, ry), F2 = vnFaceOf(q[0], y, q[1], ry + Math.PI); if (F2 && F2.B !== F.B) { F2.B.ops.push({ face: F2.face, u: F2.u, w: w, y0: y - F2.B.y, y1: y - F2.B.y + h, door: true }); return true; } return false; }); } return true; }; var vnHole = _KP_WIN.vnHole; }' + NL +
        'if (typeof vnPatchClear === "undefined") { _KP_WIN.vnPatchClear = function (x, y, z, ry, w, h, n, holes) { var C = VERN.cur; if (!C || !C.hollow) return vnPatch(x, y, z, ry, w, h, n); var ITEMS = ["vSheet", "vSheet", "vPlate", "vPlateW", "vBoard"]; for (var i = 0; i < n; i++) { var lx = rr(-w / 2 + 0.8, w / 2 - 0.8), ly = y + rr(0.6, h - 0.6), pw = rr(1.2, 2.8), ph = rr(0.9, 2.2), p = loc(x, z, lx, 0.09 + i * 0.012, ry), it = vPick(ITEMS), q = vQ(ry, 0, rr(-0.09, 0.09)); if (holes.some(function (o) { return Math.abs(lx - o[0]) < (pw + o[1]) / 2 && ly - ph / 2 < o[3] && ly + ph / 2 > o[2]; })) continue; kput(it, [p[0], ly, p[1]], q, [pw, ph, 1], null); } }; var vnPatchClear = _KP_WIN.vnPatchClear; }' + NL +
        'if (typeof vnCorniceBand === "undefined") { _KP_WIN.vnCorniceBand = function (item, x, y, z, w, d, ry, c, steps, cap, t) { var C = VERN.cur; if (!C || !C.hollow) return vnCornice(item, x, y, z, w, d, ry, c, steps, cap); steps = steps || 2; var yy = y; for (var k = 0; k < steps; k++) { var o2 = 0.18 + 0.22 * k; vnBand(item, x, yy, z, w + 2 * o2, 0.32, d + 2 * o2, ry, c, o2 + t); yy += 0.32; } if (cap !== false) vnBand(item, x, yy, z, w + 0.1, 0.26, d + 0.1, ry, c && c.clone().multiplyScalar(1.08), 0.05 + t); return yy + 0.26; }; var vnCorniceBand = _KP_WIN.vnCorniceBand; }' + NL +
        tents_dress_js +
        'if (typeof svLeaf === "function") {' + NL +
        '  var _svLeafOrig = svLeaf;' + NL +
        '  svLeaf = function (x, y, z, yaw, w, h, o) {' + NL +
        '    var d0 = typeof PLACE_DRY !== "undefined" ? PLACE_DRY : 0;' + NL +
        '    if (typeof PLACE_DRY !== "undefined") PLACE_DRY = 0;' + NL +
        '    try { return _svLeafOrig(x, y, z, yaw, w, h, o); }' + NL +
        '    finally { if (typeof PLACE_DRY !== "undefined") PLACE_DRY = d0; }' + NL +
        '  };' + NL +
        '}' + NL +
        'var _VMAP = ' + json.dumps(spec.get('variant_counts') or {}, sort_keys=True) + ';' + NL +
        'function _ceDims() {' + NL +
        '  var out = {};' + NL +
        '  if (typeof DEFS !== "undefined" && DEFS) {' + NL +
        '    Object.keys(DEFS).forEach(function (k) {' + NL +
        '      var d = DEFS[k]; if (!d) return; ' + b_only_js + NL +
        '      var w = +(d.w == null ? (d.size && d.size[0]) || 6 : d.w);' + NL +
        '      var dp = +(d.d == null ? (d.size && d.size[2]) || w : d.d);' + NL +
        '      var h = +(d.h == null ? (d.size && d.size[1]) || 6 : d.h);' + NL +
        '      out[k] = { w: w, d: dp, h: h, name: d.name || d.label || k, family: d.family || d.cat || d.row || "misc",' + NL +
        '        cls: d.cls || undefined, frag: d.frag || undefined,' + NL +
        '        aerial: !!(d.aerial || (d.tags && (d.tags.aerial || d.tags.hanging))),' + NL +
        '        rockCut: !!(d.rockCut || (d.tags && d.tags.rockCut)),' + NL +
        '        types: [].concat(d.types || (d.tags && d.tags.types) || (d.tags && d.tags.type) || []), wealth: d.wealth != null ? d.wealth : (d.tags && d.tags.wealth != null ? d.tags.wealth : 0.5),' + NL +
        '        variants: _VMAP[k] || d.variants || d.alts || 2 };' + NL +
        '    });' + NL +
        '    if (typeof _TN_DRESS_PROTOS !== "undefined") {' + NL +
        '      Object.keys(_TN_DRESS_PROTOS).forEach(function (dk) {' + NL +
        '        var info = _TN_DRESS_PROTOS[dk], bd = DEFS[info.base]; if (!bd) return;' + NL +
        '        out[dk] = { w: +(bd.w || 6), d: +(bd.d || 6), h: +(bd.h || 4), name: info.name, family: "dressed-tent", types: ["dwelling", "tent", info.dress], wealth: 0.6, variants: 1 };' + NL +
        '      });' + NL +
        '    }' + NL +
        '  }' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _ceProto(key, v) {' + NL +
        '  var dpInfo = (typeof _TN_DRESS_PROTOS !== "undefined" && _TN_DRESS_PROTOS[key]) || null;' + NL +
        '  var bkey = dpInfo ? dpInfo.base : key;' + NL +
        '  if (typeof DEFS === "undefined" || !DEFS[bkey] || typeof place !== "function") return null;' + NL +
        '  var d = DEFS[bkey], G = new THREE.Group(); G.name = key + "#" + (v | 0);' + NL +
        '  if (typeof GB !== "undefined") { GB = {}; GTARGET = GB; }' + NL +
        '  if (typeof REG !== "undefined") REG.length = 0;' + NL +
        '  if (typeof SV_LIFE !== "undefined") SV_LIFE.length = 0;' + NL +
        '  if (typeof halosReset === "function") halosReset();' + NL +
        '  if (typeof SMOKES !== "undefined") SMOKES = [];' + NL +
        '  if (typeof GSTAT !== "undefined") GSTAT.tris = 0;' + NL +
        '  if (typeof SBS !== "undefined") SBS.length = 0;' + NL +
        '  if (typeof SB !== "undefined") SB = null;' + NL +
        '  if (typeof resetCM === "function") resetCM();' + NL +
        '  if (typeof saReset === "function") saReset();' + NL +
        '  if (typeof IE_MILLS !== "undefined") IE_MILLS.length = 0;' + NL +
        '  if (typeof svOpenReset === "function") svOpenReset();' + NL +
        '  if (typeof KWALK !== "undefined" && KWALK && KWALK.clear) KWALK.clear();' + NL +
        '  if (typeof cvNew === "function") { if (typeof CV_OPTS !== "undefined") CV_OPTS.skipMass = true; cvNew(); }' + NL +
        '  if (typeof CULT !== "undefined" && CULT && CULT.packs && CULT.packs.zeijani) CULT.cur = CULT.packs.zeijani;' + NL +
        '  if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  if (typeof SV_OPEN !== "undefined" && SV_OPEN && SV_OPEN.leaves) SV_OPEN.leaves.length = 0;' + NL +
        '  var furnishTent = (typeof _TN_DRESS_PROTOS !== "undefined") && !/^tn-camp-/.test(bkey);' + NL +
        '  if (furnishTent) { if (typeof svTagsReset === "function") svTagsReset(); if (typeof svfNewBatch === "function") svfNewBatch(); }' + NL +
        '  var dry = typeof PLACE_DRY !== "undefined" ? PLACE_DRY : 0; if (typeof PLACE_DRY !== "undefined") PLACE_DRY = furnishTent ? 0 : 1;' + NL +
        '  var rec = null, po = dpInfo ? { y: 0, v: v | 0, dress: dpInfo.dress, role: dpInfo.role, world: 7, cell: 3, index: 1 } : { y: 0, v: v | 0 };' + NL +
        '  try { rec = place(bkey, 0, 0, 0, po); } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; }' + NL +
        '  finally { if (typeof PLACE_DRY !== "undefined") PLACE_DRY = dry; }' + NL +
        '  if (typeof flushBuckets === "function") flushBuckets(GB, G, false);' + NL +
        '  if (furnishTent && typeof SVF !== "undefined" && SVF && SVF.batch && typeof SVF.batch.flush === "function") {' + NL +
        '    var fg = SVF.batch.flush(G);' + NL +
        '    if (fg) fg.traverse(function (m) {' + NL +
        '      if (!m.isMesh || !m.material) return;' + NL +
        '      if (typeof KFURN !== "undefined" && KFURN.linearColours) KFURN.linearColours(m.geometry);' + NL +
        '      m.material.userData = m.material.userData || {};' + NL +
        '      var tf = m.material.userData.texFamily, ff = m.material.userData.family;' + NL +
        '      m.material.userData.fam = "f_" + (tf || ff || "wood");' + NL +
        '      m.material.userData.fallbackFam = "f_" + (ff || "wood");' + NL +
        '    });' + NL +
        '  }' + NL +
        '  if (typeof IE_MILLS !== "undefined" && IE_MILLS.length && typeof ieMillFlush === "function") ieMillFlush(G);' + NL +
        '  if (typeof saFlush === "function") saFlush(G);' + NL +
        '  var kdoors = (typeof KDOOR !== "undefined" && KDOOR && Array.isArray(KDOOR.list)) ? KDOOR.list.map(function (R) {' + NL +
        '    return { id: R.id, at: R.at, hinge: R.hinge, p0: R.p0, yaw: R.yaw, sign: R.sign, w: R.w, h: R.h, t: R.t, kind: R.kind || "swing", pair: !!R.pair, style: R.style || null, locked: false };' + NL +
        '  }) : [];' + NL +
        '  if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  if (typeof SV_OPEN !== "undefined" && SV_OPEN && SV_OPEN.leaves) SV_OPEN.leaves.length = 0;' + NL +
        '  var allDoors = kdoors.length ? kdoors : (rec && rec.doors ? rec.doors : []);' + NL +
        '  var halos = (typeof HALOS !== "undefined" && Array.isArray(HALOS)) ? HALOS.slice() : [];' + NL +
        '  G.userData = { key: key, v: v | 0, w: +(d.w || 6), d: +(d.d || 6), h: +(d.h || 6), doors: allDoors, windows: rec && rec.windows ? rec.windows : [], lamps: halos, fountains: (rec && rec.fountains) || [], faunaSockets: (rec && rec.faunaSockets) || [], floraSockets: (rec && rec.floraSockets) || [] };' + NL +
        '  return G;' + NL +
        '}' + NL +
        _register_tail(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "core_engine", pack: %s, dims: _ceDims, proto: _ceProto, bind: function () { return null; }, trades: %s, errors: _KP_ERRS }' % (
            json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(spec.get('pack')), json.dumps(trades, sort_keys=True)))
    )
    js = safe('/* KRATOR_KITS bundle: %s (tools/kit_pack.py, read in place) */%s%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, extra_head, _concat_bound(ordered), tail, IIFE_CLOSE))
    return js, sources


def _seal_kit_bundle(spec):
    """Seal core/engine kits that ship their own kit_bundle.py or dasri_bundle.py."""
    kid = spec['id']
    kdir = os.path.join(ROOT, *spec['dir'].split('/'))
    pre_files = [
        os.path.join(ROOT, 'core', 'shader', '06-core-khook.js'),
        os.path.join(ROOT, 'core', 'shader', '06b-core-kcolor.js'),
        os.path.join(ROOT, 'core', 'rand', '08-core-rand.js'),
        os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'),
        os.path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'),
        *[os.path.join(ROOT, 'core', 'modhouse', mf) for mf in MODHOUSE_HELPERS],
        os.path.join(ROOT, 'core', 'space', '20-core-space.js'),
        os.path.join(ROOT, 'core', 'door', '10-core-door.js'),
        os.path.join(ROOT, 'core', 'door', '20-core-glass.js'),
        os.path.join(ROOT, 'core', 'door', '30-core-door-leaf.js'),
        os.path.join(ROOT, 'core', 'materials', 'record', '23-mat-record.js'),
        os.path.join(ROOT, 'core', 'materials', 'record', '24-tex-def.js'),
        os.path.join(ROOT, 'core', 'materials', 'record', '25-matlib-host.js'),
        os.path.join(ROOT, 'core', 'tags', '50-core-tags.js'),
        os.path.join(ROOT, 'core', 'tags', '52-core-tags-vocab.js'),
    ]
    core_pre = _concat_bound(pre_files)
    trades = load_trades_map(spec)
    if kid == 'dasri':
        dm = _load_mod('_kb_dasri', os.path.join(kdir, 'dasri_bundle.py'))
        raw_js, sources = dm.bundle(tex=False, with_files=True, furniture=False, modular=True)
        sources = [rel(p) for p in pre_files] + list(sources)
        wrap = (
            '/* KRATOR_KITS bundle: %s (via kits/dasri/dasri_bundle.py) */%s' % (kid, NL) +
            IIFE_OPEN + WINDOW_PROXY_HEAD + core_pre + raw_js + NL +
            'function _dDims() {' + NL +
            '  var out = {}, D = (DASRI && DASRI.DEFS) || {};' + NL +
            '  Object.keys(D).forEach(function (k) {' + NL +
            '    var d = D[k]; if (!d || d.cls === "resource" || /^node-/.test(k)) return;' + NL +
            '    var b = (DASRI.BOX && DASRI.BOX[k]) || d;' + NL +
            '    out[k] = { w: +(b.w || d.w || 6), d: +(b.d || d.d || 6), h: +(b.h || d.h || 6), name: d.name || k,' + NL +
            '      family: d.family || d.cat || "dasri", types: [].concat((d.tags && d.tags.types) || d.types || []),' + NL +
            '      wealth: (d.tags && d.tags.wealth) != null ? d.tags.wealth : 0.5, variants: d.variants || 2 };' + NL +
            '  });' + NL +
            '  return out;' + NL +
            '}' + NL +
            'function _dProto(key, v) {' + NL +
            '  if (!DASRI || !DASRI.proto) return null;' + NL +
            '  if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
            '  var r = DASRI.proto(key, { v: v | 0 }); var g = (r && r.group) || r;' + NL +
            '  if (!g || !g.isObject3D) return null;' + NL +
            '  var dm = _dDims()[key] || { w: 6, d: 6, h: 6 };' + NL +
            '  var kd = (typeof KDOOR !== "undefined" && KDOOR && Array.isArray(KDOOR.list)) ? KDOOR.list.map(function (R) { return { id: R.id, at: R.at, hinge: R.hinge, p0: R.p0, yaw: R.yaw, sign: R.sign, w: R.w, h: R.h, t: R.t, kind: R.kind || "swing", pair: !!R.pair, style: R.style || null }; }) : [];' + NL +
            '  if (!kd.length && r && Array.isArray(r.recs) && r.recs[0] && Array.isArray(r.recs[0].doors)) {' + NL +
            '    kd = r.recs[0].doors.map(function (D, di) { return { id: key + ".ad" + di, x: D.x, y: D.y, z: D.z, yaw: D.yaw || 0, w: D.w || 1.2, h: D.h || 2.2, archway: true }; });' + NL +
            '  }' + NL +
            '  if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
            '  g.userData = Object.assign({}, g.userData || {}, { key: key, v: v | 0, w: dm.w, d: dm.d, h: dm.h, doors: kd.length ? kd : ((g.userData && g.userData.doors) || []), lamps: (r && r.lights) || [] });' + NL +
            '  return g;' + NL +
            '}' + NL +
            _register_tail(kid, '{ id: %s, name: %s, culture: %s, lineage: "core_engine", pack: %s, dims: _dDims, proto: _dProto, bind: function () { return null; }, trades: %s, errors: (DASRI && DASRI.errors) || [] }' % (
                json.dumps(kid), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(spec.get('pack')), json.dumps(trades, sort_keys=True))) +
            IIFE_CLOSE
        )
        return safe(wrap), sources

    kb = _load_mod('_kb_' + kid.replace('-', '_'), os.path.join(kdir, 'kit_bundle.py'))
    raw_js, sources = kb.bundle(key='_KB', resources=False, modular=True) if kid == 'shumari' else kb.bundle(key='_KB')
    sources = [rel(p) for p in pre_files] + list(sources)
    wrap = (
        '/* KRATOR_KITS bundle: %s (via %s/kit_bundle.py) */%s' % (kid, spec['dir'], NL) +
        IIFE_OPEN + WINDOW_PROXY_HEAD + core_pre + raw_js + NL +
        'function _kbDims() {' + NL +
        '  var raw = (_KB && _KB.dims && _KB.dims()) || {}, out = {};' + NL +
        '  Object.keys(raw).forEach(function (k) {' + NL +
        '    var d = raw[k]; if (!d || d.cls === "resource" || /^node-/.test(k)) return;' + NL +
        '    out[k] = { w: +(d.w || 6), d: +(d.d || 6), h: +(d.h || 6), fw: d.fw == null ? undefined : +d.fw, fd: d.fd == null ? undefined : +d.fd,' + NL +
        '      name: d.name || k, family: d.style || d.family || d.role || "building", types: [].concat(d.types || []),' + NL +
        '      wealth: d.wealth == null ? 0.5 : d.wealth, variants: d.variants || 1 };' + NL +
        '  });' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _kbProto(k, v, o) {' + NL +
        '  if (!(_KB && _KB.proto)) return null;' + NL +
        '  if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  var g = _KB.proto(k, v | 0, o);' + NL +
        '  if (g && typeof KDOOR !== "undefined" && KDOOR && Array.isArray(KDOOR.list) && KDOOR.list.length) {' + NL +
        '    g.userData = g.userData || {};' + NL +
        '    if (!Array.isArray(g.userData.doors) || !g.userData.doors.length) {' + NL +
        '      g.userData.doors = KDOOR.list.map(function (R) { return { id: R.id, at: R.at, hinge: R.hinge, p0: R.p0, yaw: R.yaw, sign: R.sign, w: R.w, h: R.h, t: R.t, kind: R.kind || "swing", pair: !!R.pair, style: R.style || null }; });' + NL +
        '    }' + NL +
        '    KDOOR.clear();' + NL +
        '  }' + NL +
        '  return g;' + NL +
        '}' + NL +
        _register_tail(kid, '{ id: %s, name: %s, culture: %s, lineage: "core_engine", pack: %s, dims: _kbDims, proto: _kbProto, bind: (_KB && _KB.bind) || function () { return null; }, trades: %s, errors: (_KB && _KB.errors) || [] }' % (
            json.dumps(kid), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(spec.get('pack')), json.dumps(trades, sort_keys=True))) +
        IIFE_CLOSE
    )
    return safe(wrap), sources


def _seal_tungang(spec):
    tdir = os.path.join(ROOT, 'kits', 'tungang')
    if tdir not in sys.path:
        sys.path.insert(0, tdir)
    import tungang_bundle
    raw_js, sources = tungang_bundle.bundle(tex=False, with_files=True, modular=True)
    trades = load_trades_map(spec)
    door_pre = _concat_bound([os.path.join(ROOT, 'core', 'door', f) for f in ('10-core-door.js', '20-core-glass.js', '30-core-door-leaf.js', '90-core-door-host.js')])
    wrap = (
        '/* KRATOR_KITS bundle: tungang (via kits/tungang/tungang_bundle.py) */' + NL +
        IIFE_OPEN + WINDOW_PROXY_HEAD +
        'var KRAND = (function(){ ' + rd(os.path.join(ROOT, 'core', 'rand', '08-core-rand.js')) + '; return _KP_WIN.KRAND; })();' + NL +
        door_pre +
        raw_js + NL +
        'function _tgDims() {' + NL +
        '  var out = {}, D = (TG && TG.DEFS) || {};' + NL +
        '  Object.keys(D).forEach(function (k) {' + NL +
        '    var d = D[k]; if (!d) return;' + NL +
        '    out[k] = { w: +(d.w || 6), d: +(d.d || 6), h: +(d.h || 6), name: d.name || k, family: d.family || d.cat || "tungang",' + NL +
        '      types: [].concat(d.types || []), wealth: d.wealth == null ? 0.5 : d.wealth, variants: d.variants || 2 };' + NL +
        '  });' + NL +
        '  if (TG && TG.fg && typeof TG.fg.dims === "function") {' + NL +
        '    var fd = TG.fg.dims() || {}; Object.keys(fd).forEach(function (k) { if (!out[k]) out[k] = fd[k]; });' + NL +
        '  }' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _tgProto(key, v) {' + NL +
        '  if (TG && TG.fg && TG.fg.proto) {' + NL +
        '    if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '    var r = TG.fg.proto(key, { v: v | 0, doors: true });' + NL +
        '    if (r && r.group) {' + NL +
        '      var d = _tgDims()[key] || { w: 6, d: 6, h: 6 };' + NL +
        '      var kd = (typeof KDOOR !== "undefined" && KDOOR && Array.isArray(KDOOR.list)) ? KDOOR.list.map(function (R) { return { id: R.id, at: R.at, hinge: R.hinge, p0: R.p0, yaw: R.yaw, sign: R.sign, w: R.w, h: R.h, t: R.t, kind: R.kind || "swing", pair: !!R.pair, style: R.style || null }; }) : [];' + NL +
        '      if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '      r.group.userData = { key: key, v: v | 0, w: d.w, d: d.d, h: d.h, doors: kd, lamps: r.lights || [] };' + NL +
        '      return r.group;' + NL +
        '    }' + NL +
        '  }' + NL +
        '  return null;' + NL +
        '}' + NL +
        _register_tail('tungang', '{ id: "tungang", name: %s, culture: "tungang", lineage: "core_engine", pack: "tungang", dims: _tgDims, proto: _tgProto, bind: function () { return null; }, trades: %s, errors: (TG && TG.errors) || [] }' % (
            json.dumps(spec['name']), json.dumps(trades, sort_keys=True))) +
        IIFE_CLOSE
    )
    return safe(wrap), sources


def _seal_transit(spec):
    tdir = os.path.join(ROOT, 'kits', 'transit')
    if tdir not in sys.path:
        sys.path.insert(0, tdir)
    import transit as ktr
    core_dir = os.path.join(ROOT, 'core')
    ordered = [
        os.path.join(core_dir, 'shader', '06-core-khook.js'),
        os.path.join(core_dir, 'shader', '06b-core-kcolor.js'),
        os.path.join(core_dir, 'rand', '08-core-rand.js'),
    ]
    for sub in ('mask', 'sched'):
        sd = os.path.join(core_dir, sub)
        if os.path.isdir(sd):
            for fn in sorted(os.listdir(sd)):
                if fn[0].isdigit() and fn.endswith('.js'):
                    ordered.append(os.path.join(sd, fn))
    ordered += [
        os.path.join(core_dir, 'space', '20-core-space.js'),
        os.path.join(core_dir, 'tags', '50-core-tags.js'),
        os.path.join(core_dir, 'tags', '52-core-tags-vocab.js'),
    ] + [ktr.path(f) for f in ktr.ALL_FILES]
    head = WINDOW_PROXY_HEAD + 'var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } };' + NL
    tail = (
        'var _TR_STYLES = ["eternian", "republican", "marr", "dalab", "voth"];' + NL +
        'var _TR_ITEMS = {' + NL +
        '  tr_miter_lock: { name: "Single Miter-Lock Chamber", w: 12, d: 30, h: 6, family: "lock", build: function (st) { return KCANAL.draw.lockRiser({ lanes: 1, chamberW: 5.2, chamberLen: 28.0 }, { style: st, seed: 75021 }); } },' + NL +
        '  tr_twin_lock: { name: "Twin Miter-Lock Chamber", w: 22, d: 30, h: 6, family: "lock", build: function (st) { return KCANAL.draw.lockRiser({ lanes: 2, chamberW: 5.2, chamberLen: 28.0 }, { style: st, seed: 75022 }); } },' + NL +
        '  tr_cart_bridge: { name: "Humpback Stone Cart Bridge", w: 10, d: 28, h: 5.5, family: "bridge", build: function (st) { return KCANAL.draw.bridge({ width: 7.4, clearSpan: 11.4, totalLen: 28.0, crownRise: 1.50 }, { style: st, seed: 75041 }); } },' + NL +
        '  tr_stone_aqueduct: { name: "Two-Arch Navigable Stone Aqueduct", w: 14, d: 40, h: 11.5, family: "aqueduct", build: function (st) { return KCANAL.draw.aqueduct({ len: 40.0, arches: 2, waterW: 8.4 }, { style: st, seed: 75042 }); } },' + NL +
        '  tr_canal_quay: { name: "Dressed Masonry Canal Quay", w: 8, d: 24, h: 4, family: "quay", build: function (st) { return KCANAL.draw.quay({ len: 24.0, v: 0 }, { style: st, seed: 75050 }); } },' + NL +
        '  tr_wharf_crane: { name: "Slewing Wharf Cargo Crane", w: 7, d: 7, h: 9.5, family: "crane", build: function (st) { return KCANAL.draw.crane({}, { style: st, seed: 75081 }); } },' + NL +
        '  tr_intake_weir: { name: "Canal Intake Diversion Weir", w: 18, d: 10, h: 4, family: "weir", build: function (st) { return KCANAL.draw.weir({ width: 16.0 }, { style: st, seed: 75085 }); } },' + NL +
        '  tr_sluice_gate: { name: "Desilting Sluice Gatehouse", w: 9, d: 8, h: 6.5, family: "gatehouse", build: function (st) { return KCANAL.draw.sluiceGate({}, { style: st, seed: 75086 }); } }' + NL +
        '};' + NL +
        'function _trDims() { var out = {}; Object.keys(_TR_ITEMS).forEach(function (k) { var d = _TR_ITEMS[k]; out[k] = { w: d.w, d: d.d, h: d.h, name: d.name, family: d.family, types: ["infrastructure", "canal"], wealth: 0.65, variants: 5 }; }); return out; }' + NL +
        'function _trProto(key, v) { var d = _TR_ITEMS[key]; if (!d) return null; var st = _TR_STYLES[(v | 0) % _TR_STYLES.length]; try { var g = d.build(st); g.userData = { key: key, v: v | 0, w: d.w, d: d.d, h: d.h }; return g; } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; } }' + NL +
        _register_tail('transit', '{ id: "transit", name: %s, culture: "eternian", lineage: "core_engine", pack: "eternian", dims: _trDims, proto: _trProto, bind: function () { return null; }, trades: {}, errors: _KP_ERRS }' % json.dumps(spec['name']))
    )
    return safe('/* KRATOR_KITS bundle: transit (tools/kit_pack.py) */' + NL + IIFE_OPEN + head + _concat_bound(ordered) + tail + IIFE_CLOSE), [rel(p) for p in ordered]


# ==============================================================================
# LINEAGE 2: Ancients + Iziz Vernacular contract (VERN.def / HL.def / HYK.def)
# ==============================================================================
def _seal_vernacular(spec):
    kit_id = spec['id']
    vdir = os.path.join(ROOT, 'kits', 'iziz-vernacular')
    if vdir not in sys.path:
        sys.path.insert(0, vdir)
    import vernacular as kvern

    if spec.get('hyk'):
        idir = os.path.join(ROOT, 'settlements', 'isle-demo')
        if idir not in sys.path:
            sys.path.insert(0, idir)
        import bundles as ibundles
        raw_js, sources = ibundles.hyk_bundle()
        kmat_files = [os.path.join(ROOT, 'core', 'materials', 'record', f) for f in ('23-mat-record.js', '24-tex-def.js', '25-matlib-host.js', '26-matlib-bind.js')]
        sources = [rel(p) for p in kmat_files] + sources
        trades = load_trades_map(spec)
        wrap = (
            '/* KRATOR_KITS bundle: hykkousoi (via settlements/isle-demo/bundles.py) */' + NL +
            IIFE_OPEN + WINDOW_PROXY_HEAD +
            _concat_bound(kmat_files) +
            raw_js + NL +
            _register_tail(kit_id, '{ id: "hykkousoi", name: %s, culture: "hykkousoi", lineage: "vernacular", pack: "ys", dims: HYKB.dims, proto: function (k, v) { return HYKB.proto(k, v, { keepInterior: true }); }, bind: HYKB.bind || function () { return null; }, trades: %s, errors: HYKB.errors || [] }' % (
                json.dumps(spec['name']), json.dumps(trades, sort_keys=True))) +
            IIFE_CLOSE
        )
        return safe(wrap), sources

    base_map = {}
    for p in kvern.DOOR:
        base_map[os.path.basename(p)] = p
    for f in ('08-core-rand.js',):
        base_map[f] = os.path.join(ROOT, 'core', 'rand', f)
    for mf in ('10-core-modhouse.js', '20-modhouse-donors.js') + MODHOUSE_HELPERS:
        base_map[mf] = os.path.join(ROOT, 'core', 'modhouse', mf)
    for rf in ('10-core-roof.js', '32-core-roof-draw.js'):
        base_map[rf] = os.path.join(ROOT, 'core', 'roof', rf)
    for f in kvern.ANCIENTS_CORE:
        base_map[f] = kvern.core_path(f)
    for f in kvern.BUNDLE_BASE:
        base_map[f] = kvern.path(f)
    base_map['69e6-vern-autobody.js'] = kvern.path('69e6-vern-autobody.js')
    graft_js = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'extra', '88g-iziz-graft-draw.js')
    if os.path.isfile(graft_js):
        base_map['88g-iziz-graft-draw.js'] = graft_js

    mode = spec['vern_mode']
    if mode == 'vernacular':
        for p in kvern.building_files():
            base_map[os.path.basename(p)] = p
        iv_extra = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'extra')
        if os.path.isdir(iv_extra):
            for f in sorted(os.listdir(iv_extra)):
                if f.startswith('88') and f.endswith('.js'):
                    base_map[f] = os.path.join(iv_extra, f)
    elif mode in ('pylon', 'talia', 'marr', 'shell', 'iziz-ancient'):
        if mode in ('shell', 'iziz-ancient'):
            iz_style = os.path.join(ROOT, 'settlements', 'iziz', 'src', '77z-iziz-style.js')
            if os.path.isfile(iz_style):
                base_map['77z-iziz-style.js'] = iz_style
        sdir = os.path.join(ROOT, 'kits', mode, 'src')
        for f in sorted(os.listdir(sdir)):
            if f[0].isdigit() and f.endswith('.js') and not f.startswith('77zp-'):
                base_map[f] = os.path.join(sdir, f)
        edir = os.path.join(ROOT, 'kits', mode, 'extra')
        if os.path.isdir(edir):
            for f in sorted(os.listdir(edir)):
                if f.startswith('88') and f.endswith('.js'):
                    base_map[f] = os.path.join(edir, f)
    elif mode == 'dilihan':
        ddir = os.path.join(ROOT, 'kits', 'dilihan')
        if ddir not in sys.path:
            sys.path.insert(0, ddir)
        import dilihan as kdil
        for f, p in kdil.paths().items():
            base_map[f] = p
        dedir = os.path.join(ddir, 'extra')
        if os.path.isdir(dedir):
            for f in sorted(os.listdir(dedir)):
                # the frontier page's own files (88s-88v; build.py --frontier) read north-basin, dambasins, core/modhouse and
                # the furnishers, none of them in this bundle: they stay on their page until the frontier gets a pack of its own
                if f.startswith('88') and f.endswith('.js') and '-dil-frontier-' not in f and '-dil-boatmurder' not in f:
                    base_map[f] = os.path.join(dedir, f)
    elif mode in ('highlands-republican', 'highlands-rustic'):
        hdir = os.path.join(ROOT, 'kits', 'highlands')
        if hdir not in sys.path:
            sys.path.insert(0, hdir)
        import highlands as khl
        branch = 'republican' if mode.endswith('republican') else 'rustic'
        for f in khl.culture_files(branch):
            if not f.startswith(('73b-', '89y-', '94-')):
                base_map[f] = khl.path(f)
        if branch == 'rustic':
            base_map['79b-rep-salvage.js'] = khl.path('79b-rep-salvage.js')
        hedir = os.path.join(hdir, 'extra')
        if os.path.isdir(hedir):
            tag = '-hl-rep-mod-' if branch == 'republican' else '-hl-rus-mod-'
            for f in sorted(os.listdir(hedir)):
                if f.startswith('88') and f.endswith('.js') and (tag in f or '-hl-graft-' in f):
                    base_map[f] = os.path.join(hedir, f)
    elif mode == 'painted-men':
        hdir = os.path.join(ROOT, 'kits', 'highlands')
        pdir = os.path.join(ROOT, 'kits', 'painted-men')
        for p in (hdir, pdir):
            if p not in sys.path:
                sys.path.insert(0, p)
        import highlands as khl
        import painted_men as kpm
        for f, p in kpm.full_paths().items():
            if not f.startswith(('73b-', '89y-')):
                base_map[f] = p
        base_map['79b-rep-salvage.js'] = khl.path('79b-rep-salvage.js')

    if spec.get('halls'):
        # the guild halls and mercenary halls (core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md H5): core/hall, the helper layer's
        # hall and chapter drawers (kits/iziz-vernacular/extra/87ha, 87hc) and the kit's own record and dress (87hr, 87hs), as the
        # kit's halls page lists them (build.py --halls); the views and the furnishing pass stay on the page (a host places the pieces)
        for f, cf in (('11-core-hall.js', '10-core-hall.js'), ('12-core-hall-plan.js', '20-core-hall-plan.js'), ('13-core-hall-layout.js', '30-core-hall-layout.js'),
                      ('14-core-hall-spec.js', '40-core-hall-spec.js'), ('15-core-hall-chapter.js', '60-core-hall-chapter.js'), ('16-core-hall-chapter-plan.js', '70-core-hall-chapter-plan.js')):
            base_map[f] = os.path.join(ROOT, 'core', 'hall', cf)
        for f in ('87ha-vnh-hall-draw.js', '87hc-vnc-chapter-draw.js'):
            base_map[f] = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'extra', f)
        hk = 'highlands' if mode.startswith('highlands') else 'iziz-vernacular'
        for f in sorted(os.listdir(os.path.join(ROOT, 'kits', hk, 'extra'))):
            if f.startswith(('87hr-', '87hs-')) and f.endswith('.js'):
                base_map[f] = os.path.join(ROOT, 'kits', hk, 'extra', f)

    ordered = [base_map[k] for k in sorted(base_map)]
    sources = [rel(p) for p in ordered]
    trades = load_trades_map(spec)
    kfilter = spec.get('key_filter')
    filt_js = ('var _KF = new RegExp(%s);' % json.dumps(kfilter)) if kfilter else 'var _KF = null;'

    vern_ix_mod = _load_mod('_vern_ix_bundle', os.path.join(ROOT, 'kits', 'interiors', 'kit_bundle.py'))
    vern_ix_js = vern_ix_mod.bundle(['iziz', 'iziz-ancient', 'pylon', 'talia', 'marr', 'highlands'])
    matlib_stubs = ''.join(
        'var %s = {};' % sym
        for fn, sym in (('88yp-pyl-matlib.js', 'PYL_MATLIB'), ('88yt-tal-matlib.js', 'TAL_MATLIB'), ('88ym-marr-matlib.js', 'MARR_MATLIB'))
        if fn not in base_map
    )
    head = (
        WINDOW_PROXY_HEAD +
        'var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } };' + NL +
        'var FURNISH = function () { return null; }, FURNISH_ADD = function () { return null; };' + NL +
        'var PYA = { white: 0xeeebe5, cream: 0xe3d9c8, saffron: 0xe3a02e, tile: 0xe8752a, terra: 0xc8644a, gold: 0xd9a23a, slot: 0x2a2b30 };' + NL +
        (matlib_stubs + NL if matlib_stubs else '') +
        'var KratorFurniture = { FURN_BY_KEY: {}, has: function () { return false; }, entryDims: function () { return { w: 1, d: 1, h: 1 }; }, batch: function () { return { add: function () {}, place: function () {}, flush: function () { return new THREE.Group(); }, tris: 0 }; }, setDetail: function () {} };' + NL +
        vern_ix_js + NL +
        'var KratorInteriors = _KP_WIN.KratorInteriors || (typeof KratorInteriors !== "undefined" ? KratorInteriors : null);' + NL
    )

    tail = (
        'reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };' + NL +
        'if (typeof vnHole === "undefined") { _KP_WIN.vnHole = function (x, y, z, ry, w, h, door) { var C = VERN.cur; if (!C || !C.hollow) return false; var F = vnFaceOf(x, y, z, ry); if (!F) return false; F.B.ops.push({ face: F.face, u: F.u, w: w, y0: y - F.B.y, y1: y - F.B.y + h, door: !!door }); if (door) { [0.3, 0.6, 0.9, 1.2].some(function (d) { var q = loc(x, z, 0, -d, ry), F2 = vnFaceOf(q[0], y, q[1], ry + Math.PI); if (F2 && F2.B !== F.B) { F2.B.ops.push({ face: F2.face, u: F2.u, w: w, y0: y - F2.B.y, y1: y - F2.B.y + h, door: true }); return true; } return false; }); } return true; }; var vnHole = _KP_WIN.vnHole; }' + NL +
        'if (typeof vnPatchClear === "undefined") { _KP_WIN.vnPatchClear = function (x, y, z, ry, w, h, n, holes) { var C = VERN.cur; if (!C || !C.hollow) return vnPatch(x, y, z, ry, w, h, n); var ITEMS = ["vSheet", "vSheet", "vPlate", "vPlateW", "vBoard"]; for (var i = 0; i < n; i++) { var lx = rr(-w / 2 + 0.8, w / 2 - 0.8), ly = y + rr(0.6, h - 0.6), pw = rr(1.2, 2.8), ph = rr(0.9, 2.2), p = loc(x, z, lx, 0.09 + i * 0.012, ry), it = vPick(ITEMS), q = vQ(ry, 0, rr(-0.09, 0.09)); if (holes.some(function (o) { return Math.abs(lx - o[0]) < (pw + o[1]) / 2 && ly - ph / 2 < o[3] && ly + ph / 2 > o[2]; })) continue; kput(it, [p[0], ly, p[1]], q, [pw, ph, 1], null); } }; var vnPatchClear = _KP_WIN.vnPatchClear; }' + NL +
        'if (typeof vnCorniceBand === "undefined") { _KP_WIN.vnCorniceBand = function (item, x, y, z, w, d, ry, c, steps, cap, t) { var C = VERN.cur; if (!C || !C.hollow) return vnCornice(item, x, y, z, w, d, ry, c, steps, cap); steps = steps || 2; var yy = y; for (var k = 0; k < steps; k++) { var o2 = 0.18 + 0.22 * k; vnBand(item, x, yy, z, w + 2 * o2, 0.32, d + 2 * o2, ry, c, o2 + t); yy += 0.32; } if (cap !== false) vnBand(item, x, yy, z, w + 0.1, 0.26, d + 0.1, ry, c && c.clone().multiplyScalar(1.08), 0.05 + t); return yy + 0.26; }; var vnCorniceBand = _KP_WIN.vnCorniceBand; }' + NL +
        'if (typeof vnSign === "undefined") { _KP_WIN.vnSign = function (x, y, z, ry, c) { ry = +ry || 0; var a = loc(x, z, 0, 0.05, ry), b = loc(x, z, 0, 1.1, ry); vBeam([a[0], y, a[1]], [b[0], y, b[1]], 0.05, vC(0x2e2a26), "vIron"); var s = loc(x, z, 0, 0.7, ry); kput("vWood", [s[0], y - 0.5, s[1]], vQ(ry + Math.PI / 2, 0, 0), [0.9, 0.7, 0.05], c || vC(vPick(VPAL.awning))); vB("vIron", s[0], y - 0.15, s[1], 0.04, 0.15, 0.04, 0, vC(0x2e2a26)); }; var vnSign = _KP_WIN.vnSign; }' + NL +
        'if (typeof vnStall === "undefined") { _KP_WIN.vnStall = function (x, z, ry, c) { ry = +ry || 0; var W2 = 1.3, D2 = 0.9, wood = vC(vPick(VPAL.woodMid)); [[-1, -1], [1, -1], [1, 1], [-1, 1]].forEach(function (p) { var q = loc(x, z, p[0] * W2, p[1] * D2, ry); vPst("vPost", q[0], 0, q[1], 0.06, 2.4, wood); }); kput("vClothB", [x, 2.45, z], vQ(ry, 0.1, 0), [W2 * 2 + 0.7, 0.06, D2 * 2 + 0.7], c || vC(vPick(VPAL.awning))); var cq = loc(x, z, 0, D2 * 0.55, ry); vB("vWood", cq[0], 0, cq[1], W2 * 1.9, 0.95, 0.7, ry, wood); for (var k = 0; k < 4; k++) { var g = loc(x, z, -W2 * 0.7 + k * W2 * 0.47, D2 * 0.55, ry), r = rng(); if (r < 0.4) vnCrate(g[0], 0.95, g[1], 0.42, ry + rr(-0.3, 0.3)); else if (r < 0.7) vPst("vClayPot", g[0], 0.95, g[1], 0.17, 0.4, vC(vPick([0x9a5a38, 0xb87a4a, 0x7a4a30]))); else kput("vSack", [g[0], 1.12, g[1]], null, [0.22, 0.18, 0.22], vC(vPick(VPAL.awning))); } var bq = loc(x, z, 0, -D2 * 0.5, ry); vnCrate(bq[0], 0, bq[1], 0.8, ry, wood); vnSacks(bq[0] - 0.9, 0, bq[1], 2); }; var vnStall = _KP_WIN.vnStall; }' + NL +
        'if (typeof VERN !== "undefined" && VERN) VERN.interiors = true;' + NL +
        'if (typeof KIT !== "undefined" && KIT && KIT.defs && (KIT.defs.hLaceB || KIT.defs.hLaceV)) {' + NL +
        '  (function () {' + NL +
        '    function _catGeos(gs) {' + NL +
        '      var pN = 0, iN = 0;' + NL +
        '      gs.forEach(function (g) { pN += g.attributes.position.count; iN += g.index ? g.index.count : g.attributes.position.count; });' + NL +
        '      var pos = new Float32Array(pN * 3), nrm = new Float32Array(pN * 3), uv = new Float32Array(pN * 2), idx = new Uint32Array(iN), vO = 0, iO = 0;' + NL +
        '      gs.forEach(function (g) {' + NL +
        '        var pa = g.attributes.position.array, na = g.attributes.normal.array, ua = g.attributes.uv.array, vc = g.attributes.position.count;' + NL +
        '        pos.set(pa, vO * 3); nrm.set(na, vO * 3); uv.set(ua, vO * 2);' + NL +
        '        if (g.index) { var ia = g.index.array; for (var k = 0; k < ia.length; k++) idx[iO++] = ia[k] + vO; }' + NL +
        '        else { for (var k2 = 0; k2 < vc; k2++) idx[iO++] = vO + k2; }' + NL +
        '        vO += vc;' + NL +
        '      });' + NL +
        '      var out = new THREE.BufferGeometry();' + NL +
        '      out.setAttribute("position", new THREE.BufferAttribute(pos, 3));' + NL +
        '      out.setAttribute("normal", new THREE.BufferAttribute(nrm, 3));' + NL +
        '      out.setAttribute("uv", new THREE.BufferAttribute(uv, 2));' + NL +
        '      out.setIndex(new THREE.BufferAttribute(idx, 1));' + NL +
        '      return out;' + NL +
        '    }' + NL +
        '    if (KIT.defs.hLaceB) {' + NL +
        '      var bg = [new THREE.BoxGeometry(1.0, 0.08, 0.045).translate(0, -0.46, 0), new THREE.BoxGeometry(1.0, 0.07, 0.045).translate(0, 0.44, 0), new THREE.BoxGeometry(1.0, 0.05, 0.04).translate(0, 0.24, 0)];' + NL +
        '      for (var bi = 0; bi < 7; bi++) {' + NL +
        '        var bx = -0.45 + bi * 0.15;' + NL +
        '        bg.push(new THREE.BoxGeometry(0.042, 0.84, 0.036).translate(bx, -0.01, 0));' + NL +
        '        if (bi < 6) bg.push(new THREE.BoxGeometry(0.09, 0.09, 0.032).rotateZ(Math.PI / 4).translate(bx + 0.075, -0.10, 0));' + NL +
        '      }' + NL +
        '      KIT.defs.hLaceB.geo = _catGeos(bg);' + NL +
        '      KIT.defs.hLaceB.mat = MAT.wood || KIT.defs.hLaceB.mat;' + NL +
        '    }' + NL +
        '    if (KIT.defs.hLaceV) {' + NL +
        '      var vg = [new THREE.BoxGeometry(1.0, 0.14, 0.04).translate(0, 0.43, 0), new THREE.BoxGeometry(1.0, 0.06, 0.036).translate(0, 0.22, 0)];' + NL +
        '      for (var vi = 0; vi < 6; vi++) {' + NL +
        '        var vx = -0.416 + vi * 0.1664;' + NL +
        '        vg.push(new THREE.BoxGeometry(0.055, 0.62, 0.034).translate(vx, 0.05, 0));' + NL +
        '        vg.push(new THREE.BoxGeometry(0.08, 0.16, 0.032).rotateZ(Math.PI / 4).translate(vx, -0.30, 0));' + NL +
        '      }' + NL +
        '      KIT.defs.hLaceV.geo = _catGeos(vg);' + NL +
        '      KIT.defs.hLaceV.mat = MAT.wood || KIT.defs.hLaceV.mat;' + NL +
        '    }' + NL +
        '  })();' + NL +
        '}' + NL +
        filt_js + NL +
        'var _SHARED = {};' + NL +
        'function _vClear() { if (typeof KIT !== "undefined" && KIT.order) KIT.order.forEach(function (n) { KIT.items[n].length = 0; KIT.meshes[n] = null; }); if (typeof FLORA_SOCKETS !== "undefined") FLORA_SOCKETS.length = 0; }' + NL +
        'function _vDims() {' + NL +
        '  var out = {};' + NL +
        '  VERN.order.forEach(function (k) {' + NL +
        '    if (_KF && !_KF.test(k)) return;' + NL +
        '    var D = VERN.defs[k]; if (!D) return;' + NL +
        '    out[k] = { w: +(D.w || 6), d: +(D.d || 6), h: +(D.h || 8), fw: D.fw == null ? undefined : +D.fw, fd: D.fd == null ? undefined : +D.fd,' + NL +
        '      name: D.name || k, family: D.family || "misc", types: [].concat((D.tags && D.tags.type) || []), wealth: (D.tags && D.tags.wealth) || 0.5,' + NL +
        '      variants: D.nv || D.variants || 2 };' + NL +
        '  });' + NL +
        '  return out;' + NL +
        '}' + NL +
        # a halls pack's menu entry (core/hall/tools/godot_halls.py) names the hall: its kind, trade or tradition, rank, cut and seed
        'function _vOpts(o) { var r = {}; if (o) Object.keys(o).forEach(function (k) { if (o[k] != null && k !== "tag") r[k] = o[k]; }); return r; }' + NL +
        'function _vProto(key, v, o) {' + NL +
        '  if (_KF && !_KF.test(key)) return null;' + NL +
        '  var D = VERN.defs[key]; if (!D) return null;' + NL +
        '  var G = new THREE.Group(); G.name = key + "#" + (v | 0); var r0 = REG.length, e0 = _KP_ERRS.length;' + NL +
        '  _vClear(); if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  var _vFlora = [];' + NL +
        '  try {' + NL +
        '    withFlatGround(function () { VERN.place(G, key, 0, 0, 0, Object.assign({ y: 0, v: v | 0, w: (o && o.w != null) ? o.w : 1 }, %s ? _vOpts(o) : {})); });' % json.dumps(bool(spec.get('halls'))) + NL +
        '    if (_HOST_ROOT && _HOST_ROOT._KP_STRICT && _KP_ERRS.length > e0) throw new Error(_KP_ERRS.slice(e0).join(" | "));' + NL +
        '    if (typeof FLORA_SOCKETS !== "undefined") _vFlora = FLORA_SOCKETS.slice();' + NL +
        '    kbake(G);' + NL +
        '    KIT.order.forEach(function (n) { var im = KIT.meshes[n]; if (!im) return; im.name = n; im.userData.kdef = n; if (/^vDoor(Leaf|Glass|Hw)/.test(n)) im.userData.doorLeaves = true; im.material = _SHARED[n] || (_SHARED[n] = im.material); });' + NL +
        '  } catch (e) { if (_KP_ERRS.length === e0) _KP_ERRS.push(key + ": " + String(e && e.message || e)); if (_HOST_ROOT && _HOST_ROOT._KP_STRICT) throw e; return null; }' + NL +
        '  finally { REG.length = r0; _vClear(); }' + NL +
        '  var doors = (typeof KDOOR !== "undefined" && KDOOR && KDOOR.list) ? KDOOR.list.map(function (R) {' + NL +
        '    return { id: R.id, at: R.at, hinge: R.hinge, p0: R.p0, yaw: R.yaw, sign: R.sign, w: R.w, h: R.h, t: R.t, kind: R.kind || "swing", pair: !!R.pair, style: R.style || null, locked: false };' + NL +
        '  }) : [];' + NL +
        '  if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
        '  G.userData = Object.assign(G.userData || {}, { key: key, v: v | 0, w: D.w, d: D.d, h: D.h || 8, doors: doors, floraSockets: _vFlora });' + NL +
        '  return G;' + NL +
        '}' + NL +
        'function _vBind(K) { return (K && K.bindMat && %s) ? K.bindMat(%s, MAT, { tile: K.ANCIENT_TILES }) : null; }' % (
            json.dumps(bool(spec.get('pack'))), json.dumps(spec.get('pack'))) + NL +
        _register_tail(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "vernacular", pack: %s, dims: _vDims, proto: _vProto, bind: _vBind, trades: %s, errors: _KP_ERRS }' % (
            json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(spec.get('pack')), json.dumps(trades, sort_keys=True)))
    )
    js = safe('/* KRATOR_KITS bundle: %s (tools/kit_pack.py, read in place) */%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, _concat_bound(ordered), tail, IIFE_CLOSE))
    return js, sources


def _seal_ancients_or_metropolis(spec):
    mode = spec['ancients_mp']
    mp_src = os.path.join(ROOT, 'kits', 'metropolis', 'src')
    anc_dir = os.path.join(ROOT, 'kits', 'ancients')
    core_dir = os.path.join(ROOT, 'core')
    rec_files = ['23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js'] if mode == 'ancients' else ['23-mat-record.js', '24-tex-def.js', '25-matlib-host.js', '26-matlib-bind.js']
    path_map = {}
    for folder, names in [
        ('shader', ['06-core-khook.js', '06b-core-kcolor.js']),
        ('rand', ['08-core-rand.js']),
        ('space', ['20-core-space.js']),
        ('materials/record', rec_files),
        ('terrain', ['37c-core-rubble.js']),
        ('tags', ['50-core-tags.js', '52-core-tags-vocab.js']),
        ('walk', ['20-core-walk.js']),
    ]:
        for fn in names:
            path_map[fn] = os.path.join(core_dir, *folder.split('/'), fn)
    for fn in [
        '40-mp-records.js', '41-mp-plans.js', '42-mp-facade.js', '43-mp-shell.js', '44-mp-audit.js',
        '46-mp-designs.js', '46b-mp-ancients.js', '46c-mp-planned.js', '46d-mp-gridplan.js', '46e-mp-industry.js', '46f-mp-farm.js',
        '50-mp-kit.js', '52-mp-hero-spindle.js', '53-mp-hero-ledger.js', '54-mp-hero-designs.js', '54f-mp-hero-farm.js',
        '55-mp-hero-ancients.js', '59-mp-floors.js', '59b-mp-ruin-design.js',
    ]:
        fp = os.path.join(mp_src, fn)
        if os.path.isfile(fp):
            path_map[fn] = fp
    subst = {}
    if mode == 'ancients':
        anc_rt = ['10-core.js', '12-stats.js', '30-kit.js', '32-surfaces.js', '34-kitdefs.js', '36-decor.js', '38-helpers2.js',
                  '50-registry.js', '54-mat-concrete.js', '69-mat-salvage.js', '69w-worn.js', '88y-ancients-matlib.js', '8ap-host-0-lib.js']
        anc_bd = ['42-offices.js', '46-bunker.js', '48-library.js', '52-sky-abc.js', '64-houses-def.js', '66-office-c.js', '73-police.js',
                  '80-aa-battery.js', '81-houses-abc.js', '82-apartments.js', '8ak-alt-b-civic.js',
                  '89-lab.js', '8ak-alt-a-houses.js', '8ak-alt-c-works.js', '8am-yv-a-quad.js', '8am-yv-b-comb.js', '8ap-host-d-stalks.js',
                  '8ap-host-e-bellhall.js', '40-factory-extras.js', '62-robotics.js', '72-datacenter.js', '78-factory-silo.js', '84-fuel.js',
                  '88-factory.js', '8al-alt-00-lib.js', '8al-alt-08-robotics.js', '8al-alt-09-datacenter.js']
        anc_files = {}
        for f in anc_rt + anc_bd:
            anc_files[f] = os.path.join(anc_dir, 'src', f)
        for f in ['20-textures.js', '22-materials.js', '68-mat-v5.js']:
            p = os.path.join(anc_dir, 'src', f)
            anc_files[f] = p if os.path.isfile(p) else os.path.join(core_dir, 'materials', f)
        path_map.update(anc_files)
        anc_sub = [(r'\bREGISTER\b', 'ANC_REGISTER'), (r'\bREG\b', 'ANC_REG')]
        subst = {f: list(anc_sub) for f in anc_files}
        subst['10-core.js'] = anc_sub + [(r'\bERRS\b', 'ANC_ERRS'), (r'\breportErr\b', 'ancReportErr'), (r'\bterrainH\b', 'ancTerrainH'),
                                         (r'\bTICKS\b', 'ANC_TICKS'), (r'\btick\b', 'ancTick'), (r'\bwindow\.onerror\b', 'window.ancOnerror')]
        subst['69-mat-salvage.js'] = anc_sub + [(r'!!NIGHT\b', '!!window.NIGHT')]

    ib = _load_mod('_mp_ix', os.path.join(ROOT, 'kits', 'interiors', 'kit_bundle.py'))
    ab = _load_mod('_mp_ai', os.path.join(ROOT, 'kits', 'ancients-interiors', 'kit_bundle.py'))
    ai_js = ib.bundle(['noahs-regret']) + NL + ab.bundle() + NL + 'var AI = _KP_WIN.KratorAncientsInteriors || (typeof KratorAncientsInteriors !== "undefined" ? KratorAncientsInteriors : null);' + NL
    head = (
        WINDOW_PROXY_HEAD +
        'var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } };' + NL +
        'var ERRS = _KP_ERRS, reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };' + NL +
        'var terrainH = function () { return 0; }, TICKS = [], tick = function (fn) { TICKS.push(fn); };' + NL +
        ai_js
    )
    ordered_keys = sorted(path_map)
    sources = [rel(path_map[fn]) for fn in ordered_keys]
    chunks = []
    for fn in ordered_keys:
        s = rd(path_map[fn])
        for pat, rep in subst.get(fn, []):
            s = re.sub(pat, rep, s)
        chunks.append('/* ---- %s ---- */%s%s%s;%s' % (rel(path_map[fn]), NL, s, NL, NL))
        b = _bind_core_vars(fn, s)
        if b:
            chunks.append(b)
        if any(tok in fn.lower() for tok in ('mat', 'kit', 'surf', 'facade')):
            chunks.append(STAMP_MATS_JS)
    if mode == 'metropolis':
        tail = (
            'function _mpDims() {' + NL +
            '  var out = {};' + NL +
            '  out.spindle = { w: 120, d: 120, h: 356, name: "S1 The Spindle", family: "skyscraper", types: ["civic", "residential"], wealth: 0.9, variants: 2 };' + NL +
            '  out.ledger = { w: 114, d: 34, h: 155, name: "M1 The Ledger", family: "midrise", types: ["commercial", "civic"], wealth: 0.8, variants: 2 };' + NL +
            '  Object.keys(MP.DESIGNS || {}).forEach(function (k) {' + NL +
            '    var F = MP.DESIGNS[k]; if (!F) return;' + NL +
            '    var fp = F.footprint || { w: 80, d: 80 }, ht = F.height || { tip: 120, roof: 100 };' + NL +
            '    out[k] = { w: +(fp.w || 80), d: +(fp.d || fp.w || 80), h: +(ht.tip || ht.roof || 100), name: F.name || k, family: F.kind || "tower", types: ["civic", "landmark"], wealth: 0.85, variants: 2 };' + NL +
            '  });' + NL +
            '  return out;' + NL +
            '}' + NL +
            'function _mpProto(key, v) {' + NL +
            '  var dm = _mpDims()[key]; if (!dm) return null;' + NL +
            '  var st = (v | 0) === 0 ? "intact" : "gutted", g = null;' + NL +
            '  try { g = MP.hero(key, st, true); } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; }' + NL +
            '  if (!g) return null;' + NL +
            '  g.userData = Object.assign({}, g.userData || {}, { key: key, v: v | 0, w: dm.w, d: dm.d, h: dm.h, doors: (g.userData && g.userData.doors) || [] });' + NL +
            '  return g;' + NL +
            '}' + NL +
            _register_tail('metropolis', '{ id: "metropolis", name: %s, culture: "ancient", lineage: "vernacular", pack: "metropolis", dims: _mpDims, proto: _mpProto, bind: function () { return null; }, trades: {}, errors: _KP_ERRS }' % json.dumps(spec['name']))
        )
    else:
        tail = (
            'Object.keys(MP.ANCIENTS || {}).forEach(function (k) { var fn = MP.ANCIENTS[k].fn; try { window[fn] = eval(fn); } catch (_e) {} });' + NL +
            'function _ancDims() {' + NL +
            '  var out = {};' + NL +
            '  (MP.ANCIENT_KEYS || Object.keys(MP.ANCIENTS || {})).forEach(function (k) {' + NL +
            '    var A = MP.ANCIENTS[k]; if (!A) return;' + NL +
            '    var fp = A.footprint || { w: 100, d: 100 }, ht = A.height || { tip: 60, roof: 60 };' + NL +
            '    out[k] = { w: +(fp.w || 100), d: +(fp.d || 100), h: +(ht.tip || ht.roof || 60), name: A.name || k, family: A.kind || "ancient", types: ["civic", "landmark"], wealth: 0.9, variants: 1 };' + NL +
            '  });' + NL +
            '  return out;' + NL +
            '}' + NL +
            'function _ancProto(key, v) {' + NL +
            '  var A = MP.ANCIENTS && MP.ANCIENTS[key]; if (!A) return null;' + NL +
            '  var g = null, _ancFlora = [];' + NL +
            '  if (typeof FLORA_SOCKETS !== "undefined") FLORA_SOCKETS.length = 0;' + NL +
            '  try { g = MP.heroAncient(A, "intact"); if (typeof FLORA_SOCKETS !== "undefined") { _ancFlora = FLORA_SOCKETS.slice(); FLORA_SOCKETS.length = 0; } } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; }' + NL +
            '  if (!g) return null;' + NL +
            '  var dm = _ancDims()[key];' + NL +
            '  g.userData = Object.assign({}, g.userData || {}, { key: key, v: v | 0, w: dm.w, d: dm.d, h: dm.h, doors: (g.userData && g.userData.entrances) || [], floraSockets: _ancFlora });' + NL +
            '  return g;' + NL +
            '}' + NL +
            _register_tail('ancients', '{ id: "ancients", name: %s, culture: "ancient", lineage: "vernacular", pack: "ancients", dims: _ancDims, proto: _ancProto, bind: function () { return null; }, trades: {}, errors: _KP_ERRS }' % json.dumps(spec['name']))
        )
    return safe('/* KRATOR_KITS bundle: %s (tools/kit_pack.py) */%s' % (spec['id'], NL) + IIFE_OPEN + head + ''.join(chunks) + tail + IIFE_CLOSE), sources


def _seal_port(spec):
    pdir = os.path.join(ROOT, 'kits', 'port', 'src')
    core_dir = os.path.join(ROOT, 'core')
    fmap = {}
    for fn in ('06-core-khook.js', '06b-core-kcolor.js'):
        fmap[fn] = os.path.join(core_dir, 'shader', fn)
    fmap['08-core-rand.js'] = os.path.join(core_dir, 'rand', '08-core-rand.js')
    for fn in ('23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js'):
        fmap[fn] = os.path.join(core_dir, 'materials', 'record', fn)
    for fn in ('20-textures.js', '22-materials.js', '68-mat-v5.js'):
        p = os.path.join(pdir, fn)
        fmap[fn] = p if os.path.isfile(p) else os.path.join(core_dir, 'materials', fn)
    for fn in sorted(os.listdir(pdir)):
        if fn[0].isdigit() and fn.endswith('.js') and not fn.startswith(('71w-', '75-', '76-', '77-', '78-', '79-', '88y-', '9')):
            fmap[fn] = os.path.join(pdir, fn)
    fmap['88y-port-matlib.js'] = os.path.join(pdir, '88y-port-matlib.js') if os.path.isfile(os.path.join(pdir, '88y-port-matlib.js')) else os.path.join(ROOT, 'kits', 'ancients', 'src', '88y-ancients-matlib.js')
    ordered = [fmap[k] for k in sorted(fmap) if os.path.isfile(fmap[k])]
    head = WINDOW_PROXY_HEAD + 'var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } };' + NL + 'var WATER = { open: function () { return {}; }, draw: function () { return new THREE.Group(); } };' + NL
    tail = (
        'reportErr = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };' + NL +
        'if (typeof vnHole === "undefined") { _KP_WIN.vnHole = function (x, y, z, ry, w, h, door) { var C = VERN.cur; if (!C || !C.hollow) return false; var F = vnFaceOf(x, y, z, ry); if (!F) return false; F.B.ops.push({ face: F.face, u: F.u, w: w, y0: y - F.B.y, y1: y - F.B.y + h, door: !!door }); if (door) { [0.3, 0.6, 0.9, 1.2].some(function (d) { var q = loc(x, z, 0, -d, ry), F2 = vnFaceOf(q[0], y, q[1], ry + Math.PI); if (F2 && F2.B !== F.B) { F2.B.ops.push({ face: F2.face, u: F2.u, w: w, y0: y - F2.B.y, y1: y - F2.B.y + h, door: true }); return true; } return false; }); } return true; }; var vnHole = _KP_WIN.vnHole; }' + NL +
        'if (typeof vnPatchClear === "undefined") { _KP_WIN.vnPatchClear = function (x, y, z, ry, w, h, n, holes) { var C = VERN.cur; if (!C || !C.hollow) return vnPatch(x, y, z, ry, w, h, n); var ITEMS = ["vSheet", "vSheet", "vPlate", "vPlateW", "vBoard"]; for (var i = 0; i < n; i++) { var lx = rr(-w / 2 + 0.8, w / 2 - 0.8), ly = y + rr(0.6, h - 0.6), pw = rr(1.2, 2.8), ph = rr(0.9, 2.2), p = loc(x, z, lx, 0.09 + i * 0.012, ry), it = vPick(ITEMS), q = vQ(ry, 0, rr(-0.09, 0.09)); if (holes.some(function (o) { return Math.abs(lx - o[0]) < (pw + o[1]) / 2 && ly - ph / 2 < o[3] && ly + ph / 2 > o[2]; })) continue; kput(it, [p[0], ly, p[1]], q, [pw, ph, 1], null); } }; var vnPatchClear = _KP_WIN.vnPatchClear; }' + NL +
        'if (typeof vnCorniceBand === "undefined") { _KP_WIN.vnCorniceBand = function (item, x, y, z, w, d, ry, c, steps, cap, t) { var C = VERN.cur; if (!C || !C.hollow) return vnCornice(item, x, y, z, w, d, ry, c, steps, cap); steps = steps || 2; var yy = y; for (var k = 0; k < steps; k++) { var o2 = 0.18 + 0.22 * k; vnBand(item, x, yy, z, w + 2 * o2, 0.32, d + 2 * o2, ry, c, o2 + t); yy += 0.32; } if (cap !== false) vnBand(item, x, yy, z, w + 0.1, 0.26, d + 0.1, ry, c && c.clone().multiplyScalar(1.08), 0.05 + t); return yy + 0.26; }; var vnCorniceBand = _KP_WIN.vnCorniceBand; }' + NL +
        'var _PSHARED = {};' + NL +
        'function _pClear() { if (typeof KIT !== "undefined" && KIT.order) KIT.order.forEach(function (n) { KIT.items[n].length = 0; KIT.meshes[n] = null; }); if (typeof PB !== "undefined") { for (var k in PB) delete PB[k]; } if (typeof FLORA_SOCKETS !== "undefined") FLORA_SOCKETS.length = 0; }' + NL +
        'function _pDims() { var out = {}; portSegKeys().forEach(function (k) { var R = PORT_REG.seg[k]; if (!R) return; var d = Math.max(20, (R.LAND || 0) + (R.SEA || 0)); out[k] = { w: +(R.W || 110), d: +d, h: 28, name: R.name || k, family: R.place || "coast", types: ["port", "infrastructure"], wealth: 0.75, variants: 1 }; }); return out; }' + NL +
        'function _pProto(key, v) {' + NL +
        '  var R = PORT_REG.seg[key]; if (!R) return null;' + NL +
        '  var G = new THREE.Group(); G.name = key + "#" + (v | 0);' + NL +
        '  var prevScene = scene; scene = G; _pClear(); REG.length = 0; if (typeof PORT_STAMPS !== "undefined") PORT_STAMPS.length = 0;' + NL +
        '  var opt = { key: key, d: 0, gx: 0, gz: 0, nb: { W: { kind: "land", dz: 0 }, E: { kind: "land", dz: 0 }, N: { kind: "land", dz: 0 }, S: { kind: "sea", dz: 0 } }, slot: 0, run: 0, ctx: false, W: R.W, LAND: R.LAND, SEA: R.SEA, place: R.place || "coast", vessels: [] };' + NL +
        '  var _pFlora = [];' + NL +
        '  try { var st = R.stamps(opt) || []; st.forEach(function (s) { portStampAdd(s, 0, 0, key); }); PORT_CUR = opt; R.build(G, 0, 0, 0, opt); PORT_CUR = null; if (typeof FLORA_SOCKETS !== "undefined") _pFlora = FLORA_SOCKETS.slice(); pbFlush(); kbake(G); KIT.order.forEach(function (n) { var im = KIT.meshes[n]; if (!im) return; im.material = _PSHARED[n] || (_PSHARED[n] = im.material); }); }' + NL +
        '  catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); scene = prevScene; return null; }' + NL +
        '  finally { scene = prevScene; _pClear(); REG.length = 0; }' + NL +
        '  var shiftZ = ((R.LAND || 0) - (R.SEA || 0)) * 0.5;' + NL +
        '  G.children.forEach(function (ch) { ch.position.y -= PORT.DECK; ch.position.z += shiftZ; });' + NL +
        '  _pFlora = _pFlora.map(function (s) { return Object.assign({}, s, { pos: [s.pos[0], +(s.pos[1] - PORT.DECK).toFixed(3), +(s.pos[2] + shiftZ).toFixed(3)] }); });' + NL +
        '  var dm = _pDims()[key]; G.userData = { key: key, v: v | 0, w: dm.w, d: dm.d, h: dm.h, floraSockets: _pFlora }; return G;' + NL +
        '}' + NL +
        _register_tail('port', '{ id: "port", name: %s, culture: "ancient", lineage: "vernacular", pack: "port", dims: _pDims, proto: _pProto, bind: function () { return null; }, trades: {}, errors: _KP_ERRS }' % json.dumps(spec['name']))
    )
    return safe('/* KRATOR_KITS bundle: port (tools/kit_pack.py) */' + NL + IIFE_OPEN + head + _concat_bound(ordered) + tail + IIFE_CLOSE), [rel(p) for p in ordered]


def _seal_cascade(spec):
    cdir = os.path.join(ROOT, 'kits', 'cascade', 'src')
    core_dir = os.path.join(ROOT, 'core')
    ordered = [
        os.path.join(core_dir, 'shader', '06-core-khook.js'),
        os.path.join(core_dir, 'shader', '06b-core-kcolor.js'),
        os.path.join(core_dir, 'rand', '08-core-rand.js'),
        os.path.join(core_dir, 'materials', 'record', '23-mat-record.js'),
        os.path.join(core_dir, 'materials', 'record', '24-tex-def.js'),
        os.path.join(core_dir, 'materials', 'record', '25-matlib-host.js'),
        os.path.join(core_dir, 'terrain', '37c-core-rubble.js'),
        os.path.join(core_dir, 'tags', '50-core-tags.js'),
        os.path.join(core_dir, 'tags', '52-core-tags-vocab.js'),
        os.path.join(cdir, '40-av-records.js'),
        os.path.join(cdir, '41-av-plans.js'),
        os.path.join(cdir, '42-av-facade.js'),
        os.path.join(cdir, '43-av-audit.js'),
        os.path.join(cdir, '44-av-site.js'),
        os.path.join(cdir, '50-av-kit.js'),
        os.path.join(cdir, '52-av-hero.js'),
    ]
    head = WINDOW_PROXY_HEAD + 'var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } }, tick = function () {}, TAGS = null;' + NL
    tail = (
        'var _CAS_DEFS = {' + NL +
        '  cascade_republican: { state: "refurbished", culture: "republican", name: "Cascade Arcology (Iron Republic Hydropower)", family: "arcology", w: 372, d: 372, h: 220 },' + NL +
        '  cascade_intact: { state: "intact", culture: "ancient", name: "Arcvillage I (Ancient Prime Dynamo Intact)", family: "arcology", w: 372, d: 372, h: 220 },' + NL +
        '  cascade_ruined: { state: "ruined", culture: "ancient", name: "Arcvillage Ruin (Post-Cataclysm)", family: "ruin", w: 372, d: 372, h: 196 }' + NL +
        '};' + NL +
        'function _casDims() { var out = {}; Object.keys(_CAS_DEFS).forEach(function (k) { var d = _CAS_DEFS[k]; out[k] = { w: d.w, d: d.d, h: d.h, name: d.name, family: d.family, types: ["civic", "industry", "residential"], wealth: 0.85, variants: 1 }; }); return out; }' + NL +
        'function _casProto(key, v) { var d = _CAS_DEFS[key]; if (!d) return null; try { var P = AV.plan({ state: d.state, culture: d.culture, seed: 19690 }); var g = AV.buildHero(P, { x: 0, y: 0, z: 0 }); g.userData = { key: key, v: 0, w: d.w, d: d.d, h: d.h }; return g; } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; } }' + NL +
        _register_tail('cascade', '{ id: "cascade", name: %s, culture: "republican", lineage: "vernacular", pack: "cascade", dims: _casDims, proto: _casProto, bind: function () { return null; }, trades: {}, errors: _KP_ERRS }' % json.dumps(spec['name']))
    )
    return safe('/* KRATOR_KITS bundle: cascade (tools/kit_pack.py) */' + NL + IIFE_OPEN + head + _concat_bound(ordered) + tail + IIFE_CLOSE), [rel(p) for p in ordered]


def _seal_arcoforte(spec):
    adir = os.path.join(ROOT, 'kits', 'arcoforte', 'src')
    anc_dir = os.path.join(ROOT, 'kits', 'ancients', 'src')
    core_dir = os.path.join(ROOT, 'core')
    fmap = {
        '06-core-khook.js': os.path.join(core_dir, 'shader', '06-core-khook.js'),
        '06b-core-kcolor.js': os.path.join(core_dir, 'shader', '06b-core-kcolor.js'),
        '08-core-rand.js': os.path.join(core_dir, 'rand', '08-core-rand.js'),
        '10-core-door.js': os.path.join(core_dir, 'door', '10-core-door.js'),
        '10-core-drawn.js': os.path.join(core_dir, 'drawn', '10-core-drawn.js'),
        '20-core-ruins.js': os.path.join(core_dir, 'ruins', '20-core-ruins.js'),
        '20-core-walk.js': os.path.join(core_dir, 'walk', '20-core-walk.js'),
        '56-mat-v5.js': os.path.join(core_dir, 'materials', '68-mat-v5.js'),
        '57-mat-salvage.js': os.path.join(anc_dir, '69-mat-salvage.js'),
        '58y-ancients-matlib.js': os.path.join(anc_dir, '88y-ancients-matlib.js'),
        '35-core-strata.js': os.path.join(core_dir, 'terrain', '35-core-strata.js'),
        '35z-core-strata-shade.js': os.path.join(core_dir, 'terrain', 'host', '35-core-strata-shade.js'),
        '37c-core-rubble.js': os.path.join(core_dir, 'terrain', '37c-core-rubble.js'),
    }
    for fn in ('10-core.js', '12-stats.js', '20-textures.js', '22-materials.js', '30-kit.js', '32-surfaces.js', '34-kitdefs.js', '36-decor.js', '38-helpers2.js', '50-registry.js', '54-mat-concrete.js'):
        p = os.path.join(anc_dir, fn)
        fmap[fn] = p if os.path.isfile(p) else os.path.join(core_dir, 'materials', fn)
    for fn in ('23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js'):
        fmap[fn] = os.path.join(core_dir, 'materials', 'record', fn)
    for fn in ('50-core-tags.js', '52-core-tags-vocab.js', '53-core-tags-host.js'):
        fmap[fn] = os.path.join(core_dir, 'tags', fn)
    for fn in ('30-af-plan.js', '31-af-interiors.js', '32-af-rules.js', '45-host-stage.js', '60-af-draw-base.js', '62-af-draw-ring.js', '64-af-draw-crown.js'):
        fmap[fn] = os.path.join(adir, fn)
    ordered = [fmap[k] for k in sorted(fmap)]
    head = (
        WINDOW_PROXY_HEAD +
        'var innerWidth = 1280, innerHeight = 720, devicePixelRatio = 1;' + NL +
        'var THREE = new Proxy(_HOST_ROOT.THREE, { get: function (t, k) {' +
        ' if (k === "WebGLRenderer") return function () { return { getContext: function () { return null; }, setPixelRatio: function () {}, setSize: function () {}, domElement: {}, capabilities: { getMaxAnisotropy: function () { return 4; } } }; };' +
        ' return t[k]; } });' + NL
    )
    tail = (
        'var _AF_BUILT = new THREE.Group(); _AF_BUILT.name = "arcoforte_complex#0";' + NL +
        'scene.children.slice().forEach(function (ch) {' + NL +
        '  if (ch.isLight || ch.isCamera || ch.name === "af-ground" || /ground|terrain|sea|water/i.test(ch.name || "")) return;' + NL +
        '  _AF_BUILT.add(ch.clone(true));' + NL +
        '});' + NL +
        '_AF_BUILT.children.forEach(function (ch) { ch.position.y -= 74; });' + NL +
        'function _afDims() { return { arcoforte_complex: { w: 576, d: 600, h: 226, name: "Arcoforte Sea-Cliff Arcology", family: "arcology", types: ["civic", "residential", "industry"], wealth: 0.9, variants: 1 } }; }' + NL +
        'function _afProto(k, _v) { if (k !== "arcoforte_complex") return null; var g = _AF_BUILT.clone(true); g.userData = { key: k, v: 0, w: 576, d: 600, h: 226 }; return g; }' + NL +
        _register_tail('arcoforte', '{ id: "arcoforte", name: %s, culture: "ancient", lineage: "vernacular", pack: "ancients", dims: _afDims, proto: _afProto, bind: function () { return null; }, trades: {}, errors: _KP_ERRS }' % json.dumps(spec['name']))
    )
    return safe('/* KRATOR_KITS bundle: arcoforte (tools/kit_pack.py) */' + NL + IIFE_OPEN + head + _concat_bound(ordered) + tail + IIFE_CLOSE), [rel(p) for p in ordered]


def _seal_ancient_transit(spec):
    tdir = os.path.join(ROOT, 'kits', 'ancient-transit')
    tb = _load_mod('_at_bundle', os.path.join(tdir, 'transit_bundle.py'))
    core_dir = os.path.join(ROOT, 'core')
    pre_files = [
        os.path.join(core_dir, 'shader', '06-core-khook.js'),
        os.path.join(core_dir, 'shader', '06b-core-kcolor.js'),
        os.path.join(core_dir, 'rand', '08-core-rand.js'),
        os.path.join(core_dir, 'space', '20-core-space.js'),
        os.path.join(core_dir, 'materials', 'record', '23-mat-record.js'),
        os.path.join(core_dir, 'materials', 'record', '24-tex-def.js'),
        os.path.join(core_dir, 'materials', 'record', '25-matlib-host.js'),
        os.path.join(core_dir, 'tags', '50-core-tags.js'),
        os.path.join(core_dir, 'tags', '52-core-tags-vocab.js'),
    ]
    data_frags = [p for _, p in tb.fragments(data_only=True)]
    draw_frags = [os.path.join(tdir, 'src', f) for f in tb.DRAW]
    furn_js = tb.furniture()
    sources = [rel(p) for p in pre_files + data_frags + draw_frags]
    head = WINDOW_PROXY_HEAD + 'var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } };' + NL
    body = (
        _concat_bound(pre_files + data_frags) +
        'var KTRANSIT = _KP_WIN.KTRANSIT || (typeof KTRANSIT !== "undefined" ? KTRANSIT : null);' + NL +
        furn_js + NL +
        'var KratorTransitFurniture = _KP_WIN.KratorTransitFurniture || (typeof KratorTransitFurniture !== "undefined" ? KratorTransitFurniture : null);' + NL +
        _concat_bound(draw_frags)
    )
    tail = (
        'var _AT_ITEMS = {' + NL +
        '  at_highway_intact: { name: "Elevated Highway Span (Intact)", w: 22, d: 48, h: 14, family: "highway", build: function () { var H = KTRANSIT.highway([[0, -24], [0, 24]], { id: "hw_i", ground: function () { return 0; }, span: 24, width: 18, lanes: 4, collapse: 0, spall: 0 }); return KTRANSIT.draw.highway(H, { furn: KratorTransitFurniture }); } },' + NL +
        '  at_highway_ruined: { name: "Elevated Highway Span (Ruined)", w: 24, d: 48, h: 14, family: "highway", build: function () { var H = KTRANSIT.highway([[0, -24], [0, 24]], { id: "hw_r", ground: function () { return 0; }, span: 24, width: 18, lanes: 4 }); return KTRANSIT.draw.highway(H, { furn: KratorTransitFurniture }); } },' + NL +
        '  at_elevated_station: { name: "Elevated Rail Station", w: 24, d: 200, h: 16, family: "station", build: function () { var R = KTRANSIT.rail([[0, -100], [0, 100]], { id: "rl_s", ground: function () { return 0; }, elevated: true, stations: [100], ruin: { intact: 1 }, stationRuin: { intact: 1 } }); return KTRANSIT.draw.rail(R, {}); } },' + NL +
        '  at_grade_crossing: { name: "Cargo Rail & Level Crossing", w: 20, d: 40, h: 6, family: "rail", build: function () { var R = KTRANSIT.rail([[0, -20], [0, 20]], { id: "rl_g", ground: function () { return 0; }, elevated: false, crossings: [{ s: 20, yaw: 1.5708, width: 10, state: "intact" }] }); return KTRANSIT.draw.rail(R, {}); } },' + NL +
        '  at_subway_station: { name: "Subway Cut-and-Cover Station", w: 32, d: 200, h: 14, family: "station", build: function () { var SW = KTRANSIT.subway([[0, -100], [0, 100]], { id: "sw_s", ground: function () { return 0; }, stations: [100], stationStates: ["intact"], ruin: { intact: 1, cracked: 0, collapsed: 0, silted: 0 } }); var g = KTRANSIT.draw.subway(SW, { furn: KratorTransitFurniture }); g.children.forEach(function (c) { c.position.y += 11.0; }); return g; } }' + NL +
        '};' + NL +
        'function _atDims() { var out = {}; Object.keys(_AT_ITEMS).forEach(function (k) { var d = _AT_ITEMS[k]; out[k] = { w: d.w, d: d.d, h: d.h, name: d.name, family: d.family, types: ["infrastructure", "transit"], wealth: 0.7, variants: 1 }; }); return out; }' + NL +
        'function _atProto(key, _v) { var d = _AT_ITEMS[key]; if (!d) return null; try { var g = d.build(); g.userData = { key: key, v: 0, w: d.w, d: d.d, h: d.h }; return g; } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; } }' + NL +
        _register_tail('ancient-transit', '{ id: "ancient-transit", name: %s, culture: "ancient", lineage: "vernacular", pack: "ancient-transit", dims: _atDims, proto: _atProto, bind: function () { return null; }, trades: {}, errors: _KP_ERRS }' % json.dumps(spec['name']))
    )
    return safe('/* KRATOR_KITS bundle: ancient-transit (tools/kit_pack.py) */' + NL + IIFE_OPEN + head + body + tail + IIFE_CLOSE), sources


# ==============================================================================
# LINEAGE 3: Xanadu + Qiblai (delegating directly to kits/xanadu/kit_bundle.py)
# ==============================================================================
def _seal_xanadu(spec):
    kit_id = spec['id']
    xdir = os.path.join(ROOT, 'kits', 'xanadu')
    if xdir not in sys.path:
        sys.path.insert(0, xdir)
    xbundle = _load_mod('_xa_kit_bundle', os.path.join(xdir, 'kit_bundle.py'))
    raw_js, sources = xbundle.bundle(key='_XAK', scrap=bool(spec.get('scrap')), qiblai=bool(spec.get('qiblai')), hollow=bool(spec.get('hollow')), modular=not spec.get('temples') and not spec.get('halls') and not spec.get('atitlan') and not spec.get('garden'), temples=bool(spec.get('temples')), halls=bool(spec.get('halls')), atitlan=bool(spec.get('atitlan')), garden=bool(spec.get('garden')))
    trades = load_trades_map(spec)
    kfilter = spec.get('key_filter')
    filt_js = ('var _KF = new RegExp(%s);' % json.dumps(kfilter)) if kfilter else 'var _KF = null;'
    wrap = (
        '/* KRATOR_KITS bundle: %s (via kits/xanadu/kit_bundle.py) */%s%s%s%s%s' % (kit_id, NL, IIFE_OPEN, WINDOW_PROXY_HEAD, raw_js, NL) +
        filt_js + NL +
        'function _xDims() { var raw = _XAK.dims(), out = {}; Object.keys(raw).forEach(function (k) { if (!_KF || _KF.test(k)) out[k] = raw[k]; }); return out; }' + NL +
        # the pack cuts every doorway through and stands a room behind it, so a solid body's lock is dropped ({carved: true});
        # any other lock is the door's own and is written to the portal (KratorKitDoors honours it: the owner, 2026-12-05)
        # a modular def's town options (kits/xanadu/mod-menu.json) reach 88r's xmodBuild through XMOD_PROTO_OPTS for this one call
        'function _xProto(k, v, o) { if (_KF && !_KF.test(k)) return null; var _m = o && (o.frame || o.trade || o.small || o.mix || o.drop || o.len != null) ? o : null;' + NL +
        '  if (_m) _HOST_ROOT.XMOD_PROTO_OPTS = { frame: _m.frame, trade: _m.trade, small: _m.small, mix: _m.mix, drop: _m.drop, len: _m.len, hgt: _m.hgt, fin: _m.fin };' + NL +
        '  try { return _XAK.proto(k, v | 0, Object.assign({ carved: true }, %s, o || {})); } finally { if (_m) _HOST_ROOT.XMOD_PROTO_OPTS = null; } }' % json.dumps(spec.get('proto_opts') or {}) + NL +
        _register_tail(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "xanadu", pack: %s, dims: _xDims, proto: _xProto, bind: _XAK.bind, trades: %s, errors: _XAK.errors || [] }' % (
            json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(spec.get('pack')), json.dumps(trades, sort_keys=True))) +
        IIFE_CLOSE
    )
    return safe(wrap), sources


# ==============================================================================
# LINEAGE 4: Yuni-Fork Engine (Yuni, Locus, Eastern Abyssal, Abyss-Salvage) + Post-Apoc / SW-Arcology
# ==============================================================================
LOCUS_PARTS = {'59-civic.js': ['59a-civic-park.js', '59b-civic-library.js', '59c-civic-furniture.js']}


def _seal_yuni_family(spec):
    kit_id = spec['id']
    if spec.get('post_apoc') or spec.get('sw_arcology'):
        pdir = os.path.join(ROOT, 'kits', 'post-apoc')
        if pdir not in sys.path:
            sys.path.insert(0, pdir)
        import apoc_bundle
        if spec.get('sw_arcology'):
            sdir = os.path.join(ROOT, 'kits', 'sw-arcology')
            if sdir not in sys.path:
                sys.path.insert(0, sdir)
            import swa_bundle
            raw_js = swa_bundle.bundle()
            sources = [rel(apoc_bundle.path(f)) for f in apoc_bundle.files(swa_bundle.DEFAULT_PA_DEFS)] + [rel(p) for p in swa_bundle.SWA_EXTRA]
            kfilt_js = 'if (!/^swa-/.test(k)) return;'
        else:
            src_dir = os.path.join(pdir, 'src')
            defs = sorted(f for f in os.listdir(src_dir) if re.match(r'[4-7]\d-', f) and f.endswith('.js'))
            raw_js = apoc_bundle.bundle(defs)
            sources = [rel(apoc_bundle.path(f)) for f in apoc_bundle.files(defs)] + ['kits/post-apoc/src/' + g for g in (apoc_bundle.GLUE,) + getattr(apoc_bundle, 'GLUE_AFTER', ())]
            kfilt_js = ''
        trades = load_trades_map(spec)
        pa_door_pre = _concat_bound([os.path.join(ROOT, 'core', 'door', f) for f in ('10-core-door.js', '20-core-glass.js', '30-core-door-leaf.js')])
        pa_ix_mod = _load_mod('_pa_ix_bundle', os.path.join(ROOT, 'kits', 'interiors', 'kit_bundle.py'))
        pa_ix_js = pa_ix_mod.bundle(['post-apoc'])
        wrap = (
            '/* KRATOR_KITS bundle: %s (via apoc_bundle/swa_bundle) */%s' % (kit_id, NL) +
            IIFE_OPEN + WINDOW_PROXY_HEAD +
            'var KWALK = null;' + NL +
            'var KratorFurniture = { FURN_BY_KEY: {}, has: function () { return false; }, entryDims: function () { return { w: 1, d: 1, h: 1 }; }, batch: function () { return { add: function () {}, place: function () {}, flush: function () { return new THREE.Group(); }, tris: 0 }; }, setDetail: function () {} };' + NL +
            'var KRAND = (function(){ ' + rd(os.path.join(ROOT, 'core', 'rand', '08-core-rand.js')) + '; return _KP_WIN.KRAND; })();' + NL +
            'var KTAGS = (function(){ ' + rd(os.path.join(ROOT, 'core', 'tags', '50-core-tags.js')) + '; return _KP_WIN.KTAGS; })();' + NL +
            'var KFURN = (function(){ ' + rd(os.path.join(ROOT, 'core', 'furnish', '50-core-furnish.js')) + NL + rd(os.path.join(ROOT, 'core', 'furnish', '52-core-furnish-draw.js')) + NL + rd(os.path.join(ROOT, 'core', 'furnish', '53-core-furnish-host.js')) + '; return _KP_WIN.KFURN; })();' + NL +
            pa_door_pre +
            pa_ix_js + NL +
            'var KratorInteriors = _KP_WIN.KratorInteriors || (typeof KratorInteriors !== "undefined" ? KratorInteriors : null);' + NL +
            raw_js + NL +
            'var _PA = _KP_WIN.KratorPostApoc || (typeof KratorPostApoc !== "undefined" ? KratorPostApoc : null);' + NL +
            'function _paDims() { var out = {}, D = (_PA && _PA.DEFS) || {}; Object.keys(D).forEach(function (k) { ' + kfilt_js + ' var d = D[k]; if (!d) return;' + NL +
            '  var decl = _PA.declOf ? _PA.declOf(k, 0) : d;' + NL +
            '  out[k] = { w: +((decl && decl.w) || d.w || 8), d: +((decl && decl.d) || d.d || 8), h: +((decl && decl.h) || d.h || 6), name: d.name || k, family: d.family || d.cat || "post-apoc", types: [].concat(d.types || []), wealth: d.wealth == null ? 0.4 : d.wealth, variants: d.variants || 2 }; }); return out; }' + NL +
            'function _paProto(key, v) { if (!_PA || !_PA.DEFS[key]) return null; var dm = _paDims()[key]; if (!dm) return null;' + NL +
            '  if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
            '  _PA.setInteriors(!!KratorInteriors);' + NL +
            '  var g = _PA.build([{ key: key, x: 0, z: 0, ry: 0, o: { v: v | 0, y: 0 } }]);' + NL +
            '  var kd = (typeof KDOOR !== "undefined" && KDOOR && Array.isArray(KDOOR.list)) ? KDOOR.list.map(function (R) { return { id: R.id, at: R.at, hinge: R.hinge, p0: R.p0, yaw: R.yaw, sign: R.sign, w: R.w, h: R.h, t: R.t, kind: R.kind || "swing", pair: !!R.pair, style: R.style || null }; }) : [];' + NL +
            '  if (typeof KDOOR !== "undefined" && KDOOR && KDOOR.clear) KDOOR.clear();' + NL +
            '  g.userData = { key: key, v: v | 0, w: dm.w, d: dm.d, h: dm.h, doors: kd }; return g; }' + NL +
            _register_tail(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "yuni", pack: %s, dims: _paDims, proto: _paProto, bind: function () { return null; }, trades: %s, errors: _KP_ERRS }' % (
                json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(spec.get('pack')), json.dumps(trades, sort_keys=True))) +
            IIFE_CLOSE
        )
        return safe(wrap), sources

    locus_src = os.path.join(ROOT, 'settlements', 'locus', 'src')
    for kd in ('yuni', 'locus', 'eastern-abyssal', 'abyss-salvage'):
        p = os.path.join(ROOT, 'kits', kd)
        if os.path.isdir(p) and p not in sys.path:
            sys.path.insert(0, p)
    import yunikit, locuskit, abysskit

    engine_files = [os.path.join(locus_src, f) for f in ('05-palette.js', '10-core.js', '45-kit.js', '47-texture.js', '50-structure.js', '53-assets.js')]
    # 45-kit.js builds its night light volume with KNLV.create at load: core/interiors' one copy goes before it
    engine_files.insert(2, os.path.join(ROOT, 'core', 'interiors', '20-core-roomlight-host.js'))
    mode = spec['yuni_mode']
    if mode == 'yuni':
        bfiles = [yunikit.path(f) for f in ('56-mid.js', '57-poor.js', '58-rich.js', '59-civic.js')]
        target_name = 'yuni'
        match_js = 'function _ykMatch(A) { return !A.kit; }'
    elif mode == 'locus':
        bfiles = [yunikit.path('56-mid.js')] + [locuskit.path(f) for f in locuskit.FILES]
        target_name = 'locus'
        match_js = 'function _ykMatch(A) { return Array.isArray(A.kit) ? A.kit.indexOf("locus") >= 0 : A.kit === "locus"; }'
    elif mode == 'yuni-sites':
        # the planned Yuni sites' own pieces (kits/yuni extra 59t, and 59v's buildings round 59u's rooms; openworld/PLAN-YUNI-SITES.md
        # step S7, 2026-12-23): walls, towers, gates, yards and the sites' buildings, for the Godot pass that draws YSITES' records.
        # 59s (YSITES, plain data) for the footprints 59t and 59v read; core/rand before it
        bfiles = [yunikit.path(f) for f in ('56-mid.js', '57-poor.js', '58-rich.js', '59-civic.js')] + [
            os.path.join(ROOT, 'core', 'rand', '08-core-rand.js')] + [os.path.join(ROOT, 'kits', 'yuni', 'extra', f) for f in (
            '59s-yu-sites-record.js', '59u-yu-sites-rooms.js', '59t-yu-sites-parts.js', '59v-yu-sites-blocks.js')]
        target_name = 'yuni'
        match_js = 'function _ykMatch(A) { return /^site_/.test(A.key); }'
    elif mode == 'abyss-salvage':
        import abysssalvage
        bfiles = [locuskit.path(f) for f in locuskit.FILES] + [abysskit.path(f) for f in abysskit.FILES] + [abysssalvage.path(f) for f in abysssalvage.FILES + ['65y-yuni-scrap.js']]   # Yuni's shapes in scrap, for Darling: no page loads them
        target_name = 'abyss'
        match_js = 'function _ykMatch(A) { return /^(swamp|ysc)_/.test(A.key); }'
    else:
        # the abyss builders draw with the LOCUS.* helpers (piles, decks, stairs, guyed poles) and the Locus plants (the salt rice and
        # reed the farm sets out): kits/locus 64, as the kit's sheet reads them
        bfiles = [locuskit.path(f) for f in ('64-locus-core.js', '64-locus-plants.js')] + [abysskit.path(f) for f in abysskit.FILES]
        target_name = 'abyss'
        match_js = 'function _ykMatch(A) { return Array.isArray(A.kit) ? A.kit.indexOf("abyss") >= 0 : A.kit === "abyss"; }'
    bfiles.append(os.path.join(locus_src, '72-lights.js'))

    all_files = engine_files + bfiles
    parts, sources = [], []
    for f in all_files:
        sources.append(rel(f))
        extra_parts = LOCUS_PARTS.get(os.path.basename(f), [])
        for ep in extra_parts:
            sources.append(rel(os.path.join(os.path.dirname(f), ep)))
        s = rd(f) + ''.join(rd(os.path.join(os.path.dirname(f), ep)) for ep in extra_parts)
        if f.endswith('10-core.js'):
            s = s.replace('window.YUNI_TARGET', json.dumps(target_name))
        # plain-data fragments publish on the (proxied) root; the builders read them by bare name
        bind = {'08-core-rand.js': 'KRAND', '59s-yu-sites-record.js': 'YSITES', '59u-yu-sites-rooms.js': 'YSROOMS'}.get(os.path.basename(f))
        if bind and mode == 'yuni-sites':
            s += '%svar %s = window.%s;%s' % (NL, bind, bind, NL)
        parts.append('/* ---- %s ---- */%s%s%s;%s' % (rel(f), NL, s, NL, NL))

    trades = load_trades_map(spec)
    head = (
        WINDOW_PROXY_HEAD +
        'var FAST = false, scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } };' + NL +
        'var ERR = function (m) { _KP_ERRS.push(String(m).slice(0, 500)); };' + NL +
        'var FURNISH = function () { return null; }, FURNISH_ROOM = function () { return null; }, furnishAt = function () { return null; };' + NL
    )
    tail = (
        match_js + NL +
        'function _ykDims() {' + NL +
        '  var out = {};' + NL +
        '  ASSETS.forEach(function (A) {' + NL +
        '    if (!_ykMatch(A)) return;' + NL +
        '    var wv = A.wealth ? ((A.wealth[0] + A.wealth[1]) / 2) : 0.5;' + NL +
        '    out[A.key] = { w: +(A.w || 6), d: +(A.d || 6), h: +(A.h || 8), name: A.name || A.key, family: A.family || "misc",' + NL +
        '      types: (A.types || []).slice(), wealth: wv, variants: A.variants || 1 };' + NL +
        '  });' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _ykProto(key, v) {' + NL +
        '  var A = ASSET_BY_KEY[key]; if (!A || !_ykMatch(A)) return null;' + NL +
        '  var G = new THREE.Group(); G.name = key + "#" + (v | 0);' + NL +
        '  var prevScene = scene; scene = G; KIT_EMITTED = false; BUCKET = {}; MBK = {}; SITES.length = 0; NL_LAMPS.length = 0; NL_WINDOWS.length = 0;' + NL +
        '  var out = null;' + NL +
        '  try { out = buildAsset(key, 0, 0, 0, { y: 0, variant: v | 0, seed: 1, wealth: 0.5 }); emitBuckets(); emitMerged(); }' + NL +
        '  catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); scene = prevScene; return null; }' + NL +
        '  var lamps = NL_LAMPS.slice(), wins = NL_WINDOWS.slice();' + NL +
        '  scene = prevScene; BUCKET = {}; MBK = {}; SITES.length = 0; NL_LAMPS.length = 0; NL_WINDOWS.length = 0;' + NL +
        '  G.userData = { key: key, v: v | 0, w: A.w, d: A.d, h: A.h || 8, doors: (out && out.doors) || [], lamps: lamps, windows: wins, port: { town: "locus" } };' + NL +
        '  return G;' + NL +
        '}' + NL +
        _register_tail(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "yuni", pack: %s, dims: _ykDims, proto: _ykProto, bind: function () { return null; }, trades: %s, errors: _KP_ERRS }' % (
            json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(spec.get('pack')), json.dumps(trades, sort_keys=True)))
    )
    js = safe('/* KRATOR_KITS bundle: %s (tools/kit_pack.py, read in place) */%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, ''.join(parts), tail, IIFE_CLOSE))
    return js, sources


# ==============================================================================
# LINEAGE 5: Master Catalog Engine (Voth, Scrap Voth, Beast Riders)
# ==============================================================================
def _seal_catalog(spec):
    kit_id = spec['id']
    core_files = [
        os.path.join(ROOT, 'core', 'rand', '08-core-rand.js'),
        os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'),
        os.path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'),
        *[os.path.join(ROOT, 'core', 'modhouse', mf) for mf in MODHOUSE_HELPERS],
        os.path.join(ROOT, 'core', 'sockets', '38-symbols.js'),
        os.path.join(ROOT, 'core', 'catalog', 'krator-furniture-core.js'),
    ]
    if kit_id == 'voth':
        vreg = os.path.join(ROOT, 'settlements', 'voth', 'catalog', 'registry')
        vmod = os.path.join(ROOT, 'settlements', 'voth', 'catalog', 'mod')
        bfiles = [
            os.path.join(ROOT, 'kits', 'catalog', 'krator-master-buildings-voth.js'),
            os.path.join(vreg, 'voth-housing.js'),
            os.path.join(vreg, 'voth-manors.js'),
            os.path.join(vreg, 'voth-shops.js'),
            os.path.join(vreg, 'voth-taverns.js'),
            os.path.join(vreg, 'voth-warehouses.js'),
            os.path.join(vreg, 'voth-civic.js'),
            os.path.join(vreg, 'voth-military.js'),
            os.path.join(vreg, 'voth-city-captured.data.js'),
            os.path.join(vreg, 'voth-city-captured.js'),
            os.path.join(vmod, 'voth-mod-record.js'),
            os.path.join(vreg, 'voth-modular.js'),
        ]
        bfiles = [p for p in bfiles if os.path.isfile(p)]
    elif kit_id == 'voth-scrap':
        vreg = os.path.join(ROOT, 'settlements', 'voth', 'catalog', 'registry')
        vmod = os.path.join(ROOT, 'settlements', 'voth', 'catalog', 'mod')
        bfiles = [p for p in [
            os.path.join(ROOT, 'kits', 'sw-arcology', 'voth-scrap.js'),
            os.path.join(vmod, 'voth-scrap-mod-record.js'),
            os.path.join(vreg, 'voth-scrap-modular.js'),
        ] if os.path.isfile(p)]
    elif kit_id == 'voth-colony':
        vreg = os.path.join(ROOT, 'settlements', 'voth', 'catalog', 'registry')
        vmod = os.path.join(ROOT, 'settlements', 'voth', 'catalog', 'mod')
        bfiles = [p for p in [
            os.path.join(vmod, 'voth-colony-mod-record.js'),
            os.path.join(vreg, 'voth-colony-modular.js'),
        ] if os.path.isfile(p)]
    elif kit_id == 'korona':
        kor_src = os.path.join(ROOT, 'kits', 'korona', 'src')
        bfiles = [os.path.join(kor_src, f) for f in sorted(os.listdir(kor_src))
                  if f[0].isdigit() and f.endswith('.js') and not f.startswith(('8', '9'))]
    else:
        br_src = os.path.join(ROOT, 'kits', 'beast-riders', 'src')
        bfiles = [os.path.join(br_src, f) for f in sorted(os.listdir(br_src))
                  if f[0].isdigit() and f.endswith('.js') and not f.startswith(('60-', '76-', '8', '9'))]

    ordered = core_files + bfiles
    sources = [rel(p) for p in ordered]
    trades = load_trades_map(spec)

    head = (
        WINDOW_PROXY_HEAD +
        'var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } };' + NL
    )
    voth_only_js = 'if (A.family === "vessel" || /^(voth_city_canoe|voth_city_ferry|voth_city_ship_|voth_city_caravan_cart)$/.test(k)) return;' if kit_id == 'voth' else ''
    tail = (
        'var _catLinSeen = new WeakSet(), _catGeoLinSeen = new WeakSet();' + NL +
        'function _srgbToLin1(c) { return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4); }' + NL +
        'function _inferVothFam(m) {' + NL +
        '  var ud = (m && m.userData) || {};' + NL +
        '  var f = ud.texFamily || ud.fam || ud.family || "";' + NL +
        '  if (f === "metal" || f === "iron" || f === "rust") return "vsSteel";' + NL +
        '  if (f === "gold" || f === "bronze") return "vsBronze";' + NL +
        '  if (f === "jade" || f === "ceramic") return "vsVerd";' + NL +
        '  if (f === "obsidian") return "vsBasalt";' + NL +
        '  if (f === "lacquer" || f === "wood") return "vsWood";' + NL +
        '  if (f && f !== "mat") return f;' + NL +
        '  if (!m || !m.color) return "vsStone";' + NL +
        '  var r = m.color.r, g = m.color.g, b = m.color.b, mx = Math.max(r, g, b), mn = Math.min(r, g, b);' + NL +
        '  if (mx < 0.06) return "vsBasalt";' + NL +
        '  if (g > r * 1.08 && g > b * 1.05) return "vsVerd";' + NL +
        '  if (r > g * 1.38 && g > b * 1.15 && r > 0.16) return "vsMud";' + NL +
        '  if (r > b * 1.35 && mx < 0.22) return "vsWood";' + NL +
        '  if (r > 0.45 && g > 0.35 && b < 0.14) return "vsBronze";' + NL +
        '  return "vsStone";' + NL +
        '}' + NL +
        'function _catDims() {' + NL +
        '  var out = {};' + NL +
        '  Object.keys(ASSET_BY_KEY).forEach(function (k) {' + NL +
        '    var A = ASSET_BY_KEY[k]; if (!A) return; ' + voth_only_js + NL +
        '    out[k] = { w: +(A.w || 6), d: +(A.d || 6), h: +(A.h || 6), name: A.name || k, family: A.family || "misc",' + NL +
        '      types: [].concat(A.types || []), wealth: A.wealth == null ? 0.5 : (Array.isArray(A.wealth) ? (A.wealth[0] + A.wealth[1]) / 2 : A.wealth),' + NL +
        '      variants: A.variants || 2 };' + NL +
        '  });' + NL +
        '  return out;' + NL +
        '}' + NL +
        'function _catProto(key, v) {' + NL +
        '  var k = key, A = ASSET_BY_KEY[key]; if (!A) return null; ' + voth_only_js + NL +
        '  var g = null;' + NL +
        '  try { g = buildAsset(key, 0, 0, 0, { variant: v | 0, seed: 1, y: 0 }); } catch (e) { _KP_ERRS.push(key + ": " + String(e && e.message || e)); return null; }' + NL +
        '  if (!g) return null;' + NL +
        '  scene.remove(g); if (typeof INSTANCES !== "undefined") INSTANCES.length = 0;' + NL +
        '  g.traverse(function (o) {' + NL +
        '    if (!o.isMesh) return;' + NL +
        '    var m = o.material;' + NL +
        '    if (m && !_catLinSeen.has(m)) {' + NL +
        '      _catLinSeen.add(m);' + NL +
        '      if (m.color && typeof m.color.convertSRGBToLinear === "function") m.color.convertSRGBToLinear();' + NL +
        '      m.userData = m.userData || {};' + NL +
        '      if (' + json.dumps(kit_id in ('voth', 'voth-scrap', 'voth-colony')) + ') m.userData.fam = _inferVothFam(m);' + NL +
        '      else if (!m.userData.fam) m.userData.fam = m.userData.texFamily || m.userData.family || "stone";' + NL +
        '    }' + NL +
        '    var ca = o.geometry && o.geometry.attributes && o.geometry.attributes.color;' + NL +
        '    if (ca && !_catGeoLinSeen.has(ca)) {' + NL +
        '      _catGeoLinSeen.add(ca);' + NL +
        '      var arr = ca.array; for (var i = 0; i < arr.length; i++) arr[i] = _srgbToLin1(arr[i]);' + NL +
        '    }' + NL +
        '  });' + NL +
        '  g.userData = { key: key, v: v | 0, w: +(A.w || 6), d: +(A.d || 6), h: +(A.h || 6), error: g.userData && g.userData.error };' + NL +
        '  return g;' + NL +
        '}' + NL +
        _register_tail(kit_id, '{ id: %s, name: %s, culture: %s, lineage: "catalog", pack: %s, dims: _catDims, proto: _catProto, bind: function () { return null; }, trades: %s, errors: _KP_ERRS }' % (
            json.dumps(kit_id), json.dumps(spec['name']), json.dumps(spec['culture']), json.dumps(spec.get('pack')), json.dumps(trades, sort_keys=True)))
    )
    js = safe('/* KRATOR_KITS bundle: %s (tools/kit_pack.py, read in place) */%s%s%s%s%s%s' % (
        kit_id, NL, IIFE_OPEN, head, _concat_bound(ordered), tail, IIFE_CLOSE))
    return js, sources


# ==============================================================================
# NON-BUILDING / PLAN-ONLY FOLDERS IN kits/ (DOCUMENTED & INTENTIONALLY SKIPPED)
# ==============================================================================
NON_BUILDING_KITS = {
    'furniture': 'plan-only (SPEC.md only, no src/ — runtime furniture lives in kits/catalog)',
    'catalog': 'shared furniture library (its 2 building catalogs voth & beast-riders ARE registered in KITS)',
    'construction': 'scaffolding & crane wrapper around completed building prototypes',
    'crops': 'climate/crop data records (consumed by kits/cascade and biome farms)',
    'extraplanar': 'mechs-rigged hunters, creatures, and weather phenomena (not buildings)',
    'fauna': 'animal/mount/livestock builders',
    'interiors': 'indoor ROOM() furnishing engine (consumed inside building kits)',
    'ancients-interiors': 'indoor ship/facility hall recipes (consumed by ancients & metropolis)',
    'mechs': 'rigged walker/mech assemblies',
    'motor-vehicles': 'wheeled/tracked vehicle builders',
    'resources': 'ore/mineral resource nodes',
    'ringsea': '31 watercraft & ship hulls',
}


# ==============================================================================
# MASTER REGISTRY OF CULTURAL & ARCHITECTURAL BUILDING KITS (51 KITS ACROSS 5 LINEAGES)
# ==============================================================================
KITS = [
    # Lineage 1: core/engine
    {'id': 'islanders', 'name': 'Ring Sea Islanders (West Rumah & Kautoa)', 'culture': 'islander', 'lineage': 'core_engine',
     'dir': 'kits/islanders', 'pack': 'islanders', 'trades_dir': 'kits/islanders',
     # extra/88s-88t (KRMOD, PF-02 Tei Lete's cove) lay the whole cove at load on core/camp's KCAMP.pirateCove: the bundle takes core/camp
     'needs_camp': True,
     'resources': ('42r-res-ore.js', '44r-res-nodes.js'), 'defaultDoorH': 2.2, 'access': 'pile'},
    {'id': 'eternian', 'name': 'Eternal State (Grand Canal & Scholar-Official)', 'culture': 'eternian', 'lineage': 'core_engine',
     'dir': 'kits/eternian', 'pack': 'eternian', 'trades_dir': 'kits/eternian', 'defaultDoorH': 2.5, 'access': 'ground'},
    {'id': 'yusar', 'name': 'Cyberpunk Yusar (Scrap Eternian & Quarantine Enclaves)', 'culture': 'yusar', 'lineage': 'core_engine',
     'dir': 'kits/yusar', 'pack': 'yusar', 'trades_dir': 'kits/yusar', 'kit_bundle': True, 'defaultDoorH': 2.3, 'access': 'ground'},
    {'id': 'scyvoi', 'name': 'Scyvoi Steppe & Baelu', 'culture': 'scyvoi', 'lineage': 'core_engine',
     'dir': 'kits/scyvoi', 'pack': 'scyvoi', 'trades_dir': 'kits/scyvoi', 'archway_only_doors': True, 'defaultDoorH': 2.1, 'access': 'ground'},
    {'id': 'ash-nomads', 'name': 'Ash-Waste Nomads', 'culture': 'ash-nomad', 'lineage': 'core_engine',
     'dir': 'kits/ash-nomads', 'pack': 'ash-nomads', 'trades_dir': 'kits/ash-nomads', 'archway_only_doors': True, 'defaultDoorH': 2.1, 'access': 'ground'},
    {'id': 'desert-nomads', 'name': 'Deep-Desert Nomads', 'culture': 'desert-nomad', 'lineage': 'core_engine',
     'dir': 'kits/desert-nomads', 'pack': 'desert-nomads', 'trades_dir': 'kits/desert-nomads', 'archway_only_doors': True, 'defaultDoorH': 2.1, 'access': 'ground'},
    {'id': 'lizardmen', 'mod_record': 'kits/lizardmen/mod-record.json', 'mod_variants': 24, 'name': 'Guari / Lizardmen Fen & Mound', 'culture': 'lizardmen', 'lineage': 'core_engine',
     'dir': 'kits/lizardmen', 'pack': 'lizardmen', 'trades_dir': 'kits/lizardmen',
     'extra_src': ('settlements/gila/src/66-gl-works.js',), 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'yeti', 'name': 'Yeti / Highland Thermal & Stone', 'culture': 'yeti', 'lineage': 'core_engine',
     'dir': 'kits/yeti', 'pack': 'yeti', 'trades_dir': 'kits/yeti', 'needs_covered': True, 'defaultDoorH': 3.2, 'access': 'ground'},
    {'id': 'tents', 'name': 'Universal Expedition, Mercenary & Outlaw Tents', 'culture': 'camp', 'lineage': 'core_engine',
     'dir': 'kits/tents', 'pack': 'tents', 'needs_camp': True, 'archway_only_doors': True, 'defaultDoorH': 2.0, 'access': 'ground'},
    {'id': 'coyote', 'name': 'Coyote Canyon & Contour Stone', 'culture': 'coyote', 'lineage': 'core_engine',
     'dir': 'kits/coyote', 'pack': 'coyote', 'needs_ruins': True, 'needs_camp': True, 'needs_hamlet': True, 'defaultDoorH': 2.2, 'access': 'ground'},
    {'id': 'tungang', 'mod_record': 'kits/tungang/mod-record.json', 'mod_variants': 24, 'name': 'Tungang (Fellgang & Glazier)', 'culture': 'tungang', 'lineage': 'core_engine',
     'dir': 'kits/tungang', 'pack': 'tungang', 'tungang': True, 'defaultDoorH': 2.2, 'access': 'ground'},
    {'id': 'zeijani', 'mod_record': 'kits/zeijani/mod-record.json', 'mod_variants': 24, 'name': 'Zeijani Rock-Cut & Gallery Estates', 'culture': 'zeijani', 'lineage': 'core_engine',
     'dir': 'kits/zeijani', 'pack': 'zeijani', 'fork': True, 'rock_cut': True, 'interiors': ['zeijani'], 'trades_dir': 'kits/zeijani', 'defaultDoorH': 2.5, 'access': 'ground'},
    {'id': 'dasri', 'mod_record': 'kits/dasri/mod-record.json', 'mod_variants': 24, 'name': 'Dasri Painted-Courtyard & Adobe', 'culture': 'dasri', 'lineage': 'core_engine',
     'dir': 'kits/dasri', 'pack': 'dasri', 'trades_dir': 'kits/dasri', 'kit_bundle': True, 'archway_only_doors': True, 'defaultDoorH': 2.3, 'access': 'ground'},
    {'id': 'hayrant', 'name': 'Hayrant Tufa-Masonry & Gavit', 'culture': 'hayrant', 'lineage': 'core_engine',
     'dir': 'kits/hayrant', 'pack': 'hayrant', 'trades_dir': 'kits/hayrant', 'kit_bundle': True, 'defaultDoorH': 2.5, 'access': 'ground'},
    {'id': 'kimr', 'mod_record': 'kits/kimr/mod-record.json', 'mod_variants': 24, 'name': 'Kimr Labyrinth Cliff-Pueblo', 'culture': 'kimr', 'lineage': 'core_engine',
     'dir': 'kits/kimr', 'pack': 'coyote', 'variant_counts': {'km-house': 3}, 'no_void_synth': True, 'archway_only_doors': True, 'needs_pueblo': True, 'skip_39': True, 'buildings_only': True, 'defaultDoorH': 2.2, 'access': 'ground'},
    {'id': 'warden-cliff', 'mod_record': 'kits/warden-cliff/mod-record.json', 'mod_variants': 24, 'name': 'Warden Tribe South-Rim Cliff-Town & Chaitya', 'culture': 'warden', 'lineage': 'core_engine',
     'dir': 'kits/warden-cliff', 'pack': 'warden-cliff', 'extra_src': ('kits/kimr/src/45-km-kiva.js',),
     'variant_counts': {'wd-octagon': 4}, 'no_void_synth': True, 'needs_pueblo': True, 'skip_39': True, 'buildings_only': True, 'defaultDoorH': 2.1, 'access': 'ground'},
    {'id': 'kulanewa', 'name': 'Kulanewa Coral-Lime & Outrigger', 'culture': 'kulanewa', 'lineage': 'core_engine',
     'dir': 'kits/kulanewa', 'pack': 'kulanewa', 'trades_dir': 'kits/kulanewa', 'kit_bundle': True, 'defaultDoorH': 2.3, 'access': 'pile'},
    {'id': 'molu-che', 'name': 'Molu-Che Timber Ruka & Palisade', 'culture': 'molu_che', 'lineage': 'core_engine',
     'dir': 'kits/molu-che', 'pack': 'molu-che', 'trades_dir': 'kits/molu-che', 'kit_bundle': True, 'defaultDoorH': 2.3, 'access': 'ground'},
    {'id': 'ria', 'name': 'Ria Terraced Slate & Sea-Fjord', 'culture': 'ria', 'lineage': 'core_engine',
     'dir': 'kits/ria', 'pack': 'ria', 'trades_dir': 'kits/ria', 'kit_bundle': True, 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'shumari', 'mod_record': 'kits/shumari/mod-record.json', 'mod_variants': 24, 'name': 'Shumari Reed-Arch & Mudhif', 'culture': 'shumari', 'lineage': 'core_engine',
     'dir': 'kits/shumari', 'pack': 'shumari', 'trades_dir': 'kits/shumari', 'kit_bundle': True, 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'tabisti', 'name': 'Tabisti Salt-Vault & Windcatcher', 'culture': 'eastabyss', 'lineage': 'core_engine',
     'dir': 'kits/tabisti', 'pack': 'tabisti', 'trades_dir': 'kits/tabisti', 'kit_bundle': True, 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'painted-men', 'name': 'Painted Men (Arnhem Rarrk & Xingu Maloca)', 'culture': 'painted-men', 'lineage': 'core_engine',
     'dir': 'kits/painted-men', 'pack': 'painted-men', 'trades_dir': 'kits/painted-men', 'kit_bundle': True, 'defaultDoorH': 2.5, 'access': 'ground'},
    {'id': 'shore-kin', 'name': 'Shore-Kin Arch Vernacular & Flood-Socle', 'culture': 'shore-kin', 'lineage': 'core_engine',
     'dir': 'kits/shore-kin', 'pack': 'shore-kin', 'trades_dir': 'kits/shore-kin', 'kit_bundle': True, 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'timpar-kuran', 'name': 'Timpar-Kuran Veiled Rainforest Plank-Hall & Crest', 'culture': 'timpar-kuran', 'lineage': 'core_engine',
     'dir': 'kits/timpar-kuran', 'pack': 'timpar-kuran', 'trades_dir': 'kits/timpar-kuran', 'kit_bundle': True, 'defaultDoorH': 2.5, 'access': 'ground'},
    {'id': 'hush-kin', 'name': 'Hush-Kin Silent Vales Milky-Quartz Spire & Handspeak', 'culture': 'hush-kin', 'lineage': 'core_engine',
     'dir': 'kits/hush-kin', 'pack': 'hush-kin', 'trades_dir': 'kits/hush-kin', 'kit_bundle': True, 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'talovolci', 'mod_record': 'kits/talovolci/mod-record.json', 'mod_variants': 24, 'name': 'Talovolci Gaulish-Izani & Spiral Dunon', 'culture': 'talovolci', 'lineage': 'core_engine',
     'dir': 'kits/talovolci', 'pack': 'talovolci', 'trades_dir': 'kits/talovolci', 'kit_bundle': True, 'defaultDoorH': 3.25, 'access': 'ground'},
    {'id': 'vrivolci', 'mod_record': 'kits/vrivolci/mod-record.json', 'mod_variants': 24, 'name': 'Free Giants / Vrivolci Gaulish-over-Dalab/Shumari', 'culture': 'vrivolci', 'lineage': 'core_engine',
     'dir': 'kits/vrivolci', 'pack': 'vrivolci', 'trades_dir': 'kits/vrivolci', 'kit_bundle': True, 'defaultDoorH': 4.45, 'access': 'ground'},
    {'id': 'dzagh-vardzi', 'name': 'Dzagh-Vardzi Gorge Watchtower & Cliff-Cut', 'culture': 'dzagh-vardzi', 'lineage': 'core_engine',
     'dir': 'kits/dzagh-vardzi', 'pack': 'dzagh-vardzi', 'trades_dir': 'kits/dzagh-vardzi',
     'resources': ('42r-res-ore.js', '44r-res-nodes.js'), 'needs_door_tags': True, 'skip_39': True, 'buildings_only': True, 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'yonni', 'name': 'Yonni Alpine Timber & Dzong', 'culture': 'yonni', 'lineage': 'core_engine',
     'dir': 'kits/yonni', 'pack': 'yonni', 'trades_dir': 'kits/yonni',
     'resources': ('42r-res-ore.js', '44r-res-nodes.js'), 'needs_door_tags': True, 'skip_39': True, 'buildings_only': True, 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'hueru-kuran', 'name': 'Hueru-Kuran Chinampa & Canal Stone', 'culture': 'hueru-kuran', 'lineage': 'core_engine',
     'dir': 'kits/hueru-kuran', 'pack': 'hueru-kuran', 'trades_dir': 'kits/hueru-kuran',
     'resources': ('42r-res-ore.js', '44r-res-nodes.js'), 'needs_water': True, 'skip_39': True, 'buildings_only': True, 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'spider-lake', 'name': 'Spider-Lake Pile-Wharf & Fen Timber', 'culture': 'spider-lake', 'lineage': 'core_engine',
     'dir': 'kits/spider-lake', 'pack': 'spider-lake', 'trades_dir': 'kits/spider-lake',
     'resources': ('42r-res-ore.js', '44r-res-nodes.js'), 'needs_water': True, 'skip_39': True, 'buildings_only': True, 'defaultDoorH': 2.3, 'access': 'pile'},
    {'id': 'transit', 'name': 'Post-Cataclysm Canal & Lock Infrastructure', 'culture': 'eternian', 'lineage': 'core_engine',
     'dir': 'kits/transit', 'pack': 'eternian', 'transit_canal': True, 'defaultDoorH': 2.5, 'access': 'ground'},
    {'id': 'chichani', 'mod_record': 'kits/chichani/mod-record.json', 'mod_variants': 24, 'name': 'Archaic Shim & Chichani Homelands', 'culture': 'voth', 'lineage': 'core_engine',
     'dir': 'kits/chichani', 'pack': 'chichani', 'trades_dir': 'kits/chichani', 'kit_bundle': True, 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'ringsea-pirates', 'name': 'Ring Sea Pirate Settlements (Nautical Salvage, Marr, Hykkousoi & Islander)', 'culture': 'post-apoc', 'lineage': 'core_engine',
     'dir': 'kits/ringsea-pirates', 'pack': 'ringsea-pirates', 'trades_dir': 'kits/ringsea-pirates', 'kit_bundle': True, 'defaultDoorH': 2.3, 'access': 'pile'},

    # Lineage 2: Ancients + Iziz Vernacular contract + Arcologies & Infrastructure
    {'id': 'iziz-vernacular', 'mod_record': 'kits/iziz-vernacular/mod-record.json', 'mod_variants': 24, 'name': 'Iziz Vernacular', 'culture': 'iziz', 'lineage': 'vernacular',
     'vern_mode': 'vernacular', 'pack': 'iziz', 'trades_dir': 'kits/iziz-vernacular', 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'pylon', 'mod_record': 'kits/pylon/mod-record.json', 'mod_variants': 24, 'name': 'Pylon Vassal Arcology-Vernacular', 'culture': 'pylon', 'lineage': 'vernacular',
     'vern_mode': 'pylon', 'pack': 'iziz', 'key_filter': r'^pyl_', 'defaultDoorH': 2.6, 'access': 'ground'},
    {'id': 'talia', 'mod_record': 'kits/talia/mod-record.json', 'mod_variants': 24, 'name': 'Talia University & Caravan Pass', 'culture': 'talia', 'lineage': 'vernacular',
     'vern_mode': 'talia', 'pack': 'iziz', 'key_filter': r'^tal_', 'defaultDoorH': 2.5, 'access': 'ground'},
    {'id': 'marr', 'mod_record': 'kits/marr/mod-record.json', 'mod_variants': 24, 'name': 'Porta Marr Vaulted Limestone & Arcade', 'culture': 'marr', 'lineage': 'vernacular',
     'vern_mode': 'marr', 'pack': 'marr', 'trades_dir': 'kits/marr', 'key_filter': r'^mar_', 'defaultDoorH': 2.5, 'access': 'ground'},
    {'id': 'dilihan', 'mod_record': 'kits/dilihan/mod-record.json', 'mod_variants': 24, 'name': 'Dilihan Monsoon Red-Brick Vassal', 'culture': 'dilihan', 'lineage': 'vernacular',
     'vern_mode': 'dilihan', 'pack': 'jimjam', 'trades_dir': 'kits/dilihan', 'key_filter': r'^dil_', 'defaultDoorH': 2.5, 'access': 'ground'},
    {'id': 'shell', 'mod_record': 'kits/shell/mod-record.json', 'mod_variants': 24, 'name': 'Shell Province Fortress & Clamshell Arcology', 'culture': 'iziz', 'lineage': 'vernacular',
     'vern_mode': 'shell', 'pack': 'iziz', 'key_filter': r'^shl_', 'defaultDoorH': 2.6, 'access': 'ground'},
    {'id': 'iziz-ancient', 'mod_record': 'kits/iziz-ancient/mod-record.json', 'mod_variants': 24, 'name': 'Ancient Iziz Modular Skyscrapers & Mid-Rises', 'culture': 'ancient', 'lineage': 'vernacular',
     'vern_mode': 'iziz-ancient', 'pack': 'iziz', 'key_filter': r'^anc_mod_', 'defaultDoorH': 2.8, 'access': 'ground'},
    {'id': 'highlands-republican', 'name': 'Iron Republic (Highland Civic & Timber-Stone)', 'culture': 'republican', 'lineage': 'vernacular',
     'vern_mode': 'highlands-republican', 'pack': 'highlands', 'trades_dir': 'kits/highlands', 'key_filter': r'^hl_rep_', 'defaultDoorH': 2.5, 'access': 'ground'},
    {'id': 'iziz-halls', 'name': 'Iziz Vernacular Guild and Mercenary Halls (the Watch and the Reliquary)', 'culture': 'iziz', 'lineage': 'vernacular',
     'vern_mode': 'vernacular', 'halls': True, 'pack': 'iziz', 'key_filter': r'^vern_hall_(lodge|town|great|company|watch|reliquary)$', 'defaultDoorH': 2.4, 'access': 'ground',
     'mod_menu': 'godot/data/halls/menu.json', 'menu_only': True},
    {'id': 'republic-halls', 'name': 'Iron Republic Guild and Mercenary Halls', 'culture': 'republican', 'lineage': 'vernacular',
     'vern_mode': 'highlands-republican', 'halls': True, 'pack': 'highlands', 'key_filter': r'^hl_rep_hall_(lodge|town|great|company|bourse)$', 'defaultDoorH': 2.5, 'access': 'ground',
     'mod_menu': 'godot/data/halls/menu.json', 'menu_only': True},
    {'id': 'highlands-rustic', 'name': 'Highland Cantons (Rustic Log & Fachwerk)', 'culture': 'rustic', 'lineage': 'vernacular',
     'vern_mode': 'highlands-rustic', 'pack': 'highlands', 'trades_dir': 'kits/highlands', 'key_filter': r'^hl_rus_', 'defaultDoorH': 2.2, 'access': 'ground'},
    {'id': 'hykkousoi', 'name': 'Hykkousoi Maritime Free-Standing (Ys / Nephtos)', 'culture': 'hykkousoi', 'lineage': 'vernacular',
     'hyk': True, 'pack': 'ys', 'trades_dir': 'settlements/ys', 'no_void_synth': True, 'archway_only_doors': True, 'defaultDoorH': 2.5, 'access': 'ground'},
    {'id': 'ancients', 'name': 'Ancients Megastructures & Civic Ruins', 'culture': 'ancient', 'lineage': 'vernacular',
     'ancients_mp': 'ancients', 'pack': 'ancients', 'defaultDoorH': 2.8, 'access': 'ground'},
    {'id': 'metropolis', 'name': 'Ancient Metropolis Towers & Skyscrapers', 'culture': 'ancient', 'lineage': 'vernacular',
     'ancients_mp': 'metropolis', 'pack': 'metropolis', 'defaultDoorH': 2.8, 'access': 'ground'},
    {'id': 'port', 'name': 'Ancient Coastal Port & Seawall Segments', 'culture': 'ancient', 'lineage': 'vernacular',
     'port_seg': True, 'pack': 'port', 'defaultDoorH': 2.6, 'access': 'ground'},
    {'id': 'cascade', 'name': 'Cascade Hydropower Arcology (Iron Republic & Ancient)', 'culture': 'republican', 'lineage': 'vernacular',
     'cascade_av': True, 'pack': 'cascade', 'defaultDoorH': 2.8, 'access': 'ground'},
    {'id': 'arcoforte', 'name': 'Arcoforte Sea-Cliff Arcology', 'culture': 'ancient', 'lineage': 'vernacular',
     'arcoforte_af': True, 'pack': 'ancients', 'defaultDoorH': 2.8, 'access': 'ground'},
    {'id': 'ancient-transit', 'name': 'Ancient Transit (Elevated Highway, Rail & Subway)', 'culture': 'ancient', 'lineage': 'vernacular',
     'ancient_transit': True, 'pack': 'ancient-transit', 'defaultDoorH': 2.6, 'access': 'ground'},

    # Lineage 3: Xanadu + Qiblai
    {'id': 'xanadu', 'mod_record': 'kits/xanadu/mod-record.json', 'name': 'Xanadu Sultanate (Erewhon / Southern)', 'culture': 'xanadu', 'lineage': 'xanadu',
     'pack': 'xanadu', 'hollow': True, 'trades_dir': 'kits/xanadu', 'key_filter': r'^xa_(?!scrap_)', 'defaultDoorH': 2.5, 'access': 'ground',
     'mod_menu': 'kits/xanadu/mod-menu.json'},
    {'id': 'xanadu-scrap', 'mod_record': 'kits/xanadu/scrap-mod-record.json', 'mod_variants': 24, 'mod_menu': 'kits/xanadu/scrap-mod-menu.json', 'name': 'Scrap Xanadu (Frontier Salvage)', 'culture': 'xanadu-scrap', 'lineage': 'xanadu',
     'pack': 'xanadu', 'scrap': True, 'hollow': True, 'key_filter': r'^xa_scrap_', 'defaultDoorH': 2.3, 'access': 'ground'},
    {'id': 'qiblai', 'name': 'Qiblai (Sacred & Script)', 'culture': 'qiblai', 'lineage': 'xanadu',
     'pack': 'qiblai', 'qiblai': True, 'hollow': True, 'key_filter': r'^qb_', 'defaultDoorH': 2.5, 'access': 'ground',
     # the modular houses' seed menu (core/modhouse/PROPOSALS.md P3): qb_mod_<wealth>#v for v < 24, their rooms from
     # tools/kit_rooms.py --mod-record kits/qiblai/mod-record.json (the same n); every modular kit names its menu the same way
     'mod_record': 'kits/qiblai/mod-record.json', 'mod_variants': 24, 'mod_menu': 'kits/qiblai/mod-menu.json'},
    # the modular temples and Qiblai's eight grand chapels (kits/xanadu/PLAN-MODULAR-TEMPLES.md, kits/qiblai/PLAN-GRAND-CHAPELS.md):
    # a variant of xa_temple_grand and of xa_temple_grand_hall is a spoke (--variants 8); proto_opts.lit: the host lights a hall
    # from XTEMPLE.lights, so its drawn stand-ins for light (the shaft's beam, the Light Wall's floor bands) are left out
    {'id': 'xanadu-temples', 'name': 'Xanadu Temples & the Grand Chapels of Qiblai', 'culture': 'xanadu', 'lineage': 'xanadu',
     'pack': 'xanadu', 'temples': True, 'proto_opts': {'lit': True}, 'key_filter': r'^xa_(temple_(chapel|town|grand|hall|grand_hall)|order_house|order_house_hall)$', 'defaultDoorH': 3.0, 'access': 'ground'},
    # the guild halls and mercenary halls (core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md H5): every entry a hall of the menu
    # core/hall/tools/godot_halls.py writes (godot/data/halls/menu.json: <key>~<tag>, a kind, trade or tradition, rank, cut and seed)
    {'id': 'xanadu-halls', 'name': 'Xanadu Guild and Mercenary Halls', 'culture': 'xanadu', 'lineage': 'xanadu',
     'pack': 'xanadu', 'halls': True, 'key_filter': r'^xa_hall_(lodge|town|great|company|bourse)$', 'defaultDoorH': 2.6, 'access': 'ground',
     'mod_menu': 'godot/data/halls/menu.json', 'menu_only': True},
    {'id': 'xanadu-atitlan', 'name': 'Xanadu Atitlan Block Houses (the lake towns)', 'culture': 'xanadu', 'lineage': 'xanadu',
     'pack': 'xanadu', 'hollow': True, 'atitlan': True, 'key_filter': r'^xa_atl_(poor|middle|rich|wall)$', 'defaultDoorH': 2.2, 'access': 'ground',
     'mod_menu': 'kits/xanadu/mod-menu.json'},
    {'id': 'xanadu-garden', 'name': 'Xanadu Tileable Gardens, Rills & Capital Monuments', 'culture': 'xanadu', 'lineage': 'xanadu',
     'pack': 'xanadu', 'hollow': True, 'garden': True,
     'key_filter': r'^xa_(garden_walk|garden_beds|planters|garden_gate|screen_wall|baradari|stepped_tank|lhakhang|stupa|wheel_house|poor_d|mid_d|rich_d|rill($|_(bend|cascade|cross|fall|fountain|jets|pool|ramp|step|tee|weir))|star_court|plunge_pool|lily_pond|cactus_court|pergola|brick_court|kiosk|vault_pavilion|bath_pool|gate_fall|parterre|garden_wall|pleasure_dome|pleasure_dome_bay|grand_bath|grand_temple|grand_temple_gold|monastery|monastery_white|monastery_violet|prison|ice_cave|guild_(gold|spicer|alch|mason|mine)|lacquer_works|mint_hall|assessors_hall|treasury|beast_stable|harbour_warehouse|mole_run|serai|dairy|farmhouse|gate|amphitheatre|arena|rich_a_badgir|rich_c_badgir|mid_a_badgir|house_turk_a_badgir|temple_palopo|rich_a_palopo|andean_rich_palopo|shops_palopo)$',
     'defaultDoorH': 2.4, 'access': 'ground'},

    # Lineage 4: Yuni-Fork + Post-Apoc + SW-Arcology
    {'id': 'yuni', 'mod_record': 'kits/yuni/mod-record.json', 'mod_variants': 24, 'name': 'Yuni Sahel-Organic & Emirate', 'culture': 'yuni', 'lineage': 'yuni',
     'yuni_mode': 'yuni', 'pack': 'yuni', 'trades_dir': 'settlements/yuni', 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'locus', 'name': 'Locus Geomancer Oil-Town', 'culture': 'geomancer', 'lineage': 'yuni',
     'yuni_mode': 'locus', 'pack': 'locus', 'trades_dir': 'settlements/locus', 'defaultDoorH': 2.5, 'access': 'ground'},
    {'id': 'eastern-abyssal', 'name': 'Eastern Abyssal Basin & Salt-Flat', 'culture': 'eastabyss', 'lineage': 'yuni',
     'yuni_mode': 'abyss', 'pack': 'locus', 'trades_dir': 'settlements/locus', 'defaultDoorH': 2.3, 'access': 'ground'},
    {'id': 'yuni-sites', 'name': 'Yuni Sites (the planned sites\' own pieces)', 'culture': 'yuni', 'lineage': 'yuni',
     'yuni_mode': 'yuni-sites', 'pack': 'yuni', 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'abyss-salvage', 'name': 'Abyssal Salvage & Swamp Pile-Docks', 'culture': 'eastabyss', 'lineage': 'yuni',
     'yuni_mode': 'abyss-salvage', 'pack': 'locus', 'no_void_synth': True, 'archway_only_doors': True, 'defaultDoorH': 2.3, 'access': 'pile'},
    {'id': 'post-apoc', 'name': 'Post-Apoc Salvage & Frontier Shanties', 'culture': 'post-apoc', 'lineage': 'yuni',
     'post_apoc': True, 'pack': 'post-apoc', 'defaultDoorH': 2.2, 'access': 'ground'},
    {'id': 'sw-arcology', 'name': 'SW Arcology Vassal Compounds (Drum & Torus)', 'culture': 'voth-vassal', 'lineage': 'yuni',
     'sw_arcology': True, 'pack': 'post-apoc', 'trades_dir': 'kits/sw-arcology', 'defaultDoorH': 2.4, 'access': 'ground'},

    # Lineage 5: Master Catalog
    {'id': 'voth', 'mod_record': 'settlements/voth/catalog/mod/voth-mod-record.json', 'mod_variants': 24, 'name': 'Voth Free City Catalog', 'culture': 'voth', 'lineage': 'catalog',
     'pack': 'voth', 'archway_only_doors': True, 'defaultDoorH': 2.5, 'access': 'ground'},
    {'id': 'voth-scrap', 'mod_record': 'settlements/voth/catalog/mod/voth-scrap-mod-record.json', 'mod_variants': 24, 'name': 'Scrap Voth Salvage Compounds', 'culture': 'voth', 'lineage': 'catalog',
     'pack': 'voth', 'archway_only_doors': True, 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'voth-colony', 'name': 'Voth Throne Colonies (Stone-and-Timber, Planters & Blockhouses)', 'culture': 'voth', 'lineage': 'catalog',
     'pack': 'voth', 'archway_only_doors': True, 'defaultDoorH': 2.4, 'access': 'ground'},
    {'id': 'beast-riders', 'name': 'Beast Riders (Mounts, Rock-Cut & Camps)', 'culture': 'beast-rider', 'lineage': 'catalog',
     'pack': 'beast-riders', 'trades_dir': 'kits/beast-riders', 'defaultDoorH': 3.4, 'access': 'mount'},
    {'id': 'korona', 'name': 'Korona Tepui, Hoar-Table, Toad-Men & Silkhead', 'culture': 'korona', 'lineage': 'catalog',
     'pack': 'korona', 'trades_dir': 'kits/korona', 'defaultDoorH': 2.5, 'access': 'ground'},
]
sys.modules.setdefault('kit_pack', sys.modules[__name__])
import skipped_kits_sealers as _sks  # noqa: E402
KITS.extend(_sks.NEW_KITS)
KIT_BY_ID = {k['id']: k for k in KITS}


_KMH_TAIL = "if(typeof module!=='undefined')module.exports=KMODHOUSE;"


def _with_modhouse_helpers(js, sources):
    """A bundle whose own bundler (kits/xanadu/kit_bundle.py, kits/tungang/tungang_bundle.py: pages read those too, so they are
    left as they are) loads 10-core-modhouse.js without MODHOUSE_HELPERS gets them right after it, in its scope."""
    if js.count(_KMH_TAIL) != 1 or 'function menuKit(' in js:
        return js, sources
    fs = [os.path.join(ROOT, 'core', 'modhouse', mf) for mf in MODHOUSE_HELPERS]
    add = ''.join('%s/* ---- %s ---- */%s%s%s;' % (NL, rel(f), NL, rd(f), NL) for f in fs)
    return js.replace(_KMH_TAIL, _KMH_TAIL + add), list(sources) + [rel(f) for f in fs]


def bundle(kit_id):
    """Return (sealed_js, repo_relative_source_files) for kit_id."""
    return _with_modhouse_helpers(*_bundle(kit_id))


def _bundle(kit_id):
    if kit_id not in KIT_BY_ID:
        raise KeyError('unknown kit_id %r (known: %s)' % (kit_id, ', '.join(sorted(KIT_BY_ID))))
    spec = KIT_BY_ID[kit_id]
    if spec.get('sealer') in _sks._SEALERS:
        return _sks._SEALERS[spec['sealer']](spec)
    lin = spec['lineage']
    if spec.get('tungang'):
        return _seal_tungang(spec)
    if spec.get('kit_bundle'):
        return _seal_kit_bundle(spec)
    if spec.get('transit_canal'):
        return _seal_transit(spec)
    if spec.get('ancients_mp'):
        return _seal_ancients_or_metropolis(spec)
    if spec.get('port_seg'):
        return _seal_port(spec)
    if spec.get('cascade_av'):
        return _seal_cascade(spec)
    if spec.get('arcoforte_af'):
        return _seal_arcoforte(spec)
    if spec.get('ancient_transit'):
        return _seal_ancient_transit(spec)
    if lin == 'core_engine':
        return _seal_core_engine(spec)
    if lin == 'vernacular':
        return _seal_vernacular(spec)
    if lin == 'xanadu':
        return _seal_xanadu(spec)
    if lin == 'yuni':
        return _seal_yuni_family(spec)
    if lin == 'catalog':
        return _seal_catalog(spec)
    raise ValueError('unhandled lineage: ' + lin)


# ==============================================================================
# HEADLESS NODE HARNESS: EXTRACT EXACT DIMS + VERIFY SEALED PROTO() & GLOBALS
# ==============================================================================
NODE_RUNNER = r'''
const fs = require('fs');
const vm = require('vm');

const threePath = process.argv[2];
const coreKitsPath = process.argv[3];
const bundleFiles = JSON.parse(fs.readFileSync(process.argv[4], 'utf8'));
const doProtoSmoke = process.argv[5] === '1';

function mk2D() {
  return {
    canvas: { width: 64, height: 64 }, fillStyle: '#000', strokeStyle: '#000', lineWidth: 1, globalAlpha: 1,
    globalCompositeOperation: 'source-over', font: '10px sans-serif', textAlign: 'left', textBaseline: 'alphabetic',
    fillRect() {}, clearRect() {}, strokeRect() {}, beginPath() {}, closePath() {}, moveTo() {}, lineTo() {},
    bezierCurveTo() {}, quadraticCurveTo() {}, arc() {}, arcTo() {}, ellipse() {}, rect() {}, fill() {}, stroke() {},
    clip() {}, save() {}, restore() {}, translate() {}, rotate() {}, scale() {}, setTransform() {}, transform() {},
    fillText() {}, strokeText() {}, measureText(s) { return { width: String(s || '').length * 6 }; },
    drawImage() {}, putImageData() {}, setLineDash() {},
    createLinearGradient() { return { addColorStop() {} }; },
    createRadialGradient() { return { addColorStop() {} }; },
    createPattern() { return {}; },
    createImageData(w, h) { const n = Math.max(4, (w | 0) * (h | 0) * 4); return { width: w | 0, height: h | 0, data: new Uint8ClampedArray(n) }; },
    getImageData(x, y, w, h) { const n = Math.max(4, (w | 0) * (h | 0) * 4); return { width: w | 0, height: h | 0, data: new Uint8ClampedArray(n) }; }
  };
}

class MockImage {
  constructor() { this.width = 16; this.height = 16; this.naturalWidth = 16; this.complete = true; this._src = ''; }
  set src(v) { this._src = v; if (typeof this.onload === 'function') this.onload(); }
  get src() { return this._src; }
  addEventListener() {}
  removeEventListener() {}
}

const sandbox = {
  console: { log() {}, warn() {}, error() {} },
  Math, Date, JSON, Object, Array, String, Number, Boolean, RegExp, Error, TypeError, RangeError,
  Map, Set, WeakMap, WeakSet, Promise, Symbol, Proxy, Reflect,
  ArrayBuffer, DataView, Int8Array, Uint8Array, Uint8ClampedArray, Int16Array, Uint16Array, Int32Array, Uint32Array, Float32Array, Float64Array,
  parseInt, parseFloat, isNaN, isFinite, encodeURIComponent, decodeURIComponent,
  setTimeout, clearTimeout, performance: { now: () => 0 },
  addEventListener() {}, removeEventListener() {},
  Image: MockImage, HTMLCanvasElement: function () {}, HTMLImageElement: MockImage,
  location: { search: '', hash: '', pathname: '/', href: 'http://localhost/' },
  navigator: { userAgent: 'node' },
  document: {
    createElement(tag) {
      if (String(tag).toLowerCase() === 'canvas') return { width: 64, height: 64, style: {}, getContext: mk2D, toDataURL: () => 'data:image/png;base64,' };
      return { style: {}, appendChild() {}, setAttribute() {}, addEventListener() {}, classList: { add() {}, remove() {} } };
    },
    createElementNS(_ns, tag) { return this.createElement(tag); },
    getElementById() { return { style: {}, textContent: '', innerHTML: '', appendChild() {}, addEventListener() {}, classList: { add() {}, remove() {} } }; },
    querySelector() { return null; },
    querySelectorAll() { return []; },
    addEventListener() {},
    body: { appendChild() {}, style: {} },
    head: { appendChild() {} },
    documentElement: { style: {} }
  }
};
sandbox.globalThis = sandbox;
sandbox.window = sandbox;
sandbox.self = sandbox;

vm.createContext(sandbox);
vm.runInContext(fs.readFileSync(threePath, 'utf8'), sandbox, { filename: 'three.min.js' });
vm.runInContext(fs.readFileSync(coreKitsPath, 'utf8'), sandbox, { filename: '10-core-kits.js' });

const baseGlobals = new Set(Object.keys(sandbox));
const report = {};

for (const item of bundleFiles) {
  const before = new Set(Object.keys(sandbox));
  const code = fs.readFileSync(item.file, 'utf8');
  try {
    vm.runInContext(code, sandbox, { filename: item.id + '.bundle.js' });
    const leaked = Object.keys(sandbox).filter(k => !before.has(k) && !baseGlobals.has(k) && k !== '_texPending');
    const api = sandbox.KRATOR_KITS.getLoaded(item.id);
    if (!api) throw new Error('did not register on KRATOR_KITS');
    const dims = api.dims() || {};
    const keys = Object.keys(dims);
    let protoOk = null, protoKey = keys[0] || null;
    if (doProtoSmoke && protoKey) {
      let g = null, chosen = protoKey, meshes = 0;
      for (const cand of keys.slice(0, 12)) {
        const candG = api.proto(cand, 0);
        let m = 0;
        if (candG && typeof candG.traverse === 'function') candG.traverse(o => { if (o.isMesh || o.isInstancedMesh) m++; });
        if (candG && (!g || m > 0)) { g = candG; chosen = cand; meshes = m; if (m > 0) break; }
      }
      protoOk = { key: chosen, built: !!g && meshes > 0, meshes };
    }
    report[item.id] = { ok: true, count: keys.length, dims, leaked, errors: (api.errors || []).slice(0, 5), proto: protoOk };
  } catch (e) {
    report[item.id] = { ok: false, error: String((e && e.stack) || e) };
  }
}

process.stdout.write(JSON.stringify(report));
'''


def evaluate_kits(kit_ids=None, smoke_proto=False):
    ids = list(kit_ids) if kit_ids else [k['id'] for k in KITS]
    if len(ids) > 14:
        merged = {}
        for i in range(0, len(ids), 12):
            merged.update(evaluate_kits(ids[i:i + 12], smoke_proto=smoke_proto))
        return merged
    node = find_node()
    three = find_three()
    core_kits = os.path.join(ROOT, 'core', 'kits', '10-core-kits.js')
    with tempfile.TemporaryDirectory() as td:
        items = []
        for kid in ids:
            js, _ = bundle(kid)
            bf = os.path.join(td, kid + '.bundle.js')
            with open(bf, 'w', encoding='utf-8', newline=NL) as fh:
                fh.write(js)
            chk = subprocess.run([node, '--check', bf], capture_output=True, text=True, encoding='utf-8')
            if chk.returncode != 0:
                raise RuntimeError('syntax error in %s.bundle.js:\n%s' % (kid, chk.stderr[-2000:]))
            items.append({'id': kid, 'file': bf})
        list_json = os.path.join(td, 'bundles.json')
        runner_js = os.path.join(td, 'runner.js')
        with open(list_json, 'w', encoding='utf-8', newline=NL) as fh:
            json.dump(items, fh)
        with open(runner_js, 'w', encoding='utf-8', newline=NL) as fh:
            fh.write(NODE_RUNNER)
        res = subprocess.run([node, '--max-old-space-size=4096', runner_js, three, core_kits, list_json, '1' if smoke_proto else '0'],
                             capture_output=True, text=True, encoding='utf-8')
        if res.returncode != 0:
            raise RuntimeError('node runner failed:\n%s' % (res.stderr[-3000:] or res.stdout[-3000:]))
        return json.loads(res.stdout)


def build_manifest_dict():
    ev = evaluate_kits(smoke_proto=False)
    kits_out = {}
    fails = []
    for spec in KITS:
        kid = spec['id']
        r = ev.get(kid, {})
        if not r.get('ok'):
            fails.append('%s: %s' % (kid, r.get('error', 'unknown failure')))
            continue
        if r.get('leaked'):
            fails.append('%s leaked globals: %s' % (kid, ', '.join(r['leaked'])))
            continue
        dims = r['dims']
        if not dims:
            fails.append('%s returned 0 building pieces' % kid)
            continue
        pieces = {}
        order = list(dims.keys())
        for k in order:
            d = dims[k]
            rec = {
                'name': d.get('name') or k,
                'w': round(float(d.get('w', 6)), 2),
                'd': round(float(d.get('d', 6)), 2),
                'h': round(float(d.get('h', 6)), 2),
                'variants': int(d.get('variants') or 1),
                'family': d.get('family') or 'misc',
                'wealth': d.get('wealth', 0.5),
                'types': list(d.get('types') or []),
            }
            if d.get('fw') is not None:
                rec['fw'] = round(float(d['fw']), 2)
            if d.get('fd') is not None:
                rec['fd'] = round(float(d['fd']), 2)
            if d.get('cls') and d.get('cls') != 'building':
                rec['cls'] = str(d['cls'])
            if d.get('frag') and 'kits/fauna' in str(d['frag']):
                rec['frag'] = str(d['frag'])
            if d.get('aerial'):
                rec['aerial'] = True
            if d.get('rockCut'):
                rec['rockCut'] = True
            pieces[k] = rec
        raw_trades = load_trades_map(spec)
        trades = {}
        for tr, ks in sorted(raw_trades.items()):
            valid = [k for k in ks if k in pieces]
            if valid:
                trades[tr] = valid
        kits_out[kid] = {
            'id': kid,
            'name': spec['name'],
            'culture': spec['culture'],
            'lineage': spec['lineage'],
            'pack': spec.get('pack'),
            'defaultDoorH': spec.get('defaultDoorH', 2.2),
            'access': spec.get('access', 'ground'),
            'pieceCount': len(pieces),
            'tradeCount': len(trades),
            'order': order,
            'pieces': pieces,
            'trades': trades,
        }
    if fails:
        raise RuntimeError('manifest extraction failed:\n  ' + '\n  '.join(fails))
    total_pieces = sum(k['pieceCount'] for k in kits_out.values())
    return {
        'format': 'krator-kits-manifest',
        'version': 1,
        'kitCount': len(kits_out),
        'totalPieces': total_pieces,
        'kits': kits_out,
    }


def write_manifest(path=MANIFEST_OUT):
    m = build_manifest_dict()
    text = json.dumps(m, indent=2, ensure_ascii=False) + NL
    with open(path, 'w', encoding='utf-8', newline=NL) as fh:
        fh.write(text)
    return m, len(text.encode('utf-8'))


def pack_dir_for(pack_key):
    """Locate the build directory holding tex/pack.json for a KMAT pack key (preferring dist/tex when richer)."""
    if not pack_key:
        return None
    cands = [
        os.path.join(ROOT, 'kits', pack_key),
        os.path.join(ROOT, 'settlements', pack_key),
    ]
    if pack_key == 'iziz':
        cands.append(os.path.join(ROOT, 'kits', 'iziz-vernacular'))
    best_dir = None
    best_n = -1
    for c in cands:
        for sub in (c, os.path.join(c, 'dist')):
            pj = os.path.join(sub, 'tex', 'pack.json')
            if os.path.isfile(pj):
                try:
                    n = len(json.load(open(pj, encoding='utf-8')).get('families', {}))
                except Exception:
                    n = 0
                if n > best_n:
                    best_n = n
                    best_dir = sub
    return best_dir


def emit_sidecars(out_dir, kit_ids=None, include_textures=True):
    """Phase 3: emit <out>/<kitId>.bundle.js + <out>/packs/<packKey>[-N].tex.js (each <= 15 MB) + kits-sidecars.json."""
    ids = list(kit_ids) if kit_ids else [k['id'] for k in KITS]
    os.makedirs(out_dir, exist_ok=True)
    packs_dir = os.path.join(out_dir, 'packs')
    if include_textures:
        os.makedirs(packs_dir, exist_ok=True)
    node = find_node()

    tex_tools = os.path.join(HERE, 'textures')
    if tex_tools not in sys.path:
        sys.path.insert(0, tex_tools)
    import matlib_pack

    written_packs = {}
    kits_meta = {}
    max_bytes = 0

    for kid in ids:
        spec = KIT_BY_ID[kid]
        js, srcs = bundle(kid)
        b_rel = kid + '.bundle.js'
        b_path = os.path.join(out_dir, b_rel)
        with open(b_path, 'w', encoding='utf-8', newline=NL) as fh:
            fh.write(js)
        chk = subprocess.run([node, '--check', b_path], capture_output=True, text=True, encoding='utf-8')
        if chk.returncode != 0:
            raise RuntimeError('syntax error in %s:\n%s' % (b_path, chk.stderr[-1500:]))
        b_bytes = os.path.getsize(b_path)
        if b_bytes > matlib_pack.PART_LIMIT:
            raise RuntimeError('%s exceeds 15 MB sidecar budget (%d bytes)' % (b_rel, b_bytes))
        max_bytes = max(max_bytes, b_bytes)

        pkey = spec.get('pack')
        if include_textures and pkey and pkey not in written_packs:
            pdir = pack_dir_for(pkey)
            body = matlib_pack._families(pdir, ()) if pdir else None
            pfiles, pbytes = [], 0
            if body is not None:
                chunks = matlib_pack._split(body)
                for idx, chunk in enumerate(chunks):
                    fn = ('%s.tex.js' % pkey) if idx == 0 else ('%s-%d.tex.js' % (pkey, idx + 1))
                    rel_fn = 'packs/' + fn
                    fp = os.path.join(packs_dir, fn)
                    with open(fp, 'w', encoding='utf-8', newline=NL) as fh:
                        fh.write('/* GENERATED by tools/kit_pack.py --sidecars: %s library pack. Do not edit. */\n' % pkey)
                        fh.write('var KMAT_SIDE = window.KMAT_SIDE = window.KMAT_SIDE || {};\n')
                        if len(chunks) == 1:
                            fh.write('KMAT_SIDE[%s] = %s;\n' % (json.dumps(pkey), chunk))
                        else:
                            fh.write('KMAT_SIDE[%s] = Object.assign(KMAT_SIDE[%s] || {}, %s);\n' % (
                                json.dumps(pkey), json.dumps(pkey), chunk))
                    sz = os.path.getsize(fp)
                    if sz > matlib_pack.PART_LIMIT:
                        raise RuntimeError('%s exceeds 15 MB sidecar budget (%d bytes)' % (rel_fn, sz))
                    max_bytes = max(max_bytes, sz)
                    pbytes += sz
                    pfiles.append(rel_fn)
            written_packs[pkey] = {
                'pack': pkey,
                'sourceDir': rel(pdir) if pdir else None,
                'files': pfiles,
                'totalBytes': pbytes,
            }

        kits_meta[kid] = {
            'id': kid,
            'bundle': b_rel,
            'bundleBytes': b_bytes,
            'sourceFragments': len(srcs),
            'pack': pkey,
            'packFiles': written_packs[pkey]['files'] if (include_textures and pkey in written_packs) else [],
        }

    index = {
        'format': 'krator-kits-sidecars',
        'version': 1,
        'partLimitBytes': matlib_pack.PART_LIMIT,
        'maxFileBytes': max_bytes,
        'kits': kits_meta,
        'packs': written_packs,
    }
    idx_path = os.path.join(out_dir, 'kits-sidecars.json')
    with open(idx_path, 'w', encoding='utf-8', newline=NL) as fh:
        fh.write(json.dumps(index, indent=2) + NL)
    return index


# ==============================================================================
# PHASE 4: HEADLESS PER-KIT PROTOTYPE .GLB EXPORTER FOR GODOT 4.7.2
# ==============================================================================
GLB_EXPORT_RUNNER = r'''
const fs = require('fs');
const path = require('path');
const vm = require('vm');

const cfg = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));

function mk2D() {
  return {
    canvas: { width: 64, height: 64 }, fillStyle: '#000', strokeStyle: '#000', lineWidth: 1, globalAlpha: 1,
    globalCompositeOperation: 'source-over', font: '10px sans-serif', textAlign: 'left', textBaseline: 'alphabetic',
    fillRect() {}, clearRect() {}, strokeRect() {}, beginPath() {}, closePath() {}, moveTo() {}, lineTo() {},
    bezierCurveTo() {}, quadraticCurveTo() {}, arc() {}, arcTo() {}, ellipse() {}, rect() {}, fill() {}, stroke() {},
    clip() {}, save() {}, restore() {}, translate() {}, rotate() {}, scale() {}, setTransform() {}, transform() {},
    fillText() {}, strokeText() {}, measureText(s) { return { width: String(s || '').length * 6 }; },
    drawImage() {}, putImageData() {}, setLineDash() {},
    createLinearGradient() { return { addColorStop() {} }; },
    createRadialGradient() { return { addColorStop() {} }; },
    createPattern() { return {}; },
    createImageData(w, h) { const n = Math.max(4, (w | 0) * (h | 0) * 4); return { width: w | 0, height: h | 0, data: new Uint8ClampedArray(n) }; },
    getImageData(x, y, w, h) { const n = Math.max(4, (w | 0) * (h | 0) * 4); return { width: w | 0, height: h | 0, data: new Uint8ClampedArray(n) }; }
  };
}

class MockImage {
  constructor() { this.width = 16; this.height = 16; this.naturalWidth = 16; this.complete = true; this._src = ''; }
  set src(v) { this._src = v; if (typeof this.onload === 'function') this.onload(); }
  get src() { return this._src; }
  addEventListener() {}
  removeEventListener() {}
}

class MockBlob {
  constructor(parts, opts) {
    this.type = (opts && opts.type) || '';
    const chunks = [];
    let total = 0;
    for (const p of (parts || [])) {
      let u8;
      if (p instanceof ArrayBuffer) u8 = new Uint8Array(p);
      else if (ArrayBuffer.isView(p)) u8 = new Uint8Array(p.buffer, p.byteOffset, p.byteLength);
      else if (p instanceof MockBlob) u8 = p._bytes;
      else u8 = Buffer.from(String(p), 'utf8');
      chunks.push(u8);
      total += u8.byteLength;
    }
    const out = new Uint8Array(total);
    let off = 0;
    for (const c of chunks) { out.set(c, off); off += c.byteLength; }
    this._bytes = out;
    this.size = total;
  }
}

class MockFileReader {
  readAsArrayBuffer(blob) {
    this.result = blob._bytes.buffer.slice(blob._bytes.byteOffset, blob._bytes.byteOffset + blob._bytes.byteLength);
    Promise.resolve().then(() => {
      if (typeof this.onloadend === 'function') this.onloadend();
    });
  }
  readAsDataURL(blob) {
    const b64 = Buffer.from(blob._bytes).toString('base64');
    this.result = 'data:' + (blob.type || 'application/octet-stream') + ';base64,' + b64;
    Promise.resolve().then(() => {
      if (typeof this.onloadend === 'function') this.onloadend();
    });
  }
}

const sandbox = {
  console: { log() {}, warn() {}, error() {} },
  Math, Date, JSON, Object, Array, String, Number, Boolean, RegExp, Error, TypeError, RangeError,
  Map, Set, WeakMap, WeakSet, Promise, Symbol, Proxy, Reflect, Buffer,
  ArrayBuffer, DataView, Int8Array, Uint8Array, Uint8ClampedArray, Int16Array, Uint16Array, Int32Array, Uint32Array, Float32Array, Float64Array,
  TextEncoder, TextDecoder,
  Blob: MockBlob, FileReader: MockFileReader,
  parseInt, parseFloat, isNaN, isFinite, encodeURIComponent, decodeURIComponent,
  setTimeout, clearTimeout, performance: { now: () => 0 },
  addEventListener() {}, removeEventListener() {},
  Image: MockImage, HTMLCanvasElement: function () {}, HTMLImageElement: MockImage,
  location: { search: '', hash: '', pathname: '/', href: 'http://localhost/' },
  navigator: { userAgent: 'node' },
  document: {
    createElement(tag) {
      if (String(tag).toLowerCase() === 'canvas') return { width: 64, height: 64, style: {}, getContext: mk2D, toDataURL: () => 'data:image/png;base64,' };
      return { style: {}, appendChild() {}, setAttribute() {}, addEventListener() {}, classList: { add() {}, remove() {} } };
    },
    createElementNS(_ns, tag) { return this.createElement(tag); },
    getElementById() { return { style: {}, textContent: '', innerHTML: '', appendChild() {}, addEventListener() {}, classList: { add() {}, remove() {} } }; },
    querySelector() { return null; },
    querySelectorAll() { return []; },
    addEventListener() {},
    body: { appendChild() {}, style: {} },
    head: { appendChild() {} },
    documentElement: { style: {} }
  }
};
sandbox.globalThis = sandbox;
sandbox.window = sandbox;
sandbox.self = sandbox;

vm.createContext(sandbox);
for (const f of cfg.preload) {
  vm.runInContext(fs.readFileSync(f, 'utf8'), sandbox, { filename: path.basename(f) });
}
const manifest = JSON.parse(fs.readFileSync(cfg.manifestPath, 'utf8'));
sandbox.KRATOR_KITS.loadManifest(manifest);

function cleanMaterial(THREE, mat, packKey, matCache, packFamilies, forceDoubleSide) {
  const src = Array.isArray(mat) ? mat[0] : mat;
  const uid = (src ? src.uuid : 'default') + '|' + (packKey || '') + (forceDoubleSide ? '|ds' : '');
  if (matCache.has(uid)) return matCache.get(uid);
  const c = (src && src.color) ? src.color.clone() : new THREE.Color(0xffffff);
  const ud = (src && src.userData) || {};
  let fam = ud.fam || ud.family || (src && src.name) || null;
  const famStr = String(fam || '');
  let lib = null;
  const cleanFam = fam ? String(fam).replace(/^(?:mp\.|av\.|tr\.|transit:)/, '') : '';
  if (ud.lib && typeof ud.lib === 'string') lib = ud.lib;
  else if (ud.lib && ud.lib.lib) lib = ud.lib.lib;
  else if (fam && packFamilies && packFamilies[fam] && packFamilies[fam].lib) lib = packFamilies[fam].lib;
  else if (cleanFam && packFamilies && packFamilies[cleanFam] && packFamilies[cleanFam].lib) lib = packFamilies[cleanFam].lib;
  else if (ud.fallbackFam && packFamilies && packFamilies[ud.fallbackFam] && packFamilies[ud.fallbackFam].lib) {
    fam = ud.fallbackFam;
    lib = packFamilies[ud.fallbackFam].lib;
  } else if (packKey === 'tents' && ({ brass: 'f_bronze', bone: 'f_bone', plain: 'wood', flag: 'canvas' })[cleanFam] && packFamilies) {
    const tfk = ({ brass: 'f_bronze', bone: 'f_bone', plain: 'wood', flag: 'canvas' })[cleanFam];
    if (packFamilies[tfk] && packFamilies[tfk].lib) {
      fam = tfk;
      lib = packFamilies[tfk].lib;
    }
  } else if (packKey === 'tents' && /^emb_/.test(cleanFam) && packFamilies && packFamilies.canvas) {
    fam = 'canvas';
    lib = packFamilies.canvas.lib;
  } else if (packKey === 'tents' && /^f_/.test(cleanFam) && packFamilies && packFamilies.f_wood) {
    fam = 'f_wood';
    lib = packFamilies.f_wood.lib;
  }
  const libStr = String(lib || '');

  const isCeramicOrTile = /^(ceramic\.|roof\.tile|tile\.)/i.test(libStr) || /^(xBTile|bathLens|bathlens|panel)$/i.test(cleanFam);
  const hasEmissive = !!(src && src.emissive && (src.emissive.r + src.emissive.g + src.emissive.b) > 0.02);
  const srcTrans = !!(src && src.transparent && src.opacity != null && src.opacity < 0.96);
  const isWaterOrHide = /^(water|maWater|flumeWater|xDarkWater|gut|ice|lrShim|bottle)$/i.test(cleanFam);
  const isGlass = !isCeramicOrTile && !isWaterOrHide && (
    (srcTrans && src.opacity < 0.86) ||
    /^(glass|izGlass|warmPane|darkGlass|xGlass|xMilk|hkLens|afGlaze|doorGlass|glassBlack|glassClear|glassRep|glassAnc|glassRuin|seaglass|winIntact|winDead|chWin|winlit|paneClear|paneLit|paneSmoked|paneFrosted|taPane|taCobalt)$/i.test(cleanFam) ||
    /^paneSt|^kglass:(?!room)/i.test(famStr)
  );
  const isWarmLit = /warmPane|paneLit|winlit|kglass:lit/i.test(famStr);
  let isTransparent = srcTrans;
  let opacity = srcTrans ? src.opacity : 1.0;
  let roughness = (src && src.roughness != null) ? src.roughness : 0.85;
  let metalness = (src && src.metalness != null) ? src.metalness : 0.0;
  let side = forceDoubleSide ? THREE.DoubleSide : ((src && src.side != null) ? src.side : THREE.FrontSide);

  if (isGlass) {
    isTransparent = true;
    opacity = (srcTrans && src.opacity >= 0.16 && src.opacity <= 0.65) ? src.opacity : (isWarmLit ? 0.38 : 0.30);
    roughness = Math.min(roughness, isWarmLit ? 0.22 : 0.08);
    metalness = Math.max(metalness, isWarmLit ? 0.05 : 0.18);
    side = THREE.DoubleSide;
    const lum = 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;
    if (lum < 0.11) {
      c.setRGB(0.44, 0.58, 0.66);
    }
  }

  const isNonStructural = isGlass || hasEmissive || /curtain|banner|flag|cloth|awning_cloth|sail|leaf|foliage|fern|vine|rope|cable|wire|sign|smoke|flame|fire|glow|halo|water/i.test(famStr);
  const m = new THREE.MeshStandardMaterial({
    color: c,
    roughness,
    metalness,
    side,
    transparent: isTransparent,
    opacity,
    vertexColors: true
  });
  if (hasEmissive || isWarmLit) {
    m.emissive = hasEmissive ? src.emissive.clone() : new THREE.Color(0xffb464);
    m.emissiveIntensity = hasEmissive ? ((src.emissiveIntensity != null) ? src.emissiveIntensity : 1.0) : 0.35;
  }
  m.name = (packKey ? packKey + '.' : '') + (fam || 'mat');
  const extras = { krator_pack: packKey || null, glass: isGlass, emissive: hasEmissive || isWarmLit, nonStructural: isNonStructural };
  if (ud.uvK != null) extras.uvMetres = true;
  if (fam) extras.fam = String(fam);
  if (lib) extras.lib = String(lib);
  m.userData = extras;
  const sig = 'sig|' + m.name + '|' + c.r.toFixed(6) + ',' + c.g.toFixed(6) + ',' + c.b.toFixed(6) + '|' +
    roughness.toFixed(4) + '|' + metalness.toFixed(4) + '|' + side + '|' + (isTransparent ? opacity.toFixed(4) : '1') + '|' +
    ((hasEmissive || isWarmLit) ? (m.emissive.getHexString() + ':' + m.emissiveIntensity.toFixed(4)) : '') + '|' + JSON.stringify(extras);
  if (matCache.has(sig)) {
    const shared = matCache.get(sig);
    matCache.set(uid, shared);
    return shared;
  }
  matCache.set(sig, m);
  matCache.set(uid, m);
  return m;
}

function _clipPolyHalfPlane(poly, fnDist) {
  const inside = [], outside = [];
  const n = poly.length;
  if (n < 3) return { inside, outside };
  const ds = new Float64Array(n);
  let allIn = true, allOut = true;
  for (let i = 0; i < n; i++) {
    const d = fnDist(poly[i]);
    ds[i] = d;
    if (d < -1e-6) allIn = false;
    if (d > 1e-6) allOut = false;
  }
  if (allIn) return { inside: poly, outside: [] };
  if (allOut) return { inside: [], outside: poly };

  const lerpV = (a, b, t) => ({
    x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t, z: a.z + (b.z - a.z) * t,
    nx: a.nx + (b.nx - a.nx) * t, ny: a.ny + (b.ny - a.ny) * t, nz: a.nz + (b.nz - a.nz) * t,
    u0: a.u0 + (b.u0 - a.u0) * t, v0: a.v0 + (b.v0 - a.v0) * t,
    cr: a.cr + (b.cr - a.cr) * t, cg: a.cg + (b.cg - a.cg) * t, cb: a.cb + (b.cb - a.cb) * t,
    u: a.u + (b.u - a.u) * t, v: a.v + (b.v - a.v) * t
  });

  for (let i = 0; i < n; i++) {
    const j = (i + 1) % n;
    const A = poly[i], B = poly[j];
    const da = ds[i], db = ds[j];
    if (da >= 0) inside.push(A);
    if (da <= 0) outside.push(A);
    if ((da > 0 && db < 0) || (da < 0 && db > 0)) {
      const t = da / (da - db);
      const M = lerpV(A, B, t);
      inside.push(M);
      outside.push(M);
    }
  }
  return { inside: inside.length >= 3 ? inside : [], outside: outside.length >= 3 ? outside : [] };
}

function _subtractRectFromPoly(poly, u0, u1, v0, v1) {
  for (let i = 0; i < poly.length; i++) {
    // u and v already set on vertices for current rect
  }
  const kept = [];
  let rem = poly;
  // 1) outside left: u <= u0 -> u - u0 <= 0
  let s = _clipPolyHalfPlane(rem, p => p.u - u0);
  if (s.outside.length >= 3) kept.push(s.outside);
  rem = s.inside;
  if (rem.length < 3) return kept;
  // 2) outside right: u >= u1 -> u1 - u <= 0
  s = _clipPolyHalfPlane(rem, p => u1 - p.u);
  if (s.outside.length >= 3) kept.push(s.outside);
  rem = s.inside;
  if (rem.length < 3) return kept;
  // 3) outside bottom: v <= v0 -> v - v0 <= 0
  s = _clipPolyHalfPlane(rem, p => p.v - v0);
  if (s.outside.length >= 3) kept.push(s.outside);
  rem = s.inside;
  if (rem.length < 3) return kept;
  // 4) outside top: v >= v1 -> v1 - v <= 0
  s = _clipPolyHalfPlane(rem, p => v1 - p.v);
  if (s.outside.length >= 3) kept.push(s.outside);
  return kept;
}

function _convexHull2D(pts) {
  if (!pts || pts.length < 3) return [];
  const arr = [];
  for (let i = 0; i < pts.length; i++) {
    const u = +pts[i][0], v = +pts[i][1];
    if (Number.isFinite(u) && Number.isFinite(v)) arr.push([u, v]);
  }
  if (arr.length < 3) return [];
  arr.sort((a, b) => (a[0] !== b[0] ? a[0] - b[0] : a[1] - b[1]));
  const uniq = [arr[0]];
  for (let i = 1; i < arr.length; i++) {
    const p = uniq[uniq.length - 1];
    if (Math.hypot(arr[i][0] - p[0], arr[i][1] - p[1]) > 1e-4) uniq.push(arr[i]);
  }
  if (uniq.length < 3) return [];
  const cross = (o, a, b) => (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]);
  const lower = [];
  for (const p of uniq) {
    while (lower.length >= 2 && cross(lower[lower.length - 2], lower[lower.length - 1], p) <= 1e-6) lower.pop();
    lower.push(p);
  }
  const upper = [];
  for (let i = uniq.length - 1; i >= 0; i--) {
    const p = uniq[i];
    while (upper.length >= 2 && cross(upper[upper.length - 2], upper[upper.length - 1], p) <= 1e-6) upper.pop();
    upper.push(p);
  }
  const hull = lower.slice(0, -1).concat(upper.slice(0, -1));
  if (hull.length < 3) return [];
  let area2 = 0;
  for (let i = 0; i < hull.length; i++) {
    const j = (i + 1) % hull.length;
    area2 += hull[i][0] * hull[j][1] - hull[j][0] * hull[i][1];
  }
  return area2 > 1e-5 ? hull : [];
}

function _subtractConvexFromPoly(poly, hull, ins) {
  if (!hull || hull.length < 3) return [poly];
  const kept = [];
  let rem = poly;
  const m = hull.length;
  for (let i = 0; i < m; i++) {
    const A = hull[i], B = hull[(i + 1) % m];
    const dx = B[0] - A[0], dy = B[1] - A[1];
    const el = Math.hypot(dx, dy);
    if (!(el > 1e-6)) continue;
    const s = _clipPolyHalfPlane(rem, p => (((p.v - A[1]) * dx - (p.u - A[0]) * dy) / el) - ins);
    if (s.outside.length >= 3) kept.push(s.outside);
    rem = s.inside;
    if (rem.length < 3) return kept;
  }
  return kept;
}

function _dedupePartCoplanar(pt) {
  const pos = pt.geo.attributes.position;
  const idx = pt.geo.index ? pt.geo.index.array : null;
  if (!pos || !idx || idx.length < 6) return;
  const pa = pos.array;
  const seen = new Set();
  const outIdx = [];
  const nTri = Math.floor(idx.length / 3);
  const qv = v => Math.round(v * 250);
  for (let ti = 0; ti < nTri; ti++) {
    const a = idx[ti * 3], b = idx[ti * 3 + 1], c = idx[ti * 3 + 2];
    const ax = pa[a * 3], ay = pa[a * 3 + 1], az = pa[a * 3 + 2];
    const bx = pa[b * 3], by = pa[b * 3 + 1], bz = pa[b * 3 + 2];
    const cx = pa[c * 3], cy = pa[c * 3 + 1], cz = pa[c * 3 + 2];
    const e1x = bx - ax, e1y = by - ay, e1z = bz - az;
    const e2x = cx - ax, e2y = cy - ay, e2z = cz - az;
    const area2 = Math.hypot(e1y * e2z - e1z * e2y, e1z * e2x - e1x * e2z, e1x * e2y - e1y * e2x);
    if (!(area2 > 1e-7)) continue;
    const ka = qv(ax) + ',' + qv(ay) + ',' + qv(az);
    const kb = qv(bx) + ',' + qv(by) + ',' + qv(bz);
    const kc = qv(cx) + ',' + qv(cy) + ',' + qv(cz);
    const key = [ka, kb, kc].sort().join('|');
    if (seen.has(key)) continue;
    seen.add(key);
    outIdx.push(a, b, c);
  }
  if (outIdx.length < idx.length && outIdx.length >= 3) {
    const NewArr = pos.count > 65535 ? Uint32Array : Uint16Array;
    pt.geo.setIndex(new sandbox.THREE.BufferAttribute(new NewArr(outIdx), 1));
    pt.tris = outIdx.length / 3;
  }
}

function upgradeProtoOpeningsAndGlass(THREE, key, g, flat, packKey, pInfo, kitMeta, matCache, packFamilies) {
  const ud = (g && g.userData) || {};
  const fam = String((pInfo && pInfo.family) || '');
  const NON_BLDG_RX = /^(node-|res[_-]|tr_miter_lock|tr_twin_lock|tr_cart_bridge|tr_stone_aqueduct|tr_canal_quay|tr_wharf_crane|tr_intake_weir|at_highway_|at_grade_crossing)|(?:^|[_#-])(fence|wall_seg|wall_run|wall_gate|wall_watergate|palisade|barricade|road|bridge|weir|quay|pier|jetty|crane|statue|obelisk|totem|cairn|well|cistern|field|paddy|garden|orchard|corral|pen|kraal|rack|drying|pyre|altar_open|rubble|granary|plaza|market_stall)(?:$|[_#-])/i;
  const isNonBuilding = NON_BLDG_RX.test(key) || NON_BLDG_RX.test(fam) || !!ud.noAutoDoor;

  for (const pt of flat.parts) {
    _dedupePartCoplanar(pt);
  }

  // Classify each part with cleanMaterial preview
  const partInfos = flat.parts.map(pt => {
    const cm = cleanMaterial(THREE, pt.mat, packKey, matCache, packFamilies, false);
    const mud = cm.userData || {};
    const rawFam = String(mud.fam || '');
    const cleanFam = rawFam.replace(/^(?:mp\.|av\.|tr\.|transit:)/, '');
    return { pt, cm, mud, rawFam, cleanFam };
  });

  // Structural bounds & centroid
  let minX = Infinity, minY = Infinity, minZ = Infinity;
  let maxX = -Infinity, maxY = -Infinity, maxZ = -Infinity;
  let wallArea = 0, roofArea = 0, floorNearZeroArea = 0;
  let wxMin = Infinity, wxMax = -Infinity, wzMin = Infinity, wzMax = -Infinity;
  const upFloorBins = new Set([0]);
  for (const pi of partInfos) {
    if (pi.mud.nonStructural || pi.mud.glass) continue;
    const pos = pi.pt.geo.attributes.position;
    const idx = pi.pt.geo.index ? pi.pt.geo.index.array : null;
    if (!pos) continue;
    const pa = pos.array;
    for (let i = 0; i < pa.length; i += 3) {
      const x = pa[i], y = pa[i + 1], z = pa[i + 2];
      if (!Number.isFinite(x) || !Number.isFinite(y) || !Number.isFinite(z)) continue;
      if (x < minX) minX = x; if (x > maxX) maxX = x;
      if (y < minY) minY = y; if (y > maxY) maxY = y;
      if (z < minZ) minZ = z; if (z > maxZ) maxZ = z;
    }
    const nTri = idx ? Math.floor(idx.length / 3) : Math.floor(pos.count / 3);
    for (let ti = 0; ti < nTri; ti++) {
      const i0 = (idx ? idx[ti * 3] : ti * 3) * 3;
      const i1 = (idx ? idx[ti * 3 + 1] : ti * 3 + 1) * 3;
      const i2 = (idx ? idx[ti * 3 + 2] : ti * 3 + 2) * 3;
      const ax = pa[i0], ay = pa[i0 + 1], az = pa[i0 + 2];
      const bx = pa[i1], by = pa[i1 + 1], bz = pa[i1 + 2];
      const cx = pa[i2], cy = pa[i2 + 1], cz = pa[i2 + 2];
      const nx = (by - ay) * (cz - az) - (bz - az) * (cy - ay);
      const ny = (bz - az) * (cx - ax) - (bx - ax) * (cz - az);
      const nz = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
      const l = Math.hypot(nx, ny, nz);
      if (!(l > 1e-6)) continue;
      const area = 0.5 * l, uny = ny / l, my = (ay + by + cy) / 3;
      const mx = (ax + bx + cx) / 3, mz = (az + bz + cz) / 3;
      if (uny > 0.92 && area >= 0.08) upFloorBins.add(Math.round(my * 50));
      if (Math.abs(uny) < 0.48) {
        wallArea += area;
        if (mx < wxMin) wxMin = mx; if (mx > wxMax) wxMax = mx;
        if (mz < wzMin) wzMin = mz; if (mz > wzMax) wzMax = mz;
      } else if (uny > 0.52 && my > 1.4) {
        roofArea += area;
      } else if (uny > 0.72 && my >= -0.35 && my <= 1.35) {
        floorNearZeroArea += area;
      }
    }
  }
  if (!Number.isFinite(minX)) return;

  const fw = Math.max(0.5, maxX - minX), fd = Math.max(0.5, maxZ - minZ), fh = Math.max(0.5, maxY - minY);
  const habY0 = Math.min(Math.max(minY, minY > 0.05 ? minY : 0.0), Math.max(minY, maxY - 1.5));
  const bcx = Number.isFinite(wxMin) ? 0.5 * (wxMin + wxMax) : 0.5 * (minX + maxX);
  const bcz = Number.isFinite(wzMin) ? 0.5 * (wzMin + wzMax) : 0.5 * (minZ + maxZ);
  const enclosed = !isNonBuilding && fh >= 1.9 && fw >= 1.6 && fd >= 1.6 && wallArea >= 3.5 && roofArea >= 1.6;
  const defaultDoorH = (pInfo && pInfo.doorH) || (kitMeta && kitMeta.defaultDoorH) || 2.2;

  const wallAreaAtDoor = (dx, dy, dz, yaw, w, h) => {
    const nx = Math.sin(yaw), nz = Math.cos(yaw);
    const ux = Math.cos(yaw), uz = -Math.sin(yaw);
    const minTopY = dy + Math.min(1.42, h * 0.65);
    const maxU = w * 0.5 + 0.95;
    let nearWall = 0;
    for (const pi of partInfos) {
      if (pi.mud.nonStructural || pi.mud.glass) continue;
      const pos = pi.pt.geo.attributes.position;
      const idx = pi.pt.geo.index ? pi.pt.geo.index.array : null;
      if (!pos) continue;
      const pa = pos.array;
      const nTri = idx ? Math.floor(idx.length / 3) : Math.floor(pos.count / 3);
      for (let ti = 0; ti < nTri; ti++) {
        const i0 = (idx ? idx[ti * 3] : ti * 3) * 3;
        const i1 = (idx ? idx[ti * 3 + 1] : ti * 3 + 1) * 3;
        const i2 = (idx ? idx[ti * 3 + 2] : ti * 3 + 2) * 3;
        const ay = pa[i0 + 1], by = pa[i1 + 1], cy = pa[i2 + 1];
        if (Math.max(ay, by, cy) < minTopY || Math.min(ay, by, cy) > dy + h + 0.35) continue;
        const ax = pa[i0], az = pa[i0 + 2], bx = pa[i1], bz = pa[i1 + 2], cx = pa[i2], cz = pa[i2 + 2];
        const mx = (ax + bx + cx) / 3, mz = (az + bz + cz) / 3;
        if (Math.abs((mx - dx) * nx + (mz - dz) * nz) > 0.58) continue;
        if (Math.abs((mx - dx) * ux + (mz - dz) * uz) > maxU) continue;
        const fnx = (by - ay) * (cz - az) - (bz - az) * (cy - ay);
        const fny = (bz - az) * (cx - ax) - (bx - ax) * (cz - az);
        const fnz = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
        const fl = Math.hypot(fnx, fny, fnz);
        if (!(fl > 1e-6) || Math.abs(fny / fl) >= 0.52) continue;
        if (Math.abs((fnx / fl) * nx + (fnz / fl) * nz) < 0.62) continue;
        nearWall += 0.5 * fl;
        if (nearWall >= 0.90) return nearWall;
      }
    }
    return nearWall;
  };

  // Normalize explicit doors from ud.doors
  const fObj = (ud.fixtures && !Array.isArray(ud.fixtures) && typeof ud.fixtures === 'object') ? ud.fixtures : null;
  const rawDoors = [].concat(Array.isArray(ud.doors) ? ud.doors : [], (fObj && fObj.doors) || []);
  const collectedDoors = [];
  for (const rd of rawDoors) {
    if (!rd) continue;
    const at = rd.at || rd.pos || null;
    const dx = at ? +at[0] : (rd.x != null ? +rd.x : (rd.wx != null ? +rd.wx : NaN));
    const dy = at ? +at[1] : (rd.y != null ? +rd.y : (rd.wy != null ? +rd.wy : habY0));
    const dz = at ? +at[2] : (rd.z != null ? +rd.z : (rd.wz != null ? +rd.wz : NaN));
    if (!Number.isFinite(dx) || !Number.isFinite(dz)) continue;
    let yaw = Number.isFinite(+rd.yaw) ? +rd.yaw : (Number.isFinite(+rd.rot) ? +rd.rot : NaN);
    if (!Number.isFinite(yaw)) {
      const vx = dx - bcx, vz = dz - bcz;
      yaw = (Math.abs(vx) > Math.abs(vz)) ? (vx >= 0 ? Math.PI / 2 : -Math.PI / 2) : (vz >= 0 ? 0 : Math.PI);
    }
    const w = Math.max(0.7, +(rd.w || 1.2));
    const h = Math.max(1.6, +(rd.h || defaultDoorH));
    const sign = rd.sign != null ? +rd.sign : 1;
    const ux = Math.cos(yaw), uz = -Math.sin(yaw);
    const hs = sign < 0 ? 1 : -1;
    const hinge = (Array.isArray(rd.hinge) && rd.hinge.length >= 3) ? [+rd.hinge[0], +rd.hinge[1], +rd.hinge[2]] : [dx + hs * ux * (w * 0.5), dy, dz + hs * uz * (w * 0.5)];
    const isOpenApproach = !!(rd.archway || isNonBuilding || !enclosed || (kitMeta && kitMeta.archway_only_doors) || key === 'wd-kiva' || (!rd.id && wallAreaAtDoor(dx, dy, dz, yaw, w, h) < 0.85));
    collectedDoors.push({
      id: rd.id ? String(rd.id) : (key + '.d' + collectedDoors.length),
      at: [dx, dy, dz],
      hinge,
      p0: (Array.isArray(rd.p0) && rd.p0.length >= 3) ? [+rd.p0[0], +rd.p0[1], +rd.p0[2]] : [dx, dy + h * 0.5, dz],
      yaw,
      sign,
      w,
      h,
      t: +(rd.t || 0.07),
      doorKind: String(rd.kind || rd.doorKind || 'swing'),
      pair: rd.pair != null ? !!rd.pair : (w >= 1.85),
      style: rd.style ? String(rd.style) : null,
      locked: !!rd.locked,
      archway: isOpenApproach,
      explicit: true
    });
  }

  // Gather existing glass centroids so we know where glass panes already exist
  const glassCenters = [];
  const glassClusters = [];
  for (const pi of partInfos) {
    if (!pi.mud.glass) continue;
    const pos = pi.pt.geo.attributes.position;
    const idx = pi.pt.geo.index ? pi.pt.geo.index.array : null;
    if (!pos) continue;
    const pa = pos.array;
    const nTri = idx ? Math.floor(idx.length / 3) : Math.floor(pos.count / 3);
    // Cluster connected glass triangles to also carve solid walls behind glass panes (e.g. hykkousoi hkLens, islanders svPane)
    const uf = new Int32Array(nTri);
    for (let i = 0; i < nTri; i++) uf[i] = i;
    const find = x => { while (uf[x] !== x) { uf[x] = uf[uf[x]]; x = uf[x]; } return x; };
    const vMap = new Map();
    for (let ti = 0; ti < nTri; ti++) {
      const i0 = (idx ? idx[ti * 3] : ti * 3) * 3;
      const i1 = (idx ? idx[ti * 3 + 1] : ti * 3 + 1) * 3;
      const i2 = (idx ? idx[ti * 3 + 2] : ti * 3 + 2) * 3;
      glassCenters.push([
        (pa[i0] + pa[i1] + pa[i2]) / 3,
        (pa[i0 + 1] + pa[i1 + 1] + pa[i2 + 1]) / 3,
        (pa[i0 + 2] + pa[i1 + 2] + pa[i2 + 2]) / 3
      ]);
      if (nTri <= 1200) {
        for (const ii of [i0, i1, i2]) {
          const vk = Math.round(pa[ii] * 40) + ',' + Math.round(pa[ii + 1] * 40) + ',' + Math.round(pa[ii + 2] * 40);
          const prev = vMap.get(vk);
          if (prev !== undefined) uf[find(ti)] = find(prev);
          else vMap.set(vk, ti);
        }
      }
    }
    if (nTri <= 1200) {
      const groups = new Map();
      for (let ti = 0; ti < nTri; ti++) {
        const r = find(ti);
        let arr = groups.get(r);
        if (!arr) { arr = []; groups.set(r, arr); }
        arr.push(ti);
      }
      for (const tris of groups.values()) {
        let gx0 = Infinity, gy0 = Infinity, gz0 = Infinity, gx1 = -Infinity, gy1 = -Infinity, gz1 = -Infinity;
        let snx = 0, sny = 0, snz = 0, vArea = 0, tArea = 0;
        for (const ti of tris) {
          const i0 = (idx ? idx[ti * 3] : ti * 3) * 3;
          const i1 = (idx ? idx[ti * 3 + 1] : ti * 3 + 1) * 3;
          const i2 = (idx ? idx[ti * 3 + 2] : ti * 3 + 2) * 3;
          for (const ii of [i0, i1, i2]) {
            if (pa[ii] < gx0) gx0 = pa[ii]; if (pa[ii] > gx1) gx1 = pa[ii];
            if (pa[ii + 1] < gy0) gy0 = pa[ii + 1]; if (pa[ii + 1] > gy1) gy1 = pa[ii + 1];
            if (pa[ii + 2] < gz0) gz0 = pa[ii + 2]; if (pa[ii + 2] > gz1) gz1 = pa[ii + 2];
          }
          const ax = pa[i0], ay = pa[i0 + 1], az = pa[i0 + 2];
          const bx = pa[i1], by = pa[i1 + 1], bz = pa[i1 + 2];
          const cx = pa[i2], cy = pa[i2 + 1], cz = pa[i2 + 2];
          const nx = (by - ay) * (cz - az) - (bz - az) * (cy - ay);
          const ny = (bz - az) * (cx - ax) - (bx - ax) * (cz - az);
          const nz = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
          const l = Math.hypot(nx, ny, nz);
          if (l > 1e-6) {
            tArea += 0.5 * l;
            if (Math.abs(ny / l) < 0.45) {
              vArea += 0.5 * l;
              const sgn = (nx * (((ax + bx + cx) / 3) - bcx) + nz * (((az + bz + cz) / 3) - bcz)) >= 0 ? 1 : -1;
              snx += (nx / l) * sgn * (0.5 * l);
              snz += (nz / l) * sgn * (0.5 * l);
            }
          }
        }
        const nl = Math.hypot(snx, snz);
        const gh = gy1 - gy0;
        if (vArea > tArea * 0.45 && nl > 1e-4 && (nl / Math.max(1e-5, vArea)) >= 0.68 && gh >= 0.35 && gh <= 8.5) {
          snx /= nl; snz /= nl;
          const ux = snz, uz = -snx;
          let uMin = Infinity, uMax = -Infinity, wMin = Infinity, wMax = -Infinity;
          const gcx = 0.5 * (gx0 + gx1), gcz = 0.5 * (gz0 + gz1);
          const pts2d = [];
          for (const ti of tris) {
            for (let k = 0; k < 3; k++) {
              const ii = (idx ? idx[ti * 3 + k] : ti * 3 + k) * 3;
              const du = (pa[ii] - gcx) * ux + (pa[ii + 2] - gcz) * uz;
              const dw = (pa[ii] - gcx) * snx + (pa[ii + 2] - gcz) * snz;
              if (du < uMin) uMin = du; if (du > uMax) uMax = du;
              if (dw < wMin) wMin = dw; if (dw > wMax) wMax = dw;
              pts2d.push([du, pa[ii + 1]]);
            }
          }
          const gw = uMax - uMin, gth = wMax - wMin;
          if (gw >= 0.18 && gw <= 8.5 && gth <= 0.85) {
            glassClusters.push({ cx: gcx, cy: 0.5 * (gy0 + gy1), cz: gcz, nx: snx, nz: snz, ux, uz, w: gw, y0: gy0, y1: gy1, th: gth, hull: _convexHull2D(pts2d) });
          }
        }
      }
    }
  }

  const hasGlassNear = (x, y, z, rad) => {
    const r2 = rad * rad;
    for (let i = 0; i < glassCenters.length; i++) {
      const g0 = glassCenters[i];
      const dx = g0[0] - x, dy = g0[1] - y, dz = g0[2] - z;
      if (dx * dx + dy * dy + dz * dz <= r2) return true;
    }
    for (let i = 0; i < glassClusters.length; i++) {
      const gc = glassClusters[i];
      if (y >= gc.y0 - 0.18 && y <= gc.y1 + 0.18 &&
          Math.abs((x - gc.cx) * gc.nx + (z - gc.cz) * gc.nz) <= 0.45 &&
          Math.abs((x - gc.cx) * gc.ux + (z - gc.cz) * gc.uz) <= gc.w * 0.5 + 0.18) {
        return true;
      }
    }
    return false;
  };

  const carveRects = [];
  const synthGlassQuads = []; // [{cx, cy, cz, ux, uz, nx, nz, w, h, hull}]
  const VOID_FAMS = new Set(['void', 'dark', 'room', 'izroom', 'pyroom', 'taroom', 'ancdoor']);

  const addCarveRect = (cx, cz, nx, nz, ux, uz, w, y0, y1, depth, isDoor, hull) => {
    if (w < 0.16 || (y1 - y0) < 0.30) return;
    for (const r of carveRects) {
      if (Math.hypot(r.cx - cx, r.cz - cz) < 0.30 && Math.abs(0.5 * (r.y0 + r.y1) - 0.5 * (y0 + y1)) < 0.35 && Math.abs(r.nx * nx + r.nz * nz) > 0.8) {
        r.hw = Math.max(r.hw, w * 0.5 - 0.015);
        r.y0 = Math.min(r.y0, y0 + (isDoor ? 0.005 : 0.015));
        r.y1 = Math.max(r.y1, y1 - 0.015);
        r.depth = Math.max(r.depth, depth);
        if (isDoor) {
          r.isDoor = true;
          r.hull = null;
        } else if (!r.isDoor && r.hull && r.hull.length >= 3 && hull && hull.length >= 3) {
          const mapped = hull.map(p => [((cx + p[0] * ux) - r.cx) * r.ux + ((cz + p[0] * uz) - r.cz) * r.uz, p[1]]);
          r.hull = _convexHull2D(r.hull.concat(mapped));
        } else if (!hull) {
          r.hull = null;
        }
        return;
      }
    }
    carveRects.push({
      cx, cz, nx, nz, ux, uz,
      hw: Math.max(0.07, w * 0.5 - 0.015),
      y0: y0 + (isDoor ? 0.005 : 0.015),
      y1: y1 - 0.015,
      depth,
      isDoor: !!isDoor,
      hull: (!isDoor && hull && hull.length >= 3) ? hull : null
    });
  };

  // Detect & convert all void / room-card / dark-aperture clusters
  const isTentsKit = !!(kitMeta && kitMeta.id === 'tents');
  const isHykKit = !!(kitMeta && kitMeta.id === 'hykkousoi');
  const skipVoidSynth = isTentsKit || isHykKit || !!(kitMeta && kitMeta.no_void_synth);
  if (isTentsKit || isHykKit) {
    for (const pi of partInfos) {
      if (!pi.mud.glass && !pi.mud.emissive) pi.forceDoubleSide = true;
    }
  }
  if (!isNonBuilding && !skipVoidSynth) {
    for (const pi of partInfos) {
      if (pi.mud.glass || pi.mud.emissive) continue;
      const cfLow = pi.cleanFam.toLowerCase();
      const isDedicatedVoid = VOID_FAMS.has(cfLow);
      const isCandDark = !isDedicatedVoid && /^(plaster|wood|stone|plain|metal|adobe|brick|concrete)$/i.test(cfLow);
      if (!isDedicatedVoid && !isCandDark) continue;

      const pos = pi.pt.geo.attributes.position;
      const col = pi.pt.geo.attributes.color;
      const idx = pi.pt.geo.index ? pi.pt.geo.index.array : null;
      if (!pos || !idx) continue;
      const pa = pos.array;
      const ca = col ? col.array : null;
      const nTri = Math.floor(idx.length / 3);
      if (nTri <= 0 || nTri > 8000) continue;

      const matC = pi.cm.color || { r: 1, g: 1, b: 1 };
      // Filter candidate triangles first so on large wood/stone parts we ONLY union-find dark/room-colored triangles!
      const candTris = [];
      for (let ti = 0; ti < nTri; ti++) {
        if (isDedicatedVoid) {
          candTris.push(ti);
          continue;
        }
        const a = idx[ti * 3] * 3, b = idx[ti * 3 + 1] * 3, c = idx[ti * 3 + 2] * 3;
        const cr = ca ? ((ca[a] + ca[b] + ca[c]) / 3) * matC.r : matC.r;
        const cg = ca ? ((ca[a + 1] + ca[b + 1] + ca[c + 1]) / 3) * matC.g : matC.g;
        const cb = ca ? ((ca[a + 2] + ca[b + 2] + ca[c + 2]) / 3) * matC.b : matC.b;
        const lum = 0.2126 * cr + 0.7152 * cg + 0.0722 * cb;
        const isIzRoomCard = (cfLow === 'plaster') && Math.abs(cr - 0.156) < 0.025 && Math.abs(cg - 0.102) < 0.025 && Math.abs(cb - 0.061) < 0.025;
        if (lum < 0.026 || isIzRoomCard) {
          candTris.push(ti);
        }
      }
      if (!candTris.length) continue;

      const uf = new Int32Array(candTris.length);
      for (let i = 0; i < candTris.length; i++) uf[i] = i;
      const find = x => { while (uf[x] !== x) { uf[x] = uf[uf[x]]; x = uf[x]; } return x; };
      const vMap = new Map();
      for (let ci = 0; ci < candTris.length; ci++) {
        const ti = candTris[ci];
        for (let k = 0; k < 3; k++) {
          const ii = idx[ti * 3 + k] * 3;
          const vk = Math.round(pa[ii] * 40) + ',' + Math.round(pa[ii + 1] * 40) + ',' + Math.round(pa[ii + 2] * 40);
          const prev = vMap.get(vk);
          if (prev !== undefined) uf[find(ci)] = find(prev);
          else vMap.set(vk, ci);
        }
      }
      const comps = new Map();
      for (let ci = 0; ci < candTris.length; ci++) {
        const r = find(ci);
        let arr = comps.get(r);
        if (!arr) { arr = []; comps.set(r, arr); }
        arr.push(candTris[ci]);
      }

      const dropTriSet = new Set();
      for (const tris of comps.values()) {
        if (!isDedicatedVoid && tris.length > 36) continue;
        let x0 = Infinity, y0 = Infinity, z0 = Infinity, x1 = -Infinity, y1 = -Infinity, z1 = -Infinity;
        let snx = 0, snz = 0, vArea = 0, tArea = 0;
        for (const ti of tris) {
          const i0 = idx[ti * 3] * 3, i1 = idx[ti * 3 + 1] * 3, i2 = idx[ti * 3 + 2] * 3;
          for (const ii of [i0, i1, i2]) {
            if (pa[ii] < x0) x0 = pa[ii]; if (pa[ii] > x1) x1 = pa[ii];
            if (pa[ii + 1] < y0) y0 = pa[ii + 1]; if (pa[ii + 1] > y1) y1 = pa[ii + 1];
            if (pa[ii + 2] < z0) z0 = pa[ii + 2]; if (pa[ii + 2] > z1) z1 = pa[ii + 2];
          }
          const ax = pa[i0], ay = pa[i0 + 1], az = pa[i0 + 2];
          const bx = pa[i1], by = pa[i1 + 1], bz = pa[i1 + 2];
          const cx = pa[i2], cy = pa[i2 + 1], cz = pa[i2 + 2];
          const nx = (by - ay) * (cz - az) - (bz - az) * (cy - ay);
          const ny = (bz - az) * (cx - ax) - (bx - ax) * (cz - az);
          const nz = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
          const l = Math.hypot(nx, ny, nz);
          if (l > 1e-6) {
            tArea += 0.5 * l;
            if (Math.abs(ny / l) < (isDedicatedVoid ? 0.78 : 0.48)) {
              vArea += 0.5 * l;
              const sgn = (nx * (((ax + bx + cx) / 3) - bcx) + nz * (((az + bz + cz) / 3) - bcz)) >= 0 ? 1 : -1;
              snx += (nx / l) * sgn * (0.5 * l);
              snz += (nz / l) * sgn * (0.5 * l);
            }
          }
        }
        const h = y1 - y0;
        const nl = Math.hypot(snx, snz);
        if (vArea < tArea * 0.45 || !(nl > 1e-4) || (nl / Math.max(1e-5, vArea)) < 0.68 || h < 0.34) continue;
        // Preserve low furnace/kiln stoke holes on vDarkB ('void')
        if (cfLow === 'void' && y0 < habY0 + 0.85 && h < 1.35) continue;

        snx /= nl; snz /= nl;
        const ux = snz, uz = -snx;
        const cx = 0.5 * (x0 + x1), cy = 0.5 * (y0 + y1), cz = 0.5 * (z0 + z1);
        let uMin = Infinity, uMax = -Infinity, wMin = Infinity, wMax = -Infinity;
        const pts2d = [];
        for (const ti of tris) {
          for (let k = 0; k < 3; k++) {
            const ii = idx[ti * 3 + k] * 3;
            const du = (pa[ii] - cx) * ux + (pa[ii + 2] - cz) * uz;
            const dw = (pa[ii] - cx) * snx + (pa[ii + 2] - cz) * snz;
            if (du < uMin) uMin = du; if (du > uMax) uMax = du;
            if (dw < wMin) wMin = dw; if (dw > wMax) wMax = dw;
            pts2d.push([du, pa[ii + 1]]);
          }
        }
        const w = uMax - uMin, th = wMax - wMin;
        if (w < 0.18 || w > 12.0 || th > 1.75) continue;
        if (!isDedicatedVoid && (w < 0.45 || h < 0.55 || th > 0.62 || w / Math.max(0.04, th) < 2.1)) continue;

        const nearExplicitDoor = collectedDoors.some(d => Math.hypot(d.at[0] - cx, d.at[2] - cz) < 0.95 && Math.abs(d.at[1] - y0) < 1.25);
        const isDoor = (cfLow === 'ancdoor') || nearExplicitDoor || (y0 <= habY0 + 1.45 && h >= 1.65 && w >= 0.62 && h >= w * 0.55 && !hasGlassNear(cx, cy, cz, 0.28));
        const hull = isDoor ? null : _convexHull2D(pts2d);

        for (const ti of tris) dropTriSet.add(ti);
        addCarveRect(cx, cz, snx, snz, ux, uz, w, y0, y1, Math.max(isDoor ? 0.72 : 0.56, th + 0.52), isDoor, hull);

        if (isDoor) {
          if (!nearExplicitDoor) {
            const yaw = Math.atan2(snx, snz);
            const dw = Math.min(w, 3.8), dh = Math.min(h, 4.6);
            collectedDoors.push({
              id: key + '.vd' + collectedDoors.length,
              at: [cx, y0, cz],
              hinge: [cx - ux * (dw * 0.5), y0, cz - uz * (dw * 0.5)],
              p0: [cx, y0 + dh * 0.5, cz],
              yaw,
              sign: 1,
              w: dw,
              h: dh,
              t: 0.07,
              doorKind: 'swing',
              pair: dw >= 1.85,
              style: null,
              explicit: true
            });
          }
        } else {
          if (!hasGlassNear(cx, cy, cz, Math.max(0.28, Math.min(w, h) * 0.42))) {
            synthGlassQuads.push({ cx, cy, cz, ux, uz, nx: snx, nz: snz, w, h, u0: uMin, v0: y0, hull });
            glassCenters.push([cx, cy, cz]);
          }
        }
      }

      if (dropTriSet.size > 0) {
        const keptIdx = [];
        for (let ti = 0; ti < nTri; ti++) {
          if (!dropTriSet.has(ti)) keptIdx.push(idx[ti * 3], idx[ti * 3 + 1], idx[ti * 3 + 2]);
        }
        const NewArr = pos.count > 65535 ? Uint32Array : Uint16Array;
        pi.pt.geo.setIndex(new THREE.BufferAttribute(new NewArr(keptIdx), 1));
        pi.pt.tris = keptIdx.length / 3;
      }
    }
  }

  if (!isNonBuilding) {
    // Add carveRects for existing glass window panes (so solid walls behind glass are cut open; skip on organic pre-cut kits like hykkousoi)
    if (!skipVoidSynth) {
      for (const gc of glassClusters) {
        if (carveRects.length >= 180) break;
        addCarveRect(gc.cx, gc.cz, gc.nx, gc.nz, gc.ux, gc.uz, gc.w, gc.y0, gc.y1, Math.max(0.55, gc.th + 0.48), false, gc.hull);
      }
    }

    // Fallback front door on enclosed buildings with zero doors (ONLY place a solid door leaf where real vertical wall area exists!)
    if (enclosed && collectedDoors.length === 0 && !(kitMeta && kitMeta.archway_only_doors)) {
      const fz0 = Number.isFinite(wzMax) ? wzMax : maxZ;
      const fx = Math.abs(bcx) <= 0.45 ? 0 : bcx;
      const dw = Math.min(1.25, Math.max(0.85, fw * 0.28));
      const dh = Math.min(defaultDoorH, Math.max(1.8, fh * 0.65));
      let bestFz = fz0;
      let bestArea = wallAreaAtDoor(fx, habY0, fz0, 0, dw, dh);
      if (bestArea < 0.85) {
        for (const stepBack of [0.6, 1.2, 1.8, 2.4, 3.2]) {
          const candZ = fz0 - stepBack;
          if (candZ <= bcz) break;
          const ca = wallAreaAtDoor(fx, habY0, candZ, 0, dw, dh);
          if (ca > bestArea) {
            bestArea = ca;
            bestFz = candZ;
            if (bestArea >= 0.90) break;
          }
        }
      }
      const isSolidWallDoor = bestArea >= 0.85;
      collectedDoors.push({
        id: key + (isSolidWallDoor ? '.fd0' : '.fa0'),
        at: [fx, habY0, isSolidWallDoor ? bestFz : fz0],
        hinge: [fx - dw * 0.5, habY0, isSolidWallDoor ? bestFz : fz0],
        p0: [fx, habY0 + dh * 0.5, isSolidWallDoor ? bestFz : fz0],
        yaw: 0,
        sign: 1,
        w: dw,
        h: dh,
        t: 0.07,
        doorKind: 'swing',
        pair: false,
        style: null,
        archway: !isSolidWallDoor,
        explicit: true
      });
    }

    // Ensure every explicit door also carves any solid wall slab standing across its threshold
    for (const d of collectedDoors) {
      if (d.archway) continue;
      const nx = Math.sin(d.yaw), nz = Math.cos(d.yaw);
      const ux = Math.cos(d.yaw), uz = -Math.sin(d.yaw);
      addCarveRect(d.at[0], d.at[2], nx, nz, ux, uz, d.w, d.at[1], d.at[1] + d.h, 0.78, true);
    }

    // Limit carveRects on giant towers (keep all doors + up to 170 windows)
    let activeRects = carveRects;
    if (activeRects.length > 185) {
      const drs = activeRects.filter(r => r.isDoor);
      const wns = activeRects.filter(r => !r.isDoor).slice(0, Math.max(20, 185 - drs.length));
      activeRects = drs.concat(wns);
    }

    // Carve structural wall parts
    let anyWallCarved = false;
    let wallFallbackMat = null;
    if (activeRects.length > 0) {
      for (const pi of partInfos) {
        if (pi.mud.nonStructural || pi.mud.glass || pi.mud.emissive || pi.pt.tris <= 0) continue;
        if (!wallFallbackMat) wallFallbackMat = pi.pt.mat;
        const pos = pi.pt.geo.attributes.position;
        const nor = pi.pt.geo.attributes.normal;
        const uv = pi.pt.geo.attributes.uv;
        const col = pi.pt.geo.attributes.color;
        const idx = pi.pt.geo.index ? pi.pt.geo.index.array : null;
        if (!pos || !idx) continue;
        const pa = pos.array;
        const na = nor ? nor.array : null;
        const ua = uv ? uv.array : null;
        const ca = col ? col.array : null;
        const nTri = Math.floor(idx.length / 3);
        if (nTri > 22000) continue;

        let partMinY = Infinity;
        for (let vi = 1; vi < pa.length; vi += 3) {
          if (pa[vi] < partMinY) partMinY = pa[vi];
        }

        let carvedCount = 0;
        const outP = [], outN = [], outUV = [], outC = [], outI = [];
        const pushVert = v => {
          const id = outP.length / 3;
          outP.push(v.x, v.y, v.z);
          outN.push(v.nx, v.ny, v.nz);
          if (ua) outUV.push(v.u0, v.v0);
          if (ca) outC.push(v.cr, v.cg, v.cb);
          return id;
        };
        const getVert = vi => ({
          x: pa[vi * 3], y: pa[vi * 3 + 1], z: pa[vi * 3 + 2],
          nx: na ? na[vi * 3] : 0, ny: na ? na[vi * 3 + 1] : 1, nz: na ? na[vi * 3 + 2] : 0,
          u0: ua ? ua[vi * 2] : 0, v0: ua ? ua[vi * 2 + 1] : 0,
          cr: ca ? ca[vi * 3] : 1, cg: ca ? ca[vi * 3 + 1] : 1, cb: ca ? ca[vi * 3 + 2] : 1,
          u: 0, v: 0
        });

        for (let ti = 0; ti < nTri; ti++) {
          const i0 = idx[ti * 3], i1 = idx[ti * 3 + 1], i2 = idx[ti * 3 + 2];
          const v0 = getVert(i0), v1 = getVert(i1), v2 = getVert(i2);
          const e1x = v1.x - v0.x, e1y = v1.y - v0.y, e1z = v1.z - v0.z;
          const e2x = v2.x - v0.x, e2y = v2.y - v0.y, e2z = v2.z - v0.z;
          const fnx = e1y * e2z - e1z * e2y, fny = e1z * e2x - e1x * e2z, fnz = e1x * e2y - e1y * e2x;
          const fl = Math.hypot(fnx, fny, fnz);
          if (!(fl > 1e-6)) continue;
          const unx = fnx / fl, uny = fny / fl, unz = fnz / fl;

          let hitRects = null;
          if (Math.abs(uny) < 0.62) {
            const ty0 = Math.min(v0.y, v1.y, v2.y), ty1 = Math.max(v0.y, v1.y, v2.y);
            for (let ri = 0; ri < activeRects.length; ri++) {
              const R = activeRects[ri];
              if (!R.isDoor && (ty1 - ty0 <= 0.22)) continue;
              if (ty1 <= R.y0 + 0.01 || ty0 >= R.y1 - 0.01) continue;
              if (Math.abs(unx * R.nx + unz * R.nz) < 0.70) continue;
              const d0 = (v0.x - R.cx) * R.nx + (v0.z - R.cz) * R.nz;
              const d1 = (v1.x - R.cx) * R.nx + (v1.z - R.cz) * R.nz;
              const d2 = (v2.x - R.cx) * R.nx + (v2.z - R.cz) * R.nz;
              if (Math.min(Math.abs(d0), Math.abs(d1), Math.abs(d2)) > R.depth) continue;
              const pu0 = (v0.x - R.cx) * R.ux + (v0.z - R.cz) * R.uz;
              const pu1 = (v1.x - R.cx) * R.ux + (v1.z - R.cz) * R.uz;
              const pu2 = (v2.x - R.cx) * R.ux + (v2.z - R.cz) * R.uz;
              const uLo = Math.min(pu0, pu1, pu2), uHi = Math.max(pu0, pu1, pu2);
              if (uHi - uLo <= (R.isDoor && (ty1 - ty0 <= 0.22) ? 0.42 : 0.22)) continue;
              if (uHi <= -R.hw + 0.01 || uLo >= R.hw - 0.01) continue;
              if (!hitRects) hitRects = [];
              hitRects.push(R);
            }
          }

          if (!hitRects) {
            const a = pushVert(v0), b = pushVert(v1), c = pushVert(v2);
            outI.push(a, b, c);
            continue;
          }

          carvedCount++;
          let polys = [[v0, v1, v2]];
          for (const R of hitRects) {
            const nextPolys = [];
            const useHull = !R.isDoor && R.hull && R.hull.length >= 3;
            const ins = useHull ? Math.min(0.015, Math.min(R.hw * 2, R.y1 - R.y0) * 0.08) : 0;
            for (const P of polys) {
              for (const pv of P) {
                pv.u = (pv.x - R.cx) * R.ux + (pv.z - R.cz) * R.uz;
                pv.v = pv.y;
              }
              const pieces = useHull
                ? _subtractConvexFromPoly(P, R.hull, ins)
                : _subtractRectFromPoly(P, -R.hw, R.hw, R.y0, R.y1);
              for (const pc of pieces) nextPolys.push(pc);
            }
            polys = nextPolys;
            if (!polys.length) break;
          }
          for (const P of polys) {
            if (P.length < 3) continue;
            const a0 = pushVert(P[0]);
            for (let k = 1; k + 1 < P.length; k++) {
              const b0 = pushVert(P[k]), c0 = pushVert(P[k + 1]);
              outI.push(a0, b0, c0);
            }
          }
        }

        if (carvedCount > 0) {
          // Drop hidden downward-facing base-cap triangles that sit coplanar with an upward floor/plinth/ground slab
          // so enabling DoubleSide on carved hollow walls never causes interior floor Z-fighting!
          const cleanI = [];
          for (let ti = 0; ti < outI.length; ti += 3) {
            const a = outI[ti], b = outI[ti + 1], c = outI[ti + 2];
            const ay = outP[a * 3 + 1], by = outP[b * 3 + 1], cy = outP[c * 3 + 1];
            const my = (ay + by + cy) / 3;
            if (Math.max(ay, by, cy) <= partMinY + 0.65) {
              const ax = outP[a * 3], az = outP[a * 3 + 2];
              const bx = outP[b * 3], bz = outP[b * 3 + 2];
              const cx = outP[c * 3], cz = outP[c * 3 + 2];
              const e1x = bx - ax, e1y = by - ay, e1z = bz - az;
              const e2x = cx - ax, e2y = cy - ay, e2z = cz - az;
              const fny = e1z * e2x - e1x * e2z;
              const fl = Math.hypot(e1y * e2z - e1z * e2y, fny, e1x * e2y - e1y * e2x);
              if (fl > 1e-6 && (fny / fl) < -0.92) {
                const yb = Math.round(my * 50);
                if (upFloorBins.has(yb) || upFloorBins.has(yb - 1) || upFloorBins.has(yb + 1)) {
                  continue;
                }
              }
            }
            cleanI.push(a, b, c);
          }
          anyWallCarved = true;
          pi.forceDoubleSide = true;
          const newGeo = new THREE.BufferGeometry();
          newGeo.setAttribute('position', new THREE.BufferAttribute(new Float32Array(outP), 3));
          newGeo.setAttribute('normal', new THREE.BufferAttribute(new Float32Array(outN), 3));
          if (ua) newGeo.setAttribute('uv', new THREE.BufferAttribute(new Float32Array(outUV), 2));
          if (ca) newGeo.setAttribute('color', new THREE.BufferAttribute(new Float32Array(outC), 3));
          const NewArr = (outP.length / 3) > 65535 ? Uint32Array : Uint16Array;
          newGeo.setIndex(new THREE.BufferAttribute(new NewArr(cleanI), 1));
          pi.pt.geo = newGeo;
          pi.pt.tris = cleanI.length / 3;
        }
      }
    }

    // Add interior floor slab if enclosed building was a bottomless/solid shell and now has open windows/doors
    const fyBin = Math.round(habY0 * 50);
    const hasFloorAtHab = upFloorBins.has(fyBin) || upFloorBins.has(fyBin + 1) || upFloorBins.has(fyBin - 1);
    if (enclosed && !hasFloorAtHab && (anyWallCarved || collectedDoors.length > 0) && floorNearZeroArea < fw * fd * 0.14 && wallFallbackMat) {
      const fx0 = (Number.isFinite(wxMin) ? wxMin : minX) + 0.12;
      const fx1 = (Number.isFinite(wxMax) ? wxMax : maxX) - 0.12;
      const fz0 = (Number.isFinite(wzMin) ? wzMin : minZ) + 0.12;
      const fz1 = (Number.isFinite(wzMax) ? wzMax : maxZ) - 0.12;
      if (fx1 - fx0 > 1.0 && fz1 - fz0 > 1.0) {
        const fy = habY0 + 0.02;
        const fp = new Float32Array([fx0, fy, fz0, fx0, fy, fz1, fx1, fy, fz1, fx1, fy, fz0]);
        const fn = new Float32Array([0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0]);
        const fuv = new Float32Array([0, 0, 0, 1, 1, 1, 1, 0]);
        const fc = new Float32Array([0.42, 0.34, 0.26, 0.42, 0.34, 0.26, 0.42, 0.34, 0.26, 0.42, 0.34, 0.26]);
        const fg = new THREE.BufferGeometry();
        fg.setAttribute('position', new THREE.BufferAttribute(fp, 3));
        fg.setAttribute('normal', new THREE.BufferAttribute(fn, 3));
        fg.setAttribute('uv', new THREE.BufferAttribute(fuv, 2));
        fg.setAttribute('color', new THREE.BufferAttribute(fc, 3));
        fg.setIndex(new THREE.BufferAttribute(new Uint16Array([0, 1, 2, 0, 2, 3]), 1));
        const floorMat = new THREE.MeshStandardMaterial({ color: 0xffffff, roughness: 0.9, metalness: 0.0, side: THREE.DoubleSide, vertexColors: true });
        floorMat.userData = { fam: 'woodFloor', krator_pack: packKey || null };
        flat.parts.push({ geo: fg, mat: floorMat, tris: 2 });
        partInfos.push({ pt: flat.parts[flat.parts.length - 1], cm: cleanMaterial(THREE, floorMat, packKey, matCache, packFamilies, true), mud: floorMat.userData, rawFam: 'woodFloor', cleanFam: 'woodFloor', forceDoubleSide: true });
      }
    }

    // Emit real transparent glass panes for any newly converted void/dark windows (matching exact convex hull for triangles/arches!)
    if (synthGlassQuads.length > 0) {
      const gp = [], gn = [], guv = [], gc = [], gi = [];
      for (const q of synthGlassQuads) {
        const ox = q.nx * 0.012, oz = q.nz * 0.012;
        const base = gp.length / 3;
        if (q.hull && q.hull.length >= 3) {
          const u0 = Number.isFinite(q.u0) ? q.u0 : -q.w * 0.5;
          const v0 = Number.isFinite(q.v0) ? q.v0 : q.cy - q.h * 0.5;
          for (let k = 0; k < q.hull.length; k++) {
            const u = q.hull[k][0], v = q.hull[k][1];
            gp.push(q.cx + u * q.ux + ox, v, q.cz + u * q.uz + oz);
            gn.push(q.nx, 0, q.nz);
            guv.push((u - u0) / Math.max(0.05, q.w), (v - v0) / Math.max(0.05, q.h));
            gc.push(1, 1, 1);
          }
          for (let k = 1; k + 1 < q.hull.length; k++) {
            gi.push(base, base + k, base + k + 1);
          }
        } else {
          const hw = q.w * 0.5, hh = q.h * 0.5;
          const pts = [
            [q.cx - q.ux * hw + ox, q.cy - hh, q.cz - q.uz * hw + oz],
            [q.cx + q.ux * hw + ox, q.cy - hh, q.cz + q.uz * hw + oz],
            [q.cx + q.ux * hw + ox, q.cy + hh, q.cz + q.uz * hw + oz],
            [q.cx - q.ux * hw + ox, q.cy + hh, q.cz - q.uz * hw + oz]
          ];
          for (let k = 0; k < 4; k++) {
            gp.push(pts[k][0], pts[k][1], pts[k][2]);
            gn.push(q.nx, 0, q.nz);
            guv.push(k === 1 || k === 2 ? 1 : 0, k >= 2 ? 1 : 0);
            gc.push(1, 1, 1);
          }
          gi.push(base, base + 1, base + 2, base, base + 2, base + 3);
        }
      }
      const gg = new THREE.BufferGeometry();
      gg.setAttribute('position', new THREE.BufferAttribute(new Float32Array(gp), 3));
      gg.setAttribute('normal', new THREE.BufferAttribute(new Float32Array(gn), 3));
      gg.setAttribute('uv', new THREE.BufferAttribute(new Float32Array(guv), 2));
      gg.setAttribute('color', new THREE.BufferAttribute(new Float32Array(gc), 3));
      const GArr = (gp.length / 3) > 65535 ? Uint32Array : Uint16Array;
      gg.setIndex(new THREE.BufferAttribute(new GArr(gi), 1));
      const gMat = new THREE.MeshStandardMaterial({
        color: 0xb4ccd2, roughness: 0.06, metalness: 0.18,
        transparent: true, opacity: 0.30, side: THREE.DoubleSide, vertexColors: true
      });
      gMat.userData = { fam: 'izGlass', glass: true, nonStructural: true, krator_pack: packKey || null };
      flat.parts.push({ geo: gg, mat: gMat, tris: gi.length / 3 });
      partInfos.push({ pt: flat.parts[flat.parts.length - 1], cm: cleanMaterial(THREE, gMat, packKey, matCache, packFamilies, true), mud: gMat.userData, rawFam: 'izGlass', cleanFam: 'izGlass', forceDoubleSide: true });
    }
  }

  // Drop any empty parts (where 100% of void/room triangles were converted!) and propagate forceDoubleSide
  const finalParts = [];
  let sumTris = 0;
  for (const pi of partInfos) {
    if (pi.pt.tris > 0 && pi.pt.geo.index && pi.pt.geo.index.count >= 3) {
      if (pi.forceDoubleSide) pi.pt.forceDoubleSide = true;
      finalParts.push(pi.pt);
      sumTris += pi.pt.tris;
    }
  }
  flat.parts = finalParts;
  flat.tris = sumTris;
  if (g && g.userData) {
    g.userData.doors = collectedDoors;
  }
}

function clampInSpan(v, lo, hi, margin) {
  if (!(hi > lo)) return lo;
  const m = Math.min(margin, (hi - lo) * 0.45);
  return Math.max(lo + m, Math.min(hi - m, v));
}

function r3(n) {
  return Math.round((Number.isFinite(n) ? n : 0) * 1000) / 1000;
}

function computeProtoLighting(key, g, flat, partSummaries, pInfo, kitMeta) {
  const ud = (g && g.userData) || {};
  const childGrp = (g && Array.isArray(g.children)) ? g.children.find(c => c && c.userData && (c.userData.flues || c.userData.fixtures)) : null;
  const childUd = (childGrp && childGrp.userData) || ((g && g.children && g.children[0] && g.children[0].userData) || {});
  const fam = String((pInfo && pInfo.family) || '');
  const access = (pInfo && pInfo.access) || (kitMeta && kitMeta.access) || 'ground';
  const NON_BLDG_RX = /^(node-|res[_-]|tr_miter_lock|tr_twin_lock|tr_cart_bridge|tr_stone_aqueduct|tr_canal_quay|tr_wharf_crane|tr_intake_weir|at_highway_|at_grade_crossing)|(?:^|[_#-])(fence|wall_seg|wall_run|wall_gate|wall_watergate|palisade|barricade|road|bridge|weir|quay|pier|jetty|crane|statue|obelisk|totem|cairn|well|cistern|field|paddy|garden|orchard|corral|pen|kraal|rack|drying|pyre|altar_open|rubble|granary|plaza|market_stall)(?:$|[_#-])/i;
  const isNonBuilding = NON_BLDG_RX.test(key) || NON_BLDG_RX.test(fam) || !!ud.noAutoDoor || !!childUd.noAutoDoor;

  let minX = Infinity, minY = Infinity, minZ = Infinity;
  let maxX = -Infinity, maxY = -Infinity, maxZ = -Infinity;
  let useParts = flat.parts.map((pt, i) => ({ pt, sm: partSummaries[i] })).filter(x => !x.sm.nonStructural);
  if (!useParts.length) useParts = flat.parts.map((pt, i) => ({ pt, sm: partSummaries[i] }));

  for (const { pt } of useParts) {
    const pos = pt.geo.attributes.position;
    if (!pos) continue;
    const arr = pos.array;
    for (let i = 0; i < arr.length; i += 3) {
      const x = arr[i], y = arr[i + 1], z = arr[i + 2];
      if (!Number.isFinite(x) || !Number.isFinite(y) || !Number.isFinite(z)) continue;
      if (x < minX) minX = x; if (x > maxX) maxX = x;
      if (y < minY) minY = y; if (y > maxY) maxY = y;
      if (z < minZ) minZ = z; if (z > maxZ) maxZ = z;
    }
  }
  if (!Number.isFinite(minX)) {
    const hw = Math.max(1, (flat.w || 6) * 0.5), hd = Math.max(1, (flat.d || 6) * 0.5);
    minX = -hw; maxX = hw; minY = 0; maxY = Math.max(2, flat.h || 6); minZ = -hd; maxZ = hd;
  }

  const NB = 16;
  const wallBins = new Float64Array(NB);
  const spanY = Math.max(0.25, maxY - minY);
  let wallArea = 0, roofArea = 0, ceilArea = 0;
  let wxMin = Infinity, wxMax = -Infinity, wzMin = Infinity, wzMax = -Infinity;

  for (const { pt } of useParts) {
    const pos = pt.geo.attributes.position;
    const idx = pt.geo.index ? pt.geo.index.array : null;
    if (!pos) continue;
    const pa = pos.array;
    const nTri = idx ? Math.floor(idx.length / 3) : Math.floor(pos.count / 3);
    for (let ti = 0; ti < nTri; ti++) {
      const i0 = (idx ? idx[ti * 3] : ti * 3) * 3;
      const i1 = (idx ? idx[ti * 3 + 1] : ti * 3 + 1) * 3;
      const i2 = (idx ? idx[ti * 3 + 2] : ti * 3 + 2) * 3;
      const ax = pa[i0], ay = pa[i0 + 1], az = pa[i0 + 2];
      const bx = pa[i1], by = pa[i1 + 1], bz = pa[i1 + 2];
      const cx = pa[i2], cy = pa[i2 + 1], cz = pa[i2 + 2];
      const e1x = bx - ax, e1y = by - ay, e1z = bz - az;
      const e2x = cx - ax, e2y = cy - ay, e2z = cz - az;
      const nx = e1y * e2z - e1z * e2y;
      const ny = e1z * e2x - e1x * e2z;
      const nz = e1x * e2y - e1y * e2x;
      const len = Math.hypot(nx, ny, nz);
      if (!(len > 1e-6)) continue;
      const area = 0.5 * len;
      const uny = ny / len;
      const my = (ay + by + cy) / 3;
      const mx = (ax + bx + cx) / 3;
      const mz = (az + bz + cz) / 3;
      if (Math.abs(uny) < 0.48) {
        wallArea += area;
        const bi = Math.max(0, Math.min(NB - 1, Math.floor(((my - minY) / spanY) * NB)));
        wallBins[bi] += area;
        if (mx < wxMin) wxMin = mx; if (mx > wxMax) wxMax = mx;
        if (mz < wzMin) wzMin = mz; if (mz > wzMax) wzMax = mz;
      } else if (uny > 0.52 && my > minY + 1.4) {
        roofArea += area;
      } else if (uny < -0.52 && my > minY + 1.4) {
        ceilArea += area;
      }
    }
  }

  const fw = Math.max(0.5, maxX - minX);
  const fd = Math.max(0.5, maxZ - minZ);
  const fh = Math.max(0.5, maxY - minY);

  let habY0 = Math.max(minY, Math.min(0.0, maxY - 1.6));
  if (minY > 0.05) habY0 = minY;
  const maxBin = Math.max(...wallBins, 0);
  if ((access === 'pile' || (fh >= 4.2 && wallBins[0] < maxBin * 0.22)) && maxBin > 1.0) {
    for (let bi = 0; bi < NB; bi++) {
      if (wallBins[bi] >= maxBin * 0.35) {
        const candY = minY + (bi / NB) * spanY;
        if (maxY - candY >= 2.0) habY0 = Math.max(habY0, candY);
        break;
      }
    }
  }
  habY0 = Math.min(habY0, Math.max(minY, maxY - 1.5));

  const enclosed = !isNonBuilding && fh >= 1.9 && fw >= 1.6 && fd >= 1.6 && (
    (wallArea >= Math.min(6.0, (fw + fd) * 0.65) && (roofArea >= Math.min(1.8, fw * fd * 0.10) || ceilArea >= 1.2)) ||
    (fh >= 2.2 && roofArea >= fw * fd * 0.26 && wallArea >= 3.5)
  );
  const sheltered = !isNonBuilding && !enclosed && fh >= 2.0 && roofArea >= 2.5;

  const rx0 = Number.isFinite(wxMin) && (wxMax - wxMin) >= fw * 0.25 ? Math.max(minX, wxMin) : minX;
  const rx1 = Number.isFinite(wxMax) && (wxMax - wxMin) >= fw * 0.25 ? Math.min(maxX, wxMax) : maxX;
  const rz0 = Number.isFinite(wzMin) && (wzMax - wzMin) >= fd * 0.25 ? Math.max(minZ, wzMin) : minZ;
  const rz1 = Number.isFinite(wzMax) && (wzMax - wzMin) >= fd * 0.25 ? Math.min(maxZ, wzMax) : maxZ;

  const insX = Math.min(0.45, Math.max(0.05, (rx1 - rx0) * 0.14));
  const insZ = Math.min(0.45, Math.max(0.05, (rz1 - rz0) * 0.14));
  const ix0 = rx0 + insX, ix1 = Math.max(rx0 + insX, rx1 - insX);
  const iz0 = rz0 + insZ, iz1 = Math.max(rz0 + insZ, rz1 - insZ);
  const iy0 = habY0;
  const iy1 = Math.max(iy0 + 1.2, maxY - Math.min(0.55, fh * 0.08));

  const fixtures = [];
  const fObj = (ud.fixtures && !Array.isArray(ud.fixtures) && typeof ud.fixtures === 'object') ? ud.fixtures : null;
  const rawLamps = [].concat(
    Array.isArray(ud.fixtures) ? ud.fixtures : (fObj && fObj.lamps) || [],
    Array.isArray(childUd.fixtures) ? childUd.fixtures : [],
    ud.lamps || []
  );
  for (const rl of rawLamps) {
    if (!rl || fixtures.length >= 8) break;
    let lx, ly, lz, amp = 1.0, rng = 7.0, kind = 'lamp';
    if (Array.isArray(rl)) {
      lx = +rl[0]; ly = +rl[1]; lz = +rl[2];
      if (rl[3] != null) amp = +rl[3];
      if (rl[4] != null) rng = +rl[4];
      kind = rl[5] ? 'ceiling' : 'lantern';
    } else if (typeof rl === 'object') {
      const p = rl.pos || rl.at || null;
      lx = p ? +p[0] : +rl.x;
      ly = p ? +p[1] : +rl.y;
      lz = p ? +p[2] : +rl.z;
      if (rl.amp != null) amp = +rl.amp;
      if (rl.range != null || rl.rad != null) rng = +(rl.range != null ? rl.range : rl.rad);
      if (rl.kind) kind = String(rl.kind);
      else if (rl.big) { kind = 'hearth'; amp = 1.25; rng = 9.0; }
    }
    if (!Number.isFinite(lx) || !Number.isFinite(ly) || !Number.isFinite(lz)) continue;
    const cx = clampInSpan(lx, minX, maxX, 0.08);
    const cy = clampInSpan(ly, minY, maxY, 0.12);
    const cz = clampInSpan(lz, minZ, maxZ, 0.08);
    const inside = (cx >= ix0 - 0.35 && cx <= ix1 + 0.35 && cy >= iy0 + 0.15 && cy <= iy1 + 0.35 && cz >= iz0 - 0.35 && cz <= iz1 + 0.35);
    fixtures.push({
      pos: [r3(cx), r3(cy), r3(cz)],
      kind,
      amp: r3(Math.max(0.35, Math.min(2.5, Number.isFinite(amp) ? amp : 1.0))),
      range: r3(Math.max(4.0, Math.min(42.0, Number.isFinite(rng) ? rng : 7.5))),
      interior: inside
    });
  }

  const habH = Math.max(1.4, iy1 - iy0);
  const storeyStep = fh > 32 ? 4.2 : 3.2;
  const storeys = enclosed ? Math.max(1, Math.round(habH / storeyStep)) : (sheltered ? 1 : 0);

  const hasInteriorFixture = fixtures.some(f => f.interior);
  if ((enclosed || sheltered) && !hasInteriorFixture) {
    const iw = Math.max(0.4, ix1 - ix0);
    const id = Math.max(0.4, iz1 - iz0);
    const nLevels = Math.max(1, Math.min(3, storeys));
    const nx = iw > 13.0 ? 2 : 1;
    const nz = (id > 13.0 && nx * 2 <= 4) ? 2 : 1;
    const baseRange = Math.max(5.0, Math.min(fh > 45 ? 46.0 : 22.0, Math.hypot(iw / nx, id / nz) * 0.92 + 3.0));
    const kind = fh < 3.4 ? 'hearth' : 'ceiling';
    for (let lv = 0; lv < nLevels && fixtures.length < 6; lv++) {
      const bandH = habH / nLevels;
      const fracY = kind === 'hearth' ? 0.42 : 0.68;
      const fy = clampInSpan(iy0 + (lv + fracY) * bandH, minY, maxY, 0.15);
      const curNx = lv === 0 ? nx : 1;
      const curNz = lv === 0 ? nz : 1;
      for (let gx = 0; gx < curNx && fixtures.length < 6; gx++) {
        for (let gz = 0; gz < curNz && fixtures.length < 6; gz++) {
          const fx = clampInSpan(ix0 + ((gx + 0.5) / curNx) * iw, minX, maxX, 0.1);
          const fz = clampInSpan(iz0 + ((gz + 0.5) / curNz) * id, minZ, maxZ, 0.1);
          fixtures.push({
            pos: [r3(fx), r3(fy), r3(fz)],
            kind,
            amp: lv === 0 ? 1.0 : 0.85,
            range: r3(baseRange),
            interior: true
          });
        }
      }
    }
  }

  const portals = [];
  const rawDoors = [].concat(Array.isArray(ud.doors) ? ud.doors : [], (fObj && fObj.doors) || []);
  for (const rd of rawDoors) {
    if (!rd || portals.length >= 96) break;
    const at = rd.at || rd.pos || null;
    const dx = at ? +at[0] : (rd.x != null ? +rd.x : NaN);
    const dy = at ? +at[1] : (rd.y != null ? +rd.y : habY0);
    const dz = at ? +at[2] : (rd.z != null ? +rd.z : NaN);
    if (!Number.isFinite(dx) || !Number.isFinite(dz)) continue;
    const yaw = Number.isFinite(+rd.yaw) ? +rd.yaw : (Number.isFinite(+rd.rot) ? +rd.rot : 0);
    const w = +(rd.w || 1.2);
    const h = +(rd.h || (kitMeta && kitMeta.defaultDoorH) || 2.2);
    const sign = rd.sign != null ? +rd.sign : 1;
    const ux = Math.cos(yaw), uz = -Math.sin(yaw), hs = sign < 0 ? 1 : -1;
    const px = r3(clampInSpan(dx, minX - 1.5, maxX + 1.5, 0));
    const py = r3(clampInSpan(dy, minY - 0.5, maxY, 0.02));
    const pz = r3(clampInSpan(dz, minZ - 1.5, maxZ + 1.5, 0));
    const hg = (Array.isArray(rd.hinge) && rd.hinge.length >= 3)
      ? [r3(+rd.hinge[0]), r3(+rd.hinge[1]), r3(+rd.hinge[2])]
      : [r3(px + hs * ux * (w * 0.5)), py, r3(pz + hs * uz * (w * 0.5))];
    portals.push({
      id: rd.id ? String(rd.id) : (key + '.d' + portals.length),
      pos: [px, py, pz],
      hinge: hg,
      yaw: r3(yaw),
      sign,
      w: r3(w),
      h: r3(h),
      t: r3(+(rd.t || 0.07)),
      doorKind: String(rd.doorKind || rd.kind || 'swing'),
      pair: rd.pair != null ? !!rd.pair : (w >= 1.85),
      style: rd.style ? String(rd.style) : null,
      archway: !!(rd.archway || (kitMeta && kitMeta.archway_only_doors)),
      explicit: !!rd.explicit,
      ...(rd.locked ? { locked: true } : {}),
      kind: 'door'
    });
  }
  const rawWins = [].concat(Array.isArray(ud.windows) ? ud.windows : [], (fObj && fObj.windows) || []);
  let winCount = 0;
  for (const rw of rawWins) {
    if (!rw || winCount >= 24 || portals.length >= 120) break;
    winCount++;
    const wx = Array.isArray(rw) ? +rw[0] : +rw.x;
    const wy = Array.isArray(rw) ? +rw[1] : +rw.y;
    const wz = Array.isArray(rw) ? +rw[2] : +rw.z;
    if (!Number.isFinite(wx) || !Number.isFinite(wy) || !Number.isFinite(wz)) continue;
    portals.push({
      pos: [r3(clampInSpan(wx, minX, maxX, 0)), r3(clampInSpan(wy, minY, maxY, 0.1)), r3(clampInSpan(wz, minZ, maxZ, 0))],
      yaw: 0,
      w: 1.0,
      h: 1.2,
      kind: 'window'
    });
  }
  if (!isNonBuilding && enclosed && !portals.some(p => p.kind === 'door')) {
    portals.unshift({
      pos: [r3((ix0 + ix1) * 0.5), r3(habY0), r3(maxZ)],
      yaw: 0,
      w: 1.3,
      h: r3((kitMeta && kitMeta.defaultDoorH) || 2.2),
      archway: true,
      kind: 'door'
    });
  }

  return {
    enclosed,
    sheltered,
    storeys,
    habY0: r3(habY0),
    bounds: [r3(minX), r3(minY), r3(minZ), r3(maxX), r3(maxY), r3(maxZ)],
    interiorBox: [r3(ix0), r3(iy0), r3(iz0), r3(ix1), r3(iy1), r3(iz1)],
    fixtures,
    portals,
    fountains: Array.isArray(ud.fountains) ? ud.fountains : [],
    flues: Array.isArray(ud.flues) ? ud.flues : (Array.isArray(childUd.flues) ? childUd.flues : [])
  };
}

function extractAndCleanFountains(THREE, key, g, flat, packKey, pInfo, matCache, packFamilies) {
  const ud = (g && g.userData) || {};
  const fam = String((pInfo && pInfo.family) || '');
  const out = [];
  const rawF = Array.isArray(ud.fountains) ? ud.fountains : [];
  for (const rf of rawF) {
    if (!rf) continue;
    const p = Array.isArray(rf.pos) ? rf.pos : (Array.isArray(rf.at) ? rf.at : null);
    const fx = p ? +p[0] : +rf.x;
    const fy = p ? +p[1] : +rf.y;
    const fz = p ? +p[2] : +rf.z;
    if (!Number.isFinite(fx) || !Number.isFinite(fy) || !Number.isFinite(fz)) continue;
    const fr = Math.max(0.45, Math.min(18.0, +(rf.r || 1.8)));
    const jetH = Math.max(0.55, Math.min(9.0, +(rf.jetH || fr * 0.95)));
    const spoutY = Number.isFinite(+rf.spoutY) ? +rf.spoutY : (fy + jetH * 0.48);
    const bowlR = Number.isFinite(+rf.bowlR) ? +rf.bowlR : 0.0;
    const bowlY = Number.isFinite(+rf.bowlY) ? +rf.bowlY : (spoutY - 0.08);
    const shape = String(rf.shape || 'oct');
    const sides = rf.sides != null ? (rf.sides | 0) : (shape === 'oct' ? 8 : (shape === 'rect' ? 4 : 20));
    const fw = Number.isFinite(+rf.w) ? +rf.w : fr * 2.0;
    const fd = Number.isFinite(+rf.d) ? +rf.d : fr * 2.0;
    out.push({
      pos: [r3(fx), r3(fy), r3(fz)],
      r: r3(fr),
      jetH: r3(jetH),
      spoutY: r3(spoutY),
      bowlR: r3(bowlR),
      bowlY: r3(bowlY),
      shape,
      sides,
      w: r3(fw),
      d: r3(fd),
      hasJet: rf.hasJet !== false
    });
  }

  // Auto-detect courtyard/plaza fountains on pieces named fountain/shadirvan across all kits
  if (out.length === 0 && /fountain|shadirvan/i.test(key + ' ' + fam)) {
    for (const pt of flat.parts) {
      const cm = cleanMaterial(THREE, pt.mat, packKey, matCache, packFamilies, false);
      const mfam = String((cm.userData && cm.userData.fam) || '').replace(/^(?:mp\.|av\.|tr\.|transit:)/, '');
      if (!/^(water|xOctW|xWaterB|vWater|izWater|tbWater|pyWater)$/i.test(mfam)) continue;
      const pos = pt.geo.attributes.position;
      const idx = pt.geo.index ? pt.geo.index.array : null;
      if (!pos) continue;
      const pa = pos.array;
      const nTri = idx ? Math.floor(idx.length / 3) : Math.floor(pos.count / 3);
      let wx0 = Infinity, wz0 = Infinity, wx1 = -Infinity, wz1 = -Infinity, wy = -Infinity, hitW = false;
      for (let ti = 0; ti < nTri; ti++) {
        const i0 = (idx ? idx[ti * 3] : ti * 3) * 3;
        const i1 = (idx ? idx[ti * 3 + 1] : ti * 3 + 1) * 3;
        const i2 = (idx ? idx[ti * 3 + 2] : ti * 3 + 2) * 3;
        const ax = pa[i0], ay = pa[i0 + 1], az = pa[i0 + 2];
        const bx = pa[i1], by = pa[i1 + 1], bz = pa[i1 + 2];
        const cx = pa[i2], cy = pa[i2 + 1], cz = pa[i2 + 2];
        const ny = (bz - az) * (cx - ax) - (bx - ax) * (cz - az);
        const l = Math.hypot((by - ay) * (cz - az) - (bz - az) * (cy - ay), ny, (bx - ax) * (cy - ay) - (by - ay) * (cx - ax));
        if (l > 1e-6 && (ny / l) > 0.85) {
          hitW = true;
          for (const [vx, vy, vz] of [[ax, ay, az], [bx, by, bz], [cx, cy, cz]]) {
            if (vx < wx0) wx0 = vx; if (vx > wx1) wx1 = vx;
            if (vz < wz0) wz0 = vz; if (vz > wz1) wz1 = vz;
            if (vy > wy) wy = vy;
          }
        }
      }
      if (hitW) {
        const fw = wx1 - wx0, fd = wz1 - wz0;
        const fr = 0.5 * Math.min(fw, fd);
        if (fr >= 0.45 && fr <= 9.5) {
          const isRect = Math.abs(fw - fd) > fr * 0.35;
          const jetH = Math.max(1.15, Math.min(3.8, fr * 1.05));
          out.push({
            pos: [r3(0.5 * (wx0 + wx1)), r3(wy), r3(0.5 * (wz0 + wz1))],
            r: r3(fr),
            jetH: r3(jetH),
            spoutY: r3(wy + Math.min(1.15, jetH * 0.48)),
            bowlR: 0,
            bowlY: r3(wy + 0.4),
            shape: isRect ? 'rect' : 'circle',
            sides: isRect ? 4 : 20,
            w: r3(fw),
            d: r3(fd),
            hasJet: true
          });
        }
      }
    }
  }

  // Strip flat static water caps inside active fountain basins so KratorKitFountains renders live core/water waves cleanly
  if (out.length > 0) {
    const keptParts = [];
    let sumTris = 0;
    for (const pt of flat.parts) {
      const cm = cleanMaterial(THREE, pt.mat, packKey, matCache, packFamilies, false);
      const mfam = String((cm.userData && cm.userData.fam) || '').replace(/^(?:mp\.|av\.|tr\.|transit:)/, '');
      const pos = pt.geo.attributes.position;
      const idx = pt.geo.index ? pt.geo.index.array : null;
      if (/^(water|xOctW|xWaterB|vWater|izWater|tbWater|pyWater)$/i.test(mfam) && pos && idx) {
        const pa = pos.array;
        const nTri = Math.floor(idx.length / 3);
        const keptIdx = [];
        for (let ti = 0; ti < nTri; ti++) {
          const a = idx[ti * 3], b = idx[ti * 3 + 1], c = idx[ti * 3 + 2];
          const ax = pa[a * 3], ay = pa[a * 3 + 1], az = pa[a * 3 + 2];
          const bx = pa[b * 3], by = pa[b * 3 + 1], bz = pa[b * 3 + 2];
          const cx = pa[c * 3], cy = pa[c * 3 + 1], cz = pa[c * 3 + 2];
          const ny = (bz - az) * (cx - ax) - (bx - ax) * (cz - az);
          const l = Math.hypot((by - ay) * (cz - az) - (bz - az) * (cy - ay), ny, (bx - ax) * (cy - ay) - (by - ay) * (cx - ax));
          const mx = (ax + bx + cx) / 3, my = (ay + by + cy) / 3, mz = (az + bz + cz) / 3;
          let inBasin = false;
          if (l > 1e-6 && Math.abs(ny / l) > 0.80) {
            for (const f of out) {
              const rad = Math.max(f.r, (f.w || 0) * 0.5, (f.d || 0) * 0.5) + 0.35;
              if (Math.hypot(mx - f.pos[0], mz - f.pos[2]) <= rad && Math.abs(my - f.pos[1]) <= 0.45) {
                inBasin = true;
                break;
              }
            }
          }
          if (!inBasin) keptIdx.push(a, b, c);
        }
        if (keptIdx.length >= 3) {
          const NewArr = pos.count > 65535 ? Uint32Array : Uint16Array;
          pt.geo.setIndex(new THREE.BufferAttribute(new NewArr(keptIdx), 1));
          pt.tris = keptIdx.length / 3;
          keptParts.push(pt);
          sumTris += pt.tris;
        }
      } else {
        keptParts.push(pt);
        sumTris += pt.tris;
      }
    }
    flat.parts = keptParts;
    flat.tris = sumTris;
  }

  if (g && g.userData) g.userData.fountains = out;
  return out;
}

function punchUpGodotSurface(THREE, geo, sortedIndex, cmat) {
  const mud = (cmat && cmat.userData) || {};
  const posAttr = geo.attributes.position;
  const norAttr = geo.attributes.normal;
  if (!posAttr || !norAttr || posAttr.count < 3 || posAttr.count !== norAttr.count) return cmat;

  const nVert = posAttr.count;
  const pos = posAttr.array;
  const norm = new Float32Array(norAttr.array);
  const idx = sortedIndex;
  const nTri = Math.floor(idx.length / 3);
  if (nTri <= 0 || nVert >= 16777215) return cmat;

  // Normalize all incoming normals first so glTF 2.0 accessors & tangent frames are strictly unit-length
  for (let vi = 0; vi < nVert; vi++) {
    const o = vi * 3;
    let nx = norm[o], ny = norm[o + 1], nz = norm[o + 2];
    const nl = Math.hypot(nx, ny, nz);
    if (nl > 1e-6) { norm[o] = nx / nl; norm[o + 1] = ny / nl; norm[o + 2] = nz / nl; }
    else { norm[o] = 0; norm[o + 1] = 1; norm[o + 2] = 0; }
  }

  // Quantize positions (2 mm grid) using collision-free string Map + safe-integer edge keys (< 2^48)
  const p0x = pos[0], p0y = pos[1], p0z = pos[2];
  const qMap = new Map();
  const qPos = [];
  const qv = new Int32Array(nVert);
  for (let vi = 0; vi < nVert; vi++) {
    const o = vi * 3;
    const x = pos[o], y = pos[o + 1], z = pos[o + 2];
    const k = Math.round((x - p0x) * 500) + '|' + Math.round((y - p0y) * 500) + '|' + Math.round((z - p0z) * 500);
    let qid = qMap.get(k);
    if (qid === undefined) {
      qid = qPos.length / 3;
      qMap.set(k, qid);
      qPos.push(x, y, z);
    }
    qv[vi] = qid;
  }
  const eKey = (a, b) => (a < b ? a * 16777216 + b : b * 16777216 + a);
  const ufFind = (uf, x) => {
    let r = x;
    while (uf[r] !== r) r = uf[r];
    let c = x;
    while (c !== r) { const nx = uf[c]; uf[c] = r; c = nx; }
    return r;
  };

  // 1) Gentle curved-surface normal welding (dot >= 0.91 => <= 24.5 deg dihedral: smooths >=15-seg drums, domes,
  //    lathe columns, hull strakes & archivolts while keeping hex/oct/12-gon & 90 deg architectural creases sharp)
  if (!mud.glass && !mud.emissive && !mud.nonStructural) {
    const fNorm = new Float32Array(nTri * 3);
    const fArea = new Float32Array(nTri);
    const sUf = new Int32Array(nTri);
    const sEdge = new Map();
    const curvedRoot = new Uint8Array(nTri);
    for (let t = 0; t < nTri; t++) {
      sUf[t] = t;
      const i0 = idx[t * 3] * 3, i1 = idx[t * 3 + 1] * 3, i2 = idx[t * 3 + 2] * 3;
      const e1x = pos[i1] - pos[i0], e1y = pos[i1 + 1] - pos[i0 + 1], e1z = pos[i1 + 2] - pos[i0 + 2];
      const e2x = pos[i2] - pos[i0], e2y = pos[i2 + 1] - pos[i0 + 1], e2z = pos[i2 + 2] - pos[i0 + 2];
      const cx = e1y * e2z - e1z * e2y, cy = e1z * e2x - e1x * e2z, cz = e1x * e2y - e1y * e2x;
      const fl = Math.hypot(cx, cy, cz);
      if (!(fl > 1e-8)) continue;
      const ux = cx / fl, uy = cy / fl, uz = cz / fl;
      fNorm[t * 3] = ux; fNorm[t * 3 + 1] = uy; fNorm[t * 3 + 2] = uz;
      fArea[t] = fl;
      const q0 = qv[idx[t * 3]], q1 = qv[idx[t * 3 + 1]], q2 = qv[idx[t * 3 + 2]];
      for (const [qa, qb] of [[q0, q1], [q1, q2], [q2, q0]]) {
        if (qa === qb) continue;
        const ek = eKey(qa, qb);
        const prev = sEdge.get(ek);
        if (prev !== undefined) {
          const d = fNorm[prev * 3] * ux + fNorm[prev * 3 + 1] * uy + fNorm[prev * 3 + 2] * uz;
          if (d >= 0.91) {
            const ra = ufFind(sUf, prev), rb = ufFind(sUf, t);
            if (ra !== rb) sUf[rb] = ra;
            if (d < 0.9985) { curvedRoot[ra] = 1; curvedRoot[prev] = 1; curvedRoot[t] = 1; }
          }
        } else {
          sEdge.set(ek, t);
        }
      }
    }
    for (let t = 0; t < nTri; t++) {
      if (curvedRoot[t]) curvedRoot[ufFind(sUf, t)] = 1;
    }
    const smoothAcc = new Map();
    let anyCurved = false;
    for (let t = 0; t < nTri; t++) {
      const r = ufFind(sUf, t);
      if (!curvedRoot[r] || !(fArea[t] > 0)) continue;
      anyCurved = true;
      const wx = fNorm[t * 3] * fArea[t], wy = fNorm[t * 3 + 1] * fArea[t], wz = fNorm[t * 3 + 2] * fArea[t];
      for (let k = 0; k < 3; k++) {
        const vi = idx[t * 3 + k];
        const sk = r * 16777216 + qv[vi];
        let acc = smoothAcc.get(sk);
        if (!acc) { acc = [0, 0, 0]; smoothAcc.set(sk, acc); }
        acc[0] += wx; acc[1] += wy; acc[2] += wz;
      }
    }
    if (anyCurved) {
      for (let t = 0; t < nTri; t++) {
        const r = ufFind(sUf, t);
        if (!curvedRoot[r]) continue;
        for (let k = 0; k < 3; k++) {
          const vi = idx[t * 3 + k];
          const acc = smoothAcc.get(r * 16777216 + qv[vi]);
          if (!acc) continue;
          const al = Math.hypot(acc[0], acc[1], acc[2]);
          if (al > 1e-6) {
            norm[vi * 3] = acc[0] / al;
            norm[vi * 3 + 1] = acc[1] / al;
            norm[vi * 3 + 2] = acc[2] / al;
          }
        }
      }
    }
  }
  geo.setAttribute('normal', new THREE.BufferAttribute(norm, 3));

  // 2) Synthesize 1:1 world-metre box UVs when opaque surface has missing or all-zero UVs (unlocks M9 detail normals!)
  if (!mud.glass && !mud.emissive) {
    let uvAttr = geo.attributes.uv;
    let hasNonZeroUV = false;
    if (uvAttr && uvAttr.count === nVert) {
      const ua = uvAttr.array;
      for (let i = 0; i < ua.length; i++) {
        if (Math.abs(ua[i]) > 1e-5) { hasNonZeroUV = true; break; }
      }
    }
    if (hasNonZeroUV && mud.uvMetres) {
      // KCITY.flattenProto bakes Three.js flipY=true world-metre UVs (+v up);
      // Godot keeps flip_v=false on uvMetres surfaces (expecting v = -y like synUV below), so negate v into glTF top-down space.
      const ua = uvAttr.array;
      const flipUV = new Float32Array(nVert * 2);
      for (let vi = 0; vi < nVert; vi++) {
        flipUV[vi * 2] = ua[vi * 2];
        flipUV[vi * 2 + 1] = -ua[vi * 2 + 1];
      }
      geo.setAttribute('uv', new THREE.BufferAttribute(flipUV, 2));
    } else if (!hasNonZeroUV) {
      const synUV = new Float32Array(nVert * 2);
      for (let vi = 0; vi < nVert; vi++) {
        const vx = pos[vi * 3], vy = pos[vi * 3 + 1], vz = pos[vi * 3 + 2];
        const ax = Math.abs(norm[vi * 3]), ay = Math.abs(norm[vi * 3 + 1]), az = Math.abs(norm[vi * 3 + 2]);
        if (ay >= ax && ay >= az) { synUV[vi * 2] = vx; synUV[vi * 2 + 1] = vz; }
        else if (ax >= az) { synUV[vi * 2] = vz; synUV[vi * 2 + 1] = -vy; }
        else { synUV[vi * 2] = vx; synUV[vi * 2 + 1] = -vy; }
      }
      geo.setAttribute('uv', new THREE.BufferAttribute(synUV, 2));
      if (!mud.uvMetres) {
        if (!cmat._uvMetresClone) {
          const cl = cmat.clone();
          cl.userData = Object.assign({}, mud, { uvMetres: true });
          cmat._uvMetresClone = cl;
        }
        cmat = cmat._uvMetresClone;
      }
    }
  }

  // 3) Pre-bake UV2 (TEXCOORD_1) procedural architectural edge-bevel coordinates on flat faces (zero triangle bloat!)
  if (!mud.glass && !mud.emissive && !mud.nonStructural && !geo.attributes.uv2) {
    const triFlat = new Uint8Array(nTri);
    const triN = new Float32Array(nTri * 3);
    const uf = new Int32Array(nTri);
    const edgeFirst = new Map();
    let anyFlat = false;
    for (let t = 0; t < nTri; t++) {
      uf[t] = t;
      const i0 = idx[t * 3], i1 = idx[t * 3 + 1], i2 = idx[t * 3 + 2];
      const n0x = norm[i0 * 3], n0y = norm[i0 * 3 + 1], n0z = norm[i0 * 3 + 2];
      const n1x = norm[i1 * 3], n1y = norm[i1 * 3 + 1], n1z = norm[i1 * 3 + 2];
      const n2x = norm[i2 * 3], n2y = norm[i2 * 3 + 1], n2z = norm[i2 * 3 + 2];
      if ((n0x * n1x + n0y * n1y + n0z * n1z) < 0.992 ||
          (n1x * n2x + n1y * n2y + n1z * n2z) < 0.992 ||
          (n0x * n2x + n0y * n2y + n0z * n2z) < 0.992) continue;
      let fnx = n0x + n1x + n2x, fny = n0y + n1y + n2y, fnz = n0z + n1z + n2z;
      const fl = Math.hypot(fnx, fny, fnz);
      if (!(fl > 0.5)) continue;
      fnx /= fl; fny /= fl; fnz /= fl;
      triFlat[t] = 1;
      anyFlat = true;
      triN[t * 3] = fnx; triN[t * 3 + 1] = fny; triN[t * 3 + 2] = fnz;
      const q0 = qv[i0], q1 = qv[i1], q2 = qv[i2];
      for (const [qa, qb] of [[q0, q1], [q1, q2], [q2, q0]]) {
        if (qa === qb) continue;
        const ek = eKey(qa, qb);
        const pt = edgeFirst.get(ek);
        if (pt !== undefined) {
          if ((triN[pt * 3] * fnx + triN[pt * 3 + 1] * fny + triN[pt * 3 + 2] * fnz) > 0.94) {
            const ra = ufFind(uf, pt), rb = ufFind(uf, t);
            if (ra !== rb) uf[rb] = ra;
          }
        } else {
          edgeFirst.set(ek, t);
        }
      }
    }
    if (anyFlat) {
      const patches = new Map();
      for (let t = 0; t < nTri; t++) {
        if (!triFlat[t]) continue;
        const r = ufFind(uf, t);
        let pd = patches.get(r);
        if (!pd) {
          pd = { nx: triN[t * 3], ny: triN[t * 3 + 1], nz: triN[t * 3 + 2], vSet: new Set(), qSet: new Set(), edges: new Map() };
          patches.set(r, pd);
        }
        const i0 = idx[t * 3], i1 = idx[t * 3 + 1], i2 = idx[t * 3 + 2];
        pd.vSet.add(i0); pd.vSet.add(i1); pd.vSet.add(i2);
        const q0 = qv[i0], q1 = qv[i1], q2 = qv[i2];
        pd.qSet.add(q0); pd.qSet.add(q1); pd.qSet.add(q2);
        for (const [qa, qb] of [[q0, q1], [q1, q2], [q2, q0]]) {
          if (qa === qb) continue;
          const ek = eKey(qa, qb);
          pd.edges.set(ek, (pd.edges.get(ek) || 0) + 1);
        }
      }
      const uv2 = new Float32Array(nVert * 2);
      let wroteAny = false;
      for (const pd of patches.values()) {
        if (pd.qSet.size < 3) continue;
        const npx = pd.nx, npy = pd.ny, npz = pd.nz;
        let bx = 0, by = 0, bz = 0, bestSq = 0;
        for (const [ek, cnt] of pd.edges.entries()) {
          if (cnt !== 1) continue;
          const ea = Math.floor(ek / 16777216), eb = ek % 16777216;
          let dx = qPos[eb * 3] - qPos[ea * 3];
          let dy = qPos[eb * 3 + 1] - qPos[ea * 3 + 1];
          let dz = qPos[eb * 3 + 2] - qPos[ea * 3 + 2];
          const dp = dx * npx + dy * npy + dz * npz;
          dx -= npx * dp; dy -= npy * dp; dz -= npz * dp;
          const lsq = dx * dx + dy * dy + dz * dz;
          if (lsq > bestSq) { bestSq = lsq; bx = dx; by = dy; bz = dz; }
        }
        if (bestSq < 1e-6) {
          const rx = Math.abs(npy) < 0.9 ? 0 : 1, ry = Math.abs(npy) < 0.9 ? 1 : 0, rz = 0;
          bx = ry * npz - rz * npy; by = rz * npx - rx * npz; bz = rx * npy - ry * npx;
          bestSq = bx * bx + by * by + bz * bz;
        }
        if (bestSq < 1e-6) continue;
        const bl = Math.sqrt(bestSq);
        const t1x = bx / bl, t1y = by / bl, t1z = bz / bl;
        let t2x = npy * t1z - npz * t1y, t2y = npz * t1x - npx * t1z, t2z = npx * t1y - npy * t1x;
        const t2l = Math.hypot(t2x, t2y, t2z) || 1;
        t2x /= t2l; t2y /= t2l; t2z /= t2l;

        let mappedQuad = false;
        if (pd.qSet.size === 4) {
          const ql = [];
          for (const qk of pd.qSet) {
            const qx = qPos[qk * 3], qy = qPos[qk * 3 + 1], qz = qPos[qk * 3 + 2];
            ql.push({ q: qk, x: qx * t1x + qy * t1y + qz * t1z, y: qx * t2x + qy * t2y + qz * t2z });
          }
          ql.sort((a, b) => a.y - b.y);
          let b0 = ql[0], b1 = ql[1], u0 = ql[2], u1 = ql[3];
          if (b0.x > b1.x) { const t = b0; b0 = b1; b1 = t; }
          if (u0.x > u1.x) { const t = u0; u0 = u1; u1 = t; }
          const bw = b1.x - b0.x, uw = u1.x - u0.x;
          const maxW = Math.max(bw, uw), minW = Math.min(bw, uw);
          const hSpan = 0.5 * (u0.y + u1.y) - 0.5 * (b0.y + b1.y);
          if (maxW > 0.02 && hSpan > 0.02 && minW >= 0.14 * maxW) {
            const qm = new Map([[b0.q, [-1, -1]], [b1.q, [1, -1]], [u0.q, [-1, 1]], [u1.q, [1, 1]]]);
            for (const vi of pd.vSet) {
              const uv = qm.get(qv[vi]);
              if (uv) { uv2[vi * 2] = uv[0]; uv2[vi * 2 + 1] = uv[1]; wroteAny = true; }
            }
            mappedQuad = true;
          }
        }
        if (!mappedQuad) {
          let x0 = Infinity, x1 = -Infinity, y0 = Infinity, y1 = -Infinity;
          for (const qk of pd.qSet) {
            const qx = qPos[qk * 3], qy = qPos[qk * 3 + 1], qz = qPos[qk * 3 + 2];
            const px = qx * t1x + qy * t1y + qz * t1z;
            const py = qx * t2x + qy * t2y + qz * t2z;
            if (px < x0) x0 = px; if (px > x1) x1 = px;
            if (py < y0) y0 = py; if (py > y1) y1 = py;
          }
          const sx = x1 - x0, sy = y1 - y0;
          if (sx > 0.02 && sy > 0.02) {
            for (const vi of pd.vSet) {
              const vx = pos[vi * 3], vy = pos[vi * 3 + 1], vz = pos[vi * 3 + 2];
              const u = Math.max(-1, Math.min(1, -1 + 2 * ((vx * t1x + vy * t1y + vz * t1z) - x0) / sx));
              const v = Math.max(-1, Math.min(1, -1 + 2 * ((vx * t2x + vy * t2y + vz * t2z) - y0) / sy));
              uv2[vi * 2] = u; uv2[vi * 2 + 1] = v;
              wroteAny = true;
            }
          }
        }
      }
      if (wroteAny) geo.setAttribute('uv2', new THREE.BufferAttribute(uv2, 2));
    }
  }

  // 4) Bake orthogonal MikkTSpace-compatible glTF TANGENT (VEC4) so Godot M10 mesh_tangents normal maps never 2x2 step
  const uvFinal = geo.attributes.uv;
  if (!mud.glass && !mud.emissive && uvFinal && uvFinal.count === nVert) {
    const ua = uvFinal.array;
    const tan1 = new Float32Array(nVert * 3);
    const tan2 = new Float32Array(nVert * 3);
    for (let t = 0; t < nTri; t++) {
      const i0 = idx[t * 3], i1 = idx[t * 3 + 1], i2 = idx[t * 3 + 2];
      const x1 = pos[i1 * 3] - pos[i0 * 3], y1 = pos[i1 * 3 + 1] - pos[i0 * 3 + 1], z1 = pos[i1 * 3 + 2] - pos[i0 * 3 + 2];
      const x2 = pos[i2 * 3] - pos[i0 * 3], y2 = pos[i2 * 3 + 1] - pos[i0 * 3 + 1], z2 = pos[i2 * 3 + 2] - pos[i0 * 3 + 2];
      const s1 = ua[i1 * 2] - ua[i0 * 2], t1 = ua[i1 * 2 + 1] - ua[i0 * 2 + 1];
      const s2 = ua[i2 * 2] - ua[i0 * 2], t2 = ua[i2 * 2 + 1] - ua[i0 * 2 + 1];
      const denom = s1 * t2 - s2 * t1;
      if (Math.abs(denom) < 1e-8) continue;
      const r = 1.0 / denom;
      const sx = (t2 * x1 - t1 * x2) * r, sy = (t2 * y1 - t1 * y2) * r, sz = (t2 * z1 - t1 * z2) * r;
      const tx = (s1 * x2 - s2 * x1) * r, ty = (s1 * y2 - s2 * y1) * r, tz = (s1 * z2 - s2 * z1) * r;
      for (const vi of [i0, i1, i2]) {
        tan1[vi * 3] += sx; tan1[vi * 3 + 1] += sy; tan1[vi * 3 + 2] += sz;
        tan2[vi * 3] += tx; tan2[vi * 3 + 1] += ty; tan2[vi * 3 + 2] += tz;
      }
    }
    const tangents = new Float32Array(nVert * 4);
    for (let vi = 0; vi < nVert; vi++) {
      const nx = norm[vi * 3], ny = norm[vi * 3 + 1], nz = norm[vi * 3 + 2];
      let tx = tan1[vi * 3], ty = tan1[vi * 3 + 1], tz = tan1[vi * 3 + 2];
      const ndt = nx * tx + ny * ty + nz * tz;
      tx -= nx * ndt; ty -= ny * ndt; tz -= nz * ndt;
      let tl = Math.hypot(tx, ty, tz);
      let tw = 1.0;
      if (tl > 1e-5) {
        tx /= tl; ty /= tl; tz /= tl;
        const cx = ny * tz - nz * ty, cy = nz * tx - nx * tz, cz = nx * ty - ny * tx;
        tw = (cx * tan2[vi * 3] + cy * tan2[vi * 3 + 1] + cz * tan2[vi * 3 + 2]) < 0.0 ? -1.0 : 1.0;
      } else {
        const ux = Math.abs(ny) < 0.9 ? 0.0 : 1.0, uy = Math.abs(ny) < 0.9 ? 1.0 : 0.0;
        tx = uy * nz; ty = -ux * nz; tz = ux * ny - uy * nx;
        tl = Math.hypot(tx, ty, tz) || 1.0;
        tx /= tl; ty /= tl; tz /= tl;
      }
      tangents[vi * 4] = tx;
      tangents[vi * 4 + 1] = ty;
      tangents[vi * 4 + 2] = tz;
      tangents[vi * 4 + 3] = tw;
    }
    geo.setAttribute('tangent', new THREE.BufferAttribute(tangents, 4));
  }
  return cmat;
}

async function run() {
  const THREE = sandbox.THREE;
  const KCITY = sandbox.KCITY;
  const results = {};

  for (const item of cfg.items) {
    vm.runInContext(fs.readFileSync(item.bundleFile, 'utf8'), sandbox, { filename: item.id + '.bundle.js' });
    const api = sandbox.KRATOR_KITS.getLoaded(item.id);
    if (!api) throw new Error(item.id + ': failed to register on KRATOR_KITS');
    if (typeof api.bind === 'function') {
      try {
        api.bind({
          mode: 'lib',
          ANCIENT_TILES: {},
          bindMat: function (_b, M) {
            Object.keys(M || {}).forEach(function (fk) {
              if (M[fk] && M[fk].userData && !M[fk].userData.fam) M[fk].userData.fam = fk;
            });
            return {};
          }
        });
      } catch (_e) {}
    }
    const kitMeta = Object.assign({}, manifest.kits[item.id] || {}, {
      no_void_synth: !!item.noVoidSynth,
      archway_only_doors: !!item.archwayOnlyDoors
    });
    const packKey = kitMeta ? kitMeta.pack : null;
    const packFamilies = item.packJson && fs.existsSync(item.packJson)
      ? (JSON.parse(fs.readFileSync(item.packJson, 'utf8')).families || {})
      : {};

    const root = new THREE.Group();
    root.name = 'kit_' + item.id;
    root.userData = {
      format: 'krator-kit-library',
      version: 1,
      kitId: item.id,
      pack: packKey,
      convention: 'metres, +Y up, x east, z south (glTF)'
    };

    const matCache = new Map();
    const order = (kitMeta && kitMeta.order) || Object.keys(api.dims() || {});   // a kit not yet in kits-manifest.json (yuni-sites) has no order
    const keys00 = cfg.onlyKeys && cfg.onlyKeys.length ? order.filter(k => cfg.onlyKeys.indexOf(k) >= 0) : order;
    // a modular def's option entries (kits/xanadu/mod-menu.json: <key>~<tag>, built as api.proto(key, v, opts)) follow their def
    const modOpt = item.modOptions || {};
    // menu_only (the halls' packs: core/hall/tools/godot_halls.py): the menu's entries alone, not their defs' own variants
    const keys0 = [].concat(...keys00.map(k => (item.menuOnly ? [] : [k]).concat(Object.keys(modOpt).filter(q => modOpt[q].base === k))));
    const keys = cfg.maxPieces > 0 ? keys0.slice(0, cfg.maxPieces) : keys0;
    const variants = Math.max(1, cfg.variants || 1);
    const pieceMeta = {};
    let builtProtos = 0, totalTris = 0;

    for (const key of keys) {
      const opt = modOpt[key] || null;
      const pInfo = kitMeta && kitMeta.pieces ? kitMeta.pieces[opt ? opt.base : key] : null;
      const isModPiece = /(?:^|[_-])mod(?:[_-]|$)|catacomb/i.test(key) || /modular/i.test(String((pInfo && pInfo.family) || ''));
      const nv = opt ? opt.n : isModPiece ? Math.max(variants, item.modVariants || 6) : Math.min(variants, (pInfo && pInfo.variants) || 1);
      for (let v = 0; v < nv; v++) {
        const g = opt ? api.proto(opt.base, v, opt.opts) : api.proto(key, v);
        if (!g) continue;
        if (opt) g.name = key + '#' + v;   // its own name: the flattener caches by the proto's name
        const hiddenDoorMeshes = [];
        g.traverse(o => {
          if (!o.isMesh || o.visible === false) return;
          const kdef = (o.userData && o.userData.kdef) ? String(o.userData.kdef) : '';
          const onm = String(o.name || '');
          if ((o.userData && o.userData.doorLeaves) || /^vDoor(Leaf|Glass|Hw)/.test(kdef) || /^vDoor(Leaf|Glass|Hw)|^door leaves|^door glass|^door hardware/i.test(onm)) {
            o.visible = false;
            hiddenDoorMeshes.push(o);
          }
        });
        const flat = KCITY.flattenProto(g, { pack: packKey });
        for (const hm of hiddenDoorMeshes) hm.visible = true;
        if (!flat || !flat.parts.length) continue;

        upgradeProtoOpeningsAndGlass(THREE, key, g, flat, packKey, pInfo, kitMeta, matCache, packFamilies);
        extractAndCleanFountains(THREE, key, g, flat, packKey, pInfo, matCache, packFamilies);
        if (!flat.parts.length) continue;

        /* Sort every part's index buffer in KCITY.constructKeys build order (footing -> frame/walls -> roof)
           so Godot can reveal any construction fraction f in [0, 1] by slicing index[0 .. count*3]! */
        const cinfo = KCITY.constructKeys(flat.parts);
        const pGroup = new THREE.Group();
        const nodeName = key + '__v' + v;
        pGroup.name = nodeName;

        const partSummaries = [];
        flat.parts.forEach((pt, pi) => {
          const sorted = cinfo.parts[pi];
          const geo = new THREE.BufferGeometry();
          for (const attrName of ['position', 'normal', 'uv', 'color']) {
            if (pt.geo.attributes[attrName]) geo.setAttribute(attrName, pt.geo.attributes[attrName]);
          }
          geo.setIndex(new THREE.BufferAttribute(sorted.index, 1));

          /* 21-step quantile table mapping global piece progress f (0..1 in 5% steps) -> triangle count for this surface */
          const quantiles = [];
          for (let qi = 0; qi <= 20; qi++) {
            const f = qi / 20;
            const targetN = Math.floor(f * cinfo.all.length);
            if (qi === 20) { quantiles.push(sorted.keys.length); continue; }
            if (targetN <= 0) { quantiles.push(0); continue; }
            const thr = cinfo.all[targetN - 1];
            let lo = 0, hi = sorted.keys.length;
            while (lo < hi) {
              const mid = (lo + hi) >> 1;
              if (sorted.keys[mid] <= thr) lo = mid + 1; else hi = mid;
            }
            quantiles.push(lo);
          }

          let nFoot = 0, nWall = 0, nRoof = 0;
          for (let ki = 0; ki < sorted.keys.length; ki++) {
            const ph = Math.floor(sorted.keys[ki]);
            if (ph <= 0) nFoot++; else if (ph === 1) nWall++; else nRoof++;
          }

          let cmat = cleanMaterial(THREE, pt.mat, packKey, matCache, packFamilies, !!pt.forceDoubleSide);
          cmat = punchUpGodotSurface(THREE, geo, sorted.index, cmat);
          const mud = cmat.userData || {};
          const mesh = new THREE.Mesh(geo, cmat);
          mesh.name = nodeName + '_s' + pi;
          mesh.userData = {
            krator_surface: pi,
            tris: sorted.keys.length,
            phases: [nFoot, nWall, nRoof],
            fam: mud.fam || null,
            lib: mud.lib || null,
            glass: !!mud.glass,
            emissive: !!mud.emissive,
            nonStructural: !!mud.nonStructural,
            quantiles
          };
          pGroup.add(mesh);
          partSummaries.push({
            surface: pi,
            tris: sorted.keys.length,
            phases: [nFoot, nWall, nRoof],
            fam: mud.fam || null,
            lib: mud.lib || null,
            glass: !!mud.glass,
            emissive: !!mud.emissive,
            nonStructural: !!mud.nonStructural,
            quantiles
          });
        });

        const lighting = computeProtoLighting(key, g, flat, partSummaries, pInfo, kitMeta);

        const floraSockets = (g && g.userData && Array.isArray(g.userData.floraSockets)) ? g.userData.floraSockets : [];
        const faunaSockets = (g && g.userData && Array.isArray(g.userData.faunaSockets)) ? g.userData.faunaSockets : [];
        pGroup.userData = {
          krator_kit: item.id,
          krator_piece: key,
          krator_variant: v,
          qkey: item.id + ':' + key,
          w: flat.w,
          d: flat.d,
          h: flat.h,
          doorH: (pInfo && pInfo.doorH) || (kitMeta && kitMeta.defaultDoorH) || 2.2,
          access: (pInfo && pInfo.access) || (kitMeta && kitMeta.access) || 'ground',
          tris: flat.tris,
          fixtures: lighting.fixtures,
          doors: lighting.portals,
          floraSockets,
          faunaSockets
        };
        root.add(pGroup);
        pieceMeta[key + '#' + v] = {
          node: nodeName,
          key,
          v,
          w: flat.w,
          d: flat.d,
          h: flat.h,
          tris: flat.tris,
          lighting,
          floraSockets,
          faunaSockets,
          surfaces: partSummaries
        };
        // what a kit says of a piece for those who read it (jimjam's caravanserai: its porch can be walked through)
        if (g && g.userData && Array.isArray(g.userData.marks)) pieceMeta[key + '#' + v].marks = g.userData.marks;
        builtProtos++;
        totalTris += flat.tris;
      }
    }

    const ab = await new Promise((res, rej) => {
      try {
        const exp = new THREE.GLTFExporter();
        exp.parse(root, out => res(out), { binary: true, onlyVisible: true, embedImages: false });
      } catch (e) { rej(e); }
    });

    const buf = Buffer.from(ab);
    fs.writeFileSync(item.glbOut, buf);
    const metaDoc = {
      format: 'krator-kit-glb-meta',
      version: 1,
      kitId: item.id,
      pack: packKey,
      texDir: item.texRel,
      glbFile: path.basename(item.glbOut),
      bytes: buf.length,
      protoCount: builtProtos,
      totalTris: Math.round(totalTris),
      prototypes: pieceMeta
    };
    fs.writeFileSync(item.metaOut, JSON.stringify(metaDoc, null, 2) + '\n', 'utf8');
    results[item.id] = { ok: true, bytes: buf.length, protos: builtProtos, tris: Math.round(totalTris) };
  }
  process.stdout.write(JSON.stringify(results));
}

run().catch(err => {
  process.stderr.write(String((err && err.stack) || err) + '\n');
  process.exit(1);
});
'''


def validate_glb_bytes(data):
    """Verify binary glTF 2.0 header + JSON chunk integrity."""
    import struct
    if len(data) < 28:
        raise ValueError('GLB shorter than 28 bytes (%d)' % len(data))
    magic, version, length, json_len, json_type = struct.unpack_from('<IIIII', data, 0)
    if magic != 0x46546C67 or version != 2 or length != len(data) or json_type != 0x4E4F534A:
        raise ValueError('invalid GLB header (magic=0x%x ver=%d len=%d/%d)' % (magic, version, length, len(data)))
    jtxt = data[20:20 + json_len].decode('utf-8')
    return json.loads(jtxt)


def menu_tag(opts):
    """A town option's menu tag (kits/xanadu/extra/88rc XMODCITY.menuTag): frame, trade, 'small', joined by '+'. The Atitlan stone
    houses' options add their slope form (drop, after the frame) and the retaining wall's piece (len, hgt, fin: '8m+3m+rubble');
    XMODCITY's options have neither, so their tags are as they were (kits/xanadu/ATITLAN.md)."""
    if opts.get('tag'):   # an option that names its own tag (the halls' menu, core/hall/tools/godot_halls.py)
        return str(opts['tag'])
    wall = ('%gm' % opts['len'], '%gm' % opts['hgt'], opts.get('fin')) if opts.get('len') is not None else ()
    return '+'.join(str(x) for x in (opts.get('frame'), opts.get('drop'), opts.get('trade'), 'small' if opts.get('small') else None) + wall if x)


def mod_menu(spec):
    """A kit's modular menu (spec 'mod_menu': a json, kits/xanadu/mod-menu.json): {'n', 'options': {<key>~<tag>: {base, opts, n}}}."""
    p = spec.get('mod_menu')
    if not p:
        return {'n': 0, 'options': {}}
    fp = os.path.join(ROOT, *p.split('/'))
    if not os.path.isfile(fp):   # a generated menu not written yet (godot/data/halls/menu.json): no entries
        return {'n': 0, 'options': {}}
    with open(fp, encoding='utf-8') as fh:
        m = json.load(fh)
    out = {}
    for base, L in (m.get('options') or {}).items():
        for o in L:
            # an option may name its own count (n): the Atitlan slope forms and retaining walls want fewer seeds than a frame
            out[base + '~' + menu_tag(o)] = {'base': base, 'opts': {k: v for k, v in o.items() if k != 'n'}, 'n': int(o.get('n') or m.get('option_n') or m.get('n') or 6)}
    return {'n': int(m.get('n') or 0), 'options': out}


def export_kit_glbs(out_dir, kit_ids=None, max_pieces=0, variants=1, only_keys=None, no_menu=False):
    """Phase 4: headless Node export of per-kit prototype .glb + .glb.json libraries for Godot 4.7.2."""
    ids = list(kit_ids) if kit_ids else [k['id'] for k in KITS]
    if len(ids) > 8:
        merged = {}
        for i in range(0, len(ids), 4):
            batch = ids[i:i + 4]
            merged.update(export_kit_glbs(out_dir, batch, max_pieces=max_pieces, variants=variants, only_keys=only_keys,
                                          no_menu=no_menu))
        return merged
    os.makedirs(out_dir, exist_ok=True)
    node = find_node()
    preload = [
        find_three(),
        os.path.join(ROOT, 'godot', 'tools', 'vendor', 'GLTFExporter.r128.js'),
        os.path.join(ROOT, 'core', 'kits', '10-core-kits.js'),
        os.path.join(ROOT, 'core', 'city', '53-city-host-multikit.js'),
        os.path.join(ROOT, 'core', 'city', '54-city-host-construct.js'),
    ]
    with tempfile.TemporaryDirectory() as td:
        items = []
        for kid in ids:
            spec = KIT_BY_ID[kid]
            js, _ = bundle(kid)
            bf = os.path.join(td, kid + '.bundle.js')
            with open(bf, 'w', encoding='utf-8', newline=NL) as fh:
                fh.write(js)
            pdir = pack_dir_for(spec.get('pack'))
            mat_json = os.path.join(ROOT, *spec['dir'].split('/'), 'materials.json') if spec.get('dir') else None
            pack_json = os.path.join(pdir, 'tex', 'pack.json') if pdir else (mat_json if mat_json and os.path.isfile(mat_json) else None)
            items.append({
                'id': kid,
                'bundleFile': bf,
                'packJson': pack_json,
                'texRel': (rel(pdir) + '/tex') if pdir else None,
                # written in the temporary folder and moved into place after (_place): a kit GLB is git-ignored and may be
                # a hard link shared by every worktree, and writing through it would change every checkout's copy
                'glbOut': os.path.join(td, kid + '.glb'),
                'metaOut': os.path.join(td, kid + '.glb.json'),
                'glbFinal': os.path.join(out_dir, kid + '.glb'),
                'metaFinal': os.path.join(out_dir, kid + '.glb.json'),
                'noVoidSynth': bool(spec.get('no_void_synth')),
                'archwayOnlyDoors': bool(spec.get('archway_only_doors')),
                # a modular piece's seed menu: entries v = 0..N-1, the same houses a town's lot names by v (PLAN-MODULAR-CITIES.md MC9)
                'modVariants': int(mod_menu(spec)['n'] or spec.get('mod_variants') or 6),
                # --no-menu: the menu's option entries left out (a generic library pack, godot/data/kits: the hamlets'
                # and the stream villages' plain pieces), its seed count n kept for the modular defs
                'modOptions': {} if no_menu else mod_menu(spec)['options'],
                'menuOnly': bool(spec.get('menu_only')),
            })
        cfg_path = os.path.join(td, 'glb_cfg.json')
        runner_path = os.path.join(td, 'glb_runner.js')
        with open(cfg_path, 'w', encoding='utf-8', newline=NL) as fh:
            json.dump({
                'preload': preload,
                'manifestPath': MANIFEST_OUT,
                'maxPieces': int(max_pieces or 0),
                'onlyKeys': list(only_keys or []),
                'variants': int(variants or 1),
                'items': items,
            }, fh)
        with open(runner_path, 'w', encoding='utf-8', newline=NL) as fh:
            fh.write(GLB_EXPORT_RUNNER)
        res = subprocess.run([node, '--max-old-space-size=4096', runner_path, cfg_path], capture_output=True, text=True, encoding='utf-8')
        if res.returncode != 0:
            raise RuntimeError('GLB export runner failed on %s:\n%s' % (ids, res.stderr[-3000:] or res.stdout[-3000:]))
        summary = json.loads(res.stdout)
        _akl_spec = importlib.util.spec_from_file_location('anchor_kit_lighting', os.path.join(HERE, 'anchor_kit_lighting.py'))
        AKL = importlib.util.module_from_spec(_akl_spec)
        _akl_spec.loader.exec_module(AKL)
        for it in items:
            gjson = validate_glb_bytes(open(it['glbOut'], 'rb').read())
            summary[it['id']]['gltfNodes'] = len(gjson.get('nodes', []))
            summary[it['id']]['gltfMeshes'] = len(gjson.get('meshes', []))
            with open(it['metaOut'], encoding='utf-8') as mfh:
                mdoc = json.load(mfh)
            prims_by_node = AKL.load_glb_primitives(it['glbOut'])
            for pkey, pmeta in mdoc.get('prototypes', {}).items():
                pmeta['lighting'] = AKL.anchor_proto_lighting(pkey, pmeta, prims_by_node.get(pmeta.get('node', ''), []))
            with open(it['metaOut'], 'w', encoding='utf-8', newline=NL) as mfh:
                json.dump(mdoc, mfh, separators=(',', ':'), ensure_ascii=False, allow_nan=False)
            _place(it['glbOut'], it['glbFinal'])
            _place(it['metaOut'], it['metaFinal'])
        return summary


def _place(src, dst):
    """Move a written file over dst as a new file: the old name is replaced, never written through, so a hard link the
    worktrees share (git-ignored exports) keeps its other names' bytes."""
    tmp = dst + '.tmp'
    try:
        os.replace(src, tmp)
    except OSError:   # another volume
        shutil.copyfile(src, tmp)
        os.remove(src)
    os.replace(tmp, dst)


def main(argv=None):
    ap = argparse.ArgumentParser(description='Universal Krator building-kit sealer, sidecar emitter & Godot GLB exporter')
    ap.add_argument('--list', action='store_true', help='Print registered cultural building kits')
    ap.add_argument('--manifest', action='store_true', help='Rebuild kits/kits-manifest.json')
    ap.add_argument('--check-manifest', action='store_true', help='Verify kits/kits-manifest.json matches live kits')
    ap.add_argument('--smoke', nargs='*', metavar='KIT', help='Run Node seal + proto() smoke test on named kits (or all)')
    ap.add_argument('--audit-floating', nargs='*', metavar='KIT', help='Run 3D connected-component floating geometry audit on named kits (or all)')
    ap.add_argument('--bundle', metavar='KIT', help='Emit sealed <KIT>.bundle.js')
    ap.add_argument('--sidecars', nargs='*', metavar='KIT', help='Phase 3: emit lazy .bundle.js + packs/*.tex.js sidecars (<15 MB/file)')
    ap.add_argument('--no-textures', action='store_true', help='With --sidecars: emit .bundle.js files without .tex.js packs')
    ap.add_argument('--export-glb', nargs='*', metavar='KIT', help='Phase 4: export per-kit Godot prototype .glb + .glb.json')
    ap.add_argument('--pieces', type=int, default=0, help='With --export-glb: limit prototypes per kit (0 = all)')
    ap.add_argument('--variants', type=int, default=1, help='With --export-glb: max variants per piece (default 1)')
    ap.add_argument('--only', default='', help='With --export-glb: a comma list of piece keys to export (a build''s own subset pack; default every piece)')
    ap.add_argument('--no-menu', action='store_true', help='With --export-glb: leave out the kit\'s mod-menu option entries (<key>~<tag>); keep its seed count')
    ap.add_argument('--out', metavar='DIR', default='.', help='Output directory for --bundle / --sidecars / --export-glb')
    args = ap.parse_args(argv)

    if args.list:
        if os.path.isfile(MANIFEST_OUT):
            M = json.load(open(MANIFEST_OUT, encoding='utf-8'))['kits']
        else:
            M = {}
        print('%-22s %-13s %-15s %7s %7s  %s' % ('KIT ID', 'LINEAGE', 'CULTURE', 'PIECES', 'TRADES', 'PACK'))
        print('-' * 82)
        for s in KITS:
            m = M.get(s['id'], {})
            print('%-22s %-13s %-15s %7s %7s  %s' % (
                s['id'], s['lineage'], s['culture'],
                m.get('pieceCount', '?'), m.get('tradeCount', '?'), s.get('pack') or '-'))
        return 0

    if args.manifest:
        m, nbytes = write_manifest()
        print('wrote %s: %d kits, %d building pieces (%.1f KB)' % (
            rel(MANIFEST_OUT), m['kitCount'], m['totalPieces'], nbytes / 1024.0))
        return 0

    if args.check_manifest:
        if not os.path.isfile(MANIFEST_OUT):
            print('FAIL: %s missing (run python3 tools/kit_pack.py --manifest)' % rel(MANIFEST_OUT))
            return 1
        live = build_manifest_dict()
        cur = json.load(open(MANIFEST_OUT, encoding='utf-8'))
        if live != cur:
            print('FAIL: %s is out of date with kit sources (rerun python3 tools/kit_pack.py --manifest)' % rel(MANIFEST_OUT))
            return 1
        life_bad = []
        for kid, kinfo in sorted((live.get('kits') or {}).items()):
            for pkey, pinfo in sorted((kinfo.get('pieces') or {}).items()):
                if pinfo.get('cls') == 'life' or 'kits/fauna' in str(pinfo.get('frag') or ''):
                    life_bad.append('%s:%s (cls=%r frag=%r)' % (kid, pkey, pinfo.get('cls'), pinfo.get('frag')))
        if life_bad:
            print('FAIL: %s contains %d fauna/life piece(s) in settlement building kits:\n  %s' % (
                rel(MANIFEST_OUT), len(life_bad), '\n  '.join(life_bad[:20])))
            return 1
        print('PASS: %s in sync (%d kits, %d pieces)' % (rel(MANIFEST_OUT), live['kitCount'], live['totalPieces']))
        return 0

    if args.audit_floating is not None:
        import check_kit_floating
        return check_kit_floating.main(args.audit_floating)

    if args.smoke is not None:
        ids = args.smoke if args.smoke else [k['id'] for k in KITS]
        ev = evaluate_kits(ids, smoke_proto=True)
        bad = 0
        for kid in ids:
            r = ev.get(kid, {})
            if not r.get('ok') or r.get('leaked') or r.get('errors') or not (r.get('proto') and r['proto'].get('built')):
                bad += 1
                print('FAIL %-22s %s leaked=%s errs=%s proto=%s' % (kid, r.get('error', ''), r.get('leaked'), r.get('errors'), r.get('proto')))
            else:
                p = r['proto']
                print('PASS %-22s %4d pieces, 0 leaked globals, proto(%s) -> %d mesh(es)' % (
                    kid, r['count'], p['key'], p['meshes']))
        return 1 if bad else 0

    if args.sidecars is not None:
        ids = args.sidecars if args.sidecars else [k['id'] for k in KITS]
        idx = emit_sidecars(args.out, ids, include_textures=not args.no_textures)
        print('wrote %d kit sidecar(s) + %d texture pack(s) to %s (max file %.2f MB <= 15.00 MB cap)' % (
            len(idx['kits']), len(idx['packs']), args.out, idx['maxFileBytes'] / 1048576.0))
        return 0

    if args.export_glb is not None:
        ids = args.export_glb if args.export_glb else [k['id'] for k in KITS]
        out_dir = args.out if args.out != '.' else os.path.join(ROOT, 'godot', 'data', 'kits')
        only = [k.strip() for k in args.only.split(',') if k.strip()]
        summary = export_kit_glbs(out_dir, ids, max_pieces=args.pieces, variants=args.variants, only_keys=only,
                                  no_menu=args.no_menu)
        for kid in ids:
            s = summary[kid]
            print('wrote %s/%s.glb: %d protos, %d tris, %d glTF meshes (%.1f KB)' % (
                out_dir, kid, s['protos'], s['tris'], s['gltfMeshes'], s['bytes'] / 1024.0))
        # read what was written back, and hold each piece's pivot and footprint to the manifest (ASSET-PACK-NOTES.md,
        # ideas 1 and 3): both ratcheted, so a fault already recorded passes and a new one fails the export
        import glb_readback
        import check_pivots
        import glb_manifest
        import check_piece_budgets
        # each piece as the file holds it, and registered against written, into the sidecar (idea 2)
        reg = json.load(open(MANIFEST_OUT, encoding='utf-8'))['kits'] if os.path.isfile(MANIFEST_OUT) else {}
        for kid in ids:
            pc = glb_manifest.annotate(os.path.join(out_dir, kid + '.glb'), reg.get(kid), partial=bool(args.pieces or only))['pieces']
            if pc['missing'] or pc['unregistered']:
                print('%s: %d registered piece(s) not written%s, %d written not registered%s' % (
                    kid, len(pc['missing']), ' (a cut export)' if pc['partial'] else '', len(pc['unregistered']),
                    (': ' + ', '.join(pc['unregistered'][:6])) if pc['unregistered'] else ''))
        bad = glb_readback.check([os.path.join(out_dir, kid + '.glb') for kid in ids])
        if os.path.abspath(out_dir) == os.path.abspath(check_pivots.KITS_DIR):
            if not args.pieces and not only:
                bad |= check_pivots.main(list(ids))
                import check_coplanar   # coplanar parts and faces on the ground, written into the sidecar (idea 4)
                bad |= check_coplanar.main(list(ids) + ['--sidecar'])
            bad |= check_piece_budgets.main(list(ids))   # class ceilings, hard (idea 10)
        return 1 if bad else 0

    if args.bundle:
        js, srcs = bundle(args.bundle)
        os.makedirs(args.out, exist_ok=True)
        out_p = os.path.join(args.out, args.bundle + '.bundle.js')
        with open(out_p, 'w', encoding='utf-8', newline=NL) as fh:
            fh.write(js)
        chk = subprocess.run([find_node(), '--check', out_p], capture_output=True, text=True, encoding='utf-8')
        if chk.returncode != 0:
            sys.exit('syntax error in %s:\n%s' % (out_p, chk.stderr))
        print('wrote %s (%.1f KB, %d source fragments, syntax ok)' % (out_p, len(js.encode('utf-8')) / 1024.0, len(srcs)))
        return 0

    ap.print_help()
    return 0


if __name__ == '__main__':
    sys.exit(main())
