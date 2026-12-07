// ================================================================= CORE — hall: guild halls and mercenary halls as programmes
// [G data]: plain records and pure functions; no three.js, no DOM. core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md, step H0
// (the owner, 2026-12-07: one engine, Xanadu the first kit, rank by census, the Watch and the Reliquary a reuse of an Ancient
// shell, the boards where the player takes work). A hall is a PROGRAMME: the rooms and yards its owner needs, each sized by a
// number (members, apprentices, soldiers, mounts, days of rations). This file knows nothing of walls: a kit's spec draws a
// programme in its own forms (H1). Every count is a function of the record, and KHALL.validate holds the rules.
//
//   KHALL.guild({trade, rank, masters, seed, culture})        a guild's hall. rank 'lodge' | 'hall' | 'great', or from `masters`
//                                                             (the town's census of the trade's masters: KHALL.rankFor)
//   KHALL.company({tradition, kind, seed, host, atm})         a mercenary band's house: kind 'lodge' | 'hall'. tradition a code of
//                                                             core/region/MERCENARIES-SCOPE.md ('MC-01'..'MC-12'); host the
//                                                             culture of the town it stands in; atm the air there (the flyers' roost)
//   KHALL.bourse(id)                                          one of the scope's ten hiring bourses, a fixed record
//   -> {id, kind, rank, trade | tradition, culture, seed, counts, rooms: [{id, name, use, area, holds, own, apart}], yard,
//       show, board, frame, reuse, area: {rooms, yard, lot}, src}
//      a room's `holds` is what is counted in it ({seats}, {beds, sleepers}, {racks}, {kg}, {pays}, {mounts}...); `apart` the
//      metres it must stand clear of every other room (a still house, a powder magazine); `own` marks the owner's own room
//   KHALL.validate(P)      the rules, as a list of faults (empty: sound)
//   KHALL.text(P)          the programme as a text plan
//   KHALL.TRADES, TRADITIONS, BOURSES, RANKS, STD            the data. An entry's `src`: 'owner' (on record: LORE.md, the scope)
//                                                             or 'kit' (a fixed hall some kit already draws) or 'proposed'
//
// Draws are seeded by name (KRAND.child): a record is the same for the same seed whatever was drawn before it.
(function(root){
 'use strict';
 const KR=root.KRAND||(typeof KRAND!=='undefined'?KRAND:null);
 if(!KR)throw new Error('core/hall: core/rand (KRAND) first');
 const r1=v=>Math.round(v*10)/10,ri=Math.round,ceil=Math.ceil;
 const u=(seed,name)=>KR.unit(KR.hash(KR.child(seed>>>0,name),0));
 const span=(seed,name,a,b)=>a+(b-a)*u(seed,name),whole=(seed,name,a,b)=>Math.min(b,a+Math.floor((b-a+1)*u(seed,name)));

 /* ---- standards: square metres and kilograms a head. Proposed; one place to change them */
 const STD={seat:1.1,          // a member on a bench, with the aisle
  warden:2.2,                  // a seat at the wardens' table
  bunk:2.4,                    // a sleeper in a double bunk, with the aisle (a single bed 4)
  bed:4,
  mess:1.2,                    // a seat at a mess table
  rack:.5,                     // one soldier's loadout on a rack
  drill:4, drillMounted:8,     // a soldier drawn up in close order; mounted
  stall:13,                    // a mount's stall with its share of the aisle
  bench:3.6,                   // a workbench and the room to stand at it (kits/xanadu's layout, 88zb, set these by fitting them)
  ration_kg:1.0,               // dry rations a soldier a day
  rationDays:30,               // what the store holds
  payDays:14,                  // the chest holds the pay the scope lets run unpaid (MERCENARIES-SCOPE.md 4.5: "> 14 sim days")
  strongbox_kg:40,             // what one strongbox holds
  door:2.1, ceiling:2.6,       // a human's; times the tradition's scale
  apart:12};                   // a still house, a magazine: clear of every other room

 /* ---- guilds */
 const RANKS={lodge:{members:[8,20],wardens:0,name:'lodge',where:'a village, a works'},
  hall:{members:[30,80],wardens:4,name:'hall',where:'a town'},
  great:{members:[120,300],wardens:8,name:'great hall',where:'a capital, the guild\'s seat'}};
 const rankFor=m=>m>=100?'great':m>=25?'hall':'lodge';
 /* a trade: its own rooms (area and what each holds, from the members m and the rank k), its yard, its showpiece, its cart.
    apprentices: bound apprentices a master. src: where the trade is on record */
 const T=(name,src,o)=>Object.assign({name,src,apprentices:.6,cart:2.2},o);
 const TRADES={
  goldsmiths:T('Goldsmiths','owner',{apprentices:.5,cart:1.6,cultures:['xanadu','qiblai'],
   own:[['assay','the assay office','the mark struck in public at its window',(m)=>12+m*.1,m=>({scales:2+ceil(m/40)})],
    ['workshop','the workshop','benches at the north light',m=>6+m*.5*STD.bench,m=>({benches:ceil(m*.5)})]],
   yard:['the court','a walled court, no cart gate wider than a handcart',20,.3],show:['the assay window on the street',1],strong:3}),
  alchemists:T('Alchemists','owner',{cultures:['xanadu','highlands-republican'],
   own:[['stillhouse','the still house','apart across the blast yard: its roof light, its wall toward the hall blank',m=>30+m*.6,m=>({stills:2+ceil(m/12)}),STD.apart],
    ['dispensary','the dispensary','jars and the weighing desk',m=>14+m*.3,m=>({shelves:6+ceil(m/5)})]],
   yard:['the blast yard','an earth traverse between the still house and everything else',60,.8],show:['the traverse',1]}),
  masons:T('Masons','owner',{cart:2.6,cultures:['xanadu','qiblai'],
   own:[['tracing','the tracing floor','a plaster floor the size of the largest arch they set out',(m,k)=>k==='great'?140:k==='hall'?70:30,()=>({floors:1})],
    ['lodge','the banker shed','the banker masons\' benches',m=>8+m*.4*5,m=>({bankers:ceil(m*.4)})]],
   yard:['the stone yard','worked stone, a crane, the cart gate',90,1.6],show:['one of every moulding the lodge cuts, in a row',12]}),
  farmers:T('Farmers','owner',{cart:2.6,cultures:['xanadu','iziz','highlands-republican'],
   own:[['weigh','the weigh house','the public scale',m=>14+m*.1,()=>({scales:1})],
    ['seed','the seed store','sacks on racks, off the ground',m=>12+m*1.7,m=>({kg:ri(m*400)})]],
   yard:['the wagon yard','carts at harvest',80,1.2],show:['the public scale under its canopy on the market side',1]}),
  miners:T('Miners','owner',{cultures:['xanadu'],
   own:[['lamps','the lamp room','a lamp and a check a man below ground',m=>8+m*.3,m=>({lamps:m*6})],
    ['assay','the ore assay and the pay table','',m=>14+m*.15,()=>({scales:1})]],
   yard:['the ore yard','sorted heaps by grade',70,1.4],show:['the wall of tallies: a brass check a man below ground',0]}),
  spicers:T('Spicers','owner',{cart:1.6,cultures:['xanadu','qiblai'],
   own:[['samples','the sample hall','drawers floor to ceiling',m=>16+m*.35,m=>({drawers:m*12})],
    ['bonded','the bonded store','sealed bales and jars',m=>18+m*1.1,m=>({kg:ri(m*250)})]],
   yard:['the unloading court','',36,.6],show:['the drawers: one a spice the town grows or imports',0],strong:2}),
  smiths:T('Smiths','owner',{cultures:['highlands-republican'],
   own:[['forge','the forge court','hearths under no timber floor',m=>m*.5*9,m=>({hearths:ceil(m*.5)})]],
   yard:['the iron yard','bar stock and coal',60,1],show:['this year\'s masterpieces on plinths in the court',6]}),
  forgemasters:T('Forgemasters','owner',{cart:4.5,cultures:['iziz'],
   own:[['forge','the forge court','hearths, the great hammer',m=>m*.5*9,m=>({hearths:ceil(m*.5)})],
    ['bay','the walker bay','a mech on its gantry',()=>110,()=>({walkers:1})]],
   yard:['the proving yard','',160,1.5],show:['the walker on the gantry',1]}),
  salvagers:T('Salvagers','owner',{cultures:['iziz','highlands-republican','pylon'],reuse:'an Ancient laboratory ("the Reliquary")',
   own:[['sorting','the sorting floor','benches by kind of find',m=>20+m*.5*STD.bench,m=>({benches:ceil(m*.5)})],
    ['sealed','the sealed store','what is not yet understood',m=>16+m*.55,m=>({kg:ri(m*120)}),6]],
   yard:['the yard of finds','',70,1.2],show:['the Ancient shell itself',1]}),
  beasthunters:T('Beast Hunters','owner',{cultures:['iziz'],
   own:[['trophy','the trophy hall','heads and hides down both walls',m=>30+m*.8,m=>({trophies:12+m})],
    ['flensing','the flensing yard\'s shed','hooks, the cauldron',m=>18+m*.2,()=>({hooks:8})]],
   yard:['the flensing yard','a carcass on a sledge comes through the gate',90,1.2],show:['the great skull over the high table',1]}),
  astronomers:T('Astronomers','owner',{apprentices:.4,cart:1.6,cultures:['highlands-republican'],
   own:[['observatory','the observatory','on the roof',()=>40,()=>({telescopes:1})],['orrery','the orrery room','',()=>36,()=>({orreries:1})]],
   yard:['the instrument court','',30,.3],show:['the orrery, turning',1]}),
  rocketeers:T('Rocketeers','kit',{cultures:['highlands-republican'],
   own:[['filling','the filling house','apart, behind a traverse',m=>24+m*.3*STD.bench,m=>({benches:ceil(m*.3)}),STD.apart]],
   yard:['the proving butt','a range to an earth butt',200,1.5],show:['the butt, scorched',1]}),
  mechanics:T('Mechanics','kit',{cultures:['highlands-republican'],
   own:[['engine','the engine shop','lathes off one shaft',m=>10+m*.5*8,m=>({lathes:ceil(m*.5)})]],yard:['the yard','',50,1],show:['the shop\'s line shaft, turning',1]}),
  navigators:T('Navigators','kit',{cart:1.6,cultures:['marr','hykkousoi'],
   own:[['charts','the chart room','flat drawers, the copying table',m=>18+m*.4,m=>({charts:m*20})]],yard:['the signal court','the mast',40,.4],show:['the signal mast',1]}),
  pearlmongers:T('Pearlmongers','kit',{cart:1.6,cultures:['hykkousoi'],
   own:[['sorting','the sorting tables','under the north light',m=>14+m*.4*STD.bench,m=>({tables:ceil(m*.4)})]],yard:['the diver\'s court','the bell on its frame',40,.4],show:['the diver\'s bell',1],strong:2})
 };

 function room(id,name,use,area,holds,o){return Object.assign({id,name,use:use||'',area:r1(area),holds:holds||{}},o||{});}
 function guild(o){o=o||{};const Tr=TRADES[o.trade];if(!Tr)throw new Error('KHALL.guild: no trade '+o.trade);
  const seed=(o.seed==null?0:o.seed)>>>0,rank=o.rank||(o.masters!=null?rankFor(o.masters):'hall'),K=RANKS[rank];if(!K)throw new Error('KHALL.guild: no rank '+rank);
  const m=o.masters!=null?o.masters:whole(seed,'members',K.members[0],K.members[1]);
  const wardens=K.wardens,app=rank==='lodge'?0:ri(m*Tr.apprentices),boxes=(Tr.strong==null?1:Tr.strong)*(rank==='great'?4:rank==='hall'?2:1)+ceil(m/40),R=[];
  R.push(room('hall','the members\' hall','benches down both walls facing, the wardens\' table across the head, the banner, the chest of three locks',m*STD.seat+14,{seats:m,members:m}));
  if(wardens)R.push(room('wardens','the wardens\' room','the table, the seal press, the books of marks',6+wardens*STD.warden,{seats:wardens,wardens}));
  R.push(room('counting','the counting room','the counter and its grille, the scales',rank==='lodge'?6:10+m*.06,{counters:rank==='great'?2:1}));
  R.push(room('strongroom','the strongroom','behind the counting room: strongboxes two high on stone shelves',8+boxes*.8,{strongboxes:boxes,kg:boxes*STD.strongbox_kg}));
  if(app)R.push(room('loft','the apprentices\' loft','double bunks, a chest a sleeper',app*STD.bunk,{beds:ceil(app/2)*2,sleepers:app}));
  if(rank!=='lodge')R.push(room('porter','the porter\'s lodge','at the gate',9,{porters:1}));
  for(const w of Tr.own)R.push(room(w[0],w[1],w[2],w[3](m,rank),w[4](m,rank),Object.assign({own:true},w[5]?{apart:w[5]}:{})));
  if(rank==='great'){R.push(room('banquet','the banquet hall','over the members\' hall',m*STD.mess+20,{seats:m}));
   R.push(room('guests','the guest chambers','for masters of other towns',6*14,{beds:6,sleepers:0}));
   R.push(room('marks','the archive of marks','every master\'s mark since the first',10+m*.08,{marks:m*8}));
   R.push(room('shrine','the patron\'s shrine','a slot: empty until the guild\'s patron is the owner\'s to name',o.patron?12:0,o.patron?{patron:1}:{}));}
  const gate=r1(Tr.cart+1),yard={name:Tr.yard[0],use:Tr.yard[1],area:r1(Tr.yard[2]*(rank==='great'?2.2:rank==='hall'?1:.5)+m*Tr.yard[3]),gate};
  const frame=rank==='great'?'court':rank==='lodge'?'hall and yard':u(seed,'frame')<.3?'row front':u(seed,'frame')<.45?'tower house':'hall and yard';
  const show={name:Tr.show[0],count:Tr.show[1]>0?Tr.show[1]:o.trade==='miners'?m*6:o.trade==='spicers'?m*12:1};
  return finish({id:o.id||('guild.'+o.trade+'.'+rank+'#'+seed),kind:'guild',rank,trade:o.trade,name:'the '+Tr.name+'\' '+K.name,culture:o.culture||null,seed,
   counts:{members:m,wardens,apprentices:app,strongboxes:boxes},rooms:R,yard,show,board:{notices:rank==='great'?24:rank==='hall'?12:6,posts:['work offered','masters wanted','fines and marks struck off']},
   frame,reuse:Tr.reuse||null,src:Tr.src});}

 /* ---- mercenaries: the twelve traditions of core/region/MERCENARIES-SCOPE.md section 2 (unit sizes, edges and taboos the scope's) */
 const M=(code,name,unit,o)=>Object.assign({code,name,unit,src:'owner',scale:1,ration:1,mounted:0,powder:false,chartered:false,widest:2.6,no:[]},o);
 const TRADITIONS={
  'MC-01':M('MC-01','the Iron Republic\'s Frikompanier',[60,120],{powder:true,chartered:true,no:['slavepens'],seats:['Roketstad','Glaive','Cascade'],
   own:[['wains','the rocket wain shed','a wain forty men',n=>ceil(n/40)*44,n=>({wains:ceil(n/40)})],['clockwork','the clockwork shop','',()=>30,()=>({benches:4})],['bond','the Guild bond office','',()=>14,()=>({desks:2})]],
   show:['the bond: a brass plate a contract kept',0]}),
  'MC-02':M('MC-02','the Watch and the Crater free companies',[40,100],{powder:true,chartered:true,widest:4.5,seats:['Iziz','Talia','Dilihan','Strongbow'],reuse:'an Ancient police station ("the Watch")',
   own:[['sappers','the sappers\' store','picks, gabions, powder hose',n=>12+n*.15,n=>({kits:ceil(n/8)})],['cells','the lock-up','the station\'s own cells, kept',()=>40,()=>({cells:4})]],
   walker:true,show:['the Ancient station itself: its cells kept as the company\'s lock-up',1]}),
  'MC-03':M('MC-03','the Yuni and oasis rifle-banners',[30,70],{powder:true,no:['spirits'],seats:['Yuni','Verge','Mungo','Qiblai'],
   own:[['range','the long gallery','a covered range the length of the lot',n=>60*ceil(n/10)*1.5,n=>({lanes:ceil(n/10)})],['water','the water train\'s yard','camels and their skins',n=>ceil(n/5)*STD.stall+10,n=>({mounts:ceil(n/5)})],
    ['tea','the tea room','tea and coffee, no spirits',n=>10+n*.3,n=>({seats:ceil(n/3)})]],show:['the range',1]}),
  'MC-04':M('MC-04','the Talovolci cloud-giant Gaesatai',[25,50],{scale:1.42,ration:1.85,chartered:true,seats:['Daridel','Spirladunon','Porta Marr','Torus'],
   own:[['timber','the pioneers\' timber yard','baulks and the sawpit',n=>60+n*2,n=>({baulks:n*4})]],show:['a doorway a human reads as a gate',1]}),
  'MC-05':M('MC-05','the Vrivolci free-giant oath-bands',[15,30],{scale:2,ration:2.2,chartered:true,no:['slavepens'],seats:['Tallwalls','Shumar','Roketstad','Ys'],
   own:[['oath','the oath stone\'s court','where a band swears, and where the freed are brought',n=>40+n*2,()=>({stones:1})]],show:['the oath stone',1]}),
  'MC-06':M('MC-06','the Ardent free-clan silk-guards',[35,80],{mounted:1,powder:true,widest:2.4,seats:['Ardent','Silkhead','Jimjam'],
   own:[['guns','the gun park','cast-bronze field guns and their limbers',n=>4*26,()=>({guns:4})],['stables','the stables','a mount a rider, the mules',n=>(n+8)*STD.stall,n=>({mounts:n+8})],
    ['cooperage','the cooperage','bronze-hooped casks',()=>28,()=>({benches:2})]],show:['the muster bell; the inverted disc in its locked case',1]}),
  'MC-07':M('MC-07','the Beast Riders\' sky-lances and raptor bands',[20,45],{mounted:1,seats:['Girder','Kautoa','Pinnacle Rock','Port Tobin'],
   own:[['raptors','the raptor stables','a stall a mount',n=>n*STD.stall*1.3,n=>({mounts:n})],['roost','the flyers\' roost','on the roof: only where the air carries them',n=>ceil(n/4)*36,n=>({flyers:ceil(n/4)}),0,'flyers']],
   show:['the roost',1],flyPressure:1.35}),
  'MC-08':M('MC-08','the Scyvoi and Dasri outriders',[40,70],{mounted:1,seats:['Shade','Wahat al-Shamal','Petraia','Mantis'],camp:true,
   own:[['lines','the salamander or camel lines','picket lines under an awning',n=>n*STD.stall,n=>({mounts:n})]],show:['a hall that is mostly yard',1]}),
  'MC-09':M('MC-09','the Matok wreck-riders',[35,65],{mounted:1,seats:['Veladiga','Tilted Tower','Serai','Silkhead'],
   own:[['lines','the horse lines','under one long roof',n=>n*STD.stall,n=>({mounts:n})],['bows','the bow shop','horn, sinew, glue',()=>20,()=>({benches:3})]],show:['the ruin-breakers\' tools',1]}),
  'MC-10':M('MC-10','the corsair marines',[30,60],{powder:true,seats:['Port Mira','Zeijani','Ys','Port Goto'],quay:true,
   own:[['quay','the quay and boat shed','one to three fast hulls',n=>ceil(n/25)*90,n=>({hulls:Math.min(3,ceil(n/25))})],['sails','the sail loft','',()=>50,()=>({tables:2})],['prize','the prize store','',n=>20+n*.7,n=>({kg:n*150})]],
   show:['the hall opens on the water',1]}),
  'MC-11':M('MC-11','the shaft pioneers and sump divers',[15,35],{seats:['Blakhed','Span','Jrrmiah'],
   own:[['ropes','the rope walk','a walk the length of the lot',()=>80,()=>({walks:1})],['winch','the winch tower','',()=>16,()=>({winches:1})],['pool','the diving pool','deep',()=>60,()=>({pools:1})]],show:['the pool',1]}),
  'MC-12':M('MC-12','the Yusar hazard riggers',[10,24],{seats:['Henge','Carcosa','Saltwhite Gate','Span'],
   own:[['lock','the wash-down lock','nothing comes in unwashed',()=>24,()=>({locks:1})],['mules','the drone-mule bay','',n=>ceil(n/4)*9+8,n=>({mules:ceil(n/4)})]],show:['the lock',1]})
 };
 const BAD_ROOMS={slavepens:'a slave pen',spirits:'a spirits store'};

 function company(o){o=o||{};const Tr=TRADITIONS[o.tradition];if(!Tr)throw new Error('KHALL.company: no tradition '+o.tradition);
  const seed=(o.seed==null?0:o.seed)>>>0,kind=o.kind||'hall';if(kind!=='lodge'&&kind!=='hall')throw new Error('KHALL.company: kind lodge or hall');
  const lo=Tr.unit[0],hi=Tr.unit[1],n=kind==='lodge'?whole(seed,'unit',lo,ri(lo+(hi-lo)*.3)):whole(seed,'unit',ri(lo+(hi-lo)*.6),hi),s=Tr.scale,s2=s*s,R=[];
  const officers=Math.max(3,ceil(n/20)),campaigns=whole(seed,'campaigns',kind==='lodge'?2:6,kind==='lodge'?6:16);
  R.push(room('contract','the contract hall','the long table, the board of contracts, a standard hung a campaign',(officers+6)*STD.warden*s2+16,{seats:officers+6,officers,hirers:6,standards:campaigns}));
  R.push(room('paymaster','the paymaster\'s cage','a grille, the pay chest, the muster roll',6,{pays:n*STD.payDays,payDays:STD.payDays}));
  R.push(room('armoury','the armoury','a loadout a soldier on racks',n*STD.rack*s2+6,{racks:n,loadouts:n}));
  if(Tr.powder)R.push(room('magazine','the powder magazine','apart behind a traverse',8+n*.05,{kg:ri(n*4)},{apart:STD.apart}));
  const bunked=s===1;R.push(room('barracks','the barracks',bunked?'double bunks by section, the sergeants at the stair':'a bed a soldier, at their own scale',n*(bunked?STD.bunk:STD.bed)*s2,
   {beds:bunked?ceil(n/2)*2:n,sleepers:n},{door:r1(STD.door*s+.3),ceiling:r1(STD.ceiling*s)}));
  R.push(room('mess','the mess and kitchen','two sittings',ceil(n/2)*STD.mess*s2+18,{seats:ceil(n/2)}));
  R.push(room('rations','the ration store','thirty days at the tradition\'s draw',8+n*.15*Tr.ration,{kg:ri(n*STD.rationDays*STD.ration_kg*Tr.ration),days:STD.rationDays}));
  if(kind==='hall')R.push(room('infirmary','the infirmary','',ceil(n/15)*STD.bed*s2+10,{beds:ceil(n/15),sleepers:0}));
  for(const w of Tr.own){if(w[6]==='flyers'&&(o.atm==null||o.atm<Tr.flyPressure))continue;   /* the roost only where the air carries a flyer */
   R.push(room(w[0],w[1],w[2],w[3](n),w[4](n),Object.assign({own:true},w[5]?{apart:w[5]}:{})));}
  /* at most one light walker, and only a chartered company's seat (the scope's ruling 88) */
  if(Tr.walker&&kind==='hall')R.push(room('walkerbay','the walker bay','one light scout-walker on its gantry: the ceiling the scope sets',110,{walkers:1},{own:true}));
  if(Tr.camp)R.push(room('tents','the camp court\'s tents','tents inside the walls (kits/tents)',ceil(n/6)*20+10,{tents:ceil(n/6)},{own:true}));
  const yard={name:'the muster yard',use:'a drill square, the standard\'s socket'+(Tr.mounted?', mounting blocks':''),area:r1(n*(Tr.mounted?STD.drillMounted:STD.drill)*s2),gate:r1(Math.max(Tr.widest,1.6*s)+1)};
  const frame=Tr.quay?'quay hall':Tr.camp?'camp court':kind==='lodge'?'street hall':Tr.reuse&&(o.reuse==null?u(seed,'reuse')<.5:!!o.reuse)?'reuse':'fort court';
  return finish({id:o.id||('company.'+Tr.code+'.'+kind+'#'+seed),kind:'company',rank:kind,tradition:Tr.code,name:Tr.name+': a '+(kind==='lodge'?'band lodge':'company hall'),culture:o.host||null,seed,
   counts:{unit:n,officers,campaigns,scale:s,ration:Tr.ration,mounted:!!Tr.mounted},rooms:R,yard,show:{name:Tr.show[0],count:Tr.show[1]>0?Tr.show[1]:campaigns},
   board:{notices:kind==='hall'?16:8,posts:['caravan escort','wildcat rig guard','anti-raid sweep','ruin delve escort','siege assault','relic carrier guard','bounty']},
   frame,reuse:frame==='reuse'?Tr.reuse:null,chartered:Tr.chartered,taboos:Tr.no.slice(),src:Tr.src});}

 /* ---- the scope's ten hiring bourses (section 3): fixed records. venue: what kind of place the scope names */
 const BOURSES=[
  {id:'iziz-watch',name:'the Watch',place:'Iziz',px:[963,985],venue:'watch station',bands:['MC-02','MC-04','MC-07'],charter:true,reuse:'an Ancient police station'},
  {id:'roketstad-kontor',name:'the Mercenary Kontor',place:'Roketstad',px:[632,716],venue:'kontor',bands:['MC-01','MC-05','MC-11'],charter:true},
  {id:'port-mira-exchange',name:'the Neutral Free-Port Exchange',place:'Port Mira',px:[865,895],venue:'free port',bands:['MC-10','MC-02','MC-07','MC-08'],charter:true},
  {id:'talia-east-gate',name:'the East-Gate Caravanserai Bourse',place:'Talia',px:[1073,939],venue:'caravanserai',bands:['MC-02','MC-03','MC-07','MC-08']},
  {id:'verge-mungo-yards',name:'the Scarp and Abyss Hiring Yards',place:'Verge and Mungo',px:[1268,949],venue:'hiring yard',bands:['MC-03','MC-08']},
  {id:'two-horns-courts',name:'the Two Horns Muster Courts',place:'Strongbow and Qiblai',px:[1001,1596],venue:'muster court',bands:['MC-02','MC-03']},
  {id:'under-drum',name:'the Under-Drum Arena and Auxiliary Bourse',place:'Drum',px:[673,932],venue:'arena',bands:['MC-04','MC-08','MC-11','MC-12']},
  {id:'blakhed-rim',name:'the Travellers\' Fair Rim-Bourse',place:'Blakhed',px:[441,1400],venue:'fair',bands:['MC-11','MC-03','MC-05']},
  {id:'northern-basin',name:'the Northern Basin Muster Halls',place:'Dilihan and Shell',px:[744,663],venue:'muster hall',bands:['MC-02','MC-06','MC-10']},
  {id:'silk-trail',name:'the Silk-Trail Safe-Conduct and the Free-Company Tolbooth',place:'Silkhead and Ardent',px:[934,424],venue:'tolbooth',bands:['MC-06','MC-09']}];
 function bourse(id){const B=BOURSES.find(b=>b.id===id);if(!B)throw new Error('KHALL.bourse: no bourse '+id);
  const big=Math.max.apply(null,B.bands.map(c=>TRADITIONS[c].unit[0])),mounted=B.bands.some(c=>TRADITIONS[c].mounted),sc=Math.max.apply(null,B.bands.map(c=>TRADITIONS[c].scale)),booths=B.bands.length*2,R=[];
  R.push(room('floor','the hiring floor','a booth a band, two bands of each tradition that pitches here',booths*9+40,{booths,bands:B.bands.length}));
  R.push(room('notary','the notary\'s and the bonder\'s desks','a contract is witnessed here',16,{desks:2}));
  R.push(room('vault','the bond vault','signing advances held: a fifth of each contract',4+booths*1.2,{strongboxes:booths,kg:booths*STD.strongbox_kg}));
  R.push(room('officers','the officers\' lodging','a room a pitched band\'s captain',booths*12,{beds:booths,sleepers:booths}));
  R.push(room('tavern','the common room','where a hirer looks a band over',30+booths*4,{seats:booths*6}));
  if(mounted)R.push(room('stabling','the stabling','the pitched bands\' mounts while they wait',booths*4*STD.stall,{mounts:booths*4}));
  if(B.charter)R.push(room('charters','the charter office','where a company charter is bought',12,{desks:1}));
  const yard={name:'the muster court',use:'outside the gate: a band is drawn up and shown',area:r1(big*(mounted?STD.drillMounted:STD.drill)*sc*sc),gate:r1(Math.max(2.6,1.6*sc)+1)};
  return finish({id:'bourse.'+B.id,kind:'bourse',rank:'bourse',bourse:B.id,name:B.name+' ('+B.place+')',culture:null,seed:0,counts:{bands:B.bands.length,booths,largest:big},rooms:R,yard,
   show:{name:'the hiring floor on a muster day',count:booths},board:{notices:booths*4,posts:['caravan escort','wildcat rig guard','anti-raid sweep','ruin delve escort','siege assault','relic carrier guard','bounty']},
   frame:B.reuse?'reuse':'caravanserai',reuse:B.reuse||null,place:B.place,px:B.px.slice(),venue:B.venue,bands:B.bands.slice(),charter:!!B.charter,src:'owner'});}

 function finish(P){const rooms=r1(P.rooms.reduce((s,r)=>s+r.area,0));P.area={rooms,yard:P.yard.area,lot:r1(rooms*.62+P.yard.area*1.15)};return P;}

 /* ---- the rules */
 function validate(P){const f=[],by={};
  for(const r of P.rooms){if(by[r.id])f.push(r.id+': two rooms of this id');by[r.id]=r;
   if(typeof r.area!=='number'||!isFinite(r.area)||r.area<0)f.push(r.id+': its area is not a number');
   for(const k in r.holds)if(typeof r.holds[k]!=='number'||!isFinite(r.holds[k])||r.holds[k]<0)f.push(r.id+': '+k+' is not a count');
   if(r.holds.sleepers!=null&&r.holds.beds<r.holds.sleepers)f.push(r.id+': '+r.holds.sleepers+' sleepers on '+r.holds.beds+' beds');
   if(r.apart!=null&&!(r.apart>=6))f.push(r.id+': it must stand apart and says by how little');}
  if(!(P.yard&&P.yard.area>0&&P.yard.gate>=2.4))f.push('the yard: no yard, or a gate a cart will not pass');
  if(!P.show||!P.show.name)f.push('nothing a visitor remembers');
  if(!P.board||!(P.board.notices>0))f.push('no board: nowhere work is posted');
  if(P.kind==='guild'){const K=RANKS[P.rank],Tr=TRADES[P.trade],c=P.counts;if(!K||!Tr)return f.concat(['an unknown trade or rank']);
   if(!by.hall||by.hall.holds.seats!==c.members)f.push('the members\' hall does not seat the '+c.members+' members');
   if(K.wardens&&(!by.wardens||by.wardens.holds.seats!==K.wardens))f.push('the wardens have no room of their own');
   if(!by.strongroom||by.strongroom.holds.kg!==by.strongroom.holds.strongboxes*STD.strongbox_kg)f.push('the strongroom holds more than its strongboxes do');
   if(c.apprentices&&(!by.loft||by.loft.holds.sleepers!==c.apprentices))f.push('the apprentices have no beds');
   for(const w of Tr.own)if(!by[w[0]]||!by[w[0]].own)f.push('a '+Tr.name+'\' hall without '+w[1]);
   for(const w of Tr.own)if(w[5]&&by[w[0]]&&!(by[w[0]].apart>=w[5]))f.push(w[1]+' stands with the other rooms');
   if(P.rank==='great'&&(P.frame!=='court'||!by.banquet||!by.marks||!by.shrine))f.push('a great hall without its court, banquet hall, archive or shrine slot');
   if(P.rank!=='great'&&(by.banquet||by.shrine))f.push('a '+P.rank+' with a great hall\'s rooms');
   if(by.shrine&&by.shrine.area>0&&!by.shrine.holds.patron)f.push('a shrine with no patron named');
   if(P.yard.gate<Tr.cart+1-1e-9)f.push('the trade\'s cart does not pass the gate');}
  else if(P.kind==='company'){const Tr=TRADITIONS[P.tradition],c=P.counts,n=c.unit;if(!Tr)return f.concat(['an unknown tradition']);
   if(n<Tr.unit[0]||n>Tr.unit[1])f.push(n+' soldiers: the tradition fields '+Tr.unit[0]+' to '+Tr.unit[1]);
   if(!by.barracks||by.barracks.holds.sleepers!==n)f.push('the barracks does not sleep the '+n);
   if(by.barracks&&(by.barracks.door<STD.door*Tr.scale||by.barracks.ceiling<STD.ceiling*Tr.scale-1e-9))f.push('a door or a ceiling too low for the tradition');
   if(!by.armoury||by.armoury.holds.racks<n)f.push('fewer racks than soldiers');
   if(!by.paymaster||by.paymaster.holds.pays!==n*STD.payDays)f.push('the pay chest does not hold '+STD.payDays+' days for the unit');
   if(!by.rations||by.rations.holds.kg<n*STD.rationDays*STD.ration_kg*Tr.ration-1)f.push('the ration store is short of thirty days at the tradition\'s draw');
   if(Tr.powder&&(!by.magazine||!(by.magazine.apart>=STD.apart)))f.push('powder with no magazine apart');
   if(P.yard.area<n*(Tr.mounted?STD.drillMounted:STD.drill)*Tr.scale*Tr.scale-.5)f.push('the muster yard does not take the unit drawn up');
   if(P.yard.gate<Math.max(Tr.widest,1.6*Tr.scale)+1-1e-9)f.push('the tradition\'s widest thing does not pass the gate');
   for(const w of Tr.own)if(w[6]!=='flyers'&&!by[w[0]])f.push(Tr.name+' without '+w[1]);
   if(by.roost&&!Tr.flyPressure)f.push('a roost for a tradition that does not fly');
   if(by.walkerbay&&(!Tr.chartered||!Tr.walker||P.rank!=='hall'||by.walkerbay.holds.walkers!==1))f.push('a walker bay the scope does not allow');
   for(const k of Tr.no)if(by[k])f.push(Tr.name+' keeps '+BAD_ROOMS[k]);
   if(by.spirits&&Tr.no.indexOf('spirits')>=0)f.push('spirits in a dry-law company\'s hall');}
  else if(P.kind==='bourse'){const B=BOURSES.find(b=>b.id===P.bourse);if(!B)return f.concat(['an unknown bourse']);
   for(const c of P.bands)if(!TRADITIONS[c])f.push('it pitches '+c+', which is no tradition');
   if(!by.floor||by.floor.holds.booths<P.bands.length)f.push('fewer booths than the traditions that pitch here');
   if(!by.vault||!by.notary)f.push('no vault or no notary: a contract cannot be witnessed and bonded');
   if(by.officers&&by.officers.holds.beds<by.officers.holds.sleepers)f.push('captains without beds');
   if(P.charter!==!!by.charters)f.push('the charter office and the scope disagree');}
  else f.push('not a guild hall, a company\'s or a bourse');
  return f;}

 /* ---- a programme as text */
 function text(P){const L=[],c=P.counts,pad=(s,n)=>(s+'                                        ').slice(0,n);
  L.push(P.name.charAt(0).toUpperCase()+P.name.slice(1)+'   ['+P.id+']');
  L.push('  '+(P.kind==='guild'?c.members+' members, '+c.wardens+' wardens, '+c.apprentices+' bound apprentices'
   :P.kind==='company'?c.unit+' soldiers'+(c.mounted?', mounted':'')+(c.scale>1?', '+c.scale+' times a human\'s size, rations x'+c.ration:'')+'; '+c.officers+' officers; '+c.campaigns+' campaigns'+(P.chartered?'; chartered':'; unchartered')
   :c.bands+' traditions pitch here ('+P.bands.join(', ')+'), '+c.booths+' booths')
   +'. Frame: '+P.frame+(P.reuse?' ('+P.reuse+')':'')+(P.culture?'. In '+P.culture+'\'s kit':'')+'.');
  for(const r of P.rooms){if(!r.area&&!Object.keys(r.holds).length){L.push('  '+pad(r.name,34)+'      -   '+r.use);continue;}
   const LBL={pays:'soldier-days of pay',kg:'kg',porters:'porter'},h=Object.keys(r.holds).filter(k=>k!=='payDays'&&k!=='days').map(k=>r.holds[k]+' '+(LBL[k]||k)).join(', ');
   L.push('  '+pad(r.name,34)+pad(String(r.area)+' m2',10)+h+(r.apart?'; '+r.apart+' m clear of every other room':'')+(r.door?'; door '+r.door+' m, ceiling '+r.ceiling+' m':'')+(r.own?'   *':''));}
  L.push('  '+pad(P.yard.name,34)+pad(String(P.yard.area)+' m2',10)+'gate '+P.yard.gate+' m'+(P.yard.use?'; '+P.yard.use:''));
  L.push('  A visitor remembers: '+P.show.name+(P.show.count>1?' ('+P.show.count+')':'')+'.');
  L.push('  The board: '+P.board.notices+' notices ('+P.board.posts.slice(0,3).join(', ')+(P.board.posts.length>3?', ...':'')+').'+(P.taboos&&P.taboos.length?' Never here: '+P.taboos.map(k=>BAD_ROOMS[k]).join(', ')+'.':''));
  L.push('  Rooms '+P.area.rooms+' m2, yard '+P.area.yard+' m2, a lot of about '+P.area.lot+' m2.   (* the owner\'s own room)');
  return L.join('\n');}

 const KHALL={version:1,STD,RANKS,TRADES,TRADITIONS,BOURSES,rankFor,guild,company,bourse,validate,text};
 root.KHALL=KHALL;if(typeof module!=='undefined'&&module.exports)module.exports=KHALL;
})(typeof window!=='undefined'?window:typeof globalThis!=='undefined'?globalThis:this);
