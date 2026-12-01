// ================================================================= JRUF AL-INSANS — the incense village in Mantis's hinterland
// [G data] Stage M0 (settlements/mantis/PLAN.md section 6): a Dasri resin village of about 330 on the dry slope 7 km south-east
// of the town, on land the Izani house Goldanda holds. Its people tap the frankincense groves round it (and the myrrh on the
// stonier ground), clean and grade the tears on the sorting floors, and send them down the lane to the Izani highway and in by
// the Izani Gate to the resin stores of the merchant quarter; grain, salt, tea, tools and cloth come back the same way.
// Records only: the village on core/hamlet (KHAMLET.village, the Dasri row's `incense` focus, core/hamlet/ext/24-hamlet-dasri.js),
// its groves as parcels of trees (each tree seeded from a hash of the parcel and its index, core/rand), and the year's books.
//
// MN_INCENSE.make({dims, ground, meta, town}) -> {village, lots, lanes, groves, trees, lane, books, census}
var MN_INCENSE=(function(){
 const ID='mn.jruf',NAME='Jruf al-Insans',SEED=20261201;
 /* THE CROP RECORDS. Myrrh is kits/crops' own (20-crop-records.js `myrrh`). Frankincense is NOT in kits/crops yet: the record
    below is written in that kit's shape (the arguments of its R(id, name, bucket, warm, wet, opts)) and waits for the next
    all-builds rebuild to move there (a record added to kits/crops reaches 100 builds: TODO.md, "Ride along"). The tapping
    figures are this build's: kg of resin a tapped tree a year, the trees one tapper keeps, the years a tree is rested. */
 const CROPS={
  frankincense:{R:['frankincense','Frankincense','medicine',[4,5],[0,2],{form:'tree',also:['fuel','reagent'],src:'sedesert',home:['sedesert'],stores:['dried'],
    note:"Boswellia: the bark is scored and the milk left to harden into tears, scraped off a fortnight later; burned in every shrine from Iziz to Xanadu, Mantis's first trade"}],
   kgTree:2.2,perTapper:110,rest:[2,3],flora:'frankincense'},
  myrrh:{R:null,kgTree:1.3,perTapper:110,rest:[1,1],flora:'desert_ironwood'}};
 /* the tapping season: the dry months, outside the tune's monsoon window [150, 240] (BOWL_TUNE.calendar) */
 const WINDOW=[250,140];
 const inWindow=d=>WINDOW[0]<=WINDOW[1]?d>=WINDOW[0]&&d<WINDOW[1]:d>=WINDOW[0]||d<WINDOW[1];
 const PARCEL=160,DENSITY=15.5,REACH=1700,INNER=240;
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
  let stock=0;
  for(let d=0;d<days;d++){
   if(inWindow(d))for(const k of Object.keys(goods)){const G=goods[k],n=win[win.length-1]===d?G._last:G._per;G.tapped+=n;G.closing+=n;}
   stock=Object.values(goods).reduce((s,G)=>s+G.closing,0);
   for(const G of Object.values(goods))G.peak=Math.max(G.peak,G.closing);
   if(d%B.trip===B.trip-1){trips++;let room=cap;
    for(const k of Object.keys(goods)){const G=goods[k],n=Math.min(room,G.closing);G.carried+=n;G.closing-=n;room-=n;}
    const b=Math.max(0,Math.min(cap,need-back,perTrip));back+=b;if(perTrip>cap)short++;}}
  const out={trips,capKg:cap/1000,backKg:back/1000,backNeedKg:need/1000,short,goods:{},residual:0};
  for(const k of Object.keys(goods)){const G=goods[k];out.goods[k]={opening:0,tapped:G.tapped/1000,carried:G.carried/1000,closing:G.closing/1000,peak:G.peak/1000};
   out.residual+=Math.abs(G.opening+G.tapped-G.carried-G.closing);}
  out.peakKg=Math.max(...Object.values(out.goods).map(G=>G.peak));
  return out;}
 function make(o){
  const M=o.meta,V=M.village,site={x:V.x,z:V.z};
  const slope=(x,z)=>{const e=6,gx=(o.ground(x+e,z)-o.ground(x-e,z))/(2*e),gz=(o.ground(x,z+e)-o.ground(x,z-e))/(2*e);return hypot(gx,gz);};
  /* the Dasri row with the factor's house at its head: the house that holds the groves keeps a clerk here (an Iziz Vernacular
     house among the mudbrick; the blueprint's "IZV houses where the Izani houses own the land") */
  const base=KHAMLET.CULTURES.dasri;
  const row=Object.assign({},base,{houses:Object.assign({},base.houses,{head:[['vern_house_mid_b',1,1]]})});
  const laneEnd=M.tracks.village[M.tracks.village.length-1];
  const spec={id:ID,world:SEED,culture:row,focus:'incense',site,link:{x:laneEnd[0],z:laneEnd[1]},resource:{x:site.x+160,z:site.z+90},
   dims:k=>o.dims(k)||base.boxes[k]||null,ground:{ok:(x,z)=>slope(x,z)<row.slopeMax&&hypot(x-site.x,z-site.z)<V.r*2},siteReach:200};
  const village=KHAMLET.village(spec);
  if(village.error)throw new Error('Jruf al-Insans: '+village.error);
  const C=village.census,houses=village.records.filter(r=>r.role==='house'),hh=houses.reduce((s,r)=>s+(r.households||1),0);
  /* the people by house: the census's people over the households, the remainder to the first houses */
  let left=C.pop;const per=Math.floor(C.pop/hh);let extra=C.pop-per*hh;
  const ROLE={civic:'watch',religious:'call-tower',general:'stalls',food:'cookhouse',warehouse:'resin-store'};
  const WORK={ds_vil_shade_loggia:'sorting-floor',ds_vil_granary:'resin-store',ds_vil_compound:'carriers',ds_vil_saqiya_well:'well'};
  const lots=village.records.map((r,i)=>{let people=0;if(r.role==='house'){const n=r.households||1;people=per*n+Math.min(extra,n);extra-=Math.min(extra,n);left-=people;}
   return {id:r.id,key:r.key,v:0,cls:r.role,civic:r.role!=='house',x:r.x,z:r.z,y:o.ground(r.x,r.z),ry:r.ry,w:r.w,d:r.d,h:r.h,people,district:'village',
    role:r.head?'factor':r.role==='works'?WORK[r.key]:r.role==='house'?undefined:ROLE[r.role],village:ID};});
  const lanes=village.lanes.map(l=>({id:l.id,cls:'main',w:l.w,tag:l.main?'the lane to the highway':'',pts:l.pts}));
  /* THE GROVES: parcels of 160 m on a grid round the village, nearest first, skipping the village itself, the lane and the
     highway, ground steeper than 30 %, and the cells a seeded field leaves as open slope; taken until the tappers' trees are
     laid. A parcel is frankincense, or myrrh on the stonier quarter of the cells; one frankincense parcel in three is resting */
  const tappers=o.tappers==null?Math.round(C.focusJobs*.5):o.tappers;      /* the sorting floors' half of the focus jobs go out to the trees */
  const want={frankincense:Math.round(tappers*.77)*CROPS.frankincense.perTapper,myrrh:Math.round(tappers*.23)*CROPS.myrrh.perTapper};
  const cells=[];const n=Math.ceil(REACH/PARCEL);
  for(let j=-n;j<=n;j++)for(let i=-n;i<=n;i++){const x=site.x+(i+.5)*PARCEL,z=site.z+(j+.5)*PARCEL,d=hypot(x-site.x,z-site.z);
   if(d<INNER||d>REACH)continue;cells.push({i,j,x,z,d});}
  cells.sort((a,b)=>a.d-b.d||a.j-b.j||a.i-b.i);
  const roads=[M.tracks.village,M.tracks.izani_south,M.tracks.izani];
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
   groves.push({id,x:c.x,z:c.z,y:o.ground(c.x,c.z),w:PARCEL,d:PARCEL,crop:sp,trees:count,resting,holder:'Goldanda',dist:Math.round(c.d)});
   trees.push({grove:id,crop:sp,flora:CROPS[sp].flora,resting,pts:own});
   if(!resting)got[sp]+=count;}
  /* the yield: the tapped trees' resin a year */
  const tappedKg={frankincense:got.frankincense*CROPS.frankincense.kgTree,myrrh:got.myrrh*CROPS.myrrh.kgTree};
  /* THE LANE to the merchant quarter: the village's lane down to the Izani highway, the highway north, the road in by the Izani
     Gate, and the streets to the nearest resin store of the quarter */
  const gate=o.town.gates.find(g=>g.id==='mn.gate.izani'),stores=o.town.lots.filter(L=>L.role==='resin-store'&&L.district==='izani');
  const khan=stores.slice().sort((a,b)=>hypot(a.x-gate.x,a.z-gate.z)-hypot(b.x-gate.x,b.z-gate.z))[0]||null;
  const down=M.tracks.village.slice().reverse(),north=M.tracks.izani.slice().reverse();
  const hwy=[[down[down.length-1][0],down[down.length-1][1]],[north[0][0],north[0][1]]];
  const km=(pathLen(down)+pathLen(hwy)+pathLen(north)+(khan?hypot(khan.x-gate.x,khan.z-gate.z)*1.3:0))/1000;
  const beasts=8,load=150,trip=5;
  const lane={id:'lane.mn.jruf',from:ID,to:'slw9dufqfs',at:khan?khan.id:null,gate:gate.id,km:Math.round(km*100)/100,minutes:Math.round(km/4*60)+40,
   carriers:1,beasts,loadKg:load,capKg:beasts*load,everyDays:trip,out:['frankincense','myrrh'],back:['grain','salt','tea','tools','cloth'],
   via:['tracks.village','highways.izani.mantis-bowl','tracks.izani']};
  /* what comes back: the village's bread and goods for the year (BOWL_TUNE.diet.village by the day; water is its own wells') */
  const diet=o.diet||{grain:.4795,salt:.0192,tea:.0027,tools:.0014,cloth:.0008};
  const backNeed=lane.back.reduce((s,k)=>s+(diet[k]||0)*365*C.pop,0);
  const B=books({tapped:tappedKg,beasts,load,trip,backNeed});
  const storeKg=lots.filter(L=>L.role==='resin-store').length*4000;
  return {id:ID,name:NAME,holder:'Goldanda',site,village,lots,lanes,groves,trees,lane,crops:CROPS,window:WINDOW,tappers,want,
   yield:{trees:got,kg:tappedKg,storeKg},books:B,
   census:{people:C.pop,households:C.households,workers:C.workers,focusJobs:C.focusJobs,tappers,buildings:lots.length}};
 }
 return {make,books,CROPS,WINDOW,inWindow,ID,NAME};
})();
