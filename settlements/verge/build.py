#!/usr/bin/env python3
"""Build Verge: concatenate the fragments into dist/verge.html.

Verge owns only its host (settlements/verge/src): the layout, the stage, the placement, the life layer, the camera,
the probe and the export. Everything else is READ FROM ITS HOME, never copied, so an addition to a kit lands in
the kit and every build that reads it:

  core/rand, core/walk, core/sched, core/clock, core/mask, core/tags, core/furnish, core/biome   the shared modules
  core/host (CORE_HOST: the camera, loop, panel, inspector, marks, minimap, probe; src/99-start.js is the take)
  biomes/sedesert/src (50..75), biomes/eastabyss/src (50..75)    the two biome kits, each kept contiguous and in its
                                                                 own order (a kit's BIO.kit ... BIO.kitEnd must not
                                                                 interleave with the other's)
  biomes/sedesert/src/35-core-strata.js                          the bedded-rock shader the ground uses
  GENERATED BUNDLES (never written to src/; each is ONE closure exposing one global):
    KratorFurniture + KratorInteriors   kits/catalog/furniture_bundle.py + kits/interiors/kit_bundle.py
    IZV     the Iziz Vernacular kit with the Ancients core it draws through (settlements/iziz/src, core/materials),
            plus the Ancients funicular (kits/ancients/src, when present)
    YKIT    the Yuni base assets, the Locus kit and the Eastern Abyssal kit (settlements/locus/src) with the Yuni
            engine's kit, textures, palette and night-light volume; Locus's TARGET is forced to 'verge' (a sheet-
            like target: no Locus world is laid out), and its night glow (81-glow.js) is wrapped as YKIT.glow()
            so it bakes after Verge has placed every building

  python3 build.py                 build, port lint, syntax check
  python3 build.py --no-checks     skip the port lint and the biome-dependency check
  python3 build.py --chapter       build dist/verge-chapter.html: the Order's chapterhouse (core/hall, HM-09) on the
                                   Vernacular's kit sheet (build_chapter below)
"""
import glob, hashlib, json, os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(HERE)), 'tools')); import build_sources as BSRC   # --list-sources (tools/dep_graph.py)
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
SRC = os.path.join(HERE, 'src')
DIST = os.path.join(HERE, 'dist')
OUT = 'verge.html'
CHECKS = '--no-checks' not in sys.argv

# Port lint (GODOT-PLAN.md, Phase 0): a fragment PORT.md tags [G data] must not touch the browser.
_cp = os.path.join(ROOT, 'tools', 'check_port.py')
if CHECKS and os.path.isfile(_cp) and subprocess.call([sys.executable, _cp, '--quiet', HERE]) != 0:
    sys.exit('build.py: the port lint failed (tools/check_port.py); fix the fragment or retag it in PORT.md')


def find_node():
    """node for the syntax check: $NODE, then PATH, then the usual install places. None when there is none."""
    import shutil
    env = os.environ.get('NODE')
    if env and (shutil.which(env) or os.path.isfile(env)):
        return shutil.which(env) or env
    hit = shutil.which('node')
    if hit:
        return hit
    for pat in ('/opt/node*/bin/node', '/usr/local/bin/node', os.path.expanduser('~/.nvm/versions/node/*/bin/node')):
        hits = sorted(glob.glob(pat), reverse=True)
        if hits:
            return hits[0]
    return None


def rd(p):
    with open(p, encoding='utf-8') as fh:
        return fh.read()


def safe(js):
    """Inline text may hold no script tag, not even in a comment (kits/catalog/furniture_bundle.py)."""
    return js.replace('</script', '<\\/script').replace('<script', '<\\x73cript')


