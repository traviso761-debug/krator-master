#!/usr/bin/env python3
"""Build the Xanadu, Oidong and High Rift region of the open world: dist/xanadu-oidong-highrift.html (openworld/PLAN-SITES.md).

The second region (the owner, 2026-11-10): the Xanadu Sultanate, the Oidong Valley and the High Rift on map 5.1 at 1:1
(1,780 x 582 km at 1 km cells, cut by tools/scale-model/cut_site.py) on core/world, the Xanadu and Oidong kits growing on
their overlays, and three sites planned on that ground (core/world/48s-world-sites.js, baked by core/world/bake_sites.py
to plan/sites.json): Erehwon's and Qiblai's farming and ranching villages and Longsong's three, on core/hamlet's `xanadu`
row, drawn with the Xanadu building kit (kits/xanadu/kit_bundle.py, XAK), a road from each village to its town and the
roads between the towns. The towns themselves are their pages' (settlements/xanadu, settlements/longsong).

  data/         region.json and the rasters (tools/scale-model/cut_site.py xanadu-oidong-highrift), embedded as PNGs and
                decoded in the page (core/world/98-world-start.js): decoded at build time they would be ~28 MB, over the page cap
  plan/         sites.json (python3 core/world/bake_sites.py xanadu-oidong-highrift)
  src/          43 (the fields the kits read that the world does not make), 44 (the lake's small islands: the scale model's
                landform records, tools/scale-model/model/data/landforms.json), 46 (config), 47 (kits), 48 (the sites' spec),
                48k (the lava tubes' spec: Route A of the Twins crossing, core/world 42k and 88k), 49 (the Xanadu kit's pass
                table as data)

  python3 build.py
  python3 build.py --no-checks
"""
import os, sys                                   # item 25 (the survey): a plain run goes through tools/build.py
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools')); import buildlib; sys.path.pop(0)
buildlib.through_tools_build(__file__)           # build-inputs.json is always written (KRATOR_ALLOW_PLAIN_BUILD=1 skips it)
import base64, importlib.util, json, os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools')); import build_sources as BSRC   # --list-sources (tools/dep_graph.py)
SRC = os.path.join(HERE, 'src')
DATA = os.path.join(HERE, 'data')
PLAN = os.path.join(HERE, 'plan', 'sites.json')
LANDFORMS = os.path.join(ROOT, 'tools', 'scale-model', 'model', 'data', 'landforms.json')   # the model's sub-cell landforms (edit 5.1-512)
DIST = os.path.join(HERE, 'dist')
OUT = 'xanadu-oidong-highrift.html'
WORLD_SRC = os.path.join(ROOT, 'core', 'world')   # the world's fragments (core/world, read in place)
RASTERS = ['elev', 'wlev', 'clim', 'rain', 'temp', 'biome', 'mask', 'scarpl', 'scarpu', 'scarpw']

_cp = os.path.join(ROOT, 'tools', 'check_port.py')
if os.path.isfile(_cp) and '--no-checks' not in sys.argv and \
        subprocess.call([sys.executable, _cp, '--quiet', HERE]) != 0:
    sys.exit('build.py: the port lint failed (tools/check_port.py); fix the fragment or retag it in PORT.md')

# the kits under the sites: the Xanadu kit (its pass table as data: src/49) and the Oidong kit (its own pass table)
KIT_FRAGS = (
    [('biomes/xanadu/src', f) for f in ('50-biome-xanadu-species.js', '52-biome-xanadu-library.js', '55-biome-xanadu-trees.js',
                                        '60-biome-xanadu-floor.js', '65-biome-xanadu-dress.js', '70-biome-xanadu.js')]
    + [('biomes/oidong/src', f) for f in ('50-biome-oidong-species.js', '55-biome-oidong-trees.js', '60-biome-oidong-floor.js',
                                          '70-biome-oidong.js')])
KIT_LAST = {'xanadu': '70-biome-xanadu.js', 'oidong': '70-biome-oidong.js'}
sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
import matlib_pack as _mp   # noqa: E402
PACK_KITS = ['xanadu', 'oidong']
SIDE = None if '--inline-packs' in sys.argv else {}
def _fams(path):
    pj = os.path.join(path, 'tex', 'pack.json')
    return sorted(json.load(open(pj, encoding='utf8')).get('families', {})) if os.path.isfile(pj) else []
