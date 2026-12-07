/* ================================================================= XANADU: guild halls and mercenary halls, the record (XHALL)
   [G data]: plain records; no three.js, no DOM. Steps H1 and H2 of core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md (the owner,
   2026-12-07: "do h1", "and h2"). core/hall (KHALL) says what a hall must hold; this is the Xanadu kit's SPEC on core/modhouse
   that sets a programme out as a building: ranges round a yard, a room a rectangle on a storey, a gate the cart passes.
     XHALL.hall({kind, trade, rank, masters | tradition, host, atm | bourse, seed, id})   the record:
        kind 'guild' (trade, rank or masters), 'company' (tradition, rank 'lodge' | 'hall'), 'bourse' (bourse: a KHALL bourse id)
        -> {id, wealth (the rank), seed, lot, frame, style, slots, need, tris}
        frame {kind 'hallyard' | 'court', storeys, D (a range's depth), heights {plinth, h0, h1}, court {x0, x1, z0, z1},
               gate {x0, x1, z, w, h}, ranges [{id, x0, x1, z0, z1, levels}], rooms [...], loggias [...], stair, prog}
        a room {id, name, range, level, x0, x1, z0, z1, y, h, area, need, holds, own, apart, door [x, z], face}
        prog: the KHALL programme it sets out, whole
     XHALL.validate(H), XHALL.edit(H, delta), XHALL.signature(H)      the engine's
     XHALL.text(H)                                                    the plan as text: each range and what stands in it
   The two frames: 'hallyard' (a lodge, a town guild's hall, a band's lodge): the hall on the street, a range down one side
   of the yard behind it, the cart gate beside the hall. 'court' (a great hall, a company's hall, a bourse): ranges round a
   court, the gate through the middle of the front range, sheds for what is too big for a range (stables, a gun park, a
   walker bay) in rows behind, and whatever must stand apart (a still house, a magazine) behind those, its distance clear.
   An upper room is reached by a gallery on the court side and one flight up to it. The frames 'tower house' and 'row front'
   of the proposal are not here yet; nor is the reuse of an Ancient shell (H3): a programme that asks for one is set out as
   a court and says so (frame.reuseOwed).
   Xanadu's own fixed halls stay (xa_guild_*, xa_muster, xa_barracks): a town mixes them with these. */
