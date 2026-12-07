#!/usr/bin/env python3
"""The halls pages' own checks, for every kit that draws its halls with vnhDraw (extra/87ha-vnh-hall-draw.js): the Iziz
Vernacular's and the Iron Republic's (kits/highlands/verify.py imports this). hall_js(engine, reuse) gives the JS function
sheet_verify.run(extra=...) runs on the page after the sheet's checks:

    hall-records   every hall on the page keeps every rule of its spec (KHALL.PLAN_RULES and the kit's cap); guilds, companies
                   and a bourse are all shown, in both new-built frames; a gate too narrow is caught (the negative)
    hall-layouts   every room takes what it is counted to hold and has a lamp; every catalog piece a cut hands over was built
    hall-reuse     (reuse=True) the Watch and the Reliquary are fitted into their Ancient shells: every room on whole bays
                   inside the skin, on a floor the shell has; a room pushed through the skin is caught (the negative)
"""

_JS = r"""()=>{const R=[],E=typeof %(E)s==='undefined'?null:%(E)s;if(!E||typeof VNH_SITES==='undefined')return [{name:'hall-records',ok:false,detail:'%(E)s or VNH_SITES missing'}];
 const S=VNH_SITES,kinds={},frames={},owners=new Set();
 {const bad=[];for(const q of S){const v=E.validate(q.H);if(v.length)bad.push(q.id+': '+v[0]);kinds[q.H.style.kind]=(kinds[q.H.style.kind]||0)+1;frames[q.H.frame.kind]=(frames[q.H.frame.kind]||0)+1;owners.add(q.H.style.owner);}
  const neg=(()=>{const H=JSON.parse(JSON.stringify(S[0].H));H.frame.gate.w=1;return E.validate(H).length>0;})();
  R.push({name:'hall-records',ok:S.length>0&&!bad.length&&kinds.guild>0&&kinds.company>0&&kinds.bourse>0&&frames.hallyard>0&&frames.court>0&&neg,detail:bad.length?bad.slice(0,4).join(' | ')
   :S.length+' halls of '+owners.size+' owners ('+JSON.stringify(kinds)+', '+JSON.stringify(frames)+'), every rule kept; the negative '+(neg?'catches a gate too narrow':'FAILED')});}
 {const bad=[];let things=0,want=0;for(const q of S){const f=E.layoutFaults(q.H,q.layout).concat(E.lightFaults(q.H,null,q.layout));if(f.length)bad.push(q.id+': '+f[0]);things+=q.layout.items.length;want+=q.pieces;}
  const F=window._hallFurn||{},ok=!bad.length&&F.on&&!(F.missing||[]).length&&!(F.errors||[]).length&&F.pieces===want&&want>0;
  R.push({name:'hall-layouts',ok,detail:bad.length?bad.slice(0,4).join(' | '):things+' things set down in '+S.length+' halls; '+F.pieces+' of '+want+' catalog pieces built in the cuts'+((F.missing||[]).length?'; not in the bundle: '+F.missing.join(', '):'')+((F.errors||[]).length?'; failed: '+F.errors.slice(0,3).join(' | '):'')});}
 if(%(reuse)s){const U=S.filter(q=>q.H.frame.kind==='reuse'),shells=new Set(U.map(q=>q.H.frame.shell.id)),bad=[];let rooms=0;
  for(const q of U){const F=q.H.frame;for(const r of F.rooms)if(r.range==='shell'){rooms++;if(r.level>=F.shell.levels.length)bad.push(q.id+': '+r.id+' on a floor the shell lacks');}}
  const neg=(()=>{const q=U[0];if(!q)return false;const H=JSON.parse(JSON.stringify(q.H)),r=H.frame.rooms.find(r=>r.range==='shell');if(!r)return false;r.x0-=30;r.x1+=30;return E.validate(H).length>0;})();
  R.push({name:'hall-reuse',ok:shells.has('police_station')&&shells.has('laboratory')&&!bad.length&&rooms>0&&neg,detail:bad.length?bad.slice(0,3).join(' | ')
   :U.length+' halls in Ancient shells ('+Array.from(shells).join(', ')+'), '+rooms+' rooms on the shells\' bays; the negative '+(neg?'catches a room through the skin':'FAILED')});}
 return R;}"""


def hall_js(engine, reuse=False):
    return _JS % {'E': engine, 'reuse': 'true' if reuse else 'false'}
