#!/usr/bin/env python3
"""Headless check for the Yuni kit's sheet (kits/yuni/README.md, "Its own sheet"); sheetverify.py has the asserts.

  python3 verify.py dist/yuni-chapters.html --assert      # the Order's chapterhouses (build.py --chapters)
  python3 verify.py dist/yuni-frontier.html --assert      # the frontier homesteads (build.py --frontier)
  python3 verify.py [dist/yuni.html] [--assert] [--views "Whole sheet|Wealthy compounds"] [--all-views] [--eval "()=>..."]
                    [--out shots] [--size 1280x800] [--no-cache]
"""
import os, sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools'))
import harness  # noqa: F401  (at the top: the verify wrapper, the stall watchdog and the verify cache)
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import sheetverify, sheetbuild, yunikit

if __name__ == '__main__':
    if any(os.path.basename(x).startswith('yuni-chapters') for x in sys.argv[1:]):   # build.py --chapters: the halls' checks (chapters mode)
        sys.path.insert(0, os.path.join(HERE, '..', 'iziz-vernacular'))
        import hall_verify
        sys.exit(sheetverify.main(HERE, 'yuni-chapters.html', yunikit.FILES + yunikit.MOD + yunikit.FRONTIER, sheetbuild.YUNI_ENGINE, extra=hall_verify.hall_js('YUHALL', chapters=True)))
    if any(os.path.basename(x).startswith('yuni-frontier') for x in sys.argv[1:]):   # build.py --frontier: the homesteads' sheet
        sys.exit(sheetverify.main(HERE, 'yuni-frontier.html', yunikit.FILES + yunikit.MOD + yunikit.FRONTIER, sheetbuild.YUNI_ENGINE))
    sys.exit(sheetverify.main(HERE, 'yuni.html', yunikit.FILES + yunikit.MOD + yunikit.FRONTIER, sheetbuild.YUNI_ENGINE))   # FRONTIER: in src/, on its own page
