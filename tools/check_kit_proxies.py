#!/usr/bin/env python3
"""Static + manifest lint forbidding baked peg mannequins, stand-in box fauna, and embedded/standalone
KratorFauna (`cls: 'life'`) inside settlement building kits (Check 1).

    python3 tools/check_kit_proxies.py                  # fail on any finding past tools/check_kit_proxies_baseline.json
    python3 tools/check_kit_proxies.py --list           # print every finding with file:line details
    python3 tools/check_kit_proxies.py --write-baseline # update baseline after shrinking findings
    python3 tools/check_kit_proxies.py <kitId ...>      # scan specific kit(s) directly (ignores baseline, exits 1 if any)

Rules enforced per registered settlement kit (`kit_pack.bundle(kid)[1]` + `kits/kits-manifest.json`):
  1. FIG_PROXY       `kdef('figB'|'figH')`, `kput('figB'|'figH')`, or `KIT.items.figB`/`figH` in kit sources.
  2. FOLK_HELPER     Baked citizen/guard/scale-figure helpers (`*Folk(`, `*Priest(`, `*Giant(`, `dsScaleFigures`,
                     `lbGuard`, `lbGuardRow`, `'scale-figures'`).
  3. BOX_FAUNA       Primitive box/ball stand-in animal builders (`*Animal(`, `*Beast(`, `*Herd(`, `*Yak(`,
                     `*Horse(`, `DFAUNA`) — excluding verified 2D/relief non-issues (`brrBeast`).
  4. FAUNA_BUNDLE    Settlement building kit bundling `kits/fauna` (`KratorFauna.build`, `saFauna`, `saMount`,
                     `saHerd`, `saDef`, `saHerdDef`, `cls: 'life'`, or `frag: 'kits/fauna'`).
  5. MANIFEST_LIFE   Any piece in `kits/kits-manifest.json` with `cls == 'life'`, `'life'` in `types`/`family`,
                     or `frag` referencing `kits/fauna`.
"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
if HERE not in sys.path:
    sys.path.insert(0, HERE)

import kit_pack
import ratchet

NAME = 'check_kit_proxies'

# Verified 1D non-issues (architectural carvings, 2D wall reliefs, armor-stand props, dried fish racks):
ALLOWED_HELPER_NAMES = {
    'brrBeast',      # 2D rock-cut wall relief motif in kits/beast-riders/src/56-br-rockcut-b.js
    'akGiant',       # ringed gas-giant planet emblem in kits/ash-nomads/src/40a-ak-ash.js
}

COMMENT_RE = re.compile(r'//[^\n]*|/\*[\s\S]*?\*/')
STRING_LIT_RE = re.compile(r"""'(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*"|`(?:\\.|[^`\\])*`""")

FIG_PROXY_RE = re.compile(
    r"""\bkdef\s*\(\s*['"]fig[BH]['"]|\bkput\s*\(\s*['"]fig[BH]['"]|\bKIT\.(?:items|defs)\.fig[BH]\b"""
)
FOLK_HELPER_RE = re.compile(
    r"""\b([a-z]{1,4}(?:Folk|Priest|Giant))\s*\(|\b(dsScaleFigures|lbGuardRow|lbGuard)\b|['"](scale-figures)['"]"""
)
BOX_FAUNA_RE = re.compile(
    r"""\b([a-z]{1,4}(?:Animal|Beast|Herd|Yak|Horse))\s*\(|\b(DFAUNA)\b"""
)
FAUNA_SRC_RE = re.compile(
    r"""\b(KratorFauna\.build|saFauna|saMount|saHerd|saDef|saHerdDef)\b|\bcls\s*:\s*['"]life['"]|\bfrag\s*:\s*['"]kits/fauna"""
)


def strip_js_comments(text):
    """Replace JS comments with spaces while preserving line numbers."""
    return COMMENT_RE.sub(lambda m: ''.join('\n' if ch == '\n' else ' ' for ch in m.group(0)), text)


def scan_text(rel_path, raw_text):
    """Scan a single JS source file -> list of (rule, line_no, token, snippet)."""
    clean = strip_js_comments(raw_text)
    raw_lines = raw_text.splitlines()
    hits = []
    for lineno, line in enumerate(clean.splitlines(), 1):
        if not line.strip():
            continue
        raw_snip = raw_lines[lineno - 1].strip()[:110] if lineno - 1 < len(raw_lines) else ''
        for m in FIG_PROXY_RE.finditer(line):
            hits.append(('FIG_PROXY', lineno, m.group(0).strip(), raw_snip))
        for m in FOLK_HELPER_RE.finditer(line):
            tok = m.group(1) or m.group(2) or m.group(3)
            if tok in ALLOWED_HELPER_NAMES:
                continue
            hits.append(('FOLK_HELPER', lineno, tok, raw_snip))
        for m in BOX_FAUNA_RE.finditer(STRING_LIT_RE.sub('""', line)):
            tok = m.group(1) or m.group(2)
            if tok in ALLOWED_HELPER_NAMES:
                continue
            hits.append(('BOX_FAUNA', lineno, tok, raw_snip))
        for m in FAUNA_SRC_RE.finditer(line):
            hits.append(('FAUNA_BUNDLE', lineno, m.group(0).strip(), raw_snip))
    return hits


