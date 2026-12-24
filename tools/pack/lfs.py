#!/usr/bin/env python3
"""tools/pack/lfs.py: a source's real bytes, wherever Git LFS keeps them.

A pack's sources are large binaries in Git LFS. In a worktree that holds pointer files (CLAUDE.md, "Textures"), the
real bytes are in the repository's LFS store, shared by every worktree: reading them there costs no disk, where
`git lfs pull` would write a second copy into the working tree.

  real(path)   the path to read: `path` itself when it is the real file, the store's object when it is a pointer
  python tools/pack/lfs.py <file> [...]     where each file's bytes are, and what is missing
"""
import os
import subprocess
import sys

_SPEC = b'version https://git-lfs.github.com/spec/v1'
_store = {}


class Missing(Exception):
    pass


def pointer(path):
    """(oid, size) of a pointer file; None for a real file."""
    if os.path.getsize(path) > 1024:
        return None
    with open(path, 'rb') as f:
        head = f.read(1024)
    if not head.startswith(_SPEC):
        return None
    oid, size = None, 0
    for line in head.decode('ascii', 'replace').splitlines():
        if line.startswith('oid sha256:'):
            oid = line[len('oid sha256:'):].strip()
        elif line.startswith('size '):
            size = int(line[5:].strip())
    return (oid, size) if oid else None


def store(near):
    """The repository's LFS object folder, for the checkout that holds `near`."""
    top = os.path.dirname(os.path.abspath(near))
    if top not in _store:
        common = subprocess.run(['git', '-C', top, 'rev-parse', '--git-common-dir'], capture_output=True, text=True,
                                check=True).stdout.strip()
        if not os.path.isabs(common):
            common = os.path.join(top, common)
        _store[top] = os.path.join(os.path.normpath(common), 'lfs', 'objects')
    return _store[top]


def real(path):
    p = pointer(path)
    if p is None:
        return path
    oid, size = p
    obj = os.path.join(store(path), oid[:2], oid[2:4], oid)
    if not os.path.isfile(obj) or os.path.getsize(obj) != size:
        raise Missing('%s is a Git LFS pointer and its object is not in the store: git lfs fetch --include="%s"' % (
            path, path.replace(os.sep, '/')))
    return obj


if __name__ == '__main__':
    bad = 0
    for arg in sys.argv[1:]:
        try:
            r = real(arg)
            print('%s: %s' % (arg, 'the file itself' if r == arg else 'in the store, %d bytes' % os.path.getsize(r)))
        except Missing as e:
            print(e)
            bad += 1
    sys.exit(1 if bad else 0)