# ---------------------------------------------------------------- the shared modules, by slot name
CORE = {
    '06-core-khook.js': 'core/shader/06-core-khook.js', '06b-core-kcolor.js': 'core/shader/06b-core-kcolor.js',
    '08-core-rand.js': 'core/rand/08-core-rand.js',
    '10-core-head.js': 'core/biome/10-core-head.js', '20-core-kit.js': 'core/biome/20-core-kit.js',
    '30-core-foliage.js': 'core/biome/30-core-foliage.js', '40-core-place.js': 'core/biome/40-core-place.js',
    '35-core-anim.js': 'core/biome/35-core-anim.js',   # BIO.animMat (sedesert's fauna calls it unguarded since the anim move)
    '42-core-export.js': 'core/biome/42-core-export.js', '43-core-export-host.js': 'core/biome/43-core-export-host.js',
    '44-core-stage.js': 'core/biome/44-core-stage.js',
    '35-core-anim.js': 'core/biome/35-core-anim.js',   # BIO.animMat: sedesert's fauna is drawn on it (since the biome rebuild)
    '20-core-clock.js': 'core/clock/20-core-clock.js', '20-core-sched.js': 'core/sched/20-core-sched.js',
    '20-core-walk.js': 'core/walk/20-core-walk.js', '25-core-mask.js': 'core/mask/25-core-mask.js',
    '20-core-space.js': 'core/space/20-core-space.js',
    '35-core-anim.js': 'core/biome/35-core-anim.js',   # BIO.animMat: the sedesert fauna's birds (2026-11-10: the page threw without it)
    '35-core-strata.js': 'biomes/sedesert/src/35-core-strata.js',
    '50-core-tags.js': 'core/tags/50-core-tags.js', '52-core-tags-vocab.js': 'core/tags/52-core-tags-vocab.js',
    '53-core-tags-host.js': 'core/tags/53-core-tags-host.js',
    '90-core-door-host.js': 'core/door/90-core-door-host.js',   # KDOORHOST: the Vernacular's leaves posed, the tick, E (src/95-verge-doors.js)
    '50-core-furnish.js': 'core/furnish/50-core-furnish.js', '52-core-furnish-draw.js': 'core/furnish/52-core-furnish-draw.js',
    '53-core-furnish-host.js': 'core/furnish/53-core-furnish-host.js',
}
# core/host (core/host/README.md; ROADMAP.md section 10, stage 3 step 5): the whole interface less core/space (core/biome's
# 40-core-place.js takes its grid when it is on the page, which would move the scatter) and core/edits (no editor world yet).
# src/99-start.js is the take; a src/ file with a host file's name would win (none)
sys.path.insert(0, os.path.join(ROOT, 'core', 'host'))
import host as khost
CORE_HOST = [f for f in khost.FULL if f not in ('20-core-space.js', '40-core-edits.js')] + khost.KEYS   # KEYS: the one key map and the one walk mode (core/host/92k-host-keys.js)
for _f in CORE_HOST:
    CORE.setdefault(_f, os.path.relpath(khost.path(_f), ROOT).replace(os.sep, '/'))
# the two biome kits: slot prefix, kit folder, the kit's fragments in its own order (a missing one is skipped)
KITS = [('54', 'sedesert', ['50-biome-sedesert-species.js', '55-biome-sedesert-trees.js', '60-biome-sedesert-floor.js',
                            '65-biome-sedesert-dress.js', '70-biome-sedesert.js', '75-biome-sedesert-fauna.js']),
        ('56', 'eastabyss', ['50-biome-eastabyss-species.js', '55-biome-eastabyss-trees.js', '60-biome-eastabyss-floor.js',
                             '65-biome-eastabyss-dress.js', '70-biome-eastabyss.js', '75-biome-eastabyss-fauna.js'])]
# a biome fragment must not reach into a host or a building engine
FORBID = ['kdef(', 'kput(', 'kbake(', 'BUCKET[', 'MBK[', 'FAMMAT[', 'VG.', 'TRAIL', 'IZV', 'YKIT', 'VERGE']

MATLIB_RECORD = ['23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js']   # core/materials/record
SIDE = {}   # the library packs' maps, written to dist/verge.tex.js (tools/textures/matlib_pack.py write_sidecar)

# the catalog's cultures Verge furnishes from (kits/catalog/furniture_bundle.py; names are file suffixes)
FURN_CULTURES = ['iziz', 'eastabyss', 'nomad', 'generic', 'generic-goods', 'scrap', 'jobs', 'arms']   # arms: the garrison's racks and stands (Stage 8 D27, O5)
INTERIOR_SETS = ['iziz', 'locus', 'abyss', 'yuni', 'yuni-town']   # yuni: the middle-class houses; yuni-town: civic, trade, poor, rich

# ---------------------------------------------------------------- the Iziz Vernacular bundle (IZV)
IZIZ = os.path.join(ROOT, 'settlements', 'iziz', 'src')
sys.path.insert(0, os.path.join(ROOT, 'kits', 'iziz-vernacular'))
import vernacular as kvern   # the Iziz Vernacular kit, read in place (MODULARITY-PLAN.md step 4)
MATS = os.path.join(ROOT, 'core', 'materials')