_DROP = lambda k: k.startswith('tower') or k.startswith('jetty')   # the ground sets stay: the near ground's S4 layers (core/world/81-world-terrain.js)
PACK_EXCL = {k: [f for f in _fams(os.path.join(ROOT, 'biomes', k)) if _DROP(f)] for k in PACK_KITS}
# the Twins kit's pack: only the titanium basalt's face (rock.basalt.titanium), the lava tubes' rock (core/world 88k)
PACK_EXCL['twins'] = [f for f in _fams(os.path.join(ROOT, 'biomes', 'twins')) if f != 'rockFace']
# the Xanadu building kit's library pack (still settlements/xanadu's), only the families the village buildings draw
# (settlements/longsong/build.py XA_FAMS, the same villages)
XA = os.path.join(ROOT, 'kits', 'xanadu')
XA_FAMS = ('cloth', 'clothR', 'corrugate', 'plaster', 'stone', 'tarp', 'thatch', 'white', 'wood', 'woodV', 'xBandC', 'xEarth', 'xMosC',
           'xMosD', 'xPenbey', 'xRubble', 'xSun', 'xTiles', 'xValance', 'xWash')
LDF = lambda *fs: [('ld', f) for f in fs]
FURN_CULTURES = ['xanadu', 'eastabyss', 'generic', 'generic-goods', 'qiblai']   # every piece a Xanadu house's room takes (core/hamlet/rooms
# bake_rooms.js CULTURES; the same list as openworld/oidong-highrift/build.py, whose 88t this page reads in place)
# the pitched camps' registrations on core/world's KWCAMPS and what they read (from the repo root): the page's list and
# core/world/bake_sites.py (camps_js) both take this constant, so the bake and the page plan the camps on one set of files
CAMPS_JS = ['core/region/data/xan-tune.js', 'core/world/48c-camps-xanadu.js']
CORE_BIOME =['10-core-head.js', '20-core-kit.js', '30-core-foliage.js', '30s-core-season-flush.js', '31b-core-leafset.js', '31j-core-joint.js',
              '32-core-variants.js', '33-core-fungoid.js', '34-core-impostor.js', '35-core-anim.js', '36-core-walker.js', '38-core-fire.js',
              '39-core-lean.js']
