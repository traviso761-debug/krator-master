"""Külaneva (Külaneva-Tooki; Arc Head and the zealous Ikki): English worn the way Finnish takes in loans (core/simulation/PROPOSAL-NAMES.md
section 3.5, scoped; the demo record in core/names/32-names-cultures-thin.js). Several names come out as real Finnish or Estonian ones
(Viljami, Markku, Roopertti, Peeter-i), which is the point: the same road.

The rules, in order:
  1. A cluster at the start keeps its last consonant: Grace > Reesi, Frank > Ranki, Clara > Laara, stone > Tooni.
  2. b d g > p t k; f, w > v (v kept); th > t; sh, ch, zh, z > s; j > j at the start (John > Jonni), s elsewhere (bridge > Rissi);
     y > j; ng > n before k, nk at the end; y + oo is the front vowel yy (Hugh > Hyy).
  3. Stressed vowels: a short vowel in an open syllable is lengthened (Clara > Laara, Robert > Roopertti), in a closed one it stays short
     (Frank > Ranki); English long vowels are doubled: ee > ee (an Estonian-like lowering: Peter > Peeteri, Helena > Heleena), ay > ee
     (Kate > Keetti), the vowel of Mary > ee, oh and or > oo (Rose > Roosi), oo > uu, ah > aa, the vowel of law > uo, the vowel of bird
     > er; a long vowel before r and a consonant is short (Mark > Markku, ford > Vortti). Unstressed: short, the schwa > a, -er > er.
  4. A vowel after i takes a glide j (Brian > Raijan).
  5. A final consonant takes -i: n and s after an unstressed vowel stay final (Brian > Raijan, Thomas > Toomas). Before the -i a final
     p t k doubles (Kate > Keetti, Hope > Hooppi), any stop after r doubles (Robert > Roopertti, ford > Vortti), and l n m s r double after
     a short stressed vowel (bell > Pelli, bridge > Rissi); a t from th or from d (after anything but r) stays single (Faith > Veeti).
     A doubled kk takes -u in a back-vowel word (Mark > Markku).
Vowel harmony (back a o u, front ä ö y, neutral i e) is for the suffixes, which the records add (-la / -lä).
VARIANTS['stead']: a farmstead stem always ends in a vowel, so the record's -la / -lä joins it (Toonila, Hillilä);
it always ends in -i (brook > Rukki-la).

Not reproduced (the demo's hand forms are real Finnish names that came by Swedish or Greek, not by these sounds):
  Tuomas (Thomas): the lot vowel lengthens to oo, so Toomas (the Estonian form); uo is kept for the vowel of law (Paul > Puoli).
  Taaveti (David): ay > ee, so Teeviti.
  Riitta (Bridget): Finnish Riitta is from Birgitta; the rules give Risitti.
  Liisu (Lizzie): Liisi (a final -i, as every other name).
  Ruuna (crown): Rauni (au kept, a final n takes -i).
  Truuti (truth): the rule the record states (tr- keeps its last consonant) gives Ruuti.
  Ruuki (brook), Vuuti (wood): a final k doubles (Rukki), and the short vowel of wood stays short (Vuti).
  Piilti (field, f > p): f > v everywhere else (Veeti, Vortti), and ee > ee: Veelti.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens, syl  # noqa: E402

ID = 'kulaneva'
LONG = {'a': 'aa', 'e': 'ee', 'i': 'ii', 'o': 'oo', 'u': 'uu', 'U': 'aa', 'aa': 'aa', 'ii': 'ee', 'uu': 'uu', 'ei': 'ee', 'ai': 'ai',
        'oi': 'oi', 'au': 'au', 'ou': 'oo', 'ea': 'ee', 'oo': 'oo', 'O': 'uo', 'Ur': 'er', 'R': 'er', 'yy': 'yy', 'y': 'y'}
SHORTV = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a'}
UNV = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'e', 'ai': 'ai', 'oi': 'oi',
       'au': 'au', 'ou': 'o', 'ea': 'e', 'oo': 'o', 'O': 'o', 'Ur': 'er', 'R': 'er', 'yy': 'y', 'y': 'y'}
CONS = {'b': 'p', 'd': 't', 'g': 'k', 'f': 'v', 'w': 'v', 'T': 't', 'D': 't', 'S': 's', 'Z': 's', 'C': 's', 'z': 's', 'y': 'j'}


def _toks(r):
    """tokens, with y + oo merged into the front vowel yy"""
    t = tokens(r)
    out, i = [], 0
    while i < len(t):
        k, v, si, st = t[i]
        if k == 'C' and v == 'y' and i + 1 < len(t) and t[i + 1][0] == 'V' and t[i + 1][1] == 'uu':
            n = t[i + 1]
            out.append(('V', 'yy', n[2], n[3])); i += 2
            continue
        out.append(t[i]); i += 1
    return out


def wear(r, stead=False):
    toks = _toks(r)
    nsyl = len(syl(r))
    closed = {si: bool([t for t in toks if t[2] == si]) and [t for t in toks if t[2] == si][-1][0] == 'C' for si in range(nsyl)}
    lead = 0
    while lead < len(toks) and toks[lead][0] == 'C':
        lead += 1
    if lead > 1:
        toks = toks[lead - 1:]                                    # Grace > Reesi
    segs = []
    for i, (k, v, si, st) in enumerate(toks):
        nxt = toks[i + 1] if i + 1 < len(toks) else None
        nx2 = toks[i + 2] if i + 2 < len(toks) else None
        if k == 'V':
            if st:
                if v in SHORTV:
                    txt = SHORTV[v] if closed[si] else LONG[v]
                else:
                    txt = LONG[v]
                if nxt and nxt[1] == 'r' and nxt[0] == 'C' and nx2 and nx2[0] == 'C' and len(txt) == 2 and txt not in ('ai', 'oi', 'au', 'er'):
                    txt = txt[-1]                                 # Mark > Mark-, ford > Vort-
            else:
                txt = UNV[v]
            if segs and segs[-1]['k'] == 'V' and segs[-1]['t'].endswith('i'):
                segs.append({'k': 'C', 't': 'j', 'o': 'y'})       # Brian > Raijan
            segs.append({'k': 'V', 't': txt, 'st': st, 'o': v})
            continue
        if v == 'J':
            txt = 'j' if i == 0 else 's'
        elif v == 'N':
            txt = 'n' if nxt and nxt[1] in ('k', 'g') else ('nk' if nxt is None else 'ng')
        else:
            txt = CONS.get(v, v)
        segs.append({'k': 'C', 't': txt, 'o': v})
    w = ''.join(s['t'] for s in segs)
    last = segs[-1] if segs else None
    if not last:
        return w
    if last['k'] == 'C':
        prev = segs[-2] if len(segs) > 1 else None
        if not stead and last['o'] in 'nsz' and prev and prev['k'] == 'V' and not prev['st']:
            return w                                              # Raijan, Toomas
        dbl = False
        if last['o'] in 'ptk' and prev and (prev['k'] == 'V' or prev['t'] == 'r'):
            dbl = True                                            # Keetti, Roopertti
        elif last['o'] in 'bdg' and prev and prev['t'] == 'r':
            dbl = True                                            # Vortti
        elif last['t'] in ('l', 'n', 'm', 's', 'r') and prev and prev['k'] == 'V' and prev['st'] and len(prev['t']) == 1:
            dbl = True                                            # Pelli, Rissi
        if dbl:
            w += last['t']
        back = any(c in w for c in 'aou') and not any(c in w for c in 'äöy')
        w += 'u' if dbl and last['t'] == 'k' and back and not stead else 'i'
    elif w.endswith('r'):
        w += 'i'                                                  # Peter > Peeteri
    return w


VARIANTS = {'stead': {'stead': True}}

PIOUS_NAMES = ('Faith', 'Hope', 'Grace', 'Joy', 'Constance', 'Felicity')


def _pious_forms():
    import tongue as T
    return {wear(r) for n, s, r in T.given() if n in PIOUS_NAMES}


PIOUS = _pious_forms()

TABLE = [
    ('wil.yUm', 'viljami', 'William, the demo'), ('ro.bRt', 'roopertti', 'Robert, the demo'), ('fraNk', 'ranki', 'Frank, the demo'),
    ('maark', 'markku', 'Mark, the demo'), ('pii.tR', 'peeteri', 'Peter, the demo'), ('brai.Un', 'raijan', 'Brian, the demo'),
    ('mea.ri', 'meeri', 'Mary, the demo'), ('greis', 'reesi', 'Grace, the demo'), ('keit', 'keetti', 'Kate, the demo'),
    ('he.\'lii.nU', 'heleena', 'Helena, the demo'), ('rouz', 'roosi', 'Rose, the demo'), ('kla.rU', 'laara', 'Clara, the demo'),
    ('feiT', 'veeti', 'Faith, the demo'), ('houp', 'hooppi', 'Hope, the demo'), ('bel', 'pelli', 'bell, the demo'),
    ('mUr.si', 'mersi', 'Mercy, the demo'), ('stoun', 'tooni', 'stone, the demo'), ('hil', 'hilli', 'hill, the demo'),
    ('mil', 'milli', 'mill, the demo'), ('briJ', 'rissi', 'bridge, the demo'), ('foord', 'vortti', 'ford, the demo'),
    ('gild', 'kilti', 'guild, the demo (Reet-Kilti)'), ('el.dR', 'elteri', 'elder, the demo (Toka-Eltari, said Rian)'),
    ('to.mUs', 'toomas', 'Thomas: the Estonian Toomas (the demo has Finnish Tuomas)'),
    ('sii', 'see', 'sea, a stead stem', {'stead': True}), ('sUn', 'sanni', 'sun, a stead stem', {'stead': True}),
]

OUTPUTS = [{'culture': 'kulaneva', 'slot': 'given', 'source': 'given'},
           {'culture': 'kulaneva', 'slot': 'pious', 'source': 'given', 'post': lambda f: f if f in PIOUS else ''},
           {'culture': 'kulaneva', 'slot': 'pious', 'source': 'words', 'kinds': ['virtue']},
           {'culture': 'kulaneva', 'slot': 'stead', 'source': 'words', 'variant': 'stead', 'kinds': ['place', 'earth', 'plant', 'water']}]