def izv_files():
    """The Vernacular kit's one bundle list (kits/iziz-vernacular/vernacular.py bundle_files(): the Ancients core, the kit's
    foundation, every building fragment), and the Ancients funicular Verge's trail takes."""
    return kvern.bundle_files() + sorted(glob.glob(os.path.join(ROOT, 'kits', 'ancients', 'src', '*funicular*.js')))


def izv_bundle():
    fs = izv_files()
    body = ''.join('/* ---- %s ---- */\n%s\n;\n' % (os.path.relpath(f, ROOT).replace(os.sep, "/"), rd(f)) for f in fs)
    return safe('/* IZV: the Iziz Vernacular kit and its Ancients core, one closure (settlements/verge/build.py). GENERATED: '
                'edit settlements/iziz/src, core/materials or kits/ancients/src. */\n'
                'var IZV = (function(){\n' + body +
                '\n/* the material library: the vernacular\'s own families from Iziz\'s pack (46-matlib-pack-iziz.js) */\n'
                'if(typeof KMAT !== "undefined" && KMAT.bindMat) KMAT.bindMat("iziz", MAT, {tile: KMAT.ANCIENT_TILES});\n'
                'return { VERN: VERN, kbake: kbake, KIT: KIT, REG: REG, MAT: MAT, TEX: TEX, reseed: reseed, rng: rng,\n'
                '  TSTAT: (typeof TSTAT !== "undefined" ? TSTAT : null),\n'
                '  FUNICULAR: (typeof FUNICULAR !== "undefined" ? FUNICULAR : null),\n'
                '  IZDOOR: (typeof IZDOOR !== "undefined" ? IZDOOR : null),\n'
                '  setTerrain: function(f){ terrainH = f; } };\n})();\n'), [os.path.relpath(f, ROOT).replace(os.sep, "/") for f in fs]


# ---------------------------------------------------------------- the Yuni / Locus / Abyss bundle (YKIT)
LOCUS = os.path.join(ROOT, 'settlements', 'locus', 'src')
sys.path[:0] = [os.path.join(ROOT, 'kits', 'locus'), os.path.join(ROOT, 'kits', 'eastern-abyssal')]
import locuskit, abysskit   # the Locus kit and the Eastern Abyssal kit, read in place (MODULARITY-PLAN.md step 4)
sys.path.insert(0, os.path.join(ROOT, 'kits', 'yuni'))
import yunikit              # the Yuni kit's buildings (56-59c), which Locus draws on its frame (step 4b)
# Locus fragments cut into parts so they can be read (settlements/locus/build.py CONTINUES): YKIT takes the fragment
# whole, its parts joined back on under the fragment's own name, so the bundle is the same text as before the cut.
LOCUS_PARTS = {'59-civic.js': ['59a-civic-park.js', '59b-civic-library.js', '59c-civic-furniture.js']}


def ykit_files():
    names = ['05-palette.js', '10-core.js', '45-kit.js', '47-texture.js', '50-structure.js', '53-assets.js']
    out = [os.path.join(LOCUS, f) for f in names]
    # Locus's 45-kit.js builds its night light volume on core/interiors KNLV (bad878656, 4acd6e783): the room light host
    # goes in before it, inside the closure, as Locus's page sorts 20-core-roomlight-host.js before 45-kit.js
    out.insert(names.index('45-kit.js'), os.path.join(ROOT, 'core', 'interiors', '20-core-roomlight-host.js'))
    out += [yunikit.path(f) for f in ('56-mid.js', '57-poor.js', '58-rich.js', '59-civic.js')]   # their parts: LOCUS_PARTS
    out += [locuskit.path(f) for f in locuskit.FILES]
    out += [abysskit.path(f) for f in abysskit.FILES]
    out.append(os.path.join(LOCUS, '72-lights.js'))
    return out


