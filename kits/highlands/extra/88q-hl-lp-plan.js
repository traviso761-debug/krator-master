/* ================================================================= LAKE PIRATES: the planner (LPPLAN), records to primitives
   [G data]: plain records in, plain primitives out (NBHULK.P, as HLFRPLAN); no three.js, no DOM.
   kits/highlands/PLAN-LAKE-REAVERS.md step L1 and PLAN-BARGEWRECKERS.md step D1. A Reaver (LRMOD) or Bargewrecker (BWMOD)
   house is its frontier house planned by HLFRPLAN (88q-hl-fr-mod-plan.js, unedited: walls, rooms, real doors, yard), then
   its faction layer:
     LPPLAN.reaver(X)   the oar-hall's roof taken off and an upturned lye-boat laid over its cells; the stub tower's crown
                        taken off and a lookout deck laid on it; bronze on every door, ward-disc strings, the season post,
                        oar racks, nets, the soda flue, lye-bleached patches, soda bloom; shattered: every roof burned off
     LPPLAN.wrecker(X)  each hidden slot drawn as its face while masked, as itself once unmasked, on its side (N, E, W) of
                        the house; the kin's dress (a Republic whitewash band, a Free-Clan disc post); shattered: roofs burned
   Both return HLFRPLAN's {prims, lot, cuts, leaves, openings} with the layer's primitives added.
     LPPLAN.boat(kind, at, o) -> prims   the boats as records: 'lr_lyeboat' (16 m, clinker, 14 oars, square sail, bronze
                        sheathing and a bronze swivel gun), 'lr_lighter' (the captured Iziz lighter, grey), 'bw_uska' (11 m),
                        'bw_breakraft'; o.keelUp (a roof or a hull drawn up), o.sunk (a Bargewreckers' boat sunk in the reeds
                        by day: only its gunwale shows), o.burned (the shattered stage)
     LPPLAN.stripRoof(prims, cells, only)   drop the roof's primitives over the cells (sloped slabs, gable fills, anything
                        above the wall top), so a faction roof can replace it
   Materials: north-basin families and 'hl:' keys as HLFRPLAN, plus this kit's own (88r-hl-lp-draw.js binds them): bronze,
   tar (tarred wood), net, rope, oilskin, soda, water ('water' the lake, 'soda' the soda crust). */
