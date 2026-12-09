// TARGET: keepwell — Keepwell, the Order of Historians' second house and operational command at Talia (HM-10;
// core/region/KEEPWELL-SCOPE.md; the owner, 2026-12-07: "I agree where keepwell stands and all other decisions, commence build").
// [G data]: plain records and pure functions; no three.js, no DOM. Step K0 of the scope: the 800 as role records, the house as
// six parts each set out by core/hall, and where each stands in the precinct.
//   KEEPWELL.PEOPLE        the 800 residents by role (664 of the Order, 136 lay), and the guests and the expedition on top
//   KEEPWELL.part(id)      a part's programme: 'core' (the Order's core: a chapter of the common form, its Assembly Drum seating
//                          700, its tower the Command's), 'school' (the School of Operatives round the drill court), 'ward' (the
//                          lay ward round the mule yard), 'gate' (the Gate Court: the hospice and the public reading room), and
//                          'command' (the Oidong house on the terrace: the map hall, the dispatch, the council, the Red House)
//   KEEPWELL.plan(spec)    {parts: {id: {H | C, x, z, y}}, precinct {x0, x1, z0, z1}, wall {gate}, counts}: each part set out
//                          (spec: a KHALL.spec, for core/hall's records) and placed; the street is +z, the pass road leaves east
//   KEEPWELL.faults(plan)  the house's rules: every resident has a bed, the parts do not overlap, the house is inside its wall
// Who sleeps where: the 320 monks and novices in the core's cells; the 150 operatives and the 90 candidates in the school; the
// elders, masters, cipher brothers and keepers in the Command; the wardens over the Gate Court; the 136 lay in the ward.
const KEEPWELL=(function(){
 'use strict';
 const K=KHALL,r1=v=>Math.round(v*10)/10,r2=v=>Math.round(v*100)/100,ceil=Math.ceil;
 const room=(id,name,use,area,holds,o)=>Object.assign({id,name,use:use||'',area:r1(area),holds:holds||{}},o||{});
 const blocks=(n,per)=>{const k=ceil(n/per),out=[];let left=n;for(let i=0;i<k;i++){const b=ceil(left/(k-i));out.push(b);left-=b;}return out;};
 const PEOPLE=[
  {role:'monk',n:280,order:true,sleeps:'core',sub:'chroniclers, analysts, the scriptorium, the library, the office'},
  {role:'operative',n:150,order:true,sleeps:'school',sub:'at home, of a roll of about 260 (about 30 in the field, 80 at Longsong)'},
  {role:'candidate',n:90,order:true,sleeps:'school',sub:'the operatives\' school: two years here before the field'},
  {role:'novice',n:40,order:true,sleeps:'core',sub:'the house\'s scholars in training'},
  {role:'elder',n:20,order:true,sleeps:'command',sub:'the Prior of Keepwell and the council'},
  {role:'master',n:10,order:true,sleeps:'command',sub:'the masters of arms'},
  {role:'cipher',n:16,order:true,sleeps:'command',sub:'the switchboard\'s watches, four at a time; the only ones who see the console'},
  {role:'keeper',n:8,order:true,sleeps:'command',sub:'the relics in transit to Longsong'},
  {role:'warden',n:50,order:true,sleeps:'gate',sub:'the gate, the walls, the store\'s door'},
  {role:'servant',n:70,order:false,sleeps:'ward',sub:'kitchens, laundry, the gardens'},
  {role:'artisan',n:50,order:false,sleeps:'ward',sub:'smith, lens grinder, binder, carpenter, farrier, the cells\' chemist'},
  {role:'groom',n:16,order:false,sleeps:'ward',sub:'the mule yard'}];
 const OTHERS=[{role:'guest',n:60,sleeps:'gate',sub:'University scholars, envoys, caravan scholars (not counted)'},{role:'expedition',n:30,sleeps:'school',sub:'the Tiguantin expedition, seasonal: out of the house\'s own number'}];
 const N=r=>PEOPLE.find(p=>p.role===r).n;
 /* the parts */
 function core(){const P=K.chapter({monks:N('monk')+N('novice'),lay:0,rank:'chapter',seed:1073,culture:'talia',tower:'the Command\'s tower, in the Oidong register'});
  P.id='keepwell.core';P.place='Keepwell';P.name='Keepwell: the Order\'s core';
  const d=P.rooms.find(r=>r.id==='drum');d.name='the Assembly Drum';d.use='the house\'s great hall: the office, the readings, the Prior\'s addresses';d.holds={seats:700};d.area=r1(700*K.STD.seat+20);
  const g=P.rooms.find(r=>r.id==='guests');g.name='the visiting brothers\' rooms';
  P.rooms.push(room('archive','the secondary archive','the reports\' archive: every burst the switchboard has taken, copied',120,{volumes:20000},{own:true}));
  P.area={rooms:r1(P.rooms.reduce((s,r)=>s+r.area,0)),yard:P.yard.area,lot:0};return P;}
 function part(kind,id,name,rooms,yard,show,posts){const P={id:'keepwell.'+id,kind,rank:'great',name,culture:'talia',seed:1073,counts:{scale:1},rooms,yard,show:{name:show,count:1},
   board:{notices:8,posts:posts||['tasking']},frame:'court',reuse:null,src:'scope'};P.area={rooms:r1(rooms.reduce((s,r)=>s+r.area,0)),yard:yard.area,lot:0};return P;}
 function school(){const R=[],ops=N('operative'),cand=N('candidate');
  R.push(room('forms','the Hall of Forms','the sprung floor under the conoid roof: the drill at lightning speed, the Room of Slow Water beside it',36*18,{floors:6},{place:'shed',own:true}));
  for(const i of[1,2])R.push(room('lecture.'+i,'lecture hall '+i,'benches and the writing board',60*K.STD.seat+12,{seats:60}));
  blocks(cand,24).forEach((b,i)=>R.push(room('cand.'+(i+1),'the candidates\' dormitory ('+(i+1)+')','double bunks, a chest a sleeper',b*K.STD.bunk*1.2+4,{beds:ceil(b/2)*2,sleepers:b},{place:'upper'})));
  blocks(ops,16).forEach((b,i)=>R.push(room('ops.'+(i+1),'the operatives\' range ('+(i+1)+')','a cot, a chest, the field kit on its peg',b*K.CSTD.cell,{cots:b,sleepers:b},{place:'upper'})));
  R.push(room('arms','the training-arms store','staffs, rope darts, the training blades on racks',12+40*.9,{racks:40}));
  R.push(room('masters','the masters\' office','the tasking slates, the roll',22,{desks:2},{place:'front'}));
  return part('school','school','Keepwell: the School of Operatives',R,{name:'the drill court',use:'the noon drill',area:(ops+cand)*4,gate:3},'the drill at noon',['tasking','the roll']);}
 function ward(){const R=[],lay=N('servant')+N('artisan')+N('groom'),eat=lay+N('operative')+N('candidate')+N('warden'),sit=ceil(eat/2);
  blocks(lay,24).forEach((b,i)=>R.push(room('lay.'+(i+1),'the lay quarters ('+(i+1)+')','double bunks, a chest a sleeper',b*K.STD.bunk*1.2+4,{beds:ceil(b/2)*2,sleepers:b},{place:'upper'})));
  R.push(room('refectory','the ward refectory','for the lay, the school and the wardens: two sittings',sit*K.STD.mess+12,{seats:sit}));
  R.push(room('kitchen','the ward kitchen and the bakery','three hearths, the ovens',90,{hearths:3}));
  R.push(room('infirmary','the infirmary','beds, the physic chest',24*6+10,{beds:24,sleepers:0}));
  R.push(room('bath','the bath house','the pools, the hot room',70,{pools:1}));
  R.push(room('laundry','the laundry','the coppers, the drying lines',40,{benches:2}));
  for(const w of[['smithy','the smithy'],['lens','the lens and lamp shop'],['bindery','the bindery'],['joinery','the joinery']])R.push(room(w[0],w[1],'the benches',30,{benches:4}));
  R.push(room('stables','the mule stable','forty mules and twelve horses for the passes',52*7+12,{mules:52},{place:'shed'}));
  R.push(room('expedition','the expedition store','tents, ropes, cold-weather kit for 4,600 m: the Tiguantin dig',ceil(3000/400)*1.6+10,{kg:3000},{place:'shed'}));
  const kg=Math.round(800*.7*90);R.push(room('granary','the granary and the cellar','ninety days for the house, on shelves and in jars',ceil(kg/400)*1.6+12,{kg},{place:'shed'}));
  return part('ward','ward','Keepwell: the lay ward and the mule yard',R,{name:'the mule yard',use:'the pack trains made up',area:52*8,gate:3.4},'the pack train making up for the passes',['work offered']);}
 function gate(){const R=[];
  R.push(room('porter','the gatehouse','the porter, the wardens\' guard room',24,{porters:2},{place:'front'}));
  blocks(N('warden'),25).forEach((b,i)=>R.push(room('wardens.'+(i+1),'the wardens\' range ('+(i+1)+')','double bunks',b*K.STD.bunk*1.2+4,{beds:ceil(b/2)*2,sleepers:b},{place:'upper'})));
  [20,20,20].forEach((b,i)=>R.push(room('hospice.'+(i+1),'the hospice ('+(i+1)+')','for the house\'s guests: University scholars, envoys',b*K.STD.bunk*1.2+4,{beds:b,sleepers:b},{place:'upper'})));
  R.push(room('reading','the public reading room','the Order\'s face to the University: forty seats, five thousand volumes',40*K.STD.seat+ceil(5000/250)*1.6+12,{seats:40,volumes:5000},{place:'front'}));
  R.push(room('tea','the tea room','on the Gate Court',30*K.STD.mess+10,{seats:30}));
  R.push(room('guestref','the guests\' refectory','for the hospice',60*K.STD.mess+10,{seats:60}));
  return part('gate','gate','Keepwell: the Gate Court',R,{name:'the Gate Court',use:'the tea court, the cypresses',area:640,gate:3.6},'the Talei street gate',['copies wanted','the Order hires']);}
 /* the Command: the Oidong house, set out here (not by core/hall's frames): storeys of rooms on either side of a spine corridor, the
    Red House on top; it stands behind the core, against its tower (the switchboard is the core's whisper cell under that tower) */
 function command(){const R=[];
  R.push(room('map','the map hall','the continent on a table, the operatives\' pins',96,{tables:2},{floor:0}));
  R.push(room('dispatch','the dispatch office','the couriers\' desks, the sealed pouches',48,{desks:6},{floor:0}));
  R.push(room('relics','the relic store','the relics in transit to Longsong, in their cases',48,{kg:2000},{floor:0}));
  R.push(room('keepers','the keepers\' cells','eight cots',8*K.CSTD.cell,{cots:8,sleepers:8},{floor:0}));
  R.push(room('watch','the cipher watch room','over the switchboard: the burst log, the codebooks',30,{desks:4},{floor:1}));
  R.push(room('cipher','the cipher brothers\' cells','sixteen cots',16*K.CSTD.cell,{cots:16,sleepers:16},{floor:1}));
  R.push(room('masters','the masters of arms\' cells','ten cots',10*K.CSTD.cell,{cots:10,sleepers:10},{floor:1}));
  R.push(room('elders','the elders\' cells','twenty cots',20*K.CSTD.cell,{cots:20,sleepers:20},{floor:2}));
  R.push(room('council','the council hall','the Prior and the council: thirty seats round the table',30*K.STD.seat+20,{seats:30},{floor:3}));
  R.push(room('prior','the Prior\'s rooms','his study, his cell, the letter press',44,{desks:2},{floor:3}));
  return{id:'keepwell.command',kind:'command',name:'Keepwell: the Command',rooms:R};}
 /* the Command set out: a battered block of three storeys (3.6 m) on a terrace, the Red House a storey on top, set back */
 function setOutCommand(C){const D=9,cor=2.4,h=3.6,fl=[[],[],[],[]];for(const q of C.rooms)fl[q.floor].push(q);
  const need=f=>fl[f].reduce((t,q)=>t+Math.max(3,q.area/D),0)/2+2;let W=Math.ceil(Math.max(need(0),need(1),need(2),need(3)*1.4,30));   /* 30 m at the least: the house on the hill reads over the core's ranges */
  const Dt=2*D+cor,rooms=[];
  for(let f=0;f<4;f++){const top=f===3,w=top?r2(W*.72):W,x0=-w/2,side=[x0,x0];
   for(const q of fl[f]){const l=r2(Math.max(3,q.area/D+.1)),s=side[0]<=side[1]?0:1,a=side[s];side[s]=r2(a+l);
    rooms.push(Object.assign({},q,{level:f,x0:r2(a),x1:r2(a+l),z0:s?r2(cor/2):r2(-cor/2-D),z1:s?r2(cor/2+D):r2(-cor/2),y:r2(f*h),h,area:r2(l*D),need:q.area}));}
   if(Math.max(side[0],side[1])>x0+w+.01)return setOutCommand.grow(C,W);}
  return{w:W,d:Dt,storeys:4,h,rooms,top:{w:r2(W*.72)},corridor:cor};}
 setOutCommand.grow=()=>{throw new Error('KEEPWELL: the Command does not fit');};
 /* the precinct: the core on the axis, the Gate Court before it on the street, the school west, the ward east (the pass road's
    side), the Command behind the core's tower on a terrace 5 m up */
 function plan(spec){const cP=core(),sP=school(),wP=ward(),gP=gate(),cmd=command();
  const cH=spec.hall({prog:cP}),sH=spec.hall({prog:sP}),wH=spec.hall({prog:wP}),gH=spec.hall({prog:gP}),cm=setOutCommand(cmd);
  const ext=H=>{const F=H.frame,xs=F.ranges.map(g=>[g.x0,g.x1]).flat().concat([F.court.x0,F.court.x1]),zs=F.ranges.map(g=>[g.z0,g.z1]).flat().concat([F.court.z0,F.court.z1]);
   return{x0:Math.min(...xs),x1:Math.max(...xs),z0:Math.min(...zs),z1:Math.max(...zs)};};
  const ce=ext(cH),se=ext(sH),we=ext(wH),ge=ext(gH),gap=10;
  const parts={core:{H:cH,x:0,z:0,y:0}};
  parts.gate={H:gH,x:0,z:r2(ce.z1-ge.z0+gap),y:0};
  parts.school={H:sH,x:r2(ce.x0-gap-se.x1),z:r2(ce.z1-se.z1),y:0};
  parts.ward={H:wH,x:r2(ce.x1+gap-we.x0),z:r2(ce.z1-we.z1),y:0};
  const t=cH.frame.chapter.tower;parts.command={C:cm,x:r2((t.x0+t.x1)/2+cm.w*.18),z:r2(t.z0-cm.d/2-2),y:8};
  const box=(e,p)=>({x0:e.x0+p.x,x1:e.x1+p.x,z0:e.z0+p.z,z1:e.z1+p.z});
  const B=[box(ce,parts.core),box(ge,parts.gate),box(se,parts.school),box(we,parts.ward),{x0:parts.command.x-cm.w/2,x1:parts.command.x+cm.w/2,z0:parts.command.z-cm.d/2,z1:parts.command.z+cm.d/2}];
  const m=8,precinct={x0:r2(Math.min(...B.map(b=>b.x0))-m),x1:r2(Math.max(...B.map(b=>b.x1))+m),z0:r2(Math.min(...B.map(b=>b.z0))-m),z1:r2(Math.max(...B.map(b=>b.z1))+m)};
  const terrace={x0:r2(B[4].x0-4),x1:r2(B[4].x1+4),z0:r2(B[4].z0-4),z1:r2(B[4].z1+1.5),y:8};
  return{parts,boxes:{core:B[0],gate:B[1],school:B[2],ward:B[3],command:B[4]},precinct,terrace,wall:{h:5,gate:{x:0,w:4.2,z:precinct.z1}},
   counts:{residents:PEOPLE.reduce((t,p)=>t+p.n,0),order:PEOPLE.filter(p=>p.order).reduce((t,p)=>t+p.n,0),lay:PEOPLE.filter(p=>!p.order).reduce((t,p)=>t+p.n,0)}};}
 /* the house's rules: the 800 sleep in their parts; nothing overlaps; all inside the wall; each part's own set-out keeps the plan's
    rules (a core/hall programme's soundness is the chapter's for the core and these counts for the rest) */
 function faults(Pl,spec){const f=[],sl={core:0,school:0,ward:0,gate:0,command:0};
  const beds=(rooms,k)=>rooms.reduce((t,q)=>t+(q.holds.sleepers==null?0:q.holds.sleepers),0);
  sl.core=beds(Pl.parts.core.H.frame.rooms.filter(q=>q.group==='cells'));sl.school=beds(Pl.parts.school.H.frame.rooms);sl.ward=beds(Pl.parts.ward.H.frame.rooms);
  sl.gate=beds(Pl.parts.gate.H.frame.rooms.filter(q=>/^wardens/.test(q.id)));sl.command=beds(Pl.parts.command.C.rooms);
  for(const p of['core','school','ward','gate','command']){const want=PEOPLE.filter(q=>q.sleeps===p).reduce((t,q)=>t+q.n,0);if(sl[p]!==want)f.push(p+': '+sl[p]+' beds slept for '+want+' residents');}
  if(Pl.counts.residents!==800)f.push('the house holds '+Pl.counts.residents+', not 800');
  const ids=Object.keys(Pl.boxes);for(let i=0;i<ids.length;i++)for(let j=i+1;j<ids.length;j++){const a=Pl.boxes[ids[i]],b=Pl.boxes[ids[j]];
   if(a.x0<b.x1-.01&&b.x0<a.x1-.01&&a.z0<b.z1-.01&&b.z0<a.z1-.01)f.push(ids[i]+' and '+ids[j]+' overlap');}
  for(const k of ids){const b=Pl.boxes[k],P=Pl.precinct;if(b.x0<P.x0||b.x1>P.x1||b.z0<P.z0||b.z1>P.z1)f.push(k+' outside the wall');}
  const R=K.PLAN_RULES;for(const p of['core','school','ward','gate']){const H=Pl.parts[p].H;for(const n in R){if(p!=='core'&&n==='the programme is sound')continue;const g=R[n](H);if(g.length)f.push(p+' / '+n+': '+g[0]);}}
  if(spec){for(const p of['core','school','ward','gate']){const H=Pl.parts[p].H,L=spec.layout(H),lf=spec.layoutFaults(H,L).concat(spec.lightFaults(H,spec.lights(H,L),L));if(lf.length)f.push(p+': '+lf[0]);}}
  return f;}
 return{PEOPLE,OTHERS,part:{core,school,ward,gate,command},setOutCommand,plan,faults};
})();
if(typeof module!=='undefined')module.exports=KEEPWELL;
