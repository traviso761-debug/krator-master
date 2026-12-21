#!/usr/bin/env python3
"""Headless check for the Yuni kit's sheet (kits/yuni/README.md, "Its own sheet"); sheetverify.py has the asserts.

  python3 verify.py dist/yuni-chapters.html --assert      # the Order's chapterhouses (build.py --chapters)
  python3 verify.py dist/yuni-frontier.html --assert      # the frontier homesteads (build.py --frontier)
  python3 verify.py [dist/yuni.html] [--assert] [--views "Whole sheet|Wealthy compounds"] [--all-views] [--eval "()=>..."]
                    [--out shots] [--size 1280x800] [--no-cache]
"""
import os, sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools'))
import harness  # noqa: F401  (at the top: the verify wrapper, the stall watchdog and the verify cache)
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import sheetverify, sheetbuild, yunikit

# the sites page's own checks (extra/59s YSITES.check on the records the page drew; every record's piece built and registered with the
# footprint its ASSET declares; the sites' rules, each with its negative run on a faulted copy of the record)
SITES_JS = r"""()=>{const R=[],Y=window.YSITES,L=(window.YS_SITES||{}).list||[],A=window._api;
 if(!Y||!L.length)return [{name:'sites-drawn',ok:false,detail:'no YSITES on the page'}];
 L.forEach(S=>{const items=A.SHEET_ITEMS.filter(it=>it.site===S.id),miss=[],dims=[];
  S.pieces.forEach(p=>{const it=items.find(i=>i.piece===p.id);if(!it||!it.bid||!A.FIX.byId[it.bid])miss.push(p.id);
   const a=window.YS_SITES.dims[p.key];if(!a||Math.abs(a[0]-p.w)>1e-6||Math.abs(a[1]-p.d)>1e-6)dims.push(p.key);});
  R.push({name:'site-drawn '+S.id,ok:!miss.length&&!dims.length&&items.length===S.pieces.length,detail:S.pieces.length+' pieces, '+items.length+' drawn and registered'+(miss.length?'; missing '+miss.slice(0,5).join(', '):'')+(dims.length?'; dims differ '+[...new Set(dims)].join(', '):'')});
  const P=Y.check(S);R.push({name:'site-rules '+S.id,ok:!P.length,detail:P.length?P.slice(0,6).join(' | '):'every rule holds ('+S.pieces.length+' pieces)'});});
 const H=Y.rangerHQ(),t=H.pieces.find(p=>p.key==='site_watch_tower'&&p.x>60);H.pieces.push(Object.assign({},t,{id:'neg.block',key:'rich_tower_house',kind:'building',role:'neg',x:t.x+20,z:t.z,w:14,d:14,h:29,y:0}));
 const Q=Y.lasso();Q.pieces.filter(p=>p.group==='geomancers').forEach(p=>{p.x-=70;});
 const nb=Y.check(H).some(s=>/looks east/.test(s)),nl=Y.check(Q).some(s=>/apart/.test(s));
 /* S2 and S3 (2026-12-21): a Downback house on the wrong bench, the highway lifted off its ramp, Upsprings' spring 300 m off,
    a Spindle Fan homestead above the leat */
 const D1=Y.downback();D1.pieces.find(p=>p.role==='house').y=8;const D2=Y.downback();D2.ways[0].pts[4][2]=12;
 const U1=Y.upsprings();U1.pieces.find(p=>p.kind==='spring').z=-300;const F1=Y.spindleFan();F1.pieces.find(p=>p.key==='site_homestead').z=-30;
 const nd=Y.check(D1).some(s=>/stands at/.test(s)),ng=Y.check(D2).some(s=>/off grade|climbs/.test(s)),nu=Y.check(U1).some(s=>/spring lies/.test(s)),nf=Y.check(F1).some(s=>/downhill side/.test(s));
 /* S4 to S6: a Darling claim inside the wall, Ostrukh's lake moved off its quay, a pumpjack among Bissa's lines */
 const G1=Y.darling();const gc=G1.pieces.find(p=>p.role==='claim');gc.x=-20;gc.z=-50;const O1=Y.ostrukh();O1.pieces.filter(p=>p.key==='site_water').forEach(p=>{p.z+=10;});
 const B1=Y.bissa();const bj=B1.pieces.find(p=>p.role==='pumpjack');bj.x=30;bj.z=18;
 const n4=Y.check(G1).some(s=>/outside the wall/.test(s)),n5=Y.check(O1).some(s=>/meet the water/.test(s)),n6=Y.check(B1).some(s=>/within 30 m/.test(s));
 /* the rooms (extra/59u-59v, 66: Travis 2026-12-15 "build interiors"): every building with a 59u block has its rooms planned and
    furnished, one room a cell, none empty, every home passing the residence rule, no catalog key missing */
 const RB=window.YSROOMS,F=window.YSF;
 if(!RB||!F||!F.useInteriors)R.push({name:'site-interiors',ok:false,detail:'no YSROOMS or YSF with the interiors on'});
 else{const want=A.SHEET_ITEMS.filter(it=>RB.BLOCKS[it.key]).length,H=F.houses,bad=H.filter(h=>h.rooms!==RB.cells(h.key).length||h.empty.length),miss=Object.keys(F.missing||{});
  const rooms=H.reduce((a,h)=>a+h.rooms,0),pieces=H.reduce((a,h)=>a+h.pieces,0);
  R.push({name:'site-interiors',ok:H.length===want&&!bad.length&&!F.fails.length&&!miss.length,
   detail:H.length+' of '+want+' buildings planned, '+rooms+' rooms, '+pieces+' pieces'+(bad.length?'; short: '+bad.slice(0,4).map(h=>h.key+' '+h.empty.join(',')).join(' | '):'')+(F.fails.length?'; residence: '+F.fails.slice(0,3).join(' | '):'')+(miss.length?'; missing keys '+miss.slice(0,5).join(', '):'')});}
 R.push({name:'site-negatives',ok:nb&&nl&&nd&&ng&&nu&&nf&&n4&&n5&&n6,detail:'a 29 m tower east of the east wall tower '+(nb?'is caught':'is NOT caught')+'; the compounds pushed together '+(nl?'are caught':'are NOT caught')+
  '; a house on the wrong bench '+(nd?'is caught':'is NOT caught')+'; the highway off its ramp '+(ng?'is caught':'is NOT caught')+'; the spring 300 m off '+(nu?'is caught':'is NOT caught')+'; a homestead above the leat '+(nf?'is caught':'is NOT caught')+
  '; a claim inside Darling\'s wall '+(n4?'is caught':'is NOT caught')+'; Ostrukh\'s lake off its quay '+(n5?'is caught':'is NOT caught')+'; a pumpjack among Bissa\'s lines '+(n6?'is caught':'is NOT caught')});
 return R;}"""

