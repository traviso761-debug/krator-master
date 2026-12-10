#!/usr/bin/env python3
"""The Cyberpunk Yusar ('Scrap Eternian') Modular Building Kit sealed in one closure (`YSUK`) for settlement/openworld hosts
(Carcosa, Henge, Stil-Wok, Glas-Fir, Brij-Ke, Get-Noth, Veil/Tone cordon) and headless Node C.box tests.

    bundle(key='YSUK') -> (js, files)

    YSUK.proto(key, v, o)  builds `DEFS[key]` at the origin (`y = 0`, front `+z`) into a `THREE.Group`, flushes its
                           material buckets, records `userData = {key, v, tris, w, d, h, xmod, doors, fixtures}`,
                           and leaves the host page's `KTAGS`/`KWALK` untouched.
    YSUK.dims()            `{key: {cls, kind, w, d, h, name, style, wealth, types, role, cut, variants}}` for every building.
    YSUK.YSUMOD            the pure [G data] KMODHOUSE engine (`src/88p-ysu-mod-record.js`), also aliased as `YUSMOD`.
    YSUK.YSUMOD_DRAW       the socketed part drawers (`src/88q-ysu-mod-parts.js`).
    YSUK.ysuDrawGrafts     3D cross-kit accent drawer (`src/88q-ysu-mod-parts.js`).
    YSUK.ysuModDraw        the 9-frame non-hexagonal modular house drawer (`src/88r-ysu-mod-houses.js`).
    YSUK.YSU_TRADES        the Voth 44-trade census mapping (`src/68-ysu-trades.js`).
    YSUK.errors            any `reportErr` messages emitted inside the closure.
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
    '90s-ysu-ground.js',
    '92s-ysu-views.js',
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
var YSUK_ERRS = [], YSUK_WIN = {};
var window = new Proxy(globalThis.window || globalThis, {
  get: function (t, k) {
    if (Object.prototype.hasOwnProperty.call(YSUK_WIN, k)) return YSUK_WIN[k];
    var v = t[k];
    return typeof v === 'function' && !/^[A-Z]/.test(String(k)) ? v.bind(t) : v;
  },
  set: function (t, k, v) {
    if (k === 'onerror') { YSUK_WIN[k] = v; return true; }
    YSUK_WIN[k] = v;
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
  YSUK_ERRS.push(String(m).slice(0, 600));
  if (typeof console !== 'undefined') console.error('YSUK: ' + m);
};
function ysukFixtures(rec) {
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
function ysukDims() {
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
      style: tg.style || 'yusar',
      wealth: tg.wealth || 'middle',
      types: tg.types ? tg.types.slice() : [],
      role: tg.role || 'dwelling',
      cut: !!d.cut,
      variants: d.variants || 6
    };
  }
  return out;
}
function ysukProto(key, v, o) {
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
    fixtures: ysukFixtures(rec)
  };
  return G;
}
return {
  proto: ysukProto,
  dims: ysukDims,
  place: place,
  DEFS: DEFS,
  MAT: MAT,
  KIT: KIT,
  YSUMOD: (typeof YSUMOD !== 'undefined' ? YSUMOD : null),
  YUSMOD: (typeof YSUMOD !== 'undefined' ? YSUMOD : null),
  YSUMOD_DRAW: (typeof YSUMOD_DRAW !== 'undefined' ? YSUMOD_DRAW : null),
  ysuDrawGrafts: (typeof ysuDrawGrafts !== 'undefined' ? ysuDrawGrafts : null),
  ysuModDraw: (typeof ysuModDraw !== 'undefined' ? ysuModDraw : null),
  YSU_TRADES: (typeof YSU_TRADES !== 'undefined' ? YSU_TRADES : null),
  errors: YSUK_ERRS,
  ANIMU: ANIMU,
  FRAME_HOOKS: FRAME_HOOKS
};
'''


def bundle(key='YSUK'):
    fs = files()
    body = ''.join('/* ---- %s ---- */%s%s%s;%s' % (rel(f), NL, rd(f), NL, NL) for f in fs)
    js = (
        '/* %s: the Cyberpunk Yusar Modular Building kit in one closure (kits/yusar/kit_bundle.py). '
        'GENERATED: edit kits/yusar/src or core/engine. */' % key + NL +
        'var %s = (function(){' % key + NL + HEAD + body + TAIL + '})();' + NL
    )
    return safe(js), [rel(f) for f in fs]


if __name__ == '__main__':
    js, fs = bundle()
    print('%d files, %d KB' % (len(fs), len(js) // 1024))
    for f in fs:
        print('  ' + f)
