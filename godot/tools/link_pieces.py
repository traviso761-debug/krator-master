#!/usr/bin/env python3
"""The git-ignored Godot assets a checkout needs to run its character and town tests, hard-linked in from other checkouts.

godot/data/characters/pieces/ (the garment pieces KCharFigure dresses a body with) and godot/data/kits/*.glb (the kit
packs a town draws) are git-ignored: a fresh checkout or worktree has none or some, and the Godot tests then skip their
figures (SKIP: the captain's figure did not build) or draw placeholder towns. This links the union of other checkouts'
copies into this one, the newer file where two have one, without copying a byte (hard links: one volume).

    python3 godot/tools/link_pieces.py --from ../krator-integration-2 --from ../krator-garments   # link what is missing
    python3 godot/tools/link_pieces.py --check                                                    # what the kits name and lack

--check reads every data/characters/<body>/kit_godot_native.json and lists the pieces its items name (`glb`) that are not
here, by culture; it exits 1 when any is missing. Linking never replaces a file this checkout already has unless the
source is newer (--newer, the default) and never deletes. Nothing here is tracked: the links are local to the machine.
"""
import argparse, glob, json, os, shutil, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
TREES = [os.path.join('data', 'characters', 'pieces'), os.path.join('data', 'kits')]


def tracked():
    """the files git tracks in those trees here (data/kits/kits-manifest.json): never replaced, they stay this branch's"""
    try:
        out = subprocess.run(['git', 'ls-files', '-z', '--'] + [os.path.join('godot', t) for t in TREES], cwd=os.path.dirname(GODOT),
                             capture_output=True, check=True).stdout.decode('utf-8')
    except (OSError, subprocess.CalledProcessError):
        return None
    return {os.path.normcase(os.path.normpath(os.path.join(os.path.dirname(GODOT), p))) for p in out.split('\0') if p}


def godot_dir(root):
    """a checkout's godot/ (the repo root or godot/ itself may be given)"""
    root = os.path.abspath(root)
    return root if os.path.basename(root) == 'godot' else os.path.join(root, 'godot')


def link_tree(src_root, newer=True, failed=None):
    failed = [] if failed is None else failed
    keep = tracked()
    if keep is None:
        sys.exit('link_pieces: git ls-files failed here; not linking (a tracked file could be replaced)')
    made = replaced = 0
    for rel_tree in TREES:
        src_tree = os.path.join(godot_dir(src_root), rel_tree)
        if not os.path.isdir(src_tree):
            continue
        for dirpath, _dirs, files in os.walk(src_tree):
            for f in files:
                if f.startswith('_') or f.endswith('.link_pieces.tmp'):
                    continue
                src = os.path.join(dirpath, f)
                dst = os.path.join(GODOT, rel_tree, os.path.relpath(src, src_tree))
                # only the ignored assets: data/kits also holds the tracked kits-manifest.json, which stays this branch's
                if os.path.normcase(os.path.normpath(dst)) in keep:
                    continue
                had = os.path.exists(dst)
                if had and (os.path.samefile(src, dst) or not newer or os.path.getmtime(src) <= os.path.getmtime(dst)):
                    continue
                os.makedirs(os.path.dirname(dst), exist_ok=True)
                # made beside the file and moved over it, so a file that will not link or copy leaves the old one in place
                tmp = dst + '.link_pieces.tmp'
                try:
                    if os.path.exists(tmp):
                        os.remove(tmp)
                    try:
                        os.link(src, tmp)
                    except OSError:
                        # a file Windows will not link (open in another program, or across volumes): copied instead
                        shutil.copy2(src, tmp)
                    os.replace(tmp, dst)
                except OSError as e:
                    failed.append('%s (%s)' % (os.path.relpath(src, src_tree), e.strerror))
                    if os.path.exists(tmp):
                        os.remove(tmp)
                    continue
                if had:
                    replaced += 1
                else:
                    made += 1
    return made, replaced


def missing():
    out = {}
    for kit in sorted(glob.glob(os.path.join(GODOT, 'data', 'characters', '*', 'kit_godot_native.json'))):
        with open(kit, encoding='utf-8') as fh:
            doc = json.load(fh)
        for it in doc.get('items', []):
            g = it.get('glb')
            if g and not os.path.exists(os.path.join(GODOT, 'data', 'characters', g)):
                out.setdefault(it.get('culture') or '?', []).append(g)
    return out


def main(argv):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--from', dest='src', action='append', default=[], help='another checkout (repeat for several)')
    ap.add_argument('--check', action='store_true', help='list the pieces the kits name that are not here')
    ap.add_argument('--keep', action='store_true', help='never replace a file this checkout has, even by a newer one')
    a = ap.parse_args(argv)
    if not a.src and not a.check:
        ap.error('give --from <checkout> (one or more) or --check')
    for s in a.src:
        if not os.path.isdir(godot_dir(s)):
            sys.exit('link_pieces: %s has no godot/' % s)
        failed = []
        made, replaced = link_tree(s, newer=not a.keep, failed=failed)
        print('link_pieces: from %s: %d linked, %d replaced by a newer copy, %d failed%s' % (s, made, replaced, len(failed),
              (' (e.g. %s)' % failed[0]) if failed else ''))
    if a.check:
        m = missing()
        n = sum(len(v) for v in m.values())
        for cult, files in sorted(m.items(), key=lambda kv: -len(kv[1])):
            print('  %-28s %4d missing (e.g. %s)' % (cult, len(files), files[0]))
        print('link_pieces --check: %d pieces the kits name are missing here' % n)
        return 1 if n else 0
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
