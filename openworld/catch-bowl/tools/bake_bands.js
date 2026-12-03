// node openworld/catch-bowl/tools/bake_bands.js [--check]: the Bowl's bands' year, for Godot (openworld/catch-bowl/PLAN-BANDS.md,
// stage B0). From core/camp and the tune (core/region/data/bowl-tune.js T.nomads) and the tracks and ranges the Python bake
// measured (godot/data/catch-bowl/band-tracks.json), each band's:
//   census     KCAMP.census on the tune's tent program (KCAMP.tentProgram: desert, 7 households, a smith, a tanner, a council)
//   tents      every tent and pen with its stable id, the desert-nomads kit piece that draws it (the Dasri's goat-hair bayt,
//              the sheikh's tent, the smithy, the hidemaker's...; PLAN-BANDS.md section 5), its household, its load (the cloth,
//              the poles, the household's goods) and the pack camels the load needs
//   camps      KCAMP.pitch at every camp of its range (the winter ground and its grazing camps, the summer pasture and its),
//              in the region host's metres; Godot puts each record on its own ground
//   herd       the tune's 14 head a person, the riding camels (the census's mounts), the pack camels (the loads')
//   ops        the year as an op log, in the tune's year days (day 0 is Xanadu's clock's 259): pitched at a camp; struck
//              (05:00-08:00), marched (08:00 on at the herd's pace, halting each night), pitched on arrival (two hours).
//              The grazing moves: a camp is left when its pasture is eaten down (the forage the ground grows within 1.5 km,
//              against 1.4 kg a head a day); the season's marches up (day 5) and down (day 85)
//   parties    the market party to Jabal (the beasts sold to the Train before its salt season at day 300)
// Read-only on core/ and the tune; writes godot/data/catch-bowl/bands.json. --check fails when the written file differs.
'use strict';
const fs=require('fs'),path=require('path'),vm=require('vm');
const ROOT=path.join(__dirname,'..','..','..');
global.window=global;
const load=f=>vm.runInThisContext(fs.readFileSync(path.join(ROOT,f),'utf8'),{filename:f});
['core/rand/08-core-rand.js','core/space/20-core-space.js'].forEach(load);
for(const f of fs.readdirSync(path.join(ROOT,'core','camp')).filter(f=>/^\d\d-.*\.js$/.test(f)).sort())load('core/camp/'+f);
if(typeof globalThis.SIM==='undefined')globalThis.SIM={};
(0,eval)(fs.readFileSync(path.join(ROOT,'core/simulation/77-sim-6-outlaws.js'),'utf8'));
(0,eval)(fs.readFileSync(path.join(ROOT,'core/region/data/bowl-tune.js'),'utf8'));
const OUT=path.join(ROOT,'godot','data','catch-bowl','bands.json');
const TR=JSON.parse(fs.readFileSync(path.join(ROOT,'godot','data','catch-bowl','band-tracks.json'),'utf8'));
const MAN=JSON.parse(fs.readFileSync(path.join(ROOT,'kits','kits-manifest.json'),'utf8').replace(new RegExp('^'+String.fromCharCode(0xFEFF)),'')).kits;
const N=BOWL_TUNE.nomads;
const r1=v=>Math.round(v*10)/10,r2=v=>Math.round(v*100)/100,r4=v=>Math.round(v*1e4)/1e4;

/* THE PIECES: the program's roles drawn by the desert-nomads kit (the Dasri are its people: black goat-hair bayt with their
   woven walls, the sheikh's great tent, the smith's and the hidemaker's work tents, thorn zaribas), the latrine's screen
   by the Tents kit (desert-nomads has none) */
const PIECE=k=>{const role=k.split('@')[1]||'';
 if(role==='chief')return['desert-nomads','tent-sheikh'];if(role==='council')return['desert-nomads','tent-pavilion'];
 if(role==='family')return['desert-nomads','tent-bayt-small'];if(role==='sleeping')return['desert-nomads','tent-khaima-small'];
 if(role==='workshop:smith')return['desert-nomads','tent-smithy'];if(role==='workshop:tanner')return['desert-nomads','tent-hidemaker'];
 if(role==='supply')return['desert-nomads','tent-supply'];if(role==='guard')return['desert-nomads','tent-hide-wedge'];
 if(role==='stable')return['desert-nomads','goat-zariba'];if(role==='latrine')return['tents','tn-screen-s'];
 return['desert-nomads','tent-bayt-small'];};
