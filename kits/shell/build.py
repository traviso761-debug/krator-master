#!/usr/bin/env python3
"""The Shell kit: Iziz's fortified military-industrial exclave & Tiered-Clamshell Arcology (PROPOSAL-IZIZ-EXCLAVES.md §3.2).

Built on the Iziz Vernacular contract (settlements/iziz/build.py --kit HERE), writing dist/shell.html and build-manifest-kit.json.
Runs tools/check_port.py on this folder first.

    KRATOR_ALLOW_PLAIN_BUILD=1 python build.py
    python verify.py dist/shell.html --assert --views "Overview,The Shell Arcology"
"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools')); import buildlib; sys.path.pop(0)
buildlib.through_tools_build(__file__)
import os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'tools')); import build_sources as BSRC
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
