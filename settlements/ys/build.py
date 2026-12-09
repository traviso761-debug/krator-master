#!/usr/bin/env python3
"""Concatenate src/* + targets/<t>/* into dist/<t>.html (Ys, the half-drowned capital).

Adapted from settlements/iziz/build.py and kits/port/build.py. The rules
that make parallel agent work safe on the Ancients-lineage contract:

  1. SEED DISCIPLINE. The PRNG is one global stream. Every builder opens with
     reseed(N) so an edit inside one builder cannot move the rubble of every
     structure built after it. Checked: each top-level `function build*()`
     opens with a reseed, and no two fragments claim overlapping seeds. A
     builder may run once per decay state (`reseed(N+d)` claims N..N+4) or
     once per variant (`reseed(N+(o.v|0))` claims N..N+7).

  2. SHARED SCOPE. Every fragment is concatenated into one <script>, so a
     column-0 `function x` / `const x` declared in two fragments silently
     clobbers. Collisions and over-generic names are errors.

  3. TOP-LEVEL ORDER IS LOAD-BEARING. kdef() calls fix the order in which
     kbake() creates InstancedMeshes, and TEX/MAT literals must exist before
     the kdef()s naming them. Fragments are concatenated in filename order.

  4. VENDORING. Fragments taken from other builds are listed in VENDORED with
     their upstream. Since 2026-11-09 every one but ADAPTED is READ IN PLACE
     (INPLACE: no src/ copy); ADAPTED names the copies src/ keeps, edited on
     purpose (recorded in KNOWN_ISSUES.md). VENDOR.json records the adapted
     copies' sha1; `--vendor-check` says what is read in place and reports
     the adapted copies' drift.

TARGETS ARE DISCOVERED: every directory under targets/ that holds an
`89z-rows.js` is a target and builds to dist/<name>.html (`city` builds to
dist/ys.html). node IS installed here (v22), so the syntax check is real;
`python3 jscheck.py .syntax-<target>.js` is the fallback on a machine without it.

Usage:  python3 build.py [--target X] [--no-checks] [--vendor-check]
"""
import os, sys                                   # item 25 (the survey): a plain run goes through tools/build.py
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools')); import buildlib; sys.path.pop(0)
buildlib.through_tools_build(__file__)           # build-inputs.json is always written (KRATOR_ALLOW_PLAIN_BUILD=1 skips it)
import hashlib, json, os, re, subprocess, sys

# Port lint (GODOT-PLAN.md, Phase 0): a fragment PORT.md tags [G data] must not touch the browser.
# tools/check_port.py checks this build before anything else; --no-checks skips it like the other checks.
import os as _os, subprocess as _sp, sys as _sys
_cp = _os.path.join(_os.path.dirname(_os.path.dirname(_os.path.dirname(_os.path.abspath(__file__)))), 'tools', 'check_port.py')
if _os.path.isfile(_cp) and '--no-checks' not in _sys.argv and \
        _sp.call([_sys.executable, _cp, '--quiet', _os.path.dirname(_os.path.abspath(__file__))]) != 0:
    _sys.exit('build.py: the port lint failed (tools/check_port.py); fix the fragment or retag it in PORT.md')

try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'tools')); import build_sources as BSRC   # --list-sources (tools/dep_graph.py)
SRC = os.path.join(HERE, 'src')
TARGETS = os.path.join(HERE, 'targets')
DIST = os.path.join(HERE, 'dist')
CORE = os.path.join(ROOT, 'core', 'materials')
CORE_FILES = sorted(f for f in os.listdir(CORE) if f[0].isdigit())
CORE_OPT = os.path.join(CORE, 'opt')   # opt-in shared fragments: a build takes only the ones it names
CORE_OPT_FILES = ['69a-world-uv.js']   # vWorldUV, the world-unit UV hook the vendored Iziz vernacular uses (core/README.md)
# the material records (core/materials/record: KMAT and the browser loader; GODOT-PLAN.md Phase 3). Not 24-tex-def.js:
# its TEX would clash with the lineage's TEX texture table (core/materials/20-textures.js)
RECORD_DIR = os.path.join(ROOT, 'core', 'materials', 'record')
RECORD_FILES = ['23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js']
# the shared atmosphere (core/atmos/README.md: its core, presets, the open-water wave field and the sky's light) and core/water
# (core/water/README.md: the open surface, its CPU twins, the CDLOD water mesh): the sea is a WATER.open surface (the port
# kit's 71w-port-sea.js, vendored). Every target takes them; a src/ copy with the same name wins.
ATMOS_DIR = os.path.join(ROOT, 'core', 'atmos')
CORE_ATMOS = ['89-atmos-0-core.js', '89-atmos-0p-presets.js', '89-atmos-a-waves.js', '89-atmos-b-skylight.js']
WATER_DIR = os.path.join(ROOT, 'core', 'water')
CORE_WATER = ['20-core-water.js', '21-core-water-shore.js', '22-core-water-flow.js', '50-core-water-draw.js', '51-core-water-kinds.js']
CORE_WATER_EXT = ['56-core-water-breakup.js']   # the breakup (core/water ext/56), on by default since 2026-11-09
# core/rand and core/tags (every target): the registry core/host's inspector and minimap read (src/91t-ys-tags.js fills
# KTAGS.page from REG). The city took core/rand already (TARGET_CORE below); the same files, so no clash.
TAGS_FILES = {f: os.path.join(ROOT, 'core', d, f) for d in ('rand', 'tags') for f in os.listdir(os.path.join(ROOT, 'core', d))
              if f[0].isdigit() and f.endswith('.js')}
