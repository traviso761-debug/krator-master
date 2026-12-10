#!/usr/bin/env python3
"""Build Blakhed (`dist/blakhed.html` + sidecars) directly on `core/engine` (graduated off `settlements/xanadu/build.py --kit`).

Assembles:
  - `core/engine` + `core/host` (`KHOST.take`, `CUTAWAY`, `SVIX`, `NIGHT`, `KDOORHOST`, `KWALK`, `KHAZ`, `EXPORT`)
  - `kits/tungang` Fellgang set + `FGMOD` (`51m..51p`) natively on `core/engine`
  - `32a-kcity-bundle.js`: `KCITY` + `KHAMLET` (`22-hamlet-fellgang.js`) + `KCAMP` (`52-camp-fellgang.js`)
  - `38-furniture-bundle.js` + `39i-interiors-bundle.js` (`fellgang`, `tungang`, `xanadu`, `dalab`)
  - `39b-bk-model.js` (`gen/69bk3-bk-model.js`: bicubic Scale Model 5.1 ground + `rivers.json` `r116`)
  - `55v-bk-vern-bundle.js` (`BK_VERN`): sealed closure containing `kits/ancients` + `kits/iziz-vernacular` (`69b`, `69c`,
    `69e`, `69e5`, `69e6`) + revamped `kits/dalab` + `DMOD` (`88o..88r`) + `kits/xanadu` + `XMOD` (`88m`, `88p..88r`) +
    default-ON hollow interiors & `KDOORHOST` door binding across Golden Tears, Dalab Mission, and Stairhead Toll Post
  - `56b-bk-flora-bundle.js` (`BK_FLORA`): `core/biome` + `biomes/riftrim` veiled rim `w`

Usage:
  python3 tools/build.py settlements/blakhed
  python3 build.py [--no-checks] [--bake-model] [--inline-packs]
  python3 build.py --chapter          # dist/blakhed-chapter.html: the Order's chapterhouse (core/hall, HM-18) on the Vernacular's kit sheet
  KRATOR_GL=gpu python3 verify.py --assert --all-views
"""
import base64, hashlib, io, json, os, re, subprocess, sys

try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'src')
GEN = os.path.join(HERE, 'gen')
DIST = os.path.join(HERE, 'dist')
ROOT = os.path.dirname(os.path.dirname(HERE))

sys.path.insert(0, os.path.join(ROOT, 'tools'))
import buildlib  # noqa: E402
buildlib.through_tools_build(__file__)
import build_sources as BSRC  # noqa: E402

_cp = os.path.join(ROOT, 'tools', 'check_port.py')
if os.path.isfile(_cp) and not any(a in ('--no-checks', '--list-sources', '--help', '-h') for a in sys.argv[1:]):
    if subprocess.call([sys.executable, _cp, '--quiet', HERE]) != 0:
        sys.exit('build.py: the port lint failed (tools/check_port.py); fix the fragment or retag it in PORT.md')


def find_node():
    import glob as _g, shutil as _sh
    env = os.environ.get('NODE')
    if env:
        hit = _sh.which(env) or (env if os.path.isfile(env) else None)
        if hit:
            return hit
    hit = _sh.which('node')
    if hit:
        return hit
    ver = lambda p: [int(x) for x in re.findall(r'\d+', p)]
    for pat in ('/opt/node*/bin/node', '/usr/local/bin/node',
                os.path.expanduser('~/.nvm/versions/node/*/bin/node'),
                os.path.expanduser('~/.volta/bin/node')):
        hits = [h for h in sorted(_g.glob(pat), key=ver, reverse=True) if os.access(h, os.X_OK)]
        if hits:
            return hits[0]
    return None


PAGE_ID = 'blakhed'
OUT = os.path.join(DIST, PAGE_ID + '.html')
KTG_DIR = os.path.join(ROOT, 'kits', 'tungang')
DAL_DIR = os.path.join(ROOT, 'settlements', 'dalab')
XAN_DIR = os.path.join(ROOT, 'settlements', 'xanadu')
RRIM_DIR = os.path.join(ROOT, 'biomes', 'riftrim')

H_PNG = 'tools/scale-model/model/data/h.png'
RIVERS = 'tools/scale-model/model/data/rivers.json'
PIN = (441.0, 1400.0)
M_PER_PX = 2000.0
GRIDS = {
    'town': (-3000.0, 3000.0, -3000.0, 3000.0, 40.0, 0.1, 3000.0),
    'stair': (14000.0, 20000.0, -20000.0, -12000.0, 40.0, 0.1, 2400.0),
    'country': (-14000.0, 22000.0, -22000.0, 6000.0, 100.0, 0.1, 2400.0),
    'far': (-60000.0, 60000.0, -60000.0, 60000.0, 500.0, 1.0, 0.0),
}

CORE_DIRS = [os.path.join(ROOT, 'core', *d.split('/')) for d in (
    'shader', 'rand', 'drawn', 'materials/record', 'tags', 'furnish', 'atmos',
    'door', 'walk', 'walk/box', 'space', 'mask', 'clock', 'pueblo', 'hazard')]

sys.path.insert(0, os.path.join(ROOT, 'core', 'host'))
import host as khost  # noqa: E402
sys.path.insert(0, os.path.join(ROOT, 'core', 'atmos', 'placeholder'))
import placeholder as psky  # noqa: E402
sys.path.insert(0, os.path.join(ROOT, 'core', 'engine'))
import engine as kengine  # noqa: E402
sys.path.insert(0, os.path.join(ROOT, 'kits', 'dalab'))
import dalab as kdal  # noqa: E402
sys.path.insert(0, os.path.join(ROOT, 'kits', 'xanadu'))
import xanadu as kxa  # noqa: E402

CORE_HOST = khost.SHELL + kengine.HOST + kengine.INTERIORS_HOST
INTERIOR_SETS = ['fellgang', 'tungang', 'xanadu', 'dalab']
FURN_CULTURES = ['fellgang', 'tungang', 'dalab', 'xanadu', 'eastabyss', 'iziz', 'generic', 'generic-goods', 'jobs', 'arms', 'scrap']
_B = lambda *p: os.path.join(ROOT, *p)

TG_FELLGANG_SRC = [
    '26k-kit.js', '37-wk-rec.js', '40-fg-kit.js', '42-fg-mass.js',
    '44-fg-wc-plan.js', '45-fg-wc-furn.js', '46-fg-wc-draw.js',
    '47-fg-bc-plan.js', '48-fg-bc-draw.js', '50-fg-dwell.js',
    '52-fg-civic.js', '54-fg-stores.js', '56-fg-works.js',
    '58-fg-town.js', '60-fg-road.js', '80-fg-host.js',
]
TG_FELLGANG_OPT = ['51m-fg-mod-record.js', '51n-fg-mod-parts.js', '51p-fg-mod-houses.js']

CITY_JS = [
    '10-city-core.js', '12-city-index.js', '15-city-ground.js', '20-city-plan.js',
    '25-city-site.js', '31-city-steps-b.js', '32-city-steps-c.js', '33-city-strategies.js',
    '40-city-kcity.js', '../kits/10-core-kits.js', '42-city-multikit.js', '53-city-host-multikit.js'
]
HAMLET_JS = [
    '10-hamlet-wood.js', '12-hamlet-gather.js', '14-hamlet-farmland.js',
    '16-hamlet-names.js', '18-hamlet-names.js', '20-hamlet-cultures.js',
    'fellgang/22-hamlet-fellgang.js', '30-hamlet-village.js'
]
CAMP_JS = ['10-camp-cultures.js', '20-camp-census.js', '30-camp-pitch.js', 'fellgang/52-camp-fellgang.js']
FLORA_CORE = [
    '10-core-head.js', '20-core-kit.js', '30-core-foliage.js', '30s-core-season-flush.js',
    '31-core-dither.js', '31b-core-leafset.js', '31j-core-joint.js', '32-core-variants.js',
    '33-core-fungoid.js', '33b-core-bamboo.js', '34-core-impostor.js', '35-core-anim.js',
    '35b-core-anim-turn.js', '40-core-place.js', '41-core-env.js'
]
RRIM_JS = ['50-biome-riftrim-species.js', '55-biome-riftrim-trees.js', '60-biome-riftrim-floor.js', '70-biome-riftrim.js']

