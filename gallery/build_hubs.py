#!/usr/bin/env python3
"""Assemble the Hubs' own gallery in gallery/hubs-site/: the Ancients kit's robot hubs, Hub 01 (target hub01) and Hub 02
with the Ancient Mines (target hub02), published as their own artifact (gallery/README.md, "The Hubs: their own
artifact"). Krator Worlds G-H, where they sort, had no room; its index has a card for each that opens this one
(build_gallery.py, LINKED).

Usage:  python3 gallery/build_hubs.py [--out DIR]

The pages are used as built (kits/ancients: python3 build.py). Each page loads the kit's library pack
(ancients.tex.ancients.js, copied beside the pages once by build_gallery.bundle()) and its robots' pieces from
<page>-kchar/ beside it (build.py KCHAR_TARGETS), copied as they are. Then publish the folder with publish_files.
"""
import json, os, re, shutil, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_gallery as bg

OUT = os.path.join(bg.HERE, 'hubs-site')
DIST = 'kits/ancients/dist'
WORLDS_URL = 'https://claude.ai/artifact/UhTfQ2kioZEbrzZR1agHv9'   # Krator Worlds (gallery/README.md)

HUBS = bg.HUBS   # slug, name, blurb (build_gallery.py, beside LINKED)

LEDE = ("The Ancients' robot hubs: Hub 01, running and abandoned, and Hub 02 with the Ancient Mines, burnt out. Each page "
        'generates its world in your browser with Three.js, so allow a few seconds. <strong>Drag to orbit, scroll to '
        'zoom;</strong> each page has preset views and an inspector. A desktop browser is recommended.')
SEARCH = ("<meta name=\"claude:search\" content=\"Krator gallery: the Ancients' robot hubs, Hub 01 and Hub 02 with the "
          "Ancient Mines, as 3D worlds\">")
BACK = ('  <div class="hub">\n    <div class="col">\n      <h2>Krator Worlds</h2>\n'
        '      <a class="btn" href="%s" target="_blank" rel="noopener"><b>Krator Worlds<i aria-hidden="true">&nearr;</i></b>'
        '<span>Every other settlement, building kit and biome built so far, and the scale model of the continent.</span></a>\n'
        '    </div>\n  </div>\n' % WORLDS_URL)


def main():
    site = os.path.abspath(bg.arg('--out') or OUT)
    dist = os.path.join(bg.ROOT, DIST)
    if os.path.isdir(site):
        shutil.rmtree(site)
    worlds = os.path.join(site, 'worlds')
    os.makedirs(worlds)
    items = []
    for slug, name, blurb in HUBS:
        src = os.path.join(dist, slug + '.html')
        if not os.path.isfile(src):
            sys.exit('build_hubs.py: %s/%s.html is not built (python3 build.py in kits/ancients)' % (DIST, slug))
        html = bg.bundle(src, bg.THREE_CDN, worlds)
        with open(os.path.join(worlds, slug + '.html'), 'w', encoding='utf-8', newline='\n') as fh:
            fh.write(html)
        shutil.copytree(os.path.join(dist, slug + '-kchar'), os.path.join(worlds, slug + '-kchar'))
        size = sum(os.path.getsize(f) for r, _, fs in os.walk(worlds) for f in [os.path.join(r, x) for x in fs]
                   if os.path.relpath(f, worlds).replace(os.sep, '/').startswith((slug + '.', slug + '-kchar/', 'ancients.tex.')))
        items.append({'section': 'arcology', 'slug': slug, 'name': name, 'blurb': blurb, 'mb': round(size / 1048576, 1),
                      'source': '%s/%s.html' % (DIST, slug), 'tag': 'new'})
    tpl = open(os.path.join(bg.HERE, 'index.template.html'), encoding='utf-8').read()
    page = tpl.replace('<title>Krator Worlds</title>', '<title>Krator Worlds: the Hubs</title>\n' + SEARCH, 1)
    page = page.replace('<h1>Krator Worlds</h1>', '<h1>The Hubs</h1>', 1)
    page = re.sub(r'<p class="lede">.*?</p>', lambda m: '<p class="lede">%s</p>' % LEDE, page, count=1, flags=re.S)
    page = re.sub(r'<!--HUB-->.*?<!--/HUB-->\n', lambda m: BACK, page, count=1, flags=re.S)
    page = page.replace('/*ENTRIES*/[]', json.dumps(items, ensure_ascii=False)).replace('/*SECTIONS*/[]', '[]')
    for want in ('the Hubs</title>', 'claude:search', 'class="btn"', '"slug": "hub02"'):
        if want not in page:
            sys.exit('build_hubs.py: the template changed; "%s" did not go in' % want)
    with open(os.path.join(site, 'index.html'), 'w', encoding='utf-8', newline='\n') as fh:
        fh.write(page)
    n = sum(len(fs) for _, _, fs in os.walk(worlds))
    total = sum(os.path.getsize(os.path.join(r, f)) for r, _, fs in os.walk(worlds) for f in fs)
    print('wrote %s/: %d pages, %d files in worlds/, %.1f MB' % (
        os.path.relpath(site, bg.ROOT).replace(os.sep, '/'), len(items), n, total / 1048576))


if __name__ == '__main__':
    main()
