#!/usr/bin/env python3
"""Verify the Oidong Valley and High Rift region of the open world (PLAN.md).

    python3 verify.py dist/oidong-highrift.html --assert [--views 0,1,4] [--out DIR]
    python3 verify.py dist/oidong-highrift.html --list

On the GPU (KRATOR_GL=gpu, under tools/harness.py lock --lane auto) the harness's universal asserts name the renderer.
The checks, each with a negative:
  - the world's own (core/world/91-world-probe.js, round Longsong's village Lho): order-free seeding, the land continuous,
    nothing in water or outside the region, spacing across tiles, the rivers that carry water, the villages' roads on
    the land at their grade, nothing growing on a road or a village, no NaN;
  - the region: each site where the cut put it (Longsong px 1228.88,1621.23 in the 'oidong valley' with the Oidong kit; the
    Singing Gjar 1572,1643, the Mirror Grange 1430,1644 and the Caldron House 1366,1668 in the 'high rift' with the High
    Rift kit), on dry land (the negative reads Longsong at the Gjar's spot, where the Oidong kit does not grow);
  - the sites (core/world/88s-world-sites.js _sites.checks): the baked plan is the plan made again in the browser, every
    village and house whole, its buildings apart and on good ground, every road at its lane end, every village cleared
    of flora, tagged and drawn with the kit's pieces (each with its negative);
  - the resources (core/world/verify_world.py) and the propose tool.
"""
import argparse, asyncio, json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'tools'))
import harness  # noqa: F401
from harness import verify_page, Abort
sys.path.insert(0, os.path.join(HERE, '..', '..', 'core', 'world'))
import verify_world as VW  # noqa: E402  (the resources' and proposals' checks every region shares)
try:
    sys.stdout.reconfigure(encoding='utf-8')
except Exception:
    pass

APPLIES = {'flora placement is seeded by cell (order-free)': 'kits', 'nothing roots in the water or outside the region': 'kits',
           'trees keep their spacing, across tile edges': 'kits', 'the named rivers carry water to their mouths': 'rivers',
           'the highways lie on the land and keep their grade': 'roads', 'nothing grows on a highway or in a town': 'kits'}
HAS = "({kits:WORLD_KITS.length>0,rivers:(WORLD_DATA.meta.rivers||[]).length>0,roads:!!WORLD_DATA.roads,towns:!!WORLD_DATA.towns})"
REGION = r"""(neg)=>{const R=[],M=WORLD_DATA.meta,bad=[],lines=[];
 const want={sq80bzd7ep:{px:[1228.88,1621.23],biome:'oidong valley',kit:'oidong'},ssinggjar01:{px:[1572,1643],biome:'high rift',kit:'highrift'},
  smirrorgrange01:{px:[1430,1644],biome:'high rift',kit:'highrift'},scaldronhouse01:{px:[1366,1668],biome:'high rift',kit:'highrift'}};
 for(const id in want){const S=(M.sites||[]).find(s=>s.id===id),W=want[id];if(!S){bad.push('no site '+id);continue;}
  const L=(M.sites||[]).find(s=>s.id==='ssinggjar01'),moved=neg==='site'&&id==='sq80bzd7ep'&&L;   /* the negative: Longsong read at the Gjar's spot, in the High Rift */
  const x=moved?L.x:S.x,z=moved?L.z:S.z,k=WORLD_KITS.findIndex(q=>q.name===W.kit);
  if(S.px!==W.px[0]||S.py!==W.px[1])bad.push(S.name+' at px '+S.px+','+S.py);
  if(!WORLD.inside(x,z)){bad.push(S.name+' outside the cut');continue;}
  const A=WORLD.at(x,z),b=WORLD.biomeAt(x,z),w=WORLD.kitW(k,x,z);
  if(!(A.depth<0))bad.push(S.name+' in water');if(!b||b.name.toLowerCase()!==W.biome)bad.push(S.name+' in '+(b&&b.name));if(!(w>.5))bad.push(S.name+': the '+W.kit+' kit weighs '+w.toFixed(2));
  lines.push(S.name+' px '+S.px+','+S.py+' in '+(b&&b.name)+' ('+W.kit+' '+w.toFixed(2)+')');}
 R.push({name:'the region: each site where the cut put it, on dry land, its kit growing there',ok:!bad.length,detail:bad.length?bad.join('; '):lines.join('; ')});
 return R;}"""


