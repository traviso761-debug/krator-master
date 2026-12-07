#!/usr/bin/env python3
"""Unit tests (positive + fault-injection negative controls) for tools/check_kit_proxies.py."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TOOLS = os.path.dirname(HERE)
if TOOLS not in sys.path:
    sys.path.insert(0, TOOLS)

import check_kit_proxies as ckp


def test_negative_controls_fail():
    # 1. figB / figH definitions & calls must trigger FIG_PROXY
    hits = ckp.scan_text('kits/foo/src/10.js', "kdef('figB', cyl6, MAT.cloth); kput('figH', [0,1.62,0]);")
    rules = [h[0] for h in hits]
    assert rules.count('FIG_PROXY') == 2, f'expected 2 FIG_PROXY hits, got {hits}'

    # 2. Baked citizen & stand-in box fauna helpers must trigger FOLK_HELPER / BOX_FAUNA
    hits2 = ckp.scan_text(
        'kits/foo/src/20.js',
        "xnFolk(0, 0, 3, 2); dnGiant(1, 2); lbGuard(0, 0, 0); dsScaleFigures(G); xnYak(0,0,0,0); hnRUBeast('cow',0,0,0);"
    )
    rset = {h[0] for h in hits2}
    assert 'FOLK_HELPER' in rset and 'BOX_FAUNA' in rset, f'expected FOLK_HELPER and BOX_FAUNA, got {hits2}'

    # 3. Embedded/bundled KratorFauna must trigger FAUNA_BUNDLE
    hits3 = ckp.scan_text(
        'kits/foo/src/56-sa-beasts.js',
        "defBuilding({ key: 'pig', cls: 'life', frag: 'kits/fauna', build(){ saFauna('pig'); KratorFauna.build('pig'); } });"
    )
    assert len([h for h in hits3 if h[0] == 'FAUNA_BUNDLE']) >= 3, f'expected FAUNA_BUNDLE hits, got {hits3}'


def test_positive_controls_pass():
    # Comments mentioning historical disabled figB/vnFolk and verified 1D non-issues must NOT fire
    clean_js = """
    // Baked box townsfolk disabled (#32): no figB/figH or vnFolk(0,0,1,1)
    /* KratorFauna.build('pig') was removed */
    etFigure(0, 0, 0);
    isFigure(0, 2, 0);
    ytFigure(0, 1, 0);
    brrBeast(0, 1.5, 0, 0);
    cyBird(0, 2, 0);
    xpBird(0, 2, 0);
    shMannequin(0, 0, 0);
    vldFish(0, 1, 0);
    """
    hits = ckp.scan_text('kits/foo/src/40.js', clean_js)
    assert hits == [], f'expected 0 false-positive hits on verified non-issues, got {hits}'


if __name__ == '__main__':
    test_negative_controls_fail()
    test_positive_controls_pass()
    print('PASS: test_check_kit_proxies (negative & positive controls)')