def audit_kits(only_ids=None):
    findings = {}
    detail = {}
    file_cache = {}

    def add(key, msg):
        findings[key] = findings.get(key, 0) + 1
        detail.setdefault(key, []).append(msg)

    specs = [s for s in kit_pack.KITS if not only_ids or s['id'] in only_ids]
    for spec in specs:
        kid = spec['id']
        if spec.get('fauna'):
            add(f'{kid}: FAUNA_BUNDLE', f'kit_pack.py spec declares fauna={spec.get("fauna")!r}')
        _, srcs = kit_pack.bundle(kid)
        # Also include kit sheet files (e.g. 91z-ds-sheet.js) in the kit's own src/ folder if present
        extra_sheet_srcs = []
        if spec.get('dir'):
            sdir = os.path.join(ROOT, *spec['dir'].split('/'), 'src')
            if os.path.isdir(sdir):
                for fn in sorted(os.listdir(sdir)):
                    if fn.endswith('.js'):
                        rp = kit_pack.rel(os.path.join(sdir, fn))
                        if rp not in srcs:
                            extra_sheet_srcs.append(rp)
        for src_rel in list(srcs) + extra_sheet_srcs:
            if src_rel.startswith('kits/fauna/'):
                add(f'{kid}: FAUNA_BUNDLE', f'bundles {src_rel}')
                continue
            if not src_rel.endswith('.js'):
                continue
            if src_rel.startswith('core/'):
                continue
            if src_rel not in file_cache:
                abs_p = os.path.join(ROOT, *src_rel.split('/'))
                if not os.path.isfile(abs_p):
                    file_cache[src_rel] = []
                else:
                    with open(abs_p, encoding='utf-8', errors='replace') as fh:
                        file_cache[src_rel] = scan_text(src_rel, fh.read())
            for rule, lineno, tok, snip in file_cache[src_rel]:
                add(f'{kid}: {rule}', f'{src_rel}:{lineno}: {tok}  ({snip})')

    # Manifest-level check on kits/kits-manifest.json
    manifest_path = kit_pack.MANIFEST_OUT
    if os.path.isfile(manifest_path):
        with open(manifest_path, encoding='utf-8') as fh:
            mdoc = json.load(fh)
        for kid, kinfo in sorted((mdoc.get('kits') or {}).items()):
            if only_ids and kid not in only_ids:
                continue
            for pkey, pinfo in sorted((kinfo.get('pieces') or {}).items()):
                pcls = pinfo.get('cls')
                pfrag = str(pinfo.get('frag') or '')
                pfam = str(pinfo.get('family') or '')
                ptypes = [str(t) for t in (pinfo.get('types') or [])]
                if pcls == 'life' or 'kits/fauna' in pfrag or pfam == 'life' or 'life' in ptypes:
                    add(f'{kid}: MANIFEST_LIFE', f'{pkey}: cls={pcls!r} family={pfam!r} types={ptypes!r} frag={pfrag!r}')

    return findings, detail


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    flags = {a for a in argv if a.startswith('-')}
    kit_args = [a for a in argv if not a.startswith('-')]
    if kit_args:
        unknown = [k for k in kit_args if k not in kit_pack.KIT_BY_ID]
        if unknown:
            print('unknown kit id(s): ' + ', '.join(unknown), file=sys.stderr)
            return 2
        findings, detail = audit_kits(set(kit_args))
        for k in sorted(findings):
            print(f'FAIL  {k}  x{findings[k]}')
            for ln in detail.get(k, [])[:20]:
                print('    ' + ln)
        if not findings:
            print(f'{NAME}: PASS (0 proxy/fauna findings across {len(kit_args)} kit(s))')
            return 0
        print(f'{NAME}: {sum(findings.values())} finding(s) in {len(findings)} keys')
        return 1

    findings, detail = audit_kits(None)
    return ratchet.main(NAME, findings, list(flags), detail, what='proxy')


if __name__ == '__main__':
    sys.exit(main())
