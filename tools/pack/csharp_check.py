#!/usr/bin/env python3
"""tools/pack/csharp_check.py: the pack's C# camp rule (Tools/CampLayout.cs) compiled and run on every camp it ships.

  python tools/pack/csharp_check.py <pack folder>

Builds Tools/CampLayout.cs with tools/pack/engines/csharp/CheckCamps.cs in a throwaway folder and runs it: each camp
in Camps/ laid out again and held against its file (same pieces in the same order, within 2 mm and 0.0001 rad).
The compiler is the .NET SDK's when one is installed, else the C# 5 compiler Windows ships with .NET Framework 4
(which also proves the file needs nothing newer than C# 5, as old Unity versions take). Exit code: the check's.
"""
import glob
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))


def compiler():
    for c in sorted(glob.glob(r'C:\Windows\Microsoft.NET\Framework64\v4.*\csc.exe')) + sorted(
            glob.glob(r'C:\Windows\Microsoft.NET\Framework\v4.*\csc.exe')):
        return c
    return shutil.which('csc') or shutil.which('mcs')


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    pack = os.path.abspath(sys.argv[1])
    src = os.path.join(pack, 'Tools', 'CampLayout.cs')
    if not os.path.isfile(src):
        sys.exit('csharp_check: no Tools/CampLayout.cs in %s' % pack)
    csc = compiler()
    if not csc:
        sys.exit('csharp_check: no C# compiler (csc or mcs) found')
    tmp = tempfile.mkdtemp(prefix='pack_cs_check_')
    try:
        exe = os.path.join(tmp, 'check_camps.exe')
        r = subprocess.run([csc, '/nologo', '/optimize', '/langversion:5',
                            '/out:' + exe, src, os.path.join(HERE, 'engines', 'csharp', 'CheckCamps.cs')],
                           capture_output=True, text=True)
        if r.returncode != 0:
            print(r.stdout + r.stderr)
            print('csharp_check: CampLayout.cs does not build')
            return 1
        r = subprocess.run([exe, pack], capture_output=True, text=True)
        print((r.stdout + r.stderr).rstrip())
        return r.returncode
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == '__main__':
    sys.exit(main())
