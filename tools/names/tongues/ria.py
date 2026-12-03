"""Low-Ria (Riwa-Toka, the Western Dynasty) and High-Ria (Liwa-Toga, the Eastern Dynasty): one river English, two dynastic tongues
(core/simulation/PROPOSAL-NAMES.md section 3.5, scoped; the demo records in core/names/32-names-cultures-thin.js). The same name comes
out as its cognate pair: Pīta / Kwīda (Peter), Māła / Wāhla (Martha). VARIANTS 'low' (the default) and 'high'.

The shared rules, in order:
  1. r after a vowel is lost before a consonant (Martha > Māła, bird > Bāda); a final -nd loses its d (wind > Wīną).
  2. A cluster inside a syllable (fl-, fr-, kl-, sn-, sw-, a coda -ks) is broken by an epenthetic u (Flora > Fulōra, clan > Kulāną),
     i between s and n t d l (snake > Sinēka); a nasal before a stop (mp, nt, ng-k) and a consonant before y stay together. Consonants
     across a syllable boundary stay (Edgar > Ēdga).
  3. Vowels. Stressed: a e o and every long vowel long (ā ē ō ī ū), ei > ē, ea > ā, ou oo O > ō, au > ū (crown > kwalūna), the cup
     vowel and the bird vowel > ā; stressed i and u (and ai, which falls to i) stay short in an open syllable (Billy > Bili, Simon >
     Simą) and are long in a closed one (wind > Wīną). Unstressed: everything short, the schwa and -er > a (Peter > Pīta).
  4. ng before a consonant becomes a nasal vowel in Low-Ria (Frank > Furąka), plain an in High-Ria (Hwalanka).
  5. A vowel before another vowel takes a glide: y after i e, w after u o (Bryan > Buriyą, Noah > Nōwa).
  6. A final consonant takes -a (Robert > Rōbata). A final n: after a stressed vowel it is -ną in Low-Ria (clan > Kulāną), after an
     unstressed one it is lost into a nasal vowel (Simon > Simą); High-Ria says both -na (Siwana, Kwalāna).
Low-Ria keeps p b m f and r; th > ł, ch j > č, v > w (canon Rīwa, river), sh zh z > s, h kept.
High-Ria, the regular differences read off the kit's canon pairs: p > kw, b > gw, mp mb > kw (āmpala / ākwala), m > w (malewa / walewa),
f > hw, v > w, r > l (Rīwa / Līwa), th > hl, ch j > ts (bāča / gwātsa), h > kh (Hāna / Khāna); the epenthetic vowel after a labial is a and
after k g it is wa (canon Fulōtį / Hwalōdi, kulūną / kwalūna); t and k between vowels > d and g (Wāta / Wāda, Tōka / Tōga).

Not reproduced (the rules make another form; the record keeps the hand form):
  Siwona (Simon, High): the regular High form is Siwana (Low Simą: the schwa is a everywhere else, as in Lōgwada, Hwalōla).
  Hwulanka (Frank, High): the canon pairs give hwa- for Low fu- (Fulōtį / Hwalōdi), so Hwalanka.
  Ani-Sinēka (Serpent, High): t and k go d and g between vowels in High-Ria (Tōka / Tōga), so Sinēga.
  Bēra (bear, Low; High Gwēla): the vowel of bear is the vowel of Mary, which Māri / Wāli make ā (Bāra / Gwāla).
  Āmpala / Ākwala (amber) and kulūną (crown, Low): canon kit words with an l the English does not have; High kwalūna is reproduced.
  Rīwa (river): canon, but stressed i in an open syllable stays short (Bili, Simą), so Riwa.
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens, syl  # noqa: E402

ID = 'ria'
SV = {'a': 'ā', 'e': 'ē', 'o': 'ō', 'i': 'i', 'u': 'u', 'U': 'ā', 'aa': 'ā', 'ii': 'ī', 'uu': 'ū', 'ei': 'ē', 'ai': 'i', 'oi': 'ōi',
      'au': 'ū', 'ou': 'ō', 'ea': 'ā', 'oo': 'ō', 'O': 'ō', 'Ur': 'ā', 'R': 'a'}
UV = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'e', 'ai': 'i', 'oi': 'oi',
      'au': 'u', 'ou': 'o', 'ea': 'a', 'oo': 'o', 'O': 'o', 'Ur': 'a', 'R': 'a'}
SHORT = {'ā': 'a', 'ē': 'e', 'ī': 'i', 'ō': 'o', 'ū': 'u'}
NASAL = {'a': 'ą', 'e': 'ę', 'i': 'į', 'o': 'ǫ', 'u': 'ų'}
LOW = {'T': 'ł', 'D': 'ł', 'C': 'č', 'J': 'č', 'S': 's', 'Z': 's', 'z': 's', 'v': 'w', 'N': 'n'}
HIGH = {'p': 'kw', 'b': 'gw', 'm': 'w', 'f': 'hw', 'v': 'w', 'r': 'l', 'T': 'hl', 'D': 'hl', 'C': 'ts', 'J': 'ts', 'S': 's', 'Z': 's',
        'z': 's', 'h': 'kh', 'N': 'n'}
VOW = 'aeiouāēīōūąęįǫų'


def _segments(r):
    toks = tokens(r)
    closed = {}
    for si in range(len(syl(r))):
        st = [t for t in toks if t[2] == si]
        closed[si] = bool(st) and st[-1][0] == 'C'
    t1 = []
    for i, t in enumerate(toks):
        if t[0] == 'C' and t[1] == 'r' and i > 0 and toks[i - 1][0] == 'V' and i + 1 < len(toks) and toks[i + 1][0] == 'C':
            continue                                              # r lost before a consonant
        t1.append(t)
    if len(t1) > 1 and t1[-1][:2] == ('C', 'd') and t1[-2][1] in 'nN':
        t1 = t1[:-1]                                              # wind > win
    segs = []
    for i, (k, v, si, st) in enumerate(t1):
        if k == 'V':
            if st and v in ('i', 'u', 'ai') and closed[si]:
                out = 'ū' if v == 'u' else 'ī'
            else:
                out = SV[v] if st else UV[v]
            segs.append({'k': 'V', 'v': out, 'st': st})
            continue
        prev = t1[i - 1] if i else None
        nxt = t1[i + 1] if i + 1 < len(t1) else None
        if v == 'N' and nxt and nxt[0] == 'C' and segs and segs[-1]['k'] == 'V':
            segs[-1]['nasal'] = True                              # Frank > Furąka
            continue
        if prev and prev[0] == 'C' and prev[2] == si and v != 'y' and not (prev[1] in 'mnN' and v in 'ptkbdg'):
            segs.append({'k': 'E', 'v': '', 'st': st})            # fl- > ful-
        segs.append({'k': 'C', 'v': v, 'st': st})
    return segs


def wear(r, high=False):
    segs = _segments(r)
    out = []
    for i, s in enumerate(segs):
        prev = segs[i - 1] if i else None
        nxt = segs[i + 1] if i + 1 < len(segs) else None
        if s['k'] == 'V':
            txt = s['v']
            if s.get('nasal'):
                base = SHORT.get(txt[0], txt[0])
                txt = base + 'n' if high else NASAL.get(base, base + 'n')
            if out and out[-1] and out[-1][-1] in VOW:
                out.append('y' if out[-1][-1] in 'iīeēįę' else ('w' if out[-1][-1] in 'uūoōųǫ' else ''))
            out.append(txt)
        elif s['k'] == 'E':
            pc = prev['v'] if prev else ''
            nc = nxt['v'] if nxt else ''
            if high and pc in 'pbf':
                out.append('a')
            elif high and pc in 'kg':
                out.append('wa')
            else:
                out.append('i' if pc == 's' and nc in 'ntdl' else 'u')
        else:
            v = s['v']
            if not high:
                out.append(LOW.get(v, v))
            elif v == 'm' and nxt and nxt['k'] == 'C' and nxt['v'] in 'pb':
                out.append('')                                    # mp, mb > kw
            elif v == 'b' and prev and prev['k'] == 'C' and prev['v'] == 'm':
                out.append('kw')
            else:
                out.append(HIGH.get(v, v))
    last = segs[-1] if segs else None
    if last and last['k'] == 'C':
        if last['v'] in 'nN':
            pv = segs[-2] if len(segs) > 1 else None
            if high:
                out.append('a')
            elif pv and pv['k'] == 'V' and not pv['st'] and not pv.get('nasal') and out[-2][-1:] in NASAL:
                out[-1] = ''
                out[-2] = out[-2][:-1] + NASAL[out[-2][-1]]       # Simon > Simą
            else:
                out.append('ą')                                   # clan > Kulāną
        else:
            out.append('a')
    w = ''.join(out)
    if high:
        w = re.sub('(?<=[%s])t(?=[%s])' % (VOW, VOW), 'd', w)    # Wāta > Wāda
        w = re.sub('(?<=[%s])k(?=[%s])' % (VOW, VOW), 'g', w)    # Tōka > Tōga
        w = w.replace('hll', 'hl')                                # Jethro: th-r > hl, not hll
    return w


VARIANTS = {'low': {}, 'high': {'high': True}}

H = {'high': True}
TABLE = [
    ('pii.tR', 'pīta', 'Peter, the demo'), ('ro.bRt', 'rōbata', 'Robert, the demo'), ('sai.mUn', 'simą', 'Simon, the demo'),
    ('bi.li', 'bili', 'Billy, the demo'), ('tom', 'tōma', 'Tom, the demo'), ('pOl', 'pōla', 'Paul, the demo'), ('fraNk', 'furąka', 'Frank, the demo'),
    ('maar.TU', 'māła', 'Martha, the demo'), ('ruuT', 'rūła', 'Ruth, the demo'), ('floo.rU', 'fulōra', 'Flora, the demo'),
    ('mei.bUl', 'mēbala', 'Mabel, the demo'), ('beT', 'bēła', 'Beth, the demo'), ('ha.nU', 'hāna', 'Hannah, the demo'),
    ('mea.ri', 'māri', 'Mary, the demo'), ('pe.gi', 'pēgi', 'Peggy, the demo'),
    ('klan', 'kulāną', 'clan, the demo'), ('wind', 'wīną', 'Wind clan, the demo'), ('diir', 'dīra', 'Deer clan, the demo'),
    ('bUrd', 'bāda', 'Bird clan, the demo'), ('sneik', 'sinēka', 'Serpent clan, the demo'), ('swaan', 'suwāną', 'Swan clan, the demo'),
    ('waa.tR', 'wāta', 'water, canon Wāta'), ('tOk', 'tōka', 'talk, canon Tōka'),
    ('pii.tR', 'kwīda', 'Peter, High, the demo', H), ('ro.bRt', 'lōgwada', 'Robert, High, the demo', H), ('bi.li', 'gwili', 'Billy, High', H),
    ('tom', 'tōwa', 'Tom, High', H), ('pOl', 'kwōla', 'Paul, High', H), ('maar.TU', 'wāhla', 'Martha, High: th > hl', H),
    ('ruuT', 'lūhla', 'Ruth, High', H), ('floo.rU', 'hwalōla', 'Flora, High', H), ('mei.bUl', 'wēgwala', 'Mabel, High', H),
    ('beT', 'gwēhla', 'Beth, High', H), ('ha.nU', 'khāna', 'Hannah, High: h > kh', H), ('mea.ri', 'wāli', 'Mary, High', H),
    ('pe.gi', 'kwēgi', 'Peggy, High', H), ('wind', 'wīna', 'Wind clan, High (Ani-Wīna)', H), ('diir', 'dīla', 'Deer, High (Ani-Dīla)', H),
    ('bUrd', 'gwāda', 'Bird, High (Ani-Gwāda)', H), ('swaan', 'suwāna', 'Swan, High (Ani-Suwāna)', H),
    ('waa.tR', 'wāda', 'water, canon Wāda', H), ('tOk', 'tōga', 'talk, canon Tōga', H), ('kraun', 'kwalūna', 'crown, canon kwalūna', H),
]

OUTPUTS = [{'culture': 'lowria', 'slot': 'given', 'source': 'given', 'variant': 'low'},
           {'culture': 'highria', 'slot': 'given', 'source': 'given', 'variant': 'high'}]
