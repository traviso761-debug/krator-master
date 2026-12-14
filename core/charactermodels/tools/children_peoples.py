#!/usr/bin/env python3
"""Each people's children block in data/peoples.json (CHILDREN.md; KCHAR.child in src/10-rig.js).

  python3 tools/children_peoples.py           # add a block to every people that lacks one (a block written by hand stays)
  python3 tools/children_peoples.py --force   # rewrite every block this script writes

A block: share (of the people's crowd: children drawn where a crowd is drawn), ages [lo, hi] in years, outfits per
body (torso, legs, feet, every item from the children's wardrobe, tools/children.py WARDROBE) and styles per body (the
people's own hair styles that the wardrobe has; none, and the child draws from the whole wardrobe's hair).

The wardrobe is small (one refit by MPFB per item), so peoples share outfit sets: the Voth set for Voth's peoples, the
peasant set (the Beast Riders' peasant clothes and the library's) for the rest. Peoples with no block draw no children:
the non-human bodies (their mods and heads are fitted to the grown body), the bred giants, and the rosters that are
not a settled population (bands, monks, revenants, arena castes, trades in gear)."""
import itertools, json, os, sys

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(HERE, 'tools'))
import children as CH

NONE = {'giants', 'free_giants', 'lizardmen', 'frogmen', 'coyote_men', 'sasquatch', 'khaayken', 'screamers', 'extraplanar',
        'cyber_liches', 'cyberliches', 'ancients_valley', 'valley_mutants', 'captives_and_arena', 'hazmat_and_trades',
        'bandits', 'geomancers', 'historians'}
VOTH = {'chichani', 'voth_arcologies'}

SETS = {
    'voth': {
        'male': {'torso': [None, 'beast_m_peasant_shirt'], 'legs': ['voth_m_peasant_maxtlatl', 'voth_m_trade_kilt'],
                 'feet': [None, 'voth_m_sandals']},
        'female': {'torso': ['voth_f_peasant_huipil'], 'legs': ['voth_f_peasant_cueitl', 'voth_f_trade_skirt'],
                   'feet': [None, 'voth_f_sandals']}},
    'peasant': {
        'male': {'torso': ['beast_m_peasant_shirt', 'toigo_fisherman_sweater'], 'legs': ['beast_m_peasant_trousers', 'toigo_harem_pants'],
                 'feet': [None, 'beast_m_peasant_moccasins', 'toigo_mj_cloth_shoes']},
        'female': {'torso': ['beast_f_peasant_shirt', 'toigo_fisherman_sweater'],
                   'legs': ['beast_f_peasant_trousers', 'toigo_harem_pants', 'toigo_long_full_skirt'],
                   'feet': [None, 'beast_f_peasant_moccasins', 'toigo_flats']}},
}


def outfits(kind, sex):
    S = SETS[kind][sex]
    have = set(CH.WARDROBE[sex])
    for slot in S:
        for it in S[slot]:
            assert it is None or it in have, '%s is not in the %s wardrobe' % (it, sex)
    return [{'torso': t, 'legs': l, 'feet': f} for t, l, f in itertools.product(S['torso'], S['legs'], S['feet'])]


def block(P):
    kind = 'voth' if P['id'] in VOTH else 'peasant'
    b = {'by': 'tools/children_peoples.py', 'share': 0.25, 'ages': [3, 12], 'outfits': {}, 'styles': {}}
    for sex in ('male', 'female'):
        b['outfits'][sex] = outfits(kind, sex)
        mine = [h for h in (P.get('styles') or {}).get(sex, []) if h in CH.WARDROBE[sex]]
        if mine:
            b['styles'][sex] = mine
    return b


def main():
    force = '--force' in sys.argv
    path = os.path.join(HERE, 'data', 'peoples.json')
    D = json.load(open(path, encoding='utf-8'))
    n = 0
    for P in D['peoples']:
        if P['id'] in NONE:
            if force and (P.get('children') or {}).get('by') == 'tools/children_peoples.py':
                del P['children']
            continue
        if 'children' in P and not (force and P['children'].get('by') == 'tools/children_peoples.py'):
            continue
        P['children'] = block(P)
        n += 1
    # each block on one line: the file stays readable (the outfits are a product of a few choices, dozens of lines each)
    blocks = {}
    for P in D['peoples']:
        if 'children' in P:
            blocks[P['id']] = P['children']
            P['children'] = '@@children:%s@@' % P['id']
    text = json.dumps(D, indent=1, ensure_ascii=False)
    for k, b in blocks.items():
        text = text.replace('"@@children:%s@@"' % k, json.dumps(b, ensure_ascii=False))
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text + '\n')
    print('peoples.json: %d children blocks written, %d peoples with one' % (n, sum('children' in P for P in D['peoples'])))


if __name__ == '__main__':
    main()
