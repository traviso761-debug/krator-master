"""Glazier speech: Tungang words said in Xanadu's mouth (lore/tongues-of-krator.html, the Tungang & Fell tab, "Glazier speech").

A name is worn to Tungang first (tools/names/tongues/tungang.py), then said with Xanadui sounds. The rules, in order:
 1. s + a consonant at the start takes a vowel: si- (star > sitār, steward > sitūrḍ); the t after it stays dental.
 2. t d > retroflex ṭ ḍ (Hilda > Ilḍā); th > ṭh (Arthur > Arṭhā); f > ph (fire > phā); z > j (Rose > Ruāj); sh, zh > ś; v > w;
    a doubled consonant is said single (marra > mārā); the Tungang catch is said as the t it was (Albe' > Albeṭ).
 3. Vowels: the u of up > a (sun > sã); ee > ī, oo > ū, ah > ā (fah > phā), ua > uā (Ruāj), ow (of -owd) > o (Arowd > Āroḍ),
    oy > oi, ay > ē, ur > ar, a final y > ī (Nellie > Nelī). An a from a full vowel is long (ā) unless two consonants follow it
    (Āroḍ, sitār, but Arṭhā, Lampā); an a from an unstressed -er or uh is short; every final a is long (Pīrā, Ilḍā).
 4. A final -n or -ng is a nasal vowel (sun > sã, Owen > Uã).

Not reproduced: Ḍijī (Edie, a pet form); Ṭren (train: rule 4 makes ṭrẽ, the page keeps the n); Ṭlāin, ṭāimṭebal and bāiṭ (the
Xanadui forms of line, time and bait came back whole: the page says so of lāin); Lãklia (a compound run together); bukman (book-man: rule 4 makes bukmõ; the page keeps the n before -āl, bukmanāl); qam (come:
Xanadui's k > q before back vowels is not among the Glazier changes the page lists, and kaṭ, cut, has no q); ghol, phiph (Xanadui words).
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tungang  # noqa: E402

ID = 'glazier'
CONS = {'t': 'ṭ', 'd': 'ḍ', 'th': 'ṭh', 'f': 'ph', 'z': 'j', 'sh': 'ś', 'zh': 'ś', 'v': 'w', "'": 'ṭ', 'rr': 'r'}
VOW = {'ee': 'ī', 'oo': 'ū', 'ah': 'ā', 'ua': 'uā', 'ow': 'o', 'oy': 'oi', 'ay': 'ē', 'ur': 'ar', 'y': 'ī', 'ia': 'iā', 'ea': 'e', 'aw': 'ā'}
NASAL = {'a': 'ã', 'ā': 'ã', 'e': 'ẽ', 'ē': 'ẽ', 'i': 'ĩ', 'ī': 'ĩ', 'o': 'õ', 'u': 'ũ', 'ū': 'ũ'}


def wear(r):
    u = tungang.units(r)
    n = len(u)
    out = []
    for i, (t, k, src, st) in enumerate(u):
        last = i == n - 1
        if k == 'C':
            if i == 1 and u[0][0] == 's' and u[0][1] == 'C':
                out.append('i' + (t if t in ('t', 'd') else CONS.get(t, t)))      # 1. sitār
            elif len(t) == 2 and t[0] == t[1]:
                out.append(CONS.get(t[0], t[0]))
            else:
                out.append(CONS.get(t, t))
            continue
        if t == 'u' and src == 'U':
            s = 'a'
        elif t == 'u' and src == 'Ur':
            s = 'a'
        elif t == 'a':
            if last:
                s = 'ā'
            elif src in ('R', 'U'):
                s = 'a'
            else:
                cc = i + 2 < n and u[i + 1][1] == 'C' and u[i + 2][1] == 'C'
                double = i + 1 < n and u[i + 1][1] == 'C' and len(u[i + 1][0]) == 2 and u[i + 1][0][0] == u[i + 1][0][1]
                s = 'a' if (cc or double and u[i + 1][0] != 'rr') else 'ā'
        else:
            s = VOW.get(t, t)
        out.append(s)
    if n > 1 and u[-1][1] == 'C' and u[-1][0] in ('n', 'ng') and u[-2][1] == 'V':
        v = out[-2]
        out[-2] = v[:-1] + NASAL.get(v[-1], v[-1])
        out.pop()
    return ''.join(out)


VARIANTS = {}
CANON = {}

TABLE = [
    ('pii.tR', 'pīrā', 'Peter, demo (Tungang Peera)'), ('ha.rUld', 'āroḍ', 'Harold, demo (Tungang Arowd)'),
    ('ou.in', 'uã', 'Owen, demo (Tungang Uan, the final n nasal)'), ('aar.TR', 'arṭhā', 'Arthur, demo (Tungang Artha)'),
    ('hil.dU', 'ilḍā', 'Hilda, demo'), ('rouz', 'ruāj', 'Rose, demo (Tungang Ruaz, z > j)'), ('ne.li', 'nelī', 'Nellie, demo'),
    ('sUn', 'sã', 'sun, page'), ('staar', 'sitār', 'star, page'), ('fai.R', 'phā', 'fire, page (Tungang fah)'),
    ('iist', 'īsṭ', 'east, page (Īsṭloj)'),
]

OUTPUTS = [{'culture': 'glaziers', 'slot': 'given', 'source': 'given'}]
