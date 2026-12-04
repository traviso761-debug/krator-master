"""Komm: the vassals' Common, the tongue of Voth's vassal peoples (the SW arcologies' levy, the `voth-vassal` pack of kits/sw-arcology).

The owner, 2026-12-04: "English but sort of worn down in a Star Wars flavour". English that no court ever polished: the Chichani's
subjects kept the Ancients' words but said them fast, so unstressed vowels fell out and left odd clusters (Benjamin > Benjmin, Dominic >
Domnik), long vowels went short, and every name has a clipped form for the barracks (Robert > Robbs, Douglas > Duggs, Jennifer > Jyn):
English roots made strange, as Wedge Antilles or Biggs Darklighter are. No special letters: what the page writes, players see.

The rules, in order (the full form; `clip` gives the short form, below):
  1. An unstressed first syllable before the stress loses its vowel, or the whole syllable if it is only a vowel (commander > kmander,
     Elizabeth > Lizbet, Amanda > Manda).
  2. Syncope: an unstressed vowel in a middle syllable falls out when the cluster it leaves is three consonants at most (Benjamin >
     Benjmin, Christopher > Kristfer, Barnaby > Barnby).
  3. Consonants: th > t, dh > d, sh > sh, zh > zh, ch > ch, j > j, c and ck always k; ks and gz > x (Alexander > Lixander); a final ng
     > nk (king > kink).
  4. Long vowels go short: ee > i, ay > e, oh > o, oo > u, the vowel of law and of north > o, ah > a, my > y (Bryan), now > ow, boy >
     oy; the bird vowel > ur, -er > er. The stressed cup vowel is u; an unstressed one is e, but a in the last syllable (Bryan, Dougal:
     -an, -al, -as, as Cassian and Klivian end). A final unstressed -y is y.
The clipped form (`clip=True`), what the levy calls a man or a woman:
  5. Keep the stressed syllable (worn as above); if it ends in its vowel, take the first consonant of the next syllable.
  6. A final b, d or g after a short vowel doubles and takes -s (Robert > Robbs, Douglas > Duggs, Edward > Edds: Biggs); a final j
     is -dge (Reggie > Redge: Wedge). A short e before a nasal is y (Jennifer > Jyn, Gwen > Gwyn).
  7. A woman's clipped name that would end in a stop, j, x or z takes -a, her -bbs, -dds, -ggs losing the s (Bridget > Brija, Gladys >
     Gladda, Megan > Megga); one ending in a vowel, s, a nasal or a liquid keeps it (Jyn, Stel, Tris).
  8. A clip of two letters or fewer is no name (Ethan would be It): the full form stands, unless it is the first syllable and ends in l,
     m or n (Al, El, Em).

Not reproduced: none of the table; the tongue has no page examples yet (it is new), so TABLE is the owner's two models and the demo forms.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'komm'
LONG = {'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'e', 'ai': 'y', 'oi': 'oy', 'au': 'ow', 'ou': 'o', 'ea': 'e', 'oo': 'o', 'O': 'o',
        'Ur': 'ur', 'R': 'er'}
SHORT = ('a', 'e', 'i', 'o', 'u', 'U')
C = {'T': 't', 'D': 'd', 'S': 'sh', 'Z': 'zh', 'C': 'ch', 'J': 'j', 'N': 'ng'}


def _syls(r):
    """[[tokens], ...] by syllable, with the stress flag on each token"""
    out = []
    for t in tokens(r):
        while len(out) <= t[2]:
            out.append([])
        out[t[2]].append(t)
    return out


def _vowel(v, st, last, final, nxt):
    if v == 'U':
        if st:
            return 'u'
        return 'a' if final or (last and nxt in ('n', 'l', 's', 'z')) else 'e'
    if v == 'i' and final and not st:
        return 'y'
    if v in LONG:
        w = LONG[v]
        if w == 'y' and not final and not st:
            return 'i'
        return w
    return v


def _spell(seq):
    """[(kind, value, stressed, last syllable)] -> the worn spelling (rules 3, 4)"""
    out, i, n = [], 0, len(seq)
    while i < n:
        k, v, st, last = seq[i]
        nxt = seq[i + 1] if i + 1 < n else None
        if k == 'V':
            out.append(_vowel(v, st, last, nxt is None, nxt[1] if nxt else None))
        elif v in ('k', 'g') and nxt and nxt[1] in ('s', 'z'):
            out.append('x'); i += 1
        elif v == 'N' and nxt is None:
            out.append('nk')
        else:
            out.append(C.get(v, v))
        i += 1
    w = ''.join(out)
    w = w.replace('yy', 'y')
    return w


def _full(sy):
    stress = next(i for i, s in enumerate(sy) if s and s[0][3])
    if stress > 0 and len(sy) > 1:                                   # 1: kmander, Lizbet
        first = sy[0]
        if all(t[0] == 'V' for t in first):
            sy = sy[1:]
            stress -= 1
        elif stress == 1:
            cons = [t for t in first if t[0] == 'C']
            if len(cons) == 1 and first[0][0] == 'C':
                sy = [cons] + sy[1:]
    flat = []
    for si, s in enumerate(sy):
        for t in s:
            flat.append([t[0], t[1], t[3], si == len(sy) - 1, si])
    drop, last_drop = set(), -9
    for idx, t in enumerate(flat):                                    # 2: syncope, never two syllables running
        si = t[4]
        if t[0] != 'V' or t[2] or not 0 < si < len(sy) - 1 or si == last_drop + 1:
            continue
        j, before = idx - 1, 0
        while j >= 0 and flat[j][0] == 'C':
            before += 1; j -= 1
        j, after = idx + 1, 0
        while j < len(flat) and flat[j][0] == 'C':
            after += 1; j += 1
        if before and after and before + after <= 3:
            drop.add(idx); last_drop = si
    seq = [(t[0], t[1], t[2], t[3]) for idx, t in enumerate(flat) if idx not in drop]
    return _spell(seq)


def _clip(sy, sex):
    stress = next(i for i, s in enumerate(sy) if s and s[0][3])
    s = sy[stress]
    seq = [(t[0], t[1], True, True) for t in s]
    if seq[-1][0] == 'V' and stress + 1 < len(sy):                   # 5: Robert > Rob-
        nx = [t for t in sy[stress + 1] if t[0] == 'C']
        if nx and sy[stress + 1][0][0] == 'C':
            seq.append(('C', nx[0][1], True, True))
    vs = [x for x in seq if x[0] == 'V']
    short = len(vs) == 1 and vs[0][1] in SHORT
    w = _spell(seq)
    if short and seq[-1][0] == 'C' and len(seq) > 1 and seq[-2][0] == 'V':
        last = seq[-1][1]
        if last in ('b', 'd', 'g'):
            w = w + last + 's'                                       # 6: Robbs, Duggs, Edds
        elif last == 'J' and sex != 'f':
            w = w[:-1] + 'dge'                                       # 6: Wedge
    if short and vs[0][1] == 'e':                                    # 6: Jyn, Gwyn
        i = len(w) - 1
        while i >= 0 and w[i] not in 'aeiouy':
            i -= 1
        if i >= 0 and w[i] == 'e' and w[i + 1:i + 2] in ('n', 'm'):
            w = w[:i] + 'y' + w[i + 1:]
    if sex == 'f' and (w[-1] in 'ptkbdgjxz' or w.endswith(('bbs', 'dds', 'ggs'))):
        if w.endswith(('bbs', 'dds', 'ggs')):
            w = w[:-1]
        w += 'a'                                                     # 7: Bridda, Brija
    if len(w) > 2 or (stress == 0 and w.endswith(('l', 'n', 'm'))):
        return w
    return None                                                      # too short to call a man by: the full form


def wear(r, clip=False, sex='m'):
    sy = _syls(r)
    return (clip and _clip(sy, sex)) or _full(sy)



# words the rules leave as they were, kept for the deed-names (build.py drops a word that wore to its own English otherwise): Darklyter
CANON = {'dark': 'dark', 'star': 'star', 'storm': 'storm', 'sun': 'sun', 'frost': 'frost', 'gold': 'gold', 'red': 'red', 'grim': 'grim',
         'swift': 'swift', 'flint': 'flint', 'dusk': 'dusk', 'ash': 'ash'}

VARIANTS = {'clip_m': {'clip': True, 'sex': 'm'}, 'clip_f': {'clip': True, 'sex': 'f'}}

TABLE = [
    ('kU.\'man.dR', 'kmander', 'commander: the unstressed first vowel lost'),
    ('ben.JU.min', 'benjmin', 'Benjamin: syncope'), ('do.mi.nik', 'domnik', 'Dominic: syncope, c > k'),
    ('kris.tU.fR', 'kristfer', 'Christopher: syncope'), ('i.\'li.zU.bUT', 'lizbet', 'Elizabeth: first vowel lost, syncope, th > t'),
    ('a.lig.\'zan.dR', 'lixander', 'Alexander: first vowel lost, gz > x'), ('brai.Un', 'bryan', 'Bryan: my > y, -an'),
    ('kiN', 'kink', 'king: final ng > nk'), ('dark', 'dark', 'dark, as in Darklighter'), ('lait', 'lyt', 'light: my > y'),
    ('ro.bRt', 'robbs', 'Robert, clipped (Biggs)', {'clip': True}), ('dUg.lUs', 'duggs', 'Douglas, clipped', {'clip': True}),
    ('re.Ji', 'redge', 'Reggie, clipped (Wedge)', {'clip': True}), ('Je.ni.fR', 'jyn', 'Jennifer, clipped', {'clip': True, 'sex': 'f'}),
    ('gwen', 'gwyn', 'Gwen, clipped', {'clip': True, 'sex': 'f'}),
]

OUTPUTS = [{'culture': 'vothvassal', 'slot': 'given', 'source': 'given'},
           {'culture': 'vothvassal', 'slot': 'short', 'source': 'given', 'sex': 'm', 'variant': 'clip_m'},
           {'culture': 'vothvassal', 'slot': 'short', 'source': 'given', 'sex': 'f', 'variant': 'clip_f'},
           {'culture': 'vothvassal', 'slot': 'sur', 'source': 'surnames'},
           {'culture': 'vothvassal', 'slot': 'root', 'source': 'words', 'kinds': ['sky', 'earth', 'water', 'colour', 'quality', 'beast']}]
