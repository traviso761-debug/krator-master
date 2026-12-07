#!/usr/bin/env python3
"""Headless check for the Xanadu kit's own sheet (build.py; the checks are kits/iziz-vernacular/sheet_verify.py's, on
tools/harness.py):

    python3 verify.py dist/xanadu.html --assert [--views "Opening|Overview"] [--all-views] [--only key1,key2] [--out shots]

The trades table (src/89-xa-trades.js, XA_TRADES) is checked against the Voth census by tools/check_trades.py, as Xanadu's
verify.py did. The kit's own invariants (FORT_JS, settlements/strongwall/PLAN.md section 5, 2026-11-16):
  fort-plans   every size of the Xanadui fort plans to XFORT's rules (src/80f-xa-fort-data.js; tests/test-fort.js is its
               node test with the negatives)
  fort-walks   every standing fort's wall walks and stairs (core/walk) reached from its stairs' feet (xfReach), with a
               negative: a walk no stair meets, on a walk of its own, is caught
The damaged and ruined forts are watched by core/ruins (targets/sheet/91u-xasheet-ruins.js): the harness's ruins asserts.

The modular temples' page (build.py --temples; PLAN-MODULAR-TEMPLES.md) has its own invariants in place of the fort's:

    python3 verify.py dist/xanadu-temples.html --assert [--views "Crimson Order temples"] [--out shots]
    python3 verify.py dist/xanadu-halls.html --assert [--views "Masons hall portrait"] [--out shots]

  temple-records  every temple on the page carries its record (G.userData.xtemple) and the record keeps every rule
                  (XTEMPLE.validate); the nine rows are there (no Order and the eight); with a negative: a crown's part in
                  the nave's slot is caught
  temple-plans    every plan (axial, tower, domed, stacked) and every crown part is drawn somewhere on the page
  temple-halls    every hall's catalog pieces were built (none missing from the bundle, none failed), the seats drawn are the
                  seats its record counts, and no piece stands in a nave's aisle"""
import os, sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'iziz-vernacular'))
import sheet_verify   # noqa: E402

FORT_JS = r"""()=>{const R=[];if(typeof XFORT==='undefined')return [{name:'fort-plans',ok:false,detail:'XFORT missing (src/80f-xa-fort-data.js)'}];
 {const bad=[];for(const s of['watch','march','gate'])XFORT.check(XFORT.plan({size:s})).forEach(f=>bad.push(s+': '+f));
  R.push({name:'fort-plans',ok:!bad.length,detail:bad.length?bad.slice(0,4).join(' | '):'watch, march and gate keep every rule'});}
 {const Q=xfReach()||[],bad=Q.filter(q=>!q.floors||q.unreached.length||q.capped);
  /* the negative: a walk with a stair, and a second walk no stair meets, on a walk of its own */
  const W=KWALK.create(),tag='fort:neg';W.strip({a:[0,0,0],b:[8,0,6],w:1.3,name:'stair',tag});W.strip({a:[8,0,6],b:[30,0,6],w:2,name:'wall walk',tag});
  W.strip({a:[0,20,6],b:[30,20,6],w:2,name:'wall walk',tag});
  const N=xfReach(W,[{key:'neg',v:0,state:'kept',tag,feet:[[.3,.1,0]],box:[-6,36,-6,26]}])[0],negOk=N.unreached.length===1&&N.reached===2;
  R.push({name:'fort-walks',ok:Q.length>0&&!bad.length&&negOk,detail:(bad.length?'unreached: '+bad.map(q=>q.key+' v'+q.v+' '+q.unreached.slice(0,3).join(',')).join(' | ')
   :Q.map(q=>q.key.replace('xa_fort_','')+' '+q.state+' '+q.reached+'/'+q.floors).join(', '))+'; the negative '+(negOk?'catches a walk no stair meets':'FAILED: '+JSON.stringify(N))});}
 return R;}"""