def say(r, neg=None):
    if neg is None:
        print(('  PASS  ' if r['ok'] else '  FAIL  ') + r['name'] + ' : ' + r['detail'])
        return not r['ok']
    print(('  PASS  ' if not r['ok'] else '  MISSED') + ' negative (' + neg + ') ' + r['name'] + ' : ' + r['detail'])
    return r['ok']


async def run(a):
    os.makedirs(a.out, exist_ok=True)
    async with verify_page(a.html, here=HERE, size=a.size, settle_ms=0,
                           ready_js="typeof CAM==='object'&&CAM&&window._api&&window._sites") as V:
        pg, errs, fails = V.page, V.errs, V.fails
        pg.set_default_timeout(900000)
        if not V.ready:
            print('timed out waiting for the page to build'); fails.append('build timeout')
        panel = await pg.evaluate("document.getElementById('errs').textContent")
        if panel:
            print('ERROR PANEL:', panel[:1500]); fails.append('error panel'); raise Abort(1)
        if a.list:
            print('\n'.join(await pg.evaluate('_api.views()'))); raise Abort(0)
        print('settle:', json.dumps(await pg.evaluate('_api.settle(240000)')))
        if a.assert_:
            has = await pg.evaluate(HAS)
            # the world's checks read the flora round the camera: over Longsong's village Lho, settled
            await pg.evaluate("(()=>{const S=WORLD_DATA.sites.sites.find(s=>s.name==='Longsong'),V=S.hamlets.find(h=>/lho$/.test(h.id));CAM.setView(V.site.x+1500,V.site.z+1500,400,.78,-.25);})()")
            await pg.evaluate('_api.settle(240000)')
            print("--- the world's checks (core/world/91-world-probe.js, round Longsong's village Lho) ---")
            for r in await pg.evaluate('_api.hostChecks()'):
                need = APPLIES.get(r['name'])
                if need and not has[need]:
                    print('  n/a   ' + r['name'] + ' : this region has no ' + need + ' yet'); continue
                if say(r): fails.append(r['name'])
            await VW.negatives(pg, has, fails)   # the world's negatives, each must fail (core/world verify_world.py; S3-26)
            print('--- the region ---')
            for neg in (None, 'site'):
                for r in await pg.evaluate(REGION, neg):
                    if say(r, neg): fails.append(('negative ' + neg + ' ' if neg else '') + r['name'])
            print('--- the sites (core/world 48s, 88s: the baked plan) ---')
            for r in await pg.evaluate('_sites.checks()'):
                if say(r): fails.append(r['name'])
            for neg, key in (('plan', 'the baked plan'), ('ground', "on the world's ground"), ('clear', 'cleared of flora')):
                r = [x for x in await pg.evaluate('_sites.checks(%r)' % neg) if key in x['name']][0]
                if say(r, neg): fails.append('negative ' + neg)
            print("--- the village houses' rooms (core/hamlet/rooms, src/88t: seated over their ground, furnished near the eye) ---")
            await pg.evaluate("(()=>{const S=WORLD_DATA.sites.sites.find(s=>s.name==='Longsong'),V=S.hamlets.find(h=>/lho$/.test(h.id));CAM.setView(V.site.x+60,V.site.z+60,40,.78,-.25);})()")
            await pg.evaluate('_api.settle(240000)')
            for r in await pg.evaluate('_hamletRooms.checks ? _hamletRooms.checks() : [{name:"hamlet-rooms",ok:false,detail:"_hamletRooms.checks missing (src/88t)"}]'):
                if say(r): fails.append(r['name'])
            for i, outside in ((0, False), (1, False), (0, True)):   # a furnished room seen from inside, and a house at its flight
                v = await pg.evaluate('_hamletRooms.view ? _hamletRooms.view(%d,%s) : null' % (i, 'true' if outside else 'false'))
                if not v:
                    print('  FAIL  hamlet-rooms-view : no drawn walled room to look at'); fails.append('hamlet-rooms-view')
                else:
                    await pg.evaluate('_api.settle(60000)')
                    out = os.path.join(a.out, 'room-%s-%d.png' % ('house' if outside else 'in', i))
                    await V.shot(out, view='room-%s-%d' % ('house' if outside else 'in', i))
                    print('room shot %s: %s %s' % (out, v['id'], v['key']))
                    # the room's light (88t INDOOR LIGHT): inside, its lamp on and the sun shut out; outside (the negative) neither
                    ind = await pg.evaluate('''async (out)=>{for(let t=0;t<60;t++){const I=_hamletRooms.indoor;if(out?I.k<.01:I.k>.99)break;await new Promise(r=>setTimeout(r,250));}
                      return {i:_hamletRooms.indoor,sun:HOST.sun.intensity,tex:_hamletRooms.untextured};}''', outside)   # the light eased in (or out) first
                    I = ind['i']
                    lit = I['k'] > .95 and I['lamp'] > .5 and I['room'] == v['id']
                    r = {'name': 'hamlet-rooms-lit (%s)' % ('outside, the negative' if outside else 'inside %s' % v['key']),
                         'ok': (not lit and I['k'] < .05) if outside else lit,
                         'detail': 'in room %r, indoor %.2f, lamp %.2f, door daylight %.2f, sun %.2f' % (I['room'], I['k'], I['lamp'], I['door'], ind['sun'])}
                    if say(r): fails.append(r['name'])
            ind = await pg.evaluate('_hamletRooms.untextured||[]')
            r = {'name': 'hamlet-rooms-textured', 'ok': not ind, 'detail': 'the liner in the Xanadu kit\'s library sets' + ('; missing: ' + ', '.join(ind) if ind else '')}
            if say(r): fails.append(r['name'])
            print('--- the bridges (core/world 42b, 88b: the links laid across the rivers) ---')
            for r in await pg.evaluate('_bridges.checks()'):
                if say(r): fails.append(r['name'])
            for neg, key in (('plan', 'every span a bridge'), ('water', 'the rivers run on')):
                r = [x for x in await pg.evaluate('_bridges.checks(%r)' % neg) if key in x['name']][0]
                if say(r, neg): fails.append('negative ' + neg)
        if a.assert_:
            await VW.resources(pg, V, a.out, fails)
        for v in [int(t) for t in a.views.split(',') if t.strip()]:
            await pg.evaluate('_api.go(%d)' % v)
            s = await pg.evaluate('_api.settle(240000)')
            out = os.path.join(a.out, 'view%02d.png' % v)
            await V.shot(out, view='view%02d' % v)
            print('view %d: %s  settle %s' % (v, out, s.get('ms') if isinstance(s, dict) else s))
        panel = await pg.evaluate("document.getElementById('errs').textContent")
        if panel: print('ERROR PANEL (after):', panel[:1500]); fails.append('error panel')
        if errs: print('PAGE ERRORS:', errs[:5]); fails.append('page errors')
    return V.exit()


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('html')
    ap.add_argument('--views', default='')
    ap.add_argument('--list', action='store_true')
    ap.add_argument('--assert', dest='assert_', action='store_true')
    ap.add_argument('--out', default='./shots')
    ap.add_argument('--size', default='1280x800')
    sys.exit(asyncio.run(run(ap.parse_args())))
