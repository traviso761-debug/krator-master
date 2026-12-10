// ================================================================= MANTIS — the Bowl's second city (records; draws nothing)
// [G data] Stage M0 (settlements/mantis/PLAN.md sections 3-5): the walled town of 15,000 between its pin and its fresh lake,
// laid out on core/city (one instance, KCITY.create, rand 'krand') and built from three kits by quarter: the Dasri (the old
// town, the lake margin, the gardens), Yuni's (the Caravan Gate's quarter) and the Iziz Vernacular (the merchant houses on
// the high ground). Nothing here touches the browser: bake_mantis.js runs it in node and writes
// godot/data/mantis/mantis-laid.json, which Godot builds.
//
// THE FRAME    metres east (x) and south (z) of the town's datum (scale model px 1112.425,1164: 1,150 m west of the pin), the frame
//              of godot/data/mantis/ground.json; the city's raster is centred on the souq (CENTRE, 90 m east and 60 m south
//              of the datum) as core/city wants, and the records come back in the datum's frame.
// THE ZONE     the wall's line: an egg 1,460 m east to west, 330 m deep north of its axis and 470 m south (the gardens'
//              lobe), from the strand (-1,065 m) up to the Caravan Gate (-994 m). OPEN TO THE LAKE on the west: the wall's
//              two ends run down to the water and the lake is the wall there.
// THE STREETS  four avenues from the souq: east to the Caravan Gate (Yuni's highway), south-east to the Izani Gate (the
//              three Izani roads), north to the Shrimp Gate (the ponds and the north fields), west down to the strand;
//              core/city's steps 6-12 for the rest.
// THE QUARTERS by place (MN_TOWN.quarter): each has its own class tables, so its fabric is its own kit's; the choosers
//              (rules.choosers) draw a class of the quarter the frontage stands in:
//                lake    x < -330                 the fishers and shrimpers on the margin (Dasri village register)
//                old     the middle, north        the old Dasri town round the souq
//                gardens the middle, south        the walled date and fig gardens, their keepers' houses among the plots
//                yuni    x > 330, north           Yuni's layer inside the Caravan Gate: the serai, the older merchant houses
//                izani   x > 330, south           the Izani merchant houses on the high ESE ground, the shrine at its crown
//
// MN_TOWN.make({dims, ground, meta}) -> {lots, ways, wall, towers, gates, fields, extras, woodland, census, notes}: dims(key, v)
// -> {w, d, h} the kits' boxes (kits/kits-manifest.json in node), ground(x, z) the baked heights, meta the ground bake's
// ground.json. Every record keyed by a stable id 'mn.*'.
var MN_TOWN=(function(){
 const CENTRE=[90,60],RX=730,RZN=330,RZS=470,NZ=96;
 /* the wall's line (the same formula as settlements/mantis/tools/bake_ground.py zone_pts: the test holds the two together) */
 const ZONE=(()=>{const out=[];for(let i=0;i<NZ;i++){const a=i/NZ*2*Math.PI,w=1+.045*Math.sin(3*a+.7)+.03*Math.cos(5*a+1.9),rz=Math.sin(a)<0?RZN:RZS;
   out.push([CENTRE[0]+RX*w*Math.cos(a),CENTRE[1]+rz*w*Math.sin(a)]);}return out;})();
 /* the gates: where the avenues cross the wall (angle from the centre, x east, z south); `port` is the road port the sim reads */
 const GATES=[{id:'mn.gate.caravan',name:'the Caravan Gate',ang:-0.16,to:'caravan',role:'serai',port:{bearing:90,trade:['trade.jabal.mantis']}},
  {id:'mn.gate.izani',name:'the Izani Gate',ang:0.82,to:'izani',role:'houses',port:{bearing:166,trade:['lane.mn.estates']}},
  {id:'mn.gate.north',name:'the Shrimp Gate',ang:-1.42,to:'north',role:'fields'}];
 /* the wall is left open where it faces the lake: within this of due west of the centre */
 const OPEN=.58;
 const GARDEN_Z=150,PLOTS_Z=262;
 const quarter=(x,z)=>x<-330?'lake':x>330?(z>30?'izani':'yuni'):z>GARDEN_Z?'gardens':x>236&&z<-40?'yuni':'old';
 const QUARTERS=['old','lake','yuni','izani','gardens'];
 /* the blueprint's census by district (openworld/catch-bowl/PLAN-BLUEPRINTS.md section 4) */
 const WANT={old:5500,lake:2000,yuni:2500,izani:3000,gardens:2000};
 /* the people a building holds: an oasis city's households are large and its houses full (a tower-house a clan, a rich
    house its servants and clerks, a serai its crews); shops and works with the family over them */
 const PEOPLE={ds_vil_house_poor:8,ds_vil_house_mid:12,ds_vil_house_elder:18,ds_vil_compound:16,ds_jabal_house_poor:14,ds_jabal_house_mid:20,
  ds_jabal_house_rich:28,ds_jabal_corner_tower:22,ds_jabal_mansion_stepped:36,ds_jabal_souq_row:8,ds_jabal_bakery:6,ds_jabal_brazier:6,
  ds_jabal_weaver_dyer:10,ds_jabal_spice_khan:8,ds_jabal_caravanserai:24,ds_jabal_salt_warehouse:2,ds_jabal_hammam_cistern:4,ds_jabal_call_tower:2,
  ds_vil_granary:0,ds_vil_shade_loggia:0,ds_vil_saqiya_well:0,ds_vil_salt_shed:4,ds_vil_potter_kiln:5,ds_vil_watch_post:2,ds_vil_oasis_qasr:30,
  vern_house_poor_a:8,vern_house_poor_b:7,vern_house_poor_c:8,vern_house_mid_a:14,vern_house_mid_b:14,vern_house_mid_c:18,vern_house_rich_a:34,
  vern_house_rich_b:32,vern_shops:10,vern_tavern:12,vern_workshop_a:6,vern_workshop_b:7,vern_warehouse:4,vern_tailor:8,vern_scribe:6,
  vern_customs_house:8,vern_apothecary:6,vern_market:4,vern_watch_house:6,vern_fish_landing:4,vern_boatyard:8,vern_caravanserai:20,
  mid_bluewash_townhouse:18,mid_djenne_house:16,mid_stacked_cubes:18,mid_round_tower_house:18,mid_courtyard_house:18,trade_shop_house:10,
  trade_tavern:10,trade_potter_yard:6,trade_smithy:7,trade_dyer_yard:7,trade_craft_shed:6,trade_caravanserai:90,trade_market_hall:6,
  poor_musgum:12,poor_egg_hut:8,poor_mud_house:10,poor_compound:16,rich_family_compound:44,rich_merchant_palace:30,rich_terrace_apartments:70,
  rich_tower_house:26,civic_bathhouse:5,civic_bell_tower:1,civic_sankore_spire:4,vern_merchant_tower:26,vern_shrine:4};
 /* the frontage left open, by quarter: yards, courts, the gardens' plots (rules.vacant) */
 /* old .15 (was .1) since the Vernacular's tower and shrine replaced the stand-ins (2026-12-10): the layout reflowed and the
    census ran 7% over the tune; .15 brings it back to 15,246 */
 const VACANT={old:.15,lake:.2,yuni:.05,izani:.05,gardens:.05};
 const Q=(q,o)=>Object.fromEntries(Object.entries(o).map(([k,v])=>[q+'.'+k,v.map(key=>[key,0])]));
 const CLASSES=Object.assign(
  /* the standard names are the old town's (core/city reads 'middle' for its spacing rule and 'rich' for a civic lot's fallback) */
  {manor:[['ds_jabal_house_rich',0]],rich:[['ds_vil_house_elder',0],['ds_jabal_house_mid',0]],
   middle:[['ds_vil_house_mid',0],['ds_vil_house_mid',0],['ds_vil_house_elder',0],['ds_jabal_house_poor',0]],
   poor:[['ds_vil_house_poor',0],['ds_vil_house_poor',0],['ds_vil_house_mid',0]],
   shop:[['ds_jabal_souq_row',0],['ds_jabal_bakery',0]],tavern:[['ds_jabal_brazier',0]],
   industrial:[['ds_jabal_weaver_dyer',0],['ds_vil_potter_kiln',0],['ds_vil_compound',0]],farm:[['ds_vil_compound',0]]},
  Q('old',{manor:['ds_jabal_house_rich','ds_jabal_corner_tower'],rich:['ds_vil_house_elder','ds_jabal_house_mid'],
   middle:['ds_vil_house_mid','ds_vil_house_mid','ds_vil_house_elder','ds_jabal_house_poor'],poor:['ds_vil_house_poor','ds_vil_house_poor','ds_vil_house_mid'],
   shop:['ds_jabal_souq_row','ds_jabal_bakery'],tavern:['ds_jabal_brazier'],industrial:['ds_jabal_weaver_dyer','ds_vil_potter_kiln','ds_vil_compound']}),
  Q('lake',{manor:['ds_vil_house_elder'],rich:['ds_vil_house_elder','ds_vil_house_mid'],middle:['ds_vil_house_mid','ds_vil_house_poor'],
   poor:['ds_vil_house_poor','ds_vil_house_poor','ds_vil_house_mid'],shop:['ds_jabal_souq_row'],tavern:['ds_jabal_brazier'],
   industrial:['ds_vil_salt_shed','ds_vil_compound']}),
  Q('yuni',{manor:['rich_family_compound','rich_merchant_palace'],rich:['rich_tower_house','mid_courtyard_house','rich_merchant_palace'],
   middle:['mid_djenne_house','mid_bluewash_townhouse','mid_stacked_cubes','mid_round_tower_house','mid_courtyard_house'],
   poor:['poor_mud_house','poor_musgum','poor_egg_hut','mid_djenne_house'],shop:['trade_shop_house'],tavern:['trade_tavern'],
   industrial:['trade_smithy','trade_craft_shed','trade_potter_yard','trade_dyer_yard']}),
  Q('izani',{manor:['vern_house_rich_a','vern_house_rich_b'],rich:['vern_house_mid_c','vern_house_rich_b','vern_house_mid_b'],
   middle:['vern_house_mid_a','vern_house_mid_b','vern_house_mid_c'],poor:['vern_house_poor_a','vern_house_poor_c','vern_house_poor_b'],
   shop:['vern_shops','vern_tailor'],tavern:['vern_tavern'],industrial:['vern_workshop_a','vern_workshop_b','vern_warehouse']}),
  Q('gardens',{manor:['ds_vil_house_elder'],rich:['ds_vil_house_elder','ds_vil_compound'],middle:['ds_vil_house_mid','ds_vil_compound'],
   poor:['ds_vil_house_poor','ds_vil_house_mid'],shop:['ds_vil_house_mid'],tavern:['ds_vil_house_mid'],industrial:['ds_vil_compound']}));
 const FALLBACK=(()=>{const base={manor:'rich',rich:'middle',middle:'poor',shop:'middle',tavern:'shop',industrial:'poor',poor:null,farm:null},out=Object.assign({},base);
  for(const q of QUARTERS)for(const k of Object.keys(base))if(k!=='farm')out[q+'.'+k]=base[k]==null?null:q+'.'+base[k];return out;})();
 /* the houses stand shoulder to shoulder on the avenues and the main streets, yards and courts behind them: no side-street
    lots or alleys (Esper's rule, and Strongbow's); the side streets themselves are laid, as the lanes between the blocks */
 const SKIP=['side-street lots, alley entrances','alleys and alley lots'];
 const tune=()=>({
  cell:2.5,rasterHalf:820,maxSlope:.24,exact:true,
  width:{avenue:9,main:6,side:4.5,alley:3,highway:9,lane:3.5},
  lot:{side:1.6,setback:1.2,rear:2,inset:1,step:3},
  classes:CLASSES,fallback:FALLBACK,
  civic:[
   /* the souq and the old town: the resin khan, the cistern-hammam, the call tower, the wells and the stores */
   {key:'ds_jabal_spice_khan',v:0,near:'souq'},{key:'ds_jabal_souq_row',v:0,near:'souq'},{key:'ds_jabal_souq_row',v:0,near:'souq'},
   {key:'ds_jabal_souq_row',v:0,near:'souq'},{key:'ds_jabal_hammam_cistern',v:0,near:'souq'},{key:'ds_jabal_call_tower',v:0,near:'souq'},
   {key:'ds_jabal_bakery',v:0,near:'souq'},{key:'ds_jabal_brazier',v:0,near:'souq'},{key:'ds_vil_saqiya_well',v:0,near:'oldwest'},
   {key:'ds_vil_granary',v:0,near:'oldwest'},{key:'ds_vil_granary',v:0,near:'oldnorth'},{key:'ds_jabal_weaver_dyer',v:0,near:'oldnorth'},
   {key:'ds_jabal_weaver_dyer',v:0,near:'oldwest'},{key:'ds_vil_shade_loggia',v:0,near:'oldwest'},{key:'ds_jabal_salt_warehouse',v:0,near:'souq'},
   /* the lake margin: the landing and the dawn fish market, the boatyard, the drying and salting sheds, the net lofts */
   {key:'vern_fish_landing',v:0,near:'strand'},{key:'vern_fish_landing',v:0,near:'strandn'},{key:'vern_boatyard',v:0,near:'strands'},
   {key:'ds_vil_salt_shed',v:0,near:'strand'},{key:'ds_vil_salt_shed',v:0,near:'strandn'},{key:'ds_vil_salt_shed',v:0,near:'strands'},
   {key:'ds_vil_shade_loggia',v:0,near:'strand'},{key:'ds_vil_saqiya_well',v:0,near:'lake'},{key:'ds_jabal_brazier',v:0,near:'lake'},
   /* Yuni's layer inside the Caravan Gate: the serais, the market hall, the baths, the bell tower, the smiths (repairs).
      Yuni's own serai (trade_caravanserai, 96 x 72 m) wants a terrace cut for it on this slope (5.9 m of fall under it):
      stage M2 levels one from the laid footprint; until then the caravans lie at the two old Dasri serais */
   {key:'ds_jabal_caravanserai',v:0,near:'serai'},{key:'trade_market_hall',v:0,near:'caravan'},{key:'civic_bathhouse',v:0,near:'yuni'},
   {key:'civic_bell_tower',v:0,near:'caravan'},{key:'trade_smithy',v:0,near:'caravan'},{key:'trade_smithy',v:0,near:'serai'},
   {key:'trade_tavern',v:0,near:'caravan'},{key:'trade_tavern',v:0,near:'yuni'},{key:'ds_jabal_caravanserai',v:0,near:'serai'},
   /* the Izani merchant houses: three houses' seats and their towers, the counting houses, the resin stores, the shrine */
   /* the tower and the shrine are the Vernacular's own since 2026-12-10 (PROPS-NEEDED #38, #39; kits/iziz-vernacular PLAN-DESERT.md D4):
      they were Yuni's rich_tower_house and civic_sankore_spire standing in */
   {key:'vern_shrine',v:0,near:'crown'},{key:'vern_house_rich_a',v:0,near:'crown'},{key:'vern_merchant_tower',v:0,near:'crown'},
   {key:'vern_house_rich_b',v:0,near:'izani'},{key:'vern_merchant_tower',v:0,near:'izani'},{key:'vern_house_rich_a',v:0,near:'izgate'},
   {key:'vern_merchant_tower',v:0,near:'izgate'},{key:'vern_customs_house',v:0,near:'izgate'},{key:'vern_scribe',v:0,near:'izani'},
   {key:'vern_scribe',v:0,near:'crown'},{key:'vern_warehouse',v:0,near:'izgate'},{key:'vern_warehouse',v:0,near:'izgate'},
   {key:'vern_warehouse',v:0,near:'izani'},{key:'vern_market',v:0,near:'izani'},{key:'vern_watch_house',v:0,near:'izgate'},
   {key:'vern_apothecary',v:0,near:'izani'},
   /* the gardens: the wells that water them, the date stores */
   {key:'ds_vil_saqiya_well',v:0,near:'gardenw'},{key:'ds_vil_saqiya_well',v:0,near:'gardene'},{key:'ds_vil_granary',v:0,near:'gardenw'},
   {key:'ds_vil_granary',v:0,near:'gardene'},{key:'ds_vil_shade_loggia',v:0,near:'gardene'}],
  civicSpacing:26,civicJitter:10,
  voidMax:30,voidIters:14,voidBatch:8,sideSpacing:34,sideMax:150,alleyFrac:.22,blindMax:60,interiorDepth:8,interiorRounds:2,
  avenueSnap:28,ringGap:6,verge:4,reach:760,centre:[0,0],mapHalf:820,
  plazaArt:{rich:[],middle:[],poor:[],commerce:[]}});
 const hypot=Math.hypot;
 /* the wall's point at angle a: the MIDDLE of the run there (a gate stands in one run, never on the joint of two) */
 const onWall=a=>{let best=null,bd=1e9;
  for(let i=0;i<ZONE.length;i++){const p=ZONE[i],q=ZONE[(i+1)%ZONE.length],m=[(p[0]+q[0])/2,(p[1]+q[1])/2],pa=Math.atan2(m[1]-CENTRE[1],m[0]-CENTRE[0]),
   d=Math.abs(Math.atan2(Math.sin(pa-a),Math.cos(pa-a)));if(d<bd){bd=d;best=m;}}return best;};
 const openAt=a=>Math.abs(Math.atan2(Math.sin(a-Math.PI),Math.cos(a-Math.PI)))<OPEN;
 /* ry is a rotation about +y as three.js and Godot take it (core/city 52-city-host-buildings.js): local x (the frontage, w) to
    (cos, -sin), local z (toward the street, d) to (sin, cos); the box's corners and a separating-axis test (Esper's) */
 const cornersOf=r=>{const c=Math.cos(r.ry),s=Math.sin(r.ry),hw=r.w/2,hd=r.d/2;return [[-hw,-hd],[hw,-hd],[hw,hd],[-hw,hd]].map(([u,v])=>[r.x+u*c+v*s,r.z-u*s+v*c]);};
 const crosses=(A,B,slack)=>{const ax=P=>[0,1].map(i=>{const dx=P[i+1][0]-P[i][0],dz=P[i+1][1]-P[i][1],l=hypot(dx,dz)||1;return [-dz/l,dx/l];});
  for(const a of ax(A).concat(ax(B))){const pa=A.map(p=>p[0]*a[0]+p[1]*a[1]),pb=B.map(p=>p[0]*a[0]+p[1]*a[1]);if(Math.max(...pa)<Math.min(...pb)+slack||Math.max(...pb)<Math.min(...pa)+slack)return false;}return true;};
 /* an integer hash in [0, 1) (no Math.sin hashes: CLAUDE.md) */
 const hj=(i,k,s)=>{let h=(i*73856093^k*19349663^s*83492791)>>>0;h=Math.imul(h^(h>>>13),1274126177)>>>0;return ((h^(h>>>16))&0xffff)/65535;};
 const segD=(x,z,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],l2=dx*dx+dz*dz||1e-9,t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/l2));return hypot(x-a[0]-t*dx,z-a[1]-t*dz);};
 /* THE WALLED GARDENS' PLOTS: 24 x 18 m beds in blocks of three by two, a garden lane 8 m wide between the blocks, over the
    gardens' quarter south of the keepers' row. Laid BEFORE the streets (stamped on the raster, so no street or house is put
    on a plot) and kept where they stand inside the wall */
 const FW=24,FD=18,GX0=-326,GZ0=PLOTS_Z+6;
 const inZone=(x,z)=>{let c=false;for(let i=0,j=ZONE.length-1;i<ZONE.length;j=i++){const a=ZONE[i],b=ZONE[j];if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;};
 const plotGrid=()=>{const out=[];
  for(let j=0;j<16;j++)for(let i=0;i<27;i++){const x=GX0+FW/2+i*(FW+1.6)+Math.floor(i/3)*8,z=GZ0+FD/2+j*(FD+1.6)+Math.floor(j/2)*8;
   if(quarter(x,z)!=='gardens'||quarter(x+FW/2+2,z)!=='gardens'||quarter(x-FW/2-2,z)!=='gardens')continue;
   const f={i,j,x,z,ry:0,w:FW,d:FD};
   /* inside the wall and off its walk (each corner pushed 14 m out from the centre must still be inside) */
   if(!cornersOf(f).every(p=>{const dx=p[0]-CENTRE[0],dz=p[1]-CENTRE[1],l=hypot(dx,dz)||1;return inZone(p[0]+dx/l*14,p[1]+dz/l*14);}))continue;
   out.push(f);}
  return out;};
 function make(o){
  const toL=(x,z)=>[x-CENTRE[0],z-CENTRE[1]],toW=(u,v)=>[u+CENTRE[0],v+CENTRE[1]];
  const groundL=(u,v)=>o.ground(u+CENTRE[0],v+CENTRE[1]);
  const zoneL=ZONE.map(p=>toL(p[0],p[1]));
  const gates=GATES.map(g=>{const w=onWall(g.ang);return Object.assign({},g,{x:w[0],z:w[1]});});
  const strand=onWall(Math.PI),plots=plotGrid();
  const gateL=g=>toL(g.x,g.z);
  /* the avenues: the souq to each gate and down to the strand, bent a little (two interior points) */
  const avenue=p=>{const k1=[p[0]*.35+p[1]*.07,p[1]*.35-p[0]*.07],k2=[p[0]*.7-p[1]*.05,p[1]*.7+p[0]*.05];return [[0,0],k1,k2,[p[0]*1.015,p[1]*1.015]];};
  const steps=[
   {name:'the site and its ground',run(){const R=SL.R=new Raster(TUNE.rasterHalf,TUNE.cell);R.occ.fill(OCC.OUT);
    PLAN.site=[{id:0,name:'Mantis inside the wall',role:'zone',poly:zoneL}];PLAN.zone=zoneL;
    const land=KCITY.site.zoneRaster(R,zoneL,{dry:-1e9,maxSlope:TUNE.maxSlope,h:groundL});
    /* the souq square kept open */
    const sq=[];for(let i=0;i<24;i++){const a=i/24*2*Math.PI;sq.push([38*Math.cos(a),28*Math.sin(a)]);}R.stampPoly(sq,OCC.HARD,-1);
    /* a 9 m strip inside the wall: the wall walk and its stairs */
    const inner=zoneL.map(p=>{const l=hypot(p[0],p[1]);return [p[0]*(l-9)/l,p[1]*(l-9)/l];});
    for(let i=0;i<zoneL.length;i++){const a=zoneL[i],b=zoneL[(i+1)%zoneL.length],c=inner[(i+1)%zoneL.length],d=inner[i];R.stampPoly([a,b,c,d],OCC.HARD,-1);}
    /* the gardens' plots and the lanes between them: held open */
    for(const f of plots){const hw=f.w/2+4.2,hd=f.d/2+4.2,c=toL(f.x,f.z);R.stampPoly([[c[0]-hw,c[1]-hd],[c[0]+hw,c[1]-hd],[c[0]+hw,c[1]+hd],[c[0]-hw,c[1]+hd]],OCC.HARD,-1);}
    SL.minSpacing=KCITY.site.minSpacing();SL.note(0,'the egg inside the wall, '+land+' cells');}},
   {name:'landmarks',run(){SL.note(1,'the souq square at the centre');}},
   {name:'districts',run(){SL.note(2,'the quarters are by place (MN_TOWN.quarter), each with its own class tables');}},
   {name:'avenues',run(){for(const g of gates)SL.addWay('avenue',avenue(gateL(g)),3,{tag:g.name});
    SL.addWay('avenue',avenue(toL(strand[0],strand[1])),3,{tag:'the Lake Street'});SL.note(3,'four avenues: three gates and the strand');}},
   {name:'highways',run(){SL.note(4,'the roads begin at the gates (ground.json tracks)');}},
   {name:'the wall and its gates',run(){PLAN.gates=gates.map(g=>({id:g.id,x:gateL(g)[0],z:gateL(g)[1]}));SL.note(5,'the wall is records (MN_TOWN.wall), open to the lake');}}
  ].concat(KCITY.defaultSteps().slice(6).filter(st=>(o.skip||SKIP).indexOf(st.name)<0));
  const at=(x,z)=>toL(x,z);
  const gC=gates[0],gI=gates[1];
  const P={souq:[0,0],oldwest:at(-190,10),oldnorth:at(40,-190),strand:at(-545,50),strandn:at(-500,-110),strands:at(-500,230),lake:at(-420,60),
   serai:at(gC.x-120,gC.z+10),caravan:at(gC.x-60,gC.z+5),yuni:at(520,-110),crown:at(600,250),izani:at(470,170),izgate:at(gI.x-30,gI.z-70),
   gardenw:at(-170,330),gardene:at(180,360)};
  const qOf=p=>{const w=toW(p[0],p[1]);return quarter(w[0],w[1]);};
  const WBASE={lake:.2,old:.44,gardens:.34,yuni:.6,izani:.8};
  const wealth=p=>clamp(WBASE[qOf(p)]+.12*slFbm(p[0]/70+3,p[1]/70-1,2)-.06,0,1);
  const draw=(rs,W)=>{let t=0;for(const k in W)t+=W[k];let x=rs.rnd()*t;for(const k in W){x-=W[k];if(x<=0)return k;}return Object.keys(W)[0];};
  const chooser=kind=>(p,rs)=>{const q=qOf(p),W=wealth(p);let cls;
   if(kind==='avenue')cls=W>.7?draw(rs,{rich:.5,manor:.2,middle:.15,shop:.15}):W>.42?draw(rs,{rich:.25,middle:.45,shop:.24,tavern:.06}):draw(rs,{middle:.5,poor:.3,shop:.2});
   else if(kind==='main')cls=W>.7?draw(rs,{rich:.42,manor:.1,middle:.34,shop:.1,tavern:.04}):W>.42?draw(rs,{rich:.12,middle:.5,poor:.2,shop:.12,tavern:.03,industrial:.03}):
    draw(rs,{middle:.3,poor:.52,shop:.08,industrial:.1});
   else if(kind==='side')cls=W>.7?draw(rs,{rich:.3,middle:.55,poor:.1,shop:.05}):W>.42?draw(rs,{middle:.48,poor:.42,shop:.05,industrial:.05}):draw(rs,{middle:.22,poor:.68,industrial:.1});
   else cls=W>.6?draw(rs,{middle:.6,poor:.3,industrial:.1}):draw(rs,{poor:.7,middle:.18,industrial:.12});
   return q+'.'+cls;};
  const rules={wealth,choosers:{avenue:chooser('avenue'),main:chooser('main'),side:chooser('side'),alley:chooser('alley')},
      vacant:(p,rs)=>{const q=qOf(p),V=o.vacant||{};return rs.chance(V[q]!=null?V[q]:VACANT[q]);},
   near:Object.fromEntries(Object.entries(P).map(([k,q])=>[k,c=>hypot(c.p[0]-q[0],c.p[1]-q[1])]))};
  const Ci=KCITY.create({name:'mantis',tune:tune(),seed:o.seed==null?20261201:o.seed,rand:'krand',index:{order:'insertion'},
   ground:{h:groundL},kit:{dims:o.dims},rules,steps});
  Ci.run();
  const PL=Ci.plan;
  const all=PL.lots.filter(L=>L.died==null&&L.bo&&L.key).map((L,n)=>{const w=toW(L.x,L.z);
   return {id:'mn.lot.'+n,key:L.key,v:L.v|0,cls:L.cls,civic:!!L.civic,x:w[0],z:w[1],y:groundL(L.x,L.z),ry:L.ry,w:L.w,d:L.d,h:L.h,
    people:PEOPLE[L.key]==null?8:PEOPLE[L.key],
    /* a house belongs to the quarter whose fabric it is (its class's: a frontage on the border is one quarter's or the other's);
       a civic building to the quarter it stands in */
    district:String(L.cls).indexOf('.')>0?String(L.cls).split('.')[0]:quarter(w[0],w[1])};});
  /* keep each lot unless it crosses one kept before it (civic lots first: core/city placed them first) */
  const lots=[],dropped=[],kc=[];
  for(const r of all){const C=cornersOf(r);let hit=null;for(let i=0;i<lots.length;i++)if(hypot(lots[i].x-r.x,lots[i].z-r.z)<(r.w+r.d+lots[i].w+lots[i].d)/2&&crosses(C,kc[i],.25)){hit=lots[i].id;break;}
   if(hit)dropped.push({id:r.id,key:r.key,why:'crosses '+hit});else{lots.push(r);kc.push(C);}}
  /* and unless a corner of it stands in a street (core/city lets a lot on a bend reach a hand into the way) */
  const ways=PL.ways.filter(w=>w.died==null).map(w=>({id:'mn.way.'+w.id,cls:w.cls,w:w.w,tag:w.tag||'',pts:w.pts.map(p=>toW(p[0],p[1]))}));
  for(let i=lots.length-1;i>=0;i--){const r=lots[i],C=kc[i].concat([[r.x,r.z]]),R=hypot(r.w,r.d)/2;let hit=null;
   for(const w of ways){for(let k=1;k<w.pts.length&&!hit;k++){const a=w.pts[k-1],b=w.pts[k];if(segD(r.x,r.z,a,b)>R+w.w/2)continue;
     if(C.some(p=>segD(p[0],p[1],a,b)<w.w/2-.3))hit=w.id;}if(hit)break;}
   if(hit){dropped.push({id:r.id,key:r.key,why:'stands in '+hit});lots.splice(i,1);kc.splice(i,1);}}
  /* the roles the sim reads (stage M3) */
  const ROLE={ds_jabal_spice_khan:'resin-khan',ds_jabal_caravanserai:'serai',vern_fish_landing:'fish-landing',vern_boatyard:'boatyard',
   ds_vil_salt_shed:'drying-shed',trade_market_hall:'market',vern_market:'market',vern_shrine:'shrine',vern_merchant_tower:'merchant-tower',
   vern_customs_house:'counting-house',vern_scribe:'counting-house',vern_warehouse:'resin-store',ds_vil_saqiya_well:'well',ds_vil_granary:'store',
   ds_jabal_hammam_cistern:'cistern',ds_jabal_call_tower:'call-tower',civic_bell_tower:'bell',civic_bathhouse:'baths',ds_jabal_weaver_dyer:'cloth',
   trade_smithy:'repairs',ds_jabal_salt_warehouse:'salt-store',vern_watch_house:'watch'};
  for(const L of lots){const r=ROLE[L.key];if(r&&(L.civic||r==='cloth'||r==='repairs'))L.role=r;}
  /* the houses' seats: the three rich houses the civic list placed are the three Izani houses'. The first is the Resinmongers',
     the NEW Izani merchant group whose major holding is Resinmonger Estates (the owner, 2026-11-30; BOWL_TUNE.factions
     mantishouses.houses); the other two names are tools/names/izani.py's */
  const HOUSES=['Resinmongers','Saltroda','Istberar'];
  /* the Resinmongers' is the seat in the merchant quarter nearest the Izani Gate, where their factor's lane comes in */
  lots.filter(L=>L.civic&&(L.key==='vern_house_rich_a'||L.key==='vern_house_rich_b'))
   .sort((a,b)=>(a.district==='izani'?0:1)-(b.district==='izani'?0:1)||hypot(a.x-gI.x,a.z-gI.z)-hypot(b.x-gI.x,b.z-gI.z)||(a.id<b.id?-1:1))
   .forEach((L,i)=>{L.role='house-seat';L.house=HOUSES[i%HOUSES.length];});
  /* the wall: the zone's ring in runs, none where it faces the lake; from each end of the gap a wing runs due west down to the
     water (ground.json lake.shore_x), so the lake is the wall there */
  const wall=[];
  for(let i=0;i<ZONE.length;i++){const a=ZONE[i],b=ZONE[(i+1)%ZONE.length],mid=[(a[0]+b[0])/2,(a[1]+b[1])/2],am=Math.atan2(mid[1]-CENTRE[1],mid[0]-CENTRE[0]);
   if(openAt(am))continue;
   const gate=gates.find(g=>hypot(g.x-mid[0],g.z-mid[1])<2);
   wall.push({id:'mn.wall.'+i,a:a.slice(),b:b.slice(),built:true,gate:gate?gate.id:null,ya:o.ground(a[0],a[1]),yb:o.ground(b[0],b[1])});}
  const idx=wall.map(w=>+w.id.slice(8)),ends=[];
  for(const w of wall){const i=+w.id.slice(8);if(idx.indexOf((i+1)%NZ)<0)ends.push({p:w.b,k:'s'});if(idx.indexOf((i+NZ-1)%NZ)<0)ends.push({p:w.a,k:'n'});}
  const shoreAt=z=>{let x=-400;while(x>-2300&&o.ground(x,z)>o.meta.lake.level_m+.6)x-=4;return x;};
  for(const e of ends){const sx=shoreAt(e.p[1])-6,n=Math.max(1,Math.round((e.p[0]-sx)/16));
   for(let k=0;k<n;k++){const a=[e.p[0]+(sx-e.p[0])*k/n,e.p[1]],b=[e.p[0]+(sx-e.p[0])*(k+1)/n,e.p[1]];
    wall.push({id:'mn.wall.wing.'+e.k+'.'+k,a:e.k==='s'?a:b,b:e.k==='s'?b:a,built:true,gate:null,wing:true,ya:o.ground(a[0],a[1]),yb:o.ground(b[0],b[1])});}}
  const towers=ZONE.map((p,i)=>({p,i})).filter(t=>t.i%8===4&&!openAt(Math.atan2(t.p[1]-CENTRE[1],t.p[0]-CENTRE[0]))).map((t,i)=>({id:'mn.tower.'+i,x:t.p[0],z:t.p[1],y:o.ground(t.p[0],t.p[1]),built:true}));
  /* THE WALLED GARDENS: the plots in the gardens' quarter, on a grid turned to the slope, wherever no lot and no way stands:
     date groves in rows, fig gardens, kitchen beds (the blueprint's dates and figs; the tune's 900 t and 400 t a year) */
  const fields=[];let fi=0;
  /* every way's line sampled each 2 m, with its half width: a plot stands clear of all of them (an avenue crosses the gardens) */
  const wsamp=[];for(const w of ways)for(let k=1;k<w.pts.length;k++){const a=w.pts[k-1],b=w.pts[k],n=Math.max(1,Math.ceil(hypot(b[0]-a[0],b[1]-a[1])/2));
   for(let t=0;t<=n;t++)if(a[1]+(b[1]-a[1])*t/n>PLOTS_Z-20)wsamp.push([a[0]+(b[0]-a[0])*t/n,a[1]+(b[1]-a[1])*t/n,w.w/2+.8]);}
  for(const f of plots){const C=cornersOf(f);
   if(wsamp.some(q=>Math.abs(q[0]-f.x)<FW/2+q[2]&&Math.abs(q[1]-f.z)<FD/2+q[2]))continue;
   if(lots.some((L,k)=>hypot(L.x-f.x,L.z-f.z)<(L.w+L.d+FW+FD)/2&&crosses(C,kc[k],-1.2)))continue;
   const u=hj(Math.floor(f.i/3),Math.floor(f.j/2),11),crop=u<.56?'dates':u<.9?'figs':'kitchen';
   fields.push({id:'mn.field.'+(fi++),x:f.x,z:f.z,y:o.ground(f.x,f.z),ry:0,w:FW,d:FD,crop,burnt:false});}
  /* the garden lanes: the 8 m gaps between the blocks, as ways (drawn as paths; no houses front them) */
  {const xs=[...new Set(fields.map(f=>f.x))].sort((a,b)=>a-b),zs=[...new Set(fields.map(f=>f.z))].sort((a,b)=>a-b);let li=0;
   for(let k=1;k<zs.length;k++)if(zs[k]-zs[k-1]>FD+5){const z=(zs[k]+zs[k-1])/2,row=fields.filter(f=>f.z===zs[k]||f.z===zs[k-1]).map(f=>f.x);
    if(row.length>1)ways.push({id:'mn.way.garden.z'+(li++),cls:'lane',w:3.5,tag:'garden lane',pts:[[Math.min(...row)-FW/2,z],[Math.max(...row)+FW/2,z]]});}
   for(let k=1;k<xs.length;k++)if(xs[k]-xs[k-1]>FW+5){const x=(xs[k]+xs[k-1])/2,col=fields.filter(f=>f.x===xs[k]||f.x===xs[k-1]).map(f=>f.z);
    if(col.length>1)ways.push({id:'mn.way.garden.x'+(li++),cls:'lane',w:3.5,tag:'garden lane',pts:[[x,Math.min(...col)-FD/2],[x,Math.max(...col)+FD/2]]});}}
  /* outside the wall: the strand's boats and drying frames, the shrimp ponds north on the shore, the woodland on the south and
     south-east slopes (the frankincense, dragon's-blood and fig woodland: the flora's rule in Godot reads these patches) */
  const M=o.meta,lvl=M.lake.level_m,extras=[];
  for(let k=0;k<14;k++){const z=strand[1]-190+k*28+10*hj(k,0,21),x=shoreAt(z)+7+5*hj(k,1,22);
   extras.push({id:'mn.boat.'+k,kind:'boat',x,z,ry:Math.PI/2+.5*(hj(k,2,23)-.5),len:6.5+2.5*hj(k,3,24)});}
  for(let k=0;k<10;k++){const z=strand[1]-170+k*36+8*hj(k,4,25),x=shoreAt(z)+30+12*hj(k,5,26);
   extras.push({id:'mn.frame.'+k,kind:'drying-frame',x,z,ry:.3*(hj(k,6,27)-.5),w:9,h:2.2});}
  for(let k=0;k<6;k++){const z=-560-k*46,x=shoreAt(z)+26;extras.push({id:'mn.pond.'+k,kind:'shrimp-pond',x,z,ry:0,w:34,d:38,level:lvl+.35});}
  for(const e of extras)e.y=o.ground(e.x,e.z);
  const woodland=[
   {id:'mn.wood.south',x:150,z:1250,rx:1500,rz:560,per_ha:10,mix:{frankincense:.34,dragons_blood:.26,mantis_fig:.08,monsoon_canopy:.14,cucumber_tree:.1,monsoon_palm:.08}},
   {id:'mn.wood.southeast',x:1500,z:900,rx:900,rz:900,per_ha:8,mix:{frankincense:.42,dragons_blood:.3,cucumber_tree:.16,savanna_acacia:.12}},
   {id:'mn.wood.north',x:300,z:-900,rx:1300,rz:480,per_ha:5,mix:{savanna_acacia:.4,monsoon_canopy:.2,monsoon_palm:.2,fever_tree:.2}},
   {id:'mn.wood.shore',x:-700,z:900,rx:260,rz:900,per_ha:9,mix:{monsoon_palm:.5,mantis_fig:.2,monsoon_canopy:.3}}];
  const census={buildings:lots.length,people:0,byKey:{},byDistrict:{},byKit:{}};
  for(const L of lots){census.people+=L.people;census.byKey[L.key]=(census.byKey[L.key]||0)+1;census.byDistrict[L.district]=(census.byDistrict[L.district]||0)+L.people;}
  census.want=WANT;
  return {lots,ways,wall,towers,gates:gates.map(g=>({id:g.id,name:g.name,x:g.x,z:g.z,y:o.ground(g.x,g.z),to:g.to,role:g.role,port:g.port||null})),
   strand:{id:'mn.strand',name:'the strand',x:strand[0],z:strand[1],y:o.ground(strand[0],strand[1])},
   fields,extras,woodland,census,dropped,notes:PL.notes||[],centre:CENTRE,zone:ZONE,houses:HOUSES};
 }
 return {make,PEOPLE,ZONE,GATES,CENTRE,quarter,QUARTERS,WANT,VACANT,cornersOf,crosses};
})();