EXTRA_CORE = {
    '07-core-export.js': _B('core', 'export', '07-core-export.js'),
    '09-core-export-adapters.js': _B('core', 'export', '09-core-export-adapters.js'),
    '09l-lod.js': _B('core', 'lod', '09-lod.js'),
    '10e-core-export-scene.js': _B('core', 'export', '10-core-export-scene.js'),
    '10m-core-modhouse.js': _B('core', 'modhouse', '10-core-modhouse.js'),
    '11m-modhouse-seed.js': _B('core', 'modhouse', 'host', '11-modhouse-seed.js'),
    '20w-core-water.js': _B('core', 'water', '20-core-water.js'),
    '21w-core-water-shore.js': _B('core', 'water', '21-core-water-shore.js'),
    '22w-core-water-flow.js': _B('core', 'water', '22-core-water-flow.js'),
    '34r-00-region-core.js': _B('core', 'region', '00-region-core.js'),
    '34r-50-region-valley.js': _B('core', 'region', '50-region-valley.js'),
    '34r-60-wr-tune.js': _B('core', 'region', 'data', 'wr-tune.js'),
    '34r-65-wr-blakhed.js': _B('settlements', 'blakhed', 'sim', 'wr-blakhed.js'),
    '37b-core-traps.js': _B('core', 'biome', '37-core-traps.js'),
    '43g-core-ground.js': _B('core', 'terrain', '43-core-ground.js'),
    '50w-core-water-draw.js': _B('core', 'water', '50-core-water-draw.js'),
    '51w-core-water-kinds.js': _B('core', 'water', '51-core-water-kinds.js'),
    '56w-core-water-breakup.js': _B('core', 'water', 'ext', '56-core-water-breakup.js'),
    '96m-modhouse-host.js': _B('core', 'modhouse', 'host', '96m-modhouse-host.js'),
    '97-lod-auto.js': _B('core', 'lod', '97-lod-auto.js'),
}
for _sf in sorted(os.listdir(_B('core', 'simulation'))):
    if re.match(r'^77-sim-.*\.js$', _sf):
        EXTRA_CORE['34a-' + _sf] = _B('core', 'simulation', _sf)

VIRTUAL = {
    '26-matlib-pack.js', '26b-blakhed-matlib-pack.js', '26c-dalab-matlib-pack.js',
    '26d-xanadu-matlib-pack.js', '26e-riftrim-matlib-pack.js',
    '32a-kcity-bundle.js', '38-furniture-bundle.js', kengine.INTERIORS_FRAGMENT,
    '39b-bk-model.js', '55v-bk-vern-bundle.js', '56b-bk-flora-bundle.js'
}
BUNDLE_GLOBALS = ('KratorFurniture', 'KCITY', 'KHAMLET', 'KCAMP', 'BK_CORE', 'BK_MODEL', 'BK_VERN', 'BK_FLORA') + kengine.INTERIORS_GLOBALS
SIDE = None if '--inline-packs' in sys.argv else {}


def rd(rel_or_abs):
    p = rel_or_abs if os.path.isabs(rel_or_abs) else os.path.join(ROOT, *rel_or_abs.split('/'))
    with io.open(p, encoding='utf-8') as fh:
        return fh.read()


def safe(js):
    return js.replace('</script', '<\\/script').replace('<script', '<\\x73cript')


def model_fragment():
    gen_path = os.path.join(GEN, '69bk3-bk-model.js')
    if os.path.isfile(gen_path) and '--bake-model' not in sys.argv:
        return rd(gen_path)
    import numpy as np
    from PIL import Image
    from scipy import ndimage as nd
    im = np.array(Image.open(_B(*H_PNG.split('/'))).convert('RGB')).astype(np.float64)
    H = (im[..., 0] * 256 + im[..., 1]) / 65535 * 29600 - 2600

    def grid(box):
        x0, x1, z0, z1, step, unit, base = box
        nx, nz = int(round((x1 - x0) / step)) + 1, int(round((z1 - z0) / step)) + 1
        zz, xx = np.meshgrid(z0 + step * np.arange(nz), x0 + step * np.arange(nx), indexing='ij')
        rows, cols = PIN[1] + zz / M_PER_PX, PIN[0] + xx / M_PER_PX
        h = nd.map_coordinates(H, [rows.ravel(), cols.ravel()], order=3, mode='nearest').reshape(nz, nx)
        q = np.clip(np.round((h - base) / unit), -32768, 32767).astype('<i2')
        return ('{x0:%g,z0:%g,x1:%g,z1:%g,step:%g,nx:%d,nz:%d,unit:%g,base:%g,min:%.1f,max:%.1f,b64:"%s"}'
                % (x0, z0, x1, z1, step, nx, nz, unit, base, float(h.min()), float(h.max()), base64.b64encode(q.tobytes()).decode('ascii')))

    rivers = {r['id']: r for r in json.loads(rd(RIVERS))}
    r = rivers['r116']
    pts = ','.join('[%.2f,%.2f,%d,%d,%.1f]' % (x, y, round((x - PIN[0]) * M_PER_PX), round((y - PIN[1]) * M_PER_PX), b)
                   for (x, y), b in zip(r['px'], r['bed_m']))
    q = ','.join('%.1f' % v for v in r['q_m3s'])
    pin_cell = float(H[int(PIN[1]), int(PIN[0])])
    txt = ('/* BK_MODEL: Blakhed\'s ground from Scale Model 5.1 (%s), bicubic round pin px %g,%g. GENERATED. [G data] */\n'
           'var BK_MODEL={pin:[%g,%g],cell:%.1f,\n%s,\n river:{id:"r116",name:"Blak Riba",w:%d,depth:%g,q:[%s],pts:[%s]}};\n'
           % (H_PNG, PIN[0], PIN[1], PIN[0], PIN[1], pin_cell,
              ',\n'.join(' %s:%s' % (k, grid(v)) for k, v in GRIDS.items()),
              r.get('width_m') or 29, r.get('depth_m') or 1.5, q, pts))
    if not BSRC.LISTING:
        os.makedirs(GEN, exist_ok=True)
        with io.open(gen_path, 'w', encoding='utf-8', newline='\n') as fh:
            fh.write(txt)
    return txt


def kcity_bundle():
    space_rel = 'core/space/20-core-space.js'
    body = '\n/* ---- %s ---- */\n%s\nvar KSPACE = window.KSPACE;\n' % (space_rel, rd(space_rel))
    for f in CITY_JS:
        body += '\n/* ---- core/city/%s ---- */\n%s\n' % (f, rd('core/city/' + f))
    for f in HAMLET_JS:
        body += '\n/* ---- core/hamlet/%s ---- */\n%s\n' % (f, rd('core/hamlet/' + f))
    for f in CAMP_JS:
        body += '\n/* ---- core/camp/%s ---- */\n%s\n' % (f, rd('core/camp/' + f))
    return safe(
        '/* KCITY, KHAMLET, KCAMP: core/space, core/city, core/hamlet and core/camp in one closure (settlements/blakhed/build.py). GENERATED. */\n'
        'var BK_CORE = (function(window){\n' + body +
        '\nKCITY.lib = { SL: SL, plan: function () { return PLAN; }, tune: function () { return TUNE; }, KSPACE: KSPACE, Raster: Raster, OCC: OCC };\n'
        'return { KCITY: KCITY, KHAMLET: KHAMLET, KCAMP: KCAMP };\n})(Object.create(window));\n'
        'var KCITY = BK_CORE.KCITY, KHAMLET = BK_CORE.KHAMLET, KCAMP = BK_CORE.KCAMP;\n'
    )


