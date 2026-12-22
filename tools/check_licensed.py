#!/usr/bin/env python3
"""Keep the owner's licensed asset packs out of anything public (godot/assets/third-party/README.md, "Licensed packs").

The packs whose licences forbid redistributing their files live in a private repo, mounted here as the submodule
godot/assets/third-party/licensed. This check refuses a copy of one of those files anywhere else: staged in this repo,
or in a folder about to be published (an asset pack for sale, a gallery, a shared lab).

    python3 tools/check_licensed.py                    # the staged files (tools/commit.py runs this)
    python3 tools/check_licensed.py --dir <folder>     # every file under a folder (an export, before it is sold or shared)
    python3 tools/check_licensed.py --update           # rewrite the manifest from the submodule (after the packs change)

A file matches by its content (sha256; a staged Git LFS pointer by the oid it names), so a renamed or moved copy is
caught. A staged path with one of the packs' folder names outside the submodule is refused too. The manifest
(tools/licensed_manifest.json) holds only names and hashes, so it is safe in a public repo. Exit 1 on a match.
"""
import hashlib, json, os, re, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SUB = 'godot/assets/third-party/licensed'
MANIFEST = os.path.join(ROOT, 'tools', 'licensed_manifest.json')
FOLDERS = ('city-decals', 'tudor-egypt-harbour', 'godot-rock-pack-1', 'psx-rocks', 'dark-isles', 'orbital-salvage',
           'psx-tech', 'soi-tavern', 'scifi-cave',
           'desert-canyon', 'desert-stones', 'amber-court', 'maya-metropolis', 'aurelia-rome',
           # the two bought water add-ons (2026-12-20): KSeaFFT and KFallDress reach them in the submodule
           'fft-water', 'stylized-waterfall', 'fft_water', 'stylized_waterfall',
           # the sword-slash VFX pack (bought, never redistributed): godot/addons/slash_vfx, git-ignored, its own
           # private mount (its scenes load each other by that fixed path); godot/krator/fx/LICENSES.md
           'slash_vfx')
MIN_BYTES = 256          # smaller files (a short note, an empty json) are not worth a match
SKIP_EXT = ('.md',)      # each pack's LICENSES.md and notes are ours
LFS_OID = re.compile(rb'^oid sha256:([0-9a-f]{64})$', re.M)


def sha_bytes(b):
    m = LFS_OID.search(b) if b.startswith(b'version https://git-lfs') and len(b) < 400 else None
    return m.group(1).decode() if m else hashlib.sha256(b).hexdigest()


def load():
    if not os.path.exists(MANIFEST):
        return {}
    with open(MANIFEST, encoding='utf-8') as fh:
        return {h: p for p, h in json.load(fh)['files'].items()}


def update():
    base = os.path.join(ROOT, SUB)
    if not os.path.isdir(base) or not os.listdir(base):
        print('check_licensed: the submodule is not checked out (git submodule update --init)')
        return 1
    files = {}
    out = subprocess.run(['git', 'ls-files'], cwd=base, capture_output=True, text=True).stdout.split()
    for rel in out:
        p = os.path.join(base, rel)
        if rel.endswith(SKIP_EXT) or os.path.getsize(p) < MIN_BYTES:
            continue
        with open(p, 'rb') as fh:
            files[rel] = sha_bytes(fh.read())
    with open(MANIFEST, 'w', encoding='utf-8', newline='\n') as fh:
        json.dump({'about': __doc__.split('\n')[1], 'files': dict(sorted(files.items()))}, fh, indent=0)
        fh.write('\n')
    print('check_licensed: %d files in the manifest' % len(files))
    return 0


def staged(cwd):
    r = subprocess.run(['git', 'diff', '--cached', '--name-only', '--diff-filter=ACMR', '-z'], cwd=cwd,
                       capture_output=True)
    return [p for p in r.stdout.decode('utf-8', 'replace').split('\0') if p]


def check_staged(cwd=ROOT):
    known = load()
    probs = []
    for path in staged(cwd):
        if path == SUB or path.startswith(SUB + '/'):
            continue
        parts = path.split('/')
        if any(f in parts[:-1] for f in FOLDERS):
            probs.append('%s: a licensed pack folder outside %s' % (path, SUB))
            continue
        if path.endswith(SKIP_EXT):
            continue
        blob = subprocess.run(['git', 'cat-file', 'blob', ':' + path], cwd=cwd, capture_output=True).stdout
        if len(blob) >= MIN_BYTES or blob.startswith(b'version https://git-lfs'):
            h = sha_bytes(blob)
            if h in known:
                probs.append('%s: a copy of the licensed file %s' % (path, known[h]))
    return probs


def check_dir(d):
    known = load()
    probs = []
    for dp, _dn, fn in os.walk(d):
        for f in fn:
            p = os.path.join(dp, f)
            if f.endswith(SKIP_EXT) or os.path.getsize(p) < MIN_BYTES:
                continue
            with open(p, 'rb') as fh:
                h = sha_bytes(fh.read())
            if h in known:
                probs.append('%s: a copy of the licensed file %s' % (p, known[h]))
    return probs


def main(argv):
    if '--update' in argv:
        return update()
    if not load():
        print('check_licensed: no manifest (tools/licensed_manifest.json); run --update with the submodule checked out')
        return 1
    probs = check_dir(argv[argv.index('--dir') + 1]) if '--dir' in argv else check_staged()
    for p in probs:
        print('check_licensed: ' + p)
    if probs:
        print('check_licensed: these files may not be redistributed (godot/assets/third-party/README.md)')
    return 1 if probs else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