if __name__ == '__main__':
    if any(os.path.basename(x).startswith('yuni-chapters') for x in sys.argv[1:]):   # build.py --chapters: the halls' checks (chapters mode)
        sys.path.insert(0, os.path.join(HERE, '..', 'iziz-vernacular'))
        import hall_verify
        sys.exit(sheetverify.main(HERE, 'yuni-chapters.html', yunikit.FILES + yunikit.MOD + yunikit.FRONTIER, sheetbuild.YUNI_ENGINE, extra=hall_verify.hall_js('YUHALL', chapters=True)))
    if any(os.path.basename(x).startswith('yuni-sites') for x in sys.argv[1:]):   # build.py --sites: every Yuni site from its records
        sys.exit(sheetverify.main(HERE, 'yuni-sites.html', yunikit.FILES + yunikit.MOD + yunikit.FRONTIER, sheetbuild.YUNI_ENGINE, extra=SITES_JS))
    if any(os.path.basename(x).startswith('yuni-frontier') for x in sys.argv[1:]):   # build.py --frontier: the homesteads' sheet
        sys.exit(sheetverify.main(HERE, 'yuni-frontier.html', yunikit.FILES + yunikit.MOD + yunikit.FRONTIER, sheetbuild.YUNI_ENGINE))
    sys.exit(sheetverify.main(HERE, 'yuni.html', yunikit.FILES + yunikit.MOD + yunikit.FRONTIER, sheetbuild.YUNI_ENGINE))   # FRONTIER: in src/, on its own page
