#!/usr/bin/env python3
"""Universal Krator Vessels, Mechs, Walkers & Vehicles sealer, manifest builder & Godot 4.7.2 GLB exporter.

    python3 tools/vehicles_pack.py --list                                       # summary table of all vehicle/vessel/mech collections
    python3 tools/vehicles_pack.py --manifest [--out godot/data/vehicles]       # write vehicles-manifest.json
    python3 tools/vehicles_pack.py --smoke [collection ...]                     # headless Node smoke test across collections
    python3 tools/vehicles_pack.py --export-glb [collection ...] [--out DIR]    # export <collection>.glb + .glb.json + gen_tex/*.png
    python3 tools/vehicles_pack.py --add key,key                                # new catalog-props pieces in a shard of their own; the others stay

Collections ported (zero source-kit files modified; read in place):
  1. ringsea         — 51 Ring Sea, Dalab Lake, Eternian Canal & Xanadu Lake watercraft (true y=0 waterline + draft + deckY)
  2. port-ships      —  5 Monumental Ancient Port ocean ships & submarines (140m–368m container ships, 320m drone carrier, 150m sub)
  3. mechs           — 31 Ancient, Iziz & Stalker articulated mechs & war-walkers (42 variants, posed IK stance + legion banners)
  4. extraplanar     —  4 Extraplanar rigged walkers & hunters (Crawler, Haloed, Stilter, Sun-headed)
  5. motor-vehicles  — 23 Motor vehicles, crawlers, aircraft & Line rolling stock across all 8 factions (45 variants + detail slots)
  6. carts-sleds     — 21 Caravan carts, carved vardos, wagons, sleds, litters & Ancient standard-gauge rail rolling stock
"""
import argparse, glob, importlib.util, json, os, re, shutil, struct, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
DEFAULT_OUT = os.path.join(ROOT, 'godot', 'data', 'vehicles')
NL = '\n'


def rd(p):
    with open(p, encoding='utf-8') as fh:
        return fh.read()


def rel(p):
    return os.path.relpath(p, ROOT).replace(os.sep, '/')


def find_node():
    n = os.environ.get('NODE') or shutil.which('node')
    if n:
        return n
    for p in ('/usr/local/bin/node', '/usr/bin/node'):
        if os.path.exists(p):
            return p
    raise RuntimeError('node binary not found')


def find_three():
    for cand in ('kits/ringsea/three.min.js', 'kits/mechs/three.min.js', 'kits/motor-vehicles/three.min.js', 'biomes/sedesert/three.min.js'):
        p = os.path.join(ROOT, *cand.split('/'))
        if os.path.isfile(p) and os.path.getsize(p) > 50000:
            return p
    for p in sorted(glob.glob(os.path.join(ROOT, '**', 'three.min.js'), recursive=True)):
        if os.path.getsize(p) > 50000:
            return p
    raise RuntimeError('local three.min.js not found')


COLLECTIONS = [
    {
        'id': 'ringsea',
        'name': 'Ring Sea, Dalab & Canal Watercraft',
        'category': 'vessel',
        'waterline': True,
        'source': 'kits/ringsea + kits/transit + kits/xanadu',
        'texDirs': ['kits/ringsea/tex', 'kits/eternian/tex', 'kits/xanadu/tex'],
        'blurb': 'All 41 Ring Sea ships & boats, 3 Dalab Great Lake hulls, 3 Eternian State Canal barges/launches, and 4 Xanadu lake & river craft moored at true y=0 waterline with painted faction sails, bronze rams, and walkable decks.',
    },
    {
        'id': 'port-ships',
        'name': 'Ancient Port Ocean Ships & Submarines',
        'category': 'vessel',
        'waterline': True,
        'source': 'kits/port',
        'texDirs': ['kits/port/tex', 'kits/ancients/tex'],
        'blurb': 'Monumental 140m–368m Ancient ocean vessels from kits/port: Container Feeder, Panamax & Ultra-Large Container Ships, 320m Angled-Deck Drone Carrier, and 150m Attack Submarine (Intact & Reclaimed Floating-Town states).',
    },
    {
        'id': 'mechs',
        'name': 'Mechs & War-Walkers (Ancient, Iziz & Stalker)',
        'category': 'mech',
        'waterline': False,
        'source': 'kits/mechs',
        'texDirs': ['kits/mechs/tex'],
        'blurb': 'All 31 articulated Ancient keepers/feigners, Iziz legionary war-walkers, and Stalker hunters across 42 variants, posed in grounded IK stance with chipped livery plate, greasy steel joints, bronze trim, and painted legion banners.',
    },
    {
        'id': 'extraplanar',
        'name': 'Extraplanar Walkers & Hunters',
        'category': 'mech',
        'waterline': False,
        'source': 'kits/extraplanar',
        'texDirs': ['kits/mechs/tex'],
        'blurb': 'Rigged extraplanar entities and long-striding hunters from kits/extraplanar: the Crawler, the Haloed, the 12m Stilter, and the 10m Sun-headed.',
    },
    {
        'id': 'motor-vehicles',
        'name': 'Motor Vehicles, Crawlers & Line Rolling Stock',
        'category': 'vehicle',
        'waterline': False,
        'source': 'kits/motor-vehicles',
        'texDirs': ['kits/motor-vehicles/tex'],
        'blurb': 'All 23 motor vehicles, desert buggies, six-wheelers, caravan trucks, mobile hab-crawlers, aircraft, Tungang ice/mine stock, and Ancient/Tungang Line rolling stock across 8 factions and 45 variants.',
    },
    {
        'id': 'carts-sleds',
        'name': 'Caravan Carts, Vardos, Wagons, Sleds & Standard Rail',
        'category': 'vehicle',
        'waterline': False,
        'source': 'kits/ancient-transit + kits/catalog + cultural kits',
        'texDirs': ['kits/ancient-transit/tex', 'kits/catalog/tex', 'kits/scyvoi/tex', 'kits/tungang/tex', 'kits/desert-nomads/tex', 'kits/eternian/tex', 'kits/molu-che/tex', 'settlements/voth/tex'],
        'blurb': 'Ancient standard-gauge locomotives & freight/passenger rail cars alongside cultural non-motorized transport: Scyvoi & Fellgang carved vardos, Voth caravan carts, camel carts & hawdaj litters, Republican wagons, and Molu-Che haulage sleds.',
    },
    {
        'id': 'fauna',
        'name': 'Fauna — Beasts, Mounts, Flyers & Livestock',
        'category': 'fauna',
        'waterline': False,
        'source': 'kits/fauna',
        'texDirs': ['kits/fauna/tex'],
        'blurb': 'Krator wildlife, domesticated stock, and Beast-Rider mounts across 18 ecological & cultural groups: salamanders, staghorn beetles, flyers, hyperjungle & abyssal megafauna, camels, cattle, and pack beasts.',
    },
    {
        'id': 'resources',
        'name': 'Resource Nodes — Ores, Gems, Coal & Oil Seeps',
        'category': 'resource',
        'waterline': False,
        'source': 'kits/resources',
        'texDirs': ['kits/resources/tex'],
        'blurb': 'All placeable geological resource outcrops, evaporite pans, crystal veins, coal seams, and tar/oil seeps in High (x2.0), Medium (x1.0), and Low (x0.5) grades.',
    },
    {
        'id': 'plants',
        'name': 'Master Plants — Garden, Terrace & Fungal Flora',
        'category': 'plant',
        'waterline': False,
        'source': 'kits/catalog/krator-master-plants.js',
        'texDirs': ['kits/catalog/tex'],
        'blurb': 'All 48 harvested garden trees, palms, cycads, giant Voth mushrooms, fungal clusters, succulents, and terrace plantings tagged by climate and aridity.',
    },
    {
        'id': 'catalog-props',
        'name': 'Master Catalog — Furniture, Goods, Arms & Trade Props',
        'category': 'prop',
        'waterline': False,
        'source': 'kits/catalog',
        'texDirs': ['kits/catalog/tex'],
        'blurb': 'Curated cross-cultural showcase of Krator placeable props: trade workstations, weapon racks & armor stands, market barrels/crates/provisions, biome fruits, and court furniture, samovars, lanterns & tapestries.',
    },
]
COLLECTION_BY_ID = {c['id']: c for c in COLLECTIONS}


def _build_ringsea_sources():
    rs_dir = os.path.join(ROOT, 'kits', 'ringsea')
    rs_src = os.path.join(rs_dir, 'src')
    rs_opt = os.path.join(rs_dir, 'opt')
    core_mat = os.path.join(ROOT, 'core', 'materials')
    rec_dir = os.path.join(core_mat, 'record')
    sh_dir = os.path.join(ROOT, 'core', 'shader')

    fmap = {}
    for f in sorted(os.listdir(core_mat)):
        if f[0].isdigit() and f.endswith('.js'):
            fmap[f] = os.path.join(core_mat, f)
    for f in ('23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js'):
        fmap[f] = os.path.join(rec_dir, f)
    for f in ('06-core-khook.js', '06b-core-kcolor.js'):
        fmap[f] = os.path.join(sh_dir, f)
    for f in sorted(os.listdir(rs_src)):
        if f[0].isdigit() and f.endswith('.js') and not f.startswith('9') and f != '45y-rs-matlib.js':
            fmap[f] = os.path.join(rs_src, f)
    for f in sorted(os.listdir(rs_opt)):
        if f[0].isdigit() and f.endswith('.js'):
            fmap['89z_' + f] = os.path.join(rs_opt, f)
    ordered = [fmap[k] for k in sorted(fmap)]
    return '\n;\n'.join('/* %s */\n%s' % (rel(p), rd(p)) for p in ordered)


def _build_transit_vessels_sources():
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
    return '\n;\n'.join('/* %s */\n%s' % (rel(p), rd(p)) for p in ordered)


def _build_xanadu_lakecraft_sources():
    xdir = os.path.join(ROOT, 'kits', 'xanadu')
    if xdir not in sys.path:
        sys.path.insert(0, xdir)
    import kit_bundle as xkb
    raw_js, _ = xkb.bundle(key='XAK')
    extra_p = os.path.join(xdir, 'extra', '88j-xa-crossing.js')
    # Inject 88j-xa-crossing.js inside XAK's VERN/XA scope by evaluating or appending a small bridge
    # Note: XAK exposes XAK.VERN and XAK.proto(key, v). Let's check if xa_ferry_raft can be added or if XAK has xa_dugout, xa_launch, xa_lake_barge.
    # Actually kit_bundle.py builds a single IIFE; we can splice 88j-xa-crossing.js right before `return API;`!
    if os.path.isfile(extra_p) and 'return API;' in raw_js:
        idx = raw_js.rfind('return API;')
        raw_js = raw_js[:idx] + '\n/* extra/88j-xa-crossing.js */\n' + rd(extra_p) + '\n' + raw_js[idx:]
    return raw_js


def _build_port_ships_sources():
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
    ordered = [fmap[k] for k in sorted(fmap) if os.path.isfile(fmap[k])]
    return '\n;\n'.join('/* %s */\n%s' % (rel(p), rd(p)) for p in ordered)


def _build_mechs_sources():
    mdir = os.path.join(ROOT, 'kits', 'mechs')
    if mdir not in sys.path:
        sys.path.insert(0, mdir)
    import mech_bundle
    return mech_bundle.bundle()


def _build_extraplanar_sources():
    xdir = os.path.join(ROOT, 'kits', 'extraplanar')
    if xdir not in sys.path:
        sys.path.insert(0, xdir)
    import extraplanar_bundle
    pre = '\n;\n'.join(rd(os.path.join(ROOT, *p.split('/'))) for p in (
        'core/rand/08-core-rand.js',
        'core/space/20-core-space.js',
        'core/tags/50-core-tags.js',
        'core/tags/52-core-tags-vocab.js',
    ))
    return pre + '\n;\n' + extraplanar_bundle.bundle()


def _build_motor_vehicles_sources():
    vdir = os.path.join(ROOT, 'kits', 'motor-vehicles')
    if vdir not in sys.path:
        sys.path.insert(0, vdir)
    import vehicle_bundle
    # Build with KV_TEX slot metadata (without base64 webp bloat since we map slots directly to kits/motor-vehicles/tex!)
    pack = json.load(open(os.path.join(vdir, 'tex', 'pack.json'), encoding='utf-8'))
    slots = json.load(open(os.path.join(vdir, 'materials.json'), encoding='utf-8'))['slots']
    fam = {}
    for s in slots:
        e = pack['families'].get(s)
        if not e:
            continue
        m = (e.get('tint') or {}).get('mean') or 0.5
        fam[s] = {
            'tile': e['scale'][0],
            'gain': round(1.0 / max(0.05, m ** 2.2), 5),
            'ns': e.get('normalScale', 1.0),
            'lib': e['lib'],
        }
    kv_tex_js = 'const KV_TEX = %s;\n' % json.dumps({'size': pack['size'], 'cols': 4, 'rows': 8, 'slots': slots, 'fam': fam}, sort_keys=True)
    fs = vehicle_bundle.files(None)
    body = kv_tex_js + '\n'.join('/* %s */\n%s\n' % (vehicle_bundle.label(d, f), vehicle_bundle.read(d, f)) for d, f in fs)
    return 'var KratorVehicles = (function () {\n%s\nreturn KV_API;\n})();\n' % body


def _build_ancient_rail_sources():
    at_src = os.path.join(ROOT, 'kits', 'ancient-transit', 'src')
    core_dir = os.path.join(ROOT, 'core')
    ordered = [
        os.path.join(core_dir, 'shader', '06-core-khook.js'),
        os.path.join(core_dir, 'shader', '06b-core-kcolor.js'),
        os.path.join(core_dir, 'rand', '08-core-rand.js'),
        os.path.join(core_dir, 'space', '20-core-space.js'),
        os.path.join(core_dir, 'materials', 'record', '23-mat-record.js'),
        os.path.join(core_dir, 'materials', 'record', '25-matlib-host.js'),
        os.path.join(core_dir, 'materials', 'record', '26-matlib-bind.js'),
        os.path.join(core_dir, 'tags', '50-core-tags.js'),
        os.path.join(core_dir, 'tags', '52-core-tags-vocab.js'),
    ]
    for fn in ('40-tr-records.js', '41-tr-path.js', '43-tr-rail.js', '46-tr-mats.js', '56-tr-draw-rail.js'):
        ordered.append(os.path.join(at_src, fn))
    return '\n;\n'.join('/* %s */\n%s' % (rel(p), rd(p)) for p in ordered)


def _build_catalog_and_voth_carts_sources():
    cdir = os.path.join(ROOT, 'kits', 'catalog')
    if cdir not in sys.path:
        sys.path.insert(0, cdir)
    import furniture_bundle
    furn_js = furniture_bundle.bundle(
        cultures=['republican', 'rustic', 'scrap', 'izpalace-depot', 'fellgang', 'xanadu', 'generic'],
        harvested=True,
        tex=False,
    )
    # Also seal voth-city-captured caravan cart in its own clean closure
    vcap_data = os.path.join(ROOT, 'settlements', 'voth', 'catalog', 'registry', 'voth-city-captured.data.js')
    vcap_reg = os.path.join(ROOT, 'settlements', 'voth', 'catalog', 'registry', 'voth-city-captured.js')
    fcore = os.path.join(ROOT, 'core', 'catalog', 'krator-furniture-core.js')
    voth_js = ''
    if os.path.isfile(vcap_data) and os.path.isfile(vcap_reg):
        voth_js = (
            'var KratorVothCaptured = (function() {\n'
            + rd(fcore) + '\n'
            + rd(vcap_data) + '\n'
            + 'window.VOTH_CITY_CAPTURE = typeof VOTH_CITY_CAPTURE !== "undefined" ? VOTH_CITY_CAPTURE : window.VOTH_CITY_CAPTURE;\n'
            + rd(vcap_reg) + '\n'
            + 'return { assets: ASSETS, byKey: ASSET_BY_KEY, build: function(k, v) { var a = ASSET_BY_KEY[k]; if (!a) return null; var g = new THREE.Group(); var prev = _target; _target = g; try { var F = makeFrame(0,0,0,{variant:v|0,seed:1}); a.build(F); } finally { _target = prev; } return g; } };\n'
            + '})();\n'
        )
    return furn_js + '\n;\n' + voth_js


def _build_cultural_kit_bundles(kit_ids):
    if HERE not in sys.path:
        sys.path.insert(0, HERE)
    import kit_pack
    out = {}
    for kid in kit_ids:
        js, _ = kit_pack.bundle(kid)
        out[kid] = js
    return out


def _build_fauna_sources():
    fdir = os.path.join(ROOT, 'kits', 'fauna')
    if fdir not in sys.path:
        sys.path.insert(0, fdir)
    import fauna_bundle
    return fauna_bundle.bundle(None, tex=False, mdl=False)


def _build_resources_sources():
    if HERE not in sys.path:
        sys.path.insert(0, HERE)
    import kit_pack
    js, _ = kit_pack._seal_core_engine({
        'id': 'resources',
        'name': 'Resources',
        'dir': 'kits/resources',
        'culture': 'generic',
        'pack': 'resources',
        'needs_door_tags': True,
    })
    pj = os.path.join(ROOT, 'kits', 'resources', 'tex', 'pack.json')
    if os.path.isfile(pj):
        pack = json.load(open(pj, encoding='utf-8'))
        tiny = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4//8/AAX+Av4N70a4AAAAAElFTkSuQmCC'
        fams = {}
        for fam, e in sorted((pack.get('families') or {}).items()):
            fams[fam] = {
                'lib': e['lib'],
                'scale': e['scale'],
                'metal': e.get('metal', 0),
                'normalScale': e.get('normalScale', 1.0),
                'specular': e.get('specular', 0.5),
                'breakup': e.get('breakup'),
                'tint': (e.get('tint') or {}).get('keep', 0.0),
                'mean': (e.get('tint') or {}).get('mean', 0.5),
                'map': tiny,
                'normalMap': tiny,
                'roughnessMap': tiny,
            }
        pack_js = 'KMAT.pack("resources", %s);\n' % json.dumps(fams, sort_keys=True)
        marker = '/* ---- core/engine/27-mat.js ---- */'
        if marker in js:
            js = js.replace(marker, pack_js + marker, 1)
    tail_marker = 'return _API;'
    if tail_marker in js:
        idx = js.rfind(tail_marker)
        expose_js = '_API.sources = typeof RES_SOURCES !== "undefined" ? RES_SOURCES : {}; _API.SV_LIB = typeof SV_LIB !== "undefined" ? SV_LIB : {};\n'
        js = js[:idx] + expose_js + js[idx:]
    return js


def _build_plants_sources():
    cdir = os.path.join(ROOT, 'core', 'catalog')
    if cdir not in sys.path:
        sys.path.insert(0, cdir)
    import catalog as kcat
    core_js = '\n;\n'.join(rd(kcat.path(f)) for f in ('krator-furniture-core.js', 'krator-symbols.js', 'krator-furniture-kit.js'))
    pl_js = rd(os.path.join(ROOT, 'kits', 'catalog', 'krator-master-plants.js'))
    return (
        'var KratorMasterPlants = (function() {\n'
        + core_js + '\n;\n' + pl_js + '\n'
        + 'return { list: PLANTS, build: function(k, v) { return buildPlant(k, 0, 0, 0, { variant: v|0, seed: 1 }); } };\n'
        + '})();\n'
    )


def _build_catalog_props_sources():
    cdir = os.path.join(ROOT, 'kits', 'catalog')
    if cdir not in sys.path:
        sys.path.insert(0, cdir)
    import furniture_bundle
    js = furniture_bundle.bundle(cultures=None, harvested=True, tex=False)
    inner_extra = '\n;\n'.join(
        '/* %s */\n%s' % (p, rd(os.path.join(ROOT, *p.split('/'))))
        for p in (
            'kits/dzagh-vardzi/dzagh-vardzi_furniture.js',
            'kits/yonni/yonni_furniture.js',
        )
    )
    js = js.replace('return KF_API;', inner_extra + '\nreturn KF_API;', 1)
    outer_extra = '\n;\n'.join(
        '/* %s */\n%s' % (p, rd(os.path.join(ROOT, *p.split('/'))))
        for p in (
            'kits/hueru-kuran/src/39-hk-furn.js',
            'kits/hush-kin/src/39-hs-furn.js',
            'kits/kulanewa/src/39-kl-furn.js',
            'kits/molu-che/src/39-mc-furn.js',
            'kits/ria/src/39-ra-furn.js',
            'kits/shore-kin/src/39-sk-furn.js',
            'kits/spider-lake/src/39-sl-furn.js',
            'kits/tabisti/src/39-tb-furn.js',
            'kits/timpar-kuran/src/39-tk-furn.js',
        )
    )
    return js + '\n;\n' + outer_extra + '\n'


