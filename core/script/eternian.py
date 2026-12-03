#!/usr/bin/env python3
"""The Eternian signs for builds, lifted from the Tongues of Krator chart (lore/tongues-of-krator.html).

The chart's Eternian section carries the whole script: the signs (the Ancients' icon, the cut form and the brush strokes of each),
the numerals, the frames (the house of, the State's office of, no, beware), the sound-marks and the board layout that puts them
together as signs on a street. This lifts that block (between the "/* Eternian script */" and "/* Eternian script end */" markers)
unchanged, indents it one space and seals it in a closure exporting ETSCRIPT. The chart stays the one copy: a change there reaches
every build that takes core/script at its next build (`python3 core/script/eternian.py --write`, then rebuild them).

    python3 core/script/eternian.py            # print the fragment
    python3 core/script/eternian.py --write    # write core/script/30-script-eternian.js if it changed
    python3 core/script/eternian.py --check    # exit 1 if the fragment is behind the chart (core/script/test-script.js runs it)
"""
import io, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
CHART = os.path.join(ROOT, 'lore', 'tongues-of-krator.html')
OUT = os.path.join(HERE, '30-script-eternian.js')
START, END = '/* Eternian script */', '/* Eternian script end */'
NAMES = ['SIGNS', 'BR', 'NUM', 'FRAMES', 'stroke', 'signOps', 'composeOps', 'reading', 'board', 'marksOps', 'render', 'opsSVG', 'boardSVG']


def block():
    with io.open(CHART, encoding='utf-8') as fh:
        lines = fh.read().split('\n')
    try:
        i = next(k for k, l in enumerate(lines) if l.strip() == START)
        j = next(k for k, l in enumerate(lines) if l.strip() == END and k > i)
    except StopIteration:
        sys.exit('eternian.py: the chart has no Eternian script markers: update the extractor')
    body = lines[i + 1:j]
    text = '\n'.join(body)
    for n in NAMES:
        if n not in text:
            sys.exit('eternian.py: the chart\'s Eternian block no longer defines %s: update the extractor' % n)
    for bad in ('document.', 'window.', 'innerHTML'):
        if bad in text:
            sys.exit('eternian.py: the chart\'s Eternian block touches the page (%s): keep the DOM outside the markers' % bad)
    return body


def fragment():
    body = block()
    head = ('// ================================================================= CORE — script: the Eternian signs (GENERATED: do not edit)\n'
            '// Lifted unchanged from lore/tongues-of-krator.html, its Eternian section, by core/script/eternian.py. Edit the chart.  [G data]\n'
            '//   ETSCRIPT.board({dir: \'v\' | \'h\', form: \'\' | \'cut\', items: [\'house:bread\', \'~wòke\', \'#12\', \'!gold\', \'anchor\', ...]})\n'
            '//     -> {w, h, ops: [{d, fill | stroke (width), ink: \'ink\' | \'seal\' | \'gold\', tf: [tx, ty, scale], cut}]}: a sign as people put\n'
            '//     one up (the chart, "Signs on the street"); core/script/90-script-canvas.js draws it, Godot reads eternian-signs.json\n'
            '//   ETSCRIPT.SIGNS[key] {d (the Ancients\' icon), en, c (the dialect reading), k (the court reading), o, g (its group)},\n'
            '//     ETSCRIPT.BR[key] (the brush strokes), ETSCRIPT.FRAMES, ETSCRIPT.NUM, ETSCRIPT.reading(frame, key) -> [worn, court, English]\n'
            '//   ETSCRIPT.boardSVG(B, label), ETSCRIPT.opsSVG(ops), ETSCRIPT.render(text) (sound-marks): SVG markup strings, no DOM\n')
    inner = '\n'.join((' ' + l) if l.strip() else '' for l in body)
    return head + 'var ETSCRIPT=(function(){\n \'use strict\';\n' + inner + '\n return {' + ','.join(NAMES) + '};\n})();\n' \
        + 'if(typeof module!==\'undefined\')module.exports=ETSCRIPT;\n'


def write():
    new = fragment()
    old = io.open(OUT, encoding='utf-8').read() if os.path.exists(OUT) else None
    if old == new:
        return False
    with io.open(OUT, 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(new)
    return True


if __name__ == '__main__':
    if '--write' in sys.argv:
        print('wrote' if write() else 'unchanged', os.path.relpath(OUT, ROOT).replace(os.sep, '/'))
    elif '--check' in sys.argv:
        cur = io.open(OUT, encoding='utf-8').read() if os.path.exists(OUT) else None
        if cur != fragment():
            print('core/script/30-script-eternian.js is behind the chart: python3 core/script/eternian.py --write')
            sys.exit(1)
        print('core/script/30-script-eternian.js is current')
    else:
        sys.stdout.reconfigure(encoding='utf-8')
        print(fragment())