# the region's resources (core/world/world_data.py: the geology cropped to the box; kits/resources' field, read in place)
import importlib.util as _ilu   # noqa: E402
_wds = _ilu.spec_from_file_location('core_world_data', os.path.join(ROOT, 'core', 'world', 'world_data.py'))
_WD = _ilu.module_from_spec(_wds); _wds.loader.exec_module(_WD)
RES_FRAGS = _WD.RES_FRAGS
ORDER = (
    LDF('00-head.html') + [('gen', '05-world-data.js'),
     ('core/shader', '06-core-khook.js'), ('core/shader', '06b-core-kcolor.js'),
     ('core/rand', '08-core-rand.js'), ('core/clock', '20-core-clock.js'), ('core/terrain', '38-core-relief.js'),
     ('core/shadow', '10-core-shadow.js'), ('core/shadow/host', '12-core-shadow-host.js'),
     ('core/terrain', '45-core-horizon.js'), ('core/terrain/host', '45-core-horizon-shade.js'), ('core/terrain', '43-core-ground.js')]
    + [('core/biome', f) for f in CORE_BIOME]
    + [('core/space', '20-core-space.js'), ('core/biome', '40-core-place.js'), ('core/biome', '41-core-env.js'),
       ('core/tags', '50-core-tags.js'), ('core/tags', '52-core-tags-vocab.js'),
       ('core/atmos', '89-atmos-0-core.js'), ('core/atmos', '89-atmos-0p-presets.js'), ('core/atmos', '89-atmos-a-waves.js'),
       ('core/atmos', '89-atmos-b-skylight.js'), ('core/atmos', '89-atmos-8-export.js'),
       # the weather (Stage 8 V9, G-weather W2): core/world's HOST.weather() binds it; the region starts clear, ?weather=<mode>
       ('core/atmos', '89-atmos-4-weather.js'), ('core/atmos', '89-atmos-9-host.js'), ('core/atmos/host', '89-atmos-e-weatherhost.js'),
       ('core/atmos/fx', '89-atmos-fx-raincover.js'),
       # the shared sky (W8, STAGE-8/G-weather.md section 6): core/world's SKY_SHARED (80) draws it, with the moving cells (W5: the
       # region opens 'live'), their lightning and the volumetric clouds (W6)
       ('core/atmos/sky', '89-atmos-e-skymodel.js'), ('core/atmos/sky', '89-atmos-f-skypresets.js'), ('core/atmos/sky', '89-atmos-g-sky.js'),
       ('core/atmos/host', '89-atmos-h-skyhost.js'), ('core/atmos/sky', '89-atmos-m-volclouds.js'), ('core/atmos/host', '89-atmos-m-volhost.js'),
       ('core/atmos/wx', '89-atmos-wx-cells.js'), ('core/atmos/wx', '89-atmos-wx-host.js'), ('core/atmos/fx', '89-atmos-fx-lightning.js'),
       ('core/water', '20-core-water.js'), ('core/water', '21-core-water-shore.js'), ('core/water', '22-core-water-flow.js'),
       ('core/water', '50-core-water-draw.js'), ('core/water', '51-core-water-kinds.js'), ('core/water/farbed', '53-core-water-farbed.js'),
       ('core/materials/record', '23-mat-record.js'), ('core/materials/record', '24-tex-def.js'), ('core/materials/record', '25-matlib-host.js'),
       ('core/materials/record', '26-matlib-bind.js'),
       ('biomes/sedesert/src', '35-core-strata.js'),
       # core/export (as openworld/oidong-highrift): the Xanadu kit's flora library for Godot's native Erehwon
       # (tools/godot_flora.py through core/world 94's prepareFloraLib)
       ('core/export', '07-core-export.js'), ('core/export', '09-core-export-adapters.js'), ('core/export', '10-core-export-scene.js')]
    + [('core/mask', '25-core-mask.js'), ('core/mask', '27-core-mask-distance.js'), ('core/coast', '30-core-coast.js')]   # core/coast (KCOAST): the natural coasts; core/mask's distance under it
    + LDF('40-world-smooth.js', '43-world-relief.js', '43m-world-micro.js', '44-world-streams.js') + [('core/terrain', '37-core-stacks.js')] + LDF('43b-world-landforms.js')   # relief P8: smoothed, relief, streams, landforms (SITES.json)
    + LDF('41-world-fields.js', '42-world-roads.js', '42b-world-bridges.js')   # 42b: the roads bridged over the rivers (Thalaba's Bridj, 2026-11-16)
    # the caverns (core/world 42k: WTUBES, the tubes as records on core/terrain's KCAVERN; 88k draws them): Route A's tubes, src/48k
    + [('core/terrain', '39-core-cavern.js'), ('core/terrain/host', '39e-core-cavern-draw.js'), ('ld', '42k-world-caverns.js')]
    + LDF('43-world-xoh.js', '44c-world-coast.js')
    + [('src', '44-world-landforms.js')]   # the lake's islands, chained on WORLD.landHook after core/coast's (44c)
    + LDF('45-world-host.js') + [('src', '46-world-config.js'), ('src', '47-world-kits.js'),
     ('biomes/hyperjungle/src', '41-hyperjungle-globals.js')]
    + [('pack', k) for k in PACK_KITS] + [('xapack', 'xanadu')] + [('pack', 'twins')]   # twins: only its rockFace (the tubes' basalt)
    + KIT_FRAGS
    # the sites: the Xanadu building kit (XAK) and the kit-piece flattener the isle demo shares, core/city's primitives,
    # core/hamlet, the site planner, this region's spec and the Xanadu kit's pass table as data
    + [('xak', 'XAK'), ('settlements/isle-demo/src', '58-isle-protos.js'),
       ('core/city', '33-city-strategies.js'), ('core/city', '15-city-ground.js'),   # 15 after 33, which makes KCITY: the stance 33's strategies name
       ('core/hamlet', '10-hamlet-wood.js'), ('core/hamlet', '12-hamlet-gather.js'),
       ('core/hamlet', '14-hamlet-farmland.js'), ('core/hamlet', '16-hamlet-names.js'), ('core/hamlet', '18-hamlet-names.js'),
       ('core/hamlet', '20-hamlet-cultures.js'), ('core/hamlet', '30-hamlet-village.js'),
       ('ld', '48s-world-sites.js'), ('src', '47g-site-gihon-landing.js'), ('src', '48-world-site.js'), ('src', '48k-world-tubes.js'), ('ld', '49-world-xanadu.js'),
       # the pitched camps (settlements/xanadu/WORKS-PLAN.md W2): core/camp, the Tents kit's boxes, core/world's KWCAMPS (48w,
       # Stage 8 T26) and the Sultanate's registrations on it (CAMPS_JS, which core/world/bake_sites.py reads too); 88s draws them
       ('core/camp', '10-camp-cultures.js'), ('core/camp', '20-camp-census.js'), ('core/camp', '30-camp-pitch.js'), ('core/camp', '50-camp-tents.js'),
       ('kits/tents/src', '33-tn-table.js'), ('ld', '48w-world-camps.js')] + [tuple(p.rsplit('/', 1)) for p in CAMPS_JS]
    + LDF('80-world-sky.js', '81-world-terrain.js', '83-world-water.js', '83w-world-seas.js', '83s-world-streams.js', '84-world-nursery.js',
          '85-world-flora.js', '86-world-floor.js', '87-world-places.js', '88-world-towns.js', '88s-world-sites.js')
    # the village houses' furnished rooms (core/hamlet/rooms), as openworld/oidong-highrift takes them: the catalog's furniture,
    # KHROOMS and its data, and that region's 88t (read in place), which seats the houses with a room before 88s builds them
    # and furnishes each village's group it builds (the owner, 2026-12-08: the furnished Oidong village interiors on this page)
    + [('furn', 'KratorFurniture'), ('hrooms', 'KHAMLET_ROOMS_DATA'), ('core/hamlet/rooms', '50-hamlet-rooms.js'),
       ('openworld/oidong-highrift/src', '88t-world-hamlet-rooms.js')]
    + LDF('88b-world-bridges.js', '88k-world-caverns.js', '88l-world-landforms.js')
    + [('resgeo', 'geology')] + RES_FRAGS + [('ld', '49r-world-resources.js'), ('ld', '89r-world-resources-map.js')]   # the resources: census, layers, markers
    + LDF('90-world-camera.js', '91-world-probe.js', '93-world-propose.js', '94-world-export.js', '98-world-start.js', '99-tail.html')   # 93: proposing a site; 94: the export
)
HEAD = [('<title>Krator Little Demo</title>', '<title>Krator: Xanadu, Oidong and the High Rift</title>'),
        ("<b>Little Demo</b> · the scale model's eastern desert at 1:1",
         "<b>Xanadu, Oidong and the High Rift</b> · the Sultanate's vale, the monks' valley and the High Rift at 1:1")]