# ==============================================================================
# NODE HEADLESS EVALUATOR + SOFTWARE 2D CANVAS RASTERIZER + GLB EXPORTER
# ==============================================================================
NODE_RUNNER_JS = r'''
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const zlib = require('zlib');

const cfg = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const ROOT = cfg.root;

// ---- Fast deterministic pure-JS 2D Canvas Rasterizer + PNG Encoder ----
// Renders Ring Sea painted faction sails (rsSailMat), Iziz Mech legion banners (bannerTexture),
// and Ancient Carrier flight-deck markings (slDeckTex) to real RGBA PNGs!
const CRC_TABLE = (() => {
  const t = new Uint32Array(256);
  for (let n = 0; n < 256; n++) {
    let c = n;
    for (let k = 0; k < 8; k++) c = (c & 1) ? (0xedb88320 ^ (c >>> 1)) : (c >>> 1);
    t[n] = c >>> 0;
  }
  return t;
})();

function crc32(buf) {
  let c = 0xffffffff;
  for (let i = 0; i < buf.length; i++) c = CRC_TABLE[(c ^ buf[i]) & 0xff] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
}

function encodePNG(width, height, rgba) {
  const w = width | 0, h = height | 0;
  const raw = Buffer.alloc((w * 4 + 1) * h);
  for (let y = 0; y < h; y++) {
    const rowOff = y * (w * 4 + 1);
    raw[rowOff] = 0; // filter 0
    const srcOff = y * w * 4;
    for (let i = 0; i < w * 4; i++) raw[rowOff + 1 + i] = rgba[srcOff + i];
  }
  const idat = zlib.deflateSync(raw, { level: 6 });
  const chunk = (type, data) => {
    const len = Buffer.alloc(4); len.writeUInt32BE(data.length, 0);
    const tb = Buffer.from(type, 'ascii');
    const crc = Buffer.alloc(4); crc.writeUInt32BE(crc32(Buffer.concat([tb, data])), 0);
    return Buffer.concat([len, tb, data, crc]);
  };
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(w, 0); ihdr.writeUInt32BE(h, 4);
  ihdr[8] = 8; ihdr[9] = 6; ihdr[10] = 0; ihdr[11] = 0; ihdr[12] = 0;
  return Buffer.concat([
    Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
    chunk('IHDR', ihdr),
    chunk('IDAT', idat),
    chunk('IEND', Buffer.alloc(0))
  ]);
}

function parseCSSColor(str) {
  if (!str || typeof str !== 'string') return [0, 0, 0, 1];
  const s = str.trim().toLowerCase();
  if (s === 'transparent') return [0, 0, 0, 0];
  const NAMED = { white: [255,255,255,1], black: [0,0,0,1], red: [255,0,0,1], gold: [255,215,0,1] };
  if (NAMED[s]) return NAMED[s];
  if (s[0] === '#') {
    if (s.length === 4) {
      return [parseInt(s[1]+s[1], 16), parseInt(s[2]+s[2], 16), parseInt(s[3]+s[3], 16), 1];
    }
    if (s.length >= 7) {
      return [parseInt(s.slice(1,3), 16), parseInt(s.slice(3,5), 16), parseInt(s.slice(5,7), 16), 1];
    }
  }
  const m = s.match(/^rgba?\(\s*([0-9.]+)\s*,\s*([0-9.]+)\s*,\s*([0-9.]+)(?:\s*,\s*([0-9.]+))?\s*\)$/);
  if (m) {
    return [
      Math.max(0, Math.min(255, +m[1])),
      Math.max(0, Math.min(255, +m[2])),
      Math.max(0, Math.min(255, +m[3])),
      m[4] != null ? Math.max(0, Math.min(1, +m[4])) : 1
    ];
  }
  return [180, 180, 180, 1];
}

// Minimal 5x7 bitmap glyphs for '0'-'9', 'A'-'Z', '-'
const GLYPHS_5X7 = {
  '0': [0x0e,0x11,0x13,0x15,0x19,0x11,0x0e], '1': [0x04,0x0c,0x04,0x04,0x04,0x04,0x0e],
  '2': [0x0e,0x11,0x01,0x06,0x08,0x10,0x1f], '3': [0x1f,0x02,0x04,0x02,0x01,0x11,0x0e],
  '4': [0x02,0x06,0x0a,0x12,0x1f,0x02,0x02], '5': [0x1f,0x10,0x1e,0x01,0x01,0x11,0x0e],
  '6': [0x06,0x08,0x10,0x1e,0x11,0x11,0x0e], '7': [0x1f,0x01,0x02,0x04,0x08,0x08,0x08],
  '8': [0x0e,0x11,0x11,0x0e,0x11,0x11,0x0e], '9': [0x0e,0x11,0x11,0x0f,0x01,0x02,0x0c],
  'I': [0x0e,0x04,0x04,0x04,0x04,0x04,0x0e], 'V': [0x11,0x11,0x11,0x11,0x11,0x0a,0x04],
  'X': [0x11,0x11,0x0a,0x04,0x0a,0x11,0x11], '-': [0x00,0x00,0x00,0x1f,0x00,0x00,0x00]
};

function makeSoftwareCanvas(initW, initH) {
  const cv = {
    _w: initW || 64, _h: initH || 64, _buf: null, _dirty: false, style: {},
    get width() { return this._w; },
    set width(v) { this._w = Math.max(1, v | 0); this._buf = null; },
    get height() { return this._h; },
    set height(v) { this._h = Math.max(1, v | 0); this._buf = null; },
    _ensure() {
      if (!this._buf || this._buf.length !== this._w * this._h * 4) {
        this._buf = new Uint8ClampedArray(this._w * this._h * 4);
      }
      return this._buf;
    },
    getContext(kind) {
      if (kind !== '2d') return null;
      if (this._ctx) return this._ctx;
      const self = this;
      let m = [1, 0, 0, 1, 0, 0];
      let clipMask = null;
      const stack = [];
      let subpaths = [], cur = null;

      const xf = (x, y) => [m[0] * x + m[2] * y + m[4], m[1] * x + m[3] * y + m[5]];
      const invXf = (px, py) => {
        const det = m[0] * m[3] - m[1] * m[2];
        if (Math.abs(det) < 1e-8) return [px, py];
        const dx = px - m[4], dy = py - m[5];
        return [(m[3] * dx - m[2] * dy) / det, (-m[1] * dx + m[0] * dy) / det];
      };

      const sampleStyle = (st, px, py) => {
        if (st && st._grad) {
          const [lx, ly] = invXf(px, py);
          let t = 0;
          if (st._grad === 'lin') {
            const dx = st.x1 - st.x0, dy = st.y1 - st.y0, l2 = dx * dx + dy * dy;
            t = l2 > 1e-6 ? ((lx - st.x0) * dx + (ly - st.y0) * dy) / l2 : 0;
          } else {
            const d = Math.hypot(lx - st.x1, ly - st.y1);
            t = st.r1 > st.r0 ? (d - st.r0) / (st.r1 - st.r0) : 0;
          }
          t = Math.max(0, Math.min(1, t));
          const stops = st.stops;
          if (!stops.length) return [0, 0, 0, 1];
          if (t <= stops[0][0]) return stops[0][1];
          if (t >= stops[stops.length - 1][0]) return stops[stops.length - 1][1];
          for (let i = 0; i + 1 < stops.length; i++) {
            if (t >= stops[i][0] && t <= stops[i + 1][0]) {
              const u = (t - stops[i][0]) / Math.max(1e-6, stops[i + 1][0] - stops[i][0]);
              const a = stops[i][1], b = stops[i + 1][1];
              return [a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u, a[3] + (b[3] - a[3]) * u];
            }
          }
        }
        return st._parsed || (st._parsed = parseCSSColor(String(st)));
      };

      const blendPx = (buf, W, idx, r, g, b, a) => {
        if (a <= 0.001) return;
        if (clipMask && !clipMask[idx]) return;
        const o = idx * 4;
        const da = buf[o + 3] / 255;
        if (a >= 0.999 || da <= 0.001) {
          buf[o] = r; buf[o + 1] = g; buf[o + 2] = b; buf[o + 3] = Math.round((a + da * (1 - a)) * 255);
          return;
        }
        const outA = a + da * (1 - a);
        buf[o] = (r * a + buf[o] * da * (1 - a)) / outA;
        buf[o + 1] = (g * a + buf[o + 1] * da * (1 - a)) / outA;
        buf[o + 2] = (b * a + buf[o + 2] * da * (1 - a)) / outA;
        buf[o + 3] = outA * 255;
      };

      const ctx = {
        canvas: self,
        fillStyle: '#000', strokeStyle: '#000', lineWidth: 1, globalAlpha: 1,
        lineCap: 'butt', lineJoin: 'miter', font: '12px sans-serif', textAlign: 'left', textBaseline: 'alphabetic',
        _dash: [],
        save() {
          stack.push({
            m: m.slice(), fillStyle: this.fillStyle, strokeStyle: this.strokeStyle,
            lineWidth: this.lineWidth, globalAlpha: this.globalAlpha, font: this.font,
            textAlign: this.textAlign, _dash: this._dash.slice(),
            clipMask: clipMask ? new Uint8Array(clipMask) : null
          });
        },
        restore() {
          const s = stack.pop();
          if (!s) return;
          m = s.m; this.fillStyle = s.fillStyle; this.strokeStyle = s.strokeStyle;
          this.lineWidth = s.lineWidth; this.globalAlpha = s.globalAlpha; this.font = s.font;
          this.textAlign = s.textAlign; this._dash = s._dash; clipMask = s.clipMask;
        },
        translate(tx, ty) { m = [m[0], m[1], m[2], m[3], m[0]*tx + m[2]*ty + m[4], m[1]*tx + m[3]*ty + m[5]]; },
        scale(sx, sy) { m = [m[0]*sx, m[1]*sx, m[2]*sy, m[3]*sy, m[4], m[5]]; },
        rotate(a) {
          const c = Math.cos(a), s = Math.sin(a);
          m = [m[0]*c + m[2]*s, m[1]*c + m[3]*s, m[0]*(-s) + m[2]*c, m[1]*(-s) + m[3]*c, m[4], m[5]];
        },
        transform(a, b, c, d, e, f) {
          m = [m[0]*a + m[2]*b, m[1]*a + m[3]*b, m[0]*c + m[2]*d, m[1]*c + m[3]*d, m[0]*e + m[2]*f + m[4], m[1]*e + m[3]*f + m[5]];
        },
        setTransform(a, b, c, d, e, f) { m = [a, b, c, d, e, f]; },
        setLineDash(d) { this._dash = Array.isArray(d) ? d.slice() : []; },
        createLinearGradient(x0, y0, x1, y1) {
          return { _grad: 'lin', x0, y0, x1, y1, stops: [], addColorStop(t, c) { this.stops.push([t, parseCSSColor(c)]); this.stops.sort((a,b)=>a[0]-b[0]); } };
        },
        createRadialGradient(x0, y0, r0, x1, y1, r1) {
          return { _grad: 'rad', x0, y0, r0, x1, y1, r1, stops: [], addColorStop(t, c) { this.stops.push([t, parseCSSColor(c)]); this.stops.sort((a,b)=>a[0]-b[0]); } };
        },
        createPattern() { return '#cccccc'; },
        measureText(s) { return { width: String(s || '').length * 7 }; },
        clearRect(x, y, w, h) {
          const buf = self._ensure(), W = self._w, H = self._h;
          const [p0x, p0y] = xf(x, y), [p1x, p1y] = xf(x + w, y + h);
          const x0 = Math.max(0, Math.floor(Math.min(p0x, p1x))), x1 = Math.min(W, Math.ceil(Math.max(p0x, p1x)));
          const y0 = Math.max(0, Math.floor(Math.min(p0y, p1y))), y1 = Math.min(H, Math.ceil(Math.max(p0y, p1y)));
          for (let py = y0; py < y1; py++) {
            for (let px = x0; px < x1; px++) {
              const o = (py * W + px) * 4;
              buf[o] = buf[o+1] = buf[o+2] = buf[o+3] = 0;
            }
          }
        },
        fillRect(x, y, w, h) {
          self._dirty = true;
          this.beginPath(); this.rect(x, y, w, h); this.fill();
        },
        strokeRect(x, y, w, h) {
          self._dirty = true;
          this.beginPath(); this.rect(x, y, w, h); this.stroke();
        },
        beginPath() { subpaths = []; cur = null; },
        closePath() { if (cur && cur.pts.length > 1) cur.closed = true; },
        moveTo(x, y) { cur = { pts: [xf(x, y)], closed: false }; subpaths.push(cur); },
        lineTo(x, y) { if (!cur) this.moveTo(x, y); else cur.pts.push(xf(x, y)); },
        rect(x, y, w, h) {
          const p = { pts: [xf(x, y), xf(x + w, y), xf(x + w, y + h), xf(x, y + h)], closed: true };
          subpaths.push(p); cur = p;
        },
        quadraticCurveTo(cx, cy, x, y) {
          if (!cur || !cur.pts.length) { this.moveTo(x, y); return; }
          const p0 = cur.pts[cur.pts.length - 1], pc = xf(cx, cy), p1 = xf(x, y);
          const steps = Math.max(6, Math.min(32, Math.ceil((Math.hypot(pc[0]-p0[0], pc[1]-p0[1]) + Math.hypot(p1[0]-pc[0], p1[1]-pc[1])) / 4)));
          for (let i = 1; i <= steps; i++) {
            const t = i / steps, mt = 1 - t;
            cur.pts.push([mt*mt*p0[0] + 2*mt*t*pc[0] + t*t*p1[0], mt*mt*p0[1] + 2*mt*t*pc[1] + t*t*p1[1]]);
          }
        },
        bezierCurveTo(c1x, c1y, c2x, c2y, x, y) {
          if (!cur || !cur.pts.length) { this.moveTo(x, y); return; }
          const p0 = cur.pts[cur.pts.length - 1], p1 = xf(c1x, c1y), p2 = xf(c2x, c2y), p3 = xf(x, y);
          const steps = 16;
          for (let i = 1; i <= steps; i++) {
            const t = i / steps, mt = 1 - t;
            cur.pts.push([
              mt*mt*mt*p0[0] + 3*mt*mt*t*p1[0] + 3*mt*t*t*p2[0] + t*t*t*p3[0],
              mt*mt*mt*p0[1] + 3*mt*mt*t*p1[1] + 3*mt*t*t*p2[1] + t*t*t*p3[1]
            ]);
          }
        },
        arc(cx, cy, r, a0, a1, ccw) {
          this.ellipse(cx, cy, r, r, 0, a0, a1, ccw);
        },
        arcTo(x1, y1, x2, y2, r) { this.lineTo(x1, y1); this.lineTo(x2, y2); },
        ellipse(cx, cy, rx, ry, rot, a0, a1, ccw) {
          let da = a1 - a0;
          if (!ccw && da < 0) da += Math.PI * 2;
          else if (ccw && da > 0) da -= Math.PI * 2;
          if (Math.abs(da) > Math.PI * 2 + 1e-4) da = (ccw ? -1 : 1) * Math.PI * 2;
          const steps = Math.max(12, Math.min(64, Math.ceil(Math.abs(da) * Math.max(rx, ry) / 3)));
          const cr = Math.cos(rot || 0), sr = Math.sin(rot || 0);
          for (let i = 0; i <= steps; i++) {
            const a = a0 + da * (i / steps);
            const ex = Math.cos(a) * rx, ey = Math.sin(a) * ry;
            const px = cx + ex * cr - ey * sr, py = cy + ex * sr + ey * cr;
            if (i === 0 && (!cur || !cur.pts.length)) this.moveTo(px, py);
            else this.lineTo(px, py);
          }
        },
        fill() {
          self._dirty = true;
          const buf = self._ensure(), W = self._w, H = self._h;
          const edges = [];
          let yMin = H, yMax = 0;
          for (const sp of subpaths) {
            const pts = sp.pts;
            if (pts.length < 3) continue;
            for (let i = 0; i < pts.length; i++) {
              const a = pts[i], b = pts[(i + 1) % pts.length];
              if (Math.abs(a[1] - b[1]) < 1e-5) continue;
              const top = a[1] < b[1] ? a : b, bot = a[1] < b[1] ? b : a;
              edges.push([top[1], bot[1], top[0], (bot[0] - top[0]) / (bot[1] - top[1])]);
              if (top[1] < yMin) yMin = top[1];
              if (bot[1] > yMax) yMax = bot[1];
            }
          }
          if (!edges.length) return;
          const stObj = (typeof this.fillStyle === 'object' && this.fillStyle) ? this.fillStyle : { _parsed: parseCSSColor(String(this.fillStyle)) };
          const ga = this.globalAlpha;
          const py0 = Math.max(0, Math.floor(yMin)), py1 = Math.min(H - 1, Math.ceil(yMax));
          const xs = [];
          for (let py = py0; py <= py1; py++) {
            const sy = py + 0.5;
            xs.length = 0;
            for (let i = 0; i < edges.length; i++) {
              const e = edges[i];
              if (sy >= e[0] && sy < e[1]) xs.push(e[2] + (sy - e[0]) * e[3]);
            }
            if (xs.length < 2) continue;
            xs.sort((a, b) => a - b);
            for (let i = 0; i + 1 < xs.length; i += 2) {
              const x0 = Math.max(0, Math.floor(xs[i])), x1 = Math.min(W - 1, Math.ceil(xs[i + 1]));
              for (let px = x0; px <= x1; px++) {
                const sx = px + 0.5;
                const cov = Math.min(1, Math.max(0, Math.min(sx + 0.5, xs[i + 1]) - Math.max(sx - 0.5, xs[i])));
                if (cov <= 0) continue;
                const c = sampleStyle(stObj, sx, sy);
                blendPx(buf, W, py * W + px, c[0], c[1], c[2], c[3] * ga * cov);
              }
            }
          }
        },
        clip() {
          const W = self._w, H = self._h;
          const nextMask = new Uint8Array(W * H);
          const edges = [];
          for (const sp of subpaths) {
            const pts = sp.pts;
            if (pts.length < 3) continue;
            for (let i = 0; i < pts.length; i++) {
              const a = pts[i], b = pts[(i + 1) % pts.length];
              if (Math.abs(a[1] - b[1]) < 1e-5) continue;
              const top = a[1] < b[1] ? a : b, bot = a[1] < b[1] ? b : a;
              edges.push([top[1], bot[1], top[0], (bot[0] - top[0]) / (bot[1] - top[1])]);
            }
          }
          const xs = [];
          for (let py = 0; py < H; py++) {
            const sy = py + 0.5;
            xs.length = 0;
            for (let i = 0; i < edges.length; i++) {
              const e = edges[i];
              if (sy >= e[0] && sy < e[1]) xs.push(e[2] + (sy - e[0]) * e[3]);
            }
            xs.sort((a, b) => a - b);
            for (let i = 0; i + 1 < xs.length; i += 2) {
              const x0 = Math.max(0, Math.floor(xs[i])), x1 = Math.min(W - 1, Math.floor(xs[i + 1]));
              for (let px = x0; px <= x1; px++) {
                if (!clipMask || clipMask[py * W + px]) nextMask[py * W + px] = 1;
              }
            }
          }
          clipMask = nextMask;
        },
        stroke() {
          self._dirty = true;
          const buf = self._ensure(), W = self._w, H = self._h;
          const scaleM = Math.hypot(m[0], m[1]) || 1;
          const hw = Math.max(0.5, (this.lineWidth * scaleM) * 0.5);
          const stObj = (typeof this.strokeStyle === 'object' && this.strokeStyle) ? this.strokeStyle : { _parsed: parseCSSColor(String(this.strokeStyle)) };
          const ga = this.globalAlpha;
          const dash = this._dash;
          let distAcc = 0;

          const drawSeg = (ax, ay, bx, by) => {
            const dx = bx - ax, dy = by - ay, len = Math.hypot(dx, dy);
            if (len < 1e-4) return;
            const x0 = Math.max(0, Math.floor(Math.min(ax, bx) - hw - 1));
            const x1 = Math.min(W - 1, Math.ceil(Math.max(ax, bx) + hw + 1));
            const y0 = Math.max(0, Math.floor(Math.min(ay, by) - hw - 1));
            const y1 = Math.min(H - 1, Math.ceil(Math.max(ay, by) + hw + 1));
            const invL2 = 1 / (len * len);
            for (let py = y0; py <= y1; py++) {
              const sy = py + 0.5;
              for (let px = x0; px <= x1; px++) {
                const sx = px + 0.5;
                const t = Math.max(0, Math.min(1, ((sx - ax) * dx + (sy - ay) * dy) * invL2));
                if (dash.length >= 2) {
                  const dPos = (distAcc + t * len) % (dash[0] + dash[1]);
                  if (dPos > dash[0]) continue;
                }
                const d = Math.hypot(sx - (ax + dx * t), sy - (ay + dy * t));
                if (d > hw + 0.6) continue;
                const cov = Math.max(0, Math.min(1, hw + 0.5 - d));
                const c = sampleStyle(stObj, sx, sy);
                blendPx(buf, W, py * W + px, c[0], c[1], c[2], c[3] * ga * cov);
              }
            }
            distAcc += len;
          };

          for (const sp of subpaths) {
            const pts = sp.pts;
            if (pts.length < 2) continue;
            for (let i = 0; i + 1 < pts.length; i++) drawSeg(pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1]);
            if (sp.closed) drawSeg(pts[pts.length - 1][0], pts[pts.length - 1][1], pts[0][0], pts[0][1]);
          }
        },
        fillText(txt, x, y) {
          self._dirty = true;
          const s = String(txt || '').toUpperCase();
          const fm = String(this.font || '').match(/(\d+(?:\.\d+)?)px/);
          const fpx = fm ? +fm[1] : 16;
          const cell = Math.max(1, fpx / 7);
          const totW = s.length * 6 * cell;
          let ox = x;
          if (this.textAlign === 'center') ox -= totW * 0.5;
          else if (this.textAlign === 'right') ox -= totW;
          for (let ci = 0; ci < s.length; ci++) {
            const g = GLYPHS_5X7[s[ci]];
            if (g) {
              for (let ry = 0; ry < 7; ry++) {
                for (let rx = 0; rx < 5; rx++) {
                  if ((g[ry] >> (4 - rx)) & 1) {
                    this.fillRect(ox + (ci * 6 + rx) * cell, y - 6 * cell + ry * cell, cell * 1.05, cell * 1.05);
                  }
                }
              }
            }
          }
        },
        strokeText() {},
        drawImage() {},
        createImageData(w, h) { return { width: w | 0, height: h | 0, data: new Uint8ClampedArray(Math.max(4, (w | 0) * (h | 0) * 4)) }; },
        getImageData(x, y, w, h) { return { width: w | 0, height: h | 0, data: new Uint8ClampedArray(Math.max(4, (w | 0) * (h | 0) * 4)) }; },
        putImageData(id, dx, dy) {
          if (!id || !id.data) return;
          self._dirty = true;
          const buf = self._ensure(), W = self._w, H = self._h;
          for (let y = 0; y < id.height; y++) {
            const ty = (dy | 0) + y;
            if (ty < 0 || ty >= H) continue;
            for (let x = 0; x < id.width; x++) {
              const tx = (dx | 0) + x;
              if (tx < 0 || tx >= W) continue;
              const si = (y * id.width + x) * 4, di = (ty * W + tx) * 4;
              buf[di] = id.data[si]; buf[di+1] = id.data[si+1]; buf[di+2] = id.data[si+2]; buf[di+3] = id.data[si+3];
            }
          }
        }
      };
      this._ctx = ctx;
      return ctx;
    },
    toPNG() {
      return encodePNG(this._w, this._h, this._ensure());
    },
    toDataURL() {
      return 'data:image/png;base64,' + this.toPNG().toString('base64');
    }
  };
  return cv;
}

class MockBlob {
  constructor(parts, opts) {
    this.type = (opts && opts.type) || '';
    this._buf = Buffer.concat((parts || []).map(p => {
      if (Buffer.isBuffer(p)) return p;
      if (p instanceof ArrayBuffer) return Buffer.from(p);
      if (ArrayBuffer.isView(p)) return Buffer.from(p.buffer, p.byteOffset, p.byteLength);
      return Buffer.from(String(p));
    }));
    this.size = this._buf.length;
  }
}

class MockFileReader {
  readAsArrayBuffer(blob) {
    const ab = blob._buf.buffer.slice(blob._buf.byteOffset, blob._buf.byteOffset + blob._buf.byteLength);
    this.result = ab;
    setImmediate(() => {
      if (typeof this.onloadend === 'function') this.onloadend({ target: this });
      else if (typeof this.onload === 'function') this.onload({ target: this });
    });
  }
  readAsDataURL(blob) {
    this.result = 'data:' + (blob.type || 'application/octet-stream') + ';base64,' + blob._buf.toString('base64');
    setImmediate(() => {
      if (typeof this.onloadend === 'function') this.onloadend({ target: this });
      else if (typeof this.onload === 'function') this.onload({ target: this });
    });
  }
}

function MockImage() { this.width = 64; this.height = 64; this.complete = true; }
Object.defineProperty(MockImage.prototype, 'src', {
  set(v) { this._src = v; if (typeof this.onload === 'function') this.onload(); },
  get() { return this._src || ''; }
});

function createSandbox() {
  const sb = {
    console, Math, Date, JSON, Object, Array, String, Number, Boolean, RegExp, Error, Map, Set, WeakMap, WeakSet, Promise, Symbol,
    parseInt, parseFloat, isNaN, isFinite,
    Uint8Array, Uint8ClampedArray, Int8Array, Uint16Array, Int16Array, Uint32Array, Int32Array, Float32Array, Float64Array, ArrayBuffer, DataView,
    setTimeout: () => 0, clearTimeout: () => {}, setInterval: () => 0, clearInterval: () => {},
    requestAnimationFrame: () => 0, performance: { now: () => 0 },
    Blob: MockBlob, FileReader: MockFileReader,
    Image: MockImage, HTMLImageElement: MockImage, HTMLCanvasElement: function () {},
    location: { search: '', hash: '', pathname: '/', href: 'http://localhost/' },
    navigator: { userAgent: 'node' },
    URLSearchParams: function () { return { get: () => null, has: () => false }; },
    addEventListener: () => {}, removeEventListener: () => {},
    document: {
      createElement(tag) {
        if (String(tag).toLowerCase() === 'canvas') return makeSoftwareCanvas(64, 64);
        return { style: {}, appendChild() {}, removeChild() {}, setAttribute() {}, addEventListener() {}, classList: { add() {}, remove() {}, toggle() {} } };
      },
      createElementNS(_ns, tag) { return this.createElement(tag); },
      getElementById() { return this.createElement('div'); },
      querySelector() { return null; },
      querySelectorAll() { return []; },
      addEventListener() {},
      body: { appendChild() {}, style: {} },
      head: { appendChild() {}, style: {} },
      documentElement: { style: {} }
    }
  };
  sb.window = sb; sb.self = sb; sb.globalThis = sb;
  vm.createContext(sb);
  for (const pf of cfg.preload) {
    vm.runInContext(fs.readFileSync(pf, 'utf8'), sb, { filename: path.basename(pf) });
  }
  vm.runInContext('var scene = new THREE.Group(), renderer = { capabilities: { getMaxAnisotropy: function(){ return 4; } } }; var WATER = { open: function(){ return {}; }, draw: function(){ return new THREE.Group(); } };', sb);
  return sb;
}

const PACK_CACHE = {};
function readPack(texRel) {
  if (!texRel) return {};
  if (PACK_CACHE[texRel]) return PACK_CACHE[texRel];
  const pj = path.join(ROOT, texRel, 'pack.json');
  if (!fs.existsSync(pj)) return (PACK_CACHE[texRel] = {});
  const d = JSON.parse(fs.readFileSync(pj, 'utf8'));
  return (PACK_CACHE[texRel] = d.families || {});
}

function r3(v) { return Math.round((Number.isFinite(v) ? v : 0) * 1000) / 1000; }
function srgbToLin(c) { return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4); }

// Compute planar box UVs in metres from vertex positions and normals (per triangle so seams never stretch!)
function makeBoxUVs(posArr, norArr) {
  const nV = posArr.length / 3;
  const uv = new Float32Array(nV * 2);
  for (let i = 0; i < nV; i += 3) {
    let nx = 0, ny = 0, nz = 0;
    if (norArr && norArr.length >= (i + 3) * 3) {
      nx = Math.abs(norArr[i * 3] + norArr[(i + 1) * 3] + norArr[(i + 2) * 3]);
      ny = Math.abs(norArr[i * 3 + 1] + norArr[(i + 1) * 3 + 1] + norArr[(i + 2) * 3 + 1]);
      nz = Math.abs(norArr[i * 3 + 2] + norArr[(i + 1) * 3 + 2] + norArr[(i + 2) * 3 + 2]);
    } else {
      const ax = posArr[i*3], ay = posArr[i*3+1], az = posArr[i*3+2];
      const bx = posArr[(i+1)*3], by = posArr[(i+1)*3+1], bz = posArr[(i+1)*3+2];
      const cx = posArr[(i+2)*3], cy = posArr[(i+2)*3+1], cz = posArr[(i+2)*3+2];
      nx = Math.abs((by-ay)*(cz-az) - (bz-az)*(cy-ay));
      ny = Math.abs((bz-az)*(cx-ax) - (bx-ax)*(cz-az));
      nz = Math.abs((bx-ax)*(cy-ay) - (by-ay)*(cx-ax));
    }
    const mode = (ny >= nx && ny >= nz) ? 0 : (nx >= nz ? 1 : 2);
    for (let k = 0; k < 3; k++) {
      const vi = i + k;
      const x = posArr[vi * 3], y = posArr[vi * 3 + 1], z = posArr[vi * 3 + 2];
      if (mode === 0) { uv[vi * 2] = x; uv[vi * 2 + 1] = z; }
      else if (mode === 1) { uv[vi * 2] = z; uv[vi * 2 + 1] = y; }
      else { uv[vi * 2] = x; uv[vi * 2 + 1] = y; }
    }
  }
  return uv;
}

function saveCanvasPNG(genTexDir, texName, canvasObj) {
  if (!genTexDir || !canvasObj || typeof canvasObj.toPNG !== 'function') return null;
  fs.mkdirSync(genTexDir, { recursive: true });
  const fn = texName.replace(/[^a-zA-Z0-9._-]/g, '_') + '.png';
  const outP = path.join(genTexDir, fn);
  if (!fs.existsSync(outP)) {
    fs.writeFileSync(outP, canvasObj.toPNG());
  }
  return fn;
}

// Measure bounding box of built parts
function measureParts(parts) {
  let minX = Infinity, minY = Infinity, minZ = Infinity;
  let maxX = -Infinity, maxY = -Infinity, maxZ = -Infinity;
  let totalTris = 0;
  for (const pt of parts) {
    const pa = pt.geo.attributes.position.array;
    const idx = pt.geo.index ? pt.geo.index.array : null;
    totalTris += idx ? (idx.length / 3) : (pa.length / 9);
    for (let i = 0; i < pa.length; i += 3) {
      const x = pa[i], y = pa[i + 1], z = pa[i + 2];
      if (!Number.isFinite(x) || !Number.isFinite(y) || !Number.isFinite(z)) continue;
      if (x < minX) minX = x; if (x > maxX) maxX = x;
      if (y < minY) minY = y; if (y > maxY) maxY = y;
      if (z < minZ) minZ = z; if (z > maxZ) maxZ = z;
    }
  }
  if (!Number.isFinite(minX)) return { minX: -1, minY: 0, minZ: -1, maxX: 1, maxY: 1, maxZ: 1, w: 2, d: 2, h: 1, draft: 0, tris: 0 };
  return {
    minX: r3(minX), minY: r3(minY), minZ: r3(minZ),
    maxX: r3(maxX), maxY: r3(maxY), maxZ: r3(maxZ),
    w: r3(Math.max(0.2, maxX - minX)),
    d: r3(Math.max(0.2, maxZ - minZ)),
    h: r3(Math.max(0.2, maxY - Math.min(0, minY))),
    airH: r3(Math.max(0.1, maxY)),
    draft: r3(Math.max(0, -minY)),
    tris: Math.round(totalTris)
  };
}

// Extract emissive cluster centroids when explicit lamps aren't present
function extractEmissiveFixtures(parts, maxFix) {
  const out = [];
  for (const pt of parts) {
    const ex = (pt.mat && pt.mat.userData) || {};
    if (!ex.emissive) continue;
    const pa = pt.geo.attributes.position.array;
    const ca = pt.geo.attributes.color ? pt.geo.attributes.color.array : null;
    const idx = pt.geo.index ? pt.geo.index.array : null;
    const nTri = idx ? Math.floor(idx.length / 3) : Math.floor(pa.length / 9);
    if (nTri <= 0 || nTri > 4000) continue;
    const cells = new Map();
    for (let ti = 0; ti < nTri; ti++) {
      const i0 = (idx ? idx[ti * 3] : ti * 3) * 3;
      const cx = pa[i0], cy = pa[i0 + 1], cz = pa[i0 + 2];
      const ck = Math.round(cx * 0.5) + ',' + Math.round(cy * 0.5) + ',' + Math.round(cz * 0.5);
      let c = cells.get(ck);
      if (!c) { c = { sx: 0, sy: 0, sz: 0, cr: 0, cg: 0, cb: 0, n: 0 }; cells.set(ck, c); }
      c.sx += cx; c.sy += cy; c.sz += cz;
      c.cr += ca ? ca[i0] : 1; c.cg += ca ? ca[i0 + 1] : 0.85; c.cb += ca ? ca[i0 + 2] : 0.5;
      c.n++;
    }
    for (const c of cells.values()) {
      if (out.length >= (maxFix || 8)) break;
      out.push({
        pos: [r3(c.sx / c.n), r3(c.sy / c.n), r3(c.sz / c.n)],
        dir: [0, 0, 1],
        kind: 'lantern',
        color: [r3(c.cr / c.n), r3(c.cg / c.n), r3(c.cb / c.n)],
        range: 10.0,
        amp: 1.1
      });
    }
  }
  return out;
}

// Convert non-indexed or indexed BufferGeometry into indexed BufferGeometry for GLTFExporter
function ensureIndexed(THREE, geo) {
  if (!geo.index) {
    const cnt = geo.attributes.position.count;
    const Arr = cnt > 65535 ? Uint32Array : Uint16Array;
    const idx = new Arr(cnt);
    for (let i = 0; i < cnt; i++) idx[i] = i;
    geo.setIndex(new THREE.BufferAttribute(idx, 1));
  }
  return geo;
}

// Rotate entire Group around Y by -PI/2 so +X bow becomes +Z bow (matching mechs, vehicles & port ships!)
function rotateBowPlusXToPlusZ(THREE, grp) {
  const m = new THREE.Matrix4().makeRotationY(-Math.PI / 2);
  const wrap = new THREE.Group();
  wrap.add(grp);
  grp.applyMatrix4(m);
  wrap.updateMatrixWorld(true);
  return wrap;
}

// ==============================================================================
// COLLECTION 1: RINGSEA (+ DALAB + CANAL + XANADU LAKECRAFT)
// ==============================================================================
function loadRingseaCollection(genTexDir) {
  const pieces = [];
  const builders = {};

  // 1a. Ring Sea (41 core + 3 Dalab opt)
  const sbRs = createSandbox();
  vm.runInContext(fs.readFileSync(cfg.sources.ringsea, 'utf8') + '\n;globalThis._RS = RS; globalThis._RSMAT = RSMAT;', sbRs);
  const rsPack = readPack('kits/ringsea/tex');
  const RS_FAM_MAP = { woodI: 'wood', paktong: 'metal' };

  for (const key of sbRs._RS.order) {
    const D = sbRs._RS.defs[key];
    const tags = D.tags || {};
    pieces.push({
      key,
      name: D.name || key,
      culture: D.culture || 'islander',
      family: (Array.isArray(tags.type) ? tags.type[0] : tags.type) || 'vessel',
      role: tags.role || 'watercraft',
      propulsion: [].concat(tags.propulsion || []),
      hull: tags.hull || 'monohull',
      crew: tags.crew || 2,
      wealth: tags.wealth || 'middle',
      blurb: D.blurb || '',
      w: r3(D.B || 6),
      d: r3(D.L || 16),
      h: r3(D.H || 8),
      draft: 1.5,
      deckY: 1.0,
      variants: 1,
      variantNames: ['Standard'],
      waterline: true
    });
    builders[key] = (v, THREE_OUT) => {
      const built = D.build();
      if (!built || !built.group) return null;
      const rotWrap = rotateBowPlusXToPlusZ(sbRs.THREE, built.group);
      const flat = sbRs.KCITY.flattenProto(rotWrap, {});
      if (!flat || !flat.parts.length) return null;
      const outParts = [];
      for (const pt of flat.parts) {
        const srcMat = pt.mat;
        let mk = '';
        for (const rk of Object.keys(sbRs._RSMAT)) {
          if (sbRs._RSMAT[rk] === srcMat) { mk = rk; break; }
        }
        // Check if cloned rsAuxMat
        if (!mk && built.group.userData && built.group.userData.rsAuxMats) {
          for (const rk of Object.keys(built.group.userData.rsAuxMats)) {
            if (built.group.userData.rsAuxMats[rk] === srcMat) { mk = rk; break; }
          }
        }
        const isSail = mk.startsWith('sail:');
        const isGlow = mk === 'glow' || mk === 'ember';
        const isFoam = mk === 'foam' || mk === 'foamT';
        const famKey = RS_FAM_MAP[mk] || mk;
        const F = rsPack[famKey] || null;

        // CRITICAL FIX: rsSail stores wind flutter vector (0.5 + 0.5*D) in vertex colors!
        // Reset sail vertex colors to pure white (1,1,1) and save its 2D painted canvas to gen_tex!
        let genTexFile = null;
        if (isSail) {
          const colAttr = pt.geo.attributes.color;
          if (colAttr) {
            colAttr.array.fill(1.0);
          }
          if (srcMat && srcMat.map && srcMat.map.image) {
            genTexFile = saveCanvasPNG(genTexDir, 'rs_' + mk.replace(':', '_'), srcMat.map.image);
          }
        }

        const geo = new THREE_OUT.BufferGeometry();
        for (const an of ['position', 'normal', 'uv', 'color']) {
          if (pt.geo.attributes[an]) {
            geo.setAttribute(an, new THREE_OUT.BufferAttribute(new Float32Array(pt.geo.attributes[an].array), pt.geo.attributes[an].itemSize));
          }
        }
        geo.setIndex(new THREE_OUT.BufferAttribute(
          pt.geo.attributes.position.count > 65535 ? new Uint32Array(pt.geo.index.array) : new Uint16Array(pt.geo.index.array), 1
        ));

        const cmat = new THREE_OUT.MeshStandardMaterial({
          color: isFoam ? new THREE_OUT.Color(0xe8f4f4) : new THREE_OUT.Color(0xffffff),
          roughness: F ? 1.0 : (srcMat && srcMat.roughness != null ? srcMat.roughness : 0.82),
          metalness: F ? (F.metal || 0) : (srcMat && srcMat.metalness != null ? srcMat.metalness : 0.0),
          side: THREE_OUT.DoubleSide,
          transparent: isFoam,
          opacity: isFoam ? 0.36 : 1.0,
          vertexColors: !isSail && !isFoam
        });
        if (isGlow) {
          cmat.emissive = new THREE_OUT.Color(0xffb858);
          cmat.emissiveIntensity = 1.6;
        }
        cmat.name = 'rs.' + (mk || 'wood');
        cmat.userData = {
          collection: 'ringsea',
          texDir: F ? 'kits/ringsea/tex' : null,
          fam: F ? famKey : (mk || 'wood'),
          lib: F ? F.lib : null,
          genTex: genTexFile,
          uvScale: F && F.scale ? [r3(1 / F.scale[0]), r3(1 / F.scale[1])] : [1, 1],
          gain: 1.0,
          tint: !isSail && !isFoam,
          doubleSided: true,
          alphaCutout: isSail ? 0.5 : 0.0,
          glass: false,
          emissive: isGlow,
          foam: isFoam,
          nonStructural: isSail || isFoam || isGlow || mk === 'rope' || mk === 'cloth' || mk === 'silk'
        };
        outParts.push({ geo, mat: cmat });
      }
      const m = measureParts(outParts);
      const fixtures = extractEmissiveFixtures(outParts, 6);
      if (!fixtures.length) {
        // Add warm bow & stern navigation lanterns above deck
        const dy = Number.isFinite(built.deckY) ? built.deckY : Math.max(0.6, m.airH * 0.25);
        fixtures.push({ pos: [0, r3(dy + 1.1), r3(m.maxZ * 0.72)], dir: [0, 0, 1], kind: 'lantern', color: [1.0, 0.72, 0.34], range: 11.0, amp: 1.0 });
        fixtures.push({ pos: [0, r3(dy + 1.3), r3(m.minZ * 0.72)], dir: [0, 0, -1], kind: 'lantern', color: [1.0, 0.68, 0.30], range: 11.0, amp: 0.95 });
      }
      return { parts: outParts, deckY: r3(Number.isFinite(built.deckY) ? built.deckY : 0.8), draft: m.draft, fixtures };
    };
  }

  // 1b. Eternian State Canal Vessels (3 vessels, multi-variant cargo!)
  const sbTr = createSandbox();
  vm.runInContext(fs.readFileSync(cfg.sources.transit, 'utf8') + '\n;globalThis._KCANAL = KCANAL;', sbTr);
  const etPack = readPack('kits/eternian/tex');
  const ET_FAM_ALIAS = { timber: 'wood', planks: 'wood', lime: 'plaster', celadon: 'tile', reed: 'thatch', earth: 'soil', lead: 'metal', gold: 'bronze' };
  for (const key of sbTr._KCANAL.vessels.order) {
    const D = sbTr._KCANAL.vessels.defs[key];
    const nv = key === 'et_canal_barge' ? 4 : (key === 'et_tow_scow' ? 2 : 1);
    const vNames = key === 'et_canal_barge'
      ? ['Rice & Celadon', 'Porcelain Crates', 'Anthracite Coal', 'Assay Chests']
      : (key === 'et_tow_scow' ? ['Kaolin Clay', 'Coal Load'] : ['Official']);
    const tags = D.tags || {};
    pieces.push({
      key,
      name: D.name,
      culture: D.culture || 'eternian',
      family: D.kind || 'barge',
      role: tags.role || 'canal-barge',
      propulsion: [].concat(tags.propulsion || []),
      hull: tags.hull || 'monohull',
      crew: tags.crew || 3,
      wealth: tags.wealth || 'middle',
      blurb: D.blurb || '',
      w: r3(D.B),
      d: r3(D.L),
      h: r3(D.H),
      draft: r3(D.draft || 0.8),
      deckY: 0.55,
      variants: nv,
      variantNames: vNames,
      waterline: true
    });
    builders[key] = (v, THREE_OUT) => {
      const built = sbTr._KCANAL.buildVessel(key, { v });
      if (!built || !built.group) return null;
      const rotWrap = rotateBowPlusXToPlusZ(sbTr.THREE, built.group);
      const flat = sbTr.KCITY.flattenProto(rotWrap, {});
      if (!flat || !flat.parts.length) return null;
      const outParts = [];
      for (const pt of flat.parts) {
        const rawFam = String((pt.mat && pt.mat.userData && pt.mat.userData.fam) || (pt.mat && pt.mat.name) || 'wood').replace(/^tr\./, '');
        const famKey = ET_FAM_ALIAS[rawFam] || rawFam;
        const F = etPack[famKey] || rsPack[famKey] || null;
        const tDir = etPack[famKey] ? 'kits/eternian/tex' : (rsPack[famKey] ? 'kits/ringsea/tex' : null);
        const isGlass = rawFam === 'glass';
        const geo = new THREE_OUT.BufferGeometry();
        for (const an of ['position', 'normal', 'uv', 'color']) {
          if (pt.geo.attributes[an]) geo.setAttribute(an, new THREE_OUT.BufferAttribute(new Float32Array(pt.geo.attributes[an].array), pt.geo.attributes[an].itemSize));
        }
        geo.setIndex(new THREE_OUT.BufferAttribute(new Uint16Array(pt.geo.index.array), 1));
        if (!geo.attributes.uv) {
          geo.setAttribute('uv', new THREE_OUT.BufferAttribute(makeBoxUVs(geo.attributes.position.array, geo.attributes.normal ? geo.attributes.normal.array : null), 2));
        }
        // KCANAL G.bucket stores sRGB hex via THREE.Color -> linearize vertex colors!
        if (geo.attributes.color) {
          const ca = geo.attributes.color.array;
          for (let ci = 0; ci < ca.length; ci++) ca[ci] = srgbToLin(ca[ci]);
        }
        const cmat = new THREE_OUT.MeshStandardMaterial({
          color: new THREE_OUT.Color(0xffffff),
          roughness: isGlass ? 0.18 : 0.8,
          metalness: (rawFam === 'bronze' || rawFam === 'gold' || rawFam === 'lead') ? 0.65 : 0.0,
          side: THREE_OUT.DoubleSide,
          vertexColors: true
        });
        if (isGlass) {
          cmat.emissive = new THREE_OUT.Color(0xffb454);
          cmat.emissiveIntensity = 1.2;
        }
        cmat.name = 'et.' + rawFam;
        cmat.userData = {
          collection: 'ringsea',
          texDir: tDir,
          fam: F ? famKey : rawFam,
          lib: F ? F.lib : null,
          uvScale: F && F.scale ? [r3(1 / F.scale[0]), r3(1 / F.scale[1])] : [0.5, 0.5],
          gain: 1.0,
          tint: true,
          doubleSided: true,
          alphaCutout: 0.0,
          glass: false,
          emissive: isGlass,
          nonStructural: isGlass
        };
        outParts.push({ geo, mat: cmat });
      }
      const m = measureParts(outParts);
      return {
        parts: outParts,
        deckY: r3(built.deckY || 0.55),
        draft: m.draft,
        fixtures: [{ pos: [0, 1.25, r3(m.maxZ * 0.85)], dir: [0, 0, 1], kind: 'lantern', color: [1.0, 0.74, 0.36], range: 10.0, amp: 1.05 }]
      };
    };
  }

  // 1c. Xanadu Lake & River Craft (4 vessels, already +Z bow, y=0 waterline!)
  const sbXa = createSandbox();
  vm.runInContext(fs.readFileSync(cfg.sources.xanadu, 'utf8') + '\n;globalThis._XAK = XAK;', sbXa);
  const xaPack = readPack('kits/xanadu/tex');
  for (const key of ['xa_dugout', 'xa_launch', 'xa_lake_barge', 'xa_ferry_raft']) {
    const D = sbXa._XAK && sbXa._XAK.VERN && sbXa._XAK.VERN.defs[key];
    if (!D) continue;
    const tags = D.tags || {};
    const nv = D.nv || 1;
    pieces.push({
      key,
      name: 'Xanadu ' + (D.name || key),
      culture: 'xanadu',
      family: (Array.isArray(tags.type) ? tags.type[0] : tags.type) || 'ferry',
      role: tags.role || 'lake-craft',
      propulsion: [].concat(tags.propulsion || ['sail']),
      hull: tags.hull || 'monohull',
      crew: tags.crew || 2,
      wealth: tags.wealth || 'middle',
      blurb: 'Erewhon & High Rift lake craft (' + (tags.role || key) + ').',
      w: r3(D.fw || D.w || 4),
      d: r3(D.fd || D.d || 12),
      h: r3(D.h || 5),
      draft: 0.6,
      deckY: 0.45,
      variants: nv,
      variantNames: Array.from({ length: nv }, (_, i) => 'Variant ' + (i + 1)),
      waterline: true
    });
    builders[key] = (v, THREE_OUT) => {
      const grp = sbXa._XAK.proto(key, v);
      if (!grp) return null;
      const flat = sbXa.KCITY.flattenProto(grp, { pack: 'xanadu' });
      if (!flat || !flat.parts.length) return null;
      const outParts = [];
      for (const pt of flat.parts) {
        const mud = (pt.mat && pt.mat.userData) || {};
        const famKey = mud.fam || 'wood';
        const F = xaPack[famKey] || rsPack[famKey] || null;
        const tDir = xaPack[famKey] ? 'kits/xanadu/tex' : (rsPack[famKey] ? 'kits/ringsea/tex' : null);
        const geo = new THREE_OUT.BufferGeometry();
        for (const an of ['position', 'normal', 'uv', 'color']) {
          if (pt.geo.attributes[an]) geo.setAttribute(an, new THREE_OUT.BufferAttribute(new Float32Array(pt.geo.attributes[an].array), pt.geo.attributes[an].itemSize));
        }
        geo.setIndex(new THREE_OUT.BufferAttribute(new Uint16Array(pt.geo.index.array), 1));
        const mc = (pt.mat && pt.mat.color) ? pt.mat.color : { r: 1, g: 1, b: 1 };
        const cmat = new THREE_OUT.MeshStandardMaterial({
          color: new THREE_OUT.Color(mc.r, mc.g, mc.b),
          roughness: (pt.mat && pt.mat.roughness != null) ? pt.mat.roughness : 0.82,
          metalness: (pt.mat && pt.mat.metalness != null) ? pt.mat.metalness : 0.0,
          side: THREE_OUT.DoubleSide,
          vertexColors: true
        });
        cmat.name = 'xa.' + famKey;
        cmat.userData = {
          collection: 'ringsea',
          texDir: tDir,
          fam: famKey,
          lib: F ? F.lib : null,
          uvScale: F && F.scale && mud.uvK != null ? [r3(1 / F.scale[0]), r3(1 / F.scale[1])] : [1, 1],
          gain: 1.0,
          tint: true,
          doubleSided: true,
          alphaCutout: 0.0,
          glass: false,
          emissive: false,
          nonStructural: false
        };
        outParts.push({ geo, mat: cmat });
      }
      const m = measureParts(outParts);
      return {
        parts: outParts,
        deckY: 0.45,
        draft: m.draft,
        fixtures: [{ pos: [0, 1.1, r3(m.maxZ * 0.7)], dir: [0, 0, 1], kind: 'lantern', color: [1.0, 0.74, 0.36], range: 9.0, amp: 0.9 }]
      };
    };
  }

  return { pieces, builders };
}

// ==============================================================================
// COLLECTION 2: PORT-SHIPS (5 MONUMENTAL ANCIENT VESSELS)
// ==============================================================================
function loadPortShipsCollection(genTexDir) {
  const sb = createSandbox();
  vm.runInContext(
    fs.readFileSync(cfg.sources['port-ships'], 'utf8') +
    '\n;globalThis._PORT_REG = PORT_REG; globalThis._portVesselKeys = portVesselKeys; globalThis._MAT = MAT; globalThis._KIT = KIT; globalThis._PB = PB; globalThis._REG = REG; globalThis._pbFlush = pbFlush; globalThis._kbake = kbake;',
    sb
  );
  // Stamp MAT names onto materials
  for (const mk of Object.keys(sb._MAT || {})) {
    const m = sb._MAT[mk];
    if (m && m.userData) m.userData.fam = mk;
  }
  const portPack = readPack('kits/port/tex');
  const PORT_FAM_MAP = {
    vsHull: ['white', 8], vsHullG: ['white', 8], vsDeck: ['whiteWorn', 8], vsHatch: ['whiteWorn', 8],
    vsDeckR: ['rust', 8], vsRust: ['rust', 8], vsBootRu: ['rust', 8], slLow: ['whiteWorn', 8], slLowR: ['rust', 8],
    vsSoil: ['concrete', 7.8], vsGreen: ['concrete', 7.8], white: ['white', 8], rust: ['rust', 8],
    concrete: ['concrete', 7.8], concreteR: ['concreteR', 7.8], pkPaint: ['white', 4], pkRust: ['rust', 4],
    pkConc: ['concrete', 4], plank: ['timber', 2], shantyBox: ['corrugate', 2], shantyRoof: ['corrugate', 2],
    patchSheet: ['corrugate', 2], patchBoard: ['timber', 2], patchPlate: ['rust', 2]
  };

  const pieces = [];
  const builders = {};
  const DECAY_MAP = [0, 3, 1]; // v0 = Intact Ancient, v1 = Reclaimed Floating Town, v2 = Ruined Hulk
  const DECAY_NAMES = ['Intact (Ancient)', 'Reclaimed (Floating Town)', 'Ruined (Aground)'];

  for (const key of sb._portVesselKeys()) {
    const V = sb._PORT_REG.vessel[key];
    const airH = key === 'slCarrier' ? 48 : (key === 'slSub' ? 18 : (key === 'vsGiant' ? 62 : (key === 'vsPanamax' ? 46 : 34)));
    pieces.push({
      key,
      name: 'Ancient ' + V.name,
      culture: 'ancient',
      family: key.startsWith('sl') ? 'warship' : 'cargo',
      role: key === 'slCarrier' ? 'drone-carrier' : (key === 'slSub' ? 'submarine' : 'container-ship'),
      propulsion: ['engine'],
      hull: 'monohull',
      crew: key === 'vsGiant' ? 28 : 40,
      wealth: 'rich',
      blurb: `${V.length}x${V.beam} m Ancient marine vessel (draft ${V.draft} m) in intact, reclaimed floating-town, and ruined states.`,
      w: r3(V.beam),
      d: r3(V.length),
      h: r3(airH),
      draft: r3(V.draft),
      deckY: r3(V.deckY || V.moorY || 10),
      variants: 2,
      variantNames: DECAY_NAMES.slice(0, 2),
      waterline: true
    });

    builders[key] = (v, THREE_OUT) => {
      const d = DECAY_MAP[v % DECAY_MAP.length];
      const G = new sb.THREE.Group();
      sb._KIT.order.forEach(n => { sb._KIT.items[n].length = 0; sb._KIT.meshes[n] = null; });
      for (const bk in sb._PB) delete sb._PB[bk];
      sb._REG.length = 0;
      V.build(G, 0, 0, 0, { key, d, heading: 0 });
      sb._pbFlush();
      sb._kbake(G);
      const flat = sb.KCITY.flattenProto(G, {});
      if (!flat || !flat.parts.length) return null;

      const outParts = [];
      for (const pt of flat.parts) {
        const srcMat = pt.mat;
        const rawFam = String((srcMat && srcMat.userData && srcMat.userData.fam) || (srcMat && srcMat.name) || 'white');
        const isDeckCanvas = rawFam === 'slDeck' || rawFam === 'slDeckR';
        let genTexFile = null;
        if (isDeckCanvas && srcMat && srcMat.map && srcMat.map.image) {
          genTexFile = saveCanvasPNG(genTexDir, 'port_' + rawFam, srcMat.map.image);
        }
        const mapped = PORT_FAM_MAP[rawFam];
        const famKey = mapped ? mapped[0] : rawFam;
        const ancTile = mapped ? mapped[1] : 8;
        const F = (!isDeckCanvas && portPack[famKey]) ? portPack[famKey] : null;
        const isGlass = /glass|pane|winIntact/i.test(rawFam);
        const isGlow = /^(dot|strip|glow|cyan)$/i.test(rawFam) || !!(srcMat && srcMat.isMeshBasicMaterial && rawFam !== 'vsVoid');

        const geo = new THREE_OUT.BufferGeometry();
        for (const an of ['position', 'normal', 'uv', 'color']) {
          if (pt.geo.attributes[an]) geo.setAttribute(an, new THREE_OUT.BufferAttribute(new Float32Array(pt.geo.attributes[an].array), pt.geo.attributes[an].itemSize));
        }
        const Arr = pt.geo.attributes.position.count > 65535 ? Uint32Array : Uint16Array;
        geo.setIndex(new THREE_OUT.BufferAttribute(new Arr(pt.geo.index.array), 1));
        if (!geo.attributes.uv) {
          geo.setAttribute('uv', new THREE_OUT.BufferAttribute(makeBoxUVs(geo.attributes.position.array, geo.attributes.normal ? geo.attributes.normal.array : null), 2));
        }

        const mc = (srcMat && srcMat.color) ? srcMat.color : { r: 1, g: 1, b: 1 };
        const cmat = new THREE_OUT.MeshStandardMaterial({
          color: new THREE_OUT.Color(mc.r, mc.g, mc.b),
          roughness: isGlass ? 0.08 : ((srcMat && srcMat.roughness != null) ? srcMat.roughness : 0.78),
          metalness: isGlass ? 0.25 : (F ? (F.metal || 0) : ((srcMat && srcMat.metalness != null) ? srcMat.metalness : 0.15)),
          side: THREE_OUT.DoubleSide,
          transparent: isGlass,
          opacity: isGlass ? 0.35 : 1.0,
          vertexColors: true
        });
        if (isGlow) {
          cmat.emissive = new THREE_OUT.Color(mc.r, mc.g, mc.b);
          cmat.emissiveIntensity = 1.6;
        }
        cmat.name = 'port.' + rawFam;
        cmat.userData = {
          collection: 'port-ships',
          texDir: F ? 'kits/port/tex' : null,
          fam: F ? famKey : rawFam,
          lib: F ? F.lib : null,
          genTex: genTexFile,
          uvScale: F && F.scale ? [r3(ancTile / F.scale[0]), r3(ancTile / F.scale[1])] : [1, 1],
          gain: 1.0,
          tint: !isDeckCanvas,
          doubleSided: true,
          alphaCutout: 0.0,
          glass: isGlass,
          emissive: isGlow,
          nonStructural: isGlass || isGlow
        };
        outParts.push({ geo, mat: cmat });
      }
      const m = measureParts(outParts);
      const fixtures = extractEmissiveFixtures(outParts, 8);
      return { parts: outParts, deckY: r3(V.deckY || V.moorY || 10), draft: m.draft, fixtures };
    };
  }
  return { pieces, builders };
}

// ==============================================================================
// COLLECTION 3 & 4: MECHS & EXTRAPLANAR WALKERS (SKINNED-MESH IK POSE BAKER!)
// ==============================================================================
function loadMechStyleCollection(colId, srcFile, globalSym, genTexDir) {
  const sb = createSandbox();
  vm.runInContext(fs.readFileSync(srcFile, 'utf8') + `\n;globalThis._API = ${globalSym};`, sb);
  const API = sb._API;
  const mechPack = readPack('kits/mechs/tex');
  // Register sunbanner & banner so KM uses them where requested
  API.useTextures({
    banner: { src: 'banner.albedo.webp', cell: 0.9 },
    sunbanner: { src: 'sunbanner.albedo.webp', size: [2.0, 1.8] }
  });

  const MECH_LOOK = {
    plate: [0.62, 0.25], livery: [0.58, 0.20], metal: [0.45, 0.60],
    bronze: [0.34, 0.75], cloth: [0.92, 0.0], hair: [0.70, 0.0]
  };
  const CULT_TILE = { ancient: 1.6, stalker: 1.4 };

  const pieces = [];
  const builders = {};
  for (const E of API.list()) {
    const tags = E.tags || {};
    pieces.push({
      key: E.key,
      name: E.name,
      culture: E.culture || (colId === 'extraplanar' ? 'extraplanar' : 'iziz'),
      family: (Array.isArray(tags.type) ? tags.type[0] : tags.type) || 'mech',
      role: E.role || tags.role || 'walker',
      drive: tags.drive || 'biped',
      pilot: tags.pilot || 'none',
      weapon: [].concat(tags.weapon || []),
      crew: tags.crew != null ? tags.crew : 1,
      blurb: E.lore || E.origin || E.role || '',
      w: r3(E.w || 3),
      d: r3(E.d || 3),
      h: r3(E.h || 4),
      draft: 0,
      deckY: 0,
      variants: E.variants || 1,
      variantNames: (E.variantNames && E.variantNames.length) ? E.variantNames : ['Standard'],
      waterline: false
    });

    builders[E.key] = (v, THREE_OUT) => {
      const grp = API.build(E.key, { variant: v, seed: 1, linear: true });
      if (!grp) return null;
      // Settle IK legs onto y = 0 and drape cloth banners!
      API.update(grp, 0.02, { ground: () => 0 });
      grp.updateMatrixWorld(true);

      const outParts = [];
      const tileMult = CULT_TILE[E.culture] || 1.0;
      const v3 = new sb.THREE.Vector3(), n3 = new sb.THREE.Vector3();
      const bm0 = new sb.THREE.Matrix4(), nm3 = new sb.THREE.Matrix3();

      grp.traverse(o => {
        if (!o.isMesh || !o.geometry || !o.geometry.attributes.position) return;
        if (o.visible === false) return;

        if (o.isSkinnedMesh && o.skeleton) {
          o.skeleton.update();
          const bName = String(o.name || '').replace(/^mesh:/, '') || 'plate';
          const srcGeo = o.geometry;
          const pos = srcGeo.attributes.position;
          const nor = srcGeo.attributes.normal;
          const col = srcGeo.attributes.color;
          const si = srcGeo.attributes.skinIndex;
          const sw = srcGeo.attributes.skinWeight;
          const cnt = pos.count;

          // Compute triplanar UVs in BIND-POSE space before skinning (matches mechs-runtime.js vDetP = position!)
          const bindUV = makeBoxUVs(pos.array, nor ? nor.array : null);
          const outP = new Float32Array(cnt * 3);
          const outN = new Float32Array(cnt * 3);
          const outC = new Float32Array(cnt * 3);

          const bones = o.skeleton.bones;
          const binv = o.skeleton.boneInverses;
          const boneMats = bones.map((bn, bi) => new sb.THREE.Matrix4().multiplyMatrices(bn.matrixWorld, binv[bi]));

          for (let i = 0; i < cnt; i++) {
            const px = pos.getX(i), py = pos.getY(i), pz = pos.getZ(i);
            const nx = nor ? nor.getX(i) : 0, ny = nor ? nor.getY(i) : 1, nz = nor ? nor.getZ(i) : 0;
            let sx = 0, sy = 0, sz = 0, snx = 0, sny = 0, snz = 0;
            for (let k = 0; k < 4; k++) {
              const wt = sw.array[i * 4 + k];
              if (wt <= 1e-5) continue;
              const bi = si.array[i * 4 + k];
              const M = boneMats[bi] || bm0;
              v3.set(px, py, pz).applyMatrix4(M);
              sx += v3.x * wt; sy += v3.y * wt; sz += v3.z * wt;
              nm3.getNormalMatrix(M);
              n3.set(nx, ny, nz).applyMatrix3(nm3);
              snx += n3.x * wt; sny += n3.y * wt; snz += n3.z * wt;
            }
            const nl = Math.hypot(snx, sny, snz) || 1;
            outP[i * 3] = sx; outP[i * 3 + 1] = sy; outP[i * 3 + 2] = sz;
            outN[i * 3] = snx / nl; outN[i * 3 + 1] = sny / nl; outN[i * 3 + 2] = snz / nl;
            outC[i * 3] = col ? col.getX(i) : 1;
            outC[i * 3 + 1] = col ? col.getY(i) : 1;
            outC[i * 3 + 2] = col ? col.getZ(i) : 1;
          }

          const geo = new THREE_OUT.BufferGeometry();
          geo.setAttribute('position', new THREE_OUT.BufferAttribute(outP, 3));
          geo.setAttribute('normal', new THREE_OUT.BufferAttribute(outN, 3));
          geo.setAttribute('uv', new THREE_OUT.BufferAttribute(bindUV, 2));
          geo.setAttribute('color', new THREE_OUT.BufferAttribute(outC, 3));
          ensureIndexed(THREE_OUT, geo);

          const isGlass = bName === 'glass';
          const isGlow = bName === 'glow';
          const F = (!isGlass && !isGlow && colId === 'mechs') ? (mechPack[bName] || null) : null;
          const lk = MECH_LOOK[bName] || [0.62, 0.25];
          const mean = (F && F.tint && F.tint.mean) ? F.tint.mean : 0.6;
          const gain = F ? r3(1 / Math.max(0.05, Math.pow(mean, 2.2))) : 1.0;

          const cmat = new THREE_OUT.MeshStandardMaterial({
            color: new THREE_OUT.Color(0xffffff),
            roughness: isGlass ? 0.06 : lk[0],
            metalness: isGlass ? 0.30 : lk[1],
            side: THREE_OUT.DoubleSide,
            transparent: isGlass,
            opacity: isGlass ? 0.38 : 1.0,
            vertexColors: true
          });
          if (isGlow) {
            cmat.emissive = new THREE_OUT.Color(0xffffff);
            cmat.emissiveIntensity = 1.8;
          }
          cmat.name = colId + '.' + bName;
          cmat.userData = {
            collection: colId,
            texDir: F ? 'kits/mechs/tex' : null,
            fam: F ? bName : bName,
            lib: F ? F.lib : null,
            uvScale: F && F.scale ? [r3(tileMult / F.scale[0]), r3(tileMult / F.scale[1])] : [1, 1],
            gain,
            roughness: lk[0],
            metalness: lk[1],
            tint: true,
            doubleSided: true,
            alphaCutout: 0.0,
            glass: isGlass,
            emissive: isGlow,
            nonStructural: isGlass || isGlow
          };
          outParts.push({ geo, mat: cmat });
        } else {
          // Cloth banner hung on bone!
          const srcGeo = o.geometry.index ? o.geometry.toNonIndexed() : o.geometry.clone();
          srcGeo.applyMatrix4(o.matrixWorld);
          const cnt = srcGeo.attributes.position.count;
          const colArr = new Float32Array(cnt * 3);
          colArr.fill(1.0);
          const geo = new THREE_OUT.BufferGeometry();
          geo.setAttribute('position', new THREE_OUT.BufferAttribute(new Float32Array(srcGeo.attributes.position.array), 3));
          geo.setAttribute('normal', new THREE_OUT.BufferAttribute(new Float32Array(srcGeo.attributes.normal.array), 3));
          if (srcGeo.attributes.uv) geo.setAttribute('uv', new THREE_OUT.BufferAttribute(new Float32Array(srcGeo.attributes.uv.array), 2));
          geo.setAttribute('color', new THREE_OUT.BufferAttribute(colArr, 3));
          ensureIndexed(THREE_OUT, geo);

          const tex = o.material && o.material.map;
          let fam = 'banner', tDir = null, genTexFile = null;
          let uvScale = [1, 1], uvOffset = [0, 0];
          if (tex && tex.repeat) uvScale = [r3(tex.repeat.x), r3(tex.repeat.y)];
          if (tex && tex.offset) uvOffset = [r3(tex.offset.x), r3(tex.offset.y)];
          if (tex && tex.image && typeof tex.image.toPNG === 'function') {
            genTexFile = saveCanvasPNG(genTexDir, `banner_${E.key}_v${v}_${outParts.length}`, tex.image);
          } else if (tex && tex.image && tex.image.src && String(tex.image.src).includes('sunbanner')) {
            fam = 'sunbanner'; tDir = 'kits/mechs/tex';
          } else if (tex) {
            fam = 'banner'; tDir = 'kits/mechs/tex';
          }

          const cmat = new THREE_OUT.MeshStandardMaterial({
            color: new THREE_OUT.Color(0xffffff),
            roughness: 0.92,
            metalness: 0.0,
            side: THREE_OUT.DoubleSide,
            vertexColors: false
          });
          cmat.name = colId + '.banner.' + outParts.length;
          cmat.userData = {
            collection: colId,
            texDir: tDir,
            fam,
            genTex: genTexFile,
            uvScale,
            uvOffset,
            gain: 1.0,
            roughness: 0.92,
            metalness: 0.0,
            tint: false,
            doubleSided: true,
            alphaCutout: 0.0,
            glass: false,
            emissive: false,
            nonStructural: true
          };
          outParts.push({ geo, mat: cmat });
        }
      });

      // Shift down slightly only if IK planted feet left any tiny float > 2cm
      const m0 = measureParts(outParts);
      let dy = 0;
      if (Math.abs(m0.minY) > 0.03 && !E.key.includes('wasp') && !E.key.includes('haloed')) {
        dy = -m0.minY;
        for (const pt of outParts) {
          const pa = pt.geo.attributes.position.array;
          for (let i = 1; i < pa.length; i += 3) pa[i] += dy;
        }
      }
      const fixtures = extractEmissiveFixtures(outParts, 6);
      // the places aboard (KratorMechs.seats: pilot, rider, gunner) in the piece's space (the same shift), for KMechCrew
      const seats = (typeof API.seats === 'function' ? API.seats(grp) : []).map(q => ({ id: q.id, role: q.role, pose: q.pose, bone: q.bone,
        enclosed: !!q.enclosed, at: [r3(q.at[0]), r3(q.at[1] + dy), r3(q.at[2])], ry: r3(q.ry), board: [r3(q.board[0]), 0, r3(q.board[2])] }));
      return { parts: outParts, deckY: 0, draft: 0, fixtures, seats };
    };
  }

  return { pieces, builders };
}

// ==============================================================================
// COLLECTION 5: MOTOR VEHICLES & LINE ROLLING STOCK
// ==============================================================================
function loadMotorVehiclesCollection() {
  const sb = createSandbox();
  vm.runInContext(fs.readFileSync(cfg.sources['motor-vehicles'], 'utf8') + '\n;globalThis._KV = KratorVehicles;', sb);
  const KV = sb._KV;
  const mvPack = readPack('kits/motor-vehicles/tex');
  const slots = JSON.parse(fs.readFileSync(path.join(ROOT, 'kits/motor-vehicles/materials.json'), 'utf8')).slots;

  const LAMP_COLORS = {
    1: { kind: 'head', col: [1.0, 0.93, 0.76], hex: 0xffecc4 },
    2: { kind: 'tail', col: [1.0, 0.14, 0.08], hex: 0xff2414 },
    3: { kind: 'amber', col: [1.0, 0.62, 0.14], hex: 0xff9e24 },
    4: { kind: 'cell', col: [0.36, 0.78, 1.0], hex: 0x5cc8ff }
  };

  const pieces = [];
  const builders = {};
  for (const E of KV.list()) {
    const tags = E.tags || {};
    const isRail = /^anc_line_|^anc_tram$|^tg_trolley$|^tg_flat$/.test(E.key);
    const isAir = !!(E.data && E.data.airframe) || /^anc_(heli|jet)$/.test(E.key);
    pieces.push({
      key: E.key,
      name: E.name,
      culture: E.culture,
      family: isRail ? 'rail' : (isAir ? 'aircraft' : ((Array.isArray(tags.type) ? tags.type[0] : tags.type) || 'vehicle')),
      role: isRail ? 'rolling-stock' : (isAir ? 'aircraft' : (tags.drive || 'wheeled')),
      drive: isRail ? 'rail' : (tags.drive || 'wheeled'),
      fuel: tags.fuel || 'refined oil',
      seats: (E.data && E.data.seats) || tags.seats || 2,
      blurb: `${E.culture} ${isRail ? 'rail/Line rolling stock' : 'motor vehicle'} (${E.w}x${E.d}x${E.h} m, ${(E.data && E.data.speed) || 18} m/s).`,
      w: r3(E.w),
      d: r3(E.d),
      h: r3(E.h),
      draft: 0,
      deckY: 0,
      variants: E.variants || 1,
      variantNames: (E.variantNames && E.variantNames.length) ? E.variantNames : ['Standard'],
      rail: isRail,
      waterline: false
    });

    builders[E.key] = (v, THREE_OUT) => {
      const grp = KV.build(E.key, { variant: v, seed: 1, linear: true, state: 'intact' });
      if (!grp) return null;
      KV.lights(grp, true);
      grp.updateMatrixWorld(true);

      // Group triangles by (lampIdx, slotIdx, bucketKind) so every detail slot gets its real PBR map!
      const buckets = new Map();
      const v3 = new sb.THREE.Vector3(), n3 = new sb.THREE.Vector3(), nm3 = new sb.THREE.Matrix3();

      grp.traverse(o => {
        if (!o.isMesh || !o.geometry || !o.geometry.attributes.position) return;
        const g = o.geometry;
        const pos = g.attributes.position, nor = g.attributes.normal, col = g.attributes.color;
        const uv = g.attributes.uv, det = g.attributes.aDetS, idx = g.index;
        const isMetalMesh = String(o.name || '').includes('metal');
        const isWheelMesh = String(o.name || '').includes('wheel') || String(o.name || '').includes('belt');
        nm3.getNormalMatrix(o.matrixWorld);

        // Compute object-local box UVs BEFORE world transform so wheels keep clean unrotated UVs!
        const nVert = idx ? idx.count : pos.count;
        for (let i = 0; i < nVert; i += 3) {
          const i0 = idx ? idx.getX(i) : i;
          const i1 = idx ? idx.getX(i + 1) : i + 1;
          const i2 = idx ? idx.getX(i + 2) : i + 2;

          let lampIdx = 0;
          if (isMetalMesh && uv) {
            const u0 = uv.getX(i0);
            const ti = Math.round(u0 * 8 - 0.5);
            if (ti >= 1 && ti <= 4) lampIdx = ti;
          }
          const dSlot = (lampIdx > 0 || !det) ? -1 : Math.round(det.getX(i0));
          const slotName = (dSlot >= 0 && dSlot < slots.length && mvPack[slots[dSlot]]) ? slots[dSlot] : '';
          const bKey = lampIdx > 0 ? ('lamp:' + lampIdx) : (slotName ? ('slot:' + slotName + ':' + (isMetalMesh ? 'M' : 'P')) : (isMetalMesh ? 'plain:metal' : (isWheelMesh ? 'plain:wheel' : 'plain:matte')));

          let B = buckets.get(bKey);
          if (!B) {
            B = { pos: [], nor: [], col: [], lampIdx, slotName, isMetalMesh, isWheelMesh };
            buckets.set(bKey, B);
          }
          for (const vi of [i0, i1, i2]) {
            v3.fromBufferAttribute(pos, vi).applyMatrix4(o.matrixWorld);
            B.pos.push(v3.x, v3.y, v3.z);
            if (nor) { n3.fromBufferAttribute(nor, vi).applyMatrix3(nm3).normalize(); B.nor.push(n3.x, n3.y, n3.z); }
            else B.nor.push(0, 1, 0);
            B.col.push(col ? col.getX(vi) : 1, col ? col.getY(vi) : 1, col ? col.getZ(vi) : 1);
          }
        }
      });

      const outParts = [];
      for (const [bKey, B] of buckets.entries()) {
        if (!B.pos.length) continue;
        const posF = new Float32Array(B.pos);
        const norF = new Float32Array(B.nor);
        const colF = new Float32Array(B.col);
        const uvF = makeBoxUVs(posF, norF);
        const geo = new THREE_OUT.BufferGeometry();
        geo.setAttribute('position', new THREE_OUT.BufferAttribute(posF, 3));
        geo.setAttribute('normal', new THREE_OUT.BufferAttribute(norF, 3));
        geo.setAttribute('uv', new THREE_OUT.BufferAttribute(uvF, 2));
        geo.setAttribute('color', new THREE_OUT.BufferAttribute(colF, 3));
        ensureIndexed(THREE_OUT, geo);

        const isLamp = B.lampIdx > 0;
        const F = (!isLamp && B.slotName) ? mvPack[B.slotName] : null;
        const mean = (F && F.tint && F.tint.mean) ? F.tint.mean : 0.72;
        const gain = F ? r3(1 / Math.max(0.05, Math.pow(mean, 2.2))) : 1.0;
        const rough = isLamp ? 0.2 : (B.isMetalMesh ? 0.46 : (B.isWheelMesh ? 0.88 : 0.78));
        const metal = isLamp ? 0.1 : (F && F.metal != null ? F.metal : (B.isMetalMesh ? 0.58 : 0.06));

        const cmat = new THREE_OUT.MeshStandardMaterial({
          color: new THREE_OUT.Color(0xffffff),
          roughness: rough,
          metalness: metal,
          side: THREE_OUT.DoubleSide,
          vertexColors: true
        });
        if (isLamp) {
          const lc = LAMP_COLORS[B.lampIdx] || LAMP_COLORS[1];
          cmat.emissive = new THREE_OUT.Color(lc.hex);
          cmat.emissiveIntensity = 1.9;
        }
        cmat.name = 'mv.' + bKey.replace(/:/g, '_');
        cmat.userData = {
          collection: 'motor-vehicles',
          texDir: F ? 'kits/motor-vehicles/tex' : null,
          fam: F ? B.slotName : bKey,
          lib: F ? F.lib : null,
          uvScale: F && F.scale ? [r3(1 / F.scale[0]), r3(1 / F.scale[1])] : [1, 1],
          gain,
          roughness: rough,
          metalness: metal,
          tint: true,
          doubleSided: true,
          alphaCutout: 0.0,
          glass: false,
          emissive: isLamp,
          nonStructural: isLamp
        };
        outParts.push({ geo, mat: cmat });
      }

      const rawLamps = (grp.userData && grp.userData.lamps) || [];
      const fixtures = rawLamps.slice(0, 10).map(l => {
        const isTail = l.kind === 'tail';
        const isAmb = l.kind === 'amber';
        const isCell = l.kind === 'cell';
        return {
          pos: [r3(l.x), r3(l.y), r3(l.z)],
          dir: [r3(l.dx || 0), r3(l.dy || 0), r3(l.dz || 1)],
          kind: l.kind || 'head',
          color: isTail ? [1.0, 0.16, 0.10] : (isAmb ? [1.0, 0.65, 0.18] : (isCell ? [0.42, 0.82, 1.0] : [1.0, 0.92, 0.76])),
          range: isTail ? 5.5 : 18.0,
          amp: isTail ? 0.75 : 1.35
        };
      });
      return { parts: outParts, deckY: 0, draft: 0, fixtures };
    };
  }
  return { pieces, builders };
}

// ==============================================================================
// COLLECTION 6: CARAVAN CARTS, VARDOS, WAGONS, SLEDS & STANDARD RAIL
// ==============================================================================
function loadCartsSledsCollection() {
  const pieces = [];
  const builders = {};

  // 6a. Ancient Standard-Gauge Rail Rolling Stock (5 cars from kits/ancient-transit)
  const sbAt = createSandbox();
  vm.runInContext(fs.readFileSync(cfg.sources.ancientRail, 'utf8') + '\n;globalThis._KT = KTRANSIT;', sbAt);
  const atPack = readPack('kits/ancient-transit/tex');
  const AT_CARS = [
    { key: 'at_rail_loco', kind: 'loco', name: 'Ancient Electric Locomotive', len: 18, w: 3.0, h: 4.5, nv: 1, vNames: ['Standing'] },
    { key: 'at_rail_coach', kind: 'coach', name: 'Ancient Passenger Rail Coach', len: 20, w: 2.95, h: 3.8, nv: 1, vNames: ['Standing'] },
    { key: 'at_rail_boxcar', kind: 'box', name: 'Ancient Corrugated Freight Boxcar', len: 14, w: 2.9, h: 3.9, nv: 1, vNames: ['Standing'] },
    { key: 'at_rail_tankcar', kind: 'tank', name: 'Ancient Chemical / Fuel Tank Car', len: 13, w: 2.9, h: 4.0, nv: 1, vNames: ['Standing'] },
    { key: 'at_rail_flatcar', kind: 'flat', name: 'Ancient Intermodal Flatcar', len: 15, w: 2.9, h: 4.1, nv: 2, vNames: ['Containers', 'Concrete Slabs'] }
  ];
  for (const cd of AT_CARS) {
    pieces.push({
      key: cd.key,
      name: cd.name,
      culture: 'ancient',
      family: 'rail',
      role: 'rolling-stock',
      drive: 'rail',
      blurb: `Standard-gauge (1.6 m) Ancient railway rolling stock (${cd.w}x${cd.len}x${cd.h} m) from kits/ancient-transit.`,
      w: cd.w, d: cd.len, h: cd.h, draft: 0, deckY: 0,
      variants: cd.nv, variantNames: cd.vNames, rail: true, waterline: false
    });
    builders[cd.key] = (v, THREE_OUT) => {
      const loadKind = cd.kind === 'flat' ? (v === 0 ? 'containers' : 'slabs') : null;
      const grp = sbAt._KT.draw.train({
        id: cd.key, state: 'standing',
        cars: [{ id: 'c0', kind: cd.kind, x: 0, y: 0, z: 0, yaw: 0, pitch: 0, roll: 0, len: cd.len, w: cd.w, h: cd.h, state: 'ok', burnt: false, load: loadKind }]
      }, { gauge: 1.6 });
      const flat = sbAt.KCITY.flattenProto(grp, {});
      if (!flat || !flat.parts.length) return null;
      const outParts = [];
      for (const pt of flat.parts) {
        const rawFam = String((pt.mat && pt.mat.name) || 'steel').replace(/^tr\./, '');
        const F = atPack[rawFam] || null;
        const isGlass = rawFam === 'glass';
        const isGlow = rawFam === 'glow';
        const geo = new THREE_OUT.BufferGeometry();
        for (const an of ['position', 'normal', 'uv', 'color']) {
          if (pt.geo.attributes[an]) geo.setAttribute(an, new THREE_OUT.BufferAttribute(new Float32Array(pt.geo.attributes[an].array), pt.geo.attributes[an].itemSize));
        }
        geo.setIndex(new THREE_OUT.BufferAttribute(new Uint16Array(pt.geo.index.array), 1));
        const cmat = new THREE_OUT.MeshStandardMaterial({
          color: new THREE_OUT.Color(0xffffff),
          roughness: isGlass ? 0.08 : (rawFam === 'steel' ? 0.5 : 0.78),
          metalness: isGlass ? 0.25 : (rawFam === 'steel' ? 0.55 : (F && F.metal ? F.metal : 0.1)),
          side: THREE_OUT.DoubleSide,
          transparent: isGlass,
          opacity: isGlass ? 0.42 : 1.0,
          vertexColors: true
        });
        if (isGlow) {
          cmat.emissive = new THREE_OUT.Color(0x5ee0f0);
          cmat.emissiveIntensity = 1.7;
        }
        cmat.name = 'at.' + rawFam;
        cmat.userData = {
          collection: 'carts-sleds',
          texDir: F ? 'kits/ancient-transit/tex' : null,
          fam: rawFam,
          lib: F ? F.lib : null,
          uvScale: F && F.scale ? [r3(1 / F.scale[0]), r3(1 / F.scale[1])] : [0.5, 0.5],
          gain: 1.0,
          tint: true,
          doubleSided: true,
          alphaCutout: 0.0,
          glass: isGlass,
          emissive: isGlow,
          nonStructural: isGlass || isGlow
        };
        outParts.push({ geo, mat: cmat });
      }
      return { parts: outParts, deckY: 0, draft: 0, fixtures: extractEmissiveFixtures(outParts, 4) };
    };
  }

  // 6b. Master Catalog Carts, Wagons, Sledges, Palanquins + Voth City Caravan Cart
  const sbCat = createSandbox();
  vm.runInContext(fs.readFileSync(cfg.sources.catalogCarts, 'utf8') + '\n;globalThis._KF = KratorFurniture; globalThis._KVC = typeof KratorVothCaptured !== "undefined" ? KratorVothCaptured : null;', sbCat);
  const catPack = readPack('kits/catalog/tex');
  const CAT_ITEMS = [
    { key: 'voth_city_caravan_cart', vothCap: true, name: 'Voth Heavy Caravan Cart', culture: 'voth', family: 'cart', role: 'caravan' },
    { key: 'hl_rep_wagon', name: 'Republican Four-Wheel Wagon', culture: 'republican', family: 'wagon', role: 'freight' },
    { key: 'hl_rep_farm_cart', name: 'Republican Farm Cart', culture: 'republican', family: 'cart', role: 'farm' },
    { key: 'hl_rep_hand_cart', name: 'Republican Street Hand-Cart', culture: 'republican', family: 'cart', role: 'hand-cart' },
    { key: 'hl_rus_cart', name: 'Highland Rustic Ox-Cart', culture: 'rustic', family: 'cart', role: 'farm' },
    { key: 'pa_hand_cart', name: 'Post-Apoc Salvage Hand-Cart', culture: 'post-apoc', family: 'cart', role: 'salvage' },
    { key: 'iziz_depot_tool_cart', name: 'Iziz Legion Depot Tool-Cart', culture: 'iziz', family: 'cart', role: 'depot' },
    { key: 'fellgang_common_ice_sledge', name: 'Fellgang Tyre-Runner Ice Sledge', culture: 'fellgang', family: 'sled', role: 'winter-haul' },
    { key: 'xanadu_court_palanquin', name: "Sultan's Court Palanquin", culture: 'xanadu', family: 'litter', role: 'court' }
  ];

  for (const it of CAT_ITEMS) {
    let w = 2.4, d = 4.2, h = 2.0, nv = 1;
    if (it.vothCap && sbCat._KVC && sbCat._KVC.byKey[it.key]) {
      const a = sbCat._KVC.byKey[it.key];
      w = a.w; d = a.d; h = a.h; nv = a.variants || 1;
    } else if (sbCat._KF && sbCat._KF.FURN_BY_KEY && sbCat._KF.FURN_BY_KEY[it.key]) {
      const dm = sbCat._KF.entryDims(it.key);
      const fe = sbCat._KF.FURN_BY_KEY[it.key];
      w = dm.w || 2; d = dm.d || 3; h = dm.h || 1.8; nv = fe.variants || 1;
    } else {
      continue;
    }
    pieces.push({
      key: it.key, name: it.name, culture: it.culture, family: it.family, role: it.role, drive: 'drawn',
      blurb: `${it.name} (${it.culture} culture, ${r3(w)}x${r3(d)}x${r3(h)} m).`,
      w: r3(w), d: r3(d), h: r3(h), draft: 0, deckY: 0, variants: Math.min(2, nv),
      variantNames: Array.from({ length: Math.min(2, nv) }, (_, i) => 'Variant ' + (i + 1)), waterline: false
    });
    builders[it.key] = (v, THREE_OUT) => {
      let grp = null;
      if (it.vothCap) {
        grp = sbCat._KVC.build(it.key, v);
      } else {
        const b = sbCat._KF.batch();
        b.place(it.key, 0, 0, 0, 0, { variant: v, seed: 1 });
        grp = b.flush();
      }
      if (!grp) return null;
      const flat = sbCat.KCITY.flattenProto(grp, {});
      if (!flat || !flat.parts.length) return null;
      const outParts = [];
      for (const pt of flat.parts) {
        const srcMat = pt.mat;
        const mud = (srcMat && srcMat.userData) || {};
        const famRaw = mud.texFamily || mud.family || 'wood';
        const fKey = 'f_' + famRaw;
        const F = catPack[fKey] || catPack[famRaw] || null;
        const geo = new THREE_OUT.BufferGeometry();
        const posF = new Float32Array(pt.geo.attributes.position.array);
        const norF = pt.geo.attributes.normal ? new Float32Array(pt.geo.attributes.normal.array) : null;
        // Catalog mat(color) is sRGB -> convert mat.color * vertexColor to linear!
        const mc = (srcMat && srcMat.color) ? srcMat.color : { r: 1, g: 1, b: 1 };
        const srcC = pt.geo.attributes.color ? pt.geo.attributes.color.array : null;
        const nV = posF.length / 3;
        const colF = new Float32Array(nV * 3);
        for (let i = 0; i < nV; i++) {
          const sr = (srcC ? srcC[i * 3] : 1) * mc.r;
          const sg = (srcC ? srcC[i * 3 + 1] : 1) * mc.g;
          const sb2 = (srcC ? srcC[i * 3 + 2] : 1) * mc.b;
          colF[i * 3] = srgbToLin(sr);
          colF[i * 3 + 1] = srgbToLin(sg);
          colF[i * 3 + 2] = srgbToLin(sb2);
        }
        geo.setAttribute('position', new THREE_OUT.BufferAttribute(posF, 3));
        if (norF) geo.setAttribute('normal', new THREE_OUT.BufferAttribute(norF, 3));
        geo.setAttribute('uv', new THREE_OUT.BufferAttribute(makeBoxUVs(posF, norF), 2));
        geo.setAttribute('color', new THREE_OUT.BufferAttribute(colF, 3));
        geo.setIndex(new THREE_OUT.BufferAttribute(new Uint16Array(pt.geo.index.array), 1));

        const mean = (F && F.tint && F.tint.mean) ? F.tint.mean : 0.6;
        const gain = F ? r3(1 / Math.max(0.05, Math.pow(mean, 2.2))) : 1.0;
        const cmat = new THREE_OUT.MeshStandardMaterial({
          color: new THREE_OUT.Color(0xffffff),
          roughness: (srcMat && srcMat.roughness != null) ? srcMat.roughness : 0.82,
          metalness: (srcMat && srcMat.metalness != null) ? srcMat.metalness : 0.0,
          side: THREE_OUT.DoubleSide,
          vertexColors: true
        });
        cmat.name = 'cat.' + famRaw;
        cmat.userData = {
          collection: 'carts-sleds',
          texDir: F ? 'kits/catalog/tex' : null,
          fam: F ? (catPack[fKey] ? fKey : famRaw) : famRaw,
          lib: F ? F.lib : null,
          uvScale: F && F.scale ? [r3(1 / F.scale[0]), r3(1 / F.scale[1])] : [1, 1],
          gain,
          tint: true,
          doubleSided: true,
          alphaCutout: 0.0,
          glass: false,
          emissive: false,
          nonStructural: false
        };
        outParts.push({ geo, mat: cmat });
      }
      // Center on XZ and rest cleanly on y = 0
      const m0 = measureParts(outParts);
      const dx = -0.5 * (m0.minX + m0.maxX), dy = -m0.minY, dz = -0.5 * (m0.minZ + m0.maxZ);
      for (const pt of outParts) {
        const pa = pt.geo.attributes.position.array;
        for (let i = 0; i < pa.length; i += 3) { pa[i] += dx; pa[i + 1] += dy; pa[i + 2] += dz; }
      }
      return { parts: outParts, deckY: 0, draft: 0, fixtures: [] };
    };
  }

  // 6c. Cultural Kit Vardos, Carts, Litters & Sleds (via sealed KRATOR_KITS bundles!)
  const sbKits = createSandbox();
  for (const [kid, bfile] of Object.entries(cfg.sources.culturalBundles || {})) {
    vm.runInContext(fs.readFileSync(bfile, 'utf8'), sbKits, { filename: kid + '.bundle.js' });
  }
  const CULT_VEHICLES = [
    { kit: 'scyvoi', key: 'wagon-chief', outKey: 'scyvoi_wagon_chief', name: "Scyvoi Chief's Carved Vardo", culture: 'scyvoi', family: 'vardo', texDir: 'kits/scyvoi/tex' },
    { kit: 'scyvoi', key: 'cart-ger', outKey: 'scyvoi_cart_ger', name: 'Scyvoi Great Ger Wagon', culture: 'scyvoi', family: 'wagon', texDir: 'kits/scyvoi/tex' },
    { kit: 'scyvoi', key: 'cart-supply', outKey: 'scyvoi_cart_supply', name: 'Scyvoi Nomad Supply Cart', culture: 'scyvoi', family: 'cart', texDir: 'kits/scyvoi/tex' },
    { kit: 'tungang', key: 'fg-wagon', outKey: 'fellgang_vardo_wagon', name: "Travellers' Bow-Top Sledge-Vardo", culture: 'fellgang', family: 'vardo', texDir: 'kits/tungang/tex' },
    { kit: 'desert-nomads', key: 'cart-camel', outKey: 'nomad_camel_cart', name: 'Desert Nomad Draught Camel Cart', culture: 'nomad', family: 'cart', texDir: 'kits/desert-nomads/tex' },
    { kit: 'desert-nomads', key: 'camel-litter', outKey: 'nomad_camel_hawdaj', name: 'Desert Nomad Camel Litter (Hawdaj)', culture: 'nomad', family: 'litter', texDir: 'kits/desert-nomads/tex' },
    { kit: 'eternian', key: 'et_wrack_cart', outKey: 'eternian_wrack_cart', name: 'Eternian Coastal Wrack Cart', culture: 'eternian', family: 'cart', texDir: 'kits/eternian/tex' },
    { kit: 'molu-che', key: 'mc_caravan_sled', outKey: 'moluche_caravan_sled', name: 'Molu-Che Vault Caravan Sled', culture: 'molu-che', family: 'sled', texDir: 'kits/molu-che/tex' }
  ];

  for (const cv of CULT_VEHICLES) {
    const api = sbKits.KRATOR_KITS.getLoaded(cv.kit);
    if (!api) continue;
    const dmMap = api.dims() || {};
    const dm = dmMap[cv.key];
    if (!dm) continue;
    const kPack = readPack(cv.texDir);
    pieces.push({
      key: cv.outKey,
      name: cv.name,
      culture: cv.culture,
      family: cv.family,
      role: 'transport',
      drive: cv.family === 'sled' ? 'sled' : 'drawn',
      blurb: `${cv.name} from kits/${cv.kit} (${r3(dm.w)}x${r3(dm.d)}x${r3(dm.h)} m).`,
      w: r3(dm.w || 3), d: r3(dm.d || 6), h: r3(dm.h || 3.5),
      draft: 0, deckY: 0, variants: Math.min(2, dm.variants || 1),
      variantNames: Array.from({ length: Math.min(2, dm.variants || 1) }, (_, i) => 'Variant ' + (i + 1)),
      waterline: false
    });
    builders[cv.outKey] = (v, THREE_OUT) => {
      const grp = api.proto(cv.key, v);
      if (!grp) return null;
      const flat = sbKits.KCITY.flattenProto(grp, { pack: cv.kit });
      if (!flat || !flat.parts.length) return null;
      const outParts = [];
      for (const pt of flat.parts) {
        const srcMat = pt.mat;
        const mud = (srcMat && srcMat.userData) || {};
        const rawFam = String(mud.fam || (srcMat && srcMat.name) || 'wood');
        const F = kPack[rawFam] || null;
        const isGlass = /glass|pane/i.test(rawFam) || !!(srcMat && srcMat.transparent && srcMat.opacity < 0.85);
        const isGlow = /glow|bulb|ember/i.test(rawFam) || !!(srcMat && srcMat.emissive && (srcMat.emissive.r + srcMat.emissive.g + srcMat.emissive.b) > 0.05);
        const geo = new THREE_OUT.BufferGeometry();
        for (const an of ['position', 'normal', 'uv', 'color']) {
          if (pt.geo.attributes[an]) geo.setAttribute(an, new THREE_OUT.BufferAttribute(new Float32Array(pt.geo.attributes[an].array), pt.geo.attributes[an].itemSize));
        }
        const Arr = pt.geo.attributes.position.count > 65535 ? Uint32Array : Uint16Array;
        geo.setIndex(new THREE_OUT.BufferAttribute(new Arr(pt.geo.index.array), 1));
        if (!geo.attributes.uv) {
          geo.setAttribute('uv', new THREE_OUT.BufferAttribute(makeBoxUVs(geo.attributes.position.array, geo.attributes.normal ? geo.attributes.normal.array : null), 2));
        }
        const mc = (srcMat && srcMat.color) ? srcMat.color : { r: 1, g: 1, b: 1 };
        const cmat = new THREE_OUT.MeshStandardMaterial({
          color: new THREE_OUT.Color(mc.r, mc.g, mc.b),
          roughness: isGlass ? 0.1 : ((srcMat && srcMat.roughness != null) ? srcMat.roughness : 0.82),
          metalness: isGlass ? 0.2 : (F && F.metal != null ? F.metal : ((srcMat && srcMat.metalness != null) ? srcMat.metalness : 0.0)),
          side: THREE_OUT.DoubleSide,
          transparent: isGlass,
          opacity: isGlass ? 0.34 : 1.0,
          vertexColors: true
        });
        if (isGlow) {
          cmat.emissive = new THREE_OUT.Color(0xffb45c);
          cmat.emissiveIntensity = 1.5;
        }
        cmat.name = cv.kit + '.' + rawFam;
        cmat.userData = {
          collection: 'carts-sleds',
          texDir: F ? cv.texDir : null,
          fam: rawFam,
          lib: F ? F.lib : null,
          uvScale: F && F.scale && mud.uvK != null ? [r3(1 / F.scale[0]), r3(1 / F.scale[1])] : [1, 1],
          gain: 1.0,
          tint: true,
          doubleSided: true,
          alphaCutout: 0.0,
          glass: isGlass,
          emissive: isGlow,
          nonStructural: isGlass || isGlow
        };
        outParts.push({ geo, mat: cmat });
      }
      return { parts: outParts, deckY: 0, draft: 0, fixtures: extractEmissiveFixtures(outParts, 4) };
    };
  }

  return { pieces, builders };
}

function loadFaunaCollection() {
  const sb = createSandbox();
  vm.runInContext(fs.readFileSync(cfg.sources.fauna, 'utf8') + '\n;globalThis._FA = KratorFauna;', sb);
  const FA = sb._FA;
  const faPack = readPack('kits/fauna/tex');
  const FA_LOOK = {
    coat: [0.95, 0], hair: [0.9, 0], skin: [0.45, 0], horn: [0.5, 0], hoof: [0.6, 0],
    eye: [0.12, 0], mouth: [0.6, 0], plain: [0.8, 0], chitin: [0.35, 0.05], membrane: [0.88, 0],
    glow: [1.0, 0], scale: [0.55, 0], sleek: [0.7, 0], feather: [0.85, 0], shag: [0.95, 0],
    fleece: [0.95, 0], flight: [0.85, 0], salEmber: [0.45, 0], salDun: [0.45, 0]
  };

  const pieces = [];
  const builders = {};
  // --only: a build's own subset pack here too (Guari's six animals of the 210), as the catalog-props export takes it
  const onlyFa = (cfg.onlyKeys && cfg.onlyKeys.length) ? new Set(cfg.onlyKeys) : null;
  for (const E of FA.list()) {
    if (onlyFa && !onlyFa.has(E.key)) continue;
    const ent = FA.entry(E.key) || {};
    // Skip model-only entries when FA_MODELS is omitted so 100% of registered fauna build procedurally with 0 missing protos
    const probeGrp = FA.build(E.key, { variant: 0, seed: 1 });
    let hasMesh = false;
    if (probeGrp) probeGrp.traverse(o => { if (o.isMesh && o.geometry && o.geometry.attributes.position && o.geometry.attributes.position.count > 0) hasMesh = true; });
    if (!hasMesh) continue;
    const tags = ent.tags || {};
    const life = FA.lifeOf ? (FA.lifeOf(E.key) || {}) : {};
    pieces.push({
      key: E.key,
      name: E.name || E.key,
      culture: E.group || tags.biome || 'wild',
      family: E.group || 'fauna',
      role: (life.diet ? life.diet + ' ' : '') + (life.locomotion || 'animal'),
      blurb: `${E.name} (${E.group} group${life.habitat ? ', ' + [].concat(life.habitat).join('/') : ''}).`,
      w: r3(E.w || 1.2), d: r3(E.d || 2.0), h: r3(E.h || 1.4),
      draft: 0, deckY: 0,
      variants: 1,
      variantNames: [(E.variantNames && E.variantNames[0]) || 'Adult'],
      waterline: false
    });

    builders[E.key] = (v, THREE_OUT) => {
      const grp = FA.build(E.key, { variant: 0, seed: 1 });
      if (!grp) return null;
      grp.updateMatrixWorld(true);
      const buckets = new Map();
      const nm3 = new sb.THREE.Matrix3(), v3 = new sb.THREE.Vector3(), n3 = new sb.THREE.Vector3();

      grp.traverse(o => {
        if (!o.isMesh || !o.geometry || !o.geometry.attributes.position || o.visible === false) return;
        const fam = String((o.userData && o.userData.family) || 'coat');
        const g = o.geometry.index ? o.geometry.toNonIndexed() : o.geometry.clone();
        if (!g.attributes.normal) g.computeVertexNormals();
        const pos = g.attributes.position, nor = g.attributes.normal, col = g.attributes.color;
        // Local-part triplanar UVs so pattern rides on limbs cleanly
        const localUV = makeBoxUVs(pos.array, nor.array);
        const M = o.matrixWorld;
        nm3.getNormalMatrix(M);
        let b = buckets.get(fam);
        if (!b) { b = { p: [], n: [], uv: [], c: [] }; buckets.set(fam, b); }
        for (let i = 0; i < pos.count; i++) {
          v3.set(pos.getX(i), pos.getY(i), pos.getZ(i)).applyMatrix4(M);
          n3.set(nor.getX(i), nor.getY(i), nor.getZ(i)).applyMatrix3(nm3).normalize();
          b.p.push(v3.x, v3.y, v3.z);
          b.n.push(n3.x, n3.y, n3.z);
          b.uv.push(localUV[i * 2], localUV[i * 2 + 1]);
          b.c.push(col ? col.getX(i) : 0.6, col ? col.getY(i) : 0.55, col ? col.getZ(i) : 0.5);
        }
      });

      const outParts = [];
      for (const [fam, b] of buckets.entries()) {
        if (!b.p.length) continue;
        const geo = new THREE_OUT.BufferGeometry();
        geo.setAttribute('position', new THREE_OUT.BufferAttribute(new Float32Array(b.p), 3));
        geo.setAttribute('normal', new THREE_OUT.BufferAttribute(new Float32Array(b.n), 3));
        geo.setAttribute('uv', new THREE_OUT.BufferAttribute(new Float32Array(b.uv), 2));
        geo.setAttribute('color', new THREE_OUT.BufferAttribute(new Float32Array(b.c), 3));
        ensureIndexed(THREE_OUT, geo);

        const isGlow = fam === 'glow';
        const F = (!isGlow && faPack[fam]) ? faPack[fam] : null;
        const lk = FA_LOOK[fam] || [0.8, 0];
        const mean = (F && F.tint && F.tint.mean) ? F.tint.mean : 0.5;
        const gain = F ? r3(1 / Math.max(0.05, Math.pow(mean, 2.2))) : 1.0;

        const cmat = new THREE_OUT.MeshStandardMaterial({
          color: new THREE_OUT.Color(0xffffff),
          roughness: lk[0],
          metalness: lk[1],
          side: THREE_OUT.DoubleSide,
          vertexColors: true
        });
        if (isGlow) {
          cmat.emissive = new THREE_OUT.Color(0xffffff);
          cmat.emissiveIntensity = 1.6;
        }
        cmat.name = 'fauna.' + fam;
        cmat.userData = {
          collection: 'fauna',
          texDir: F ? 'kits/fauna/tex' : null,
          fam,
          lib: F ? F.lib : null,
          uvScale: F && F.scale ? [r3(1 / F.scale[0]), r3(1 / F.scale[1])] : [3.0, 3.0],
          gain,
          roughness: lk[0],
          metalness: lk[1],
          tint: true,
          doubleSided: true,
          alphaCutout: 0.0,
          glass: false,
          emissive: isGlow,
          nonStructural: isGlow || fam === 'hair' || fam === 'feather'
        };
        outParts.push({ geo, mat: cmat });
      }
      const m0 = measureParts(outParts);
      if (m0.minY < -0.02 || m0.minY > 0.15) {
        const dy = -m0.minY;
        for (const pt of outParts) {
          const pa = pt.geo.attributes.position.array;
          for (let i = 1; i < pa.length; i += 3) pa[i] += dy;
        }
      }
      return { parts: outParts, deckY: 0, draft: 0, fixtures: extractEmissiveFixtures(outParts, 3) };
    };
  }
  return { pieces, builders };
}

function loadResourcesCollection() {
  const sb = createSandbox();
  vm.runInContext(fs.readFileSync(cfg.sources.resources, 'utf8'), sb);
  const api = sb.KRATOR_KITS.getLoaded('resources');
  const resPack = readPack('kits/resources/tex');
  const svLib = api.SV_LIB || {};
  const srcMap = api.sources || {};
  const dmMap = api.dims() || {};

  const kinds = [];
  for (const k of Object.keys(dmMap)) {
    if (k.startsWith('node-') && k.endsWith('-high')) {
      kinds.push(k.slice(5, -5));
    }
  }
  kinds.sort();

  const pieces = [];
  const builders = {};
  for (const kind of kinds) {
    const outKey = 'res_' + kind.replace(/-/g, '_');
    const dm = dmMap['node-' + kind + '-high'] || { w: 7, d: 7, h: 3.5 };
    const pretty = kind.split('-').map(w => w[0].toUpperCase() + w.slice(1)).join(' ');
    const works = kind === 'oil' ? 'derrick' : 'mine';
    const srcs = Array.isArray(srcMap[kind]) && srcMap[kind].length ? srcMap[kind] : [{ id: 'outcrop', name: 'Natural Outcrop' }];
    const vSpecs = [
      { grade: 'high', srcV: 0, label: 'High Grade (x2.0) — ' + srcs[0].name },
      { grade: 'medium', srcV: 0, label: 'Medium Grade (x1.0) — ' + srcs[0].name },
      { grade: 'low', srcV: 0, label: 'Low Grade (x0.5) — ' + srcs[0].name }
    ];
    for (let si = 1; si < srcs.length; si++) {
      vSpecs.push({ grade: 'high', srcV: si, label: 'High Grade (x2.0) — ' + srcs[si].name });
    }
    pieces.push({
      key: outKey,
      name: pretty + (kind === 'oil' ? ' Seep' : ' Deposit'),
      culture: works,
      family: 'resource-node',
      role: works + ' deposit',
      blurb: `Unworked natural ${pretty.toLowerCase()} geological formations (${srcs.map(s => s.name).join('; ')}).`,
      w: r3(dm.w || 6), d: r3(dm.d || 6), h: r3(dm.h || 3),
      draft: 0, deckY: 0,
      variants: vSpecs.length,
      variantNames: vSpecs.map(s => s.label),
      waterline: false
    });
    builders[outKey] = (v, THREE_OUT) => {
      const spec = vSpecs[Math.min(vSpecs.length - 1, Math.max(0, v | 0))];
      const grp = api.proto('node-' + kind + '-' + spec.grade, spec.srcV);
      if (!grp) return null;
      const flat = sb.KCITY.flattenProto(grp, { pack: 'resources' });
      if (!flat || !flat.parts.length) return null;
      const outParts = [];
      for (const pt of flat.parts) {
        const srcMat = pt.mat;
        const mud = (srcMat && srcMat.userData) || {};
        const rawFam = String(mud.fam || (srcMat && srcMat.name) || 'stone');
        const packFam = svLib[rawFam] || rawFam;
        const F = resPack[packFam] || null;
        const isGlass = rawFam === 'glass' || rawFam === 'water';
        const geo = new THREE_OUT.BufferGeometry();
        for (const an of ['position', 'normal', 'uv', 'color']) {
          if (pt.geo.attributes[an]) geo.setAttribute(an, new THREE_OUT.BufferAttribute(new Float32Array(pt.geo.attributes[an].array), pt.geo.attributes[an].itemSize));
        }
        const Arr = pt.geo.attributes.position.count > 65535 ? Uint32Array : Uint16Array;
        geo.setIndex(new THREE_OUT.BufferAttribute(new Arr(pt.geo.index.array), 1));
        if (!geo.attributes.uv) {
          geo.setAttribute('uv', new THREE_OUT.BufferAttribute(makeBoxUVs(geo.attributes.position.array, geo.attributes.normal ? geo.attributes.normal.array : null), 2));
        }
        const mc = (srcMat && srcMat.color) ? srcMat.color : { r: 1, g: 1, b: 1 };
        const keep = (F && F.tint && F.tint.keep != null) ? F.tint.keep : 0.0;
        const mean = (F && F.tint && F.tint.mean) ? F.tint.mean : 0.5;
        const gain = (F && keep > 0 && keep < 0.85) ? r3(1 / Math.max(0.05, Math.pow(mean, 2.2))) : 1.0;
        const cmat = new THREE_OUT.MeshStandardMaterial({
          color: new THREE_OUT.Color(mc.r, mc.g, mc.b),
          roughness: (srcMat && srcMat.roughness != null) ? srcMat.roughness : 0.85,
          metalness: F && F.metal != null ? F.metal : ((srcMat && srcMat.metalness != null) ? srcMat.metalness : 0.0),
          side: THREE_OUT.DoubleSide,
          transparent: isGlass,
          opacity: isGlass ? (rawFam === 'water' ? 0.8 : 0.76) : 1.0,
          vertexColors: true
        });
        cmat.name = 'res.' + (F ? packFam : rawFam);
        cmat.userData = {
          collection: 'resources',
          texDir: F ? 'kits/resources/tex' : null,
          fam: F ? packFam : rawFam,
          lib: F ? F.lib : null,
          uvScale: F ? [1.0, 1.0] : [0.5, 0.5],
          gain,
          tint: true,
          doubleSided: true,
          alphaCutout: 0.0,
          glass: isGlass,
          emissive: false,
          nonStructural: isGlass
        };
        outParts.push({ geo, mat: cmat });
      }
      const m0 = measureParts(outParts);
      if (m0.minY < -0.05) {
        const dy = -m0.minY;
        for (const pt of outParts) {
          const pa = pt.geo.attributes.position.array;
          for (let i = 1; i < pa.length; i += 3) pa[i] += dy;
        }
      }
      return { parts: outParts, deckY: 0, draft: 0, fixtures: [] };
    };
  }
  return { pieces, builders };
}

const GLF = require(path.join(ROOT, 'tools', 'godot_legacy_furniture.js'));
const _SHARED_MAT_CACHE = new Map();

function getSharedCatalogMaterial(colId, THREE_OUT, opts) {
  const key = [
    colId,
    opts.genTexFile || opts.famKey,
    opts.roughness,
    opts.metalness,
    opts.specular,
    opts.gain,
    opts.isGlass ? 1 : 0,
    opts.isGlow ? 1 : 0,
    opts.emissiveHex || 0,
    opts.triplanar ? 1 : 0,
    opts.shardIdx == null ? 0 : opts.shardIdx
  ].join('|');
  let cmat = _SHARED_MAT_CACHE.get(key);
  if (cmat) return cmat;

  const F = opts.F;
  cmat = new THREE_OUT.MeshStandardMaterial({
    color: new THREE_OUT.Color(0xffffff),
    roughness: opts.isGlass ? 0.06 : opts.roughness,
    metalness: opts.isGlass ? 0.25 : opts.metalness,
    side: THREE_OUT.DoubleSide,
    transparent: !!opts.isGlass,
    opacity: opts.isGlass ? 0.42 : 1.0,
    vertexColors: !opts.genTexFile
  });
  if (opts.isGlow) {
    cmat.emissive = new THREE_OUT.Color(opts.emissiveHex || 0xffb454);
    cmat.emissiveIntensity = 1.65;
  }
  cmat.name = colId + '.' + (opts.genTexFile || opts.famKey) + (opts.triplanar ? '.tri' : '');
  cmat.userData = {
    collection: colId,
    texDir: (!opts.genTexFile && F) ? 'kits/catalog/tex' : null,
    fam: F ? opts.famKey : opts.rawFam,
    lib: F ? F.lib : null,
    genTex: opts.genTexFile,
    uvScale: (!opts.genTexFile && F && F.scale) ? [r3(1 / F.scale[0]), r3(1 / F.scale[1])] : [1, 1],
    gain: opts.gain,
    roughness: opts.isGlass ? 0.06 : opts.roughness,
    metalness: opts.isGlass ? 0.25 : opts.metalness,
    specular: opts.specular,
    triplanar: !!opts.triplanar,
    tint: !opts.genTexFile,
    doubleSided: true,
    alphaCutout: 0.0,
    glass: !!opts.isGlass,
    emissive: !!opts.isGlow,
    nonStructural: !!(opts.isGlow || opts.isGlass)
  };
  _SHARED_MAT_CACHE.set(key, cmat);
  return cmat;
}

function convertCatalogFlatParts(colId, flat, catPack, THREE_OUT, genTexDir, prefixKey, entryMeta, shardIdx) {
  const outParts = [];
  for (let pi = 0; pi < flat.parts.length; pi++) {
    const pt = flat.parts[pi];
    const srcMat = pt.mat;
    const mud = (srcMat && srcMat.userData) || {};
    const rawFam0 = String(mud.texFamily || mud.family || 'wood');
    const baseFam0 = String(mud.family || 'wood');
    const famRaw = GLF.LEGACY_FAMILY_MAP[rawFam0] || rawFam0;
    const baseFam = GLF.LEGACY_FAMILY_MAP[baseFam0] || baseFam0;
    const fKey = 'f_' + famRaw;
    const F = catPack[fKey] || catPack[famRaw] || catPack['f_' + baseFam] || catPack[baseFam] || catPack['wood'] || null;
    const resolvedFam = catPack[fKey] ? fKey : (catPack[famRaw] ? famRaw : (catPack['f_' + baseFam] ? ('f_' + baseFam) : (catPack[baseFam] ? baseFam : 'wood')));

    let genTexFile = null;
    if (srcMat && srcMat.map && srcMat.map.image && typeof srcMat.map.image.toPNG === 'function') {
      genTexFile = saveCanvasPNG(genTexDir, `cat_${prefixKey}_${pi}`, srcMat.map.image);
    }

    const geo = new THREE_OUT.BufferGeometry();
    const posF = new Float32Array(pt.geo.attributes.position.array);
    const norF = pt.geo.attributes.normal ? new Float32Array(pt.geo.attributes.normal.array) : null;
    const grainF = pt.geo.attributes.aGrain ? pt.geo.attributes.aGrain.array : null;
    const mc = (srcMat && srcMat.color) ? srcMat.color : { r: 1, g: 1, b: 1 };
    const srcC = pt.geo.attributes.color ? pt.geo.attributes.color.array : null;
    const nV = posF.length / 3;
    const colF = new Float32Array(nV * 3);
    let avgR = 0, avgG = 0, avgB = 0;
    for (let i = 0; i < nV; i++) {
      if (genTexFile) {
        colF[i * 3] = 1; colF[i * 3 + 1] = 1; colF[i * 3 + 2] = 1;
        avgR += 1; avgG += 1; avgB += 1;
      } else {
        const sr = (srcC ? srcC[i * 3] : 1) * mc.r;
        const sg = (srcC ? srcC[i * 3 + 1] : 1) * mc.g;
        const sb2 = (srcC ? srcC[i * 3 + 2] : 1) * mc.b;
        avgR += sr; avgG += sg; avgB += sb2;
        colF[i * 3] = srgbToLin(sr);
        colF[i * 3 + 1] = srgbToLin(sg);
        colF[i * 3 + 2] = srgbToLin(sb2);
      }
    }
    if (nV > 0) { avgR /= nV; avgG /= nV; avgB /= nV; }

    geo.setAttribute('position', new THREE_OUT.BufferAttribute(posF, 3));
    if (norF) geo.setAttribute('normal', new THREE_OUT.BufferAttribute(norF, 3));
    if (pt.geo.attributes.uv && genTexFile) {
      geo.setAttribute('uv', new THREE_OUT.BufferAttribute(new Float32Array(pt.geo.attributes.uv.array), 2));
    } else {
      geo.setAttribute('uv', new THREE_OUT.BufferAttribute(GLF.makeGrainOrBoxUVs(posF, norF, grainF), 2));
    }
    geo.setAttribute('color', new THREE_OUT.BufferAttribute(colF, 3));
    const Arr = nV > 65535 ? Uint32Array : Uint16Array;
    geo.setIndex(new THREE_OUT.BufferAttribute(new Arr(pt.geo.index.array), 1));

    const isGlass = famRaw === 'glass' || baseFam === 'glass' || !!(srcMat && srcMat.transparent && (srcMat.opacity == null ? 1 : srcMat.opacity) < 0.85);
    const isGlow = !isGlass && (
      famRaw === 'glow' || baseFam === 'glow' ||
      !!(srcMat && srcMat.isMeshBasicMaterial) ||
      !!(srcMat && srcMat.emissive && (srcMat.emissive.r + srcMat.emissive.g + srcMat.emissive.b) > 0.1)
    );
    const mean = (F && F.tint && F.tint.mean) ? F.tint.mean : 0.6;
    const gain = (!genTexFile && F) ? r3(1 / Math.max(0.05, Math.pow(mean, 2.2))) : 1.0;

    const glossy = GLF.GLOSSY_FAMILIES[resolvedFam] || GLF.GLOSSY_FAMILIES[baseFam] || null;
    const roughV = r3(glossy ? glossy[0] : ((srcMat && srcMat.roughness != null) ? srcMat.roughness : 0.82));
    const metalV = r3(glossy ? glossy[1] : ((F && F.metal != null && F.metal > 0) ? F.metal : ((srcMat && srcMat.metalness != null) ? srcMat.metalness : 0.0)));
    const specV = r3(glossy ? glossy[2] : ((F && F.specular != null) ? F.specular : 0.35));

    let emissiveHex = 0x000000;
    if (isGlow) {
      const er = Math.max(0, Math.min(255, Math.round(avgR * 255)));
      const eg = Math.max(0, Math.min(255, Math.round(avgG * 255)));
      const eb = Math.max(0, Math.min(255, Math.round(avgB * 255)));
      emissiveHex = (er << 16) | (eg << 8) | eb;
      if (emissiveHex === 0) emissiveHex = 0xffb454;
    }

    /* Curved non-aGrain furniture surfaces (F.lathe, F.tube, F.dome, F.ball) use smooth triplanar projection in Godot */
    const useTriplanar = colId === 'catalog-props' && !genTexFile && !isGlass && !isGlow && !grainF;
    const cmat = getSharedCatalogMaterial(colId, THREE_OUT, {
      famKey: F ? resolvedFam : famRaw,
      rawFam: famRaw,
      F,
      roughness: roughV,
      metalness: metalV,
      specular: specV,
      gain,
      genTexFile,
      isGlass,
      isGlow,
      emissiveHex,
      triplanar: useTriplanar,
      shardIdx: shardIdx == null ? 0 : shardIdx
    });
    outParts.push({ geo, mat: cmat });
  }

  if (colId === 'catalog-props') {
    const getStrutMat = (opts) => getSharedCatalogMaterial(colId, THREE_OUT, Object.assign({ rawFam: opts.famKey, shardIdx: shardIdx == null ? 0 : shardIdx }, opts));
    const rep = GLF.enforceFurnitureStructuralQuality(outParts, entryMeta, THREE_OUT, getStrutMat, catPack);
    outParts._repairedStruts = rep.repairedStruts;
    outParts._mountY = rep.mountY;
  } else {
    const m0 = measureParts(outParts);
    const dx = -0.5 * (m0.minX + m0.maxX), dy = -m0.minY, dz = -0.5 * (m0.minZ + m0.maxZ);
    for (const pt of outParts) {
      const pa = pt.geo.attributes.position.array;
      for (let i = 0; i < pa.length; i += 3) { pa[i] += dx; pa[i + 1] += dy; pa[i + 2] += dz; }
    }
  }
  return outParts;
}

function loadPlantsCollection(genTexDir) {
  const sb = createSandbox();
  vm.runInContext(fs.readFileSync(cfg.sources.plants, 'utf8') + '\n;globalThis._KPL = KratorMasterPlants;', sb);
  const KPL = sb._KPL;
  const catPack = readPack('kits/catalog/tex');
  const pieces = [];
  const builders = {};

  for (const P of KPL.list) {
    const nv = Math.min(2, P.variants || 1);
    pieces.push({
      key: P.key,
      name: P.name || P.key,
      culture: P.climate || 'temperate',
      family: P.aridity || 'flora',
      role: `${P.climate || 'temperate'} · ${P.aridity || 'subhumid'}`,
      blurb: `Master plant ${P.name} (${P.climate || 'temperate'} / ${P.aridity || 'subhumid'}).`,
      w: r3(P.w || 3), d: r3(P.d || 3), h: r3(P.h || 4),
      draft: 0, deckY: 0, variants: nv,
      variantNames: Array.from({ length: nv }, (_, i) => 'Form ' + (i + 1)),
      waterline: false
    });
    builders[P.key] = (v, THREE_OUT) => {
      const grp = KPL.build(P.key, v);
      if (!grp) return null;
      const flat = sb.KCITY.flattenProto(grp, {});
      if (!flat || !flat.parts.length) return null;
      const outParts = convertCatalogFlatParts('plants', flat, catPack, THREE_OUT, genTexDir, P.key, null, 0);
      return { parts: outParts, deckY: 0, draft: 0, fixtures: extractEmissiveFixtures(outParts, 2) };
    };
  }
  return { pieces, builders };
}

function loadCatalogPropsCollection(genTexDir) {
  const sb = createSandbox();
  vm.runInContext(fs.readFileSync(cfg.sources.catalogProps, 'utf8') + '\n;globalThis._KF = KratorFurniture;', sb);
  const KF = sb._KF;
  if (typeof KF.setForm === 'function') KF.setForm({ chamfer: 0.006, grain: true });
  GLF.registerStandaloneLegacySets(KF);
  const transitEntries = GLF.loadAncientTransitEntries(ROOT, createSandbox);
  const catPack = readPack('kits/catalog/tex');

  /* Exact 21 keys already in carts-sleds.glb so tool-carts / wheel-stacks / hearths are never skipped */
  const CARTS_SLEDS_KEYS = new Set([
    'at_rail_boxcar', 'at_rail_coach', 'at_rail_flatcar', 'at_rail_loco', 'at_rail_tankcar',
    'eternian_wrack_cart', 'fellgang_common_ice_sledge', 'fellgang_vardo_wagon',
    'hl_rep_farm_cart', 'hl_rep_hand_cart', 'hl_rep_wagon', 'hl_rus_cart',
    'iziz_depot_tool_cart', 'nomad_camel_cart', 'nomad_camel_hawdaj', 'pa_hand_cart',
    'scyvoi_cart_ger', 'scyvoi_cart_supply', 'scyvoi_wagon_chief',
    'voth_city_caravan_cart', 'xanadu_court_palanquin'
  ]);

  /* Partition into Shard 0 (active settlement / Tier 4 keys in catalog-props.glb) + Shards 1..3 (all remaining legacy furniture!) */
  const shard0 = [];
  const legacyPool = [];
  const seen = new Set();
  const byCultureFallback = {};
  const tier4Cultures = new Set([
    'kimr', 'lizardmen', 'dalab', 'fellgang', 'jimjam', 'dasri', 'pylon', 'coyote',
    'tabisti', 'painted', 'korona', 'silkhead', 'fleet-born', 'shore-kin',
    'islander', 'hookfleet', 'pirates', 'delvers', 'outlaw'
  ]);
  const MUST_SHARD0 = new Set([
    'br_h_winged_totem', 'br_h_reviewing_dais', 'br_h_viewing_stand', 'br_h_guard_shelter', 'br_h_nest',
    'xanadu_court_peacock_throne', 'xanadu_court_bath_pool', 'xanadu_court_council_table',
    'xanadu_court_state_bed', 'xanadu_court_great_wheel', 'reedlake_common_bar',
    'xanadu_court_prism_stand', 'xanadu_court_moonglass_screen', 'xanadu_common_colour_chart_rack',
    'xanadu_common_lens_grinding_wheel', 'xanadu_court_bow_banner', 'eternian_common_arms_rack',
    'yuni_order_reading_table', 'generic_trade_bunk', 'generic_trade_trough', 'generic_trade_hayrack',
    'generic_trade_barrel', 'generic_trade_bin', 'generic_trade_weapon_rack', 'generic_trade_armour_stand',
    'generic_poor_hearth', 'generic_trade_larder', 'generic_trade_display', 'generic_trade_forge', 'generic_trade_anvil'
  ]);

  for (const A of KF.FURNS) {
    if (!A || !A.key || seen.has(A.key) || CARTS_SLEDS_KEYS.has(A.key)) continue;
    seen.add(A.key);
    const cu = A.culture || 'generic';
    const isPriority = MUST_SHARD0.has(A.key) || (
      ((tier4Cultures.has(cu) && !/_(trade|works|training)_/.test(A.key)) ||
       /^(anr_|dv_|ol_|ge_|arms_|war_|dil_|iziz_vassal_|ard_|hl_rus_|solta_|esper_|guari_|htalei_|mantis_|dasri_|geo_|qiblai_|yuni_(court|common|sahelian|poor)_|coyote_|tabisti_|xanadu_caravan_|xanadu_expat_|twohorns_|br_court_|br_common_|painted_|korona_|silkhead_)/.test(A.key) ||
       /_(common|court|poor)_(weapon_rack|armour_stand)$/.test(A.key))
      && !/_training_/.test(A.key)
    );
    if (isPriority) {
      shard0.push(A);
    } else {
      (byCultureFallback[cu] = byCultureFallback[cu] || []).push(A);
    }
  }

  for (const cu of Object.keys(byCultureFallback).sort()) {
    const arr = byCultureFallback[cu].slice().sort((a, b) => {
      const sa = (a.job ? 4 : 0) + ((a.w || 1) * (a.d || 1) + (a.h || 1));
      const sb2 = (b.job ? 4 : 0) + ((b.w || 1) * (b.d || 1) + (b.h || 1));
      return sb2 - sa;
    });
    const cap = cu === 'generic' ? 24 : 5;
    for (let i = 0; i < arr.length; i++) {
      if (i < cap) shard0.push(arr[i]);
      else legacyPool.push(arr[i]);
    }
  }

  const SHARD_SIZE = 960;
  const allEntries = [];
  for (const A of shard0) allEntries.push({ kind: 'furn', A, shardIdx: 0 });
  for (let i = 0; i < legacyPool.length; i++) {
    allEntries.push({ kind: 'furn', A: legacyPool[i], shardIdx: 1 + Math.floor(i / SHARD_SIZE) });
  }
  const transitStart = legacyPool.length;
  for (let i = 0; i < transitEntries.length; i++) {
    if (seen.has(transitEntries[i].key)) continue;
    seen.add(transitEntries[i].key);
    allEntries.push({ kind: 'transit', T: transitEntries[i], shardIdx: 1 + Math.floor((transitStart + i) / SHARD_SIZE) });
  }

  const pieces = [];
  const builders = {};
  const onlyKeys = (cfg.onlyKeys && cfg.onlyKeys.length) ? new Set(cfg.onlyKeys) : null;

  for (const item of allEntries) {
    if (item.kind === 'transit') {
      const T = item.T;
      if (onlyKeys && !onlyKeys.has(T.key)) continue;
      const useShard = onlyKeys ? 0 : item.shardIdx;
      const mountY = GLF.computeMountY(T, T.h);
      pieces.push({
        key: T.key,
        name: T.name,
        culture: T.culture,
        family: T.type,
        anchor: 'floor',
        mountY: r3(mountY),
        shardIdx: useShard,
        role: T.role,
        blurb: `${T.name} (${T.culture}, ${T.role}).`,
        w: r3(T.w), d: r3(T.d), h: r3(T.h),
        draft: 0, deckY: 0,
        variants: 1,
        variantNames: [T.variantNames[0]],
        waterline: false
      });
      builders[T.key] = (v, THREE_OUT) => {
        const res = T.buildGroup(v);
        if (!res || !res.grp) return null;
        const flat = res.sb.KCITY.flattenProto(res.grp, {});
        if (!flat || !flat.parts.length) return null;
        const outParts = convertCatalogFlatParts('catalog-props', flat, catPack, THREE_OUT, genTexDir, T.key, T, useShard);
        const fixtures = extractEmissiveFixtures(outParts, 3);
        return { parts: outParts, deckY: 0, draft: 0, fixtures, repairedStruts: outParts._repairedStruts || 0 };
      };
      continue;
    }

    const A = item.A;
    if (onlyKeys && !onlyKeys.has(A.key)) continue;
    const useShard = onlyKeys ? 0 : item.shardIdx;
    const dm = KF.entryDims ? KF.entryDims(A, 0) : { w: A.w || 1.2, d: A.d || 1.2, h: A.h || 1.2 };
    const ftype = Array.isArray(A.type) ? A.type[0] : (A.type || 'prop');
    const anc = A.anchor || 'floor';
    const mountY = GLF.computeMountY(A, dm.h || A.h || 1.0);
    pieces.push({
      key: A.key,
      name: A.name || A.key,
      culture: A.culture || 'generic',
      family: ftype,
      anchor: anc,
      mountY: r3(mountY),
      shardIdx: useShard,
      role: A.job ? ('trade: ' + A.job) : ftype,
      blurb: `${A.name || A.key} (${A.culture || 'generic'}${A.job ? ', ' + A.job : ''}, ${anc}).`,
      w: r3(dm.w || 1.2), d: r3(dm.d || 1.2), h: r3(dm.h || 1.2),
      draft: 0, deckY: 0,
      variants: 1,
      variantNames: ['Standard'],
      waterline: false
    });
    builders[A.key] = (v, THREE_OUT) => {
      const b = KF.batch({ indexed: true });
      const rec = b.place(A.key, 0, 0, 0, 0, { variant: v | 0, seed: 1, wealth: 0.85 });
      const grp = new sb.THREE.Group();
      b.flush(grp);
      const flat = sb.KCITY.flattenProto(grp, {});
      if (!flat || !flat.parts.length) return null;
      const outParts = convertCatalogFlatParts('catalog-props', flat, catPack, THREE_OUT, genTexDir, A.key, A, useShard);
      let fixtures = [];
      if (rec && Array.isArray(rec.lights) && rec.lights.length > 0) {
        for (const L of rec.lights.slice(0, 4)) {
          const c = new sb.THREE.Color(L.color == null ? 0xffb454 : L.color);
          fixtures.push({ pos: [r3(L.x || 0), r3(Math.max(0.2, L.y || 1.0)), r3(L.z || 0)], dir: [0, -1, 0], kind: 'lantern', color: [r3(c.r), r3(c.g), r3(c.b)], range: r3(L.distance || 8.0), amp: r3(L.intensity || 1.0) });
        }
      } else {
        fixtures = extractEmissiveFixtures(outParts, 2);
      }
      return { parts: outParts, deckY: 0, draft: 0, fixtures, repairedStruts: outParts._repairedStruts || 0, mountY: outParts._mountY };
    };
  }
  return { pieces, builders };
}

function loadCollection(colId, genTexDir) {
  if (colId === 'ringsea') return loadRingseaCollection(genTexDir);
  if (colId === 'port-ships') return loadPortShipsCollection(genTexDir);
  if (colId === 'mechs') return loadMechStyleCollection('mechs', cfg.sources.mechs, 'KratorMechs', genTexDir);
  if (colId === 'extraplanar') return loadMechStyleCollection('extraplanar', cfg.sources.extraplanar, 'KratorExtraplanar', genTexDir);
  if (colId === 'motor-vehicles') return loadMotorVehiclesCollection();
  if (colId === 'carts-sleds') return loadCartsSledsCollection();
  if (colId === 'fauna') return loadFaunaCollection();
  if (colId === 'resources') return loadResourcesCollection();
  if (colId === 'plants') return loadPlantsCollection(genTexDir);
  if (colId === 'catalog-props') return loadCatalogPropsCollection(genTexDir);
  throw new Error('Unknown collection: ' + colId);
}

// A canvas is saved to gen_tex/ top row first, and a GLB counts V down from the top; three counts it up from the bottom of a canvas
// texture (flipY). So a part that wears a drawn picture has its V turned over, once, on its way out. `genTexV` in the material's extras
// records it (tools/fix_gen_tex_v.py turns over packs written before 2026-12-22).
function turnPictureV(pt) {
  const ud = pt.mat.userData, uv = pt.geo.attributes.uv;
  if (!ud || !ud.genTex || !uv || ud.genTexV === 'down') return;
  for (let i = 1; i < uv.array.length; i += 2) uv.array[i] = 1 - uv.array[i];
  if (ud.uvOffset) ud.uvOffset = [ud.uvOffset[0], r3(1 - (ud.uvScale ? ud.uvScale[1] : 1) - ud.uvOffset[1])];
  ud.genTexV = 'down';
}

async function run() {
  const sbOut = createSandbox();
  const THREE_OUT = sbOut.THREE;
  const outSummary = { collections: {} };

  for (const colSpec of cfg.collections) {
    const cid = colSpec.id;
    const loaded = loadCollection(cid, cfg.exportGlb ? cfg.genTexDir : null);
    const maxVars = Math.max(1, cfg.variants || 4);
    const piecesDict = {};
    const order = [];
    const culturesSet = new Set();

    const shardRoots = new Map();
    const getShardRoot = (sIdx) => {
      let sr = shardRoots.get(sIdx);
      if (!sr) {
        sr = new THREE_OUT.Group();
        sr.name = sIdx === 0 ? ('vehicles_' + cid) : ('vehicles_' + cid + '_' + sIdx);
        sr.userData = {
          format: 'krator-vehicles-library',
          version: 1,
          collectionId: cid,
          shardIndex: sIdx,
          category: colSpec.category,
          waterline: !!colSpec.waterline
        };
        shardRoots.set(sIdx, sr);
      }
      return sr;
    };
    getShardRoot(0);

    const protoMeta = {};
    let builtProtos = 0, totalTris = 0, repairedPieces = 0, repairedStrutsTotal = 0, smokeErrors = [];

    for (const p of loaded.pieces) {
      order.push(p.key);
      if (p.culture) culturesSet.add(p.culture);
      const nv = cfg.mode === 'manifest' ? 1 : Math.min(maxVars, p.variants || 1);
      const sIdx = p.shardIdx == null ? 0 : p.shardIdx;
      const shardFile = sIdx === 0 ? (cid + '.glb') : (cid + '-' + sIdx + '.glb');
      let measuredV0 = null;

      for (let v = 0; v < nv; v++) {
        if (cfg.mode === 'manifest' && v > 0) break;
        let built = null;
        try {
          built = loaded.builders[p.key](v, THREE_OUT);
        } catch (err) {
          smokeErrors.push(`${p.key}#${v}: ${err && err.message ? err.message : String(err)}`);
          continue;
        }
        if (!built || !built.parts || !built.parts.length) {
          smokeErrors.push(`${p.key}#${v}: empty geometry`);
          continue;
        }
        if (built.repairedStruts > 0) {
          repairedPieces++;
          repairedStrutsTotal += built.repairedStruts;
        }
        const m = measureParts(built.parts);
        const effMountY = built.mountY != null ? r3(built.mountY) : (p.mountY || 0);
        if (v === 0) {
          measuredV0 = { w: m.w, d: m.d, h: m.h, airH: m.airH, draft: built.draft != null ? built.draft : m.draft, deckY: built.deckY || 0, mountY: effMountY, tris: m.tris, bounds: [m.minX, m.minY, m.minZ, m.maxX, m.maxY, m.maxZ] };
        }
        builtProtos++;
        totalTris += m.tris;

        if (cfg.exportGlb) {
          const nodeName = p.key + '__v' + v;
          const pGroup = new THREE_OUT.Group();
          pGroup.name = nodeName;
          const surfSummaries = [];

          built.parts.forEach((pt, si) => {
            turnPictureV(pt);
            const mud = pt.mat.userData || {};
            const triCnt = pt.geo.index ? (pt.geo.index.count / 3) : (pt.geo.attributes.position.count / 3);
            const mesh = new THREE_OUT.Mesh(pt.geo, pt.mat);
            mesh.name = nodeName + '_s' + si;
            mesh.userData = {
              surface: si,
              tris: triCnt,
              fam: mud.fam || null,
              texDir: mud.texDir || null,
              genTex: mud.genTex || null,
              glass: !!mud.glass,
              emissive: !!mud.emissive,
              triplanar: !!mud.triplanar,
              nonStructural: !!mud.nonStructural
            };
            pGroup.add(mesh);
            surfSummaries.push({
              surface: si,
              tris: triCnt,
              fam: mud.fam || null,
              lib: mud.lib || null,
              texDir: mud.texDir || null,
              genTex: mud.genTex || null,
              glass: !!mud.glass,
              emissive: !!mud.emissive,
              foam: !!mud.foam,
              triplanar: !!mud.triplanar,
              nonStructural: !!mud.nonStructural
            });
          });

          pGroup.userData = {
            collection: cid,
            key: p.key,
            variant: v,
            anchor: p.anchor || 'floor',
            mountY: effMountY,
            w: m.w, d: m.d, h: m.h,
            draft: built.draft != null ? built.draft : m.draft,
            deckY: built.deckY || 0,
            tris: m.tris
          };
          getShardRoot(sIdx).add(pGroup);
          protoMeta[p.key + '#' + v] = {
            node: nodeName,
            glb: shardFile,
            key: p.key,
            v,
            variantName: (p.variantNames && p.variantNames[v]) || ('v' + v),
            anchor: p.anchor || 'floor',
            mountY: effMountY,
            repairedStruts: built.repairedStruts || 0,
            w: m.w, d: m.d, h: m.h,
            airH: m.airH,
            draft: built.draft != null ? built.draft : m.draft,
            deckY: built.deckY || 0,
            bounds: [m.minX, m.minY, m.minZ, m.maxX, m.maxY, m.maxZ],
            tris: m.tris,
            fixtures: built.fixtures || [],
            seats: built.seats || [],
            surfaces: surfSummaries
          };
        }
      }

      const pEntry = Object.assign({}, p);
      delete pEntry.shardIdx;
      if (measuredV0) {
        pEntry.w = measuredV0.w;
        pEntry.d = measuredV0.d;
        pEntry.h = measuredV0.h;
        pEntry.airH = measuredV0.airH;
        pEntry.draft = measuredV0.draft;
        pEntry.deckY = measuredV0.deckY;
        pEntry.tris = measuredV0.tris;
        pEntry.bounds = measuredV0.bounds;
        if (cid === 'catalog-props') {
          pEntry.mountY = measuredV0.mountY;
        }
      }
      piecesDict[p.key] = pEntry;
    }

    let glbBytes = 0;
    const shardFiles = [];
    // One material object per distinct look before GLTFExporter (it shares a material only by object identity): the
    // builders give every part its own copy, and the fauna head pass (eyes, lids, horn, mouth) wrote fauna.eye 38,612
    // times (glb_readback: "material X is written N times identically"). The key is what the exporter writes.
    const dedupeMaterials = (root) => {
      const cache = new Map();
      let shared = 0;
      const tex = t => (t ? t.uuid : null);
      const hex = c => (c && c.getHex ? c.getHex() : null);
      const keyOf = m => {
        try {
          return JSON.stringify([m.type, m.name, hex(m.color), hex(m.emissive), m.emissiveIntensity, m.roughness,
            m.metalness, m.opacity, m.transparent, m.alphaTest, m.side, m.vertexColors, m.flatShading, m.depthWrite,
            tex(m.map), tex(m.normalMap), m.normalScale ? [m.normalScale.x, m.normalScale.y] : null,
            tex(m.roughnessMap), tex(m.metalnessMap), tex(m.emissiveMap), tex(m.aoMap), m.aoMapIntensity,
            tex(m.alphaMap), m.userData]);
        } catch (e) { return 'uuid:' + m.uuid; }
      };
      const one = m => {
        if (!m) return m;
        const k = keyOf(m);
        const hit = cache.get(k);
        if (hit) { if (hit !== m) shared++; return hit; }
        cache.set(k, m);
        return m;
      };
      root.traverse(o => {
        if (!o.isMesh || !o.material) return;
        o.material = Array.isArray(o.material) ? o.material.map(one) : one(o.material);
      });
      return shared;
    };
    if (cfg.exportGlb) {
      const sortedShardIdxs = Array.from(shardRoots.keys()).sort((a, b) => a - b);
      for (const sIdx of sortedShardIdxs) {
        const sRoot = shardRoots.get(sIdx);
        const sFile = sIdx === 0 ? (cid + '.glb') : (cid + '-' + sIdx + '.glb');
        dedupeMaterials(sRoot);
        const ab = await new Promise((res, rej) => {
          try {
            const exp = new THREE_OUT.GLTFExporter();
            exp.parse(sRoot, out => res(out), { binary: true, onlyVisible: true, embedImages: false });
          } catch (e) { rej(e); }
        });
        const buf = Buffer.from(ab);
        glbBytes += buf.length;
        fs.writeFileSync(path.join(cfg.outDir, sFile), buf);
        shardFiles.push(sFile);
        sRoot.clear();
      }
      const metaPath = path.join(cfg.outDir, cid + '.glb.json');
      fs.writeFileSync(metaPath, JSON.stringify({
        format: 'krator-vehicles-glb-meta',
        version: 2,
        collectionId: cid,
        category: colSpec.category,
        waterline: !!colSpec.waterline,
        texDirs: colSpec.texDirs || [],
        glbFile: cid + '.glb',
        shards: shardFiles,
        bytes: glbBytes,
        protoCount: builtProtos,
        totalTris,
        repairedPieces,
        repairedStrutsTotal,
        prototypes: protoMeta
      }, null, 2) + '\n', 'utf8');
    }

    outSummary.collections[cid] = {
      id: cid,
      name: colSpec.name,
      category: colSpec.category,
      waterline: !!colSpec.waterline,
      source: colSpec.source,
      texDirs: colSpec.texDirs || [],
      blurb: colSpec.blurb || '',
      shards: shardFiles.length ? shardFiles : undefined,
      repairedPieces,
      repairedStrutsTotal,
      pieceCount: order.length,
      protoCount: builtProtos,
      totalTris,
      bytes: glbBytes,
      cultures: Array.from(culturesSet).sort(),
      order,
      pieces: piecesDict,
      errors: smokeErrors
    };
  }

  process.stdout.write(JSON.stringify(outSummary));
}

run().catch(err => {
  process.stderr.write(String((err && err.stack) || err) + '\n');
  process.exit(1);
});
'''


