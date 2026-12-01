"""5.1 edit 39 (2026-11-29): the owner's lore of 2026-11-29 written into the model's records.

The live map's new pins and polygons (edit_539_live.json, read from the shared store) become default records with the
owner's notes. Five polygons the owner redrew under new ids replace the old ones, whose ids are retired. Four records
are renamed or retyped as on the live map. Reconcile key 5.1e39: regMerged (set the new ones, delete the retired ones),
SETT_ADDED and SETT_MOVED.

Run once: python tools/scale-model/edit_539_lore_records.py [--dry]
"""
import json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'model', 'src')
KEY = '5.1e39'
LIVE = json.load(open(os.path.join(HERE, 'edit_539_live.json'), encoding='utf-8'))
DATE = '2026-11-29'

# the polygons the owner redrew under a new id: new id -> old id
REDRAWN = {'rmwzq1pa88m7q': 'rmwx28eysqk2e',   # Veiled Mountains
           'rmwzq292w0qc9': 'rmw4wizrk66e1',   # silent vale
           'rmx1m5448gchj': 'rmw5ruqmv60t3',   # Realm of Dalab
           'rmx1neldts3fy': 'r27lowria01',     # Lower Ria Dynasty
           'rmx1oc3uori4t': 'rmv9g32xg2gqt'}   # Jimjam

IKKI = ("An Ikki: a coalition of rural villages and smaller towns united by a theological ethos (the owner, %s). " % DATE)
REG_NOTES = {
    'rmwzq42zszc94': "Region 177, redrawn by the owner (%s) over the SW outer wall's north end beside the Veiled Mountains; "
                     "more valleys carved in it, as in the Veiled Mountains (edit 39b)." % DATE,
    'rmx1nf77tfr5b': "Arc Head Republic: the premier republican Kuruneva city-state and merchant hub, Arc Head (560,107); "
                     "it trades by river with the Arch Tribes all the way down the Arch, in its rainforest interior (the owner, %s)." % DATE,
    'rmx1nhpy1ucz6': "Mo-Veche Republic: the most assimilated of the Kuruneva; built mostly from the Suudme kit (the owner, %s)." % DATE,
    'rmx1noz1z2bio': "The Hill People: independent and standoffish towards the river dynasties; their people and aesthetic are "
                     "still to be decided (the owner, %s)." % DATE,
    'rmx1njk3em7bi': IKKI + "The Tide Ikki is the most backward of them.",
    'rmx1ni8pak2gt': IKKI + "The Glorious Ikki is the most fanatical of them.",
    'rmx1ngefr9z1y': IKKI + "The Skeleton Ikki has the most republican and mercantile elements of them.",
    'rmx1ngwbd2nk1': IKKI + "Its town is Aku (821,107).",
    'rmx1o1nufnrdj': "The Arch Tribes of the Arch's rainforest interior, Arc Head's river-trade partners down the Arch (the owner, %s)." % DATE,
    'rmx1o58ngg89z': "The Fleetborn's ports of call (drawn by the owner, %s)." % DATE,
}
REG_NAMES = {'rmx1nhpy1ucz6': 'Mo-Veche Rep.', 'rmx1ngefr9z1y': 'Skeleton Ikki'}
RENAME_REG = {'r27yonnishr': 'Spear-Queens', 'rmwetizlzivnz': 'Shrouded Hills'}

TORQUE = ("The graveyard of dynasties: an Eternian city, then an Izizian one, then Eternian again, each time resettled at "
          "the height of imperial overreach and each time brought down by Yeti raids. Whoever holds Torque's basin can cut "
          "off or tax the White Pass caravan trade, so the Eternal State and the Yetis struggle for it without end; today "
          "it is a no-man's land, and the caravans stop in the ruins (the owner, %s)." % DATE)
NEEDLE = ("One of the four citadels, named for the cardinal directions, that the pioneers of the Society of the Needle "
          "keep (the owner, %s)." % DATE)