def ykit_bundle():
    fs = ykit_files()
    parts = []
    for f in fs:
        s = rd(f) + ''.join(rd(os.path.join(os.path.dirname(f), p)) for p in LOCUS_PARTS.get(os.path.basename(f), []))
        if f.endswith('10-core.js'):
            n = s.count('window.YUNI_TARGET')
            if n != 1:
                sys.exit('build.py: locus 10-core.js no longer reads window.YUNI_TARGET exactly once (%d): fix the YKIT bundle' % n)
            s = s.replace('window.YUNI_TARGET', "'verge'")
        parts.append('/* ---- %s ---- */\n%s\n;\n' % (os.path.relpath(f, ROOT).replace(os.sep, "/"), s))
    glow = rd(os.path.join(LOCUS, '81-glow.js'))
    body = ''.join(parts)
    return safe('/* YKIT: the Yuni base assets, the Locus kit and the Eastern Abyssal kit with the Yuni engine they draw through, '
                'one closure (settlements/verge/build.py). GENERATED: edit settlements/locus/src. */\n'
                'var YKIT = (function(){\n' + body +
                '\n/* ---- settlements/locus/src/81-glow.js, run on demand (after every building is placed) ---- */\n'
                'function YK_GLOW(){\n' + glow +
                '\nreturn { updateGlow: updateGlow, stats: glowStats, halos: (typeof haloPts !== "undefined" ? haloPts : null) };\n}\n'
                'return { PAL: PAL, ASSETS: ASSETS, ASSET_BY_KEY: ASSET_BY_KEY, buildAsset: function(){ return buildAsset.apply(null, arguments); },\n'
                '  emitBuckets: emitBuckets, emitMerged: emitMerged, nlLampAdd: nlLampAdd, nlMaterial: nlMaterial, NLV_U: NLV_U,\n'
                '  NL_LAMPS: NL_LAMPS, NL_WINDOWS: NL_WINDOWS, SITES: SITES, shade: shade, BUCKET: BUCKET, MBK: MBK, glow: YK_GLOW,\n'
                '  CLOTH_TIME: CLOTH_TIME, kitDone: function(){ KIT_EMITTED = true; }, LANTERN: LANTERN, LAMPPOST: LAMPPOST };\n})();\n'), \
        [os.path.relpath(f, ROOT).replace(os.sep, "/") for f in fs] + ['settlements/locus/src/81-glow.js']


# core/city (the city-layout module), its data fragments in one closure: its globals (SL, PLAN, TUNE, V, obb, clamp...)
# stay inside it, and Verge reads KCITY and KCITY.lib (70-verge-place.js runs one instance per level)
CITY_JS = ['10-city-core.js', '12-city-index.js', '15-city-ground.js', '20-city-plan.js', '25-city-site.js', '31-city-steps-b.js',
           '32-city-steps-c.js', '33-city-strategies.js', '40-city-kcity.js',
           '../kits/10-core-kits.js', '42-city-multikit.js', '53-city-host-multikit.js']   # the multi-kit host (Stage 8 D8): inert until called


def kcity_bundle():
    d = os.path.join(ROOT, 'core', 'city')
    body = ''.join('\n/* ---- core/city/%s ---- */\n' % f + rd(os.path.join(d, f)) for f in CITY_JS)
    return ('/* KCITY: core/city in one closure (settlements/verge/build.py). GENERATED: edit core/city. */\n'
            'var KCITY = (function(){\n' + body +
            '\nKCITY.lib = { SL: SL, OCC: OCC, Raster: Raster, V: V, obb: obb, obbCorners: obbCorners, inPoly: inPoly, offsetConvex: offsetConvex,\n'
            '  resample: resample, plLen: plLen, segDist: segDist, ryFacing: ryFacing, plan: function () { return PLAN; } };\n'
            'return KCITY;\n})();\n'), ['core/city/' + f for f in CITY_JS]


def catalog_bundle():
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'interiors'))
    import furniture_bundle, kit_bundle
    have = [s for s in INTERIOR_SETS if os.path.exists(os.path.join(ROOT, 'kits', 'interiors', 'sets', s + '.js'))]
    return furniture_bundle.bundle(FURN_CULTURES, harvested=True) + kit_bundle.bundle(have), have


