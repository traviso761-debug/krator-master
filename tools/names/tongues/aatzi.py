"""Ki-Aatzi, the tongue of the Arch Tribes (Ba-Aatzi). The owner, 2026-12-13: the tribes' tongue is "a dialect influenced by" New
Caledonian, African and Central American speech, and replaces Tok Asi (the Papua New Guinea road approved 2026-12-04,
core/names/PROPOSAL-HILL-ARCH.md section 1). lore/tongues-of-krator.html, the Arch Tribes tab, has the rules and the names.

The tribes are the heirs of Arcoforte's first land-dwellers, in the rainforest, river and lake country of the peninsula. Their English was
worn by three families' sounds, none a real word list: the Kanak tongues (breathed hm hn hl; tr and dr one curled sound), the Bantu
tongues, Xhosa above all (clicks, which the tribes share with the Fleet-born, their kin from Arcoforte; r and l one sound; b d g with a hum
before them; a vowel after a final hiss; class prefixes; the owner, 2026-12-13: "more xhosa than bantu - they share click sounds with the
fleetborn"), and the Maya tongues (tz; long vowels written double; a final stop closed by a catch, written '). In order:
  0. Clicks at the start of a word, written ! in both the tribes' and the Fleet-born's tongue (the owner, 2026-12-13: "use the ! to
     denote clicks in both tongues for less confusion"): th > the click off the teeth (thunder > !anda); cl, kl, gl > the click off the
     side of the tongue (clan > !an); qu, kw > the click off the palate (queen > !iin). Which click it is follows the old sound and is not
     written.
  1. f > p, v > b, th > t / d, sh kept, ch > tz, j > ch, z zh > s, ng > n; h, y, w kept.
  2. Vowels: cup and schwa > a, the unstressed -er > a, ei > e, ou > o, ur > e, ea > e; aa ii uu oo stay long, written double.
  3. An r after a vowel, before a consonant or at the end, is lost (dark > daak'); any other r is l, except in tr and dr (river > limba).
  4. s before m, n, l at the start is breathed: hm, hn, hl (snake > hnek', smoke > hmok').
  5. b, d, g at the start of a word or between vowels take a hum: mb, nd, ng (black > mbalak', gold > ngol, river > limba); not d in dr.
  6. At the end: b d g > p t k, and a final p, t, k is ejective (pig > pik'); the d of nd, ld falls (hand > han); a final s, x, tz, ch
     takes -i (Thomas > Tomasi, church > tzetzi).
  7. A cluster breaks with the next vowel (an echo vowel); s before a consonant at the start takes i (stone > siton). Not broken: tr, dr,
     hm hn hl, a nasal before a stop, a consonant before y or w.
Spelling: ng is always the hummed g (ngol), never the ng of sing, which rule 1 made n. ! is a click; tz is the ts of cats.
A name opening on a click capitalises the letter after it (!Eodoa). Search keys drop the ! (the record's typed map).
Names: a given name, the father's given name, and the clan, ba- and its word (Ba-Siton, the stone clan; ba- is the class of peoples, as
in Bantu tongues); others give an epithet, mu- and its word (Mu-Sitron, the strong one; mu- is one person). The people are Ba-Aatzi
(Arch: aarch > aatz > aatzi), one of them Mu-Aatzi, their tongue Ki-Aatzi (ki- is things and tongues). A chief adds Tziip' (chief).
Typed without the catch: pik' is found as pik.

Not reproduced: none.
"""
ID = 'aatzi'

import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a', 'aa': 'aa', 'ii': 'ii', 'uu': 'uu', 'ei': 'e', 'ai': 'ai',
     'oi': 'oi', 'au': 'au', 'ou': 'o', 'ea': 'e', 'oo': 'oo', 'O': 'o', 'Ur': 'e', 'R': 'a'}
C = {'f': 'p', 'v': 'b', 'T': 't', 'D': 'd', 'S': 'sh', 'C': 'tz', 'J': 'ch', 'Z': 's', 'z': 's', 'N': 'n'}
HUM = {'b': 'mb', 'd': 'nd', 'g': 'ng'}
NASAL = ('m', 'n', 'mb', 'nd', 'ng')
STOP = ('p', 't', 'k', 'b', 'd', 'g')


