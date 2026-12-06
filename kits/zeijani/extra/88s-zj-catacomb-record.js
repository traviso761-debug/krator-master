/* ================================================================= ZEIJANI: procedural catacombs, the record (88s)
   [G data]: pure data records and validation functions; no three.js, no DOM, no || numeric defaults.
   Generates rock-safe KCAVERN void plans + KratorInteriors ossuary/chapel/Keeper rooms + loculi bone-wall & mummy-shelf
   records + deterministic walkable routes across 4 canonical Zeijani funerary topologies:
     1. 'cross_loculi'     (minor: portal -> descending stair -> domed mortuary chapel -> 2-3 bone-lined loculi wings + Keeper cell)
     2. 'herringbone_crypt'(hall: descending gallery with 2-3 paired loculi bone-bays, Keeper vigil cell & rear ancestral rotunda)
     3. 'guanche_lava_tube'(hall, basalt: Raufarholshellir basalt lava tube with flow ledges, Guanche mummy shelves & crimson apse)
     4. 'tiered_hypogeum'  (hypogeum, rich: monumental 2-level underground necropolis with pillared chapel & deep clan vaults) */
const ZJCATA=(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const{u,pickW,rng,irng,r2,r3}=KMH;

 const TOPOLOGIES=['cross_loculi','herringbone_crypt','guanche_lava_tube','tiered_hypogeum'];
 const TIERS=['minor','hall','hypogeum'];
 const TIER_TO_WEALTH={minor:'poor',hall:'middle',hypogeum:'rich',poor:'poor',middle:'middle',rich:'rich'};
 const WEALTH_TO_TIER={poor:'minor',middle:'hall',rich:'hypogeum',minor:'minor',hall:'hall',hypogeum:'hypogeum'};

 function rrect(x0,x1,z0,z1){
  return[[r3(x0),r3(z0)],[r3(x1),r3(z0)],[r3(x1),r3(z1)],[r3(x0),r3(z1)]];
 }
 function deePoly(rad,chord,n,cx,cz){
  const x0=cx==null?0:cx,z0=cz==null?0:cz;
  const zc=-Math.sqrt(Math.max(0,rad*rad-chord*chord*.25));
  const a0=Math.atan2(zc,chord*.5),a1=Math.atan2(zc,-chord*.5)+Math.PI*2,out=[];
  for(let i=0;i<=n;i++){
   const a=a0+(a1-a0)*i/n;
   out.push([r3(x0+Math.cos(a)*rad),r3(z0+Math.sin(a)*rad)]);
  }
  return out;
 }
 function fx(id,kind,x,z,w,d,o){
  return Object.assign({id,kind,x:r3(x),z:r3(z),ry:0,w:r3(w),d:r3(d),reach:false},o||{});
 }

 function normTier(t){
  if(t==null)return'hall';
  const s=String(t).toLowerCase();
  return WEALTH_TO_TIER[s]!=null?WEALTH_TO_TIER[s]:'hall';
 }

 function pickTopology(seed,tier,forced){
  if(forced!=null&&TOPOLOGIES.indexOf(String(forced))>=0)return String(forced);
  if(tier==='minor')return'cross_loculi';
  if(tier==='hypogeum')return'tiered_hypogeum';
  return pickW(seed,'cataTopo',[['herringbone_crypt',5],['guanche_lava_tube',5]]);
 }

 /* Build a catacomb record C */
 function catacomb(o){
  const opt=o||{};
  const seed=(opt.seed==null?5821:opt.seed)>>>0;
  const tier0=normTier(opt.tier!=null?opt.tier:opt.wealth);
  const topology=pickTopology(seed,tier0,opt.topology);
  const tier=topology==='cross_loculi'?'minor':(topology==='tiered_hypogeum'?'hypogeum':'hall');
  const wealth=TIER_TO_WEALTH[tier];
  const wNum=tier==='minor'?.30:(tier==='hall'?.55:.88);
  const id=opt.id==null?('zjcata-'+seed):String(opt.id);
  const chir=u(seed,'chir',4)<.5?-1:1;

  const rooms=[],voids=[],loculiWalls=[],mummyShelves=[],altars=[],friezes=[],lamps=[],roomBounds=[];
  let rock='tuff',finish='hewn',mass=null,portal=null,levels=[],route=[];

  /* ======================== 1. CROSS LOCULI (minor) ======================== */
  if(topology==='cross_loculi'){
   rock='tuff';
   finish='hewn';
   const Y1=u(seed,'y1',2)<.5?-4.0:-4.5;
   const wings=opt.wings!=null?(opt.wings===3?3:2):(u(seed,'wings',3)<.45?3:2);
   const chapelKind=u(seed,'ck',5)<.35?'kiva':'shrine';
   const portalStyle=u(seed,'pst',6)<.55?'arch':'stepped';
   const massBackZ=wings===3?-26.6:-22.4;
   const massH=r2(rng(seed,'mh',6.4,7.2));
   mass={x0:-16.2,x1:16.2,z0:massBackZ,z1:0,y0:-.5,y1:massH,cap:1.0};
   portal={style:portalStyle,w:1.52,h:2.55,frieze:'patSkel',pigment:pickW(seed,'pig',[['cinnabar',4],['ochre',3],['alecap',3]])};
   levels=[Y1];

   voids.push(
    {kind:'mass',id:'rock',poly:rrect(mass.x0,mass.x1,mass.z0,mass.z1),y0:mass.y0,y1:mass.y1,cap:mass.cap,rock,finish:'raw'},
    {kind:'door',id:'portal',c:[0,0],y:0,r:1.8,h:3.0},
    {kind:'stair',id:'way-in',a:[0,0,1.2],b:[0,0,-2.0],w:1.6,h:2.6},
    {kind:'stair',id:'descent',joins:['chapel'],a:[0,0,-1.8],b:[0,Y1,-9.6],w:1.6,h:2.5},
    {kind:'stair',id:'west',joins:['chapel','ossW'],a:[-2.4,Y1,-12.0],b:[-10.8,Y1,-12.0],w:1.6,h:2.3},
    {kind:'stair',id:'east',joins:['chapel','ossE'],a:[2.4,Y1,-12.0],b:[10.8,Y1,-12.0],w:1.6,h:2.3}
   );

   const chapDoors=[{at:[0,-9.0],w:1.6,swing:'none'},{at:[-3.0,-12.0],w:1.6,swing:'none'},{at:[3.0,-12.0],w:1.6,swing:'none'}];
   if(wings===3)chapDoors.push({at:[0,-15.0],w:1.5,swing:'none'});
   const chapPoly=wings===3?rrect(-3.0,3.0,-15.0,-9.0):deePoly(3.0,2.6,16,0,-12.0);
   const chapH=Y1>-4.2?2.45:2.65,chapRise=Y1>-4.2?.60:.75;
   rooms.push({
    id:'chapel',kind:chapelKind,carved:true,poly:chapPoly,round:wings===3?.55:0,
    y:Y1,h:chapH,ceil:'dome',rise:chapRise,finish:'plaster',rock,doors:chapDoors
   });
   roomBounds.push({id:'chapel',y:Y1,h:chapH,rise:chapRise,bounds:[-3.0,3.0,-15.0,-9.0]});

   if(wings===2){
    altars.push({x:0,y:Y1,z:-14.0,ry:0,w:1.3,d:.7});
    friezes.push({mk:'patSkel',x:0,y:r2(Y1+1.45),z:-14.56,ry:0,w:2.2,h:.8});
   }else{
    altars.push({x:r2(-chir*1.85),y:Y1,z:-14.1,ry:0,w:1.1,d:.65});
    friezes.push({mk:'patSkel',x:r2(-chir*1.85),y:r2(Y1+1.45),z:-14.88,ry:0,w:1.7,h:.75});
    voids.push({kind:'stair',id:'north',joins:['chapel','ossN'],a:[0,Y1,-14.4],b:[0,Y1,-19.8],w:1.5,h:2.3});
    rooms.push({
     id:'ossN',kind:'ossuary',carved:true,poly:rrect(-2.5,2.5,-23.6,-19.2),round:.5,
     y:Y1,h:2.5,ceil:'vault',rise:.5,finish:'hewn',rock,doors:[{at:[0,-19.2],w:1.5,swing:'none'}]
    });
    roomBounds.push({id:'ossN',y:Y1,h:2.5,rise:.5,bounds:[-2.5,2.5,-23.6,-19.2]});
    loculiWalls.push(
     {x0:-.72,z0:-15.3,x1:-.72,z1:-18.9,y:Y1,h:1.85,tiers:3},
     {x0:.72,z0:-15.3,x1:.72,z1:-18.9,y:Y1,h:1.85,tiers:3}
    );
   }

   rooms.push(
    {id:'ossW',kind:'ossuary',carved:true,poly:rrect(-14.2,-10.2,-14.5,-9.5),round:.5,
     y:Y1,h:2.5,ceil:'vault',rise:.5,finish:'hewn',rock,doors:[{at:[-10.2,-12.0],w:1.6,swing:'none'}]},
    {id:'ossE',kind:'ossuary',carved:true,poly:rrect(10.2,14.2,-14.5,-9.5),round:.5,
     y:Y1,h:2.5,ceil:'vault',rise:.5,finish:'hewn',rock,doors:[{at:[10.2,-12.0],w:1.6,swing:'none'}]}
   );
   roomBounds.push(
    {id:'ossW',y:Y1,h:2.5,rise:.5,bounds:[-14.2,-10.2,-14.5,-9.5]},
    {id:'ossE',y:Y1,h:2.5,rise:.5,bounds:[10.2,14.2,-14.5,-9.5]}
   );

   /* Keeper's cell off chir side corridor at kx = chir * 6.4 */
   const kx=r2(chir*6.4);
   rooms.push({
    id:'keeper',kind:'cell',carved:true,poly:rrect(kx-2.0,kx+2.0,-19.2,-15.4),round:.4,
    y:Y1,h:2.3,ceil:'vault',rise:.45,finish:'hewn',rock,doors:[{at:[kx,-15.4],w:1.3,swing:'none'}],
    fixtures:[
     fx('bed','bedshelf',kx+chir*1.50,-17.3,.80,1.90,{bed:1,h:.45}),
     fx('hearth','hearth',kx-chir*.90,-18.85,.70,.50,{h:.90})
    ]
   });
   roomBounds.push({id:'keeper',y:Y1,h:2.3,rise:.45,bounds:[kx-2.0,kx+2.0,-19.2,-15.4]});
   voids.push({kind:'stair',id:'keeper-door',joins:[chir<0?'west':'east','keeper'],a:[kx,Y1,-12.0],b:[kx,Y1,-16.0],w:1.3,h:2.1});

   /* Tiered bone-sheet loculi along west & east corridors, stopping cleanly either side of Keeper's doorway */
   loculiWalls.push(
    {x0:-9.9,z0:-11.24,x1:-3.3,z1:-11.24,y:Y1,h:1.88,tiers:3},
    {x0:3.3,z0:-11.24,x1:9.9,z1:-11.24,y:Y1,h:1.88,tiers:3}
   );
   if(chir<0){
    loculiWalls.push(
     {x0:-5.45,z0:-12.76,x1:-3.3,z1:-12.76,y:Y1,h:1.88,tiers:3},
     {x0:-9.9,z0:-12.76,x1:-7.35,z1:-12.76,y:Y1,h:1.88,tiers:3},
     {x0:3.3,z0:-12.76,x1:9.9,z1:-12.76,y:Y1,h:1.88,tiers:3}
    );
   }else{
    loculiWalls.push(
     {x0:-9.9,z0:-12.76,x1:-3.3,z1:-12.76,y:Y1,h:1.88,tiers:3},
     {x0:3.3,z0:-12.76,x1:5.45,z1:-12.76,y:Y1,h:1.88,tiers:3},
     {x0:7.35,z0:-12.76,x1:9.9,z1:-12.76,y:Y1,h:1.88,tiers:3}
    );
   }
   mummyShelves.push(
    {x:-13.6,y:Y1,z:-12.0,ry:r3(Math.PI*.5),w:1.8,d:.65},
    {x:13.6,y:Y1,z:-12.0,ry:r3(-Math.PI*.5),w:1.8,d:.65}
   );
   lamps.push(
    {x:-1.7,y:1.4,z:.05,outdoor:true},
    {x:1.7,y:1.4,z:.05,outdoor:true},
    {x:-2.1,y:Y1,z:-10.2,outdoor:false},
    {x:2.1,y:Y1,z:-10.2,outdoor:false}
   );

   route=[
    ['portal',0,.5],['stair head',0,-2.0],['chapel',0,-12.0],
    ['keeper corridor',kx,-12.0],['keeper room',kx,-17.0],['back from keeper',kx,-12.0],
    ['chapel center',0,-12.0],
    ['west ossuary',-11.8,-12.0],['chapel from west',0,-12.0],
    ['east ossuary',11.8,-12.0],['chapel from east',0,-12.0]
   ];
   if(wings===3)route.push(['north ossuary',0,-21.2],['chapel from north',0,-12.0]);
   route.push(['up stair',0,-2.0],['out',0,2.0]);
  }

  /* ======================== 2. HERRINGBONE CRYPT (hall) ======================== */
  else if(topology==='herringbone_crypt'){
   rock='tuff';
   finish='plaster';
   const Y1=-4.5;
   const pairs=opt.pairs!=null?(opt.pairs===3?3:2):(u(seed,'pairs',3)<.5?2:3);
   const rotundaCz=pairs===3?-32.0:-27.4;
   const galEndZ=r2(rotundaCz+2.8);
   const massBackZ=r2(rotundaCz-5.6);
   const massH=r2(rng(seed,'mh',7.2,8.0));
   mass={x0:-15.5,x1:15.5,z0:massBackZ,z1:0,y0:-.5,y1:massH,cap:1.1};
   portal={style:'arch',w:1.68,h:2.75,frieze:'patSkel',pigment:pickW(seed,'pig',[['turquoise',4],['cinnabar',4],['alecap',3]])};
   levels=[Y1];

   voids.push(
    {kind:'mass',id:'rock',poly:rrect(mass.x0,mass.x1,mass.z0,mass.z1),y0:mass.y0,y1:mass.y1,cap:mass.cap,rock,finish:'raw'},
    {kind:'door',id:'portal',c:[0,0],y:0,r:1.9,h:3.1},
    {kind:'stair',id:'way-in',a:[0,0,1.2],b:[0,0,-2.0],w:1.8,h:2.7},
    {kind:'stair',id:'descent',joins:['chapel'],a:[0,0,-1.8],b:[0,Y1,-9.6],w:1.8,h:2.6},
    {kind:'stair',id:'gallery',joins:['chapel','rotunda'],a:[0,Y1,-13.2],b:[0,Y1,galEndZ],w:2.0,h:2.7}
   );

   rooms.push({
    id:'chapel',kind:'shrine',carved:true,poly:rrect(-3.2,3.2,-13.8,-9.0),round:.5,
    y:Y1,h:2.9,ceil:'vault',rise:.7,finish:'plaster',rock,
    doors:[{at:[0,-9.0],w:1.8,swing:'none'},{at:[0,-13.8],w:1.8,swing:'none'},{at:[chir*3.2,-11.4],w:1.1,swing:'none'}]
   });
   roomBounds.push({id:'chapel',y:Y1,h:2.9,rise:.7,bounds:[-3.2,3.2,-13.8,-9.0]});

   const kx0=chir>0?4.6:-8.6,kx1=chir>0?8.6:-4.6;
   rooms.push({
    id:'keeper',kind:'cell',carved:true,poly:rrect(kx0,kx1,-13.4,-9.4),round:.4,
    y:Y1,h:2.4,ceil:'vault',rise:.45,finish:'hewn',rock,doors:[{at:[chir>0?kx0:kx1,-11.4],w:1.1,swing:'none'}],
    fixtures:[
     fx('bed','bedshelf',chir>0?kx1-.45:kx0+.45,-11.4,.80,1.90,{bed:1,h:.45}),
     fx('hearth','hearth',(kx0+kx1)*.5,-13.05,.70,.50,{h:.90})
    ]
   });
   roomBounds.push({id:'keeper',y:Y1,h:2.4,rise:.45,bounds:[kx0,kx1,-13.4,-9.4]});
   voids.push({kind:'stair',id:'keeper-door',joins:['chapel','keeper'],a:[chir*2.6,Y1,-11.4],b:[chir*5.2,Y1,-11.4],w:1.1,h:2.1});

   route=[
    ['portal',0,.5],['stair head',0,-2.0],['vigil chapel',0,-11.4],
    ['keeper room',r2(chir*6.2),-11.4],['back to chapel',0,-11.4]
   ];

   for(let i=0;i<pairs;i++){
    const bz=r2(-16.8-i*4.6);
    for(const side of[-1,1]){
     const bid='oss'+i+(side<0?'W':'E');
     const bx0=side>0?4.4:-8.6,bx1=side>0?8.6:-4.4;
     rooms.push({
      id:bid,kind:'ossuary',carved:true,poly:rrect(bx0,bx1,bz-1.6,bz+1.6),round:.45,
      y:Y1,h:2.4,ceil:'vault',rise:.45,finish:'hewn',rock,doors:[{at:[side*4.4,bz],w:1.2,swing:'none'}]
     });
     roomBounds.push({id:bid,y:Y1,h:2.4,rise:.45,bounds:[bx0,bx1,bz-1.6,bz+1.6]});
     voids.push({kind:'stair',id:bid+'-pass',joins:['gallery',bid],a:[side*.4,Y1,bz],b:[side*5.0,Y1,bz],w:1.3,h:2.25});
     const lx0=side>0?1.25:-4.15,lx1=side>0?4.15:-1.25;
     loculiWalls.push(
      {x0:lx0,z0:r2(bz+.62),x1:lx1,z1:r2(bz+.62),y:Y1,h:1.82,tiers:3},
      {x0:lx0,z0:r2(bz-.62),x1:lx1,z1:r2(bz-.62),y:Y1,h:1.82,tiers:3}
     );
     mummyShelves.push({x:r2(side*8.0),y:Y1,z:bz,ry:r3(-side*Math.PI*.5),w:1.7,d:.62});
    }
    route.push(
     ['gallery bay '+i,0,bz],
     ['west bay '+i,-6.2,bz],['gallery from west '+i,0,bz],
     ['east bay '+i,6.2,bz],['gallery from east '+i,0,bz]
    );
   }

   rooms.push({
    id:'rotunda',kind:'ossuary',carved:true,poly:deePoly(3.4,2.8,16,0,rotundaCz),
    y:Y1,h:2.8,ceil:'dome',rise:.75,finish:'plaster',rock,doors:[{at:[0,r2(rotundaCz+3.4)],w:1.8,swing:'none'}]
   });
   roomBounds.push({id:'rotunda',y:Y1,h:2.8,rise:.75,bounds:[-3.4,3.4,r2(rotundaCz-3.0),r2(rotundaCz+3.4)]});
   altars.push({x:0,y:Y1,z:r2(rotundaCz-2.1),ry:0,w:1.4,d:.75});
   friezes.push({mk:'patSkel',x:0,y:r2(Y1+1.55),z:r2(rotundaCz-2.88),ry:0,w:2.4,h:.85});
   lamps.push(
    {x:-1.8,y:1.42,z:.05,outdoor:true},{x:1.8,y:1.42,z:.05,outdoor:true},
    {x:-2.0,y:Y1,z:r2(rotundaCz+1.4),outdoor:false},{x:2.0,y:Y1,z:r2(rotundaCz+1.4),outdoor:false}
   );
   route.push(['ancestral rotunda',0,rotundaCz],['back up gallery',0,-11.4],['up stair',0,-2.0],['out',0,2.0]);
  }

  /* ======================== 3. GUANCHE LAVA TUBE (hall, basalt) ======================== */
  else if(topology==='guanche_lava_tube'){
   rock='basalt';
   finish='raw';
   const Y1=-4.5;
   const massH=r2(rng(seed,'mh',7.2,8.2));
   mass={x0:-15.5,x1:15.5,z0:-33.6,z1:0,y0:-.5,y1:massH,cap:1.2};
   portal={style:'stepped',w:1.70,h:2.80,frieze:'patSkel',pigment:'oxideRed'};
   levels=[Y1];

   const bendX=r2(chir*.65);
   voids.push(
    {kind:'mass',id:'rock',poly:rrect(mass.x0,mass.x1,mass.z0,mass.z1),y0:mass.y0,y1:mass.y1,cap:mass.cap,rock:'basalt',finish:'raw'},
    {kind:'door',id:'portal',c:[0,0],y:0,r:1.9,h:3.1},
    {kind:'stair',id:'way-in',a:[0,0,1.2],b:[0,0,-2.0],w:1.8,h:2.7,rock:'basalt',finish:'hewn'},
    {kind:'stair',id:'descent',joins:['tube'],a:[0,0,-1.8],b:[0,Y1,-9.6],w:1.8,h:2.6,rock:'basalt',finish:'hewn'},
    {kind:'tube',id:'tube',joins:['descent','apse-door'],
     pts:[[0,Y1,-9.0],[bendX,Y1,-16.6],[0,Y1,-24.4]],
     w:5.4,h:3.5,spring:.45,ledge:{v:1.05,d:.65},blend:1.0,rock:'basalt',finish:'raw',walkW:3.0},
    {kind:'stair',id:'apse-door',joins:['tube','apse'],a:[0,Y1,-23.6],b:[0,Y1,-25.2],w:1.6,h:2.6,rock:'basalt',finish:'polished'}
   );

   /* Keeper's basalt vigil cell on chir side, ossuary vault on -chir side */
   const kx0=chir>0?4.4:-8.4,kx1=chir>0?8.4:-4.4;
   rooms.push({
    id:'keeper',kind:'cell',carved:true,poly:rrect(kx0,kx1,-18.6,-14.6),round:.4,
    y:Y1,h:2.4,ceil:'vault',rise:.45,finish:'hewn',rock:'basalt',doors:[{at:[chir*4.4,-16.6],w:1.1,swing:'none'}],
    fixtures:[
     fx('bed','bedshelf',chir>0?kx1-.45:kx0+.45,-16.6,.80,1.90,{bed:1,h:.45}),
     fx('hearth','hearth',(kx0+kx1)*.5,-18.25,.70,.50,{h:.90})
    ]
   });
   roomBounds.push({id:'keeper',y:Y1,h:2.4,rise:.45,bounds:[kx0,kx1,-18.6,-14.6]});
   voids.push({kind:'stair',id:'keeper-door',joins:['tube','keeper'],a:[bendX,Y1,-16.6],b:[chir*5.0,Y1,-16.6],w:1.1,h:2.2,rock:'basalt',finish:'hewn'});

   const ox0=-chir>0?4.4:-8.4,ox1=-chir>0?8.4:-4.4;
   rooms.push({
    id:'ossSide',kind:'ossuary',carved:true,poly:rrect(ox0,ox1,-18.8,-14.4),round:.45,
    y:Y1,h:2.5,ceil:'vault',rise:.5,finish:'hewn',rock:'basalt',doors:[{at:[-chir*4.4,-16.6],w:1.2,swing:'none'}]
   });
   roomBounds.push({id:'ossSide',y:Y1,h:2.5,rise:.5,bounds:[ox0,ox1,-18.8,-14.4]});
   voids.push({kind:'stair',id:'ossSide-door',joins:['tube','ossSide'],a:[bendX,Y1,-16.6],b:[-chir*5.0,Y1,-16.6],w:1.2,h:2.2,rock:'basalt',finish:'hewn'});

   /* Oxidised crimson/purple mortuary apse at rear */
   rooms.push({
    id:'apse',kind:'shrine',carved:true,poly:deePoly(3.4,2.8,16,0,-27.8),
    y:Y1,h:2.75,ceil:'dome',rise:.80,finish:'polished',rock:'basalt',doors:[{at:[0,-24.4],w:1.6,swing:'none'}]
   });
   roomBounds.push({id:'apse',y:Y1,h:2.75,rise:.80,bounds:[-3.4,3.4,-30.8,-24.4]});

   /* Guanche mummy-bundle shelves along the basalt flow ledges (clear of z = -16.6 doorways) */
   mummyShelves.push(
    {x:-2.15,y:r2(Y1+1.05),z:-12.4,ry:r3(Math.PI*.5),w:2.0,d:.58,ledge:true},
    {x:2.15,y:r2(Y1+1.05),z:-12.4,ry:r3(-Math.PI*.5),w:2.0,d:.58,ledge:true},
    {x:-2.15,y:r2(Y1+1.05),z:-20.8,ry:r3(Math.PI*.5),w:2.0,d:.58,ledge:true},
    {x:2.15,y:r2(Y1+1.05),z:-20.8,ry:r3(-Math.PI*.5),w:2.0,d:.58,ledge:true},
    {x:r2(-chir*7.8),y:Y1,z:-16.6,ry:r3(chir*Math.PI*.5),w:1.8,d:.62,ledge:false}
   );
   loculiWalls.push(
    {x0:ox0+.4,z0:-18.72,x1:ox1-.4,z1:-18.72,y:Y1,h:1.85,tiers:3}
   );
   altars.push({x:0,y:Y1,z:-29.8,ry:0,w:1.45,d:.75,oxide:true});
   friezes.push({mk:'patSkel',x:0,y:r2(Y1+1.55),z:-30.62,ry:0,w:2.4,h:.85});
   lamps.push(
    {x:-1.85,y:1.42,z:.05,outdoor:true},{x:1.85,y:1.42,z:.05,outdoor:true},
    {x:-1.55,y:Y1,z:-11.5,outdoor:false},{x:1.55,y:Y1,z:-22.0,outdoor:false},
    {x:-1.9,y:Y1,z:-26.5,outdoor:false},{x:1.9,y:Y1,z:-26.5,outdoor:false}
   );

   route=[
    ['portal',0,.5],['stair head',0,-2.0],['lava tube mouth',0,-10.2],
    ['tube bend',bendX,-16.6],
    ['keeper cell',r2(chir*6.2),-16.6],['tube from keeper',bendX,-16.6],
    ['basalt ossuary',r2(-chir*6.2),-16.6],['tube from ossuary',bendX,-16.6],
    ['apse threshold',0,-24.0],['crimson mortuary apse',0,-27.2],['apse threshold out',0,-24.0],
    ['back along tube',bendX,-16.6],['tube mouth out',0,-10.2],['up stair',0,-2.0],['out',0,2.0]
   ];
  }

  /* ======================== 4. TIERED HYPOGEUM (hypogeum, rich, 2-level) ======================== */
  else{
   const forcedRock=opt.rock==='basalt'||opt.rock==='tuff'?opt.rock:null;
   rock=forcedRock||(u(seed,'hRock',6)<.35?'basalt':'tuff');
   finish='polished';
   const Y1=-4.5;
   const Y2=u(seed,'y2h',2)<.5?-7.5:-8.0;
   const massH=r2(rng(seed,'mh',9.2,10.2));
   mass={x0:-17.5,x1:17.5,z0:-34.6,z1:0,y0:-.5,y1:massH,cap:1.3};
   portal={style:'monumental',w:2.0,h:3.2,frieze:'patSkel',glaze:'patGlazed',pigment:rock==='basalt'?'oxideRed':'turquoise'};
   levels=[Y1,Y2];

   voids.push(
    {kind:'mass',id:'rock',poly:rrect(mass.x0,mass.x1,mass.z0,mass.z1),y0:mass.y0,y1:mass.y1,cap:mass.cap,rock,finish:'raw'},
    {kind:'door',id:'portal',c:[0,0],y:0,r:2.2,h:3.5},
    {kind:'stair',id:'way-in',a:[0,0,1.3],b:[0,0,-2.0],w:2.0,h:3.0,rock,finish:'polished'},
    {kind:'stair',id:'descent',joins:['chapel'],a:[0,0,-1.8],b:[0,Y1,-9.8],w:2.0,h:2.8,rock,finish:'polished'},
    {kind:'stair',id:'west1',joins:['chapel','oss1W'],a:[-4.4,Y1,-13.4],b:[-10.8,Y1,-13.4],w:1.4,h:2.4,rock,finish:'hewn'},
    {kind:'stair',id:'east1',joins:['chapel','oss1E'],a:[4.4,Y1,-13.4],b:[10.8,Y1,-13.4],w:1.4,h:2.4,rock,finish:'hewn'},
    {kind:'stair',id:'stairL2',joins:['chapel','lowerHall'],a:[0,Y1,-16.8],b:[0,Y2,-24.4],w:1.8,h:2.7,rock,finish:'polished'}
   );

   /* Level 1: pillared mortuary chapel + upper east/west loculi wings */
   const pillars=[
    fx('p0','pillar',-2.8,-11.2,.75,.75,{h:3.4}),
    fx('p1','pillar',2.8,-11.2,.75,.75,{h:3.4}),
    fx('p2','pillar',-2.8,-15.6,.75,.75,{h:3.4}),
    fx('p3','pillar',2.8,-15.6,.75,.75,{h:3.4})
   ];
   rooms.push(
    {id:'chapel',kind:'shrine',carved:true,poly:rrect(-5.0,5.0,-17.4,-9.4),round:.5,
     y:Y1,h:3.2,ceil:'flat',finish:'polished',rock,
     doors:[{at:[0,-9.4],w:1.8,swing:'none'},{at:[0,-17.4],w:1.8,swing:'none'},{at:[-5.0,-13.4],w:1.4,swing:'none'},{at:[5.0,-13.4],w:1.4,swing:'none'}],
     fixtures:pillars},
    {id:'oss1W',kind:'ossuary',carved:true,poly:rrect(-14.6,-10.2,-15.8,-11.0),round:.5,
     y:Y1,h:2.5,ceil:'vault',rise:.45,finish:'hewn',rock,doors:[{at:[-10.2,-13.4],w:1.4,swing:'none'}]},
    {id:'oss1E',kind:'ossuary',carved:true,poly:rrect(10.2,14.6,-15.8,-11.0),round:.5,
     y:Y1,h:2.5,ceil:'vault',rise:.45,finish:'hewn',rock,doors:[{at:[10.2,-13.4],w:1.4,swing:'none'}]}
   );
   roomBounds.push(
    {id:'chapel',y:Y1,h:3.2,rise:0,bounds:[-5.0,5.0,-17.4,-9.4]},
    {id:'oss1W',y:Y1,h:2.5,rise:.45,bounds:[-14.6,-10.2,-15.8,-11.0]},
    {id:'oss1E',y:Y1,h:2.5,rise:.45,bounds:[10.2,14.6,-15.8,-11.0]}
   );

   /* Level 2: deep domed sanctuary + clan ossuary vault + Keeper sanctuary cell */
   rooms.push({
    id:'lowerHall',kind:'ossuary',carved:true,poly:deePoly(3.4,2.8,16,0,-27.2),
    y:Y2,h:3.0,ceil:'dome',rise:1.1,finish:'polished',rock,
    doors:[{at:[0,-23.8],w:1.8,swing:'none'},{at:[-3.4,-27.2],w:1.3,swing:'none'},{at:[3.4,-27.2],w:1.3,swing:'none'}]
   });
   roomBounds.push({id:'lowerHall',y:Y2,h:3.0,rise:1.1,bounds:[-3.4,3.4,-30.2,-23.8]});

   const vx0=-chir>0?5.6:-10.4,vx1=-chir>0?10.4:-5.6;
   rooms.push({
    id:'clanVault',kind:'ossuary',carved:true,poly:rrect(vx0,vx1,-29.8,-24.6),round:.5,
    y:Y2,h:2.7,ceil:'vault',rise:.5,finish:'polished',rock,doors:[{at:[-chir*5.6,-27.2],w:1.3,swing:'none'}]
   });
   roomBounds.push({id:'clanVault',y:Y2,h:2.7,rise:.5,bounds:[vx0,vx1,-29.8,-24.6]});
   voids.push({kind:'stair',id:'vault-pass',joins:['lowerHall','clanVault'],a:[-chir*2.8,Y2,-27.2],b:[-chir*6.2,Y2,-27.2],w:1.3,h:2.3,rock,finish:'polished'});

   const kx0=chir>0?5.6:-9.8,kx1=chir>0?9.8:-5.6;
   rooms.push({
    id:'keeper',kind:'cell',carved:true,poly:rrect(kx0,kx1,-29.4,-25.0),round:.4,
    y:Y2,h:2.5,ceil:'vault',rise:.45,finish:'hewn',rock,doors:[{at:[chir*5.6,-27.2],w:1.1,swing:'none'}],
    fixtures:[
     fx('bed','bedshelf',chir>0?kx1-.45:kx0+.45,-27.2,.80,1.90,{bed:1,h:.45}),
     fx('hearth','hearth',(kx0+kx1)*.5,-29.05,.70,.50,{h:.90})
    ]
   });
   roomBounds.push({id:'keeper',y:Y2,h:2.5,rise:.45,bounds:[kx0,kx1,-29.4,-25.0]});
   voids.push({kind:'stair',id:'keeper-door',joins:['lowerHall','keeper'],a:[chir*2.8,Y2,-27.2],b:[chir*6.2,Y2,-27.2],w:1.1,h:2.2,rock,finish:'hewn'});

   loculiWalls.push(
    {x0:-9.9,z0:-12.72,x1:-5.3,z1:-12.72,y:Y1,h:1.92,tiers:3},
    {x0:-9.9,z0:-14.08,x1:-5.3,z1:-14.08,y:Y1,h:1.92,tiers:3},
    {x0:5.3,z0:-12.72,x1:9.9,z1:-12.72,y:Y1,h:1.92,tiers:3},
    {x0:5.3,z0:-14.08,x1:9.9,z1:-14.08,y:Y1,h:1.92,tiers:3}
   );
   const lxA=-chir>0?3.6:-5.3,lxB=-chir>0?5.3:-3.6;
   loculiWalls.push(
    {x0:lxA,z0:-26.55,x1:lxB,z1:-26.55,y:Y2,h:1.85,tiers:3},
    {x0:lxA,z0:-27.85,x1:lxB,z1:-27.85,y:Y2,h:1.85,tiers:3}
   );
   mummyShelves.push(
    {x:-14.0,y:Y1,z:-13.4,ry:r3(Math.PI*.5),w:1.9,d:.65},
    {x:14.0,y:Y1,z:-13.4,ry:r3(-Math.PI*.5),w:1.9,d:.65},
    {x:r2(-chir*9.8),y:Y2,z:-27.2,ry:r3(chir*Math.PI*.5),w:2.0,d:.65}
   );
   altars.push(
    {x:-2.8,y:Y1,z:-16.6,ry:0,w:1.2,d:.65,oxide:rock==='basalt'},
    {x:0,y:Y2,z:-29.2,ry:0,w:1.45,d:.75,oxide:rock==='basalt'}
   );
   friezes.push(
    {mk:'patSkel',x:-2.8,y:r2(Y1+1.55),z:-17.32,ry:0,w:1.9,h:.78},
    {mk:'patSkel',x:0,y:r2(Y2+1.50),z:-30.02,ry:0,w:2.4,h:.85}
   );
   lamps.push(
    {x:-2.2,y:1.45,z:.05,outdoor:true},{x:2.2,y:1.45,z:.05,outdoor:true},
    {x:-1.8,y:Y1,z:-10.4,outdoor:false},{x:1.8,y:Y1,z:-10.4,outdoor:false},
    {x:-1.8,y:Y2,z:-25.4,outdoor:false},{x:1.8,y:Y2,z:-25.4,outdoor:false}
   );

   route=[
    ['portal',0,.5],['stair head',0,-2.0],['upper chapel',0,-13.4],
    ['upper west wing',-6.5,-13.4],['upper west ossuary',-12.2,-13.4],['chapel from west',0,-13.4],
    ['upper east wing',6.5,-13.4],['upper east ossuary',12.2,-13.4],['chapel from east',0,-13.4],
    ['deep stair head',0,-16.4],['lower sanctuary',0,-27.2],
    ['clan ossuary vault',r2(-chir*7.8),-27.2],['lower sanctuary from vault',0,-27.2],
    ['keeper sanctuary',r2(chir*7.4),-27.2],['lower sanctuary from keeper',0,-27.2],
    ['up deep stair',0,-16.4],['through upper chapel',0,-10.5],['up entrance stair',0,-2.0],['out',0,2.0]
   ];
  }

  const lot={w:r2((mass.x1-mass.x0)+2.0),d:r2((mass.z1-mass.z0)+2.0),h:r2(mass.y1+mass.cap+1.0)};
  const interior={
   key:'zj_cata_'+tier+'@'+seed,
   name:'Procedural Zeijani catacomb ('+topology+')',
   set:'zeijani',
   culture:'zeijani',
   carved:true,
   residence:false,
   units:1,
   wealth:wNum,
   types:['funerary','religious'],
   lot:[lot.w,lot.d],
   bodies:[],
   rooms,
   voids,
   routeFrom:[0,3],
   route
  };
  const tris=rooms.length*1150+loculiWalls.length*120+mummyShelves.length*180+2600;
  const C={
   id,seed,tier,wealth,topology,rock,finish,chir,
   lot,mass,portal,levels,roomBounds,
   loculiWalls,mummyShelves,altars,friezes,lamps,
   routeFrom:[0,3],route,interior,tris
  };
  if(KMH&&typeof KMH.seeds==='function'){
   const sm=KMH.seeds();
   if(id in sm||Object.keys(sm).length<2048)sm[id]={id,wealth,seed};
  }
  return C;
 }

 /* Validate all structural, KCAVERN rock-safety, connectivity, doorway-clearance & topology rules */
 function validate(C){
  const bad=[];
  if(!C||typeof C!=='object')return['invalid catacomb record'];
  if(TOPOLOGIES.indexOf(C.topology)<0)bad.push('unknown topology: '+C.topology);
  if(TIERS.indexOf(C.tier)<0)bad.push('unknown tier: '+C.tier);
  if(C.rock!=='tuff'&&C.rock!=='basalt')bad.push('invalid host rock: '+C.rock);
  if(C.topology==='guanche_lava_tube'&&C.rock!=='basalt'){
   bad.push('guanche_lava_tube must carve basalt host rock, got '+C.rock);
  }
  if(C.topology==='tiered_hypogeum'&&(!Array.isArray(C.levels)||C.levels.length<2||!(C.levels[1]<C.levels[0]-2.5))){
   bad.push('tiered_hypogeum requires 2 underground levels separated by >= 2.5 m');
  }

  /* 1. Rock margins inside mass & below ground */
  const M=C.mass;
  if(!M)bad.push('missing mass block');
  else{
   for(let i=0;i<(C.roomBounds||[]).length;i++){
    const rb=C.roomBounds[i],b=rb.bounds;
    if(b[0]-M.x0<1.4)bad.push(rb.id+': west rock margin '+r2(b[0]-M.x0)+' < 1.4');
    if(M.x1-b[1]<1.4)bad.push(rb.id+': east rock margin '+r2(M.x1-b[1])+' < 1.4');
    if(b[2]-M.z0<1.4)bad.push(rb.id+': back rock margin '+r2(b[2]-M.z0)+' < 1.4');
    if(M.z1-b[3]<1.4)bad.push(rb.id+': front rock margin '+r2(M.z1-b[3])+' < 1.4');
    const topY=rb.y+rb.h+(rb.rise==null?0:rb.rise);
    if(topY>-0.9)bad.push(rb.id+': underground crown '+r2(topY)+' > -0.9 m below ground');
   }
  }

  /* 2. Void plan & connected graph from portal -> descent -> chapel/tube -> all ossuaries & Keeper cell */
  const it=C.interior;
  if(!it||!it.carved||!Array.isArray(it.rooms)||!Array.isArray(it.voids)){
   bad.push('missing carved interior item');
   return bad;
  }
  const hasPortal=it.voids.some(v=>v.kind==='door'&&v.id==='portal');
  const hasDescent=it.voids.some(v=>v.kind==='stair'&&v.id==='descent');
  if(!hasPortal)bad.push('missing portal door opening');
  if(!hasDescent)bad.push('missing descent stair');
  if(C.topology==='guanche_lava_tube'&&!it.voids.some(v=>v.kind==='tube'&&v.ledge)){
   bad.push('guanche_lava_tube lacks basalt tube with flow ledge');
  }

  const kinds=it.rooms.map(r=>r.kind);
  if(kinds.indexOf('ossuary')<0)bad.push('catacomb lacks ossuary room');
  if(kinds.indexOf('cell')<0)bad.push('catacomb lacks Keeper cell');
  if(kinds.indexOf('shrine')<0&&kinds.indexOf('kiva')<0)bad.push('catacomb lacks mortuary chapel/apse');

  /* Adjacency check across voids.joins + rooms */
  const adj={};
  const link=(a,b)=>{
   if(!adj[a])adj[a]=[];if(!adj[b])adj[b]=[];
   if(adj[a].indexOf(b)<0)adj[a].push(b);
   if(adj[b].indexOf(a)<0)adj[b].push(a);
  };
  for(let i=0;i<it.voids.length;i++){
   const v=it.voids[i];
   if(Array.isArray(v.joins)){
    for(let j=0;j<v.joins.length;j++)link(v.id,v.joins[j]);
   }
  }
  const seen={},q=['descent'];seen.descent=true;
  while(q.length){
   const cur=q.shift(),nb=adj[cur]||[];
   for(let i=0;i<nb.length;i++){if(!seen[nb[i]]){seen[nb[i]]=true;q.push(nb[i]);}}
  }
  for(let i=0;i<it.rooms.length;i++){
   const rid=it.rooms[i].id;
   if(!seen[rid])bad.push('disconnected room from descent graph: '+rid);
  }

  /* 3. Loculi bone-wall doorway clearance (no loculi sheet across a room door or cross-passage mouth) */
  const doorPts=[];
  for(let i=0;i<it.rooms.length;i++){
   const ds=it.rooms[i].doors||[];
   for(let j=0;j<ds.length;j++)doorPts.push({at:ds[j].at,y:it.rooms[i].y,r:ds[j].w*.45});
  }
  for(let i=0;i<it.voids.length;i++){
   const v=it.voids[i];
   if(v.kind==='stair'&&/-door$/.test(v.id))doorPts.push({at:[v.a[0],v.a[2]],y:v.a[1],r:v.w*.45});
  }
  for(let i=0;i<(C.loculiWalls||[]).length;i++){
   const lw=C.loculiWalls[i];
   const dx=lw.x1-lw.x0,dz=lw.z1-lw.z0,L2=dx*dx+dz*dz;
   if(L2<1e-6)continue;
   for(let j=0;j<doorPts.length;j++){
    const dp=doorPts[j];
    if(Math.abs(dp.y-lw.y)>1.0)continue;
    const t=Math.max(0,Math.min(1,((dp.at[0]-lw.x0)*dx+(dp.at[1]-lw.z0)*dz)/L2));
    const dist=Math.hypot(dp.at[0]-(lw.x0+dx*t),dp.at[1]-(lw.z0+dz*t));
    if(dist<.30)bad.push('loculi wall #'+i+' blocks doorway at '+dp.at[0]+','+dp.at[1]);
   }
  }

  /* 4. Deterministic out-and-back route check */
  if(!Array.isArray(C.route)||C.route.length<6){
   bad.push('missing or short catacomb route');
  }else{
   const last=C.route[C.route.length-1];
   if(!(last[2]>=1.5))bad.push('route does not exit back outside portal (last z='+last[2]+')');
  }
  return bad;
 }

 function signature(C){
  return[
   C.tier,C.topology,C.rock,C.finish,
   C.portal&&C.portal.style,C.portal&&C.portal.pigment,
   'mh='+C.mass.y1,'mz='+C.mass.z0,
   'lv='+C.levels.join(','),
   'rm='+C.interior.rooms.length,
   'loc='+C.loculiWalls.length,
   'mum='+C.mummyShelves.length,
   C.chir>0?'R':'L'
  ].join('|');
 }

 function edit(C,delta){
  const N=JSON.parse(JSON.stringify(C));
  if(delta&&typeof delta==='object'){
   for(const k of Object.keys(delta))N[k]=delta[k];
  }
  return N;
 }

 return{
  version:1,
  TOPOLOGIES,
  TIERS,
  catacomb,
  validate,
  signature,
  edit
 };
})();
if(typeof module!=='undefined')module.exports=ZJCATA;