FORBID = ['kdef(', 'kput(', 'kbake(', 'BUCKET[', 'MBK[', 'FAMMAT[', 'PLATS', 'BRIDGES', 'TOWERS', 'RIVER', 'PALISADE', 'KOFF']


def find_node():
    import shutil
    for c in (os.environ.get('NODE'), shutil.which('node'), r'C:\Program Files\nodejs\node.exe'):
        if c and (shutil.which(c) or os.path.isfile(c)):
            return shutil.which(c) or c
    return None


# THE RASTERS BESIDE THE PAGE (Stage 8 step 21): with the re-run model's streams (Stage 8 step 16) the page reached
# 16.75 MB, over its 16 MB cap, with every library pack already in a sidecar. The region's PNGs (WORLD_DATA.png, ~5.9 MB
# of base64) go into dist/xanadu-oidong-highrift.tex.rasters.js, loaded by a <script src> ahead of the page's code as the
# packs are; the page reads them as KWORLD_PNG. The name follows the packs' <page>.tex.<key>.js so the gallery copies the
# file beside the page instead of inlining it (gallery/build_gallery.py bundle(), gallery/split_site.py). It sets no
# KMAT_SIDE entry (tools/textures/page_pack.py reads those as packs). --inline-packs puts the rasters back in the page.
RASTER_SIDE = 'xanadu-oidong-highrift.tex.rasters.js'
RASTER_LOADER = ("(typeof KWORLD_PNG!=='undefined'?KWORLD_PNG:(console.warn('WORLD: the rasters are missing (the page\\'s "
                 + RASTER_SIDE + " did not load)'),{}))")


def write_raster_sidecar(png_js, html):
    """Write the rasters' sidecar beside the page and return html with its <script src> ahead of the first script."""
    with open(os.path.join(DIST, RASTER_SIDE), 'w', encoding='utf-8', newline='\n') as fh:
        fh.write('/* GENERATED by openworld/xanadu-oidong-highrift/build.py: the region\'s rasters (WORLD_DATA.png, the PNGs '
                 'core/world/98-world-start.js decodes). Do not edit. */\nwindow.KWORLD_PNG = ' + png_js + ';\n')
    i = html.find('<script')
    if i < 0:
        sys.exit('build.py: the page has no <script> to load %s ahead of' % RASTER_SIDE)
    return html[:i] + '<script src="%s"></script>\n' % RASTER_SIDE + html[i:]