# core/host (core/host/README.md; ROADMAP.md section 10, step 5): the camera, loop, panel, probe, inspector, marks, pictures,
# minimap and cutaway, with core/clock and core/minimap. Not core/space: the vendored biome core's scatter takes its grid
# when the module is on the page (Iziz's KNOWN_ISSUES.md, 2026-10-13). Not core/edits: the city's editor is its own.
sys.path.insert(0, os.path.join(ROOT, 'core', 'host'))
import host as khost
CORE_HOST = [f for f in khost.FULL if f not in ('20-core-space.js', '40-core-edits.js')] + khost.KEYS   # KEYS: the one key map and the one walk mode (core/host/92k-host-keys.js)
TEX_DIR = os.path.join(HERE, 'tex')        # the library pack: tools/textures/pack.py writes it from materials.json
PACK_FRAGMENT = '26-matlib-pack.js'        # GENERATED at build time from tex/, never written to src/


sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
import matlib_pack as _mp
SIDE = {}   # the library packs' maps, written to dist/ys.tex.<key>.js and shared by every target's page


def matlib_pack():
    """The library textures materials.json names, as data URLs (KMAT.pack). It reads the committed tex/ files only,
    never the library or an image encoder, so the build stays deterministic."""
    import base64
    pj = os.path.join(TEX_DIR, 'pack.json')
    if not os.path.isfile(pj):
        return '/* no tex/pack.json: Ys runs on its procedural textures */\nKMAT.pack(\'ys\', {});\n'
    pack = json.load(open(pj, encoding='utf-8'))
    out = []
    drop = set(_mp.page_exclude(os.path.dirname(TEX_DIR), 'ys'))   # page-packs.json (page_pack.py record-drawn): what this page draws
    for fam in sorted(f for f in pack['families'] if f not in drop):
        e = pack['families'][fam]
        f = {'lib': e['lib'], 'scale': e['scale'], 'metal': e['metal'], 'normalScale': e['normalScale'],
             'specular': e.get('specular', 0.5), 'breakup': e.get('breakup'), 'card': e.get('card', False), 'tint': e['tint']['keep']}
        for k, name in sorted(e['files'].items()):
            f[k] = 'data:image/webp;base64,' + base64.b64encode(open(os.path.join(TEX_DIR, name), 'rb').read()).decode()
        out.append(' %s: %s' % (json.dumps(fam), json.dumps(f, sort_keys=True)))
    # the maps go in dist/ys.tex.ys.js beside the pages (SIDE; tools/textures/matlib_pack.py): ys.html would pass the
    # gallery's 16 MB a file with them inlined
    SIDE['ys'] = '{\n' + ',\n'.join(out) + '\n}'
    return _mp.loader('ys')


TARGET_OUT = {'city': 'ys.html'}          # every other target builds to dist/<name>.html

# shared modules a target opts into (core/<module>/, digit-prefixed fragments). The city takes core/rand: its
# placement pass (PLAN.md P3) draws from KRAND streams and cell seeds, never from the lineage's rng() or the
# sin-based h3/fbm, so the city's layout reproduces in Godot (GODOT.md item 4; GODOT-PLAN.md Phase 2).
TARGET_CORE = {'city': ['rand']}
# single core fragments a target takes (not a whole module): the city's placement pass walks its frontages, ranks its
# candidates and lays its lattice infill with core/city's shared primitives (33-city-strategies.js: KCITY.prim
# frontageRun, gridCands, packPolygon, faceNearestStreet), the same functions core/city's strategies run on
TARGET_CORE_FILES = {'city': ['city/33-city-strategies.js']}
# The Order's chapterhouse on the kit sheet (core/hall PLAN-CHAPTERHOUSES.md, HM-17b, the reef-scriptorium; 2026-12-07; targets/kit
# 87hr-ys-hall-record.js, 87hs-ys-halls.js, 89zh-ys-chapter.js): core/modhouse and core/hall, the Iziz Vernacular's hall and chapter
# drawers and its halls' furnishing pass, read in place under the names the other chapter pages give them; the Vernacular's helpers are
# on every target already. The catalog's Hykkousoi and Oidong pieces bundled (KHALL.ORDER_PIECES: the Order's furniture in its rooms).
_HALL = os.path.join(ROOT, 'core', 'hall')
_VEX = os.path.join(ROOT, 'kits', 'iziz-vernacular', 'extra')
TARGET_EXTRA = {'kit': {
    '10-core-modhouse.js': os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'),
    '11-core-hall.js': os.path.join(_HALL, '10-core-hall.js'), '12-core-hall-plan.js': os.path.join(_HALL, '20-core-hall-plan.js'),
    '13-core-hall-layout.js': os.path.join(_HALL, '30-core-hall-layout.js'), '14-core-hall-spec.js': os.path.join(_HALL, '40-core-hall-spec.js'),
    '15-core-hall-chapter.js': os.path.join(_HALL, '60-core-hall-chapter.js'), '16-core-hall-chapter-plan.js': os.path.join(_HALL, '70-core-hall-chapter-plan.js'),
    '87ha-vnh-hall-draw.js': os.path.join(_VEX, '87ha-vnh-hall-draw.js'), '87hc-vnc-chapter-draw.js': os.path.join(_VEX, '87hc-vnc-chapter-draw.js'),
    '94h-vnh-hall-furnish.js': os.path.join(_VEX, '94h-vnh-hall-furnish.js'),
}}
FURN_BUNDLE = '69f-furniture-bundle.js'
TARGET_FURN = {'kit': ['hykkousoi', 'oidong']}


