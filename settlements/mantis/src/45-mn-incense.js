// ================================================================= RESINMONGER ESTATES — the incense village in Mantis's hinterland
// [G data] Stage M0 (settlements/mantis/PLAN.md section 6). The owner, 2026-11-30: "name will be Resinmonger Estates, major
// holding of the resinmonger new izani merchant group. add a merchant factor and expand the pop to 500-700."
// A Dasri resin estate of 620 on the dry slope 7.8 km south-east of the town, held by THE RESINMONGERS, a new Izani merchant
// group (BOWL_TUNE.factions mantishouses.houses). Its people tap the frankincense groves round it (and the myrrh on the
// stonier ground), clean and grade the tears on the sorting floors, and the Resinmongers' FACTOR weighs them in at his house
// and sends them down the lane to the Izani highway and in by the Izani Gate to the group's resin store in the merchant
// quarter; grain, salt, tea, tools and cloth come back the same way. The lane is the factor's.
// "Resinmonger Estates" is the name for records and the HUD: nothing here puts English on a building.
//
// Records only. core/hamlet lays no settlement over 500 people (KHAMLET.POP_MAX), so the estate is ONE record of 620 dealt
// over two drawn settlements (spec.share, KHAMLET.shareParts): THE ESTATE VILLAGE, the factor's seat (four parts in five),
// and THE UPPER HAMLET a kilometre up among the groves (one part in five), on the Dasri row's `incense` focus
// (core/hamlet/ext/24-hamlet-dasri.js). The groves are parcels of trees (each tree seeded from a hash of its parcel,
// core/rand); the crops are kits/crops' own (CROPS.BY_ID frankincense and myrrh); the year's books close to the gram.
//
// MN_INCENSE.make({dims, ground, meta, town, crops}) -> {parts, lots, lanes, extras, groves, trees, factor, lane, books, census}
var MN_INCENSE=(function(){
 const ID='mn.estates',NAME='Resinmonger Estates',SEED=20261201,POP=620,PARTS=[4,1];
 const HOLDER={id:'resinmongers',name:'the Resinmongers',faction:'mantishouses'};
 /* THE TAPPING FIGURES (this build's; the crop records themselves are kits/crops'): kg of resin a tapped tree a year, the
    trees one tapper keeps, the region flora's species that draws it (the myrrh a stand-in: PROPS-NEEDED 40) */
 const TAP={frankincense:{kgTree:2.2,perTapper:110,rest:3,flora:'frankincense'},myrrh:{kgTree:1.3,perTapper:110,rest:0,flora:'desert_ironwood'}};
 /* the tapping season: the dry months, outside the tune's monsoon window [150, 240] (BOWL_TUNE.calendar) */
 const WINDOW=[250,140];
 const inWindow=d=>WINDOW[0]<=WINDOW[1]?d>=WINDOW[0]&&d<WINDOW[1]:d>=WINDOW[0]||d<WINDOW[1];
 const PARCEL=160,DENSITY=15.5,REACH=2500,INNER=[250,170];
 const hj=(i,k,s)=>{let h=(i*73856093^k*19349663^s*83492791)>>>0;h=Math.imul(h^(h>>>13),1274126177)>>>0;return ((h^(h>>>16))&0xffff)/65535;};
 const hypot=Math.hypot;
 const segD=(x,z,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l2));return hypot(x-a[0]-t*dx,z-a[1]-t*dz);};
 const pathLen=P=>{let s=0;for(let i=1;i<P.length;i++)s+=hypot(P[i][0]-P[i-1][0],P[i][1]-P[i-1][1]);return s;};
 /* the year's books, in grams so they close to nothing: what the groves give by the day in the season, what the strings carry
    down the lane, what the stores hold; the grain and goods that come back. `trip` days apart, `beasts` camels of `load` kg */
 function books(B){
  const g=x=>Math.round(x*1000),days=365,win=[];for(let d=0;d<days;d++)if(inWindow(d))win.push(d);
  const goods={};
  for(const k of Object.keys(B.tapped)){const tot=g(B.tapped[k]),per=Math.floor(tot/win.length);
   goods[k]={opening:0,tapped:0,carried:0,closing:0,peak:0,_per:per,_last:tot-per*(win.length-1)};}
  const cap=g(B.beasts*B.load);let trips=0,back=0,short=0;const need=g(B.backNeed),perTrip=Math.ceil(need/Math.floor(days/B.trip));
  for(let d=0;d<days;d++){
   if(inWindow(d))for(const k of Object.keys(goods)){const G=goods[k],n=win[win.length-1]===d?G._last:G._per;G.tapped+=n;G.closing+=n;}
   for(const G of Object.values(goods))G.peak=Math.max(G.peak,G.closing);
   if(d%B.trip===B.trip-1){trips++;let room=cap;
    for(const k of Object.keys(goods)){const G=goods[k],n=Math.min(room,G.closing);G.carried+=n;G.closing-=n;room-=n;}
    const b=Math.max(0,Math.min(cap,need-back,perTrip));back+=b;if(perTrip>cap)short++;}}
  const out={trips,capKg:cap/1000,backKg:back/1000,backNeedKg:need/1000,short,goods:{},residual:0};
  for(const k of Object.keys(goods)){const G=goods[k];out.goods[k]={opening:0,tapped:G.tapped/1000,carried:G.carried/1000,closing:G.closing/1000,peak:G.peak/1000};
   out.residual+=Math.abs(G.opening+G.tapped-G.carried-G.closing);}
  out.peakKg=Object.values(out.goods).reduce((s,G)=>s+G.peak,0);
  return out;}
 function make(o){
  const M=o.meta,V=M.village,U=V.upper,pop=o.pop==null?POP:o.pop;
  /* the crops are the kit's: the estate will not be laid on a crop kits/crops does not have */
  const crop=id=>{const c=o.crops&&o.crops[id];if(!c)throw new Error(NAME+': kits/crops has no '+id);return {id:c.id,name:c.name,bucket:c.bucket,also:c.also,form:c.form,home:c.home,stores:c.stores};};
  const CROPS={frankincense:Object.assign(crop('frankincense'),TAP.frankincense),myrrh:Object.assign(crop('myrrh'),TAP.myrrh)};
  const slope=(x,z)=>{const e=6,gx=(o.ground(x+e,z)-o.ground(x-e,z))/(2*e),gz=(o.ground(x,z+e)-o.ground(x,z-e))/(2*e);return hypot(gx,gz);};
  const base=KHAMLET.CULTURES.dasri;
  /* THE ESTATE VILLAGE'S ROW: the Dasri row with the Resinmongers' factor at its head. His house and counting room is the
     head building: the one Iziz Vernacular piece among the mudbrick, the Vernacular's customs house (a dwelling over a
     counting room is what it is; a STAND-IN: a proper factor's house is owed, PROPS-NEEDED 47). The estate's resin stores are
     the row's warehouses, which core/hamlet lays along the main lane by the green: beside his house, on the lane the strings
     load on */
  const rowV=Object.assign({},base,{houses:Object.assign({},base.houses,{head:[['vern_customs_house',1,1]]})});
  /* THE UPPER HAMLET'S ROW: tappers' households under a headman; they carry their tears down to the estate's floors, so no
     sorting floor or store of the factor's here: the carriers' compounds, a store and the wells */
  const rowU=Object.assign({},base,{works:Object.assign({},base.works,{incense:[{key:'ds_vil_compound',jobs:12,share:.7},
    {key:'ds_vil_granary',jobs:8,share:.15},{key:'ds_vil_saqiya_well',jobs:4,share:.15}]})});
  const laneV=M.tracks.village[M.tracks.village.length-1],laneU=M.tracks.estate_upper;
  const dimsOf=k=>o.dims(k)||base.boxes[k]||null;
  const specs=[
   {id:ID,name:'the estate village',world:SEED,culture:rowV,focus:'incense',site:{x:V.x,z:V.z},link:{x:laneV[0],z:laneV[1]},resource:{x:V.x+160,z:V.z+90},
    share:{pop,parts:PARTS,i:0},dims:dimsOf,ground:{ok:(x,z)=>slope(x,z)<rowV.slopeMax&&hypot(x-V.x,z-V.z)<V.r*2},siteReach:200,reach:V.r},
   {id:ID+'.upper',name:'the upper hamlet',world:SEED,culture:rowU,focus:'incense',site:{x:U.x,z:U.z},link:{x:laneU[laneU.length-1][0],z:laneU[laneU.length-1][1]},
    resource:{x:U.x+120,z:U.z-60},share:{pop,parts:PARTS,i:1},dims:dimsOf,ground:{ok:(x,z)=>slope(x,z)<rowU.slopeMax&&hypot(x-U.x,z-U.z)<U.r*2},siteReach:150,reach:U.r}];
  const ROLE={civic:'watch',religious:'call-tower',general:'stalls',food:'cookhouse',warehouse:'resin-store'};
  const WORK={ds_vil_shade_loggia:'sorting-floor',ds_vil_granary:'resin-store',ds_vil_compound:'carriers',ds_vil_saqiya_well:'well'};
  const parts=[],lots=[],lanes=[];
  specs.forEach((spec,pi)=>{
   const village=KHAMLET.village(spec);
   if(village.error)throw new Error(NAME+', '+spec.name+': '+village.error);
   const C=village.census,houses=village.records.filter(r=>r.role==='house'),hh=houses.reduce((s,r)=>s+((r.households==null?1:r.households)),0);
   /* the people by house: the census's people over the households, the remainder to the first houses */
   const per=Math.floor(C.pop/hh);let extra=C.pop-per*hh;
   const mine=village.records.map(r=>{let people=0;if(r.role==='house'){const n=(r.households==null?1:r.households);people=per*n+Math.min(extra,n);extra-=Math.min(extra,n);}
    return {id:r.id,key:r.key,v:0,cls:r.role,civic:r.role!=='house',x:r.x,z:r.z,y:o.ground(r.x,r.z),ry:r.ry,w:r.w,d:r.d,h:r.h,people,district:'village',
     role:r.head?(pi===0?'factor':'headman'):r.role==='works'?WORK[r.key]:r.role==='house'?undefined:pi===0&&r.role==='warehouse'?'estate-store':ROLE[r.role],
     village:spec.id};});
   for(const l of mine)lots.push(l);
   for(const l of village.lanes)lanes.push({id:l.id,cls:'main',w:l.w,tag:l.main?(pi===0?'the lane to the highway':'the lane down to the estate'):'',pts:l.pts});
   parts.push({id:spec.id,name:spec.name,x:spec.site.x,z:spec.site.z,r:spec.reach,village,
    census:{people:C.pop,households:C.households,workers:C.workers,focusJobs:C.focusJobs,serviceJobs:C.serviceJobs,buildings:mine.length,share:C.share}});});
  /* THE FACTOR: the Resinmongers' man on the estate. His household lives over the counting room; the estate's store and the
     weigh yard are his, and so is the lane */
  const fLot=lots.find(l=>l.role==='factor'),estStores=lots.filter(l=>l.role==='estate-store').sort((a,b)=>hypot(a.x-fLot.x,a.z-fLot.z)-hypot(b.x-fLot.x,b.z-fLot.z)),
   store=estStores[0]||null;
  /* the weigh yard: an open apron of 18 x 13 m beside the factor's house, the nearest place round it that is clear of every
     building and lane (the tears are weighed in the open, under his eye, before they are sacked) */
  const R0=KHAMLET.rect,all=lots.map(l=>R0(l.x,l.z,Math.cos(l.ry),-Math.sin(l.ry),l.w,l.d));
  const laneRects=lanes.map(l=>{const a=l.pts[0],b=l.pts[1],len=hypot(b[0]-a[0],b[1]-a[1])||1,ax=(b[0]-a[0])/len,az=(b[1]-a[1])/len;
   return R0((a[0]+b[0])/2,(a[1]+b[1])/2,-az,ax,l.w,len);});
  let yard=null;const YW=18,YD=13;
  for(let ring=0;ring<4&&!yard;ring++)for(let k=0;k<12&&!yard;k++){const a=k/12*2*Math.PI,r=Math.max(fLot.w,fLot.d)/2+YD/2+4+ring*5,x=fLot.x+r*Math.cos(a),z=fLot.z+r*Math.sin(a);
   const Y=R0(x,z,Math.cos(fLot.ry),-Math.sin(fLot.ry),YW,YD);
   if(all.some(q=>KHAMLET.overlap(Y,q,1.5))||laneRects.some(q=>KHAMLET.overlap(Y,q,.5))||slope(x,z)>.12)continue;
   yard={id:ID+'.weighyard',kind:'weigh-yard',x,z,y:o.ground(x,z),ry:fLot.ry,w:YW,d:YD,of:fLot.id};}
  if(!yard)throw new Error(NAME+': no clear ground for the weigh yard beside the factor\'s house');
  const extras=[yard];
  const factor={role:'factor',title:'the Resinmongers\' factor',of:HOLDER.id,house:fLot.id,key:fLot.key,household:fLot.people,stores:estStores.map(l=>l.id),
   weighYard:yard.id,lane:'lane.mn.estates',storeDist:store?Math.round(hypot(store.x-fLot.x,store.z-fLot.z)):null};
  /* THE GROVES: parcels of 160 m on a grid round the two settlements, the nearest to either first, skipping the settlements
     themselves, the lanes and the highway, ground steeper than 30 %, and the cells a seeded field leaves as open slope; taken
     until the tappers' trees are laid. A parcel is frankincense, or myrrh on the stonier quarter of the cells; one frankincense
     parcel in three is resting. The hamlet's resin hands all tap; two in five of the village's do (the rest sort, store, carry) */
  const fj=parts.map(p=>p.census.focusJobs),tappers=o.tappers==null?Math.round(fj[0]*.4)+fj[1]:o.tappers;
  const want={frankincense:Math.round(tappers*.77)*TAP.frankincense.perTapper,myrrh:Math.round(tappers*.23)*TAP.myrrh.perTapper};
  const cells=[],n=Math.ceil((REACH+hypot(U.x-V.x,U.z-V.z))/PARCEL);
  for(let j=-n;j<=n;j++)for(let i=-n;i<=n;i++){const x=V.x+(i+.5)*PARCEL,z=V.z+(j+.5)*PARCEL,d0=hypot(x-V.x,z-V.z),d1=hypot(x-U.x,z-U.z);
   if(d0<INNER[0]||d1<INNER[1]||Math.min(d0,d1)>REACH)continue;cells.push({i,j,x,z,d:Math.min(d0,d1),part:d0<=d1?0:1});}
  cells.sort((a,b)=>a.d-b.d||a.j-b.j||a.i-b.i);
  const roads=[M.tracks.village,M.tracks.estate_upper,M.tracks.izani_south,M.tracks.izani];
  const groves=[],trees=[],got={frankincense:0,myrrh:0};let gi=0;
  for(const c of cells){
   if(got.frankincense>=want.frankincense&&got.myrrh>=want.myrrh)break;
   if(slope(c.x,c.z)>.3)continue;
   if(roads.some(T=>{for(let k=1;k<T.length;k++)if(segD(c.x,c.z,T[k-1],T[k])<PARCEL*.62)return true;return false;}))continue;
   if(lots.some(L=>hypot(L.x-c.x,L.z-c.z)<PARCEL*.8))continue;
   if(hj(c.i,c.j,31)<.18)continue;                                           /* open slope between the groves */
   const sp=hj(c.i,c.j,32)<.26&&got.myrrh<want.myrrh?'myrrh':got.frankincense<want.frankincense?'frankincense':got.myrrh<want.myrrh?'myrrh':null;
   if(!sp)continue;
   const resting=sp==='frankincense'&&(((c.i*7+c.j*13)%3+3)%3===0);
   const count=Math.round(PARCEL*PARCEL/1e4*DENSITY*(.75+.5*hj(c.i,c.j,33)));
   const id='mn.grove.'+(gi++),st=KRAND.stream(KRAND.hash(KRAND.child(SEED>>>0,'grove'),c.i,c.j));
   /* the trees: a jittered lattice in the parcel, each from the parcel's own stream (a hash of the world and the cell) */
   const side=Math.ceil(Math.sqrt(count)),step=(PARCEL-14)/side,own=[];
   for(let t=0;t<count;t++){const u=t%side,v=Math.floor(t/side),x=c.x-PARCEL/2+7+(u+.2+.6*st.next())*step,z=c.z-PARCEL/2+7+(v+.2+.6*st.next())*step,s=.72+.5*st.next();
    own.push([Math.round(x*10)/10,Math.round(z*10)/10,Math.round(s*100)/100]);}
   groves.push({id,x:c.x,z:c.z,y:o.ground(c.x,c.z),w:PARCEL,d:PARCEL,crop:sp,trees:count,resting,holder:HOLDER.id,dist:Math.round(c.d),part:parts[c.part].id});
   trees.push({grove:id,crop:sp,flora:TAP[sp].flora,resting,pts:own});
   if(!resting)got[sp]+=count;}
  /* the yield: the tapped trees' resin a year */
  const tappedKg={frankincense:got.frankincense*TAP.frankincense.kgTree,myrrh:got.myrrh*TAP.myrrh.kgTree};
  /* THE FACTOR'S LANE to the merchant quarter: the village's lane down to the Izani highway, the highway north, the road in by
     the Izani Gate, and the streets to the nearest resin store of the quarter */
  const gate=o.town.gates.find(g=>g.id==='mn.gate.izani'),stores=o.town.lots.filter(L=>L.role==='resin-store'&&L.district==='izani');
  const khan=stores.slice().sort((a,b)=>hypot(a.x-gate.x,a.z-gate.z)-hypot(b.x-gate.x,b.z-gate.z))[0]||null;
  const down=M.tracks.village.slice().reverse(),north=M.tracks.izani.slice().reverse();
  const hwy=[[down[down.length-1][0],down[down.length-1][1]],[north[0][0],north[0][1]]];
  const km=(pathLen(down)+pathLen(hwy)+pathLen(north)+(khan?hypot(khan.x-gate.x,khan.z-gate.z)*1.3:0))/1000;
  const beasts=o.beasts==null?12:o.beasts,load=150,trip=5;
  const lane={id:'lane.mn.estates',from:ID,to:'slw9dufqfs',at:khan?khan.id:null,gate:gate.id,owner:HOLDER.id,factor:fLot.id,km:Math.round(km*100)/100,
   minutes:Math.round(km/4*60)+40,carriers:1,beasts,loadKg:load,capKg:beasts*load,everyDays:trip,out:['frankincense','myrrh'],
   back:['grain','salt','tea','tools','cloth'],via:['tracks.village','highways.izani.mantis-bowl','tracks.izani'],
   upper:{from:ID+'.upper',to:ID,km:Math.round(pathLen(M.tracks.estate_upper)/10)/100,via:['tracks.estate_upper']}};
  /* what comes back: the estate's bread and goods for the year (BOWL_TUNE.diet.village by the day; water is its own wells') */
  const people=parts.reduce((s,p)=>s+p.census.people,0);
  const diet=o.diet||{grain:.4795,salt:.0192,tea:.0027,tools:.0014,cloth:.0008};
  const backNeed=lane.back.reduce((s,k)=>s+(diet[k]||0)*365*people,0);
  const B=books({tapped:tappedKg,beasts,load,trip,backNeed});
  const storeKg=lots.filter(L=>L.role==='resin-store'||L.role==='estate-store').length*4000;
  return {id:ID,name:NAME,holder:HOLDER,site:{x:V.x,z:V.z},parts,lots,lanes,extras,groves,trees,factor,lane,crops:CROPS,window:WINDOW,tappers,want,
   yield:{trees:got,kg:tappedKg,storeKg},books:B,
   census:{people,households:parts.reduce((s,p)=>s+p.census.households,0),workers:parts.reduce((s,p)=>s+p.census.workers,0),
    focusJobs:fj[0]+fj[1],tappers,buildings:lots.length,factor:1,parts:parts.map(p=>({id:p.id,people:p.census.people}))}};
 }
 return {make,books,TAP,WINDOW,inWindow,ID,NAME,HOLDER,POP,PARTS};
})();
