/* ================================================================= RED-CHALK REIVERS: the hold's houses, the record (88p, RVMOD)
   [G data]: plain records and pure functions; no three.js, no DOM. Draws only through core/rand (KRAND), order-free: every
   draw is keyed by (seed, name, salt), the name carrying the cell or slot id.
   The camp kit of bandit faction BF-04, the Red-Chalk / Broken-Kin Reivers (kits/highlands/PLAN-REIVERS.md): a Free-Clan
   company left unpaid, camped like an army that expects to be bought back. Three frames, by wealth:
     poor    shieling   one or two rough dry-stone cells under turf: a lie-up that has stood a season (PLAN section 8)
     middle  bastle     the Border byre-house: a beamed undercroft (mules, loot or ransom captives) and a hall above, reached
                        only from outside, by a stone stair or (at a foothold) a ladder up the gable
     rich    halfpeel   the captain's tower stopped short (a clan tower is earned at home: no crown), 2 or 3 storeys, joined
                        by ladders, and a lean-to guard room
   Spec on core/modhouse/10-core-modhouse.js (KMODHOUSE.create):
     RVMOD.house({id, world, wealth, seed, stage, role, ground})
       stage   foothold | established | surge | bought-back | shattered   (PLAN section 9; default established)
       role    officer | ransom | loot                                    (a bastle's undercroft; default drawn)
       ground  gorge | steppe                                             (column walls only in the gorge)
     RVMOD.validate(H), .edit(H, delta), .signature(H), .openings(H), .keyOf(H); RVMOD.STAGES, .ROLES, .GROUNDS
   Slots: '<cell>.wall', '<cell>.<edge>.<storey>.<n>' (openings; S is the road face, +z), '<cell>.roof', '<cell>.top',
   'ann.0' (a bastle's way up), 'dress.<n>'.
   Test: node kits/highlands/tests/test-hl-reivers.js. (File: kits/highlands/extra/88p-hl-rv-mod-record.js) */