def furn_bundle(cultures):
    if BSRC.LISTING:
        return ''
    for d in (('kits', 'catalog'), ('kits', 'interiors')):
        sys.path.insert(0, os.path.join(ROOT, *d))
    import furniture_bundle  # noqa: E402
    return furniture_bundle.bundle(cultures)


def srcpath(f, base=None):
    """Path of fragment f in base (default src/), falling back to core/materials/."""
    p = os.path.join(base or SRC, f)
    if os.path.exists(p) or f not in CORE_FILES + CORE_OPT_FILES:
        return p
    return os.path.join(CORE if f in CORE_FILES else CORE_OPT, f)


# fragment -> upstream directory (relative to the repo root)
VENDORED = {}
# the smaller civic ruins for the drowned grid between the stumps (Travis, Oct 5 2026; targets/city/88-city-sunk.js): the
# kit's alternates (the Bastion Drum, the Watch Cup, the Linked Blocks), the city target alone
VENDORED_DROWNED = ['8al-alt-05-bunker.js', '8al-alt-10-police.js', '8al-alt-11-hospital.js']
for _f in ['10-core.js', '12-stats.js', '30-kit.js', '42-offices.js', '56-sky-d.js', '71-sky-h.js', '32-surfaces.js', '34-kitdefs.js', '36-decor.js',
           '38-helpers2.js', '50-registry.js', '52-sky-abc.js', '54-mat-concrete.js', '69-mat-salvage.js', '99-tail.html',
           # the podded Ancient stumps (Oct 5 2026): Sky E and K, the alternates (the Pierced Stack, the Attraction, the
           # Undulant house, the office terrace, the library) with the helpers they share, and the worn pass (the Library)
           '57-sky-e.js', '58-sky-f.js', '89m-sky-k.js', '8aj-alt-a-bole.js', '8aj-alt-b-stack.js', '8aj-alt-c-hotel.js', '8ak-alt-a-houses.js',
           '8al-alt-00-lib.js', '8al-alt-01-office-terrace.js', '8al-alt-06-library.js', '69w-worn.js',
           # the original offices and apartments as land hosts (69j-host-offices.js) and the civic and industrial ruins
           # in the shallows (64b-ys-ruins.js), with the helpers they need (64-houses-def: domRoom; 80-aa-battery)
           '82-apartments.js', '66-office-c.js', '64-houses-def.js', '80-aa-battery.js', '62-robotics.js',   # 62: civMergeGeo for the Assembly's hoods
           '46-bunker.js', '48-library.js', '73-police.js', '74-hospital.js', '75-hotel.js', '79-government.js', '89-lab.js', '72-datacenter.js'] \
        + VENDORED_DROWNED:
    VENDORED[_f] = 'kits/ancients/src'
for _f in ['70-port-core.js', '71-port-terrain.js', '71w-port-sea.js', '72-port-kit.js', '73-port-edges.js', '74-port-dress.js']:
    VENDORED[_f] = 'kits/port/src'
for _f in ['92-camera.js', '93-labels.js']:
    VENDORED[_f] = 'settlements/iziz/src'
for _f in ['69b-vern-mat.js', '69c-vern-helpers.js', '69e-vern-hollow.js', '70-vern-dwellings.js', '71-vern-trade.js']:
    VENDORED[_f] = 'kits/iziz-vernacular/src'   # the Vernacular kit, kits/iziz-vernacular (its files left Iziz's src/ on 2026-11-03: MODULARITY-PLAN.md step 4)
