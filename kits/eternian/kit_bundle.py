#!/usr/bin/env python3
"""The Eternian building kit sealed in one closure (`ETK`) for settlement/openworld hosts and headless Node tests,
following `kits/shumari/kit_bundle.py` (`SMK`). Its engine globals (`MAT`, `REG`, `DEFS`, `TAU`, `clamp`, `KIT`...)
never collide with the host page's or another kit's:

    bundle(key='ETK', modular=False) -> (js, files)

    ETK.proto(key, v, opt)  builds `DEFS[key]` once at the origin (`y = 0`, front `+z`) into a `THREE.Group`, flushes its
                            material buckets, records `userData = {key, v, tris, w, d, h, doors, heads, buckets, fixtures}`,
                            and leaves the page's `KTAGS`/`KWALK` untouched.
    ETK.dims()              `{key: {cls, kind, w, d, h, name, style, wealth, types, cut, variants}}` for every building.
    ETK.ET_TRADES           the Voth census trade mapping (`src/68-et-trades.js`).
    ETK.DEFS / ETK.MAT      the kit's definition and material tables.
    ETK.errors              any `reportErr` messages emitted inside the closure.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
NL = '\n'

ENGINE_SKIP = (
    '00-head.html',
    '81-sky.js',
    '89-rows.js',
    '90-scene.js',
    '91-probe.js',
    '91c-et-clock.js',
    '91d-et-water.js',
    '91f-furnish.js',
    '91i-interiors.js',
    '91n-night.js',
    '92-camera.js',
    '92-world.js',
    '93-anim.js',
    '93e-et-export.js',
    '99-host-take.js',
    '99-tail.html',
)


def rd(p):
    with open(p, encoding='utf-8') as fh:
        return fh.read()


def rel(p):
    return os.path.relpath(p, ROOT).replace(os.sep, '/')


def safe(js):
    """Inline JS may contain no literal script tag, even inside comments."""
    return js.replace('</script', '<\\/script').replace('<script', '<\\x73cript')


def files(modular=False):
    sys.path.insert(0, os.path.join(ROOT, 'core', 'engine'))
    import engine as kengine

    fs = {f: p for f, p in kengine.paths().items() if f.endswith('.js') and f not in ENGINE_SKIP and not f.startswith('9')}
    sdir = os.path.join(HERE, 'src')
    for f in sorted(os.listdir(sdir)):
        if f[0].isdigit() and f.endswith('.js') and f not in ENGINE_SKIP and not f.startswith(('89-', '9')):
            fs[f] = os.path.join(sdir, f)
    if modular:
        edir = os.path.join(HERE, 'extra')
        if os.path.isdir(edir):
            for f in sorted(os.listdir(edir)):
                if f.startswith('88') and f.endswith('.js'):
                    fs[f] = os.path.join(edir, f)
    return [fs[f] for f in sorted(fs)]


HEAD = r'''
var ETK_ERRS = [], ETK_WIN = {}, ETK_FURN = [];
var window = new Proxy(globalThis.window || globalThis, {
  get: function (t, k) {
    if (Object.prototype.hasOwnProperty.call(ETK_WIN, k)) return ETK_WIN[k];
    var v = t[k];
    return typeof v === 'function' && !/^[A-Z]/.test(String(k)) ? v.bind(t) : v;
  },
  set: function (t, k, v) {
    ETK_WIN[k] = v;
    return true;
  }
});
var qs = new URLSearchParams((globalThis.location && globalThis.location.search) || '');
var buildWorld = function () { return null; }, WORLD = null;
var SVF = { WEALTH: {}, missing: {}, placed: [] };
function svfNewBatch() {}
function FURNISH(key, lx, ly, lz, lry, o) {
  ETK_FURN.push({ key: key, lx: lx, ly: ly, lz: lz, lry: lry || 0 });
  return null;
}
function FURNISH_HANG() { return null; }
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
  ETK_ERRS.push(String(m).slice(0, 600));
  if (typeof console !== 'undefined') console.error('ETK: ' + m);
};
function etkDims() {
  var out = {};
  for (var k in DEFS) {
    var d = DEFS[k];
    if (!d) continue;
    out[k] = {
      cls: d.cls || 'building',
      kind: d.kind || null,
      w: d.w,
      d: d.d,
      h: d.h,
      name: d.name || k,
      style: d.tags && d.tags.style || null,
      wealth: d.tags && d.tags.wealth || null,
      types: d.tags && d.tags.types ? d.tags.types.slice() : [],
      cut: !!d.cut,
      variants: d.variants || 2
    };
  }
  return out;
}
function etkFixtures(rec) {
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
function etkProto(key, v, opt) {
  var d = DEFS[key];
  if (!d) return null;
  var G = new THREE.Group();
  G.name = key + '#' + (v | 0);
  GB = {}; GTARGET = GB; REG.length = 0; SV_LIFE.length = 0; halosReset(); SMOKES = []; GSTAT.tris = 0; SBS.length = 0; SB = null; ETK_FURN.length = 0; resetCM();
  var o = Object.assign({ y: 0, v: v | 0 }, opt || {});
  var dry = PLACE_DRY; PLACE_DRY = 0; var rec = null;
  try { rec = place(key, 0, 0, 0, o); } finally { PLACE_DRY = dry; }
  var bucketKeys = Object.keys(GB).filter(function (mk) { return GB[mk] && GB[mk].i && GB[mk].i.length > 0; });
  flushBuckets(GB, G, false);
  G.userData = {
    key: key,
    v: v | 0,
    tris: Math.round(GSTAT.tris),
    w: d.w,
    d: d.d,
    h: d.h,
    doors: rec ? rec.doorCount : 0,
    front: rec ? rec.front : null,
    heads: rec && rec.heads ? rec.heads.slice() : [],
    etmod: rec && rec.etmod ? rec.etmod : null,
    ix: rec && rec.ix ? rec.ix : null,
    buckets: bucketKeys,
    furnPlaced: ETK_FURN.slice(),
    fixtures: etkFixtures(rec)
  };
  return G;
}
return {
  proto: etkProto,
  dims: etkDims,
  place: place,
  DEFS: DEFS,
  MAT: MAT,
  KIT: KIT,
  ET_TRADES: (typeof ET_TRADES !== 'undefined' ? ET_TRADES : null),
  ETMOD: (typeof ETMOD !== 'undefined' ? ETMOD : null),
  ETMOD_DRAW: (typeof ETMOD_DRAW !== 'undefined' ? ETMOD_DRAW : null),
  etDrawGrafts: (typeof etDrawGrafts !== 'undefined' ? etDrawGrafts : null),
  etModDraw: (typeof etModDraw !== 'undefined' ? etModDraw : null),
  errors: ETK_ERRS,
  ANIMU: ANIMU,
  FRAME_HOOKS: FRAME_HOOKS
};
'''


def pack_fragment(side=None):
    """Return the KMAT.pack('eternian', ...) fragment (with optional sidecar dict) for host builds."""
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack
    return matlib_pack.fragment(HERE, 'eternian', side=side, own=True)


def bundle(key='ETK', modular=False):
    fs = files(modular=modular)
    body = ''.join('/* ---- %s ---- */%s%s%s;%s' % (rel(f), NL, rd(f), NL, NL) for f in fs)
    js = (
        '/* %s: the Eternian building kit in one closure (kits/eternian/kit_bundle.py). '
        'GENERATED: edit kits/eternian/src, kits/eternian/extra or core/engine. */' % key + NL +
        'var %s = (function(){' % key + NL + HEAD + body + TAIL + '})();' + NL
    )
    return safe(js), [rel(f) for f in fs]


if __name__ == '__main__':
    js, fs = bundle(modular='--modular' in sys.argv)
    print('%d files, %d KB' % (len(fs), len(js) // 1024))
    for f in fs:
        print('  ' + f)
