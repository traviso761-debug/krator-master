#!/usr/bin/env python3
"""The Ancient Iziz modular building kit: procedural low-rises (2-3 st, 8-14 m), mid-rises (4-8 st, 16-32 m),
and small skyscrapers (9-18 st, 34-68 m) across 'rehab' (default), 'reclaimed', 'intact', and 'ruined' lifecycle modes.

Built on the Iziz Vernacular & Ancient Iziz Style contract via settlements/iziz/build.py --kit:

    KRATOR_ALLOW_PLAIN_BUILD=1 python3 build.py
    python3 verify.py dist/iziz-ancient.html --assert --views "Overview,Mixed Iziz Metropolitan Street — eye level"
"""
import os, sys                                   # item 25 (the survey): a plain run goes through tools/build.py
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools')); import buildlib; sys.path.pop(0)
buildlib.through_tools_build(__file__)           # build-inputs.json is always written (KRATOR_ALLOW_PLAIN_BUILD=1 skips it)
import os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'tools')); import build_sources as BSRC   # --list-sources (tools/dep_graph.py)
CORE_TAKEN = ('rand', 'tags')

if '--no-checks' not in sys.argv:
    if subprocess.call([sys.executable, os.path.join(ROOT, 'tools', 'check_port.py'), '--quiet', HERE]) != 0:
        sys.exit('build.py: the port lint failed (tools/check_port.py); fix the fragment or retag it in PORT.md')

args = [a for a in sys.argv[1:]]
_rc = subprocess.call([sys.executable, os.path.join(ROOT, 'settlements', 'iziz', 'build.py'), '--kit', HERE] + args,
                         cwd=os.path.join(ROOT, 'settlements', 'iziz'))
if not _rc:
    BSRC.report()
sys.exit(_rc)
