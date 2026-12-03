"""Yusar avoidance speech, for names, as the owner revised it (core/simulation/PROPOSAL-NAMES.md section 3.3, "The Yusar"; the
tongues page, "The Yusar's speech": swapped compounds stuck, and wear down like any word).

The rules, in order:
 1. The name's halves are swapped: the last syllable goes first, the syllables before it follow (Jackson > son-jack,
    Elizabeth > beth-eliza, Christopher > pher-christo).
 2. Each half is worn to one closed syllable: the swapped-in first half is its onset, its vowel and its first closing consonant
    (field > fil, line > lin); the second half is cut short to its stressed syllable and the one consonant after it
    (eliza > liz, caro > kar, summer > sum, holly > hol, frank > fran). A one-syllable name is worn the same way (Jack > Jak).
 3. Sounds: th > t (Beth > bet, Smith > smit); ch, sh, j as written; uh > o before a nasal (son), e elsewhere (beth > bet), u when
    stressed (summer > sum); -er > er (pher > fer); ee > i, oo > u, ay > e, the i of line > i (Linkar), o of go > o; ng > n before
    k or g (frank > fran).
 4. An h after a nasal or a liquid inside the name is lost (son-harri > Sonar); after a stop it stays (Wudhol, Brukhol).
 5. A form that holds a command word whole (go, stop, open, up, down, yes, no, on, off, start, run, halt, lock, shut) as itself or
    as either half is dropped (wear returns ''), since a Listener might act on it.
The handles stay hand-made (the record's handle list).

Not reproduced (demo): Sunrob (Robinson: rule 3 gives son, as Sonjak and Sonar: Sonrob); Watbrij (Bridgewater: the halves are its
two words, bridge | water, where rule 1 cuts before the last syllable: water's -ter; the rules give Terbrij).
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import syl, tokens  # noqa: E402

ID = 'yusar'
CMD = ('go', 'stop', 'open', 'up', 'down', 'yes', 'no', 'on', 'off', 'start', 'run', 'halt', 'lock', 'shut')
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'e', 'ai': 'i', 'oi': 'oi', 'au': 'au',
     'ou': 'o', 'ea': 'e', 'oo': 'o', 'O': 'o', 'Ur': 'er', 'R': 'er'}
C = {'T': 't', 'D': 'd', 'S': 'sh', 'C': 'ch', 'J': 'j', 'Z': 'zh', 'N': 'ng'}


def cut(toks, start):
    """onset + vowel + the next one consonant, from the syllable whose tokens begin at index start"""
    out, i, seen = [], start, False
    while i < len(toks):
        k, v, _, st = toks[i]
        nxt = toks[i + 1][1] if i + 1 < len(toks) else None
        if k == 'V':
            if seen:
                break
            seen = True
            if v == 'U':
                out.append('u' if st else ('o' if nxt in ('n', 'm', 'N') else 'e'))
            else:
                out.append(V[v])
        else:
            if v == 'N' and nxt in ('k', 'g'):
                out.append('n')
            else:
                out.append(C.get(v, v))
            if seen:
                break
        i += 1
    return ''.join(out)


def wear(r):
    toks = tokens(r)
    sy = syl(r)
    if len(sy) == 1:
        a, b = cut(toks, 0), ''
    else:
        last = len(sy) - 1
        a = cut(toks, next(i for i, t in enumerate(toks) if t[2] == last))
        st = next((j for j in range(last) if sy[j][1]), 0)
        b = cut([t for t in toks if t[2] < last], next(i for i, t in enumerate(toks) if t[2] == st))
    if a in CMD or b in CMD or a + b in CMD:
        return ''
    if b.startswith('h') and a[-1:] in ('n', 'm', 'l', 'r'):
        b = b[1:]
    return a + b


VARIANTS = {}
CANON = {}

TABLE = [
    ("i.'li.zU.bUT", 'betliz', 'Elizabeth, demo (Bethliza, worn)'), ('Jak.sUn', 'sonjak', 'Jackson, demo'),
    ('kris.tU.fR', 'ferkris', 'Christopher, demo (Pherchristo, worn)'), ('mea.ri.an', 'anmer', 'Maryanne, demo'),
    ('fraNk.lin', 'linfran', 'Franklin, demo'), ('ka.rU.lain', 'linkar', 'Caroline, demo'), ('ha.ri.sUn', 'sonar', 'Harrison, demo'),
    ('blak.smiT', 'smitblak', 'Blacksmith, demo'), ('sU.mR.fiild', 'filsum', 'Summerfield, demo'), ('ho.li.wud', 'wudhol', 'Hollywood, demo'),
    ('houl.bruk', 'brukhol', 'Holbrook, demo'), ('griin.hil', 'hilgrin', 'Greenhill, demo'), ('Jak', 'jak', 'Jack, one syllable'),
    ('nou.U', '', 'Noah: e-no, its half no a command word, dropped'), ('sai.mUn', 'monsi', 'Simon: no consonant left after si-, the m went with the swapped half'),
]

OUTPUTS = [{'culture': 'yusar', 'slot': 'kin', 'source': 'given'},
           {'culture': 'yusar', 'slot': 'sur', 'source': 'surnames'}]