const RVMOD=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,irng,r2,r3}=KMH;
 const MOD=.6,EPS=1e-6;
 const P=['poor'],M=['middle'],R=['rich'],MR=['middle','rich'],ALL=['poor','middle','rich'];

 /* the catalogue. t = wall thickness (m); sill/head = an opening's sill and head above its storey's floor; w = its width */
 const PARTS={
  /* walls (3) */
  rv_w_drystone:{slot:'wall',wealth:ALL,tris:60,t:.9,name:'unmortared gorge stone, pinned'},
  rv_w_rubble:  {slot:'wall',wealth:ALL,tris:60,t:.9,name:'mud-set rubble'},
  rv_w_column:  {slot:'wall',wealth:MR,tris:120,t:.9,name:'basalt dike posts, rubble between (the gorge only)'},
  /* doors (5) */
  rv_d_plank:   {slot:'door',wealth:ALL,tris:90,w:.9,name:'iron-strapped plank door'},
  rv_d_byre:    {slot:'door',wealth:M,tris:110,w:1.4,name:'wide byre door to the undercroft'},
  rv_d_yett:    {slot:'door',wealth:M,tris:220,w:1.0,name:'plank door and its iron yett (the ransom undercroft)'},
  rv_d_barred:  {slot:'door',wealth:MR,tris:130,w:.9,name:'barred plank door'},
  rv_d_hide:    {slot:'door',wealth:P,tris:30,w:.9,name:'hide flap, rolled up by day'},
  /* windows (4): no glass anywhere */
  rv_win_slit:   {slot:'window',wealth:ALL,tris:40,w:.3,sill:1.5,head:2.1,name:'slit with an oiled-hide pane'},
  rv_win_vent:   {slot:'window',wealth:M,tris:40,w:.4,sill:1.8,head:2.2,name:'byre vent high in the undercroft'},
  rv_win_grille: {slot:'window',wealth:MR,tris:90,w:.6,sill:1.0,head:1.8,name:'iron grille and an inner shutter'},
  rv_win_shutter:{slot:'window',wealth:ALL,tris:70,w:.7,sill:1.0,head:1.8,name:'plank shutters over a gut pane'},
  /* roofs (6) */
  rv_r_turf:  {slot:'roof',wealth:ALL,tris:120,pitch:25,name:'turf on poles'},
  rv_r_slab:  {slot:'roof',wealth:MR,tris:140,pitch:32,name:'stone slabs on poles'},
  rv_r_canvas:{slot:'roof',wealth:MR,tris:60,pitch:12,name:'the company\'s tarred canvas (a half-built house)'},
  rv_r_deck:  {slot:'roof',wealth:R,tris:120,name:'a flat turf deck behind a plain parapet (no crown)'},
  rv_r_hoard: {slot:'roof',wealth:R,tris:260,name:'a timber hoarding round the wall head under a low hip'},
  rv_r_none:  {slot:'roof',wealth:ALL,tris:30,name:'burnt out, open to the sky'},
  /* tops (4) */
  rv_t_smoke:  {slot:'top',wealth:ALL,tris:20,name:'smoke hole'},
  rv_t_chimney:{slot:'top',wealth:MR,tris:40,name:'rubble chimney on the gable'},
  rv_t_cresset:{slot:'top',wealth:R,tris:90,name:'the beacon: an iron cresset on a pole'},
  rv_t_none:   {slot:'top',wealth:ALL,tris:0,name:'nothing'},
  /* the way up to a bastle's hall (2) */
  rv_a_stair: {slot:'annex',wealth:M,tris:200,name:'outside stone stair up the gable'},
  rv_a_ladder:{slot:'annex',wealth:M,tris:60,name:'ladder up the gable (a foothold)'},
  /* dress (7) */
  rv_x_hand:   {slot:'dress',wealth:ALL,tris:12,name:'a red-chalk handprint by the door'},
  rv_x_tally:  {slot:'dress',wealth:ALL,tris:80,name:'red-chalk tallies on the wall'},
  rv_x_disc:   {slot:'dress',wealth:MR,tris:70,name:'a turned bronze clan disc over the door'},
  rv_x_bales:  {slot:'dress',wealth:M,tris:60,name:'tolled bales, chalk-striped'},
  rv_x_pennant:{slot:'dress',wealth:R,tris:40,name:'the company pennant flown upside down'},
  rv_x_lantern:{slot:'dress',wealth:M,tris:30,name:'a lantern on a bracket over the undercroft door (a yett is never left dark)'},
  rv_x_woodpile:{slot:'dress',wealth:ALL,tris:40,name:'a stack of gorge juniper'}
 };
 const STAGES=['foothold','established','surge','bought-back','shattered'];
 const ROLES=['officer','ransom','loot'];
 const GROUNDS=['gorge','steppe'];
 const KIND={poor:'shieling',middle:'bastle',rich:'halfpeel'};
 const WEALTH={poor:{frame:[['shieling',1]]},middle:{frame:[['bastle',1]]},rich:{frame:[['halfpeel',1]]}};
 const CAP={poor:3000,middle:7000,rich:9000};
 const FRAME_TRIS={poor:0,middle:0,rich:0};
 const MAX_JOIST=5.4;        /* the undercroft's beams: the inner span (rule) */
 const HALL_UP=2.7;          /* a bastle's hall floor stands this high: the undercroft's storey */

 const mods=(seed,name,a,b)=>r2(MOD*irng(seed,name,a,b));
 const stageOf=o=>STAGES.indexOf(o&&o.stage)>=0?o.stage:'established';

 /* a cell: x,z its min corner, w along x, d along z; hs its storeys' heights (the floor-to-floor) */
 function cell(id,x,z,w,d,hs,use,extra){return Object.assign({id,x:r3(x),z:r3(z),w:r2(w),d:r2(d),hs:hs.map(r2),storeys:hs.length,h:r2(hs[0]),use},extra||{});}
 const cellH=c=>r2(c.hs.reduce((a,b)=>a+b,0));
 const floorAt=(c,s)=>r2(c.hs.slice(0,s).reduce((a,b)=>a+b,0));

 function ctx(seed,wealth,o){
  o=o||{};
  const stage=stageOf(o);
  const role=wealth!=='middle'?null:(ROLES.indexOf(o.role)>=0?o.role:pickW(seed,'role',[['officer',3],['ransom',1],['loot',1]]));
  const ground=GROUNDS.indexOf(o.ground)>=0?o.ground:'gorge';
  return{stage,role,ground};
 }

 function frameOf(seed,wealth,kind0,o){
  const C=ctx(seed,wealth,o),kind=KIND[wealth],cells=[];let lot;
  if(kind==='shieling'){
   const n=u(seed,'n',1)<.6?1:2,d=pickW(seed,'span',[[4.2,1],[4.8,1]]);
   let x=0;for(let i=0;i<n;i++){const w=mods(seed,'len'+i,i?6:7,i?8:9);cells.push(cell('c'+i,x,0,w,d,[2.4],i?'store':'warm'));x+=w;}
   lot={w:r2(x+6),d:r2(d+6)};
  }else if(kind==='bastle'){
   /* the inner span (d less two walls) is the joists' reach: 4.2 to 5.4 m */
   const w=mods(seed,'len',12,16),d=mods(seed,'span',10,12);
   cells.push(cell('c0',0,0,w,d,[HALL_UP,2.7],'bastle'));
   lot={w:r2(w+8),d:r2(d+7)};
  }else{
   const st=C.stage==='foothold'?2:(u(seed,'st',1)<.55?3:2),ts=mods(seed,'tspan',9,10);
   cells.push(cell('c0',0,0,ts,ts,st===3?[2.7,2.7,2.7]:[2.7,2.7],'tower'));
   const lean=C.stage!=='foothold'&&u(seed,'lean',1)<.75;
   if(lean)cells.push(cell('c1',ts,r2(ts-4.8),mods(seed,'llen',7,8),4.8,[2.4],'guard'));
   lot={w:r2(ts+(lean?cells[1].w:0)+8),d:r2(ts+8)};
  }
  /* centre the house on the lot: the road face (+z) 3 m in from the lot line */
  let x0=1e9,x1=-1e9,z0=1e9,z1=-1e9;
  for(const c of cells){x0=Math.min(x0,c.x);x1=Math.max(x1,c.x+c.w);z0=Math.min(z0,c.z);z1=Math.max(z1,c.z+c.d);}
  const dx=-(x0+x1)/2,dz=lot.d/2-3-z1;
  for(const c of cells){c.x=r3(c.x+dx);c.z=r3(c.z+dz);}
  return{lot,frame:{kind,module:MOD,cells,storeys:Math.max(...cells.map(c=>c.storeys)),ctx:C}};
 }

 function styleOf(seed,wealth,F){
  const C=F.ctx;
  const wear=C.stage==='shattered'?'scorched':C.stage==='foothold'?'raw':'settled';
  return{stage:C.stage,role:C.role,ground:C.ground,wear,lit:false};
 }

 /* the openings a frame takes: [slot id, kind ('door'|'window'), part] */
 function fill(seed,wealth,F,S){
  const sl={},C=F.cells,st=S.stage,burnt=st==='shattered',foot=st==='foothold';
  for(const c of C){
   const col=S.ground==='gorge'&&wealth!=='poor'&&u(seed,'col'+c.id,1)<.3;
   sl[c.id+'.wall']=col?'rv_w_column':(u(seed,'wall'+c.id,1)<(st==='surge'||st==='bought-back'?.45:.25)?'rv_w_rubble':'rv_w_drystone');
  }
  if(F.kind==='shieling'){
   sl['c0.S.0.0']=u(seed,'door',1)<.5?'rv_d_hide':'rv_d_plank';
   sl['c0.E.0.0']=C.length>1?null:(u(seed,'win',1)<.5?'rv_win_shutter':'rv_win_slit');
   sl['c0.W.0.0']='rv_win_slit';
   if(C.length>1)sl['c1.E.0.0']='rv_win_shutter';
   for(const c of C)sl[c.id+'.roof']=burnt?'rv_r_none':'rv_r_turf';
   sl['c0.top']=burnt?'rv_t_none':'rv_t_smoke';if(C.length>1)sl['c1.top']='rv_t_none';
  }else if(F.kind==='bastle'){
   const role=S.role;
   sl['c0.S.0.0']=role==='ransom'?'rv_d_yett':'rv_d_byre';
   sl['c0.E.1.0']='rv_d_plank';                                  /* the hall's door, at the head of the stair */
   sl['c0.S.1.0']='rv_win_slit';sl['c0.S.1.1']=u(seed,'sw',1)<.5?'rv_win_grille':'rv_win_slit';
   sl['c0.N.1.0']=u(seed,'nw',1)<.6?'rv_win_shutter':'rv_win_grille';
   sl['c0.W.1.0']='rv_win_shutter';
   sl['c0.W.0.0']='rv_win_vent';sl['c0.N.0.0']=role==='ransom'?'rv_win_grille':'rv_win_vent';
   sl['c0.roof']=burnt?'rv_r_none':foot?'rv_r_canvas':(u(seed,'roof',1)<.55?'rv_r_slab':'rv_r_turf');
   sl['c0.top']=burnt||foot?'rv_t_none':(u(seed,'top',1)<.6?'rv_t_chimney':'rv_t_smoke');
   sl['ann.0']=foot?'rv_a_ladder':'rv_a_stair';
  }else{
   const T=C[0],n=T.storeys;
   sl['c0.S.0.0']='rv_d_barred';
   sl['c0.W.0.0']='rv_win_slit';
   for(let s=1;s<n;s++){
    sl['c0.S.'+s+'.0']=s===n-1?'rv_win_shutter':'rv_win_slit';
    sl['c0.N.'+s+'.0']=s===n-1?'rv_win_grille':'rv_win_slit';
    sl['c0.W.'+s+'.0']=s===n-1?'rv_win_shutter':'rv_win_slit';
    if(C.length<2)sl['c0.E.'+s+'.0']='rv_win_slit';
   }
   if(C.length<2)sl['c0.E.0.0']='rv_win_slit';
   sl['c0.roof']=burnt?'rv_r_none':(u(seed,'roof',1)<.5?'rv_r_hoard':'rv_r_deck');
   sl['c0.top']=burnt?'rv_t_none':'rv_t_cresset';
   if(C.length>1){sl['c1.S.0.0']='rv_d_plank';sl['c1.E.0.0']='rv_win_shutter';sl['c1.roof']=burnt?'rv_r_none':'rv_r_turf';sl['c1.top']=burnt?'rv_t_none':'rv_t_smoke';}
  }
  for(const k in sl)if(sl[k]==null)delete sl[k];
  /* the dress: every house carries the chalk; the rest by frame and role */
  const dress=['rv_x_hand'];
  if(!burnt&&u(seed,'tally',1)<.6)dress.push('rv_x_tally');
  if(wealth!=='poor'&&!burnt)dress.push('rv_x_disc');
  if(F.kind==='bastle'&&S.role==='loot'&&!burnt)dress.push('rv_x_bales');
  if(F.kind==='bastle'&&S.role==='ransom')dress.push('rv_x_lantern');
  if(F.kind==='halfpeel'&&!burnt)dress.push('rv_x_pennant');
  if(!burnt&&u(seed,'wood',1)<.5)dress.push('rv_x_woodpile');
  dress.forEach((p,i)=>{sl['dress.'+i]=p;});
  return sl;
 }

 function needOf(H){return{front:3,w:H.lot.w,d:H.lot.d};}
 function extraTris(H){let t=0;for(const c of H.frame.cells)t+=140*c.storeys;return t;}

 /* ---- the walls, openings and rooms: shared by interior() here and the planner (88q), so the rooms the interiors kit
    plans and the walls the page draws are one geometry. A free side's wall runs from its line inward by its thickness; a
    side two cells share (the tower and its lean-to) is the taller cell's wall, the lean-to's room inset by it. */
 const wallT=(H,c)=>(PARTS[H.slots[c.id+'.wall']]||{t:.9}).t;
 function lineOf(c,ed){
  return ed==='S'?{ax:'x',k:c.z+c.d,a:c.x,b:c.x+c.w,ry:0,n:[0,1]}:ed==='N'?{ax:'x',k:c.z,a:c.x,b:c.x+c.w,ry:Math.PI,n:[0,-1]}:
   ed==='E'?{ax:'z',k:c.x+c.w,a:c.z,b:c.z+c.d,ry:Math.PI/2,n:[1,0]}:{ax:'z',k:c.x,a:c.z,b:c.z+c.d,ry:-Math.PI/2,n:[-1,0]};
 }
 const OPP={N:'S',S:'N',E:'W',W:'E'};
 function against(F,c,ed){
  const L=lineOf(c,ed),out=[];
  for(const o of F.cells){if(o===c)continue;const Mm=lineOf(o,OPP[ed]);if(Math.abs(Mm.k-L.k)>EPS)continue;
   const lo=Math.max(L.a,Mm.a),hi=Math.min(L.b,Mm.b);if(hi-lo>EPS)out.push({o,lo:r3(lo),hi:r3(hi)});}
  return out;
 }
 /* the free stretch of a side (its longest), and a side's inset: a shared side is the other (first-listed) cell's wall */
 function freeOf(F,c,ed){
  const L=lineOf(c,ed);let iv=[[L.a,L.b]];
  for(const A of against(F,c,ed)){const nx=[];for(const [a,b] of iv){if(A.hi<=a||A.lo>=b){nx.push([a,b]);continue;}
   if(A.lo>a)nx.push([a,A.lo]);if(A.hi<b)nx.push([A.hi,b]);}iv=nx;}
  return iv.filter(v=>v[1]-v[0]>.3).sort((p,q)=>(q[1]-q[0])-(p[1]-p[0]));
 }
 function insetOf(H,c,ed){
  const A=against(H.frame,c,ed);
  /* the first-listed cell draws a shared wall on its own side of the line: the later cell's room runs to the line */
  return A.some(x=>H.frame.cells.indexOf(x.o)<H.frame.cells.indexOf(c))?0:wallT(H,c);
 }
 /* the openings: {id, part, kind: door | window | inner, cell, ed, storey, x, z (on the side's line), ry (outward), w,
    y (the storey's floor), y0, y1 (above y), a, b (an inner doorway's cells)} */
 function openings(H){
  const F=H.frame,out=[],per={};
  const keys=Object.keys(H.slots).sort();
  const isOp=k=>/^c\d+\.[NSEW]\.\d+\.\d+$/.test(k);
  for(const k of keys){if(!isOp(k))continue;const a=k.split('.'),e=a[0]+'.'+a[1]+'.'+a[2];per[e]=Math.max(per[e]==null?0:per[e],+a[3]+1);}
  for(const k of keys){if(!isOp(k))continue;
   const a=k.split('.'),p=H.slots[k],part=PARTS[p],c=F.cells.find(q=>q.id===a[0]),ed=a[1],s=+a[2],n=per[a[0]+'.'+a[1]+'.'+a[2]];
   const L=lineOf(c,ed),iv=freeOf(F,c,ed)[0]||[L.a,L.b],isDoor=part.slot==='door';
   /* a bastle's hall door stands toward the north end of its gable, where the stair arrives; the rest spread evenly */
   let f=(+a[3]+.5)/n;
   if(F.kind==='bastle'&&ed==='E'&&s===1&&isDoor)f=.25;
   if(F.kind==='bastle'&&ed==='S'&&s===0&&isDoor)f=.5;
   if(F.kind==='bastle'&&ed==='S'&&s===1)f=n>1?(+a[3]?.82:.18):.18;
   const t=r3(iv[0]+f*(iv[1]-iv[0])),y=floorAt(c,s),hs=c.hs[s];
   out.push({id:k,part:p,kind:isDoor?'door':'window',cell:c.id,ed,storey:s,x:L.ax==='x'?t:L.k,z:L.ax==='x'?L.k:t,ry:L.ry,
    w:part.w,y,y0:isDoor?0:part.sill,y1:isDoor?r2(Math.min(2.0,hs-.35)):Math.min(part.head,r2(hs-.3))});
  }
  /* the second cell (the lean-to, the shieling's store) opens into the first's ground storey through the shared wall */
  if(F.cells.length>1){const T=F.cells[0],Lc=F.cells[1],L=lineOf(T,'E'),A=against(F,T,'E')[0];
   const t=r3((A.lo+A.hi)/2);
   out.push({id:'in.c0.c1',part:null,kind:'inner',cell:'c0',ed:'E',storey:0,x:L.k,z:t,ry:L.ry,w:.8,y:0,y0:0,y1:2.0,a:'c0',b:'c1'});}
  return out;
 }
 function roomKind(H,c,s){
  /* a bastle's hall is a household's (the officer's, the loot-keeper's): hearth, beds and the larder; the ransom house's hall
     is the guards' dormitory over the captives */
  if(c.use==='bastle')return s===0?({officer:'stable',ransom:'cell',loot:'store'}[H.style.role]||'store'):(H.style.role==='ransom'?'dormitory':'cottage');
  if(c.use==='tower')return c.storeys===3?['armoury','war_room','bedroom'][s]:['armoury','bedroom'][s];
  if(c.use==='guard')return'guard';
  return c.use==='warm'?'cottage':'store';
 }
 /* the house's rooms as a kits/interiors set item: one room a cell storey, inset by the walls, a door listed in both rooms
    it joins, the tower's storeys joined by a ladder fixture in each; a bastle's hall has its own door at the stair head */
 function interior(H){
  const F=H.frame,rooms=[],O=openings(H);
  if(H.style.stage==='shattered')return null;   /* burnt out: no rooms to furnish */
  for(const c of F.cells){
   const iN=insetOf(H,c,'N'),iS=insetOf(H,c,'S'),iE=insetOf(H,c,'E'),iW=insetOf(H,c,'W');
   const x0=r3(c.x+iW),x1=r3(c.x+c.w-iE),z0=r3(c.z+iN),z1=r3(c.z+c.d-iS);
   for(let s=0;s<c.storeys;s++){
    /* a storey's room stops under the floor above (0.2 m), a bastle's undercroft under its joists too (0.45 m), the tower's top
       storey under its roof deck (0.2 m), the lean-to's under its boarded ceiling */
    const y=floorAt(c,s),top=r3(floorAt(c,s+1)-(s+1<c.storeys?(c.use==='bastle'&&s===0?.45:.2):c.use==='tower'?.2:c.use==='guard'?.08:0));
    const Rm={id:c.id+(c.storeys>1?'s'+s:''),kind:roomKind(H,c,s),poly:[[x0,z0],[x1,z0],[x1,z1],[x0,z1]],y,h:r2(top-y),doors:[],fixtures:[]};
    if(c.use==='tower')Rm.fixtures.push({id:'ladder',kind:'ladder',x:r3(x0+.45),z:r3(z0+.35),ry:0,w:.6,d:.5,h:Rm.h,reach:false});
    rooms.push(Rm);}
  }
  const roomOf=(cid,s)=>rooms.find(Rm=>Rm.id===cid||Rm.id===cid+'s'+s);
  for(const o of O){if(o.kind==='window')continue;
   const c=F.cells.find(x=>x.id===o.cell),L=lineOf(c,o.ed),ins=insetOf(H,c,o.ed);
   if(o.kind==='door'){roomOf(o.cell,o.storey).doors.push({id:o.id,at:[r3(o.x-L.n[0]*ins),r3(o.z-L.n[1]*ins)],w:o.w,to:'street'});continue;}
   /* the shared wall is the first cell's, on its own side of the line: each room's doorway sits on its own face of it */
   const A=roomOf(o.a,0),B=roomOf(o.b,0),cA=F.cells.find(x=>x.id===o.a),LA=lineOf(cA,o.ed),iA=insetOf(H,cA,o.ed);
   A.doors.push({id:o.id,at:[r3(o.x-LA.n[0]*iA),r3(o.z-LA.n[1]*iA)],w:o.w,to:'.'+B.id});
   B.doors.push({id:o.id,at:[o.x,o.z],w:o.w,to:'.'+A.id,leaf:false,swing:'out'});
  }
  return{key:'rv_'+F.kind+'@'+H.seed,set:'reivers',name:'Reivers\' '+F.kind+' ('+H.style.stage+(H.style.role?', '+H.style.role:'')+')',
   culture:'rustic',wealth:{poor:.2,middle:.4,rich:.6}[H.wealth],types:[F.kind==='halfpeel'?'military':'single-family dwelling'],lot:[H.lot.w,H.lot.d],bodies:[],rooms,units:1,
   residence:F.kind!=='bastle'||H.style.role!=='ransom',house:H.id,note:'RVMOD.interior ('+F.kind+', '+F.cells.length+' cells)'};
 }

 const isOpening=sl=>/^c\d+\.[NSEW]\.\d+\.\d+$/.test(sl);
 const RULES={
  'within triangle cap':H=>H.tris<=CAP[H.wealth]?[]:[H.tris+' > '+CAP[H.wealth]],
  'parts in the right slots':H=>{const b=[];
   for(const sl in H.slots){const id=H.slots[sl],p=PARTS[id];
    if(!p){b.push(sl+': unknown part '+id);continue;}
    if(p.wealth.indexOf(H.wealth)<0)b.push(sl+': '+id+' not for '+H.wealth);
    const want=/\.wall$/.test(sl)?'wall':/\.roof$/.test(sl)?'roof':/\.top$/.test(sl)?'top':/^ann\./.test(sl)?'annex':/^dress\./.test(sl)?'dress':
     isOpening(sl)?(p.slot==='door'?'door':'window'):null;
    if(want!==p.slot)b.push(sl+': '+id+' is a '+p.slot+' part');}
   return b;},
  'cells on the module':H=>{const b=[];for(const c of H.frame.cells)for(const k of ['w','d']){
   const q=c[k]/MOD;if(Math.abs(q-Math.round(q))>1e-6)b.push(c.id+' '+k+' '+c[k]+' off the 0.6 m module');}return b;},
  'a bastle undercroft spans at most 5.4 m':H=>{const b=[];if(H.frame.kind!=='bastle')return b;
   for(const c of H.frame.cells){const sp=Math.min(c.w,c.d)-2*wallT(H,c);if(sp>MAX_JOIST+EPS)b.push(c.id+' spans '+r2(sp)+' m');}return b;},
  'a bastle hall is reached from outside only':H=>{const b=[];if(H.frame.kind!=='bastle')return b;
   const O=openings(H),up=O.filter(o=>o.kind==='door'&&o.storey===1);
   if(up.length!==1)b.push(up.length+' doors into the hall');
   if(!/^rv_a_(stair|ladder)$/.test(H.slots['ann.0']||''))b.push('no stair or ladder up to the hall');
   if(O.some(o=>o.kind==='inner'))b.push('an inner way between undercroft and hall');return b;},
  'no window under 1.8 m on the road side':H=>{const b=[];for(const o of openings(H)){if(o.kind!=='window'||o.ed!=='S')continue;
   if(o.y+o.y0<1.8-EPS)b.push(o.id+': sill at '+r2(o.y+o.y0)+' m');}return b;},
  'the half-peel: at most 3 storeys, no crown':H=>{const b=[];if(H.frame.kind!=='halfpeel')return b;
   const T=H.frame.cells[0];if(T.storeys>3)b.push(T.storeys+' storeys');
   const r=H.slots['c0.roof'];if(['rv_r_deck','rv_r_hoard','rv_r_none'].indexOf(r)<0)b.push('roof '+r);return b;},
  'a yett only on an undercroft, never dark behind':H=>{const b=[];for(const sl in H.slots){if(H.slots[sl]!=='rv_d_yett')continue;
   if(!/\.0\.\d+$/.test(sl)||H.frame.kind!=='bastle')b.push(sl+': a yett off the undercroft');
   if(!Object.keys(H.slots).some(k=>H.slots[k]==='rv_x_lantern'))b.push(sl+': no lantern behind the yett');}return b;},
  'no glass':H=>{const b=[];for(const sl in H.slots){const p=PARTS[H.slots[sl]];if(p&&p.glass)b.push(sl);}return b;},
  'roofless only when shattered, canvas only at a foothold':H=>{const b=[],st=H.style.stage;
   for(const c of H.frame.cells){const r=H.slots[c.id+'.roof'];if(!r){b.push(c.id+' has no roof');continue;}
    if(r==='rv_r_none'&&st!=='shattered')b.push(c.id+': roofless at '+st);
    if(st==='shattered'&&r!=='rv_r_none')b.push(c.id+': roofed while shattered');
    if(r==='rv_r_canvas'&&st!=='foothold')b.push(c.id+': canvas at '+st);}return b;},
  'windows fit their storey':H=>{const b=[];for(const o of openings(H)){if(o.kind!=='window')continue;
   const c=H.frame.cells.find(x=>x.id===o.cell);if(o.y1<=o.y0+.2||o.y0+.25>c.hs[o.storey])b.push(o.id+': '+o.y0+' to '+o.y1+' in '+c.hs[o.storey]+' m');}return b;},
  'openings on free stretches':H=>{const b=[];for(const o of openings(H)){if(o.kind==='inner')continue;
   const c=H.frame.cells.find(x=>x.id===o.cell),iv=freeOf(H.frame,c,o.ed)[0];
   if(!iv){b.push(o.id+': no free stretch');continue;}const t=lineOf(c,o.ed).ax==='x'?o.x:o.z;
   if(t-o.w/2<iv[0]+.35-EPS||t+o.w/2>iv[1]-.35+EPS)b.push(o.id+' at '+t+' off '+iv.join('..'));}return b;},
  'every room at least 2.2 m clear':H=>{const b=[];for(const Rm of (H.interior?H.interior.rooms:[])){const xs=Rm.poly.map(p=>p[0]),zs=Rm.poly.map(p=>p[1]);
   const w=Math.max(...xs)-Math.min(...xs),d=Math.max(...zs)-Math.min(...zs);if(w<2.2-1e-6||d<2.2-1e-6)b.push(Rm.id+' '+r2(w)+' x '+r2(d));}return b;},
  'zero electric light':H=>{const b=[];if(H.style.lit)b.push('style.lit');for(const sl in H.slots){const p=PARTS[H.slots[sl]];if(p&&p.lit)b.push(sl);}return b;}
 };

 function signature(H){
  const S=H.style,ks=Object.keys(H.slots).sort();
  return[H.wealth,H.frame.kind,S.stage,S.role||'-',S.ground].join('/')+'|'+H.frame.cells.map(c=>c.id+':'+c.w+'x'+c.d+'x'+c.storeys).join(',')+'|'+
   ks.map(k=>k+'='+H.slots[k]).join(',');
 }

 const E=KMH.create({
  name:'RVMOD',kitId:'reivers',idPrefix:'rv-',defaultWealth:'middle',
  parts:PARTS,wealth:WEALTH,cap:CAP,frameTris:FRAME_TRIS,
  frameOf,styleOf,fill,needOf,extraTris,rules:RULES,signature,interior
 });
 E.STAGES=STAGES;E.ROLES=ROLES;E.GROUNDS=GROUNDS;E.KIND=KIND;E.HALL_UP=HALL_UP;E.MAX_JOIST=MAX_JOIST;
 E.openings=openings;E.freeOf=freeOf;E.lineOf=lineOf;E.against=against;E.insetOf=insetOf;E.wallT=wallT;E.cellH=cellH;E.floorAt=floorAt;E.OPP_ED=OPP;
 E.keyOf=H=>'rv_'+H.frame.kind+'@'+H.seed+':'+[H.style.stage,H.style.role||'-',H.style.ground].join(',');
 return E;
})();
if(typeof module!=='undefined')module.exports=RVMOD;
