#!/usr/bin/env python3
"""The Archaic Shim & Chichani Homelands kit sealed in one closure (`CHK`) for settlement/openworld hosts (`settlements/shim`,
`settlements/voth`, `settlements/almua`, `settlements/driyan`) and headless Node C.box tests (`tests/test-modular-draw.js`).

    bundle(key='CHK') -> (js, files)

    CHK.proto(key, v, o)  builds `DEFS[key]` at the origin (`y = 0`, front `+z`) into a `THREE.Group`, flushes its
                          material buckets, records `userData = {key, v, tris, w, d, h, xmod, doors, fixtures}`,
                          and leaves the host page's `KTAGS`/`KWALK` untouched.
    CHK.dims()            `{key: {cls, kind, w, d, h, name, style, wealth, types, role, cut, variants}}` for every building.
    CHK.CHICMOD           the pure [G data] KMODHOUSE engine (`src/88p-ch-mod-record.js`).
    CHK.CHICMOD_DRAW      the socketed part drawers (`src/88q-ch-mod-parts.js`).
    CHK.chDrawGrafts      3D cross-kit accent drawer (`src/88q-ch-mod-parts.js`).
    CHK.chModDraw         the 11-frame modular house drawer (`src/88r-ch-mod-houses.js`).
    CHK.CH_TRADES         the 46-row Voth census trade mapping (`src/68-ch-trades.js`).
    CHK.errors            any `reportErr` messages emitted inside the closure.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'src')
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
NL = '\n'

ENGINE_SKIP = (
    '00-head.html',
    '81-sky.js',
    '90-scene.js',
    '91-probe.js',
    '91f-furnish.js',
    '91i-interiors.js',
    '91n-night.js',
    '92-camera.js',
    '92-world.js',
    '93-anim.js',
    '99-host-take.js',
    '99-tail.html',
)

KIT_SKIP = (
    '00-head.html',
    '89-rows.js',
    '90s-ch-ground.js',
    '92s-ch-views.js',
)


def rd(p):
    with open(p, encoding='utf-8') as fh:
        return fh.read()


def rel(p):
    return os.path.relpath(p, ROOT).replace(os.sep, '/')


def safe(js):
    return js.replace('</script', '<\\/script').replace('<script', '<\\x73cript')


def files():
    sys.path.insert(0, os.path.join(ROOT, 'core', 'engine'))
    import engine as kengine

    fs = {f: p for f, p in kengine.paths().items() if f.endswith('.js') and f not in ENGINE_SKIP}
    if os.path.isdir(SRC):
        for f in sorted(os.listdir(SRC)):
            if f[0].isdigit() and f.endswith('.js') and f not in KIT_SKIP:
                fs[f] = os.path.join(SRC, f)
    return [fs[f] for f in sorted(fs)]


HEAD = r'''
var CHK_ERRS = [], CHK_WIN = {};
var window = new Proxy(globalThis.window || globalThis, {
  get: function (t, k) {
    if (Object.prototype.hasOwnProperty.call(CHK_WIN, k)) return CHK_WIN[k];
    var v = t[k];
    return typeof v === 'function' && !/^[A-Z]/.test(String(k)) ? v.bind(t) : v;
  },
  set: function (t, k, v) {
    if (k === 'onerror') { CHK_WIN[k] = v; return true; }
    CHK_WIN[k] = v;
    return true;
  }
});
var qs = new URLSearchParams((globalThis.location && globalThis.location.search) || '');
var buildWorld = function () { return null; }, WORLD = null;
var SVF = { WEALTH: {}, missing: {}, placed: [] };
function svfNewBatch() {}
function FURNISH() { return null; }
function FURNISH_HANG() { return null; }
function FURNISH_WALL() { return null; }
function svfH(key, v, dflt) { return dflt; }
var KratorFurniture = {
  FURN_BY_KEY: {},
  has: function () { return false; },
  entryDims: function () { return { w: 1, d: 1, h: 1 }; },
  setDetail: function () {}
};
'''

TAIL = r'''
reportErr = function (m) {
  CHK_ERRS.push(String(m).slice(0, 600));
  if (typeof console !== 'undefined') console.error('CHK: ' + m);
};
function chkFixtures(rec) {
  var f = { doors: [], windows: [], lamps: [] }, r3 = function (v) { return +v.toFixed(3); };
  (function walk(r) {
    if (!r) return;
    (r.doors || []).forEach(function (q) {
      f.doors.push({ x: r3(q.wx), y: r3(q.wy), z: r3(q.wz), yaw: +q.yaw.toFixed(4), w: q.w, h: q.h == null ? null : q.h, part: r.key });
    });
    (r.windows || []).forEach(function (q) {
      f.windows.push({ x: r3(q.wx), y: r3(q.wy), z: r3(q.wz), yaw: +q.yaw.toFixed(4), w: q.w, h: q.h, sill: q.sill, part: r.key });
    });
    (r.children || []).forEach(walk);
  })(rec);
  HALOS.forEach(function (H) {
    f.lamps.push({ x: r3(H.x), y: r3(H.y), z: r3(H.z), colour: [+H.r.toFixed(3), +H.g.toFixed(3), +H.b.toFixed(3)], big: !!H.big });
  });
  return f;
}
function chkDims() {
  var out = {};
  for (var k in DEFS) {
    var d = DEFS[k], tg = d.tags || {};
    out[k] = {
      cls: d.cls || 'building',
      kind: d.kind || k,
      w: d.w,
      d: d.d,
      h: d.h,
      fw: d.w,
      fd: d.d,
      name: d.name,
      style: tg.style || 'chichani',
      wealth: tg.wealth || 'middle',
      types: tg.types ? tg.types.slice() : [],
      role: tg.role || 'dwelling',
      cut: !!d.cut,
      variants: d.variants || 6
    };
  }
  return out;
}
function chkProto(key, v, o) {
  var d = DEFS[key];
  if (!d) return null;
  var G = new THREE.Group();
  var vNum = (v | 0);
  G.name = key + '#' + vNum;
  GB = {}; GTARGET = GB; REG.length = 0; SV_LIFE.length = 0; halosReset(); SMOKES = []; GSTAT.tris = 0; SBS.length = 0; SB = null; resetCM();
  var dry = PLACE_DRY; PLACE_DRY = 1; var rec = null;
  var po = Object.assign({ y: 0, v: vNum }, o || {});
  try { rec = place(key, 0, 0, 0, po); } finally { PLACE_DRY = dry; }
  flushBuckets(GB, G, false);
  G.userData = {
    key: key,
    v: vNum,
    tris: Math.round(GSTAT.tris),
    w: d.w,
    d: d.d,
    h: d.h,
    xmod: rec && rec.xmod ? rec.xmod : null,
    doors: rec ? rec.doorCount : 0,
    fixtures: chkFixtures(rec)
  };
  return G;
}
return {
  proto: chkProto,
  dims: chkDims,
  place: place,
  DEFS: DEFS,
  MAT: MAT,
  KIT: KIT,
  CHICMOD: (typeof CHICMOD !== 'undefined' ? CHICMOD : null),
  CHICMOD_DRAW: (typeof CHICMOD_DRAW !== 'undefined' ? CHICMOD_DRAW : null),
  chDrawGrafts: (typeof chDrawGrafts !== 'undefined' ? chDrawGrafts : null),
  chModDraw: (typeof chModDraw !== 'undefined' ? chModDraw : null),
  CH_TRADES: (typeof CH_TRADES !== 'undefined' ? CH_TRADES : null),
  errors: CHK_ERRS,
  ANIMU: ANIMU,
  FRAME_HOOKS: FRAME_HOOKS
};
'''


def bundle(key='CHK'):
    fs = files()
    body = ''.join('/* ---- %s ---- */%s%s%s;%s' % (rel(f), NL, rd(f), NL, NL) for f in fs)
    js = (
        '/* %s: the Archaic Shim & Chichani Homelands kit in one closure (kits/chichani/kit_bundle.py). '
        'GENERATED: edit kits/chichani/src or core/engine. */' % key + NL +
        'var %s = (function(){' % key + NL + HEAD + body + TAIL + '})();' + NL
    )
    return safe(js), [rel(f) for f in fs]


if __name__ == '__main__':
    js, fs = bundle()
    print('%d files, %d KB' % (len(fs), len(js) // 1024))
    for f in fs:
        print('  ' + f)
