"""Dalab: the low tongue (the creole everyone speaks) and the high tongue (the priests' English) (lore/tongues-of-krator.html, the
Dalab tab, "How the low tongue drifted" and "Towns"; core/simulation/PROPOSAL-NAMES.md section 3.2).

The low tongue (wear(r)), in order:
  1. th: t, d (thing > ting, this > dis); between vowels doubled, as creoles say bredda (Heather > Edda).
  2. h lost (harvest > arves, Reedholm > Riidom), except at the start of a word of one syllable (hand > han: the owner, 2026-11-30).
  3. s before a stop at the start of a word lost (stone > ton, star > tar, sky > kai).
  4. sh is s after a vowel or before a consonant (Ashfold > Asfol, fisher > fisa); at the start it stays (ship).
  5. v between vowels > b (haven > eben, river > riba, Oliver > Oliba).
  6. r goes before a consonant (Cornwell > Konwel); a final -r or -er is -a (fire > faya, water > wata), and a final -or (war) is
     -a with the vowel (wa). After the long a the r is written, as English spells that vowel (star > tar, harvest > arves).
  7. A final cluster ending in a stop loses the stop (gold > gol, plant > plan, harvest > arves); ng before k is n and keeps it (Frank).
  Vowels: stressed uh is u (sun), unstressed uh is e when a consonant closes its syllable (haven > eben) and a when it is open
  (the > da); ei > e (make > mek, haven > eben) but ai at the end of a word (May > Mai); ou > o (gold > gol, Oakhaven > Okeben);
  north oo > o; father aa > a; law O > a (water > wata); bird Ur > o; ii stays long (Piita, Riidom) but is i at the end (we > wi);
  ai before a vowel is ay (fire > faya); where ea > e.

The high tongue (VARIANTS 'high_m', 'high_f'): our English held in place by the God, so a priest's given name is the Ancient name
itself, spelled as English. wear(r, high='m' | 'f') reads that spelling back from tools/names/source/given.tsv by respelling and sex
(the sex parts Francis from Frances). CANON is not used for it, because build.py applies CANON to every output, the low tongue's too.

Not reproduced:
  Teben (Steven): the rules make Tiiben; ii stays long (Piita, Riidom, priisdem), and the demo's e is not a sound change.
  Tamas (Thomas): the rules make Tomas; the lot vowel stays o (the page's Dagod).
  Arri (Harry): the rules make Ari; the rr is the English spelling.
  Grees (Grace): the rules make Gres; ei > e before a consonant on the page (mek, mistek, eben).
  Grinmach (Greenmarch, the page's towns): the rules make Griinmarch; ii stays long elsewhere on the same page (Riidom, priisdem),
  and the page writes the long a ar in tar and arves.
  han (hand, the page's final clusters): the rules make an; the page loses h on the next row (harvest > arves), and the demo does
  (Arri, Edda), so the h of han is taken as a slip.
  Dakaapenta, Dagaad, Damoundman, Datrada (the demo's da- trades): the rules make Dakapenta, Dagad, Damaunman, Datreda; the demo keeps
  aa long, a final cluster and an ei > a that the page's rules (tar, Asfol, mek) do not.
  Priya (the demo's hgiven): not in the source's names.

Decided here, for the owner: the long a is written ar (the page has tar and arves, but Grinmach); th between vowels doubles (from Edda); ei is ai at the end of a word (from Mai: the page has only ei before
a consonant); sh > s after a vowel but not at the start (the page has Asfol and ship); unstressed uh splits e / a by the syllable.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens, given, syl  # noqa: E402

ID = 'dalab'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'aa': 'a', 'ii': 'ii', 'uu': 'uu', 'ei': 'e', 'ai': 'ai', 'oi': 'oi',
     'au': 'au', 'ou': 'o', 'ea': 'e', 'oo': 'o', 'O': 'a', 'Ur': 'o', 'R': 'a'}
C = {'T': 't', 'D': 'd', 'S': 'sh', 'Z': 'j', 'C': 'ch', 'J': 'j', 'N': 'ng'}
STOPS = set('ptkbdg')

_HIGH = {}
for _n, _s, _r in given():
    _HIGH.setdefault((_r, _s), _n.lower())


def wear(r, high=None):
    if high:
        return _HIGH.get((r, high), '')
    toks = tokens(r)
    n = len(toks)
    out = []
    for i, (k, v, si, st) in enumerate(toks):
        prev = toks[i - 1] if i else None
        nxt = toks[i + 1] if i + 1 < n else None
        nxt2 = toks[i + 2] if i + 2 < n else None
        last = i == n - 1
        if k == 'V':
            if v == 'U':
                if st:
                    s = 'u'
                else:
                    closed = nxt and nxt[0] == 'C' and nxt[2] == si
                    s = 'e' if closed else 'a'
            elif v == 'ei' and last:
                s = 'ai'                                         # May > Mai
            elif v == 'ii' and last:
                s = 'i'                                          # we > wi
            elif v == 'oo' and nxt and nxt[1] == 'r' and i + 2 == n:
                s = 'a'                                          # war > wa
            else:
                s = V[v]
            if v == 'ai' and nxt and nxt[0] == 'V':
                s = 'ay'                                         # fire > faya
            out.append(s)
            continue
        if v == 'h':
            if i == 0 and len(syl(r)) == 1:
                out.append('h'); continue                        # the owner, 2026-11-30: a word of one syllable keeps its h (hand > han)
            continue
        if v == 's' and i == 0 and nxt and nxt[0] == 'C' and nxt[1] in 'ptk':
            continue                                             # stone > ton
        if v == 'r' and prev and prev[0] == 'V' and prev[1] == 'aa':
            out.append('r'); continue                            # star > tar: the long a written ar
        if v == 'r' and prev and prev[0] == 'V' and not (nxt and nxt[0] == 'V'):
            continue                                             # r lost after a vowel (war's a is the vowel's)
        if v in 'TD':
            s = C[v]
            if prev and prev[0] == 'V' and nxt and nxt[0] == 'V':
                s = s * 2                                        # Heather > Edda
            out.append(s)
            continue
        if v == 'S' and i > 0 and ((prev and prev[0] == 'V') or (nxt and nxt[0] == 'C')):
            out.append('s'); continue                            # Ashfold > Asfol
        if v == 'N' and nxt and nxt[0] == 'C' and nxt[1] in 'kg':
            out.append('n'); continue                            # Frank
        if v == 'v' and prev and prev[0] == 'V' and nxt and nxt[0] == 'V':
            out.append('b'); continue                            # haven > eben
        out.append(C.get(v, v))
    # a final cluster ending in a stop loses the stop
    if len(out) > 2 and out[-1] in STOPS and out[-2][-1] not in 'aeiouyr' and not (out[-2] == 'n' and out[-1] in 'kg'):
        out = out[:-1]
    return ''.join(out)


VARIANTS = {'high_m': {'high': 'm'}, 'high_f': {'high': 'f'}}

CANON = {}

TABLE = [
    ('hand', 'han', 'hand, page: a word of one syllable keeps its h (the owner, 2026-11-30)'),
    ('TiN', 'ting', 'thing, the page'), ('Dis', 'dis', 'this, the page'), ('Dem', 'dem', 'them, the page'),
    ('stoun', 'ton', 'stone, the page (written tone there, the English spelling; Tonbruk in the towns)'),
    ('staar', 'tar', 'star, the page'), ('skai', 'kai', 'sky, the page'), ('gould', 'gol', 'gold, the page'),
    ('plant', 'plan', 'plant, the page'), ('haar.vUst', 'arves', 'harvest, the page'), ('hei.vUn', 'eben', 'haven, the page'),
    ('ri.vR', 'riba', 'river, the page'), ('fai.R', 'faya', 'fire, the page'), ('wO.tR', 'wata', 'water, the page'),
    ("DU.'lab", 'dalab', 'the lab, the page'), ("DU.'raanC", 'daranch', 'the ranch, the page'), ("DU.'god", 'dagod', 'the god, the page'),
    ('aS.fould', 'asfol', 'Ashfold, the page'), ('riid.houm', 'riidom', 'Reedholm, the page (holm said houm)'),
    ('ouk.hei.vUn', 'okeben', 'Oakhaven, the page'), ('koorn.wel', 'konwel', 'Cornwell, the page'), ('stoun.bruk', 'tonbruk', 'Stonebrook, the page'),
    ('woor', 'wa', 'war, the overview'), ('sUn', 'sun', 'sun, the overview'), ('Sip', 'ship', 'ship, the overview'),
    ('meik', 'mek', 'make, the page: Mek no mistekdem'), ('mis.\'teik', 'mistek', 'mistake, the page'), ('wii', 'wi', 'we, the page'),
    ('pii.tR', 'piita', 'Peter, the demo'), ('o.li.vR', 'oliba', 'Oliver, the demo'), ('vik.tR', 'vikta', 'Victor, the demo'),
    ('es.tR', 'esta', 'Esther, the demo'), ('he.DR', 'edda', 'Heather, the demo'), ('rou.zi', 'rozi', 'Rosie, the demo'),
    ('mei', 'mai', 'May, the demo'), ('li.li', 'lili', 'Lily, the demo'),
    ("DU.'smiT", 'dasmit', 'the smith, the demo'), ("DU.'fi.SR", 'dafisa', 'the fisher, the demo'),
    ('maar.grit', 'margaret', 'Margaret in the high tongue, the demo', {'high': 'f'}), ('to.mUs', 'thomas', 'Thomas, high, the demo', {'high': 'm'}),
    ('ou.in', 'owen', 'Owen, high, the demo', {'high': 'm'}), ('ruuT', 'ruth', 'Ruth, high, the demo', {'high': 'f'}),
]

OUTPUTS = [{'culture': 'dalab', 'slot': 'low', 'source': 'given'},
           {'culture': 'dalab', 'slot': 'hgiven', 'source': 'given', 'sex': 'm', 'variant': 'high_m'},
           {'culture': 'dalab', 'slot': 'hgiven', 'source': 'given', 'sex': 'f', 'variant': 'high_f'}]