def build_chapter():
    """--chapter: dist/verge-chapter.html, the Order's chapterhouse at Verge (core/hall PLAN-CHAPTERHOUSES.md, HM-09; 2026-12-07)
    on the Vernacular's kit sheet (kits/iziz-vernacular/sheet.py), as Dilihan's halls page is: the Vernacular's foundation
    read in place, core/hall (10..40, 60, 70) and core/modhouse under it, the helper layer's hall and chapter drawers, views and
    furnishing pass (kits/iziz-vernacular/extra 87ha, 87hc, 91v, 94h) read in place, Verge's record and dress (extra/87hr,
    87hs) and targets/chapter/ (the rows, the banco's bind, the scarp's views). The Vernacular's pack and its bind
    (targets/sheet/88y-vsheet-matlib.js, 91t-vsheet-tags.js) read in place; the Locus pack's banco alone beside it. The page
    keeps its own manifest (build-manifest-chapter.json): verge.html's build-manifest.json is left as it was."""
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'iziz-vernacular'))
    import sheet as ksheet
    ksheet.port_lint(HERE)
    vex = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'extra')
    hall = os.path.join(ROOT, 'core', 'hall')
    paths = kvern.paths(kvern.BASE)
    paths['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')
    paths.update({'11-core-hall.js': os.path.join(hall, '10-core-hall.js'), '12-core-hall-plan.js': os.path.join(hall, '20-core-hall-plan.js'),
                  '13-core-hall-layout.js': os.path.join(hall, '30-core-hall-layout.js'), '14-core-hall-spec.js': os.path.join(hall, '40-core-hall-spec.js'),
                  '15-core-hall-chapter.js': os.path.join(hall, '60-core-hall-chapter.js'), '16-core-hall-chapter-plan.js': os.path.join(hall, '70-core-hall-chapter-plan.js')})
    paths.update({f: os.path.join(vex, f) for f in ('87ha-vnh-hall-draw.js', '87hc-vnc-chapter-draw.js', '91v-vnh-hall-views.js', '94h-vnh-hall-furnish.js')})
    paths.update({f: os.path.join(HERE, 'extra', f) for f in ('87hr-vg-hall-record.js', '87hs-vg-halls.js')})
    paths.update({f: os.path.join(ROOT, 'kits', 'iziz-vernacular', 'targets', 'sheet', f) for f in ('88y-vsheet-matlib.js', '91t-vsheet-tags.js')})
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import furniture_bundle, matlib_pack
    side = {}
    locus = os.path.join(ROOT, 'settlements', 'locus')
    with open(os.path.join(locus, 'tex', 'pack.json'), encoding='utf-8') as fh:
        lfams = json.load(fh).get('families', {})
    virtual = {
        ksheet.MATLIB_PACK: matlib_pack.fragment(os.path.join(ROOT, 'kits', 'iziz-vernacular'), 'iziz-vernacular', side=side),
        '88x-matlib-pack-locus.js': matlib_pack.fragment(locus, 'locus', exclude=[k for k in lfams if k != 'adobe'], side=side),
        # the strongroom's chest is the Yuni kit's (yuni); the Order's furniture in the chapter (oidong: KHALL.ORDER_PIECES)
        '69d-furniture-bundle.js': furniture_bundle.bundle(['yuni', 'generic', 'oidong']),
    }
    S = ksheet.compose(HERE, paths, generative=['87hs-vg-halls.js'], pack=None, virtual=virtual, target='chapter')
    S['side'] = side
    BSRC.report()   # --list-sources: every file read above, then exit
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    ksheet.write(S, 'verge-chapter.html', do_checks=CHECKS)
    if os.path.isfile(mf):   # sheet.py writes build-manifest.json; this page's is build-manifest-chapter.json
        with open(os.path.join(HERE, 'build-manifest-chapter.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
    return 0


def main():
    if '--chapter' in sys.argv:
        return build_chapter()
    frags = {}            # slot name -> (text, where it came from)
    for f in os.listdir(SRC):
        if f[0].isdigit():
            frags[f] = (rd(os.path.join(SRC, f)), 'settlements/verge/src/' + f)
    for slot, rel in CORE.items():
        if slot not in frags:
            frags[slot] = (rd(os.path.join(ROOT, rel)), rel)
    bad = []
    for pre, kit, names in KITS:
        k = 0
        for n in names:
            p = os.path.join(ROOT, 'biomes', kit, 'src', n)
            if not os.path.exists(p) or n in os.environ.get('VERGE_SKIP', '').split(','):
                continue
            slot = '%s%s-bio-%s' % (pre, 'abcdefgh'[k], n.split('-', 1)[1]); k += 1
            s = rd(p)
            for w in FORBID:
                if w in s:
                    bad.append('%s: uses %s' % (os.path.relpath(p, ROOT), w))
            frags[slot] = (s, os.path.relpath(p, ROOT).replace(os.sep, "/"))   # "/" on every OS: the page must not depend on the machine
    if bad and CHECKS:
        print('BIOME FRAGMENT DEPENDS ON A HOST:\n  ' + '\n  '.join(bad)); return 1
    cat, sets = catalog_bundle()
    frags['62-catalog-bundle.js'] = (cat, 'GENERATED: kits/catalog (%s) + kits/interiors (sets %s)' % (', '.join(FURN_CULTURES), ', '.join(sets)))
    # the material library (core/materials/PLAN.md): the record code (KMAT), then the packs of the builds Verge assembles:
    # Iziz's (IZV binds them; not its fauna sheets), Locus's (its 47-texture.js binds them inside YKIT) and the two biomes'
    # (BIO.libSwap). The maps go in dist/verge.tex.js beside the page (SIDE), not in it: the gallery takes 16 MB a file.
    for f in MATLIB_RECORD:
        frags[f] = (rd(os.path.join(ROOT, 'core', 'materials', 'record', f)), 'core/materials/record/' + f)
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack
    izp = os.path.join(ROOT, 'settlements', 'iziz')
    izfams = json.load(open(os.path.join(izp, 'tex', 'pack.json'), encoding='utf-8')).get('families', {})
    # not the fauna sheets, and not the families of Iziz's city (names starting 'city': its walls, rock, escarpments and rust,
    # which Verge does not draw; settlements/iziz/src/88y-iziz-matlib.js binds them through an alias)
    frags['46-matlib-pack-iziz.js'] = (matlib_pack.fragment(izp, 'iziz', exclude=[k for k in izfams if k.startswith(('fauna', 'city'))], side=SIDE),
                                       'GENERATED: settlements/iziz/tex (maps in verge.tex.js)')
    frags['46-matlib-pack-locus.js'] = (matlib_pack.fragment(os.path.join(ROOT, 'settlements', 'locus'), 'locus', side=SIDE),
                                        'GENERATED: settlements/locus/tex (maps in verge.tex.js)')
    frags['53z-bio-matlib-pack.js'] = (matlib_pack.fragment(os.path.join(ROOT, 'biomes', 'sedesert'), 'sedesert', side=SIDE),
                                       'GENERATED: biomes/sedesert/tex (maps in verge.tex.js)')
    frags['55z-bio-matlib-pack.js'] = (matlib_pack.fragment(os.path.join(ROOT, 'biomes', 'eastabyss'), 'eastabyss', side=SIDE),
                                       'GENERATED: biomes/eastabyss/tex (maps in verge.tex.js)')
    kc, kcf = kcity_bundle()
    frags['69-kcity-bundle.js'] = (kc, 'GENERATED: ' + ', '.join(kcf))
    izv, izf = izv_bundle()
    frags['64-izv-bundle.js'] = (izv, 'GENERATED: ' + ', '.join(izf))
    yk, ykf = ykit_bundle()
    frags['65-ykit-bundle.js'] = (yk, 'GENERATED: ' + ', '.join(ykf))
    order = sorted(frags)
    out = []
    for f in order:
        if f.endswith('.js'):
            out.append('\n// ==================== %s   (%s)\n' % (f, frags[f][1]))
        out.append(frags[f][0])
    html = ''.join(out)
    BSRC.report()   # --list-sources: every file read so far is what the page is made of; then exit
    os.makedirs(DIST, exist_ok=True)
    html = matlib_pack.write_sidecar(SIDE, html, DIST, 'verge.tex.js')
    with open(os.path.join(DIST, OUT), 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(html)
    m = re.search(r'<script>\n(?!document)(.*)</script>\s*</body>', html, re.S)
    chk = os.path.join(HERE, '.syntax.js')
    with open(chk, 'w', encoding='utf-8') as fh:
        fh.write(m.group(1) if m else '')
    node = find_node()
    r = subprocess.run([node, '--check', chk], capture_output=True, text=True) if node else None
    print('built dist/%s  (%d fragments, %d KB, sha %s)  %s' % (OUT, len(order), len(html) // 1024,
          hashlib.sha1(html.encode('utf-8')).hexdigest()[:12],
          'syntax NOT CHECKED (no node)' if r is None else 'syntax OK' if r.returncode == 0 else 'SYNTAX ERROR\n' + r.stderr[:1200]))
    with open(os.path.join(HERE, 'build-manifest.json'), 'w', encoding='utf-8', newline='\n') as fh:
        json.dump({f: [frags[f][1], hashlib.sha1(frags[f][0].encode('utf-8')).hexdigest()[:12]] for f in order}, fh, indent=1)
    ki = os.path.join(HERE, 'KNOWN_ISSUES.md')
    if os.path.exists(ki):
        op = [l for l in open(ki, encoding='utf-8') if l.startswith('- [ ]')]
        if op:
            print('KNOWN_ISSUES.md: %d open item(s)' % len(op))
    return 0 if r is None or r.returncode == 0 else 1


if __name__ == '__main__':
    sys.exit(main())
