"""Wire the culture records (core/names/3x-names-*.js) to the generated lists: every list a 20-gen-<culture>.js file provides becomes
    slot: KNAMES.gen('<culture>', '<slot>', [ ...the hand entries... ])
so the hand entries (canon and checked forms) come first and the generated ones follow. Idempotent: a list already wired is left alone.

    python3 tools/names/wire.py            wire, and report the generated lists no record has a place for
"""
import glob, json, os, re, sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))


def gen_slots():
    out = {}
    for p in glob.glob(os.path.join(ROOT, 'core', 'names', '20-gen-*.js')):
        s = open(p, encoding='utf-8').read()
        m = re.search(r'KNAMES\.GEN\[("[^"]+")\] = \{', s)
        c = json.loads(m.group(1))
        out[c] = re.findall(r'^  ([a-z]+): \[', s, re.M)
    return out


def match_close(s, i):
    """the index after the bracket that closes the one at s[i], skipping quoted strings"""
    depth, q = 0, None
    while i < len(s):
        ch = s[i]
        if q:
            if ch == '\\':
                i += 2; continue
            if ch == q:
                q = None
        elif ch in '\'"':
            q = ch
        elif ch in '[(':
            depth += 1
        elif ch in '])':
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1
    raise ValueError('unclosed')


def wire():
    slots, missing = gen_slots(), []
    files = sorted(glob.glob(os.path.join(ROOT, 'core', 'names', '3*-names-*.js')))
    texts = {p: open(p, encoding='utf-8').read() for p in files}
    for c, ss in sorted(slots.items()):
        p = next((p for p, s in texts.items() if "KNAMES.def({ id: '%s'" % c in s), None)
        if not p:
            missing.append('%s (no record)' % c); continue
        s = texts[p]
        a = s.index("KNAMES.def({ id: '%s'" % c)
        b = s.find('KNAMES.def({ id: ', a + 10); b = len(s) if b < 0 else b
        seg = s[a:b]
        for slot in ss:
            m = re.search(r'\n(\s+)%s: ' % slot, seg)
            if not m:
                missing.append('%s.%s (no list in the record)' % (c, slot)); continue
            j = m.end()
            if seg.startswith('KNAMES.gen(', j):
                continue
            if seg[j] == '[':
                k = match_close(seg, j)
            else:   # an expression (republic's list .concat(...)): up to the comma or brace that ends it at this depth
                k, depth, q = j, 0, None
                while k < len(seg):
                    ch = seg[k]
                    if q:
                        if ch == q: q = None
                    elif ch in '\'"': q = ch
                    elif ch in '[({': depth += 1
                    elif ch in '])}':
                        if depth == 0: break
                        depth -= 1
                    elif ch == ',' and depth == 0: break
                    k += 1
            seg = seg[:j] + "KNAMES.gen('%s', '%s', %s)" % (c, slot, seg[j:k]) + seg[k:]
        texts[p] = s[:a] + seg + s[b:]
    for p, s in texts.items():
        with open(p, 'w', encoding='utf-8', newline='\n') as f:
            f.write(s)
    return missing


if __name__ == '__main__':
    miss = wire()
    for m in miss:
        print('not wired:', m)
    print('wired; %d generated lists without a place' % len(miss))
