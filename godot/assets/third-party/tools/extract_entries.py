"""Extract named entries from a zip into a folder, flat (by base name). Only the entries named; nothing else is touched.

    python -I extract_entries.py <zip> <out-dir> <entry> [<entry> ...]

An entry ending in '*' takes every entry with that prefix. Run with python -I: the zip is untrusted data.
"""
import os
import posixpath
import sys
import zipfile


def main():
    z = zipfile.ZipFile(sys.argv[1])
    out = sys.argv[2]
    os.makedirs(out, exist_ok=True)
    names = z.namelist()
    n = 0
    for want in sys.argv[3:]:
        hits = [x for x in names if (x.startswith(want[:-1]) if want.endswith('*') else x == want) and not x.endswith('/')]
        if not hits:
            raise SystemExit('not in zip: ' + want)
        for h in hits:
            base = posixpath.basename(h)
            if not base or base in ('.', '..') or '\\' in base or ':' in base:
                raise SystemExit('refusing ' + h)
            with z.open(h) as fi, open(os.path.join(out, base), 'wb') as fo:
                fo.write(fi.read())
            n += 1
    print(n, 'files into', out)


if __name__ == '__main__':
    main()