VENDORED['81-sky.js'] = 'core/atmos/placeholder'   # KratorSky left Iziz's src/ on 2026-11-02; read in place with MODULARITY-PLAN.md step 4
# the foreign quarter (phase 3, DESIGN §2 and §6; NOTES.md "The foreign quarter"): the Iziz Vernacular dwellings and
# trade, the Voth embassy and the Historians' chapterhouse (the Yuni-set ports) from Iziz; the Highlands kit's
# Republican dwellings with the textures, materials, motifs, helpers and carving they need. Byte-identical copies
# (--vendor-check); the city target alone takes them (TARGET_ONLY). Not taken: 72-vern-civic (nothing in it fits a
# foreign plot), 73b-hl-frame (74 does not need it, and its overrides of vnWin/vnGableRoof/vnHipRoof would redraw the
# Iziz houses), 75-rep-trade and 89y-hl-furnish (FURNISH places furniture from the master catalog; 88c stubs it).
VENDORED_IZIZ_FQ = ['69e-vern-hollow.js', '70-vern-dwellings.js', '71-vern-trade.js', '75-port-embassy.js', '76-port-chapterhouse.js']   # 69e: vnBody/vnBand, which 70 and 71 call (solid here: Ys never turns VERN.interiors on)
VENDORED_HL = ['70-hl-tex.js', '71-hl-mat.js', '71b-hl-motif.js', '72-hl-helpers.js', '73-hl-carve.js', '74-rep-dwell.js']
for _f in VENDORED_IZIZ_FQ:
    VENDORED.setdefault(_f, 'settlements/iziz/src')   # the embassy and the chapterhouse; the Vernacular's three are the kit's (above)
for _f in VENDORED_HL:
    VENDORED[_f] = 'kits/highlands/src'   # the Highlands kit, kits/highlands (its files left Highlands' src/ on 2026-11-03: MODULARITY-PLAN.md step 4)
# Build-time renames in a vendored fragment's body (the file on disk stays byte-identical to its upstream, so
# --vendor-check stays clean and a re-vendor is a plain copy). Only for collisions in the shared scope that cannot be
# avoided: Ys's 60-hyk-mat.js already declares `HPAL` (the Hykkousoi palette, read by 88b) and `hC`, both `const`, and
# the Highlands kit declares the same two names (its formline palette; its hC is vC, exactly what Ys's hC does); the kit
# also overwrites `MAT.rock` and `MAT.turf` from core/materials/68-mat-v5.js, which 36-decor.js and 64-houses-def.js
# draw with. Recorded in KNOWN_ISSUES.md. (regex, replacement) pairs, applied in order.
VENDOR_SUBST = {}
for _f in VENDORED_HL:
    VENDOR_SUBST[_f] = [(r'\bHPAL\b', 'HLPAL'), (r'\bMAT\.rock\b', 'MAT.hlRock'), (r'\bMAT\.turf\b', 'MAT.hlTurf')]
VENDOR_SUBST['71-hl-mat.js'].insert(0, (r'^const hC=vC;', '/* hC: Ys has it (60-hyk-mat.js: hC = vC) */'))


def subst(f, body):
    for rx, rep in VENDOR_SUBST.get(f, []):
        body = re.sub(rx, rep, body, flags=re.M)
    return body
# vendored under another name (Ys's load order: the five host-ready types must sort after 68-mat-v5 and before the city's
# placer, which reads their HOSTSPEC_* at load): Ys name -> upstream name
VENDOR_RENAME = {'69h-host-%s.js' % p: '8ap-host-%s.js' % p for p in ['0-lib', 'a-facet', 'b-bastion', 'c-arcades', 'd-stalks', 'e-bellhall']}
for _f in VENDOR_RENAME:
    VENDORED[_f] = 'kits/ancients/src'
# the biome (phase 3, DESIGN §8): the shared biome core from core/biome and the north-west bay kit from biomes/nwbay/src,
# READ IN PLACE under the names src/86-bio-*.js had (2026-11-03, MODULARITY-PLAN.md step 4's ride-along; until then src/
# held copies, behind core/biome and the fauna's move onto BIO.dynamic). Only the city target takes them; the city's host
# binding is targets/city/86-bio-45-city-init.js (THREE before fragment 50) and 89-city-biome.js (the facts, the build).
# 2026-11-10: with the five core/biome fragments nwbay's own build lists between 30 and 40 (31j joint, 32 variants, 33 fungoid,
# 34 impostor, 35 anim): the bay's fauna calls BIO.phaseAnimMat (35) and threw on the city page without it, the biome unbuilt
BIO_INPLACE = ['10-core-head', '20-core-kit', '30-core-foliage', '31j-core-joint', '32-core-variants', '33-core-fungoid',
               '34-core-impostor', '35-core-anim', '40-core-place',
               '50-biome-nwbay-species', '55-biome-nwbay-trees', '56-biome-nwbay-variants', '60-biome-nwbay-floor',
               '65-biome-nwbay-dress', '70-biome-nwbay', '75-biome-nwbay-fauna']
BIO_PATHS = {'86-bio-%s.js' % b: os.path.join(ROOT, *(('core', 'biome') if '-core-' in b else ('biomes', 'nwbay', 'src')), b + '.js')
             for b in BIO_INPLACE}
# src fragments only the named targets take: prefix -> targets. The kit sheet and the mock carry no biome and no
# foreign kits.
TARGET_ONLY = {'86-bio-': ('city',), '89x-ys-trades': ('city',)}   # the Voth census table (89x-ys-trades.js) is the city page's only
for _f in VENDORED_IZIZ_FQ + VENDORED_HL + VENDORED_DROWNED:
    TARGET_ONLY[_f] = ('city',)