def validate_glb_bytes(data):
    if len(data) < 28:
        raise ValueError('GLB shorter than 28 bytes (%d)' % len(data))
    magic, version, length, json_len, json_type = struct.unpack_from('<IIIII', data, 0)
    if magic != 0x46546C67 or version != 2 or length != len(data) or json_type != 0x4E4F534A:
        raise ValueError('invalid GLB header (magic=0x%x ver=%d len=%d/%d)' % (magic, version, length, len(data)))
    return json.loads(data[20:20 + json_len].decode('utf-8'))


def _run_node_pipeline(col_ids, mode='smoke', out_dir=DEFAULT_OUT, variants=4, only_keys=None):
    specs = [COLLECTION_BY_ID[cid] for cid in col_ids]
    node = find_node()
    preload = [
        find_three(),
        os.path.join(ROOT, 'godot', 'tools', 'vendor', 'GLTFExporter.r128.js'),
        os.path.join(ROOT, 'core', 'kits', '10-core-kits.js'),
        os.path.join(ROOT, 'core', 'city', '53-city-host-multikit.js'),
    ]
    if mode == 'export':
        os.makedirs(out_dir, exist_ok=True)

    with tempfile.TemporaryDirectory() as td:
        sources = {}
        if 'ringsea' in col_ids:
            p_rs = os.path.join(td, 'ringsea.src.js')
            p_tr = os.path.join(td, 'transit.src.js')
            p_xa = os.path.join(td, 'xanadu.src.js')
            open(p_rs, 'w', encoding='utf-8').write(_build_ringsea_sources())
            open(p_tr, 'w', encoding='utf-8').write(_build_transit_vessels_sources())
            open(p_xa, 'w', encoding='utf-8').write(_build_xanadu_lakecraft_sources())
            sources['ringsea'] = p_rs
            sources['transit'] = p_tr
            sources['xanadu'] = p_xa
        if 'port-ships' in col_ids:
            p_ps = os.path.join(td, 'port_ships.src.js')
            open(p_ps, 'w', encoding='utf-8').write(_build_port_ships_sources())
            sources['port-ships'] = p_ps
        if 'mechs' in col_ids:
            p_mc = os.path.join(td, 'mechs.src.js')
            open(p_mc, 'w', encoding='utf-8').write(_build_mechs_sources())
            sources['mechs'] = p_mc
        if 'extraplanar' in col_ids:
            p_xp = os.path.join(td, 'extraplanar.src.js')
            open(p_xp, 'w', encoding='utf-8').write(_build_extraplanar_sources())
            sources['extraplanar'] = p_xp
        if 'motor-vehicles' in col_ids:
            p_mv = os.path.join(td, 'motor_vehicles.src.js')
            open(p_mv, 'w', encoding='utf-8').write(_build_motor_vehicles_sources())
            sources['motor-vehicles'] = p_mv
        if 'carts-sleds' in col_ids:
            p_ar = os.path.join(td, 'ancient_rail.src.js')
            p_cc = os.path.join(td, 'catalog_carts.src.js')
            open(p_ar, 'w', encoding='utf-8').write(_build_ancient_rail_sources())
            open(p_cc, 'w', encoding='utf-8').write(_build_catalog_and_voth_carts_sources())
            sources['ancientRail'] = p_ar
            sources['catalogCarts'] = p_cc
            cb_map = {}
            for kid, bjs in _build_cultural_kit_bundles(['scyvoi', 'tungang', 'desert-nomads', 'eternian', 'molu-che']).items():
                bp = os.path.join(td, kid + '.bundle.js')
                open(bp, 'w', encoding='utf-8').write(bjs)
                cb_map[kid] = bp
            sources['culturalBundles'] = cb_map
        if 'fauna' in col_ids:
            p_fa = os.path.join(td, 'fauna.src.js')
            open(p_fa, 'w', encoding='utf-8').write(_build_fauna_sources())
            sources['fauna'] = p_fa
        if 'resources' in col_ids:
            p_res = os.path.join(td, 'resources.src.js')
            open(p_res, 'w', encoding='utf-8').write(_build_resources_sources())
            sources['resources'] = p_res
        if 'plants' in col_ids:
            p_pl = os.path.join(td, 'plants.src.js')
            open(p_pl, 'w', encoding='utf-8').write(_build_plants_sources())
            sources['plants'] = p_pl
        if 'catalog-props' in col_ids:
            p_cp = os.path.join(td, 'catalog_props.src.js')
            open(p_cp, 'w', encoding='utf-8').write(_build_catalog_props_sources())
            sources['catalogProps'] = p_cp

        cfg_path = os.path.join(td, 'cfg.json')
        runner_path = os.path.join(td, 'runner.js')
        open(cfg_path, 'w', encoding='utf-8').write(json.dumps({
            'root': ROOT,
            'mode': mode,
            'exportGlb': mode == 'export',
            'outDir': out_dir,
            'genTexDir': os.path.join(out_dir, 'gen_tex'),
            'variants': int(variants or 4),
            'onlyKeys': list(only_keys or []),
            'preload': preload,
            'collections': specs,
            'sources': sources,
        }))
        open(runner_path, 'w', encoding='utf-8').write(NODE_RUNNER_JS)
        res = subprocess.run([node, '--max-old-space-size=8192', runner_path, cfg_path], capture_output=True, text=True, encoding='utf-8')
        if res.returncode != 0:
            raise RuntimeError('vehicles_pack Node runner failed:\n%s' % (res.stderr[-3500:] or res.stdout[-3500:]))
        data = json.loads(res.stdout)
        if mode == 'export':
            for cid in col_ids:
                shards = data['collections'].get(cid, {}).get('shards') or [cid + '.glb']
                for sf in shards:
                    glb_p = os.path.join(out_dir, sf)
                    validate_glb_bytes(open(glb_p, 'rb').read())
        return data


