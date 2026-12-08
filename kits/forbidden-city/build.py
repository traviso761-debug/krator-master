#!/usr/bin/env python3
"""kits/forbidden-city: the Forbidden City at the centre of Fulcrum, the Eternal State's capital: a hexagram of courts
round the Sanctum, forked from the Star Arcology (kits/star-arcology: its star geometry, expansion, builder and star
and gate drawing are read in place) and reading the Sanctum's own plan in place (kits/ancients/targets/sanctum).

Build via:
    python3 tools/build.py kits/forbidden-city
"""
import importlib.util, os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import buildlib                                   # noqa: E402
buildlib.through_tools_build(__file__)            # item 25: build-inputs.json is always written
import build_sources as BSRC                      # noqa: E402  (--list-sources: tools/dep_graph.py)

if '--no-checks' not in sys.argv and subprocess.call(
        [sys.executable, os.path.join(ROOT, 'tools', 'check_port.py'), '--quiet', HERE]) != 0:
    sys.exit('build.py: the port lint failed (tools/check_port.py); fix the fragment or retag it in PORT.md')

try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass

SRC = os.path.join(HERE, 'src')
DIST = os.path.join(HERE, 'dist')
OUT = 'forbidden-city.html'
CORE = os.path.join(ROOT, 'core')

PATH = {f: os.path.join(SRC, f) for f in os.listdir(SRC) if not f.startswith('.')}


def add_rel(rel_list):
    for r in rel_list:
        f = os.path.basename(r)
        if f not in PATH:
            PATH[f] = os.path.join(ROOT, *r.split('/'))


# 1. core: rand, drawn ground, the biome core (for the gardens' trees), tags, space, walk, shadow, export, materials, water, atmos
CORE_RAND = ['core/rand/08-core-rand.js']
CORE_DRAWN = ['core/drawn/10-core-drawn.js']
CORE_BIOME = buildlib.CORE_BIOME_MIN + [
    'core/biome/31j-core-joint.js',
    'core/biome/32-core-variants.js',
    'core/biome/33-core-fungoid.js',
    'core/biome/33b-core-bamboo.js',
    'core/biome/41-core-env.js',
    'core/biome/42-core-export.js',
    'core/biome/43-core-export-host.js',
    'core/biome/44-core-stage.js',
]
CORE_TAGS = ['core/tags/50-core-tags.js', 'core/tags/52-core-tags-vocab.js', 'core/tags/53-core-tags-host.js']
CORE_EXTRAS = [
    'core/export/07-core-export.js',
    'core/export/09-core-export-adapters.js',
    'core/shadow/10-core-shadow.js',
    'core/shadow/host/12-core-shadow-host.js',
    'core/space/20-core-space.js',
    'core/walk/20-core-walk.js',
    'core/materials/record/23-mat-record.js',
    'core/materials/record/25-matlib-host.js',
]
CORE_WATER = [
    'core/water/20-core-water.js',
    'core/water/21-core-water-shore.js',
    'core/water/22-core-water-flow.js',
    'core/water/50-core-water-draw.js',
    'core/water/51-core-water-kinds.js',
    'core/water/ext/57-core-water-audit.js',
]
CORE_ATMOS = [
    'core/atmos/89-atmos-0-core.js',
    'core/atmos/89-atmos-0p-presets.js',
    'core/atmos/89-atmos-8-export.js',
    'core/atmos/89-atmos-9-host.js',
    'core/atmos/89-atmos-a-waves.js',
    'core/atmos/89-atmos-b-skylight.js',
    'core/atmos/host/89-atmos-c-hostbind.js',
    'core/atmos/sky/89-atmos-e-skymodel.js',
    'core/atmos/sky/89-atmos-f-skypresets.js',
    'core/atmos/sky/89-atmos-g-sky.js',
    'core/atmos/host/89-atmos-h-skyhost.js',
    'core/atmos/host/89-atmos-i-skybiome.js',
]
add_rel(CORE_RAND + CORE_DRAWN + CORE_BIOME + CORE_TAGS + CORE_EXTRAS + CORE_WATER + CORE_ATMOS)

# 2. what the fork stands on, read in place: the Star Arcology's star geometry, star expansion, faceted builder and its
# star and gate drawing; and the Sanctum's own plan (records only: it needs core/rand and nothing else)
add_rel(['kits/star-arcology/src/40-sa-geom.js', 'kits/star-arcology/src/41-sa-plan.js',
         'kits/star-arcology/src/50-sa-kit.js', 'kits/star-arcology/src/52-sa-star.js'])
