// ================================================================= CORE — hall: a programme set out as a building (KHALL.setOut)
// [G data]: plain records and pure functions; no three.js, no DOM. core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md, H1-H3.
// 10-core-hall.js says what a hall must hold; this sets it out: ranges round a yard, a room a rectangle on a storey, a gate the
// cart passes. It is every kit's (Xanadu's was the first, 2026-12-07; lifted here for the Republic's and Iziz's: H3): a kit's
// spec (40-core-hall-spec.js) only says how it looks.
//   KHALL.setOut(P, o) -> {lot, frame}        P a programme; o.shell: an Ancient shell to fit it into (the reuse frame)
//   KHALL.SHELLS, KHALL.shellFor(P), KHALL.shellBays(S)   the two shells; the one a programme's lore names; a shell's bays by floor
//     frame {kind 'hallyard' | 'court' | 'reuse', storeys, D (a range's depth), heights {plinth, h0, h1}, scale,
//            court {x0, x1, z0, z1}, gate {x0, x1, z, w, h}, span, depth, ranges [{id, x0, x1, z0, z1, levels}],
//            rooms [...], loggias [...], stair, gallery, reuseOwed, shell, prog}
//     a room {id, name, range, level, x0, x1, z0, z1, y, h, area, need, holds, own, apart, door [x, z], face}
//   The frames:
//     hallyard   a lodge, a town guild's hall, a band's lodge: the hall on the street, a range down one side of the yard behind
//                it, the cart gate beside the hall
//     court      a great hall, a company's hall, a bourse: ranges round a court, the gate through the middle of the front range
//     reuse      the programme fitted into an Ancient shell as it stands (KHALL.SHELLS: the Watch's police station, the
//                Reliquary's laboratory, at the measures Iziz's city draws them): a passage a bay wide from the door to the
//                shell's stair, a room a block of whole bays off it inside the skin, public rooms on the ground floor, nothing
//                under a ceiling too low for it; sheds in the shell's own wing where it has one; what the floors cannot hold
//                built on behind the yard in the host's kit (ranges 'added.N'). frame.shell is the shell as plain data
//                {id, name, key, plan, scale, bay, levels, top, outline (a floor's, per level), skin, bays, passage, door,
//                yard, wing, tower, overflow}; frame.courtFree the yard's area clear of the shell
//     In every frame: sheds behind for what is too big for a range, then whatever must stand apart, its distance clear; an upper
//     room is reached by a gallery on the court side and a flight (in a shell, by the shell's own stair).
//   KHALL.PLAN_RULES   {name: H -> [faults]} on a record {lot, frame, tris, wealth}: every room set out once and as big as
//                      asked, none overlapping, in its range, apart rooms clear, the gate, the yard, a way upstairs, a storey
//                      high enough, on its lot; in a shell, every room on whole bays inside the skin, off the passage
//   KHALL.planText(H, gateName)   the plan as text
//   The frames 'tower house' and 'row front' of the proposal are not written.
(function(root){
 'use strict';
 const K=root.KHALL||(typeof KHALL!=='undefined'?KHALL:null);if(!K)throw new Error('core/hall: 10-core-hall.js first');
 const r2=v=>Math.round(v*100)/100;
 /* where a room goes: the public rooms on the street, the rooms that are slept or sat in above, the big ground rooms behind */
 const FRONT0={counting:1,strongroom:1,porter:1,assay:1,weigh:1,samples:1,dispensary:1,notary:1,floor:1,tavern:1,charters:1,vault:1,paymaster:1,bond:1,tea:1,contract:1};
 const UPPER={hall:1,wardens:1,banquet:1,guests:1,marks:1,loft:1,officers:1,barracks:1,infirmary:1};
 const SHED={stables:1,lines:1,guns:1,wains:1,walkerbay:1,bay:1,timber:1,range:1,quay:1,pool:1,ropes:1,tents:1,water:1,raptors:1,stabling:1,roost:1};
 /* Ancient shells a hall may be fitted into (H3; the owner, 2026-12-07: "reuse"). These are the two shells Iziz already
    wraps as guilds (settlements/iziz/src/77-anc-guilds.js: anc_mercenary_guild, anc_salvagers_guild), at the scale Iziz stands
    them at and as kits/interiors/sets/iziz-ancient.js measures their floors (WATCH, RELIQ: the numbers below are that file's,
    and core/hall/test-hall-plan.js holds the two together). A shell is its floors (y, h), its skin as a test (inside(level,
    x, z): the floor inside the walls, 0.35 m off the skin) and an outline to draw, its door on the front (+z), and what stands
    round it. Rooms are whole bays of `bay` metres off a passage one bay wide from the door to the stair at the back.
      key: the kit piece that draws the shell where a page carries the Ancients kit; plan: the hand-planned interior it replaces */
 const C30=Math.cos(Math.PI/6),PS=.45,LS=.5,TAU=Math.PI*2;
 const pApo=y=>(34-4*(y/PS-.8)/12)*C30*PS;                       /* the Watch's apothem at height y: R 34 at the foot to 30 at the eaves over 12 (73-police.js) */
 const hexIn=a=>(x,z)=>Math.abs(z)<=a&&Math.abs(x)*C30+Math.abs(z)*.5<=a;
 const hexPts=a=>{const P=[];for(let k=0;k<6;k++){const t=k/3*Math.PI;P.push([r2(a/C30*Math.cos(t)),r2(a/C30*Math.sin(t))]);}return P;};
 const rW=(th,st)=>30+2.6*Math.sin(7*th+.55*st)+1.1*Math.sin(3*th-.385*st);   /* the Reliquary's waved skin, storey st (89-lab.js) */
 const labR=(lv,th)=>Math.min(rW(th,2*lv),rW(th,2*lv+1))*LS-.35,LTH=3.3/14*TAU;
 const SHELLS={
  police_station:{id:'police_station',name:'an Ancient police station',key:'anc_mercenary_guild',plan:'anc_mercenary_ix',scale:PS,bay:3,
   for:'the Watch (LORE.md 6.2: the Mercenaries, "in an Ancient police station")',src:'kits/ancients/src/73-police.js at 0.45; kits/interiors/sets/iziz-ancient.js WATCH',
   levels:[{id:'g',name:'ground floor',y:.4,h:2.5},{id:'u',name:'upper floor',y:3.15,h:2.33}],top:5.58,
   apo:lv=>pApo(lv?5.48:2.9)-.35,inside(lv,x,z){return hexIn(this.apo(lv))(x,z);},outline(lv){return hexPts(this.apo(lv));},skin:()=>hexPts(34*PS),
   door:{x:0,z:r2(pApo(2.85)-.03),w:2.4,h:2.45},
   /* its own perimeter wall (44 out, 5 high), the vehicle wing on the east (30 x 10 x 50 at (42, -10): what of it is clear of the block), the watch tower on the roof */
   yard:{x0:r2(-44*PS),x1:r2(44*PS),z0:r2(-44*PS),z1:r2(44*PS),wall:r2(5*PS)},
   wing:{name:'the vehicle wing',x0:15.6,x1:r2(56*PS),z0:r2(-34*PS),z1:r2(14*PS),h:r2(9*PS),face:'E'},
   tower:{name:'the watch tower',x:r2(-22*PS),z:r2(-18*PS),y:5.76,h:r2(44*PS)},
   keep:{cells:'the station\'s own cells, on the ground floor at the back'}},
  laboratory:{id:'laboratory',name:'an Ancient laboratory',key:'anc_salvagers_guild',plan:'anc_salvagers_ix',scale:LS,bay:3,
   for:'the Reliquary (LORE.md 6.2: the Salvagers, "in an Ancient lab")',src:'kits/ancients/src/89-lab.js at 0.5; kits/interiors/sets/iziz-ancient.js RELIQ',
   levels:[{id:'g',name:'ground floor',y:.13,h:4.095},{id:'l1',name:'first floor',y:4.525,h:4.1},{id:'l2',name:'second floor',y:8.925,h:4.125}],top:13.2,
   inside(lv,x,z){return Math.hypot(x,z)<=labR(lv,Math.atan2(z,x));},
   outline(lv){const P=[];for(let i=0;i<96;i++){const th=i/96*TAU,r=labR(lv,th);P.push([r2(r*Math.cos(th)),r2(r*Math.sin(th))]);}return P;},
   skin(){const P=[];for(let i=0;i<48;i++){const th=i/48*TAU,r=rW(th,0)*LS;P.push([r2(r*Math.cos(th)),r2(r*Math.sin(th))]);}return P;},
   door:(()=>{let rm=99;for(let k=-6;k<=6;k++)rm=Math.min(rm,rW(LTH+k*.0055,0));const r=rm*LS-.1;return{x:r2(r*Math.cos(LTH)),z:r2(r*Math.sin(LTH)),w:1.9,h:2.15};})(),   /* the arcade's arch facing the front: the skin across its 2 m */
   yard:null,wing:null,tower:null,keep:null}};
 const shellFor=P=>P.reuse?(/police/.test(P.reuse)?SHELLS.police_station:/lab/.test(P.reuse)?SHELLS.laboratory:null):null;
 const inPoly=(P,x,z)=>{let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;};
 /* a shell's bays, a floor at a time: rows of whole bays either side of the passage, each row as many bays as fit inside the
    skin from the passage out. {rows: [k...], W: {k: n}, E: {k: n}} per level; the passage is the bays (0, k) of those rows */
 function shellBays(S){const b=S.bay,out=[];
  for(let lv=0;lv<S.levels.length;lv++){const ok=(i,k)=>{const x0=(i-.5)*b,z0=k*b;for(const fx of[0,.5,1])for(const fz of[0,.5,1])if(!S.inside(lv,x0+fx*b,z0+fz*b))return false;return true;};
   const rows=[],W={},E={};for(let k=-12;k<12;k++){if(!ok(0,k))continue;rows.push(k);let w=0,e=0;while(ok(-(w+1),k))w++;while(ok(e+1,k))e++;W[k]=w;E[k]=e;}
   out.push({rows,W,E});}
  return out;}

 function roomRec(e,range,level,a0,a1,b0,b1,face,y,h){const r=e.r,x=[Math.min(a0,a1),Math.max(a0,a1)],z=[Math.min(b0,b1),Math.max(b0,b1)];
  const door=face==='S'?[r2((x[0]+x[1])/2),z[1]]:face==='N'?[r2((x[0]+x[1])/2),z[0]]:face==='E'?[x[1],r2((z[0]+z[1])/2)]:[x[0],r2((z[0]+z[1])/2)];
  return{id:r.id,name:r.name,range,level,x0:r2(x[0]),x1:r2(x[1]),z0:r2(z[0]),z1:r2(z[1]),y:r2(y),h,area:r2((x[1]-x[0])*(z[1]-z[0])),need:r.area,
   holds:r.holds,own:!!r.own,apart:r.apart==null?null:r.apart,door,face};}
 /* sheds behind, a lane between; then what must stand apart. zb: where the next thing behind may start */
 function behind(G,zb,TW,h0,plinth,rooms,ranges){let ns=0,na=0;
  /* a shed is about half again as wide as deep (a walker, a wain and a row of stalls want depth), no wider than the compound */
  for(const e of G.shed){const w=r2(Math.min(TW,Math.max(8,Math.sqrt(e.r.area*1.5)))),d=r2(Math.max(6.6,e.r.area*1.18/w+.6));rooms.push(roomRec(e,'shed.'+ns,0,-w/2,w/2,zb-d,zb,'S',plinth,h0));
   ranges.push({id:'shed.'+ns,x0:r2(-w/2),x1:r2(w/2),z0:r2(zb-d),z1:r2(zb),levels:[r2(Math.max(h0*1.15,e.r.id==='walkerbay'||e.r.id==='bay'?6:0))]});zb-=d+3;ns++;}
  for(const e of G.apart){const w=r2(Math.max(4,Math.sqrt(e.r.area*1.4))),d=r2(e.r.area/w),z1=zb+3-e.r.apart-.5;
   rooms.push(roomRec(e,'apart.'+na,0,-w/2,w/2,z1-d,z1,'S',plinth,h0));ranges.push({id:'apart.'+na,x0:r2(-w/2),x1:r2(w/2),z0:r2(z1-d),z1:r2(z1),levels:[h0]});zb=z1-d-3;na++;}
  return zb;}

 function setOut(P,o){o=o||{};const s=P.counts.scale==null?1:P.counts.scale,shell=o.shell===undefined?null:o.shell;
  if(shell)return setOutShell(P,shell,s);
  const court=P.kind==='bourse'||P.rank==='great'||(P.kind==='company'&&P.rank==='hall'),two=P.rank!=='lodge';
  const D=r2((P.rank==='lodge'?6:P.rank==='hall'?7:8)*(s>1?Math.sqrt(s):1)),plinth=.45,h0=r2(3.6*s),h1=r2(3.8*s),g=r2(Math.max(P.yard.gate,2.6));
  /* a room's length along its range: its programme's floor, and an eighth and a door's width more for its walls and its way in */
  const len=r=>r2(Math.max(3,r.area/D*1.12+.6)),G={f0:[],f1:[],s0:[],s1:[],shed:[],apart:[]};
  for(const r of P.rooms){if(!(r.area>0))continue;const e={r,len:len(r)};
   if(r.apart)G.apart.push(e);else if(FRONT0[r.id]||r.place==='front')G.f0.push(e);
   else if(UPPER[r.id]||r.place==='upper')(two?G.f1:(r.id==='hall'||r.id==='wardens'?G.f0:G.s0)).push(e);
   else if(SHED[r.id]||r.place==='shed')G.shed.push(e);else G.s0.push(e);}   /* r.place: a programme outside the halls' own ids says where a room goes */
  const sum=L=>L.reduce((a,e)=>a+e.len,0),desc=L=>L.slice().sort((a,b)=>b.len-a.len||(a.r.id<b.r.id?-1:1));
  /* the front range: on the ground the gate through its middle (a court) or beside it (a hall and yard) */
  const binsF=[[],[]];if(court)for(const e of desc(G.f0))(sum(binsF[0])<=sum(binsF[1])?binsF[0]:binsF[1]).push(e);else binsF[0]=G.f0.slice();
  const F0=court?2*Math.max(sum(binsF[0]),sum(binsF[1]))+g:sum(binsF[0]);
  /* a yard about as wide as it is deep: the front as long as that asks */
  const ys=Math.sqrt(P.yard.area)*.95;
  let F=Math.max(F0,court?2*D+Math.max(8,ys):Math.max(8,ys+D-g),G.f1.length?Math.max.apply(null,G.f1.map(e=>e.len)):0);
  /* upstairs over the front range what fits; the rest over the side ranges */
  const up=[];let used=0;for(const e of desc(G.f1)){if(used+e.len<=F+1e-6){up.push(e);used+=e.len;}else G.s1.push(e);}
  const nb=court?2:1,binsS0=[[],[]],binsS1=[[],[]];
  for(const e of desc(G.s0))(nb===2&&sum(binsS0[1])<sum(binsS0[0])?binsS0[1]:binsS0[0]).push(e);
  for(const e of desc(G.s1))(nb===2&&sum(binsS1[1])<sum(binsS1[0])?binsS1[1]:binsS1[0]).push(e);
  const TW=r2(court?F:F+g),W=court?TW-2*D:TW-D,sideNeed=Math.max(sum(binsS0[0]),sum(binsS0[1]),sum(binsS1[0]),sum(binsS1[1]));
  const Dy=r2(Math.max(P.yard.area/W,sideNeed,8)),zF=Dy/2,x0=-TW/2;
  const rooms=[],loggias=[],ranges=[];
  const put=(e,range,level,a0,a1,b0,b1,face)=>rooms.push(roomRec(e,range,level,a0,a1,b0,b1,face,plinth+(level?h0:0),level?h1:h0));
  /* front range: z from the court to the street */
  const fx0=x0,fx1=court?x0+TW:x0+F,gx0=court?-g/2:fx1,gx1=court?g/2:x0+TW;
  ranges.push({id:'front',x0:r2(fx0),x1:r2(fx1),z0:r2(zF),z1:r2(zF+D),levels:two?[h0,h1]:[h0]});
  if(court){let c=gx0;for(const e of binsF[0]){put(e,'front',0,c-e.len,c,zF,zF+D,'N');c-=e.len;}if(c-fx0>.5)loggias.push({range:'front',level:0,x0:r2(fx0),x1:r2(c),z0:r2(zF),z1:r2(zF+D)});
   c=gx1;for(const e of binsF[1]){put(e,'front',0,c,c+e.len,zF,zF+D,'N');c+=e.len;}if(fx1-c>.5)loggias.push({range:'front',level:0,x0:r2(c),x1:r2(fx1),z0:r2(zF),z1:r2(zF+D)});}
  else{let c=fx0;for(const e of binsF[0]){put(e,'front',0,c,c+e.len,zF,zF+D,'N');c+=e.len;}if(fx1-c>.5)loggias.push({range:'front',level:0,x0:r2(c),x1:r2(fx1),z0:r2(zF),z1:r2(zF+D)});}
  {let c=fx0;for(const e of up){put(e,'front',1,c,c+e.len,zF,zF+D,'N');c+=e.len;}if(two&&fx1-c>.5)loggias.push({range:'front',level:1,x0:r2(c),x1:r2(fx1),z0:r2(zF),z1:r2(zF+D)});}
  /* side ranges: from the front back */
  for(let k=0;k<nb;k++){const left=k===0,sx0=left?x0:x0+TW-D,has1=binsS1[k].length>0;
   if(!binsS0[k].length&&!has1)continue;
   ranges.push({id:left?'left':'right',x0:r2(sx0),x1:r2(sx0+D),z0:r2(-Dy/2),z1:r2(Dy/2),levels:has1?[h0,h1]:[h0]});
   for(let lv=0;lv<2;lv++){let c=zF;for(const e of(lv?binsS1:binsS0)[k]){put(e,left?'left':'right',lv,sx0,sx0+D,c-e.len,c,left?'E':'W');c-=e.len;}
    if((lv===0||has1)&&c+Dy/2>.5)loggias.push({range:left?'left':'right',level:lv,x0:r2(sx0),x1:r2(sx0+D),z0:r2(-Dy/2),z1:r2(c)});}}
  /* the court or yard */
  const cx0=court?x0+D:(ranges.some(q=>q.id==='left')?x0+D:x0),cx1=court?x0+TW-D:x0+TW;
  behind(G,-Dy/2-3,TW,h0,plinth,rooms,ranges);
  /* the flight to the gallery, on the court side of the front range's left end, where a room upstairs is */
  const anyUp=rooms.some(q=>q.level===1),run=r2(h0/Math.tan(.6));
  const stair=anyUp?{x0:r2(cx0+.2),x1:r2(cx0+.2+run),z0:r2(zF-1.3),z1:r2(zF-.1),y0:plinth,y1:r2(plinth+h0),w:1.2}:null;
  const zmin=Math.min.apply(null,ranges.map(q=>q.z0).concat([-Dy/2])),lot={w:Math.ceil(TW+4),d:Math.ceil(zF+D-zmin+5)};
  return{lot,frame:{kind:court?'court':'hallyard',storeys:two?2:1,D,heights:{plinth,h0,h1},scale:s,court:{x0:r2(cx0),x1:r2(cx1),z0:r2(-Dy/2),z1:r2(zF)},
   gate:{x0:r2(gx0),x1:r2(gx1),z:r2(zF+D),w:r2(gx1-gx0),h:r2(Math.min(h0-.3,Math.max(3,2.4*s+.6)))},span:TW,depth:r2(zF+D-zmin),ranges,rooms,loggias,stair,
   gallery:anyUp?{y:r2(plinth+h0),w:1.3}:null,reuseOwed:P.reuse||null,shell:null,prog:P}};}

 /* the reuse frame: the programme in the bays of an Ancient shell. The shell stands as the Ancients left it, its door on the
    street; a passage a bay wide runs from the door to the stair at the back, and a room is a block of whole bays off it, on
    one side: the public rooms on the ground floor from the door back, the rest above, a floor at a time, and nothing under a
    ceiling too low for it. What the shell has of its own that the programme wants (a station's cells) is on the ground floor
    at the back. What needs a shed goes in the shell's own wing where it has one (the station's vehicle wing), then behind;
    what the floors cannot hold is the settlers' range, built on behind the yard in the host's kit; the yard is the shell's
    own walled one where it has one, carried on behind where the programme asks more. */
 function setOutShell(P,S,s){const b=S.bay,LV=S.levels,B=shellBays(S),plinth=LV[0].y,g=r2(Math.max(P.yard.gate,2.6)),hh=r2(3.6*s);
  const G={in:[],shed:[],apart:[]};
  for(const r of P.rooms){if(!(r.area>0))continue;const e={r};if(r.apart)G.apart.push(e);else if(SHED[r.id])G.shed.push(e);else G.in.push(e);}
  const kept=e=>!!(S.keep&&S.keep[e.r.id]),rank=e=>kept(e)?0:FRONT0[e.r.id]?1:UPPER[e.r.id]?3:2;
  G.in.sort((x,y)=>rank(x)-rank(y)||y.r.area-x.r.area||(x.r.id<y.r.id?-1:1));
  /* the stair: the passage's back bay, on every floor; the bays taken, by level and side */
  const k0=Math.max.apply(null,B.map(q=>q.rows[0])),used=B.map(()=>({W:{},E:{}})),rooms=[],loggias=[],over=[];
  for(const e of G.in){const nb=Math.max(1,Math.ceil(e.r.area*1.02/(b*b))),front=rank(e)===1,lv0=rank(e)>=2?Math.min(1,LV.length-1):0;let best=null;
   const order=[];for(let lv=lv0;lv<LV.length;lv++)order.push(lv);for(let lv=0;lv<lv0;lv++)order.push(lv);
   for(const lv of order){if(e.r.ceiling!=null&&LV[lv].h<e.r.ceiling-.02)continue;const R=B[lv].rows;
    for(const side of(front?['E','W']:['W','E']))for(let a=0;a<R.length;a++){let wm=99;
      for(let n=1;a+n<=R.length;n++){const k=R[a+n-1];if(used[lv][side][k]||!(B[lv][side][k]>0))break;wm=Math.min(wm,B[lv][side][k]);
       if(n*wm<nb)continue;const ar=Math.max(n,wm)/Math.min(n,wm),cost=n*wm*(1+.15*Math.max(0,ar-2)),pos=front?-(R[a]+n):kept(e)?R[a]:Math.abs(R[a]+n/2);
       const sq=Math.abs(n-wm);   /* the fewest bays (a sliver past two to one costs more), then the squarest block, then the place */
       if(!best||cost<best.cost||(cost===best.cost&&(sq<best.sq||(sq===best.sq&&pos<best.pos))))best={lv,side,a,n,wm,cost,sq,pos};break;}}
    if(best)break;}
   if(!best){over.push(e);continue;}
   const R=B[best.lv].rows,ka=R[best.a],kb=R[best.a+best.n-1];for(let q=0;q<best.n;q++)used[best.lv][best.side][R[best.a+q]]=1;
   const x0=best.side==='E'?b/2:-b/2-best.wm*b,x1=best.side==='E'?b/2+best.wm*b:-b/2;
   rooms.push(roomRec(e,'shell',best.lv,x0,x1,ka*b,(kb+1)*b,best.side==='E'?'W':'E',LV[best.lv].y,LV[best.lv].h));}
  const sk=S.skin(),bx=sk.map(p=>p[0]),bz=sk.map(p=>p[1]),X0=r2(Math.min.apply(null,bx)),X1=r2(Math.max.apply(null,bx)),Z0=r2(Math.min.apply(null,bz)),Z1=r2(Math.max.apply(null,bz));
  const ranges=[{id:'shell',x0:X0,x1:X1,z0:Z0,z1:Z1,levels:LV.map((q,i)=>r2((i+1<LV.length?LV[i+1].y:S.top)-q.y)),shell:S.id}];
  /* the yard: the shell's own, or one walled on behind it; the gate in its front wall (its own) or beside the shell */
  const foot=Math.abs(sk.reduce((t,p,i)=>{const q=sk[(i+1)%sk.length];return t+p[0]*q[1]-q[0]*p[1];},0))/2;
  let court,gate,free;
  if(S.yard){court={x0:S.yard.x0,x1:S.yard.x1,z0:S.yard.z0,z1:S.yard.z1};free=(court.x1-court.x0)*(court.z1-court.z0)-foot;
   if(free<P.yard.area){court.z0=r2(court.z0-(P.yard.area-free)/(court.x1-court.x0));free=P.yard.area;}
   gate={x0:r2(-g/2),x1:r2(g/2),z:court.z1,w:g,h:r2(Math.max(3,2.4*s+.6)),own:true};}
  else{const W=X1-X0+g,yd=r2(Math.max(8,P.yard.area/W));court={x0:X0,x1:r2(X1+g),z0:r2(Z0-yd),z1:Z0};free=r2(W*yd);
   gate={x0:X1,x1:r2(X1+g),z:r2(S.door.z),w:g,h:r2(Math.max(3,2.4*s+.6)),own:false};}
  /* sheds: the shell's own wing first, from its front back */
  if(S.wing){const w=S.wing;let c=w.z1;const rest=[];
   for(const e of G.shed){const len=r2(e.r.area*1.02/(w.x1-w.x0));if(c-len<w.z0-.01){rest.push(e);continue;}rooms.push(roomRec(e,'wing',0,w.x0,w.x1,c-len,c,w.face,plinth,w.h));c=r2(c-len);}
   G.shed=rest;ranges.push({id:'wing',x0:w.x0,x1:w.x1,z0:w.z0,z1:w.z1,levels:[w.h],shell:S.id});}
  /* the settlers' ranges: what the floors could not hold, in rows across the back of the yard, doors on the yard or the lane
     between two rows; a row is as deep as its first room wants (7 to 12 m) */
  let zb=court.z0;
  if(over.length){const Wc=court.x1-court.x0;let c=court.x0,D=0,row=0,open=null;
   const close=()=>{if(open){ranges.push({id:'added.'+row,x0:court.x0,x1:r2(Math.max(c,court.x0+3)),z0:r2(zb-D),z1:zb,levels:[hh]});zb=r2(zb-D-3);row++;c=court.x0;open=null;}};
   for(const e of over){const len=d=>r2(Math.max(3,e.r.area/d*1.12+.6));
    if(open&&c+len(D)>court.x1+.01)close();
    if(!open){D=r2(Math.min(12,Math.max(7,Math.sqrt(e.r.area/1.8))));if(len(D)>Wc)D=r2(e.r.area*1.12/(Wc-.6)+.01);open=true;}
    rooms.push(roomRec(e,'added.'+row,0,c,c+len(D),zb-D,zb,'S',plinth,hh));c=r2(c+len(D));}
   close();zb=r2(zb+3);}
  behind(G,zb-3,court.x1-court.x0,hh,plinth,rooms,ranges);
  const zmin=Math.min.apply(null,ranges.map(q=>q.z0).concat([court.z0])),zmax=Math.max(Z1,court.z1),xm=Math.max.apply(null,ranges.map(q=>Math.max(Math.abs(q.x0),Math.abs(q.x1))).concat([Math.abs(court.x0),Math.abs(court.x1)]));
  const lot={w:Math.ceil(2*xm+4),d:Math.ceil(zmax-zmin+5)};
  const stair={x0:-b/2,x1:b/2,z0:k0*b,z1:(k0+1)*b,y0:plinth,y1:LV[LV.length-1].y,w:1.6,core:true};
  const rowsAll=B[0].rows,passage={x0:-b/2,x1:b/2,z0:rowsAll[0]*b,z1:r2(S.door.z)};
  return{lot,frame:{kind:'reuse',storeys:LV.length,D:r2(zmax-court.z1),heights:{plinth,h0:ranges[0].levels[0],h1:ranges[0].levels[Math.min(1,LV.length-1)]},scale:s,court,courtFree:r2(free),gate,
   span:r2(2*xm),depth:r2(zmax-zmin),ranges,rooms,loggias,stair,gallery:null,reuseOwed:null,
   shell:{id:S.id,name:S.name,key:S.key,plan:S.plan,scale:S.scale,bay:b,levels:LV.map(q=>({id:q.id,name:q.name,y:q.y,h:q.h})),top:S.top,outline:LV.map((q,i)=>S.outline(i)),skin:sk,
    bays:B.map(q=>({rows:q.rows.slice(),W:q.rows.map(k=>q.W[k]),E:q.rows.map(k=>q.E[k])})),passage,door:Object.assign({},S.door),yard:S.yard?Object.assign({},S.yard):null,
    wing:S.wing?Object.assign({},S.wing):null,tower:S.tower?Object.assign({},S.tower):null,overflow:over.map(e=>e.r.id)},prog:P}};}

 const rectGap=(a,b)=>Math.max(Math.max(b.x0-a.x1,a.x0-b.x1),Math.max(b.z0-a.z1,a.z0-b.z1));
 const PLAN_RULES={
  'the programme is sound':H=>K.validate(H.frame.prog),
  'every room is set out, once':H=>{const bad=[],n={};for(const q of H.frame.rooms)n[q.id]=(n[q.id]||0)+1;
   for(const r of H.frame.prog.rooms){if(!(r.area>0))continue;if(n[r.id]!==1)bad.push(r.id+' set out '+(n[r.id]||0)+' times');}return bad;},
  'a room is as big as its programme asks':H=>H.frame.rooms.filter(q=>q.area<q.need*.98-.05).map(q=>q.id+': '+q.area+' m2 of '+q.need),
  'every number is a number':H=>H.frame.rooms.filter(q=>['x0','x1','z0','z1','y','h','area'].some(k=>typeof q[k]!=='number'||!isFinite(q[k]))).map(q=>q.id+': not a number'),
  'rooms do not overlap':H=>{const bad=[],R=H.frame.rooms;for(let i=0;i<R.length;i++)for(let j=i+1;j<R.length;j++){const a=R[i],b=R[j];
    if(a.level===b.level&&rectGap(a,b)<-.02)bad.push(a.id+' and '+b.id);}return bad;},
  'a room stands in its range, on a storey its range has':H=>{const bad=[];for(const q of H.frame.rooms){const g=H.frame.ranges.find(r=>r.id===q.range);
    if(!g){bad.push(q.id+': no range '+q.range);continue;}if(q.level>=g.levels.length)bad.push(q.id+': a storey its range lacks');
    if(q.x0<g.x0-.02||q.x1>g.x1+.02||q.z0<g.z0-.02||q.z1>g.z1+.02)bad.push(q.id+': outside its range');}return bad;},
  'what must stand apart does':H=>{const bad=[];for(const a of H.frame.rooms){if(a.apart==null)continue;
    for(const b of H.frame.rooms)if(b!==a&&rectGap(a,b)<a.apart-.02)bad.push(a.id+' is '+r2(rectGap(a,b))+' m from '+b.id+', not '+a.apart);}return bad;},
  'the gate takes what must pass it':H=>{const g=H.frame.gate,P=H.frame.prog,bad=[];if(g.w<P.yard.gate-.02)bad.push('the gate is '+g.w+' m, the programme asks '+P.yard.gate);
   if(g.h<Math.min(3,H.frame.heights.h0-.3)-.02)bad.push('the gate is '+g.h+' m high');return bad;},
  'the yard is as big as its programme asks':H=>{const c=H.frame.court,a=H.frame.courtFree==null?(c.x1-c.x0)*(c.z1-c.z0):H.frame.courtFree;return a<H.frame.prog.yard.area*.98?['the yard is '+r2(a)+' m2 of '+H.frame.prog.yard.area]:[];},
  'an upper room is reached':H=>H.frame.rooms.some(q=>q.level>=1)&&!(H.frame.stair&&(H.frame.gallery||H.frame.stair.core))?['rooms upstairs and no flight or gallery to them']:[],
  'a storey is high enough for who uses it':H=>{const b=H.frame.rooms.find(q=>q.id==='barracks'),pr=H.frame.prog.rooms.find(q=>q.id==='barracks');
   return b&&pr&&pr.ceiling!=null&&b.h<pr.ceiling-.02?['the barracks is '+b.h+' m high, its soldiers need '+pr.ceiling]:[];},
  'in a shell, a room is whole bays inside the skin, off the passage and the stair':H=>{const S=H.frame.shell,bad=[];if(!S)return bad;const b=S.bay;
   for(const q of H.frame.rooms){if(q.range!=='shell')continue;
    if([(q.x0-b/2)/b,(q.x1-b/2)/b,q.z0/b,q.z1/b].some(v=>Math.abs(v-Math.round(v))>.01))bad.push(q.id+': not on the shell\'s bays');
    const O=S.outline[q.level];if(!O){bad.push(q.id+': a floor the shell lacks');continue;}
    for(const c of[[q.x0,q.z0],[q.x1,q.z0],[q.x0,q.z1],[q.x1,q.z1]])if(!inPoly(O,c[0]*.985,c[1]*.985)){bad.push(q.id+': through the shell\'s skin');break;}
    if(q.x0<b/2-.01&&q.x1>-b/2+.01)bad.push(q.id+': in the passage');
    if(q.h>S.levels[q.level].h+.01)bad.push(q.id+': higher than its floor');}return bad;},
  'on its lot':H=>{const L=H.lot,F=H.frame,bad=[];for(const g of F.ranges)if(Math.abs(g.x0)>L.w/2+.02||Math.abs(g.x1)>L.w/2+.02)bad.push(g.id+' off the lot');
   if(F.depth>L.d)bad.push('deeper than its lot');return bad;}};
 function planText(H,gateName){const F=H.frame,P=F.prog,L=[],pad=(t,n)=>(t+'                                        ').slice(0,n);
  L.push(P.name.charAt(0).toUpperCase()+P.name.slice(1)+'   ['+H.id+']');
  L.push('  '+F.kind+(F.shell?' of '+F.shell.name+' ('+F.shell.levels.length+' floors, bays of '+F.shell.bay+' m off a passage from the door to the stair)':'')+', '+F.storeys+' storey'+(F.storeys>1?'s':'')+(F.shell?'':'; ranges '+F.D+' m deep')+'; '+F.span+' m on the street, '+F.depth+' m deep; lot '+H.lot.w+' x '+H.lot.d+' m; '+H.tris+' triangles.');
  L.push('  The gate '+F.gate.w+' m wide, '+F.gate.h+' m high'+(gateName?' ('+gateName+')':'')+'; the yard '+r2(F.courtFree==null?(F.court.x1-F.court.x0)*(F.court.z1-F.court.z0):F.courtFree)+' m2 ('+P.yard.name+').');
  for(const g of F.ranges){const rs=F.rooms.filter(q=>q.range===g.id);L.push('  '+pad(g.id,10)+r2(g.x1-g.x0)+' x '+r2(g.z1-g.z0)+' m, '+g.levels.length+' storey'+(g.levels.length>1?'s':''));
   for(const q of rs)L.push('     '+pad((q.level?'up '+q.level+' ':'     ')+q.name,40)+pad(q.area+' m2',11)+Object.keys(q.holds).filter(k=>k!=='payDays'&&k!=='days').map(k=>q.holds[k]+' '+k).join(', ')+(q.apart?'; apart '+q.apart+' m':''));}
  if(F.stair&&F.gallery)L.push('  A flight from the court to the gallery, '+F.gallery.w+' m wide, at '+F.gallery.y+' m.');
  if(F.shell)L.push('  The shell\'s own stair, at the back of the passage, serves its floors'+(F.shell.wing?'; '+F.shell.wing.name+' is the shell\'s':'')+(F.shell.overflow.length?'; built on behind in the host\'s kit: '+F.shell.overflow.join(', '):'')+'.');
  if(F.reuseOwed)L.push('  Owed: this is '+F.reuseOwed+' (the reuse frame); set out here as new-built.');
  return L.join('\n');}
 Object.assign(K,{FRONT0,UPPER,SHED,SHELLS,shellFor,shellBays,inPoly,setOut,rectGap,PLAN_RULES,planText});
 if(typeof module!=='undefined'&&module.exports)module.exports=K;
})(typeof window!=='undefined'?window:typeof globalThis!=='undefined'?globalThis:this);