# vendored with deliberate edits: drift expected, recorded in KNOWN_ISSUES.md
ADAPTED = {'52-sky-abc.js', '54-mat-concrete.js', '56-sky-d.js', '71-sky-h.js', '71-port-terrain.js', '92-camera.js',
           '57-sky-e.js', '58-sky-f.js', '89m-sky-k.js', '8aj-alt-a-bole.js', '8aj-alt-b-stack.js', '8aj-alt-c-hotel.js', '8ak-alt-a-houses.js',
           '8al-alt-01-office-terrace.js', '8al-alt-06-library.js',
           '82-apartments.js', '42-offices.js', '66-office-c.js'}   # the Ys branch draws one building of each, holed for the ways in
# READ IN PLACE (2026-11-09, MODULARITY-PLAN.md step 4; TODO.md "Port: next", item 6): every vendored fragment but the ADAPTED
# ones is read from its upstream by path (VENDOR_RENAME and VENDOR_SUBST still apply, to the body only); src/ keeps the adapted
# copies alone. Until then src/ held copies from before the doors-and-glass pass (the Vernacular's 70 and 71 before 69e5, the
# Ancients' 64, 73, 75 and 89 before IZS_HOLLOW, the port's containers, the Highlands kit's friezes and openings, Iziz's
# embassy and chapterhouse). The upstreams now draw their openings through the Vernacular's 69e5 (vnPlate, vnOpening,
# IZDOOR, IZ_ROOMC) and the Highlands kit's 71c (hnDoorway, hnRoom, the arch's room and glass), on core/door's records and
# glass (KDOOR, KGLASS, the leaf styles): the city target takes them with the foreign quarter. Ys hosts no door (no E, no
# IZDOOR.step): every leaf is drawn shut, as on Verge and the isle demo.
for _f in ('10-core-door.js', '20-core-glass.js', '30-core-door-leaf.js'):
    VENDORED[_f] = 'core/door'
VENDORED['69e5-iziz-openings.js'] = 'kits/iziz-vernacular/src'
VENDORED['71c-hl-openings.js'] = 'kits/highlands/src'
VENDOR_SUBST['71c-hl-openings.js'] = list(VENDOR_SUBST['70-hl-tex.js'])   # the kit's renames (HPAL, MAT.rock, MAT.turf)
for _f in ('10-core-door.js', '20-core-glass.js', '30-core-door-leaf.js', '69e5-iziz-openings.js', '71c-hl-openings.js'):
    TARGET_ONLY[_f] = ('city',)
INPLACE = {f: os.path.join(ROOT, VENDORED[f], VENDOR_RENAME.get(f, f)) for f in VENDORED if f not in ADAPTED}

# Fragments with no builder in them: helpers, materials, the scene, the shell.
DETERMINISTIC = {
    '69e-vern-hollow.js',   # the vernacular's hollow bodies (no rnd())
    '10-core-door.js', '20-core-glass.js', '30-core-door-leaf.js', '69e5-iziz-openings.js', '71c-hl-openings.js',   # core/door and the openings (no rnd())
    '00-head.html', '08-core-rand.js', '10-core.js', '69a-world-uv.js', '42-offices.js', '12-stats.js', '20-textures.js', '22-materials.js',
    '30-kit.js', '32-surfaces.js', '34-kitdefs.js', '36-decor.js', '38-helpers2.js',
    '50-registry.js', '54-mat-concrete.js', '68-mat-v5.js', '69-mat-salvage.js',
    '69b-vern-mat.js', '69c-vern-helpers.js',
    '70-port-core.js', '72-port-kit.js', '73-port-edges.js', '74-port-dress.js',
    '60-ys-registries.js', '60-hyk-mat.js', '61-hyk-shell.js', '62-hyk-helpers.js', '64-hyk-accrete.js',
    '35-furn-frame.js', '84-kit-geo.js', '87-city-layout.js', '84b-city-shore.js', '87b-city-nav.js', '87c-city-paint.js',
    '81-sky.js', '91-ys-probe.js', '92-camera.js', '93-labels.js', '93-ys-ui.js', '99-tail.html',
    '89z-rows.js', '91z-views.js',
    '84-city-geo.js', '84-mock-geo.js', '90-ys-scene.js', '88-city-place.js', '93z-city-api.js', '87d-city-karst.js', '69h-host-0-lib.js', '88a-city-floors.js', '88-city-spans.js', '88-city-sunk.js',
    '86-city-edits.js', '94-city-editor.js',   # the edits as data, and the live editor (no builder, no reseed)
    '33-city-strategies.js',   # core/city's shared primitives (data only: the city's placement draws its KRAND streams through them)
    '23-mat-record.js', '25-matlib-host.js', '26-matlib-bind.js', '26-matlib-pack.js', '79z-ys-matlib.js', '86-bio-00-matlib-pack.js',   # the material records, the pack, the adapter
    '69i-host-ancients.js', '69w-worn.js', '8al-alt-00-lib.js',
    '69j-host-offices.js', '64b-ys-ruins.js', '80-aa-battery.js',   # the office/apartment host specs, the ruin placer, the bunker's AA battery
    '89-city-biome.js',   # the biome's host binding and build: the biome keeps its own PRNG, the lineage's rng() is never drawn
    # the foreign quarter: the Highlands kit's textures, materials, motifs, helpers and carving carry no builder; the
    # city's foreign pass (88c) picks and places from KRAND streams, and every builder it calls reseeds itself
    '70-hl-tex.js', '71-hl-mat.js', '71b-hl-motif.js', '72-hl-helpers.js', '73-hl-carve.js', '88c-city-foreign.js',
    '71w-port-sea.js',   # the sea on core/water (vendored from the port kit)
    '89x-ys-trades.js',   # the Voth census table (data only: YS_TRADES, read by tools/check_trades.py)
}
DETERMINISTIC |= {'06-core-khook.js', '06b-core-kcolor.js'}   # core/shader (no rnd())
DETERMINISTIC |= set(CORE_ATMOS) | set(CORE_WATER) | set(CORE_WATER_EXT)   # core/atmos and core/water: IIFE-scoped, their own PRNG, nothing placed
DETERMINISTIC |= set(CORE_HOST) | set(TAGS_FILES) | {'91t-ys-tags.js', '99-start.js'}   # core/host, core/tags (no rnd()); the records; the take
DETERMINISTIC |= set(TARGET_EXTRA['kit']) | {'87hr-ys-hall-record.js', '89zh-ys-chapter.js'}   # core/modhouse, core/hall (records: KRAND, no rnd()); the drawers (reseeded by their callers); the furnishing pass; the chapter's record and its placing