const dims=(k,v)=>{const[kit,key]=PIECE(k),p=MAN[kit].pieces[key];return p?{w:p.w,d:p.d,h:p.h||3}:null;};
/* THE LOADS (kg): a black tent's cloth is spun goat hair, about 1.5 kg a square metre of roof and walls, its poles and pegs
   4 kg a metre of its sides; a household's goods (rugs, the loom, water skins, the quern, pots, chests) 180; a workshop's
   tools and stock 220; the supply tent's stores 400; the council's rugs and cushions 150; a zariba's thorn is cut fresh
   at each camp (nothing carried); a pack camel carries 160 on a long march */
const CAMEL_KG=160;
const loadOf=(k,w,d)=>{const role=k.split('@')[1]||'';if(role==='stable')return{cloth:0,poles:0,goods:0};
 const goods={chief:300,family:180,sleeping:60,council:150,'workshop:smith':220,'workshop:tanner':220,supply:400,guard:60,latrine:0}[role]||120;
 return{cloth:Math.round(1.5*w*d*(role==='latrine'?.3:1)),poles:Math.round(4*(w+d)),goods};};
/* THE PASTURE: the forage a camp's ground holds for its herd, kg: within 1.5 km (707 ha, the herd's day out and back),
   0.25 kg a hectare for each mm of the year's rain still standing in the season (the dry margins' usable share), half
   again on the summer pasture's flush; the herd eats the tune's 1.4 kg a head a day. A camp is left when it is spent */
const FORAGE=(rain,summer)=>707*0.25*rain*(summer?1.5:1);
/* the year (the tune's calendar, PLAN-BLUEPRINTS.md section 3): up the track on day 5, the summer pasture to day 85, down,
   the winter ground to day 5 of the next year; the market party leaves on day 270 */
/* LIVING OFF THE LAND (stage B3). The pasture is a ledger: a camp's ground holds FORAGE at most, the herd eats it down
   while the band is there, and it grows back over REGROW days once the band has gone; a camp is left when its standing
   forage is spent, for the camp of the range with the most standing. Water: the tune's 16 l a person a day, fetched from
   the camp's water point on the band's donkeys, two 40 l skins a donkey, morning and evening. Fuel: dung and brush, a
   kilogram a person a day, gathered on the pasture by the children. The staples (bread, salt, tea) are bought: when a
   store falls under the tune's `keep` days a supply run fills it to `want` days and carries the herd's surplus out */
const REGROW=90,DONKEY_L=80,FUEL_KG=1,WAYSIDE='wayside';
const UP=5,DOWN=85,MARKET=270,YEAR=365,MARCH_KMH=2.8,MARCH_H=[8,15];
const minOf=(day,h)=>Math.round((day*24+h)*60);

function march(ops,leg,t0,km,from,to,label){
 /* strike at 05:00 on day t0, march 08:00-15:00 at the herd's pace, halt each night where the day ends, pitch on arrival */
 let day=t0,done=0;const per=(MARCH_H[1]-MARCH_H[0])*MARCH_KMH;
 ops.push({op:'strike',t0:minOf(day,5),t1:minOf(day,8),camp:from});
 while(done<km-1e-6){const step=Math.min(per,km-done),hours=step/MARCH_KMH;
  ops.push({op:'march',t0:minOf(day,MARCH_H[0]),t1:minOf(day,MARCH_H[0]+hours),leg,s0:r2(done),s1:r2(done+step),why:label});
  done+=step;
  if(done<km-1e-6){ops.push({op:'halt',t0:minOf(day,MARCH_H[0]+hours),t1:minOf(day+1,MARCH_H[0]),leg,s:r2(done)});day++;}
  else{ops.push({op:'pitch',t0:minOf(day,MARCH_H[0]+hours),t1:minOf(day,MARCH_H[0]+hours+2),camp:to});}}
 return {day,t:minOf(day,MARCH_H[0]+(km-(Math.ceil(km/per)-1)*per)/MARCH_KMH+2)};}

