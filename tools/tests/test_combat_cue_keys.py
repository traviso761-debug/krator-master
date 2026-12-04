#!/usr/bin/env python3
"""Every combat sound the Godot code asks for by name is a cue in combat-cues.json.

KCombatAudio.play_cue(key, ...) looks the key up in godot/data/characters/combat-cues.json and plays nothing when it is
not there: a typo or a renamed cue is silent, not an error (kparty_combat.gd played "punch_heavy", which the table never
had, for every gun and launcher shot until 2026-12-04). This reads each play_cue("<key>" literal under godot/ and fails on
a key the table lacks; the negative checks that a made-up key is caught.

    python3 tools/tests/test_combat_cue_keys.py
"""
import glob, json, os, re, sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
CUES = os.path.join(ROOT, 'godot', 'data', 'characters', 'combat-cues.json')
CALL = re.compile(r'play_cue\(\s*"([A-Za-z0-9_.-]+)"')


def calls():
    out = []
    for p in sorted(glob.glob(os.path.join(ROOT, 'godot', '**', '*.gd'), recursive=True)):
        if os.sep + '.godot' + os.sep in p:
            continue
        for n, line in enumerate(open(p, encoding='utf-8', errors='replace'), 1):
            for k in CALL.findall(line):
                out.append((os.path.relpath(p, ROOT).replace(os.sep, '/'), n, k))
    return out


def missing(found, keys):
    return [(f, n, k) for f, n, k in found if k not in keys]


def main():
    D = json.load(open(CUES, encoding='utf-8'))
    keys = set((D.get('cues') if isinstance(D.get('cues'), dict) else D).keys())
    found = calls()
    bad = missing(found, keys)
    ok = True
    if not found:
        print('FAIL  no play_cue calls found under godot/ (the pattern no longer matches the code?)'); ok = False
    elif bad:
        ok = False
        for f, n, k in bad:
            print('FAIL  %s:%d plays "%s", not a cue in godot/data/characters/combat-cues.json' % (f, n, k))
    else:
        print('PASS  %d play_cue calls, %d keys, all in combat-cues.json (%d cues)' % (len(found), len({k for _, _, k in found}), len(keys)))
    neg = missing([('neg.gd', 1, 'no_such_cue_xyz')], keys)
    if neg:
        print('PASS  negative: a made-up key is caught')
    else:
        print('FAIL  negative: a made-up key was not caught'); ok = False
    print('OK' if ok else 'FAILED')
    sys.exit(0 if ok else 1)


if __name__ == '__main__':
    main()