TUNNELS = "Monomer (548,460), Dimer (424,410) and Leng (490,554) were once linked by tunnels under the mountains"
PIN = {  # id: (polity, notes)
    'sx575v3pm5': (None, TORQUE),
    'sgj6dsvsx0': ('Empire of Iziz', "A failed Iziz veteran colony; since the empire collapsed a few Iziz settlers eke out "
                   "a living in and around its ruins (the owner, %s)." % DATE),
    'sl03a4q4f6': ('Jimjam', "Jimjam's furthest settlement, in the kinder parts of the basin to its north: about 500 people, "
                   "a fort and a caravan stop (the owner, %s)." % DATE),
    's5je984z4w': (None, "A robot hub like Hub 01, but destroyed. A tunnel network, an extension of the Line, joined it to "
                   "the arcology Hush House (225,1069), the Ancient Mines (168,1146) and the Line itself (the owner, %s)." % DATE),
    'sd2j4b315n': (None, "An arcology of the Ancients, joined to Hub 02 (112,1083) by the Line's tunnel network (the owner, %s)." % DATE),
    'spuu7hwk8j': (None, "The Ancient Mines, joined to Hub 02 (112,1083) by the Line's tunnel network (the owner, %s)." % DATE),
    'spkx2b91v8': ('Society of the Needle', NEEDLE),
    'su6kwtan9p': ('Society of the Needle', NEEDLE),
    'sd1wh4t99x': ('Society of the Needle', NEEDLE + " The South Citadel is not on the map yet."),
    'sbbosjej30': ('Arc Head Rep.', "The premier republican Kuruneva city and merchant hub, trading by river with the Arch "
                   "Tribes all the way down the Arch, in its rainforest interior (the owner, %s)." % DATE),
    'stt552ab4m': ('Aku Ikki', "The Aku Ikki's town (the owner, %s)." % DATE),
    's0muaat4nj': ('Ardent', "A few Ardent settlers, whom many call brigands (the owner, %s)." % DATE),
    'szi1cw29vx': ('Iron Republic', "A few Republic settlers: more legitimate than Broadknuckle's, with a smuggling, shady "
                   "element of their own (the owner, %s)." % DATE),
    'sx6hugoj3a': (None, "An arcology ruin. %s (the owner, %s)." % (TUNNELS, DATE)),
    's3h76edig2': (None, "An arcology ruin, where the Spear-Queens come from. %s (the owner, %s)." % (TUNNELS, DATE)),
    's9o1n70zuk': ('Free Clans', "Free Clan lake pirates (the owner, %s)." % DATE),
}
EXISTING = {  # pins already in the model whose records the lore changes: id -> fields
    'sevq8lqqjy': {'_note': "An arcology ruin. %s (the owner, %s)." % (TUNNELS, DATE)},
    'smoveche01': {'polity': 'Mo-Veche Rep.', '_note': "The most assimilated of the Kuruneva, built mostly from the Suudme kit (the owner, %s)." % DATE},
    'sriasound1': {'name': 'Floating City', 'type': 'inhabited ruin', '_note': "Renamed from Ria Sound, an inhabited ruin (the owner, %s)." % DATE},
    'svd298453u': {'type': 'town', '_note': "A town, no longer a city (the owner, %s)." % DATE},
}


def line_json(s, head):
    i = s.index(head) + len(head)
    j = s.index('\n', i)
    line = s[i:j].rstrip()
    assert line.endswith(';')
    return i, j, json.loads(line[:-1])