# IIFE-scoped by contract (the biome core and biome fragments): their column-0
# declarations live inside a closure and they keep their own PRNG.
SCOPED_PREFIXES = ('86-bio-',)
def scoped(f):
    return f.startswith(SCOPED_PREFIXES) or f in CORE_HOST or f in TAGS_FILES or f == FURN_BUNDLE   # core/host, core/tags: each file one IIFE; the furniture bundle one closure


RE_BUILDER = re.compile(r'^function\s+(build[A-Za-z0-9_]*)\s*\(([^)]*)\)\s*\{(.{0,80})', re.M)
RE_RESEED_ARG = re.compile(r'\breseed\(\s*([^)]*?)\s*\)')
RE_DECL = re.compile(r'^(?:const|let|var|function)\s+([A-Za-z_$][\w$]*)', re.M)
RE_DECL_MULTI = re.compile(r'^(?:const|let|var)\s+[^;\n]*?,\s*([A-Za-z_$][\w$]*)\s*=', re.M)

GENERIC = {'seed', 'base', 'dir', 'pos', 'tmp', 'i', 'j', 'k', 'n', 'p', 't', 'x', 'y', 'z',
           'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'm', 'q', 'r', 's', 'u', 'v', 'w'}

SEED_COLLISION_EXCEPTIONS = set()


def seeds_claimed(arg):
    """Expand a reseed() argument into the set of integer seeds it can produce."""
    arg = arg.replace(' ', '')
    m = re.fullmatch(r'(-?\d+)', arg)
    if m:
        return {int(m.group(1))}
    m = re.fullmatch(r'(-?\d+)\+d', arg)
    if m:
        n = int(m.group(1))
        return set(range(n, n + 5))
    m = re.fullmatch(r'd>0\?(-?\d+):(-?\d+)', arg)
    if m:
        return {int(m.group(1)), int(m.group(2))}
    m = re.fullmatch(r'(-?\d+)\+\(\(?[A-Za-z_$][\w$.]*\.v\|0\)?\)?', arg)   # reseed(N+(o.v|0)): variants 0..7
    if m:
        n = int(m.group(1))
        return set(range(n, n + 8))
    return set()


def check(order, bodies):
    errs, claims = [], {}
    for f in order:
        if not f.endswith('.js') or scoped(f):
            continue
        body = bodies[f]
        for m in RE_BUILDER.finditer(body):
            name, head = m.group(1), m.group(3)
            if 'reseed(' not in head:
                errs.append('%s: %s() does not open with reseed(N)' % (f, name))
        for m in RE_RESEED_ARG.finditer(body):
            for s in seeds_claimed(m.group(1)):
                claims.setdefault(s, set()).add(f)
        if f not in DETERMINISTIC and not RE_BUILDER.search(body) and 'reseed(' not in body:
            errs.append('%s: generative fragment with no builder and no reseed(N). Add one, or list the '
                        'file in DETERMINISTIC in build.py.' % f)
    collided = {}
    for s, files in sorted(claims.items()):
        if len(files) > 1:
            collided.setdefault(tuple(sorted(files)), []).append(s)
    for files, ss in sorted(collided.items()):
        if files in SEED_COLLISION_EXCEPTIONS:
            continue
        errs.append('seed(s) %s claimed by more than one fragment: %s'
                    % (','.join(str(x) for x in ss[:6]) + ('...' if len(ss) > 6 else ''), ', '.join(files)))
    decl = {}
    for f in order:
        if not f.endswith('.js') or scoped(f):
            continue
        for rx in (RE_DECL, RE_DECL_MULTI):
            for m in rx.finditer(bodies[f]):
                decl.setdefault(m.group(1), set()).add(f)
    for name, files in sorted(decl.items()):
        if len(files) > 1:
            errs.append('top-level name `%s` declared in more than one fragment: %s' % (name, ', '.join(sorted(files))))
        elif name in GENERIC and files != {'10-core.js'}:
            errs.append('top-level name `%s` in %s is too generic for a shared scope; prefix it' % (name, ', '.join(files)))
    return errs


def discover():
    if not os.path.isdir(TARGETS):
        return []
    return sorted(t for t in os.listdir(TARGETS) if os.path.isfile(os.path.join(TARGETS, t, '89z-rows.js')))


def build_one(target, do_checks):
    tdir = os.path.join(TARGETS, target)
    if not os.path.isdir(tdir):
        sys.exit('no such target: %s' % target)
    src = {f: os.path.join(SRC, f) for f in os.listdir(SRC) if f[0].isdigit()
           and all(target in tg for pre, tg in TARGET_ONLY.items() if f.startswith(pre))}
    if target == 'city':   # the biome, read in place (a src/ copy with the same name would win)
        for f, p in BIO_PATHS.items():
            src.setdefault(f, p)
    for f, p in INPLACE.items():   # the vendored chain, read in place (2026-11-09; an adapted src/ copy is not in INPLACE)
        if all(target in tg for pre, tg in TARGET_ONLY.items() if f.startswith(pre)):
            src.setdefault(f, p)
    src.update({f: os.path.join(CORE, f) for f in CORE_FILES if f not in src})
    src.update({f: os.path.join(CORE_OPT, f) for f in CORE_OPT_FILES if f not in src})
    src.update({f: os.path.join(RECORD_DIR, f) for f in RECORD_FILES if f not in src})
    src.update({f: os.path.join(ATMOS_DIR, f) for f in CORE_ATMOS if f not in src})
    src.update({f: os.path.join(WATER_DIR, f) for f in CORE_WATER if f not in src})
    src.update({f: os.path.join(WATER_DIR, 'ext', f) for f in CORE_WATER_EXT if f not in src})
    src.update({f: p for f, p in TAGS_FILES.items() if f not in src})
    khost.resolve(src, CORE_HOST)   # a src/ copy with a shell file's name would win (none)
    for mod in TARGET_CORE.get(target, []):
        mdir = os.path.join(ROOT, 'core', mod)
        src.update({f: os.path.join(mdir, f) for f in os.listdir(mdir) if f[0].isdigit() and f.endswith('.js') and f not in src})
    for rel in TARGET_CORE_FILES.get(target, []):
        f = rel.split('/')[-1]
        if f not in src:
            src[f] = os.path.join(ROOT, 'core', *rel.split('/'))
    for f, p in TARGET_EXTRA.get(target, {}).items():
        src.setdefault(f, p)
    tgt ={f: os.path.join(tdir, f) for f in os.listdir(tdir) if f[0].isdigit()}
    clash = set(src) & set(tgt)
    if clash:
        sys.exit('target %s shadows a src fragment: %s' % (target, ', '.join(sorted(clash))))
    paths = dict(src); paths.update(tgt)
    order = sorted(list(paths) + [PACK_FRAGMENT])
    SIDE.clear()   # this target's packs only (each target writes its own sidecars; they share names, so no pruning)
    bodies = {PACK_FRAGMENT: matlib_pack()}
    if target in TARGET_FURN:   # the catalog's pieces, bundled (generated: no file on disk)
        bodies[FURN_BUNDLE] = furn_bundle(TARGET_FURN[target])
        order = sorted(order + [FURN_BUNDLE])
    for f in order:
        if f == PACK_FRAGMENT or f == FURN_BUNDLE:
            continue
        with open(paths[f], encoding='utf-8', newline='') as fh:
            bodies[f] = subst(f, fh.read())   # VENDOR_SUBST: the recorded renames, on the body only
    if any(f.startswith('86-bio-') for f in order):   # the vendored nwbay biome: its library pack, before the biome code
        bodies['86-bio-00-matlib-pack.js'] = _mp.fragment(os.path.join(ROOT, 'biomes', 'nwbay'), 'nwbay', side=SIDE)
        order = sorted(order + ['86-bio-00-matlib-pack.js'])
    if do_checks:
        errs = check(order, bodies)
        if errs:
            print('BUILD RULES FAILED (%s):' % target)
            for e in errs:
                print('  -', e)
            sys.exit(1)
    html = ''.join(bodies[f] for f in order)
    m = re.search(r"const TITLE\s*=\s*'([^']*)'", bodies.get('89z-rows.js', ''))
    if m:
        html = re.sub(r'<title>.*?</title>', lambda _: '<title>%s</title>' % m.group(1), html, count=1)
    out = os.path.join(DIST, TARGET_OUT.get(target, target + '.html'))
    if BSRC.LISTING:   # --list-sources: every file this target read is recorded; main() reports every target's
        return order, None, None
    os.makedirs(DIST, exist_ok=True)
    html = _mp.write_sidecar(SIDE, html, DIST, 'ys.tex.js', prune=False)
    with open(out, 'w', encoding='utf-8', newline='') as fh:
        fh.write(html)
    with open(os.path.join(HERE, 'build-manifest-%s.json' % target), 'w', encoding='utf-8', newline='\n') as fh:
        json.dump({f: hashlib.sha1(bodies[f].encode()).hexdigest()[:12] for f in order}, fh, indent=1, sort_keys=True)
    return order, html, out


def vendor_manifest():
    out = {}
    for f in sorted(ADAPTED):   # the copies src/ still keeps (the rest is read in place: INPLACE)
        p = srcpath(f)
        if os.path.exists(p):
            with open(p, 'rb') as fh:   # CRLF read as LF: a Windows checkout writes the same manifest (tools/port_baseline.py read_lf)
                out[f] = {'sha1': hashlib.sha1(fh.read().replace(b'\r\n', b'\n')).hexdigest()[:12], 'from': VENDORED[f],
                          'adapted': f in ADAPTED}
    with open(os.path.join(HERE, 'VENDOR.json'), 'w', encoding='utf-8', newline='\n') as fh:
        json.dump(out, fh, indent=1, sort_keys=True)
    return out


def vendor_check():
    same, adapted, drift, missing = [], [], [], []
    gone = [f for f, p in sorted(INPLACE.items()) if not os.path.exists(p)]
    shadow = [f for f in sorted(INPLACE) if os.path.exists(os.path.join(SRC, f))]
    print('vendor-check: %d fragments read in place from their upstreams%s%s' % (len(INPLACE),
          ('; MISSING ' + ', '.join(gone)) if gone else '', ('; a src/ copy shadows ' + ', '.join(shadow)) if shadow else ''))
    for f in sorted(ADAPTED):
        up = os.path.join(ROOT, VENDORED[f], VENDOR_RENAME.get(f, f))
        here = srcpath(f)
        if not os.path.exists(up):
            missing.append(f); continue
        eq = open(up, 'rb').read() == open(here, 'rb').read()
        if eq:
            same.append(f)
        elif f in ADAPTED:
            adapted.append(f)
        else:
            drift.append(f)
    print('vendor-check: %d identical, %d adapted on purpose (%s)' % (len(same), len(adapted), ', '.join(adapted) or '-'))
    if missing:
        print('vendor-check: missing upstream: ' + ', '.join(missing))
    print('vendor-check: ' + ('DRIFT in ' + ', '.join(drift) + ' - re-vendor or move to ADAPTED and note it in KNOWN_ISSUES.md'
                              if drift else 'no unexpected drift'))


def main():
    if '--vendor-check' in sys.argv:
        vendor_check()
        return
    if not BSRC.LISTING:   # --list-sources writes nothing
        vendor_manifest()
    do_checks = '--no-checks' not in sys.argv
    wanted = [a.split('=', 1)[1] for a in sys.argv if a.startswith('--target=')]
    if '--target' in sys.argv:
        wanted.append(sys.argv[sys.argv.index('--target') + 1])
    if not wanted:
        wanted = discover()
        if not wanted:
            sys.exit('no targets found under targets/*/89z-rows.js')
    for target in wanted:
        order, html, out = build_one(target, do_checks)
        if BSRC.LISTING:
            continue
        body = html.rsplit('<script>', 1)[1].rsplit('</script>', 1)[0]
        chk = os.path.join(HERE, '.syntax-%s.js' % target)
        with open(chk, 'w', encoding='utf-8', newline='\n') as fh:
            fh.write(body)
        try:
            r = subprocess.run(['node', '--check', chk], capture_output=True, text=True)
            if r.returncode:
                print(r.stdout + r.stderr)
                sys.exit(1)
            syntax = '  syntax OK'
        except FileNotFoundError:
            syntax = '  syntax NOT CHECKED (no node: run python3 jscheck.py %s)' % os.path.basename(chk)
        print('built %-22s (%2d fragments, %4.0f KB)%s%s'
              % (os.path.relpath(out, HERE), len(order), os.path.getsize(out) / 1024, syntax,
                 '' if do_checks else '  [checks skipped]'))


if __name__ == '__main__':
    main()
    BSRC.report(vendor_check=vendor_check)   # --list-sources: every target's files (and what --vendor-check compares), then exit

# --- remind whoever is building of the open issues (see KNOWN_ISSUES.md) ---
_ki = os.path.join(HERE, 'KNOWN_ISSUES.md')
if os.path.exists(_ki):
    _open = [l.rstrip() for l in open(_ki, encoding='utf-8') if l.startswith('- [ ]')]
    if _open:
        print('\nOPEN ISSUES (%d) - KNOWN_ISSUES.md - tell the user before making changes:' % len(_open))
        for l in _open:
            print('  ' + l[6:])