def flora_bundle():
    part = lambda rel: '/* ---- %s ---- */\n%s\n' % (rel, rd(rel))
    boot = (
        'BIO.init({ tags: "riftrim", THREE: THREE, scene: null, terrainH: function () { return 0; }, mask: function () { return 0; }, obstacles: [],\n'
        '  ticks: function () {}, seed: 44140, origin: [[0, 0]], center: [0, 0], fields: {} });\n'
    )
    sites_fn = r'''
function bkfPlantSites(sites) {
  if (!Array.isArray(sites) || !sites.length) return 0;
  var pv = BIO.kit('riftrim'), c0 = BIO.cur, fn = BIO.fn, TAU = fn.TAU, rr = fn.rr, pick = fn.pick, qEuler = fn.qEuler;
  var PAL = RRIM.PAL, leafCol = RRIM.leafCol, bright = RRIM.bright, vary = RRIM.vary;
  RRIM.means();
  var n = 0;
  try {
    for (var i = 0; i < sites.length; i++) {
      var p = sites[i];
      if (!p || !isFinite(p.x) || !isFinite(p.z)) continue;
      var y = isFinite(p.y) ? p.y : BIO.terrainH(p.x, p.z);
      fn.reseed((44901 + i * 977) >>> 0);
      if (p.kind === 'tree' || p.kind === 'cypress') {
        BIO.cur = 'riftrim/trees';
        var sp = p.kind === 'cypress' ? 2 : 3;
        var T = RRIM.make(sp, p.x, y, p.z);
        var hh = Math.max(3.6, Math.min(8.2, p.h || 5.0));
        T.H = hh;
        T.rb = sp === 2 ? Math.max(0.14, hh * 0.032) : Math.max(0.14, hh * 0.036);
        T.crownR = sp === 2 ? Math.max(1.0, hh * 0.25) : Math.max(1.4, hh * 0.40);
        RRIM.grow(T, 2);
        n++;
      } else if (p.kind === 'planter') {
        BIO.cur = 'riftrim/floor';
        var pw = Math.max(0.6, p.w || 2.0), pd = Math.max(0.5, p.d || 0.9), pry = p.ry || 0;
        var cs = Math.cos(pry), sn = Math.sin(pry), cnt = Math.max(3, Math.min(9, Math.round(pw * pd * 2.2)));
        for (var k = 0; k < cnt; k++) {
          var lx = -pw * 0.36 + (cnt > 1 ? pw * 0.72 * (k / (cnt - 1)) : 0) + rr(-0.08, 0.08);
          var lz = rr(-pd * 0.28, pd * 0.28);
          var wx = p.x + lx * cs + lz * sn, wz = p.z - lx * sn + lz * cs;
          if (k % 3 === 0) {
            var sc = rr(0.38, 0.62);
            BIO.put('cup', [wx, y - 0.03, wz], qEuler(rr(-0.04, 0.04), rr(0, TAU), rr(-0.04, 0.04)), [sc, sc * 0.72, sc], bright(vary(0xffffff, 0.01, 0.02, 0.04), 1));
          } else if (k % 3 === 1) {
            var sh = rr(0.34, 0.58);
            BIO.put('heath', [wx, y - 0.03, wz], qEuler(rr(-0.05, 0.05), rr(0, TAU), rr(-0.05, 0.05)), [sh * 1.15, sh, sh * 1.15], leafCol(PAL.heathW, 1.1, 0.03, 0.1, 0.08));
          } else {
            var ss = rr(0.42, 0.72);
            BIO.put('sedge', [wx, y - 0.03, wz], qEuler(rr(-0.05, 0.05), rr(0, TAU), rr(-0.05, 0.05)), [ss * 0.85, ss, ss * 0.85], leafCol(PAL.sedge, 1.05, 0.03, 0.08, 0.06));
          }
        }
        n++;
      } else if (p.kind === 'hedge') {
        BIO.cur = 'riftrim/floor';
        var len = Math.max(1.0, p.w || 3.0), hry = p.ry || 0, hc = Math.cos(hry), hs = Math.sin(hry);
        var hn = Math.max(3, Math.round(len / 0.65));
        for (var j = 0; j < hn; j++) {
          var u = -len * 0.45 + (hn > 1 ? len * 0.9 * (j / (hn - 1)) : 0);
          var hx = p.x + u * hc, hz = p.z - u * hs, hh2 = Math.max(0.45, Math.min(1.05, (p.h || 0.75) * rr(0.85, 1.1)));
          BIO.put('heath', [hx, y - 0.04, hz], qEuler(rr(-0.04, 0.04), rr(0, TAU), rr(-0.04, 0.04)), [hh2 * 1.15, hh2, hh2 * 1.15], leafCol(PAL.heathW, 1.08, 0.03, 0.1, 0.08));
        }
        n++;
      } else {
        BIO.cur = 'riftrim/floor';
        var s0 = Math.max(0.35, Math.min(0.95, p.h || 0.55));
        BIO.put('heath', [p.x, y - 0.04, p.z], qEuler(rr(-0.05, 0.05), rr(0, TAU), rr(-0.05, 0.05)), [s0 * 1.15, s0, s0 * 1.15], leafCol(PAL.heathW, 1.1, 0.03, 0.1, 0.08));
        BIO.put('sponge', [p.x + rr(-0.28, 0.28), y - 0.06, p.z + rr(-0.28, 0.28)], qEuler(0, rr(0, TAU), 0), [s0 * 0.85, s0 * 0.32, s0 * 0.85], bright(vary(pick(PAL.sponge), 0.03, 0.08, 0.06), 0.95));
        n++;
      }
    }
  } finally {
    BIO.cur = c0;
    BIO.kit(pv);
  }
  return n;
}
'''
    return safe(
        '/* BK_FLORA: core/biome and biomes/riftrim in one closure (settlements/blakhed/build.py). GENERATED. */\n'
        'var BK_FLORA = (function (window) {\n'
        "Object.defineProperty(window, 'BIO', { get: function () { return BIO; } });\n" +
        part('core/space/20-core-space.js') + 'var KSPACE = window.KSPACE;\n' +
        ''.join(part('core/biome/' + f) for f in FLORA_CORE) + boot +
        'var RRIM = (function () {\n' + ''.join(part('biomes/riftrim/src/' + f) for f in RRIM_JS) + '\nreturn RRIM;\n})();\n' +
        sites_fn +
        'return { BIO: BIO, reseed: reseed, RRIM: RRIM, plantSites: bkfPlantSites };\n})(Object.create(window));\n'
    )