const LPPLAN=(function(){
 'use strict';
 const NB=typeof NBHULK!=='undefined'?NBHULK:require('../../north-basin/src/40-nb-hulk-record.js');
 const HP=typeof HLFRPLAN!=='undefined'?HLFRPLAN:require('./88q-hl-fr-mod-plan.js');
 const HM=typeof HLFR_MOD!=='undefined'?HLFR_MOD:require('./88p-hl-fr-mod-record.js');
 const P=NB.P,PI=Math.PI,OH=.45;
 const u=(seed,name,salt)=>NB.u(seed,name,salt||0);
 const cellH=c=>c.h*(c.storeys||1);
 const pt=(a,lx,lz,y)=>{const q=P.at(a.x,a.z,lx,lz,a.ry);return[q[0],y==null?0:y,q[1]];};
 const CHAR='#2e2824';

 function stripRoof(prims,cells,only){
  const cs=only?cells.filter(c=>only.indexOf(c.id)>=0):cells,m=OH+.15;
  return prims.filter(p=>{
   for(const c of cs){if(p.x<c.x-m||p.x>c.x+c.w+m||p.z<c.z-m||p.z>c.z+c.d+m)continue;const top=cellH(c);
    if(p.rx&&p.y>top-1.5)return false;if(p.k==='hip'&&p.y>=top-.05)return false;if(p.y>top+.08)return false;}
   return true;});
 }
 function box(cells){let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9,h=0;for(const c of cells){x0=Math.min(x0,c.x);x1=Math.max(x1,c.x+c.w);z0=Math.min(z0,c.z);z1=Math.max(z1,c.z+c.d);h=Math.max(h,cellH(c));}
  return{x0,x1,z0,z1,h,cx:(x0+x1)/2,cz:(z0+z1)/2,w:x1-x0,d:z1-z0};}

 /* ---- the boats. A hull is a half-cylinder (vault) with a pyramid bow and stern; at = {x, y (the waterline), z, ry}; the
    boat's length runs along its local x */
 const BOATS={
  lr_lyeboat:{len:16,beam:3.4,depth:1.3,m:'tar',c:'#8a7660',oars:14,sail:'oilskin',sheath:true,gun:true,mast:9},
  lr_lighter:{len:24,beam:6.5,depth:2.2,m:'salvage',c:'#7c8084',oars:0,deckhouse:true,mast:12},
  bw_uska:{len:11,beam:2.4,depth:1.0,m:'tar',c:'#8e7a62',oars:8,sail:null,mast:0},
  bw_breakraft:{len:9,beam:4,depth:.5,m:'hl:wood',c:'#6a5038',raft:true}
 };
 function boat(kind,at,o){
  o=o||{};const B=BOATS[kind];if(!B)throw new Error('LPPLAN.boat: no '+kind);
  const out=[],a={x:at.x,z:at.z,ry:at.ry||0},y0=at.y==null?0:at.y,ch=o.burned?CHAR:B.c;
  const L=B.len,body=L-2*B.beam*.55,tip=B.beam*.55;
  if(B.raft){for(let i=0;i<6;i++){const q=pt(a,0,(i-2.5)*B.beam/6,y0);out.push(P.box(B.m,q[0],y0,q[2],L,.35,B.beam/6-.04,a.ry,{c:ch}));}
   out.push(P.box('basalt',...pt(a,0,0,y0+.35),2.0,.8,1.6,a.ry,{c:'#5a5650'}),P.box('rope',...pt(a,1.6,0,y0+.35),.1,.5,B.beam,a.ry));return out;}
  if(o.keelUp){   /* keel up: the vault stands on its gunwales at y0 */
   out.push(P.vault(B.m,...pt(a,0,0,y0),body,B.depth,B.beam,a.ry,{c:ch}));
   for(const s of[-1,1])out.push(P.hip(B.m,...pt(a,s*(body/2),0,y0),tip*1.4,B.depth*.95,B.beam*.9,a.ry,{c:ch}));
   out.push(P.box('hl:wood',...pt(a,0,0,y0+B.depth-.05),L-.4,.16,.18,a.ry,{c:ch}));
   if(B.sheath)out.push(P.box('bronze',...pt(a,0,0,y0+B.depth+.06),L-1.2,.04,.24,a.ry));
   return out;}
  const sunk=!!o.sunk,top=sunk?y0+.08:y0+B.depth*.55;   /* the gunwale's height above the water */
  /* the hull below the gunwale: a vault turned over (rx = PI), its rise the hull's depth */
  out.push(P.vault(B.m,...pt(a,0,0,top),body,B.depth,B.beam,a.ry,{rx:PI,c:ch}));
  for(const s of[-1,1]){const q=pt(a,s*(body/2+tip*.35),0,top-B.depth*.9);out.push(P.box(B.m,q[0],q[1],q[2],tip*.9,B.depth*.9,B.beam*.5,a.ry,{c:ch}));
   out.push(P.box(B.m,...pt(a,s*(L/2-.25),0,top-B.depth*.6),.5,B.depth*.6+.5,.3,a.ry,{c:ch}));}   /* stem and sternpost */
  out.push(P.box('hl:wood',...pt(a,0,0,top-.12),body,.08,B.beam-.3,a.ry,{c:'#7a6248'}));   /* the bottom boards */
  for(const s of[-1,1])out.push(P.box('hl:wood',...pt(a,0,s*(B.beam/2-.04),top),body+tip,.1,.1,a.ry,{c:ch}));   /* gunwales */
  if(B.sheath&&!o.burned)out.push(P.box('bronze',...pt(a,0,0,top-.4),body*.9,.06,B.beam+.04,a.ry));
  if(sunk){out.push(P.box('water',...pt(a,0,0,y0),body,.05,B.beam-.4,a.ry,{c:'#2a3e3a'}));return out;}
  for(let i=0;i<Math.floor(B.oars/2);i++)for(const s of[-1,1]){const x=(i-(B.oars/4-.5))*(body/(B.oars/2+1));
   out.push(P.box('hl:wood',...pt(a,x,s*(B.beam/2+1.0),top-.15),.08,.06,2.4,a.ry,{c:'#cfc8b4'}));}
  if(B.mast&&!o.burned){const q=pt(a,body*.12,0,top);out.push(P.cyl('poplar',q[0],q[1]-.3,q[2],.22,B.mast,0));
   if(B.sail)out.push(P.box('oilskin',...pt(a,body*.12,0,top+B.mast*.45),.06,B.mast*.45,B.beam*1.3,a.ry,{c:'#b8b2a0'}),
    P.box('hl:wood',...pt(a,body*.12,0,top+B.mast*.92),.1,.1,B.beam*1.5,a.ry));}
  if(B.mast&&o.burned){const q=pt(a,body*.12,0,top);out.push(P.cyl('poplar',q[0],q[1]-.3,q[2],.2,B.mast*.35,0,{c:CHAR}));}
  if(B.gun&&!o.burned){const q=pt(a,body/2-.2,0,top);out.push(P.box('hl:wood',q[0],q[1],q[2],.3,.5,.3,a.ry,{c:'#5a4632'}),P.cyl('bronze',...pt(a,body/2-.2,0,top+.58),.16,.9,a.ry,{rx:PI/2}));}   /* the barrel on its mount (a turned cylinder runs out from its base) */
  if(B.deckhouse){out.push(P.box('hl:wood',...pt(a,0,0,top-.1),body,.12,B.beam-.2,a.ry,{c:o.burned?CHAR:'#6e6a64'}));
   if(!o.burned)out.push(P.box('salvage',...pt(a,-body*.25,0,top),5,2.2,B.beam*.6,a.ry,{c:'#8a8e90'}),P.hip('salvage',...pt(a,-body*.25,0,top+2.2),5.4,.5,B.beam*.66,a.ry,{c:'#8a8e90'}));}
  return out;
 }

 /* ---- dress on a free stretch of a face of the house: the longest stretch of the box's side clear of the openings */
 function stretch(R,b,side){
  const ops=(R.openings||[]).filter(o=>o.kind!=='inner'),pos=[];
  const along=side==='S'||side==='N',lo=along?b.x0:b.z0,hi=along?b.x1:b.z1,fix=side==='S'?b.z1:side==='N'?b.z0:side==='E'?b.x1:b.x0;
  for(const o of ops){const ok=along?Math.abs(o.z-fix)<.8:Math.abs(o.x-fix)<.8;if(!ok)continue;const c=along?o.x:o.z;pos.push([c-o.w/2-.4,c+o.w/2+.4]);}
  pos.sort((p,q)=>p[0]-q[0]);let best=[lo,lo],cur=lo+.3;
  for(const [a,e] of pos){if(a-cur>best[1]-best[0])best=[cur,a];cur=Math.max(cur,e);}
  if(hi-.3-cur>best[1]-best[0])best=[cur,hi-.3];
  return{a:best[0],b:best[1],len:best[1]-best[0],fix,along,out:side==='S'||side==='E'?1:-1};
 }
 /* a point on a stretch: t 0..1 along, off metres out from the wall */
 function onS(S,t,off){const c=S.a+(S.b-S.a)*t;return S.along?{x:c,z:S.fix+S.out*off,ry:S.out>0?0:PI}:{x:S.fix+S.out*off,z:c,ry:S.out>0?PI/2:-PI/2};}

 /* the ground the house plan already took (annexes, yard dress, fences, the house and its eaves), as rectangles; seat()
    finds the nearest spot out from a face where a piece of along x dep fits on the lot clear of them, and takes it */
 function occOf(R,b){const r=[{x0:b.x0-OH,x1:b.x1+OH,z0:b.z0-OH,z1:b.z1+OH}];
  for(const p of R.prims){if(p.x>b.x0-.35&&p.x<b.x1+.35&&p.z>b.z0-.35&&p.z<b.z1+.35)continue;   /* the walls and their door and window dress */
   const c=Math.abs(Math.cos(p.ry||0)),sn=Math.abs(Math.sin(p.ry||0)),hx=(c*p.w+sn*p.d)/2,hz=(sn*p.w+c*p.d)/2;
   r.push({x0:p.x-hx,x1:p.x+hx,z0:p.z-hz,z1:p.z+hz});}
  return r;}
 function seat(R,b,occ,side,t0,off0,len,dep,house,sides){
  const L=R.lot;
  for(const sd of [side].concat(sides||[]).filter((x,i,a)=>a.indexOf(x)===i)){const S=stretch(R,b,sd);
   for(let k=0;k<56;k++){const off=off0+(k>>2)*.4,t=Math.max(0,Math.min(1,(sd===side?t0:.5)+[0,.2,-.2,.4][k&3]));
    const p=onS(S,t,off),hx=S.along?len/2:dep/2,hz=S.along?dep/2:len/2;
    const q={x0:p.x-hx,x1:p.x+hx,z0:p.z-hz,z1:p.z+hz};
    if(q.x0<L.x0+.4||q.x1>L.x1-.4||q.z0<L.z0+.4||q.z1>L.z1-.4)continue;
    if(occ.some((o,i)=>(i>0||!house)&&q.x0<o.x1&&o.x0<q.x1&&q.z0<o.z1&&o.z0<q.z1))continue;
    occ.push(q);p.side=sd;return p;}}
  R.unseated=(R.unseated||0)+1;return null;
 }
 /* the last resort: the free spot on the lot nearest the house, the piece's back to the house (a grid of 0.5 m, in order) */
 function anywhere(R,b,occ,len,dep){
  const L=R.lot,cand=[];
  for(let x=L.x0+.5;x<=L.x1-.5;x+=.5)for(let z=L.z0+.5;z<=L.z1-.5;z+=.5){
   const dx=Math.max(b.x0-x,0,x-b.x1),dz=Math.max(b.z0-z,0,z-b.z1);if(z>b.z1)continue;   /* never before the street face */
   cand.push([dx+dz,x,z]);}
  cand.sort((a,q)=>a[0]-q[0]||a[1]-q[1]||a[2]-q[2]);
  for(const [,x,z] of cand){const side=z<b.z0?'N':x>b.x1?'E':'W',ry=side==='N'?PI:side==='E'?PI/2:-PI/2;
   for(const turn of[0,1]){const along=(side==='N')!==!!turn,hx=along?len/2:dep/2,hz=along?dep/2:len/2;
    const q={x0:x-hx,x1:x+hx,z0:z-hz,z1:z+hz};
    if(q.x0<L.x0+.4||q.x1>L.x1-.4||q.z0<L.z0+.4||q.z1>L.z1-.4)continue;
    if(occ.some(o=>q.x0<o.x1&&o.x0<q.x1&&q.z0<o.z1&&o.z0<q.z1))continue;
    occ.push(q);return{x,z,ry:ry+(turn?PI/2:0),side};}}
  return null;
 }
 function sheaths(R,out){
  for(const o of R.openings||[]){if(o.kind!=='door')continue;const a={x:o.x,z:o.z,ry:o.ry};
   out.push(P.box('bronze',...pt(a,0,.1,o.y),o.w+.2,.07,.22,a.ry));
   for(const s of[-1,1])out.push(P.box('bronze',...pt(a,s*(o.w/2+.06),.1,o.y+.1),.14,o.y1-.15,.03,a.ry));}
 }
 function burned(R,H,out){   /* shattered: every roof gone; a charred beam fallen across each room's floor */
  const F=H.frame;R.prims=stripRoof(R.prims,F.cells);
  for(const c of F.cells){const y=HM.floorY(H,c)+.06,q=[c.x+c.w/2,c.z+c.d/2];
   out.push(P.box('hl:wood',q[0],y,q[1],Math.max(1,c.len*.7),.22,.22,c.dir==='x'?.35:PI/2+.35,{c:CHAR}));}
 }

 function reaver(X){
  const H=X.base,R=HP.plan(H),F=H.frame,b=box(F.cells),out=[],s=X.lr.slots,seed=X.seed;
  const shattered=X.stage==='shattered';
  if(shattered)burned(R,H,out);
  else if(s.roof==='lr_hullroof'){   /* the upturned lye-boat over every cell: the house's walls its trestles */
   R.prims=stripRoof(R.prims,F.cells);
   const span=b.d,rise=Math.min(2.6,span*.6);
   R.prims.push(P.vault('tar',b.cx,b.h,b.cz,b.w+.6,rise,span+.8,0,{c:'#8a7660'}),
    P.box('hl:wood',b.cx,b.h+rise-.08,b.cz,b.w+1.4,.2,.22,0,{c:'#4a3c30'}),P.box('bronze',b.cx,b.h+rise+.1,b.cz,b.w,.04,.26,0));
   for(const s2 of[-1,1])R.prims.push(P.hip('hl:wood',b.cx+s2*(b.w/2+.05),b.h,b.cz,.2,rise*.95,span,0,{c:'#4a3c30'}),
    P.box('tar',b.cx+s2*(b.w/2+.6),b.h+rise*.5,b.cz,.9,rise*.6,.3,0,{c:'#8a7660'}));   /* stem and sternpost */
  }
  if(!shattered&&s.deck==='lr_lookdeck'&&F.tower){
   const tc=F.cells.find(c=>c.id===F.tower.id),top=cellH(tc);
   R.prims=stripRoof(R.prims,F.cells,[tc.id]);
   out.push(P.box('poplar',tc.x+tc.w/2,top,tc.z+tc.d/2,tc.w+.3,.14,tc.d+.3,0));
   for(const [dx,dz,w,d] of[[0,-1,tc.w+.3,.12],[0,1,tc.w+.3,.12],[-1,0,.12,tc.d+.3],[1,0,.12,tc.d+.3]])
    out.push(P.box('wattle',tc.x+tc.w/2+dx*(tc.w/2+.09),top+.14,tc.z+tc.d/2+dz*(tc.d/2+.09),w,1.0,d,0));
   const q=[tc.x+.4,tc.z+.4];out.push(P.cyl('poplar',q[0],top+.14,q[1],.12,3.2,0),P.box('oilskin',q[0]+.45,top+2.6,q[1],.9,.6,.03,0,{c:'#9a9a8c'}));
  }
  const occ=occOf(R,b);
  sheaths(R,out);
  const S=stretch(R,b,'S');
  const nWard=Object.keys(s).filter(k=>/^ward\./.test(k)).length;
  if(!shattered&&nWard&&S.len>.8){const eave=Math.min(b.h-.3,2.4);
   for(let i=0;i<nWard;i++){const p=onS(S,(i+.5)/nWard,.25);
    out.push(P.box('rope',p.x,eave-1.0,p.z,.03,1.0,.03,0));
    {const g=onS(S,(i+.5)/nWard,.14);out.push(P.box('hl:wood',g.x,eave-.04,g.z,S.along?.05:.3,.05,S.along?.3:.05,0,{c:'#4a3a2a'}));}   /* the peg in the wall it hangs from */
    for(let k=0;k<2;k++)out.push(P.cyl('bronze',p.x,eave-.35-k*.42,p.z,.2,.03,p.ry,{rx:PI/2}));}}
  /* the season post beside the street door: a notch for every season */
  {const p=seat(R,b,occ,'S',S.len>1.6?.1:.5,.55,.4,.4,true,['E','W']);if(p){out.push(P.cyl('poplar',p.x,0,p.z,.22,2.2,0,{c:'#cfc4a8'}));
   for(let i=0;i<X.lr.notches;i++)out.push(P.box('dark',p.x,.4+i*.15,p.z+(S.along?S.out*.1:0),.16,.04,.05,p.ry));}}
  if(s.stain==='lr_sodastain'){for(const side of['S','E','W']){const T=stretch(R,b,side);if(T.len<.6)continue;const p=onS(T,.5,.02);
   out.push(P.box('soda',p.x,0,p.z,T.along?T.len:.05,.35,T.along?.05:T.len,0,{c:'#e8e4d8'}));}}
  if(s.oars==='lr_oarrack'){const p=seat(R,b,occ,'E',.5,.45,1.8,.7,true,['W','N']);if(p){
   for(let i=0;i<5;i++){const q=pt(p,-.6+i*.3,-.1);out.push(P.box('hl:wood',q[0],0,q[2],.08,3.0,.16,p.ry,{rx:.18,c:'#d8d0bc'}));}
   out.push(P.box('hl:wood',...pt(p,0,-.2,2.4),1.6,.1,.1,p.ry,{c:'#5a4632'}));}}
  if(s.nets==='lr_netloft'){const m=seat(R,b,occ,'W',.5,.9,2.2,.5,true,['N','E']);if(m){
   for(const sx of[-1,1])out.push(P.box('poplar',...pt(m,sx*1.0,0),.1,2.1,.1,m.ry));
   out.push(P.box('net',...pt(m,0,0,.7),2.0,1.3,.04,m.ry,{c:'#a8a08a'}));}}
  if(s.flue==='lr_stoneflue'){const p=seat(R,b,occ,'N',.8,.45,.8,.8,true,['E','W']);if(p)out.push(P.box('basalt',p.x,0,p.z,.8,b.h+1.4,.8,0,{c:'#8a857c'}));}
  for(const k of Object.keys(s).filter(k=>/^patch\./.test(k))){const i=+k.split('.')[1],T=stretch(R,b,['E','W','N'][i%3]);if(T.len<1)continue;
   const p=onS(T,.3+.2*u(seed,'patch',i),.02);out.push(P.box('hl:wood',p.x,.8,p.z,T.along?.9:.04,.7,T.along?.04:.9,0,{c:'#e6e0d0'}));}
  if(s.flag==='lr_flag'&&!shattered){const p=seat(R,b,occ,'S',.92,1.4,1.6,.5,false,['E','W','N']);if(p)out.push(P.cyl('poplar',p.x,0,p.z,.16,6.5,0),
   P.box('oilskin',p.x+.75,5.3,p.z,1.4,.9,.03,0,{c:'#9c9c92'}),P.box('plaster',p.x+.75,5.55,p.z+.02,.3,.45,.02,0,{c:'#f2f0e8'}),P.box('bronze',p.x+.75,5.4,p.z+.025,1.0,.08,.02,0));}
  if(s.blade==='lr_bladedoor'){const d=(R.openings||[]).find(o=>o.kind==='door');if(d){const a={x:d.x,z:d.z,ry:d.ry};
   out.push(P.box('bronze',...pt(a,d.w/2+.35,.08,d.y+1.1),.24,.9,.03,a.ry));}}
  R.prims=R.prims.concat(out);R.tris=NB.tris(R.prims);R.leaves=R.prims.filter(p=>p.leaf);
  return R;
 }

 /* ---- the Bargewreckers' hidden layer: each slot as its face (masked) or itself (unmasked), on its side of the house */
 const HID={
  bw_netloft(p,b,out){out.push(P.box('poplar',p.x,0,p.z,.1,2.2,.1,0),P.box('net',p.x,.6,p.z,1.6,1.5,.04,p.ry,{c:'#a8a08a'}));},
  bw_armsloft(p,b,out){out.push(P.box('hl:wood',p.x,0,p.z,1.8,2.0,.4,p.ry,{c:'#4a3a2c'}));
   for(let i=0;i<4;i++)out.push(P.box('salvage',...pt(p,-.6+i*.4,.25,.9),.06,.9,.06,p.ry,{c:'#5c5c60'}),P.box('salvage',...pt(p,-.6+i*.4,.25,1.75),.2,.08,.04,p.ry,{c:'#6c6c70'}));
   out.push(P.box('rope',...pt(p,.5,.3,0),.5,.4,.5,p.ry),P.box('salvage',...pt(p,.5,.3,.4),.12,.5,.12,p.ry,{c:'#4c4c50'}));},
  bw_cellarmound(p,b,out){out.push(P.hip('turf',p.x,0,p.z,2.6,1.3,2.6,p.ry),P.box('basalt',...pt(p,0,1.1),1.2,1.1,.3,p.ry,{c:'#77726a'}),
   P.box('hl:wood',...pt(p,0,1.27),.8,.95,.05,p.ry,{c:'#5a4230'}));},
  bw_cellarvault(p,b,out){HID.bw_cellarmound(p,b,out);for(const y of[.25,.75])out.push(P.box('salvage',...pt(p,0,1.31,y),.86,.07,.02,p.ry,{c:'#3a3a3c'}));
   out.push(P.box('salvage',...pt(p,.48,1.32,.5),.1,.12,.04,p.ry,{c:'#2a2a2c'}));},
  bw_netweights(p,b,out){for(let i=0;i<5;i++)out.push(P.cyl('basalt',...pt(p,-.5+i*.25,0),.18,.12,0,{c:'#8a857c'}));},
  bw_ballast(p,b,out){for(let i=0;i<3;i++)out.push(P.box('basalt',...pt(p,-.8+i*.8,0),.7,.55,.6,p.ry+i*.3,{c:'#6c6862'}),P.box('rope',...pt(p,-.8+i*.8,0,.55),.06,.12,.7,p.ry));},
  bw_plainflue(p,b,out){out.push(P.box('brick',p.x,0,p.z,.6,b.h+1.2,.6,0));},
  bw_signalflue(p,b,out){HID.bw_plainflue(p,b,out);out.push(P.box('salvage',p.x,b.h+1.25,p.z,.7,.05,.7,0,{rx:.5,c:'#3c3c3e'}),P.box('rope',p.x+.32,1.0,p.z,.03,b.h,.03,0));},
  bw_chapelbell(p,b,out){out.push(P.box('poplar',p.x,0,p.z,.25,4.2,.25,0),P.hip('hl:shingle',p.x,4.2,p.z,.9,.5,.9,0),P.cyl('bronze',p.x,3.5,p.z,.4,.5,0));},
  bw_belfry(p,b,out){out.push(P.box('poplar',p.x,0,p.z,.25,6.0,.25,0),P.box('hl:wood',p.x,4.6,p.z,1.3,.12,1.3,0),P.hip('hl:shingle',p.x,6.0,p.z,1.2,.6,1.2,0),
   P.cyl('bronze',p.x,5.2,p.z,.55,.6,0),P.box('poplar',...pt(p,0,.55),.45,4.6,.06,p.ry,{rx:-.1}));},
  bw_woodpile(p,b,out){out.push(P.box('poplar',p.x,0,p.z,1.8,1.0,.7,p.ry,{c:'#7a6248'}));},
  bw_wrongbrick(p,b,out){out.push(P.box('poplar',...pt(p,-.6,0),.7,1.0,.7,p.ry,{c:'#7a6248'}),P.box('brick',...pt(p,.4,0),.8,.6,.6,p.ry),
   P.box('salvage',...pt(p,.4,.05,.6),.5,.3,.35,p.ry,{c:'#6a5a3a'}));},
  bw_shutters(){},
  bw_barred(p,b,out,R,side){for(const o of (R.openings||[]))if(o.kind==='window'&&sideOf(o,b)===side){const a={x:o.x,z:o.z,ry:o.ry};
   for(let i=0;i<3;i++)out.push(P.box('salvage',...pt(a,(i-1)*o.w/3,.12,o.y+o.y0),.04,o.y1-o.y0,.04,a.ry,{c:'#2e2e30'}));}},
  bw_upturnedboat(p,b,out){for(const s of[-1,1])out.push(P.box('poplar',...pt(p,s*2.6,0),.2,.6,2.6,p.ry));   /* under both gunwales (beam 2.4) */out.push(...boat('bw_uska',{x:p.x,y:.6,z:p.z,ry:p.ry},{keelUp:true}));},
  bw_hookboat(p,b,out){for(const s of[-1,1])out.push(P.box('poplar',...pt(p,s*2.6,0),.2,.5,1.4,p.ry));   /* up to the keel (0.95 + 0.55 - 1.0) */
   out.push(...boat('bw_uska',{x:p.x,y:.95,z:p.z,ry:p.ry},{}));
   for(let i=0;i<3;i++)out.push(P.box('salvage',...pt(p,-2+i*2,1.4,1.2),.06,.5,.3,p.ry,{c:'#3a3a3c'}));}
 };
 const sideOf=(o,b)=>Math.abs(o.z-b.z0)<.8?'N':Math.abs(o.z-b.z1)<.8?'S':Math.abs(o.x-b.x1)<.8?'E':Math.abs(o.x-b.x0)<.8?'W':'?';
 /* how far a piece stands out from its wall, and the room it takes along it */
 const HID_FOOT={bw_netloft:[.6,1.8],bw_armsloft:[.6,2],bw_cellarmound:[1.9,2.8],bw_cellarvault:[1.9,2.8],bw_netweights:[.5,1.4],bw_ballast:[.7,2.6],
  bw_plainflue:[.4,.8],bw_signalflue:[.4,.8],bw_chapelbell:[1.1,1.4],bw_belfry:[1.3,1.6],bw_woodpile:[.6,2],bw_wrongbrick:[.6,2],
  bw_shutters:[0,0],bw_barred:[0,0],bw_upturnedboat:[2.2,6],bw_hookboat:[2.2,6]};
 function wrecker(X){
  const H=X.base,R=HP.plan(H),F=H.frame,b=box(F.cells),out=[];
  const shattered=X.stage==='shattered';
  if(shattered)burned(R,H,out);
  const occ=occOf(R,b),bySide={N:[],E:[],W:[]};for(const k of Object.keys(X.hid).sort())bySide[X.hid[k].side].push(k);
  for(const side of['N','E','W']){const ks=bySide[side];if(!ks.length)continue;const T=stretch(R,b,side);
   ks.forEach((k,i)=>{const h=X.hid[k],key=X.masked?h.face:h.part,f=HID_FOOT[key]||[.6,1];
    let p=seat(R,b,occ,side,(i+.5)/ks.length,f[0],f[1]+.2,2*f[0],f[0]<OH+.3,['N','W','E']);
    if(!p&&f[0]>0){p=anywhere(R,b,occ,f[1]+.2,2*f[0]);if(p)R.unseated--;}
    if(!p)return;
    /* the piece's own frame faces out from the wall: +z outward */
    HID[key](p,b,out,R,p.side);});}
  /* the kin: a Republic whitewash band at the wall's foot, a Free-Clan disc post by the door (Brann's disc, turned) */
  const S=stretch(R,b,'S');
  if(X.kin==='republic'&&S.len>1){const p=onS(S,.5,.02);out.push(P.box('plaster',p.x,0,p.z,S.len,.5,.05,0,{c:'#f0ece2'}));}
  else if(S.len>.6){const p=seat(R,b,occ,'S',.15,.6,.4,.4,true,['E','W']);if(p)out.push(P.cyl('poplar',p.x,0,p.z,.18,1.8,0),P.cyl('bronze',p.x,1.55,p.z+.1,.3,.03,0,{rx:PI/2}));}
  R.prims=R.prims.concat(out);R.tris=NB.tris(R.prims);R.leaves=R.prims.filter(p=>p.leaf);
  return R;
 }
 return{reaver,wrecker,boat,stripRoof,BOATS,HID,HID_FOOT,stretch,onS,box};
})();
if(typeof module!=='undefined')module.exports=LPPLAN;
