#!/usr/bin/env python3
"""The Iziz Vernacular kit's own sheet: dist/iziz-vernacular.html (README.md, "Its own sheet"; MODULARITY-PLAN.md step 4).

    python3 build.py                    # build the sheet (python3 tools/build.py kits/iziz-vernacular records its inputs)
    python3 build.py --modular          # build dist/iziz-vernacular-modular.html (IZMOD + cross-kit donor grafts + interiors)
    python3 build.py --halls            # build dist/iziz-vernacular-halls.html (the guild halls and mercenary halls: core/hall, extra/87h*)
    python3 build.py --desert           # build dist/iziz-vernacular-desert.html (the desert tier: IZDMOD, extra/88s..88u; PLAN-DESERT.md)
    python3 build.py --no-checks        # skip the port lint and the shared-scope and seed checks
    python3 build.py --list-sources     # the repo files the page is made of (tools/dep_graph.py)

The page is the kit sheet (sheet.py: the shell in src/*-vsheet-*, the Ancients core read in place from kits/ancients/src,
core/rand, core/tags, core/walk, core/door, core/host, core/atmos/placeholder, core/materials) with the kit's own fragments
(vernacular.py FILES: 69b ... 74z) and targets/sheet/ (89z-rows.js: the rows; 88y-vsheet-matlib.js: the library bind on the
kit's tex/; 91t-vsheet-tags.js: REG into core/tags). Under --modular, core/modhouse (10, 20, host/11, host/96m), extra/88g..88r,
core/furnish, and the furniture/interiors bundle build dist/iziz-vernacular-modular.html from targets/modular/.
Core modules taken: core/rand, core/tags, core/walk, core/door, core/host, core/atmos (placeholder), core/materials."""
import os, sys                                   # item 25 (the survey): a plain run goes through tools/build.py
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools')); import buildlib; sys.path.pop(0)
buildlib.through_tools_build(__file__)           # build-inputs.json is always written (KRATOR_ALLOW_PLAIN_BUILD=1 skips it)
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'tools')); import build_sources as BSRC   # --list-sources (tools/dep_graph.py)
try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass
sys.path.insert(0, HERE)
import sheet as ksheet       # the kit sheet: the shell and the core modules it takes (CORE_RAND, CORE_TAGS, CORE_WALK, CORE_DOOR, CORE_HOST)
import vernacular as kvern   # the kit's file list
CORE_RAND, CORE_TAGS, CORE_WALK = ksheet.CORE_RAND, ksheet.CORE_TAGS, ksheet.CORE_WALK   # core/rand, core/tags, core/walk (tools/check_core_use.py reads these names)
MODULAR = '--modular' in sys.argv
HALLS = '--halls' in sys.argv
DESERT = '--desert' in sys.argv