TEMPLE_JS = r"""()=>{const R=[],Ts=[];if(typeof XTEMPLE==='undefined')return [{name:'temple-records',ok:false,detail:'XTEMPLE missing (extra/88w-xt-temple-record.js)'}];
 scene.traverse(o=>{if(o.userData&&o.userData.xtemple)Ts.push(o.userData.xtemple);});
 {const bad=[];for(const T of Ts){const v=XTEMPLE.validate(T);if(v.length)bad.push(T.id+': '+v[0]);}
  const orders=new Set(Ts.map(T=>T.style.order||'none'));
  const neg=Ts.length?XTEMPLE.validate(XTEMPLE.edit(Ts[0],{slot:'crown.nave',part:'gyaphib3'})).length>0:false;
  R.push({name:'temple-records',ok:Ts.length>0&&!bad.length&&orders.size===9&&neg,detail:bad.length?bad.slice(0,4).join(' | ')
   :Ts.length+' temples, '+orders.size+' of 9 rows, every rule kept; the negative '+(neg?'catches a crown in the nave\'s slot':'FAILED')});}
 {const plans={},crowns={};for(const T of Ts){plans[T.frame.kind]=(plans[T.frame.kind]||0)+1;crowns[T.slots.crown]=(crowns[T.slots.crown]||0)+1;}
  const noPlan=XTEMPLE.PLANS.filter(p=>!plans[p]),noCrown=Object.keys(XTEMPLE.PARTS).filter(p=>XTEMPLE.PARTS[p].slot==='crown'&&!crowns[p]);
  /* the halls: every catalog piece the layouts place was built (none missing from the bundle, none failed), each hall's seats
     drawn are the seats its record counts, and no hall's layout puts a piece on the axis (a negative: one set down there is caught) */
  {const F=window._templeFurn||{},Hs=(typeof XT_HALLS!=='undefined')?XT_HALLS:[],off=[];let want=0;
   for(const h of Hs){const T=Ts.find(t=>t.id===h.id);if(!T){off.push(h.id+': no record');continue;}if(h.seats!==XTEMPLE.seats(T))off.push(h.id+': '+h.seats+' seats drawn, '+XTEMPLE.seats(T)+' counted');
    want+=h.hall.items.filter(i=>i.kind==='piece').length;
    for(const i of h.hall.items)if(i.kind==='piece'&&i.room==='nave'&&i.layer!=='gallery'&&Math.abs(i.x)<.7)off.push(h.id+': '+i.key+' in the aisle');}
   const ok=Hs.length>0&&F.on&&!(F.missing||[]).length&&!(F.errors||[]).length&&F.pieces===want&&!off.length;
   R.push({name:'temple-halls',ok,detail:off.length?off.slice(0,4).join(' | '):Hs.length+' halls, '+F.pieces+' of '+want+' catalog pieces built'+((F.missing||[]).length?'; not in the bundle: '+F.missing.join(', '):'')+((F.errors||[]).length?'; failed: '+F.errors.slice(0,3).join(' | '):'')});}
  R.push({name:'temple-plans',ok:!noPlan.length&&!noCrown.length,detail:'plans '+JSON.stringify(plans)+'; crowns '+JSON.stringify(crowns)+(noCrown.length?'; not drawn on this page: '+noCrown.join(', '):'')});}
 return R;}"""

HALL_JS = r"""()=>{const R=[];if(typeof XHALL==='undefined'||typeof XH_SITES==='undefined')return [{name:'hall-records',ok:false,detail:'XHALL missing (extra/88za-xh-hall-record.js)'}];
 const S=XH_SITES,kinds={},frames={},owners=new Set();
 {const bad=[];for(const q of S){const v=XHALL.validate(q.H);if(v.length)bad.push(q.id+': '+v[0]);kinds[q.H.style.kind]=(kinds[q.H.style.kind]||0)+1;frames[q.H.frame.kind]=(frames[q.H.frame.kind]||0)+1;owners.add(q.H.style.owner);}
  const neg=(()=>{const H=JSON.parse(JSON.stringify(S[0].H));H.frame.gate.w=1;return XHALL.validate(H).length>0;})();
  R.push({name:'hall-records',ok:S.length>0&&!bad.length&&kinds.guild>0&&kinds.company>0&&kinds.bourse>0&&frames.hallyard>0&&frames.court>0&&neg,detail:bad.length?bad.slice(0,4).join(' | ')
   :S.length+' halls of '+owners.size+' owners ('+JSON.stringify(kinds)+', '+JSON.stringify(frames)+'), every rule kept; the negative '+(neg?'catches a gate too narrow':'FAILED')});}
 /* the layouts: every room of every hall takes what it is counted to hold, and has a lamp; every catalog piece a cut hands over was built */
 {const bad=[];let things=0,want=0;for(const q of S){const f=XHALL.layoutFaults(q.H,q.layout).concat(XHALL.lightFaults(q.H,null,q.layout));if(f.length)bad.push(q.id+': '+f[0]);things+=q.layout.items.length;want+=q.pieces;}
  const F=window._templeFurn||{},ok=!bad.length&&F.on&&!(F.missing||[]).length&&!(F.errors||[]).length&&F.pieces===want&&want>0;
  R.push({name:'hall-layouts',ok,detail:bad.length?bad.slice(0,4).join(' | '):things+' things set down in '+S.length+' halls; '+F.pieces+' of '+want+' catalog pieces built in the cuts'+((F.missing||[]).length?'; not in the bundle: '+F.missing.join(', '):'')+((F.errors||[]).length?'; failed: '+F.errors.slice(0,3).join(' | '):'')});}
 return R;}"""

if __name__ == '__main__':
    if any(os.path.basename(a).startswith('xanadu-halls') for a in sys.argv[1:]):
        sheet_verify.run('xanadu', extra=HALL_JS)
    elif any(os.path.basename(a).startswith('xanadu-temples') for a in sys.argv[1:]):
        sheet_verify.run('xanadu', extra=TEMPLE_JS)
    else:
        sheet_verify.run('xanadu', census=True, extra=FORT_JS)