def data_fragment(side=None):
    """the region's meta and rasters (PNGs the page decodes), and the baked plan: WORLD_DATA.sites, and its roads (each
    village's and the towns' links) as the world's roads (the ground is shaped to them and the terrain draws them).
    With side (a dict), the rasters' JSON goes into side['png'] and the page reads them from the sidecar (RASTER_SIDE)."""
    if not os.path.isfile(PLAN):
        sys.exit('build.py: no plan/sites.json: run python3 core/world/bake_sites.py xanadu-oidong-highrift')
    meta = json.load(open(os.path.join(DATA, 'region.json'), encoding='utf-8'))
    png = {k: base64.b64encode(open(os.path.join(DATA, k + '.png'), 'rb').read()).decode('ascii') for k in RASTERS}
    P = json.load(open(PLAN, encoding='utf-8'))
    # the villages' roads are laid (the ground shaped to them); the links between the towns stay records in the plan and are
    # not laid yet: they cross the rivers' carved channels, and the world has no bridge, so their fill would bury the rivers
    # (KNOWN_ISSUES.md)
    roads = [dict(r, town=r['to']) for S in P['sites'] for r in S['roads']]
    # the ways (core/world 48s `ways`: a town's road to a point, bridged like the villages' roads) are laid too: Thalaba's
    # expedition road up Godshearth's gorge toward the Spillway (2026-11-16, the owner: "Grow the cut up the gorge")
    roads += [dict(w, town=w['from']) for w in P.get('ways', [])]
    # the scale model's sub-cell landforms inside the cut (edit 5.1-512's islands), stamped by src/44-world-landforms.js
    bx = meta['frame']['box_px']
    lf = [r for r in json.load(open(LANDFORMS, encoding='utf-8'))['landforms'] if bx[0] <= r['px'] <= bx[2] and bx[1] <= r['py'] <= bx[3]]
    png_js = json.dumps(png)
    if side is not None:
        side['png'] = png_js
        png_js = RASTER_LOADER
    return ('// ==================== 05-world-data.js (generated by build.py from data/ and plan/: do not edit)\n'
            'var WORLD_DATA={meta:' + json.dumps(meta, separators=(',', ':'), ensure_ascii=False) + ',png:' + png_js
            + ',sites:' + json.dumps(P, separators=(',', ':'), ensure_ascii=False)
            + ',roads:' + json.dumps({'format': 'krator-openworld-roads', 'version': 1, 'roads': roads}, separators=(',', ':'))
            + ',landforms:' + json.dumps(lf, separators=(',', ':'), ensure_ascii=False) + '};\n')


# Gihon's villages (2026-11-22) draw the lake trades (87k: the Xanadu row by name's fermentary and tea factory, and the
# Landing's serai), the lake craft and the harbour (88d, 88f: the Landing's mole runs, lights, barges and waterfront
# warehouses). Until Stage 8 B9 (2026-11-24) this build added them to its XAK by name (XAK_EXTRA); they are in the kit's
# FILES now (kits/xanadu/xanadu.py), so every XAK has them, 88g's works with them: the bake sizes every src file (core/world/
# bake_sites.py), so the baked plan and the page's still agree


def xak_bundle():
    spec = importlib.util.spec_from_file_location('xanadu_kit_bundle', os.path.join(ROOT, 'kits', 'xanadu', 'kit_bundle.py'))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    js, _ = mod.bundle('XAK')
    return js