def write_manifest(out_dir=DEFAULT_OUT, summary=None):
    os.makedirs(out_dir, exist_ok=True)
    if summary is None:
        summary = _run_node_pipeline([c['id'] for c in COLLECTIONS], mode='manifest', out_dir=out_dir, variants=1)
    cols = summary['collections']

    # If partial export, merge with existing manifest for registered COLLECTIONS only
    manifest_path = os.path.join(out_dir, 'vehicles-manifest.json')
    existing_cols = {}
    if os.path.isfile(manifest_path):
        try:
            existing_cols = json.load(open(manifest_path, encoding='utf-8')).get('collections', {})
        except Exception:
            existing_cols = {}
    registered_ids = [c['id'] for c in COLLECTIONS]
    merged_cols = {cid: existing_cols[cid] for cid in registered_ids if cid in existing_cols}
    for cid, cdata in cols.items():
        if cid not in COLLECTION_BY_ID:
            continue
        clean_c = dict(cdata)
        clean_c.pop('errors', None)
        merged_cols[cid] = clean_c

    total_pieces = sum(merged_cols[c['id']]['pieceCount'] for c in COLLECTIONS if c['id'] in merged_cols)
    total_protos = sum(merged_cols[c['id']].get('protoCount', merged_cols[c['id']]['pieceCount']) for c in COLLECTIONS if c['id'] in merged_cols)
    total_tris = sum(merged_cols[c['id']].get('totalTris', 0) for c in COLLECTIONS if c['id'] in merged_cols)

    doc = {
        'format': 'krator-vehicles-manifest',
        'version': 1,
        'collectionCount': len(merged_cols),
        'totalPieces': total_pieces,
        'totalPrototypes': total_protos,
        'totalTris': total_tris,
        'order': [c['id'] for c in COLLECTIONS if c['id'] in merged_cols],
        'collections': merged_cols,
    }
    txt = json.dumps(doc, indent=2, ensure_ascii=False) + '\n'
    with open(manifest_path, 'w', encoding='utf-8', newline=NL) as fh:
        fh.write(txt)
    return doc, len(txt.encode('utf-8')), manifest_path