VERN_GLUE = r'''
/* ---- BK_VERN unified hollow interiors, zero-standin filter, biome flora capture & door host glue ---- */
var BKV_ERRS = [], BKV_UNITS = [], BKV_PLANTS = [], BKV_MATS_BOUND = false, BKV_INST = 0;
var BKV_XA_STAT = { buildings: 0, rooms: 0, pieces: 0, hollow: 0, matched: 0, planDoors: 0 };
var BKV_DA_STAT = { buildings: 0, rooms: 0, pieces: 0, hollow: 0, matched: 0, planDoors: 0 };
reportErr = function (m) { BKV_ERRS.push(String(m).slice(0, 600)); if (typeof console !== 'undefined') console.error('BK_VERN: ' + m); };

/* Eliminate ALL stand-in citizens & fauna across Xanadu, Dalab, Vernacular & Ancients */
var XA_NO_FOLK = true;
XAK_WIN.XA_NO_FOLK = true;

/* Capture ALL courtyard/garden/planter flora sites into world space for real core/biome (biomes/riftrim) placement */
function bkvRecordPlant(kind, lx, ly, lz, h, extra) {
  var C = VERN.cur;
  if (!C) return;
  var sc = (C.o && C.o.scale != null) ? C.o.scale : 1;
  var w = loc(C.x, C.z, lx * sc, lz * sc, C.ry || 0);
  var y0 = (C.o && C.o.y != null) ? C.o.y : terrainH(w[0], w[1]);
  BKV_PLANTS.push({
    kind: kind,
    x: w[0],
    y: y0 + (ly || 0) * sc,
    z: w[1],
    h: (h || 1) * sc,
    w: extra && extra.w ? extra.w * sc : 0,
    d: extra && extra.d ? extra.d * sc : 0,
    ry: (C.ry || 0) + (extra && extra.ry ? extra.ry : 0)
  });
}
kFloraSocket = function (kind, x, y, z, ry, opts) {
  bkvRecordPlant(kind || 'tree', x || 0, y || 0, z || 0, (opts && opts.h) || 4.2, Object.assign({ ry: ry || 0 }, opts || {}));
  return opts || {};
};
XAK_WIN.kFloraSocket = kFloraSocket;
var xaPlant = function (kind, x, y, z, h) {
  bkvRecordPlant(kind === 'cypress' ? 'cypress' : (kind === 'shrub' || kind === 'wisteria' ? 'shrub' : 'tree'), x, y || 0, z, h || 4.2);
  return true;
};
XAK_WIN.xaPlant = xaPlant;
vnPlanter = function (x, y, z, w, d, ry, c) {
  vB('vWood', x, y, z, w, 0.55, d, ry, c);
  vB('dEarth', x, y + 0.46, z, Math.max(0.2, w - 0.16), 0.08, Math.max(0.2, d - 0.16), ry, vC(0x524434));
  for (var k = 0; k < Math.max(1, Math.round(w * d / 1.2)); k++) { rr(-1, 1); rr(-1, 1); rr(0.28, 0.5); rr(0.22, 0.42); rr(0.28, 0.5); rng(); }
  bkvRecordPlant('planter', x, y + 0.54, z, 0.6, { w: w, d: d, ry: ry || 0 });
};
if (typeof dnTree === 'function') dnTree = function (sp, x, y, z, o) { bkvRecordPlant('tree', x, y || 0, z, o && o.scale ? o.scale * 5.8 : 5.0); };
if (typeof dnPlant === 'function') dnPlant = function (kind, x, y, z) { bkvRecordPlant('shrub', x, y || 0, z, 0.65); };
if (typeof dnBioPlant === 'function') dnBioPlant = function (x, y, z, s) { rng(); bkvRecordPlant('herb', x, y || 0, z, 0.6 * (s == null ? 1 : s)); };
if (typeof dnLivingHedge === 'function') dnLivingHedge = function (x, y, z, ry, len, h) { bkvRecordPlant('hedge', x, y || 0, z, h || 0.9, { w: len || 3, d: 0.7, ry: ry || 0 }); };
if (typeof dnLatticeCanopy === 'function') dnLatticeCanopy = function (x, y, z, ry, span, h) { bkvRecordPlant('tree', x, y || 0, z, Math.max(4.0, (h || 3.1) * 1.55)); };

/* Register interior set item for opt-in xa_serai (recessed Rd1 = 5.2 m two-storey ranges behind the 1.8 m open stone arcade gallery) */
if (typeof KratorInteriors !== 'undefined' && KratorInteriors.sets && !KratorInteriors.sets.find('xa_serai')) {
  (function (IX) {
    var rect = IX.sets.shape.rect, r3 = function (v) { return Math.round(v * 1000) / 1000; };
    var batK = function (w, h, d) { var want = 1 - 2 * h * 0.088 / Math.min(w, d); return want > 0.94 ? 0.96 : want > 0.89 ? 0.92 : want > 0.83 ? 0.86 : 0.8; };
    var range = function (id, cx, cz, w, d, hs, doors, program) {
      var m = (1 + batK(w, hs[0], d)) / 2, ww = r3(w * m), dd = r3(d * m);
      var ds = doors.map(function (D) { return Object.assign({}, D, { at: Math.abs(w - 5.2) < 1 ? [r3(cx + (cx < 0 ? ww / 2 : -ww / 2)), D.at[1]] : [D.at[0], r3(cz + dd / 2)] }); });
      return { id: id, poly: rect(ww, dd, cx, cz), y: 0.35, levels: hs.map(function (h) { return { h: h }; }), wall: 0.42, roof: 'flat', doors: ds, program: program };
    };
    IX.sets.add({
      set: 'blakhed-xa', title: 'Blakhed: the Golden Tears caravanserai', culture: 'xanadu', items: [{
        key: 'xa_serai', name: 'Caravanserai', culture: 'xanadu', wealth: 0.55, types: ['tavern/inn', 'market/shop'], lot: [46, 46],
        bodies: [
          range('back', 0, -17.4, 36.8, 5.2, [3.4, 3], [{ at: [-8, -14.8], w: 1.3 }, { at: [8, -14.8], w: 1.3 }], [['hall', 'kitchen', 'store', 'tavern'], ['bedroom', 'bedroom', 'bedroom', 'study']]),
          range('west', -17.4, 0, 5.12, 36.4, [3.4, 3], [{ at: [-14.8, -5], w: 1.3 }, { at: [-14.8, 5], w: 1.3 }], [['store', 'living'], ['bedroom', 'bedroom']]),
          range('east', 17.4, 0, 5.12, 36.4, [3.4, 3], [{ at: [14.8, -5], w: 1.3 }, { at: [14.8, 5], w: 1.3 }], [['store', 'living'], ['bedroom', 'bedroom']])
        ]
      }]
    });
  })(KratorInteriors);
}

var VAF = null;
if (typeof KratorFurniture !== 'undefined' && typeof KratorInteriors !== 'undefined' && typeof KFURN !== 'undefined') {
  VAF = KFURN.create(Object.assign(KFURN.flags(true), {
    catalog: KFURN.catalogOf(KratorFurniture),
    interiors: KratorInteriors,
    walk: typeof KWALK !== 'undefined' ? KWALK : null,
    tags: null,
    seed: function (o, ctx, R) { return R.placed.length + 1; },
    draw: function (rec, ctx) { KFURN.drawRec(VAF, rec, ctx.wealth, { detail: 1, after: 0.5 }); }
  }));
  KFURN.useBatch(VAF, KratorFurniture, KratorInteriors, { indexed: true });
  VERN.interiors = VAF.interiors;

  if (VAF.interiors && typeof XMOD !== 'undefined' && XMOD.setFit) {
    XMOD.setFit(function (it) {
      return KratorInteriors.sets.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' })
        .buildings.every(function (B) { var R = B.report || {}; return !(R.warnings || []).length && !(R.unreached || []).length; });
    });
  }

  /* Xanadu hollow battered walls, walk flights, hollow iwans, doorways & panes */
  {
    var _w0 = xnWall;
    xnWall = function (x, y, z, w, h, d, ry, c, kind) {
      if (VERN.interiors) {
        var k = xnBatterK(w, h, d), flat = { wash: 'xWashB', earth: 'xEarthB', stone: 'xRubB', dressed: 'vStone' }[kind || 'wash'];
        if (vaBattered(flat, x, y, z, w, h, d, ry, c, k)) return k;
      }
      return _w0.apply(this, arguments);
    };
  }
  {
    var _f0 = xnFlight;
    xnFlight = function (x, y, z, ry, w, rise, item, c) {
      var r = _f0.apply(this, arguments);
      if (VERN.interiors && typeof KWALK !== 'undefined') {
        var n = Math.max(2, Math.round(rise / 0.17)), run = n * 0.34;
        var W2 = function (lz, ly) { var q = loc(x, z, 0, lz, ry), v = IZDOOR._w(q[0], ly, q[1]); return [v[0], v[2], v[1]]; };
        KWALK.strip({ a: W2(0.3, y), b: W2(-run + 0.05, y + rise), w: Math.max(0.6, w - 0.1), name: 'xa flight', tag: 'interior:xa-flight' });
      }
      return r;
    };
  }
  if (typeof vnStairs === 'function') {
    var _vs0 = vnStairs;
    vnStairs = function (x, y, z, ry, w, rise, steps, item, c) {
      var r = _vs0.apply(this, arguments);
      if (VERN.interiors && typeof KWALK !== 'undefined' && VERN.cur) {
        var run = (steps || 3) * 0.32;
        var W2 = function (lz, ly) { var q = loc(x, z, 0, lz, ry || 0), v = IZDOOR._w(q[0], ly, q[1]); return [v[0], v[2], v[1]]; };
        KWALK.strip({ a: W2(run / 2 + 0.15, y), b: W2(-run / 2 - 0.1, y + rise), w: Math.max(0.8, (w || 2) - 0.1), name: 'vern stairs', tag: 'interior:vern-stairs' });
      }
      return r;
    };
  }
  if (typeof dnFlight === 'function') {
    var _df0 = dnFlight;
    dnFlight = function (ax, ay, az, bx, by, bz, W, c, floorY) {
      var r = _df0.apply(this, arguments);
      if (VERN.interiors && typeof KWALK !== 'undefined' && VERN.cur) {
        var va = IZDOOR._w(ax, ay, az), vb = IZDOOR._w(bx, by, bz);
        KWALK.strip({ a: [va[0], va[2], va[1]], b: [vb[0], vb[2], vb[1]], w: Math.max(0.8, (W || 2) - 0.1), name: 'dalab flight', tag: 'interior:da-flight' });
      }
      return r;
    };
  }
  if (typeof dnPlatform === 'function') {
    var _dp0 = dnPlatform;
    dnPlatform = function (x, y, z, w, d, h, ry, c) {
      var r = _dp0.apply(this, arguments);
      if (VERN.interiors && typeof KWALK !== 'undefined' && VERN.cur) {
        var P = [[-w / 2, -d / 2], [w / 2, -d / 2], [w / 2, d / 2], [-w / 2, d / 2]].map(function (u) {
          var q = loc(x, z, u[0], u[1], ry || 0), v = IZDOOR._w(q[0], y + h, q[1]);
          return [v[0], v[2], v[1]];
        });
        KWALK.poly({ pts: P, name: 'dalab platform', tag: 'interior:da-platform' });
      }
      return r;
    };
  }
  {
    var _iw0 = xnIwan;
    xnIwan = function (x, y, z, ry, w, h, d, c, o) {
      var C = VERN.cur;
      if (!(C && C.hollow && C.ixItem)) return _iw0.apply(this, arguments);
      o = o || {}; c = c || xC(xPick(XPAL.wash));
      var P = function (u, v) { return loc(x, z, u, v, ry); };
      var aw = w * 0.78, ah = h * 0.86, dw = Math.min(2.2, aw * 0.4), dh = Math.min(3.2, ah * 0.5), pw = (w - dw) / 2;
      for (var sgi = 0; sgi < 2; sgi++) { var sg = sgi ? 1 : -1, q = P(sg * (dw / 2 + pw / 2), d / 2); vB('xWashB', q[0], y, q[1], pw, h, d, ry, c); }
      { var qm = P(0, d / 2); vB('xWashB', qm[0], y + dh, qm[1], dw, h - dh, d, ry, c); }
      var a = P(0, d + 0.02); kput(o.mosaic === false ? 'xArchW' : 'xArchM', [a[0], y, a[1]], qEuler(0, ry, 0), [aw, ah, 0.14], o.mosaic === false ? c : null);
      var b = P(0, d + 0.05); xvFr(b[0], y + ah + 0.05, b[1], w - 0.4, Math.max(0.5, (h - ah) * 0.55), 0.12, ry);
      var f = P(0, d / 2); vB('xPaint', f[0], y + h, f[1], w + 0.2, 0.14, d + 0.2, ry, xC(XPAL.white));
      xnDoorway(x, y, z, ry, dw, dh, {});
      var fr = P(0, d); vaThreshold(fr[0], y, fr[1], ry, dw, d + 0.2);
    };
  }
  xnDoorway = vaWrapDoorway(xnDoorway);
  xnPane = vaWrapPane(xnPane, { stained: 'xStainedB', frosted: 'xFrostedB' });
  xnRoom = vaWrapRoom(xnRoom);

  /* Inset body planned doors whose outer battered block face stands 0.35..0.75 m proud of the inset footprint (e.g. xa_rich_c) */
  if (typeof vnHollowFlush === 'function' && typeof vnFaceOf === 'function' && typeof vaOpen === 'function') {
    var _flInset0 = vnHollowFlush;
    vnHollowFlush = function (C) {
      if (C && C.hollow && C.ixItem) {
        try {
          var bs = C.ixItem.bodies || [];
          for (var bi = 0; bi < bs.length; bi++) {
            var b = bs[bi];
            if (!b.inset || !b.poly || !b.doors) continue;
            var P = b.poly, y = b.y == null ? 0 : b.y;
            var cx = 0, cz = 0;
            for (var pi = 0; pi < P.length; pi++) { cx += P[pi][0]; cz += P[pi][1]; }
            cx /= P.length; cz /= P.length;
            for (var di = 0; di < b.doors.length; di++) {
              var d = b.doors[di];
              if (!d.at) continue;
              var best = null, bd = 1e9;
              for (var ei = 0; ei < P.length; ei++) {
                var a = P[ei], q = P[(ei + 1) % P.length], ex = q[0] - a[0], ez = q[1] - a[1], L2 = ex * ex + ez * ez || 1;
                var t = Math.max(0, Math.min(1, ((d.at[0] - a[0]) * ex + (d.at[1] - a[1]) * ez) / L2));
                var dd = Math.hypot(d.at[0] - a[0] - ex * t, d.at[1] - a[1] - ez * t);
                if (dd < bd) { bd = dd; best = [ex, ez]; }
              }
              if (!best || bd > 0.6) continue;
              var nx = best[1], nz = -best[0], nl = Math.hypot(nx, nz) || 1;
              nx /= nl; nz /= nl;
              if (nx * (d.at[0] - cx) + nz * (d.at[1] - cz) < 0) { nx = -nx; nz = -nz; }
              var ry = Math.atan2(nx, nz), w = d.w == null ? 1 : d.w, dh = d.h == null ? 2.2 : d.h;
              if (vnFaceOf(d.at[0], y + 0.1, d.at[1], ry)) continue;
              for (var si = 0; si < 3; si++) {
                var off = 0.35 + si * 0.2, qx = d.at[0] + nx * off, qz = d.at[1] + nz * off;
                var F = vnFaceOf(qx, y + 0.1, qz, ry);
                if (!F) continue;
                if (!F.B.ops.some(function (o) { return o.door && o.face === F.face && Math.abs(o.u - F.u) < (o.w + w) / 2 + 0.3; })) {
                  vaOpen(qx, y, qz, ry, w, dh, true);
                  var m = loc(qx, qz, 0, -F.B.t / 2, ry);
                  IZDOOR.leaf(m[0], y, m[1], ry, w * 0.96, dh - 0.04, 0.07, null);
                  if (typeof vnStoopLater === 'function') vnStoopLater(qx, y, qz, ry, w, 'vStone', null);
                  VAUTO.planDoors = ((VAUTO.planDoors == null ? 0 : VAUTO.planDoors)) + 1;
                }
                break;
              }
            }
          }
        } catch (e) { reportErr('insetPlanDoors ' + (C.D && C.D.key) + ': ' + e); }
      }
      return _flInset0.apply(this, arguments);
    };
  }

  /* Dalab battered rammed-earth & banco blocks hollow via vaBattered + unconditional kput filter for stand-in folk & flora */
  {
    var _kputBat0 = kput, _batEul = new THREE.Euler();
    var BAT_FLAT = { dEarthBat: ['dEarth', 0.86], dEarthBatE: ['dEarthE', 0.86], vpBanco7: ['vpBancoB', 0.93] };
    var DROP_ITEMS = {
      figB: 1, figH: 1, vLeaf: 1, xLeaf: 1, xConeL: 1, xHedgeB: 1,
      dLeafClump: 1, dFernRosette: 1, dVineHang: 1, dPleachTrunk: 1, dPleachBough: 1
    };
    kput = function (item, pos, q, sc, col) {
      if (DROP_ITEMS[item]) {
        if (pos && (item === 'dFernRosette' || item === 'dLeafClump' || item === 'xHedgeB')) {
          var lastP = BKV_PLANTS.length ? BKV_PLANTS[BKV_PLANTS.length - 1] : null;
          var C0 = VERN.cur;
          if (C0) {
            var s0 = (C0.o && C0.o.scale != null) ? C0.o.scale : 1;
            var wp = loc(C0.x, C0.z, pos[0] * s0, pos[2] * s0, C0.ry || 0);
            if (!lastP || Math.hypot(lastP.x - wp[0], lastP.z - wp[1]) > 1.2) {
              bkvRecordPlant(item === 'xHedgeB' ? 'hedge' : 'shrub', pos[0], pos[1], pos[2], Array.isArray(sc) ? Math.max(0.45, sc[1] || 0.6) : 0.6,
                item === 'xHedgeB' && Array.isArray(sc) ? { w: Math.max(sc[0] || 1, sc[2] || 1), d: 0.6 } : null);
            }
          }
        }
        return;
      }
      var bf = BAT_FLAT[item], C = VERN.cur;
      if (bf && typeof vaBattered === 'function' && C && C.hollow && C.ixItem && !VAUTO.busy && Array.isArray(sc)) {
        var ry = q ? _batEul.setFromQuaternion(q, 'YXZ').y : 0;
        if (vaBattered(bf[0], pos[0], pos[1], pos[2], sc[0], sc[1], sc[2], ry, col, bf[1])) return;
      }
      return _kputBat0.apply(this, arguments);
    };
  }

  function bkvPlanSeed(it, pre) {
    var B = it && it.bodies; if (!B) return 0;
    var id = null;
    for (var i = 0; i < B.length; i++) {
      var L = B[i].levels;
      if (!(typeof L === 'number' ? L > 1 : L && L.length > 1)) continue;
      if (id != null) return 0;
      id = B[i].id || ('b' + i);
    }
    if (id == null) return 0;
    var h = KratorInteriors.hash;
    return (h(pre + it.key + '.' + id) ^ h('local.' + it.key + '.' + id)) >>> 0;
  }

  function bkvDecks(it, x, z, ry, y0, pre) {
    if (typeof KWALK === 'undefined') return;
    var c = Math.cos(ry), s = Math.sin(ry), xf = function (p) { return [x + p[0] * c + p[1] * s, z - p[0] * s + p[1] * c]; };
    var wt = 'built:' + pre + it.key;
    var deck = function (r, y, name) {
      KWALK.poly({ pts: [[r[0], r[2]], [r[1], r[2]], [r[1], r[3]], [r[0], r[3]]].map(function (p) { var q = xf(p); return [q[0], q[1], y0 + y]; }), name: name, tag: wt });
    };
    var open = function (at, ry2, y) {
      var n = [Math.sin(ry2), Math.cos(ry2)], t = [n[1], -n[0]];
      var ks = [-0.9, -0.6, -0.3, 0, 0.3], ls = [-0.4, -0.2, 0, 0.2, 0.4];
      for (var ki = 0; ki < ks.length; ki++) for (var li = 0; li < ls.length; li++) {
        var q = xf([at[0] + n[0] * ks[ki] + t[0] * ls[li], at[1] + n[1] * ks[ki] + t[1] * ls[li]]);
        for (var g = 0; g < 6; g++) {
          var b = KWALK.blocked(q[0], y0 + y + 0.05, q[1], 0.2, 1.7);
          if (!b || b.tag !== wt) break;
          KWALK.setBlock(b, false);
        }
      }
    };
    (it.balconies || []).forEach(function (b) { if (b.deck) { deck(b.deck, b.y, 'balcony ' + b.slot); open(b.at, 0, b.y); } });
    var h = it.hut;
    if (h && !h.closed && it.roofDeck) { deck(it.roofDeck.rect, it.roofDeck.y, 'roof deck'); open(h.door, h.ry, h.y); }
  }

  var _place0 = VERN.place;
  VERN.place = function (sc, key, x, z, ry, o) {
    var top = !VERN.cur;
    var hb0 = typeof VHOLLOW !== 'undefined' ? VHOLLOW.bodies : 0;
    var ma0 = typeof VAUTO !== 'undefined' ? VAUTO.matched : 0;
    var pd0 = typeof VAUTO !== 'undefined' && VAUTO.planDoors != null ? VAUTO.planDoors : 0;
    var G = _place0.call(VERN, sc, key, x, z, ry, o);
    if (top && G && VERN.interiors && VAF && (!o || (o.scale == null ? 1 : o.scale) === 1)) {
      var isDalab = /^dalab_/.test(key);
      var it = (G.userData && G.userData.xmod && G.userData.xmod.interior) ||
               (typeof vnIxItem === 'function' ? vnIxItem(key, (o && o.v) | 0) : KratorInteriors.sets.find(key));
      if (it && !it.skip) {
        var idxB = isDalab ? BKV_DA_STAT.buildings : BKV_XA_STAT.buildings;
        var pre = (isDalab ? 'da.' : 'xa.') + idxB + '.';
        var y0 = (o && o.y != null) ? o.y : 0;
        var job = (typeof VHOLLOW !== 'undefined' && VHOLLOW.jobs) ? VHOLLOW.jobs.find(function (j) { return j.key === key && Math.hypot(j.x - x, j.z - z) < 0.5; }) : null;
        try {
          var opt = { baseY: y0, prefix: pre, seed: bkvPlanSeed(it, pre) };
          if (job && job.ops && job.ops.length) opt.windows = job.ops;
          var r = VAF.interior(it, x, z, ry || 0, VAF.adapter, opt).summary;
          if (!isDalab && it.house) bkvDecks(it, x, z, ry || 0, y0, pre);
          G.userData.interior = { rooms: r.rooms, pieces: r.pieces, residence: r.residence };
          var S = isDalab ? BKV_DA_STAT : BKV_XA_STAT;
          S.buildings++;
          S.rooms += r.rooms || 0;
          S.pieces += r.pieces || 0;
          S.hollow += (typeof VHOLLOW !== 'undefined' ? VHOLLOW.bodies : 0) - hb0;
          S.matched += (typeof VAUTO !== 'undefined' ? VAUTO.matched : 0) - ma0;
          S.planDoors += (typeof VAUTO !== 'undefined' && VAUTO.planDoors != null ? VAUTO.planDoors : 0) - pd0;
          S.list = S.list || [];
          S.list.push({ key: key, x: x, z: z, ry: ry || 0, baseY: y0, prefix: pre, interior: G.userData.interior });

          var ys = [];
          (it.bodies || []).forEach(function (b) {
            var yy = b.y == null ? 0 : b.y;
            var Lv = Array.isArray(b.levels) ? b.levels : Array.from({ length: b.levels == null ? 1 : b.levels }, function () { return { h: 3 }; });
            Lv.forEach(function (l) { var hh = l.h == null ? 2.9 : l.h; ys.push([yy, hh]); yy += hh; });
          });
          (it.rooms || []).forEach(function (rm) { ys.push([rm.y == null ? 0 : rm.y, Math.min(rm.h == null ? 2.9 : rm.h, 4.8)]); });
          ys.sort(function (a, b) { return a[0] - b[0]; });
          var lv = [];
          ys.forEach(function (pair) {
            if (!lv.length || pair[0] - lv[lv.length - 1].y0 > 1.0) {
              lv.push({ y: y0 + pair[0], y0: pair[0], h: pair[1], name: lv.length ? 'storey ' + (lv.length + 1) : 'ground' });
            }
          });
          var D = VERN.defs[key];
          if (lv.length) {
            BKV_UNITS.push({
              id: (isDalab ? 'da.ix.' : 'xa.ix.') + idxB,
              name: (G.userData && G.userData.xmod && G.userData.xmod.id) || (D && D.name) || key,
              key: key,
              x: x, z: z, ry: ry || 0,
              w: (D && (D.fw || D.w)) || 20,
              d: (D && (D.fd || D.d)) || 20,
              levels: lv.map(function (L) { return { y: L.y, h: L.h, name: L.name }; })
            });
          }
        } catch (e) {
          reportErr('interior ' + key + ': ' + ((e && e.message) || e));
        }
      }
    }
    return G;
  };
}

function bkvBindMats(K) {
  if (BKV_MATS_BOUND || !K || !K.bindMat || K.mode !== 'lib') return;
  if (K.packed && K.packed('xanadu', 'xWash')) K.bindMat('xanadu', MAT, { tile: K.ANCIENT_TILES });
  var dAlias = { dMuralP: 'dMural', dMuralP1: 'dMural1', dMuralP2: 'dMural2', dMuralP3: 'dMural3', dMuralP4: 'dMural4', dMuralP5: 'dMural5', dMuralP6: 'dMural6', dMuralP7: 'dMural7', vpMosaic: 'dMosaic' };
  if (K.packed && K.packed('dalab', 'dRammed')) {
    var bd = K.bindMat('dalab', MAT, { tile: K.ANCIENT_TILES, alias: dAlias });
    if (bd && bd.dBanner && MAT.dBanner) { MAT.dBanner.alphaTest = 0.5; MAT.dBanner.needsUpdate = true; }
  }
  BKV_MATS_BOUND = true;
}

function bkvReset(hfn) {
  if (hfn) terrainH = hfn;
  BKV_UNITS.length = 0; BKV_PLANTS.length = 0; BKV_INST = 0;
  Object.assign(BKV_XA_STAT, { buildings: 0, rooms: 0, pieces: 0, hollow: 0, matched: 0, planDoors: 0, list: [] });
  Object.assign(BKV_DA_STAT, { buildings: 0, rooms: 0, pieces: 0, hollow: 0, matched: 0, planDoors: 0, list: [] });
  if (VAF) { VAF.placed = []; VAF.buildings = []; VAF.cfg.tags = typeof SVTAGS !== 'undefined' ? SVTAGS : null; }
}

function bkvSetInteriors(on) {
  if (VAF) VAF.interiors = !!on;
  VERN.interiors = !!on;
}

function bkvBakeGroup(G, label) {
  if (VAF && VAF.interiors && VAF.batch) {
    var fg = VAF.batch.flush(G);
    fg.userData.probeSkip = false;
    fg.userData.furniture = true;
    fg.children.forEach(function (m) {
      var prev = m.material.onBeforeCompile;
      m.material.onBeforeCompile = prev && prev !== KFURN.srgbHook ? function (sh) { prev.call(this, sh); KFURN.srgbHook(sh); } : KFURN.srgbHook;
    });
  }
  kbake(G);
  var M = Object.assign({}, KIT.meshes);
  if (typeof IZDOOR !== 'undefined' && typeof KDOOR !== 'undefined' && typeof KDOORHOST !== 'undefined') {
    for (var mi = 0; mi < IZDOOR.meshes(M).length; mi++) IZDOOR.meshes(M)[mi].userData.lodSkip = true;
    for (var di = 0; di < KDOOR.list.length; di++) {
      var D = KDOOR.list[di];
      if (!D.draw && (M.vDoorLeaf || (D.parts && D.parts.length && M[D.parts[0][0].item]))) {
        IZDOOR.bind(D, M);
        KDOORHOST.posed(D, function (Dr) { IZDOOR._pose(Dr); IZDOOR._flush(); });
      }
    }
  }
  BKV_INST += XAK_WIN._instances || 0;
  for (var n in KIT.items) KIT.items[n].length = 0;
  G.traverse(function (m) {
    if (m.isMesh && !m.userData.inspectLabel) m.userData.inspectLabel = label || 'Foreign compound';
  });
}

function bkvFinishWalk() {
  if (typeof KDOOR !== 'undefined' && typeof KWALK !== 'undefined') {
    KDOOR.walk(KWALK);
    globalThis._doorwaysCleared = KDOOR.clearDoorways(KWALK);
  }
}

return {
  VERN: VERN, MAT: MAT, KIT: KIT, REG: REG, TSTAT: TSTAT, DPAL: DPAL, XPAL: XPAL,
  xC: xC, dCol: dCol, vB: vB, vPst: vPst, dnReliefBand: dnReliefBand, dnBannerPole: dnBannerPole,
  VAF: VAF, units: BKV_UNITS, plantings: BKV_PLANTS, errors: BKV_ERRS,
  bindMats: bkvBindMats, reset: bkvReset, setInteriors: bkvSetInteriors,
  bakeGroup: bkvBakeGroup, finishWalk: bkvFinishWalk,
  stats: function () { return { xa: Object.assign({ on: true }, BKV_XA_STAT), da: Object.assign({ on: true }, BKV_DA_STAT), instances: BKV_INST, plantings: BKV_PLANTS.length }; }
};
'''


