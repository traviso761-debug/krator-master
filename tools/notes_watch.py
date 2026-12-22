#!/usr/bin/env python3
"""Wait for a dev note (godot/krator/dev_notes.gd: F1 in the open Xanadu) and exit with its path.

    python tools/notes_watch.py                        # notes/new/ under this checkout, every 3 s, until one lands
    python tools/notes_watch.py --root C:/Users/travi/Documents/krator-godot-exe   # the exe's notes (Krator.exe --notes)
    python tools/notes_watch.py --root <a> --root <b>  # several checkouts at once
    python tools/notes_watch.py --every 5 --timeout 3600 --all

A Claude session runs it in the background (run_in_background): it polls with no model tokens and the session is woken
when it exits. It prints "NOTE <path to the .md>" for each note already waiting or newly landed and exits 0 (with --all,
every waiting note; otherwise the oldest), or exits 2 at --timeout (seconds, 0 = never) with "NO NOTE". The game writes
the .md last (through a .tmp), so a note it prints is whole; its .png and .shot.json are beside it.

The loop (godot/README.md, "Dev notes (F1)"): read the note, reproduce the view with its command line, fix it, move the
note's files to notes/done/, and run this again.
"""
import argparse
import os
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def waiting(dirs):
    """Every whole note (.md) in the given notes/new folders, oldest first."""
    out = []
    for d in dirs:
        try:
            names = os.listdir(d)
        except OSError:
            continue
        for n in names:
            if n.endswith('.md'):
                p = os.path.join(d, n)
                try:
                    out.append((os.path.getmtime(p), p))
                except OSError:
                    pass
    return [p for _, p in sorted(out)]


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    ap.add_argument('--root', action='append', help='a checkout (or the exe folder) whose notes/new/ to watch; repeatable')
    ap.add_argument('--every', type=float, default=3.0, help='seconds between polls (default 3)')
    ap.add_argument('--timeout', type=float, default=0.0, help='give up after this many seconds (0: never)')
    ap.add_argument('--all', action='store_true', help='print every waiting note, not just the oldest')
    a = ap.parse_args(argv)
    dirs = [os.path.join(os.path.abspath(r), 'notes', 'new') for r in (a.root or [ROOT])]
    t0 = time.time()
    while True:
        found = waiting(dirs)
        if found:
            for p in (found if a.all else found[:1]):
                print('NOTE ' + p.replace('\\', '/'), flush=True)
            if not a.all and len(found) > 1:
                print('(%d more waiting)' % (len(found) - 1), flush=True)
            return 0
        if a.timeout and time.time() - t0 >= a.timeout:
            print('NO NOTE in %s after %d s' % (', '.join(dirs), int(a.timeout)), flush=True)
            return 2
        time.sleep(max(0.5, a.every))


if __name__ == '__main__':
    sys.exit(main())