def wear(r, **opt):
    raw = [[k, v] for k, v, _, _ in tokens(r)]
    # 0. clicks at the start of a word
    click = None
    if len(raw) > 1 and raw[0] == ['C', 'T']:
        click, raw = '!', raw[1:]
    elif len(raw) > 2 and raw[0][1] in ('k', 'g') and raw[1] == ['C', 'l']:
        click, raw = '!', raw[2:]
    elif len(raw) > 2 and raw[0][1] == 'k' and raw[1] == ['C', 'w']:
        click, raw = '!', raw[2:]
    seq = [['V' if k == 'V' else 'C', V[v] if k == 'V' else C.get(v, v)] for k, v in raw]
    if click:
        seq.insert(0, ['K', click])
    # 3a. r after a vowel, before a consonant or at the end, is lost
    out = []
    for i, (k, v) in enumerate(seq):
        nxt = seq[i + 1] if i + 1 < len(seq) else None
        if k == 'C' and v == 'r' and out and out[-1][0] == 'V' and (nxt is None or nxt[0] == 'C'):
            continue
        out.append([k, v])
    seq = out
    # 3b. any other r is l, except after t or d
    for i, (k, v) in enumerate(seq):
        if k == 'C' and v == 'r' and not (i > 0 and seq[i - 1][1] in ('t', 'd')):
            seq[i][1] = 'l'
    # 4. s before m, n, l at the start is breathed
    if len(seq) > 1 and seq[0] == ['C', 's'] and seq[1][0] == 'C' and seq[1][1] in ('m', 'n', 'l'):
        seq[0][1] = 'h'
    # 6a. the end: nd, ld lose the d; b d g unvoice; a final stop is ejective; a final hiss takes -i
    end = ''
    if len(seq) > 1 and seq[-1][0] == 'C':
        if seq[-1][1] == 'd' and seq[-2][1] in ('n', 'l'):
            seq.pop()
        if seq[-1][0] == 'C' and seq[-1][1] in STOP:
            seq[-1][1] = {'b': 'p', 'd': 't', 'g': 'k'}.get(seq[-1][1], seq[-1][1])
            end = "'"
        elif seq[-1][0] == 'C' and seq[-1][1] in ('s', 'sh', 'tz', 'ch', 'h'):
            seq.append(['V', 'i'])
    # 5. b, d, g at the start or between vowels take a hum (not d in dr)
    for i in range(len(seq)):
        k, v = seq[i]
        if k != 'C' or v not in HUM:
            continue
        nxt = seq[i + 1] if i + 1 < len(seq) else None
        if v == 'd' and nxt and nxt[1] == 'r':
            continue
        if i == 0 and nxt is not None:
            seq[i][1] = HUM[v]
        elif 0 < i < len(seq) - 1 and seq[i - 1][0] == 'V' and nxt[0] == 'V':
            seq[i][1] = HUM[v]
    # 7. clusters
    res = []
    for i, (k, v) in enumerate(seq):
        res.append(v)
        if k != 'C' or i + 1 >= len(seq) or seq[i + 1][0] != 'C':
            continue
        n = seq[i + 1][1]
        if (v in ('t', 'd') and n == 'r') or (i == 0 and v == 'h') or n in ('y', 'w') or v in ('l',):
            continue
        if v in NASAL and n in STOP + ('tz', 'ch', 's'):
            continue
        if v in ('m', 'n') and n in ('m', 'n'):
            continue
        if v == 's' and i == 0:
            res.append('i')
        else:
            res.append(next((x[1] for x in seq[i + 1:] if x[0] == 'V'), 'a')[0])
    w = ''.join(res) + end
    for a, b in (('nn', 'n'), ('mm', 'm'), ('ll', 'l'), ('ss', 's'), ('tt', 't'), ('pp', 'p'), ('kk', 'k'), ('ndnd', 'nd')):
        w = w.replace(a, b)
    return w


def capx(form):
    """capitalised, the letter after a click too (!Eodoa)"""
    return '!' + form[1:2].upper() + form[2:] if form.startswith('!') else form[:1].upper() + form[1:]


def ba(form):
    """a clan: ba- and the word; a word worn to two letters names no clan"""
    return 'ba-' + capx(form) if len(form.replace("'", '').replace('!', '')) > 2 else ''


def mu(form):
    """an epithet: mu-, the one who is"""
    return 'mu-' + capx(form)


TABLE = [
    ('fai.R', 'paia', 'fire: f > p, the -er > a'), ('Sip', "ship'", 'ship: a final p ejective'),
    ('TUn.dR', '!anda', 'thunder: th at the start is the click off the teeth'), ('klan', '!an', 'clan: cl is the click off the side'),
    ('kwiin', '!iin', 'queen: qu is the click off the palate'), ('klaud', "!aut'", 'cloud: the side click'),
    ('glas', '!asi', 'glass: gl is the side click too'), ('Trii', '!lii', 'three: the click, then r > l, ii long'),
    ('CUrC', 'tzetzi', 'church: ch > tz, r lost, a final tz takes -i'), ('pii.tR', 'piita', 'Peter: ii kept long'),
    ('to.mUs', 'tomasi', 'Thomas: th > t, a final s takes -i'), ('ri.vR', 'limba', 'river: r > l, v > b > mb between vowels'),
    ('red', "let'", 'red: r > l, d > t, ejective'), ('pig', "pik'", 'pig'), ('blak', "mbalak'", 'black: b at the start hums, echo vowel'),
    ('gould', 'ngol', 'gold: g at the start hums, ld > l'), ('stoun', 'siton', 'stone: s + stop at the start takes i'),
    ('sneik', "hnek'", 'snake: sn > hn'), ('smouk', "hmok'", 'smoke: sm > hm'), ('sliip', "hliip'", 'sleep: sl > hl'),
    ('trii', 'trii', 'tree: tr is one sound'), ('drUm', 'dram', 'drum: dr is one sound, d not hummed'),
    ('daark', "ndaak'", 'dark: r lost, d hums'), ('hand', 'han', 'hand: nd > n at the end'), ('ii.gUl', 'iingal', 'eagle: g > ng, ii long'),
    ('stroN', 'sitron', 'strong: s + t takes i, tr holds, ng > n'), ('kU.nuu', 'kanuu', 'canoe: uu long'), ('aarC', 'aatzi', 'arch: the people Ba-Aatzi'),
    ('Ciif', "tziip'", 'chief: the title Tziip\''), ('dan.yUl', 'ndanyal', 'Daniel'), ('JoorJ', 'choochi', 'George: j > ch, a final ch takes -i'),
    ('fran.sis', 'palansisi', 'Francis'), ('mei.bUl', 'membal', 'Mabel: b between vowels hums'), ('fiS', 'pishi', 'fish: a final sh takes -i'),
]

CANON = {}

OUTPUTS = [{'culture': 'archtribes', 'slot': 'given', 'source': 'given', 'post': capx},
           {'culture': 'archtribes', 'slot': 'clan', 'source': 'words', 'kinds': ['beast', 'earth', 'water', 'plant', 'sky'], 'post': ba},
           {'culture': 'archtribes', 'slot': 'epithet', 'source': 'words', 'kinds': ['quality', 'colour'], 'post': mu}]
