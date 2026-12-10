#!/usr/bin/env python3
"""Headless check for the Locus kit's sheet (kits/locus/README.md, "Its own sheet"); kits/yuni/sheetverify.py has the asserts.

  python3 verify.py [dist/locus.html] [--assert] [--query "?interiors=1"] [--views "Whole sheet|..."] [--all-views]
                    [--eval "()=>..."] [--out shots] [--size 1280x800] [--no-cache]
"""
import os, sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools'))
import harness  # noqa: F401  (at the top: the verify wrapper, the stall watchdog and the verify cache)
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(os.path.dirname(HERE), 'yuni')]
import sheetverify, sheetbuild, locuskit

if __name__ == '__main__':
    if any(os.path.basename(x).startswith('locus-chapters') for x in sys.argv[1:]):   # build.py --chapters: the halls' checks (chapters mode)
        sys.path.insert(0, os.path.join(HERE, '..', 'iziz-vernacular'))
        import hall_verify
        sys.exit(sheetverify.main(HERE, 'locus-chapters.html', locuskit.FILES, sheetbuild.LOCUS_ENGINE, extra=hall_verify.hall_js('YUHALL', chapters=True)))
    sys.exit(sheetverify.main(HERE, 'locus.html', locuskit.FILES, sheetbuild.LOCUS_ENGINE))