ksheet.port_lint(HERE)
if DESERT:
    # the desert tier (PLAN-DESERT.md, step D2): core/modhouse with the tier's record, parts and drawer (extra/88s..88u), the
    # modular page's matlib, tags and furnishing pass read in place (targets/modular/), the rows from targets/desert/
    paths = kvern.paths()
    paths['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')
    for ef in ('88s-iz-desert-record.js', '88t-iz-desert-parts.js', '88u-iz-desert-houses.js', '88v-iz-desert-fixed.js'):
        paths[ef] = os.path.join(HERE, 'extra', ef)
    paths.update({f: os.path.join(HERE, 'targets', 'modular', f) for f in ('88y-vsheet-matlib.js', '91t-vsheet-tags.js', '94m-vsheet-furnish.js')})
    for ff in ('50-core-furnish.js', '52-core-furnish-draw.js', '53-core-furnish-host.js'):
        paths[ff] = os.path.join(ROOT, 'core', 'furnish', ff)
    # the failing houses' fallen roofs are watched by core/ruins (targets/desert/91u), read in place
    paths.update({f: os.path.join(ROOT, 'core', 'ruins', f) for f in ('20-core-ruins.js', '21-core-ruins-host.js')})
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'interiors'))
    import furniture_bundle, kit_bundle
    furn_virt = {'69d-furniture-bundle.js': furniture_bundle.bundle(['iziz', 'generic', 'generic-goods', 'jobs', 'arms']) + kit_bundle.bundle(['iziz', 'iziz-desert'])}
    S = ksheet.compose(HERE, paths, generative=kvern.BUILDINGS + ['88u-iz-desert-houses.js', '88v-iz-desert-fixed.js'], pack='iziz-vernacular',
                       virtual=furn_virt, target='desert')
    # the tier's own pack (desert/materials.json, desert/tex/): kept out of the kit's pack so the pages that carry that one
    # (the kit's other sheets, Verge, Dilihan, Jimjam, Blakhed) do not carry the desert's maps; targets/desert/88y2 binds it
    sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
    import matlib_pack
    S['bodies']['88x2-desert-pack.js'] = matlib_pack.fragment(os.path.join(HERE, 'desert'), 'iziz-desert', side=S['side'])
    S['scoped'].add('88x2-desert-pack.js')
    S['order'] = sorted(S['bodies'])
    BSRC.report()
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    ksheet.write(S, 'iziz-vernacular-desert.html', do_checks='--no-checks' not in sys.argv)
    if os.path.isfile(mf):
        with open(os.path.join(HERE, 'build-manifest-desert.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
elif HALLS:
    # the guild halls and mercenary halls (core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md H3; 2026-12-07): dist/iziz-vernacular-halls.html,
    # from targets/halls/, with core/hall (KHALL: the programmes, the set-out, the layout, the spec), core/modhouse under it, the kit's
    # record and dress (extra/87hr, 87hs) and the helper layer's hall drawer, views and furnishing pass (extra/87ha, 91v, 94h).
    # They are 87*, not 88*: tools/kit_pack.py takes every extra/88*.js into the kit's Godot pack, and the halls are not in it (H5)
    paths = kvern.paths()
    paths['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')
    paths.update({'11-core-hall.js': os.path.join(ROOT, 'core', 'hall', '10-core-hall.js'), '12-core-hall-plan.js': os.path.join(ROOT, 'core', 'hall', '20-core-hall-plan.js'),
                  '13-core-hall-layout.js': os.path.join(ROOT, 'core', 'hall', '30-core-hall-layout.js'), '14-core-hall-spec.js': os.path.join(ROOT, 'core', 'hall', '40-core-hall-spec.js'),
                  '15-core-hall-chapter.js': os.path.join(ROOT, 'core', 'hall', '60-core-hall-chapter.js'), '16-core-hall-chapter-plan.js': os.path.join(ROOT, 'core', 'hall', '70-core-hall-chapter-plan.js')})
    for ef in ('87hc-vnc-chapter-draw.js', '87ha-vnh-hall-draw.js', '87hr-iz-hall-record.js', '87hs-iz-halls.js', '91v-vnh-hall-views.js', '94h-vnh-hall-furnish.js'):
        paths[ef] = os.path.join(HERE, 'extra', ef)
    paths.update({f: os.path.join(HERE, 'targets', 'sheet', f) for f in ('88y-vsheet-matlib.js', '91t-vsheet-tags.js')})
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    import furniture_bundle
    S = ksheet.compose(HERE, paths, generative=kvern.BUILDINGS + ['87hs-iz-halls.js'], pack='iziz-vernacular',
                       virtual={'69d-furniture-bundle.js': furniture_bundle.bundle(['iziz', 'oidong'])}, target='halls')   # oidong: the Order's furniture in the chapter (KHALL.ORDER_PIECES)
    BSRC.report()
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    ksheet.write(S, 'iziz-vernacular-halls.html', do_checks='--no-checks' not in sys.argv)
    if os.path.isfile(mf):   # the sheet keeps build-manifest.json; this page's is build-manifest-halls.json
        with open(os.path.join(HERE, 'build-manifest-halls.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
elif MODULAR:
    paths = kvern.paths()
    paths['10-core-modhouse.js'] = os.path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js')
    paths['20-modhouse-donors.js'] = os.path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js')
    paths['11-modhouse-seed.js'] = os.path.join(ROOT, 'core', 'modhouse', 'host', '11-modhouse-seed.js')
    paths['96m-modhouse-host.js'] = os.path.join(ROOT, 'core', 'modhouse', 'host', '96m-modhouse-host.js')
    for ef in ('88g-iziz-graft-draw.js', '88p-iz-mod-record.js', '88q-iz-mod-parts.js', '88r-iz-mod-houses.js'):
        paths[ef] = os.path.join(HERE, 'extra', ef)
    for ff in ('50-core-furnish.js', '52-core-furnish-draw.js', '53-core-furnish-host.js'):
        paths[ff] = os.path.join(ROOT, 'core', 'furnish', ff)
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'catalog'))
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'interiors'))
    import furniture_bundle, kit_bundle
    furn_virt = {'69d-furniture-bundle.js': furniture_bundle.bundle(['iziz', 'generic', 'generic-goods', 'scrap', 'jobs', 'arms']) + kit_bundle.bundle(['iziz'])}
    S = ksheet.compose(HERE, paths, generative=kvern.BUILDINGS + ['88r-iz-mod-houses.js'], pack='iziz-vernacular',
                       virtual=furn_virt, target='modular')
    S['scoped'].update({'11-modhouse-seed.js', '20-modhouse-donors.js', '96m-modhouse-host.js'})
    BSRC.report()
    mf = os.path.join(HERE, 'build-manifest.json')
    prev_mf = open(mf, 'rb').read() if os.path.isfile(mf) else None
    ksheet.write(S, 'iziz-vernacular-modular.html', do_checks='--no-checks' not in sys.argv)
    if os.path.isfile(mf):
        with open(os.path.join(HERE, 'build-manifest-modular.json'), 'wb') as fh:
            fh.write(open(mf, 'rb').read())
        if prev_mf is not None:
            with open(mf, 'wb') as fh:
                fh.write(prev_mf)
else:
    S = ksheet.compose(HERE, kvern.paths(), generative=kvern.BUILDINGS, pack='iziz-vernacular')
    BSRC.report()   # --list-sources: every file read above, then exit
    ksheet.write(S, 'iziz-vernacular.html', do_checks='--no-checks' not in sys.argv)