def add_catalog_props(keys, out_dir=DEFAULT_OUT):
    """Append pieces the catalog-props pack lacks as one more shard; no shard already there is rewritten. A piece in the pack
    is refused (its shard would keep the old one). The next full --export-glb catalog-props files them in the usual shards."""
    cid = 'catalog-props'
    meta_p = os.path.join(out_dir, cid + '.glb.json')
    man_p = os.path.join(out_dir, 'vehicles-manifest.json')
    with open(meta_p, encoding='utf-8') as fh:
        meta = json.load(fh)
    with open(man_p, encoding='utf-8') as fh:
        man = json.load(fh)
    have = {p['key'] for p in meta['prototypes'].values()}
    dup = [k for k in keys if k in have]
    if dup:
        raise SystemExit('already in the pack: ' + ', '.join(dup))
    n = 1
    while os.path.exists(os.path.join(out_dir, '%s-%d.glb' % (cid, n))) or '%s-%d.glb' % (cid, n) in meta['shards']:
        n += 1
    shard = '%s-%d.glb' % (cid, n)
    with tempfile.TemporaryDirectory() as td:
        got = _run_node_pipeline([cid], mode='export', out_dir=td, variants=1, only_keys=keys)['collections'][cid]
        lost = [k for k in keys if k not in got['order']]
        if lost or got.get('errors'):
            raise SystemExit('not exported: %s %s' % (', '.join(lost), got.get('errors') or ''))
        import glb_readback
        if glb_readback.check([os.path.join(td, cid + '.glb')]):
            raise SystemExit('the new shard fails its read-back; nothing written')
        with open(os.path.join(td, cid + '.glb.json'), encoding='utf-8') as fh:
            new = json.load(fh)
        gen = os.path.join(td, 'gen_tex')
        for f in sorted(os.listdir(gen)) if os.path.isdir(gen) else []:
            os.makedirs(os.path.join(out_dir, 'gen_tex'), exist_ok=True)
            shutil.copyfile(os.path.join(gen, f), os.path.join(out_dir, 'gen_tex', f))
        shutil.copyfile(os.path.join(td, cid + '.glb'), os.path.join(out_dir, shard))
    for pk, p in new['prototypes'].items():
        p['glb'] = shard
        meta['prototypes'][pk] = p
    meta['shards'].append(shard)
    for q in ('bytes', 'protoCount', 'totalTris', 'repairedPieces', 'repairedStrutsTotal'):
        meta[q] += new[q]
    col = man['collections'][cid]
    fresh = [k for k in got['order'] if k not in col['pieces']]
    if fresh:                          # pieces --manifest has not listed yet
        col['order'] += fresh
        for k in fresh:
            col['pieces'][k] = got['pieces'][k]
        tris = sum(p['tris'] for p in new['prototypes'].values() if p['key'] in fresh)
        for d, q in ((col, 'pieceCount'), (col, 'protoCount'), (man, 'totalPieces'), (man, 'totalPrototypes')):
            d[q] += len(fresh)
        col['totalTris'] += tris
        man['totalTris'] += tris
        col['cultures'] = sorted(set(col['cultures']) | set(got['cultures']))
    for path, doc in ((meta_p, meta),) + (((man_p, man),) if fresh else ()):
        tmp = path + '.tmp'
        with open(tmp, 'w', encoding='utf-8', newline=NL) as fh:
            fh.write(json.dumps(doc, indent=2, ensure_ascii=False) + NL)
        os.replace(tmp, path)
    print('added %d pieces in %s (%d new to the manifest)' % (len(keys), shard, len(fresh)))
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description='Krator Vessels, Mechs & Vehicles sealer, manifest builder & Godot GLB exporter')
    ap.add_argument('--list', action='store_true', help='Print registered vehicle/vessel/mech collections')
    ap.add_argument('--manifest', action='store_true', help='Rebuild vehicles-manifest.json')
    ap.add_argument('--smoke', nargs='*', metavar='COLLECTION', help='Run headless Node build smoke test on named collections (or all)')
    ap.add_argument('--export-glb', nargs='*', metavar='COLLECTION', help='Export per-collection Godot .glb + .glb.json + gen_tex/*.png')
    ap.add_argument('--variants', type=int, default=4, help='Max variants per piece during --export-glb (default 4)')
    ap.add_argument('--out', metavar='DIR', default=DEFAULT_OUT, help='Output directory (default godot/data/vehicles)')
    ap.add_argument('--only', default='', help='With --export-glb catalog-props or fauna: a comma list of piece keys to export (a build''s own subset pack; default every piece)')
    ap.add_argument('--add', default='', help='A comma list of catalog piece keys the catalog-props pack lacks: append them as one more shard')
    args = ap.parse_args(argv)

    out_dir = os.path.abspath(args.out)
    if args.add:
        if HERE not in sys.path:
            sys.path.insert(0, HERE)
        return add_catalog_props([k.strip() for k in args.add.split(',') if k.strip()], out_dir)

    if args.list:
        mpath = os.path.join(out_dir, 'vehicles-manifest.json')
        M = json.load(open(mpath, encoding='utf-8')).get('collections', {}) if os.path.isfile(mpath) else {}
        print('%-16s %-10s %-9s %7s %8s %10s  %s' % ('COLLECTION', 'CATEGORY', 'WATERLINE', 'CLASSES', 'PROTOS', 'TRIS', 'SOURCE'))
        print('-' * 98)
        for c in COLLECTIONS:
            mc = M.get(c['id'], {})
            print('%-16s %-10s %-9s %7s %8s %10s  %s' % (
                c['id'], c['category'], 'yes' if c['waterline'] else 'no',
                mc.get('pieceCount', '?'), mc.get('protoCount', '?'), mc.get('totalTris', '?'), c['source']
            ))
        return 0

    if args.manifest:
        doc, nbytes, mpath = write_manifest(out_dir)
        print('wrote %s: %d collections, %d classes, %d tris (%.1f KB)' % (
            rel(mpath), doc['collectionCount'], doc['totalPieces'], doc['totalTris'], nbytes / 1024.0
        ))
        return 0

    if args.smoke is not None:
        ids = args.smoke if args.smoke else [c['id'] for c in COLLECTIONS]
        summary = _run_node_pipeline(ids, mode='smoke', out_dir=out_dir, variants=args.variants)
        bad = 0
        for cid in ids:
            r = summary['collections'].get(cid, {})
            errs = r.get('errors') or []
            if errs or r.get('pieceCount', 0) == 0:
                bad += 1
                print('FAIL %-16s pieces=%s protos=%s errors=%s' % (cid, r.get('pieceCount'), r.get('protoCount'), errs[:5]))
            else:
                print('PASS %-16s %3d classes, %3d prototypes, %8d tris, 0 errors' % (
                    cid, r['pieceCount'], r['protoCount'], r['totalTris']
                ))
        return 1 if bad else 0

    if args.export_glb is not None:
        ids = args.export_glb if args.export_glb else [c['id'] for c in COLLECTIONS]
        only = [k.strip() for k in args.only.split(',') if k.strip()]
        summary = _run_node_pipeline(ids, mode='export', out_dir=out_dir, variants=args.variants, only_keys=only)
        bad = 0
        for cid in ids:
            r = summary['collections'].get(cid, {})
            errs = r.get('errors') or []
            if errs:
                bad += 1
                print('WARN %-16s %d error(s): %s' % (cid, len(errs), errs[:3]))
            print('EXPORTED %-16s -> %s.glb (%.2f MB, %d classes, %d protos, %d tris)' % (
                cid, cid, r.get('bytes', 0) / 1048576.0, r['pieceCount'], r['protoCount'], r['totalTris']
            ))
        doc, _, mpath = write_manifest(out_dir, summary=summary)
        gen_dir = os.path.join(out_dir, 'gen_tex')
        n_gen = len(os.listdir(gen_dir)) if os.path.isdir(gen_dir) else 0
        print('updated %s (%d collections, %d classes, %d prototypes, %d generated sail/banner/deck PNGs)' % (
            rel(mpath), doc['collectionCount'], doc['totalPieces'], doc['totalPrototypes'], n_gen
        ))
        # read what was written back (ASSET-PACK-NOTES.md, idea 1), ratcheted: a new fault in a written file fails the export
        if HERE not in sys.path:
            sys.path.insert(0, HERE)
        import glb_readback
        bad |= glb_readback.check([os.path.join(out_dir, cid + '.glb') for cid in ids
                                   if os.path.isfile(os.path.join(out_dir, cid + '.glb'))])
        return 1 if bad else 0

    ap.print_help()
    return 0


if __name__ == '__main__':
    sys.exit(main())