PATH['41s-sanctum-plan.js'] = os.path.join(ROOT, 'kits', 'ancients', 'targets', 'sanctum', '8ar0-sanctum-plan.js')

# 2b. the Eternian kit's statuary, read in place (kits/eternian/heads/HEADS.md): the head generator, the twelve cast
# (MakeHuman) heads and the deco-robed cast statues. With 42b and 43b in the page the generator gives cast work
add_rel(['kits/eternian/src/42-et-head.js', 'kits/eternian/src/42b-et-head-cast.js', 'kits/eternian/src/43b-et-statue-cast.js'])

# 2c. interiors and furniture: core/furnish (the placement record pass and its draw step); the catalogue's furniture and
# the interiors core come bundled as one virtual fragment below (KratorFurniture, KratorInteriors)
add_rel(['core/furnish/50-core-furnish.js', 'core/furnish/52-core-furnish-draw.js'])
FURN_CULTURES = ['eternian', 'generic', 'generic-goods']

# 3. the courts' trees: the Northwestern Lowlands kit's builders, read in place (the Eternal State's own biome, LORE.md 6.19)
for nf in ['50-biome-nwlowlands-species.js', '55-biome-nwlowlands-trees.js', '60-biome-nwlowlands-floor.js',
           '65-biome-nwlowlands-dress.js', '70-biome-nwlowlands.js']:
    PATH['48a-flora-%s' % nf] = os.path.join(ROOT, 'biomes', 'nwlowlands', 'src', nf)

# 4. the host shell (core/host FULL: camera, walk, inspector, marks, minimap) and the polygon tool
sys.path.insert(0, os.path.join(CORE, 'host'))
import host as khost                              # noqa: E402
khost.resolve(PATH, khost.FULL + ['94-host-polytool.js'])

# 5. the packed material sidecar (materials.json -> tex/) and the edits overlay
sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
import matlib_pack as _mp                         # noqa: E402
SIDE = None if '--inline-packs' in sys.argv else {}


def load_mod(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


fb = load_mod('fc_furniture_bundle', os.path.join(ROOT, 'kits', 'catalog', 'furniture_bundle.py'))
ib = load_mod('fc_ix_bundle', os.path.join(ROOT, 'kits', 'interiors', 'kit_bundle.py'))
VIRTUAL = {
    '44z-host-matlib-pack.js': _mp.fragment(HERE, 'forbidden-city', side=SIDE),
    '39-fc-interiors-bundle.js': ('/* GENERATED by kits/forbidden-city/build.py */\n'
                                  + fb.bundle(FURN_CULTURES, harvested=True, tex=True, side=SIDE)
                                  + ib.bundle(['eternian'])),
    khost.EDITS_JS: khost.edits_js(HERE, 'forbidden-city'),
}
for f in VIRTUAL:
    PATH[f] = None

frags = sorted(PATH)
out = []
for f in frags:
    if PATH[f] is None:
        s = VIRTUAL[f]
    else:
        with open(PATH[f], encoding='utf-8') as fh:
            s = fh.read()
    if f.endswith('.js'):
        label = os.path.relpath(PATH[f], ROOT).replace(os.sep, '/') if PATH[f] else f
        out.append('\n// ==================== %s\n' % label)
    out.append(s)

BSRC.report(PATH)                                 # --list-sources stops here, before the first write

html = ''.join(out)
os.makedirs(DIST, exist_ok=True)
if SIDE:
    html = _mp.write_sidecar(SIDE, html, DIST, 'forbidden-city.tex.js')
with open(os.path.join(DIST, OUT), 'w', encoding='utf-8', newline='\n') as fh:
    fh.write(html)

m = re.search(r'<script>\n(?!document)(.*)</script>\s*</body>', html, re.S)
chk = os.path.join(HERE, '.syntax.js')
with open(chk, 'w', encoding='utf-8', newline='\n') as fh:
    fh.write(m.group(1) if m else '')
import shutil                                     # noqa: E402
node = os.environ.get('NODE') or shutil.which('node')
r = subprocess.run([node, '--check', chk], capture_output=True, text=True) if node else None
print('built dist/%s  (%d fragments, %d KB)  %s' % (
    OUT, len(frags), len(html) // 1024,
    'syntax NOT CHECKED (no node)' if r is None else ('syntax OK' if r.returncode == 0 else 'SYNTAX ERROR\n' + r.stderr[:1500])))
sys.exit(r.returncode if r else 0)