def vern_bundle():
    mats_dir = _B('core', 'materials')
    names = {}
    for f in os.listdir(mats_dir):
        if f[0].isdigit() and f.endswith('.js'):
            names[f] = os.path.join(mats_dir, f)
    names['69a-world-uv.js'] = os.path.join(mats_dir, 'opt', '69a-world-uv.js')
    names.update({f: _B('kits', 'ancients', 'src', f) for f in kxa.ANCIENTS_CORE})
    names.update({f: _B('kits', 'iziz-vernacular', 'src', f) for f in kxa.VERNACULAR + kxa.OPENINGS_VERN + kxa.HOLLOW_VERN})
    names.update({f: p for f, p in kdal.paths(kdal.FILES + kdal.MOD).items()})
    names.update({f: p for f, p in kxa.paths(kxa.FILES).items() if f not in ('81-sky.js', '88y-xanadu-matlib.js') and f[:2] < '90'})
    for xf in ('88m-xa-homes-shrines.js', '88p-xa-mod-record.js', '88q-xa-mod-parts.js', '88r-xa-mod-houses.js'):
        names[xf] = _B('kits', 'xanadu', 'extra', xf)

    ordered = [names[k] for k in sorted(names)]
    BSRC.note(*[os.path.relpath(p, ROOT).replace(os.sep, '/') for p in ordered])

    head = (
        'var XAK_WIN = {};\n'
        'var window = new Proxy(globalThis.window || globalThis, {\n'
        '  get: function (t, k) { if (Object.prototype.hasOwnProperty.call(XAK_WIN, k)) return XAK_WIN[k]; var v = t[k]; return typeof v === "function" && !/^[A-Z]/.test(String(k)) ? v.bind(t) : v; },\n'
        '  set: function (t, k, v) { XAK_WIN[k] = v; return true; }\n'
        '});\n'
        'var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function () { return 4; } } };\n'
    )
    chunks = ['/* ---- %s ---- */\n%s\n;\n' % (os.path.relpath(p, ROOT).replace(os.sep, '/'), rd(p)) for p in ordered]
    return safe(
        '/* BK_VERN: Ancients + Vernacular hollow/openings + revamped kits/dalab + DMOD + kits/xanadu + XMOD in one closure. GENERATED. */\n'
        'var BK_VERN = (function () {\n' + head + ''.join(chunks) + VERN_GLUE + '\n})();\n'
    )