def main():
    dry = '--dry' in sys.argv
    fr = os.path.join(SRC, '51-region-store.js')
    s = open(fr, encoding='utf-8', newline='').read()
    if "krator.regMerged.%s'" % KEY in s:
        sys.exit('edit 39 has run already')
    i, j, regs = line_json(s, 'const defRegs = ')
    by = {r['id']: r for r in regs}
    put, dropped = [], []
    for lr in LIVE['regions']:
        rec = {'id': lr['id'], 'name': REG_NAMES.get(lr['id'], lr['name']), 'color': lr['color'], 'points': lr['points'],
               'kind': lr.get('kind') or 'biome', 'createdAt': lr.get('createdAt') or DATE + 'T00:00:00.000Z'}
        old = by.get(REDRAWN.get(lr['id'], ''))
        if old:
            rec['notes'] = ((old.get('notes') or '') + (' ' if old.get('notes') else '') +
                            'Redrawn by the owner on %s under this id (was %s).' % (DATE, old['id'])).strip()
            regs.remove(old)
            dropped.append(old['id'])
        else:
            rec['notes'] = REG_NOTES.get(lr['id'], 'Drawn by the owner on the live map (%s).' % DATE)
        if lr['id'] in by:
            by[lr['id']].update(rec)
        else:
            regs.append(rec)
        put.append(rec['id'])
    for rid, nm in RENAME_REG.items():
        by[rid]['notes'] = ((by[rid].get('notes') or '') + ' Renamed from %s to %s (the owner, %s).' % (by[rid]['name'], nm, DATE)).strip()
        by[rid]['name'] = nm
        put.append(rid)
    s = s[:i] + json.dumps(regs, ensure_ascii=False) + ';' + s[j:]
    block = ("      if(localStorage.getItem('krator.regMerged.%s')!=='1'){   /* %s: the owner's lore and polygons of %s (edit 39): "
             "five redrawn polygons take their new ids, the old ones retired */\n"
             "        [%s].forEach(id=>regions.delete(id));\n"
             "        [%s].forEach(id=>{ const d=defMap.get(id); if(d) regions.set(id,d); });\n"
             "        localStorage.setItem('krator.regMerged.%s','1');\n        localSave();\n      }\n") % (
        KEY, KEY, DATE, ','.join('"%s"' % x for x in dropped), ','.join('"%s"' % x for x in put), KEY)
    k_ = s.index("    }catch(e){}", s.index("krator.regMerged.5.1e24"))
    s = s[:k_] + block + s[k_:]

    fs = os.path.join(SRC, '60-settlements.js')
    t = open(fs, encoding='utf-8', newline='').read()
    i, j, setts = line_json(t, 'const defSetts = ')
    sby = {x['id']: x for x in setts}
    added, moved = [], []
    for lp in LIVE['settlements']:
        pol, note = PIN.get(lp['id'], (None, 'Placed by the owner on the live map (%s).' % DATE))
        rec = {'id': lp['id'], 'name': lp['name'], 'type': lp['type'], 'px': lp['px'], 'py': lp['py'], 'notes': note,
               'createdAt': lp.get('createdAt') or DATE + 'T00:00:00.000Z'}
        if pol:
            rec['polity'] = pol
        assert lp['id'] not in sby, lp['id']
        setts.append(rec)
        added.append(rec)
    # SETT_ADDED / SETT_MOVED records of earlier batches may hold a newer copy of an existing pin than defSetts
    for sid, ch in EXISTING.items():
        rec = sby[sid]
        for k, v in ch.items():
            if k != '_note':
                rec[k] = v
        rec['notes'] = ((rec.get('notes') or '') + ' ' + ch['_note']).strip()
        moved.append(rec)
    t = t[:i] + json.dumps(setts, ensure_ascii=False) + ';' + t[j:]
    for head, recs in (('const SETT_ADDED={\n', added), ('const SETT_MOVED={\n', moved)):
        k_ = t.index(head) + len(head)
        t = t[:k_] + "    '%s':%s,\n" % (KEY, json.dumps(recs, ensure_ascii=False)) + t[k_:]
    print('regions set', len(put), 'retired', dropped, '| pins added', len(added), 'changed', [m['name'] for m in moved])
    if not dry:
        open(fr, 'w', encoding='utf-8', newline='\n').write(s)
        open(fs, 'w', encoding='utf-8', newline='\n').write(t)
        json.dump({'edit': '5.1 edit 39: the owner\'s lore of %s in the records' % DATE, 'key': KEY, 'regions_set': put,
                   'regions_retired': {k: v for k, v in REDRAWN.items()}, 'pins_added': [a['name'] for a in added],
                   'pins_changed': [m['name'] for m in moved]},
                  open(os.path.join(HERE, 'edit_539_lore_records.report.json'), 'w', encoding='utf-8', newline='\n'),
                  ensure_ascii=False, indent=1)


if __name__ == '__main__':
    main()
