"""Matok, the northern traders' argot (lore/tongues-of-krator.html, the Matok section: "Whose words", "What two tongues share", "Words
of the road"; core/simulation/PROPOSAL-NAMES.md section 3.3).

The owner's rule (2026-10-23): a sound that at least two of the three parent tongues (the State's capital speech, Jamṭōkku, Izani) have
survives; a sound only one has is worn away. So, from the respelling, in order:
  1. Five plain vowels, no length, no nasal or open vowels: father aa > a, see ii > i, food uu > u, day ei > e (paper > pepa), go ou and
     north oo > o (road > roda, four > for), where ea > e (Mary > Meri, where > we), law O > a (water > wata); uh > a (one > wan,
     brother > barada, seven > sevan), -er > a (paper > pepa, raider > raida, Robert > Robata); bird Ur > ar. ai, au, oi kept (buy > bai,
     how > hau); fire > faia.
  2. Consonants: th > t, d (thing > tin, brother > barada); h kept (how > hau: the capital and Jimjam have it); w kept (wan, welkam:
     the capital and the Empire both have the glide); sh written x, the Empire's letter (ship > xipa); ch, j kept; ng > n (thing > tin);
     an s between vowels is z, as the Empire says it (Rose > Roza). No doubled consonants, no catch, no curled letters, no trill.
  3. A cluster at the start of a syllable is broken by an echo of the vowel after it (please > pili-, brother > barada, three > tiri;
     the court's kmandar > kamandar; a y after a consonant is no cluster: Hugh > Hyu); an s before a stop at the start takes i- before it, as the Empire's istar (star > istar).
  4. A word never ends on a consonant but n, m, r, l: a vowel follows, the Empire's -a (ship > xipa, gold > golda, road > roda,
     Robert > Robata, Rose > Roza), or -u after u, as Jimjam's (good > gudu, Wood > Wudu). Jimjam's own words keep Jimjam's -u
     (VARIANTS 'jimjam', and law O is o there: talk > toku, much > machu, head > hedu, eight > etu).
  Given names come on the Empire's roads, so OUTPUTS uses the plain wear.

Not reproduced:
  Gualata (Walter, the demo): the rules make Walta; Matok writes the glide w (wan, welkam, we), not the Empire's gu, and does not break
  a cluster across two syllables.
  Viliamu (William, the demo): the rules make Wilyam; w stays w and a final m stays (as n, r, l).
  Liman (Lee, the demo): a compound (capital Li + man), not a sound change.
  son (sun, the overview): the rules make san; uh is a everywhere else on the page (wan, barada, machu).
  kamandar (the page): the rules make kamanda; -er is a (pepa, raida), and kamandar keeps the Empire's -ar whole.
  sela (sell), piliz (please): the rules make sel and piliza (a final l stays; a final z takes a vowel, as Roza does).
  denza, gete, mape, poman (the capital's words): court readings of the State's speech, not from the English sounds.

Decided here, for the owner: uh is a (the page has wan, barada and machu, but son); a final consonant other than a stop takes the vowel
too (Roza, faivu, siksu, pisu; but piliz); a given name's final vowel is the Empire's -a, -u only after u (Gudu, Wudu); m kept at the
end like n, r, l; only clusters inside a syllable are broken.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from tongue import tokens  # noqa: E402

ID = 'matok'
V = {'a': 'a', 'e': 'e', 'i': 'i', 'o': 'o', 'u': 'u', 'U': 'a', 'aa': 'a', 'ii': 'i', 'uu': 'u', 'ei': 'e', 'ai': 'ai', 'oi': 'oi',
     'au': 'au', 'ou': 'o', 'ea': 'e', 'oo': 'o', 'O': 'a', 'Ur': 'ar', 'R': 'a'}
C = {'T': 't', 'D': 'd', 'S': 'x', 'Z': 'j', 'C': 'ch', 'J': 'j', 'N': 'n'}
KEEP_END = set('nmrlN')


def wear(r, jimjam=False):
    toks = tokens(r)
    n = len(toks)
    vs = {}
    for i, (k, v, si, st) in enumerate(toks):
        if k == 'V':
            vs[i] = 'o' if (jimjam and v == 'O') else V[v]
    out = []
    for i, (k, v, si, st) in enumerate(toks):
        if k == 'V':
            out.append(vs[i]); continue
        prev = toks[i - 1] if i else None
        nxt = toks[i + 1] if i + 1 < n else None
        s = C.get(v, v)
        if v == 's' and prev and prev[0] == 'V' and not vs[i - 1].endswith('r') and nxt and nxt[0] == 'V':
            s = 'z'                                              # Rose > Roza
        # an onset cluster: s + stop at the start takes i- before it; any other is broken by an echo of the next vowel
        if nxt and nxt[0] == 'C' and nxt[2] == si and nxt[1] != 'y' and not (prev and prev[0] == 'V' and prev[2] == si):
            if i == 0 and v == 's' and nxt[1] in 'ptk':
                out.append('i' + s); continue                     # star > istar
            j = i + 1
            while j < n and toks[j][0] == 'C':
                j += 1
            if j < n:
                s += vs[j][0]                                    # please > pili-, three > tiri
        out.append(s)
    w = ''.join(out)
    last = toks[-1]
    if last[0] == 'C' and last[1] not in KEEP_END:
        lastv = [vs[i] for i in vs][-1] if vs else 'a'
        w += 'u' if (jimjam or lastv == 'u') else 'a'            # ship > xipa, good > gudu
    return w


VARIANTS = {'jimjam': {'jimjam': True}}

CANON = {}

TABLE = [
    ('ro.bRt', 'robata', 'Robert, the demo'), ('wud', 'wudu', 'Wood, the demo'), ('mea.ri', 'meri', 'Mary, the demo'),
    ('rouz', 'roza', 'Rose, the demo'), ('gud', 'gudu', 'good, the demo and the page'),
    ('gould', 'golda', 'gold, the page'), ('pei.pR', 'pepa', 'paper, the page'), ('roud', 'roda', 'road, the page'),
    ('rai.dR', 'raida', 'raider, the page'), ('wO.tR', 'wata', 'water, the page'), ('brU.DR', 'barada', 'brother, the page'),
    ('wel.kUm', 'welkam', 'welcome, the page'), ('wea', 'we', 'where, the page'), ('gou', 'go', 'go, the page'), ('nou', 'no', 'no, the page'),
    ('mii', 'mi', 'me, the page'), ('yuu', 'yu', 'you, the page'), ('wii', 'wi', 'we, the page'), ('man', 'man', 'man, the page'),
    ('bai', 'bai', 'buy, the page'), ('hau', 'hau', 'how, the page'), ('Trii', 'tiri', 'three, the page'), ('wUn', 'wan', 'one, the page'),
    ('tuu', 'tu', 'two, the page'), ('foor', 'for', 'four, the page'), ('se.vUn', 'sevan', 'seven, the page'), ('nain', 'nain', 'nine, the page'),
    ('ten', 'ten', 'ten, the page'), ('Sip', 'xipa', 'ship, the page'), ('staar', 'istar', 'star, the overview'),
    ('waar', 'war', 'war, the overview: said waar, as in the other tongues'), ('fai.R', 'faia', 'fire, the overview'),
    ('TiN', 'tin', 'thing, the overview'), ('lab', 'laba', 'the lab, the overview'),
    ('tOk', 'toku', 'talk, the page: a Jimjam word', {'jimjam': True}), ('mUC', 'machu', 'much, the page: a Jimjam word', {'jimjam': True}),
    ('hed', 'hedu', 'head, the page: a Jimjam word', {'jimjam': True}), ('eit', 'etu', 'eight, the page: a Jimjam word', {'jimjam': True}),
    ('faiv', 'faivu', 'five, the page: a Jimjam word', {'jimjam': True}), ('siks', 'siksu', 'six, the page: a Jimjam word', {'jimjam': True}),
    ('piis', 'pisu', 'piece, the page: a Jimjam word', {'jimjam': True}),
]

OUTPUTS = [{'culture': 'matok', 'slot': 'given', 'source': 'given'}]