def main():
    out, bad = [], []
    rside = None if SIDE is None else {}   # the rasters' sidecar (RASTER_SIDE); --inline-packs keeps them in the page
    for where, f in ORDER:
        if where == 'resgeo':   # the region's geology (core/world/world_data.py geology_fragment: kits/resources' data cropped to the box)
            out.append(_WD.geology_fragment(DATA))
            continue
        if where == 'gen':
            out.append(data_fragment(rside))
            continue
        if where == 'pack':
            out.append('\n// ==================== the library pack: biomes/%s\n' % f)
            out.append(_mp.fragment(os.path.join(ROOT, 'biomes', f), f, exclude=PACK_EXCL[f], side=SIDE))
            continue
        if where == 'xapack':   # the Xanadu building kit's maps (settlements/xanadu's pack, the village families only)
            out.append('\n// ==================== the library pack: settlements/xanadu (the village buildings\' families)\n')
            out.append(_mp.fragment(XA, 'xanadu', exclude=[k for k in _fams(XA) if k not in XA_FAMS], side=SIDE))
            continue
        if where == 'furn':     # the catalog's furniture (kits/catalog/furniture_bundle.py): the Xanadu houses' rooms' pieces
            sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
            import furniture_bundle
            out.append('\n// ==================== the catalog\'s furniture (kits/catalog/furniture_bundle.py, for the village rooms)\n')
            # with its detail maps (tex=True), in the sidecar as the library packs (Longsong's page does the same)
            out.append(furniture_bundle.bundle(FURN_CULTURES, harvested=True, tex=True, side=SIDE) + '\n')
            continue
        if where == 'hrooms':   # core/hamlet/rooms/rooms.json, the Xanadu kit's rooms (the region's villages are that kit's)
            with open(os.path.join(ROOT, 'core', 'hamlet', 'rooms', 'rooms.json'), encoding='utf8') as fh:
                D = json.load(fh)
            D['rooms'] = {k: R for k, R in D['rooms'].items() if R.get('kit') == 'xanadu'}
            out.append('\n// ==================== core/hamlet/rooms/rooms.json (the Xanadu houses\' rooms; GENERATED, do not edit)\n')
            out.append('var KHAMLET_ROOMS_DATA=%s;\n' % json.dumps(D, separators=(',', ':'), sort_keys=True))
            continue
        if where == 'xak':
            out.append('\n// ==================== the Xanadu building kit (kits/xanadu/kit_bundle.py, sealed as XAK)\n')
            out.append(xak_bundle())
            continue
        path = os.path.join(WORLD_SRC, f) if where == 'ld' else os.path.join(ROOT if where != 'src' else HERE, where, f)
        s = open(path, encoding='utf8').read()
        if where == 'ld' and f == '00-head.html':
            for old, new in HEAD:
                if s.count(old) != 1:
                    sys.exit("core/world/00-head.html changed: '%s' not found once; update HEAD in build.py" % old)
                s = s.replace(old, new)
        if where.startswith('biomes/') and '-biome-' in f:
            for w in FORBID:
                if w in s:
                    bad.append('%s/%s: uses %s' % (where, f, w))
        out.append('\n// ==================== %s/%s\n' % (where, f) if f.endswith('.js') else '')
        out.append(s)
    if bad:
        sys.exit('BIOME FRAGMENT DEPENDS ON A HOST ENGINE:\n  ' + '\n  '.join(bad))
    for k, last in KIT_LAST.items():
        body = open(os.path.join(ROOT, 'biomes', k, 'src', last), encoding='utf8').read()
        if not re.search(r'^[^/\n]*BIO\.kitEnd\(', body, re.M):
            sys.exit('KIT %s: its last listed fragment (%s) does not call BIO.kitEnd: list the fragment that does' % (k, last))
    BSRC.report()
    html = ''.join(out)
    os.makedirs(DIST, exist_ok=True)
    if SIDE:
        html = _mp.write_sidecar(SIDE, html, DIST, 'xanadu-oidong-highrift.tex.js')
    if rside:
        html = write_raster_sidecar(rside['png'], html)
    elif os.path.isfile(os.path.join(DIST, RASTER_SIDE)):   # --inline-packs: no stale rasters beside the page
        os.remove(os.path.join(DIST, RASTER_SIDE))
    dst = os.path.join(DIST, OUT)
    open(dst, 'w', encoding='utf8', newline='\n').write(html)
    node = find_node()
    note = 'syntax NOT CHECKED (no node: set NODE=/path/to/node)'
    if node:
        js = re.findall(r'<script>(.*?)</script>', html, re.S)
        tmp = os.path.join(DIST, '.syntax-check.js')
        open(tmp, 'w', encoding='utf8').write('\n'.join(js))
        r = subprocess.run([node, '--check', tmp], capture_output=True, text=True)
        os.remove(tmp)
        if r.returncode:
            sys.exit('SYNTAX ERROR:\n' + r.stderr[-3000:])
        note = 'syntax checked'
    print('built dist/%s  (%d fragments, %d KB)  %s' % (OUT, len(ORDER), len(html) // 1024, note))


if __name__ == '__main__':
    main()