const XHALL=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const KH=typeof KHALL!=='undefined'?KHALL:require('../../../core/hall/10-core-hall.js');
 const r2=KMH.r2,pickW=KMH.pickW;
 /* where a room goes: the public rooms on the street, the rooms that are slept or sat in above, the big ground rooms behind */
 const FRONT0={counting:1,strongroom:1,porter:1,assay:1,weigh:1,samples:1,dispensary:1,notary:1,floor:1,tavern:1,charters:1,vault:1,paymaster:1,bond:1,tea:1,contract:1};
 const UPPER={hall:1,wardens:1,banquet:1,guests:1,marks:1,loft:1,officers:1,barracks:1,infirmary:1};
 const SHED={stables:1,lines:1,guns:1,wains:1,walkerbay:1,bay:1,timber:1,range:1,quay:1,pool:1,ropes:1,tents:1,water:1,raptors:1,stabling:1,roost:1};
 const PARTS={
  'gate.arch':{slot:'gate',wealth:['lodge','hall','great'],tris:260,name:'keyhole arch'},
  'gate.beam':{slot:'gate',wealth:['lodge','hall','great'],tris:120,name:'timber lintel on corbels'},
  'crown.gilt':{slot:'gatecrown',wealth:['hall','great'],tris:700,name:'gilt roof over the gate'},
  'crown.parapet':{slot:'gatecrown',wealth:['lodge','hall','great'],tris:80,name:'raised parapet over the gate'},
  kemar:{slot:'band',wealth:['lodge','hall','great'],tris:200,name:'red band with gilt roundels'},
  paint:{slot:'band',wealth:['lodge','hall','great'],tris:60,name:'painted band'},
  'sign.roundel':{slot:'sign',wealth:['lodge','hall','great'],tris:90,name:'the owner\'s emblem, a roundel over the gate'},
  'sign.board':{slot:'sign',wealth:['lodge','hall','great'],tris:40,name:'a painted board over the gate'},
  'win.tib':{slot:'win',wealth:['lodge','hall','great'],tris:40,name:'Tibetan window'},
  'win.slit':{slot:'win',wealth:['lodge','hall','great'],tris:20,name:'slit window'},
  show:{slot:'show',wealth:['lodge','hall','great'],tris:600,name:'what a visitor remembers, in the yard or on the street'}};
 const WEALTH={lodge:{frame:[['hallyard',1]]},hall:{frame:[['hallyard',1],['court',1]]},great:{frame:[['court',1]]}};
 const CAP={lodge:14000,hall:30000,great:60000};
 /* an emblem's colour, by who owns the hall (proposed) */
 const EMBLEM={goldsmiths:0xc8a23a,alchemists:0x3f7f6a,masons:0x9a9a94,farmers:0x8a9a3a,miners:0x5a4a3a,spicers:0xb5521e,
  'MC-01':0x4a5a6a,'MC-02':0xa8302a,'MC-03':0xd8a23a,'MC-04':0x8a8fa8,'MC-05':0x6a4a8a,'MC-06':0x2f6a4a,'MC-07':0xb5621e,'MC-08':0xc8b48a,'MC-09':0x5a6a7a,'MC-10':0x1f4f7a,'MC-11':0x5a5248,'MC-12':0x6a8a3a,bourse:0xc8a23a};

 function programme(o){if(o.prog)return o.prog;const kind=o.kind||(o.tradition?'company':o.bourse?'bourse':'guild');
  if(kind==='bourse')return KH.bourse(o.bourse);
  if(kind==='company')return KH.company({tradition:o.tradition,kind:o.rank==='lodge'?'lodge':'hall',seed:o.seed,host:o.host==null?'xanadu':o.host,atm:o.atm});
  return KH.guild({trade:o.trade,rank:o.rank,masters:o.masters,seed:o.seed,culture:o.culture==null?'xanadu':o.culture,patron:o.patron});}
 const wealthOf=P=>P.kind==='bourse'?'great':P.rank==='lodge'?'lodge':P.rank==='great'?'great':'hall';

 /* a programme set out: ranges round a yard */
 function frameOf(seed,wealth,_kind,o){o=o||{};const P=programme(Object.assign({},o,{seed})),s=P.counts.scale==null?1:P.counts.scale;
  const court=P.kind==='bourse'||P.rank==='great'||(P.kind==='company'&&P.rank==='hall'),two=P.rank!=='lodge';
  const D=r2((P.rank==='lodge'?6:P.rank==='hall'?7:8)*(s>1?Math.sqrt(s):1)),plinth=.45,h0=r2(3.6*s),h1=r2(3.8*s),g=r2(Math.max(P.yard.gate,2.6));
  /* a room's length along its range: its programme's floor, and an eighth and a door's width more for its walls and its way in */
  const len=r=>r2(Math.max(3,r.area/D*1.12+.6)),G={f0:[],f1:[],s0:[],s1:[],shed:[],apart:[]};
  for(const r of P.rooms){if(!(r.area>0))continue;const e={r,len:len(r)};
   if(r.apart)G.apart.push(e);else if(FRONT0[r.id])G.f0.push(e);
   else if(UPPER[r.id])(two?G.f1:(r.id==='hall'||r.id==='wardens'?G.f0:G.s0)).push(e);
   else if(SHED[r.id])G.shed.push(e);else G.s0.push(e);}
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
  const put=(e,range,level,a0,a1,b0,b1,face)=>{const r=e.r,x=[Math.min(a0,a1),Math.max(a0,a1)],z=[Math.min(b0,b1),Math.max(b0,b1)];
   const door=face==='S'?[r2((x[0]+x[1])/2),z[1]]:face==='N'?[r2((x[0]+x[1])/2),z[0]]:face==='E'?[x[1],r2((z[0]+z[1])/2)]:[x[0],r2((z[0]+z[1])/2)];
   rooms.push({id:r.id,name:r.name,range,level,x0:r2(x[0]),x1:r2(x[1]),z0:r2(z[0]),z1:r2(z[1]),y:r2(plinth+(level?h0:0)),h:level?h1:h0,area:r2((x[1]-x[0])*(z[1]-z[0])),need:r.area,
    holds:r.holds,own:!!r.own,apart:r.apart==null?null:r.apart,door,face});};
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
  /* sheds behind, a lane between; then what must stand apart */
  let zb=-Dy/2-3,ns=0;
  /* a shed is about half again as wide as deep (a walker, a wain and a row of stalls want depth), no wider than the compound */
  for(const e of G.shed){const w=r2(Math.min(TW,Math.max(8,Math.sqrt(e.r.area*1.5)))),d=r2(Math.max(6.6,e.r.area*1.18/w+.6));put(e,'shed.'+ns,0,-w/2,w/2,zb-d,zb,'S');
   ranges.push({id:'shed.'+ns,x0:r2(-w/2),x1:r2(w/2),z0:r2(zb-d),z1:r2(zb),levels:[r2(Math.max(h0*1.15,e.r.id==='walkerbay'||e.r.id==='bay'?6:0))]});zb-=d+3;ns++;}
  let na=0;for(const e of G.apart){const w=r2(Math.max(4,Math.sqrt(e.r.area*1.4))),d=r2(e.r.area/w),z1=zb+3-e.r.apart-.5;
   put(e,'apart.'+na,0,-w/2,w/2,z1-d,z1,'S');ranges.push({id:'apart.'+na,x0:r2(-w/2),x1:r2(w/2),z0:r2(z1-d),z1:r2(z1),levels:[h0]});zb=z1-d-3;na++;}
  /* the flight to the gallery, on the court side of the front range's left end, where a room upstairs is */
  const anyUp=rooms.some(q=>q.level===1),run=r2(h0/Math.tan(.6));
  const stair=anyUp?{x0:r2(cx0+.2),x1:r2(cx0+.2+run),z0:r2(zF-1.3),z1:r2(zF-.1),y0:plinth,y1:r2(plinth+h0),w:1.2}:null;
  const zmin=Math.min.apply(null,ranges.map(q=>q.z0).concat([-Dy/2])),lot={w:Math.ceil(TW+4),d:Math.ceil(zF+D-zmin+5)};
  return{lot,frame:{kind:court?'court':'hallyard',storeys:two?2:1,D,heights:{plinth,h0,h1},scale:s,court:{x0:r2(cx0),x1:r2(cx1),z0:r2(-Dy/2),z1:r2(zF)},
   gate:{x0:r2(gx0),x1:r2(gx1),z:r2(zF+D),w:r2(gx1-gx0),h:r2(Math.min(h0-.3,Math.max(3,2.4*s+.6)))},span:TW,depth:r2(zF+D-zmin),ranges,rooms,loggias,stair,
   gallery:anyUp?{y:r2(plinth+h0),w:1.3}:null,reuseOwed:P.reuse||null,prog:P}};}

 function styleOf(seed,wealth,F){const P=F.prog,key=P.kind==='guild'?P.trade:P.kind==='company'?P.tradition:'bourse';
  return{owner:key,kind:P.kind,emblem:EMBLEM[key]==null?0xc8a23a:EMBLEM[key],skin:'wash',lavish:r2(wealth==='great'?.9:wealth==='hall'?.6:.3)};}
 function fill(seed,wealth,F){const slots={};
  slots.gate=pickW(seed,'gate',wealth==='lodge'?[['gate.beam',3],['gate.arch',1]]:[['gate.arch',3],['gate.beam',1]]);
  slots.gatecrown=wealth==='lodge'?'crown.parapet':pickW(seed,'gatecrown',wealth==='great'?[['crown.gilt',1]]:[['crown.gilt',1],['crown.parapet',1]]);
  slots.band=pickW(seed,'band',wealth==='lodge'?[['paint',1]]:[['kemar',2],['paint',1]]);
  slots.sign=pickW(seed,'sign',[['sign.roundel',3],['sign.board',1]]);
  slots.win=F.prog.kind==='company'?pickW(seed,'win',[['win.slit',2],['win.tib',1]]):'win.tib';
  slots.show='show';return slots;}
 const needOf=H=>({front:1.5,w:H.frame.span,d:H.frame.depth});
 const extraTris=H=>H.frame.ranges.reduce((t,q)=>t+420*q.levels.length,0)+H.frame.rooms.length*140+600;

 const rectGap=(a,b)=>Math.max(Math.max(b.x0-a.x1,a.x0-b.x1),Math.max(b.z0-a.z1,a.z0-b.z1));
 const RULES={
  'the programme is sound':H=>KH.validate(H.frame.prog),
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
  'the yard is as big as its programme asks':H=>{const c=H.frame.court,a=(c.x1-c.x0)*(c.z1-c.z0);return a<H.frame.prog.yard.area*.98?['the yard is '+r2(a)+' m2 of '+H.frame.prog.yard.area]:[];},
  'an upper room is reached':H=>H.frame.rooms.some(q=>q.level===1)&&!(H.frame.stair&&H.frame.gallery)?['rooms upstairs and no flight or gallery to them']:[],
  'a storey is high enough for who uses it':H=>{const b=H.frame.rooms.find(q=>q.id==='barracks'),pr=H.frame.prog.rooms.find(q=>q.id==='barracks');
   return b&&pr&&pr.ceiling!=null&&b.h<pr.ceiling-.02?['the barracks is '+b.h+' m high, its soldiers need '+pr.ceiling]:[];},
  'on its lot':H=>{const L=H.lot,F=H.frame,bad=[];for(const g of F.ranges)if(Math.abs(g.x0)>L.w/2+.02||Math.abs(g.x1)>L.w/2+.02)bad.push(g.id+' off the lot');
   if(F.depth>L.d)bad.push('deeper than its lot');return bad;},
  'under its cap':H=>H.tris>CAP[H.wealth]?[H.tris+' triangles over '+CAP[H.wealth]]:[]};

 const E=KMH.create({name:'XHALL',kitId:'xanadu-hall',idPrefix:'xhall-',defaultWealth:'hall',parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:{},
  frameOf,styleOf,fill,needOf,extraTris,rules:RULES,signature:H=>[H.frame.prog.id,H.frame.kind,Object.keys(H.slots).sort().map(k=>k+'='+H.slots[k]).join(',')].join('|')});
 const hall=o=>{o=o||{};const P=programme(o);return E.house(Object.assign({},o,{wealth:wealthOf(P),prog:P,seed:o.seed==null?P.seed:o.seed,id:o.id==null?'xh.'+P.id:o.id}));};
 function text(H){const F=H.frame,P=F.prog,L=[],pad=(s,n)=>(s+'                                        ').slice(0,n);
  L.push(P.name.charAt(0).toUpperCase()+P.name.slice(1)+'   ['+H.id+']');
  L.push('  '+F.kind+', '+F.storeys+' storey'+(F.storeys>1?'s':'')+'; ranges '+F.D+' m deep; '+F.span+' m on the street, '+F.depth+' m deep; lot '+H.lot.w+' x '+H.lot.d+' m; '+H.tris+' triangles.');
  L.push('  The gate '+F.gate.w+' m wide, '+F.gate.h+' m high ('+E.PARTS[H.slots.gate].name+'); the yard '+r2((F.court.x1-F.court.x0)*(F.court.z1-F.court.z0))+' m2 ('+P.yard.name+').');
  for(const g of F.ranges){const rs=F.rooms.filter(q=>q.range===g.id);L.push('  '+pad(g.id,10)+r2(g.x1-g.x0)+' x '+r2(g.z1-g.z0)+' m, '+g.levels.length+' storey'+(g.levels.length>1?'s':''));
   for(const q of rs)L.push('     '+pad((q.level?'up   ':'     ')+q.name,40)+pad(q.area+' m2',11)+Object.keys(q.holds).filter(k=>k!=='payDays'&&k!=='days').map(k=>q.holds[k]+' '+k).join(', ')+(q.apart?'; apart '+q.apart+' m':''));}
  if(F.stair)L.push('  A flight from the court to the gallery, '+F.gallery.w+' m wide, at '+F.gallery.y+' m.');
  if(F.reuseOwed)L.push('  Owed: this is '+F.reuseOwed+' (the reuse frame, H3); set out here as new-built.');
  return L.join('\n');}
 return Object.assign(E,{hall,text,programme,EMBLEM,FRONT0,UPPER,SHED,rectGap});
})();
if(typeof module!=='undefined')module.exports=XHALL;