def virtual_bodies():
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack as _mp
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    import furniture_bundle
    return dict({
        '26-matlib-pack.js': _mp.fragment(KTG_DIR, 'tungang', side=SIDE, own=True),
        '26b-blakhed-matlib-pack.js': _mp.fragment(HERE, 'blakhed', side=SIDE, own=True),
        '26c-dalab-matlib-pack.js': _mp.fragment(DAL_DIR, 'dalab', side=SIDE, own=True),
        '26d-xanadu-matlib-pack.js': _mp.fragment(XAN_DIR, 'xanadu', side=SIDE, own=True),
        '26e-riftrim-matlib-pack.js': _mp.fragment(RRIM_DIR, 'riftrim', side=SIDE, own=True),
        '32a-kcity-bundle.js': kcity_bundle(),
        '38-furniture-bundle.js': furniture_bundle.bundle(FURN_CULTURES, tex=True, side=SIDE),
        '39b-bk-model.js': model_fragment(),
        '55v-bk-vern-bundle.js': vern_bundle(),
        '56b-bk-flora-bundle.js': flora_bundle(),
    }, **kengine.interiors(INTERIOR_SETS))


RE_DECL = re.compile(r'^(?:const|let|var|function|class)\s+([A-Za-z_$][\w$]*)', re.M)
GENERIC = {'seed', 'base', 'dir', 'pos', 'tmp', 'i', 'j', 'k', 'n', 'p', 't', 'x', 'y', 'z',
           'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'm', 'q', 'r', 's', 'u', 'v', 'w'}


def sources():
    paths = {}
    for d in CORE_DIRS:
        paths.update({f: os.path.join(d, f) for f in os.listdir(d) if f[0].isdigit() and f.endswith('.js')})
    paths.update({f: khost.path(f) for f in CORE_HOST})
    paths.update(psky.paths(psky.SKY))
    paths.update(kengine.paths())
    for f in TG_FELLGANG_SRC:
        paths[f] = os.path.join(KTG_DIR, 'src', f)
    for f in TG_FELLGANG_OPT:
        paths[f] = os.path.join(KTG_DIR, 'opt', f)
    paths.update(EXTRA_CORE)
    core = dict(paths)
    if os.path.isdir(SRC):
        paths.update({f: os.path.join(SRC, f) for f in os.listdir(SRC) if f[0].isdigit()})
    return paths, core


def build_chapter():
    """--chapter: dist/blakhed-chapter.html, the Order's chapterhouse at Blakhed (core/hall PLAN-CHAPTERHOUSES.md, HM-18;
    2026-12-07) on the Vernacular's kit sheet (kits/iziz-vernacular/sheet.py), as Dilihan's halls page is: the Vernacular's
    foundation read in place (the same files BK_VERN seals), core/hall (10..40, 60, 70) and core/modhouse under it, the helper
    layer's hall and chapter drawers, views and furnishing pass (kits/iziz-vernacular/extra 87ha, 87hc, 91v, 94h) read in
    place, Blakhed's record and dress (extra/87hr, 87hs) and targets/chapter/ (the rows, the stone's bind, the views). The
    Vernacular's pack and its bind (targets/sheet/88y-vsheet-matlib.js, 91t-vsheet-tags.js) read in place; the Tungang pack's
    old stone wall and basalt (the town's Fellgang stone) alone beside it. The page keeps its own manifest
    (build-manifest-chapter.json): blakhed.html's build-manifest.json is left as it was."""
    sys.path.insert(0, _B('kits', 'iziz-vernacular'))
    import sheet as ksheet, vernacular as kvern
    vex = _B('kits', 'iziz-vernacular', 'extra')
    hall = _B('core', 'hall')
    paths = kvern.paths(kvern.BASE)
    paths['10-core-modhouse.js'] = _B('core', 'modhouse', '10-core-modhouse.js')
    paths.update({'11-core-hall.js': os.path.join(hall, '10-core-hall.js'), '12-core-hall-plan.js': os.path.join(hall, '20-core-hall-plan.js'),
                  '13-core-hall-layout.js': os.path.join(hall, '30-core-hall-layout.js'), '14-core-hall-spec.js': os.path.join(hall, '40-core-hall-spec.js'),
                  '15-core-hall-chapter.js': os.path.join(hall, '60-core-hall-chapter.js'), '16-core-hall-chapter-plan.js': os.path.join(hall, '70-core-hall-chapter-plan.js')})
    paths.update({f: os.path.join(vex, f) for f in ('87ha-vnh-hall-draw.js', '87hc-vnc-chapter-draw.js', '91v-vnh-hall-views.js', '94h-vnh-hall-furnish.js')})
    paths.update({f: os.path.join(HERE, 'extra', f) for f in ('87hr-bk-hall-record.js', '87hs-bk-halls.js')})
    paths.update({f: _B('kits', 'iziz-vernacular', 'targets', 'sheet', f) for f in ('88y-vsheet-matlib.js', '91t-vsheet-tags.js')})
    sys.path.insert(0, _B('kits', 'catalog'))
    sys.path.insert(0, _B('tools', 'textures'))
    import furniture_bundle, matlib_pack
    side = {}
    with open(os.path.join(KTG_DIR, 'tex', 'pack.json'), encoding='utf-8') as fh:
        tfams = json.load(fh).get('families', {})
    virtual = {
        ksheet.MATLIB_PACK: matlib_pack.fragment(_B('kits', 'iziz-vernacular'), 'iziz-vernacular', side=side),
        '88x-matlib-pack-tungang.js': matlib_pack.fragment(KTG_DIR, 'tungang', exclude=[k for k in tfams if k not in ('stone', 'hewn')], side=side, own=True),
        # the strongroom's chest is the town's (fellgang); the Order's furniture in the chapter (oidong: KHALL.ORDER_PIECES)
        '69d-furniture-bundle.js': furniture_bundle.bundle(['fellgang', 'generic', 'oidong']),
    }
    S = ksheet.compose(HERE, paths, generative=['87hs-bk-halls.js'], pack=None, virtual=virtual, target='chapter')
    S['side'] = side
    BSRC.report()   # --list-sources: every file read above, then exit
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    ksheet.write(S, 'blakhed-chapter.html', do_checks='--no-checks' not in sys.argv)
    if os.path.isfile(mf):   # sheet.py writes build-manifest.json; this page's is build-manifest-chapter.json
        with open(os.path.join(HERE, 'build-manifest-chapter.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)


def main():
    if '--chapter' in sys.argv:
        return build_chapter()
    paths, core = sources()
    vb = virtual_bodies()
    BSRC.note(
        *([H_PNG, RIVERS, 'core/space/20-core-space.js'] +
          ['core/city/' + f for f in CITY_JS] +
          ['core/hamlet/' + f for f in HAMLET_JS] +
          ['core/camp/' + f for f in CAMP_JS] +
          ['core/biome/' + f for f in FLORA_CORE] +
          ['biomes/riftrim/src/' + f for f in RRIM_JS])
    )
    BSRC.report(paths)

    files = sorted(list(paths) + list(vb))
    bodies = dict(vb)
    for f in files:
        if f not in vb:
            with open(paths[f], encoding='utf-8', newline='') as fh:
                bodies[f] = fh.read()

    is_core = lambda f: f in core and paths[f] == core[f]
    errs = []
    if '--no-checks' not in sys.argv:
        decl = {}
        for f in files:
            if not f.endswith('.js') or f in VIRTUAL or f in CORE_HOST or f in EXTRA_CORE:
                continue
            for m in RE_DECL.finditer(bodies[f]):
                nm = m.group(1)
                if nm in GENERIC and not is_core(f):
                    errs.append('%s: generic top-level name `%s`' % (f, nm))
                if nm in BUNDLE_GLOBALS:
                    errs.append('%s: `%s` clashes with generated bundle global' % (f, nm))
                if nm in decl and decl[nm] != f:
                    errs.append('`%s` declared in both %s and %s' % (nm, decl[nm], f))
                decl[nm] = f
    if errs:
        print('BUILD RULES FAILED:', file=sys.stderr)
        for e in errs:
            print('  -', e, file=sys.stderr)
        sys.exit(1)

    os.makedirs(DIST, exist_ok=True)
    html = '\n'.join(bodies[f].rstrip('\n') for f in files) + '\n'
    if SIDE is not None:
        sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
        import matlib_pack as _mp
        html = _mp.write_sidecar(SIDE, html, DIST, PAGE_ID + '.tex.js')
    with open(OUT, 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(html)

    manifest = {f: hashlib.sha1(bodies[f].encode('utf-8')).hexdigest() for f in files if f not in VIRTUAL}
    with open(os.path.join(HERE, 'build-manifest.json'), 'w', encoding='utf-8', newline='\n') as fh:
        json.dump(manifest, fh, indent=1, sort_keys=True)
        fh.write('\n')

    script = html.split('<script>')[-1].rsplit('</script>', 1)[0]
    tmp = os.path.join(DIST, '.check.js')
    with open(tmp, 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(script)
    node = find_node()
    chk = 'syntax NOT checked (no node found)'
    rc = 0
    if node:
        rc = subprocess.call([node, '--check', tmp])
        chk = 'syntax OK' if rc == 0 else 'SYNTAX ERROR'
    os.remove(tmp)
    print('built dist/%s.html (%d fragments, %d KB)  %s' % (PAGE_ID, len(files), len(html) // 1024, chk))
    if rc:
        sys.exit(rc)


if __name__ == '__main__':
    main()