function bake(){
 const P=KCAMP.tentProgram({culture:N.culture,households:N.households,trades:N.trades,council:N.council});
 const bands=TR.bands.map(B=>{
  const id='sa5o6dvjdv:dasri:'+(B.i+1),census=KCAMP.census({id,world:1,culture:P.culture,program:P.program});
  const ids=KCAMP.tentIds(id,P.program);
  const hhOf={};for(const h of census.households)hhOf[h.tent]=h;
  const tents=ids.map(t=>{const[kit,key]=PIECE(t.key),D=dims(t.key,t.v),L=loadOf(t.key,D.w,D.d),kg=L.cloth+L.poles+L.goods,hh=hhOf[t.id];
   return {id:t.id,role:t.key.split('@')[1],prog:t.key,kit,key,pen:!!t.pen,w:D.w,d:D.d,h:D.h,household:hh?hh.id:null,people:hh?hh.size:0,
    load:Object.assign({kg},L),camels:Math.ceil(kg/CAMEL_KG)};});
  const herd=Math.round(census.pop*N.herdPer),pack=tents.reduce((s,t)=>s+t.camels,0);
  /* the camps: every range site pitched, the way in toward the base (the base's toward the market) */
  const camps={};
  for(const season of ['winter','summer']){const R=B.range[season],base=R[0];
   for(const g of R){const cid=season+'.'+g.id,way=g.id==='base'?[B.market.x-g.x,B.market.z-g.z]:[base.x-g.x,base.z-g.z];
    const C=KCAMP.pitch({id:id+':'+cid,world:1,culture:P.culture,program:P.program,site:{x:g.x,z:g.z},dims,way,ground:{ok:()=>true}});
    camps[cid]={id:cid,season,x:g.x,z:g.z,h:g.h,rain:g.rain,slope:g.slope,forage:Math.round(FORAGE(g.rain,season==='summer')),
     water:{kind:g.water.kind,x:g.water.x,z:g.water.z,m:g.water.m},hearth:C.hearth,gate:{x:r1(C.gate.x),z:r1(C.gate.z)},R:r1(C.R),short:C.short,
     records:C.records.map(r=>{const[kit,key]=PIECE(r.key);return{id:r.id,tent:id+r.id.slice((id+':'+cid).length),kit,key,kind:r.kind,x:r2(r.x),z:r2(r.z),ry:r4(r.ry),w:r.w,d:r.d,h:r.h};})};}}
  /* the year's ops, on one clock (minutes from day 0): every stay begins where the last op ended. A season's range is
     grazed camp by camp (each held while its forage lasts, 10-60 days), and the band is back at the season's base the day
     before the season's march, which leaves from it at 05:00 */
  const ops=[],legs={},eat=herd*N.graze;let tcur=0,at='winter.base';
  for(const[name,L]of Object.entries(B.legs))legs[name]={from:L.from,to:L.to,km:L.km,pts:L.pts.map(p=>[p[2],p[3]])};
  /* the pasture ledger: what stands at each camp now (kg), when it was last booked, what grew and what was eaten */
  const past={};for(const cid of Object.keys(camps))past[cid]={left:camps[cid].forage,t:0,grown:0,eaten:0,short:0};
  let wayside=0;
  const standing=(cid,t)=>{const P=past[cid],cap=camps[cid].forage,g=Math.min(cap-P.left,cap/REGROW*(t-P.t)/1440);P.left+=g;P.grown+=g;P.t=t;return P.left;};
  const stayAt=(cid,tEnd)=>{if(tEnd>tcur){const g0=standing(cid,tcur),want=eat*(tEnd-tcur)/1440,got=Math.min(want,g0),P=past[cid];
    P.left-=got;P.eaten+=got;P.short+=want-got;P.t=tEnd;
    ops.push({op:'camped',t0:tcur,t1:tEnd,camp:cid,eats:Math.round(got),g0:r4(g0/camps[cid].forage),g1:r4(P.left/camps[cid].forage)});}
   tcur=Math.max(tcur,tEnd);};
  const move=(leg,km,to,why)=>{const t0=tcur;march(ops,leg,Math.floor(tcur/1440),km,at,to,why);tcur=ops[ops.length-1].t1;at=to;wayside+=eat*(tcur-t0)/1440;};
  const graze=(season,until)=>{const R=B.range[season],base=season+'.base';let k=Math.max(0,R.findIndex(g=>season+'.'+g.id===at));
   while(true){const cid=at,stay=Math.round(Math.max(3,Math.min(60,standing(cid,tcur)/eat))),today=Math.floor(tcur/1440),leave=today+stay;
    if(leave>=until-1){
     if(cid!==base&&until-1>today){stayAt(cid,minOf(until-1,5));const a=camps[cid],b=camps[base],nm='graze:'+cid+'>'+base;
      legs[nm]={from:cid,to:base,pts:[[a.x,a.z],[b.x,b.z]]};move(nm,Math.hypot(b.x-a.x,b.z-a.z)/1000,base,'back to the base');}
     stayAt(at,minOf(until,5));return;}
    stayAt(cid,minOf(leave,5));
    /* to the camp of the range with the most standing forage (the first of equals in the range's order) */
    let k2=(k+1)%R.length,bestG=-1;R.forEach((g,j)=>{if(j===k)return;const v=standing(season+'.'+g.id,tcur);if(v>bestG+1e-6){bestG=v;k2=j;}});
    const to=season+'.'+R[k2].id,a=camps[cid],b=camps[to],nm='graze:'+cid+'>'+to;
    legs[nm]={from:cid,to,pts:[[a.x,a.z],[b.x,b.z]]};
    /* the pasture spent, or sixty days on one ground (the camp fouled, its water point trodden): either moves the band */
    move(nm,Math.hypot(b.x-a.x,b.z-a.z)/1000,to,past[cid].left<camps[cid].forage*.05?'to fresh grass':'to clean ground');k=k2;}};
  graze('winter',UP);
  move('up',B.legs.up.km,'summer.base','up the track');
  graze('summer',DOWN);
  move('down',B.legs.down.km,'winter.base','down the track');
  graze('winter',YEAR+UP);
  /* the market party: the young men with the beasts for the Train, from wherever the band is on day 270 to Jabal's pitch,
     three days there, and back */
  const sell=Math.round(herd/N.breedPer),party={id:id+':market',men:Math.max(4,Math.round(census.adults/5)),camels:Math.max(3,Math.round(pack/6)),
   sell,leave:minOf(MARKET,5),leg:'to_market',back:'from_market'};
  const kmM=B.legs.to_market.km,daysM=Math.ceil(kmM/((MARCH_H[1]-MARCH_H[0])*MARCH_KMH*1.4));
  party.arrive=minOf(MARKET+daysM-1,15);party.depart=minOf(MARKET+daysM+3,5);party.home=minOf(MARKET+2*daysM+3,15);
  /* the books (KCAMP.bookIn / bookOut / books: opening + made + imported - exported - consumed - lost - closing = 0) */
  const diet=BOWL_TUNE.diet.band,off=N.offtake,pop=census.pop,band={stock:{},books:null};
  for(const g of ['grain','salt','tea'])band.stock[g]=pop*diet[g]*N.want;
  band.books={opening:Object.assign({},band.stock),made:{},imported:{},exported:{},consumed:{},lost:{},short:{}};
  const runs=[],need=g=>pop*(diet[g]||0);
  const waterL=pop*diet.water,trips=Math.ceil(waterL/((Math.max(2,Math.round(census.households.length/2)))*DONKEY_L));
  for(let d=0;d<YEAR;d++){
   KCAMP.bookIn(band,'made',{meat:herd*off.meat/YEAR,dairy:herd*off.dairy/YEAR,hides:herd*off.hides/YEAR,wool:herd*off.wool/YEAR,beasts:herd/N.breedPer/YEAR,water:waterL,fuel:pop*FUEL_KG});
   for(const g of ['grain','salt','tea','meat','dairy','water']){const w=need(g),got=KCAMP.bookOut(band,'consumed',{[g]:w})[g]||0;if(got<w-1e-6)band.books.short[g]=(band.books.short[g]||0)+w-got;}
   KCAMP.bookOut(band,'consumed',{fuel:pop*FUEL_KG});
   /* a supply run when a staple is under `keep` days: every staple filled to `want` days, the surplus meat (on the
      hoof), dairy (as ghee and dried curd), hides and wool beyond `want` days carried out */
   if(['grain','salt','tea'].some(g=>(band.stock[g]||0)<need(g)*N.keep)){const buy={},sell={};
    for(const g of ['grain','salt','tea'])buy[g]=Math.max(0,need(g)*N.want-(band.stock[g]||0));
    for(const g of ['meat','dairy'])sell[g]=Math.max(0,(band.stock[g]||0)-need(g)*N.want);
    for(const g of ['hides','wool'])sell[g]=band.stock[g]||0;
    KCAMP.bookIn(band,'imported',buy);const sold=KCAMP.bookOut(band,'exported',sell);
    const kg=Object.values(buy).reduce((a,b)=>a+b,0);
    runs.push({day:d,in_kg:Math.round(kg),out_kg:Math.round(Object.values(sold).reduce((a,b)=>a+b,0)),camels:Math.ceil(kg/CAMEL_KG)});}
   /* the market party sells the year's beasts */
   if(d===MARKET)KCAMP.bookOut(band,'exported',{beasts:Math.floor(band.stock.beasts||0)});}
  const BK=KCAMP.books({bands:{[id]:band}},id),books={};
  for(const g of Object.keys(BK)){books[g]={};for(const k of Object.keys(BK[g]))books[g][k]=k==='residual'?BK[g][k]:r1(BK[g][k]);}
  const fodder={};for(const cid of Object.keys(past)){standing(cid,tcur);const P=past[cid];
   fodder[cid]={cap:camps[cid].forage,grown:r1(P.grown),eaten:r1(P.eaten),short:r1(P.short),closing:r1(P.left),residual:camps[cid].forage+P.grown-P.eaten-P.left};}
  const living={water:{l_day:Math.round(waterL),donkeys:Math.max(2,Math.round(census.households.length/2)),l_donkey:DONKEY_L,trips,windows:[[6,8.5],[16.5,19]]},
   fuel:{kg_day:pop*FUEL_KG,gatherers:Math.max(2,Math.round(census.children/3)),window:[14,17.5]},
   runs,books,short:band.books.short,fodder,wayside_kg:Math.round(wayside),regrow_days:REGROW};
  return {id,i:B.i,name:B.name,living,census:{pop:census.pop,adults:census.adults,children:census.children,elders:census.elders,
    households:census.households.map(h=>({id:h.id,tent:h.tent,size:h.size,chief:!!h.chief}))},
   herd:{head:herd,goats:Math.round(herd*.6),sheep:herd-Math.round(herd*.6),riding:census.mounts,pack,donkeys:Math.max(2,Math.round(census.households.length/2))},
   tents,camps,legs,ops,party,market:B.market};});
 return {format:'krator-bands',version:1,from:'openworld/catch-bowl/tools/bake_bands.js',
  frame:'x, z: the region host\'s metres (godot/data/catch-bowl/meta.json box_px); times: minutes from the tune\'s year day 0',
  calendar:{up:UP,down:DOWN,market:MARKET,year:YEAR,march_kmh:MARCH_KMH,march_hours:MARCH_H,camel_kg:CAMEL_KG,graze_kg:N.graze},
  tune:{households:N.households,herdPer:N.herdPer,breedPer:N.breedPer},bands};}

const X=bake();
module.exports={bake,X};
if(require.main===module){
 const js=JSON.stringify(X)+'\n';
 if(process.argv.includes('--check')){const old=fs.existsSync(OUT)?fs.readFileSync(OUT,'utf8'):'';
  console.log((old===js?'fresh':'STALE')+': godot/data/catch-bowl/bands.json');process.exit(old===js?0:1);}
 fs.writeFileSync(OUT,js);
 for(const b of X.bands){const moves=b.ops.filter(o=>o.op==='strike').length;
  console.log(b.name.padEnd(16)+' '+b.census.pop+' people, '+b.tents.length+' tents and pens, '+b.herd.head+' head, '+b.herd.riding+' riding + '+b.herd.pack+
   ' pack camels; '+Object.keys(b.camps).length+' camps ('+Object.values(b.camps).reduce((s,c)=>s+c.short.length,0)+' short); '+moves+' strikes a year; '+b.ops.length+' ops');}
 console.log('wrote godot/data/catch-bowl/bands.json ('+(js.length>>10)+' KB)');}
