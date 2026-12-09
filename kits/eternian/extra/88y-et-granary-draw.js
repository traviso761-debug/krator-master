// prefix: et
/* ================================================================= ETERNIAN: the comb granary, drawn (etGranDraw) and its def
   The drawer of extra/88x-et-granary-record.js (ETGRAN): it draws a record and decides nothing. Seven hexagonal bins in a
   honeycomb (the record's binsOf gives each its place), on piers at their corners over a paved discharge floor; under each
   bin a hopper and its spout; lime bands and, on the State's, an alabaster gauge up each outward face; a tiled cap on the
   six outer bins, the head house on the middle one; a chute from the head house to each cap; the elevator leg on the quay
   side (+z) with its boot and its gallery to the head house, a jib crane beside it.
   The bins are solid as drawn (a bin is shut): what a bin holds is the record's, to be laid as a heap by the sim
   (godot/krator/CARGO.md, "storage"). Owed (KNOWN_ISSUES.md): the heap seen through the gauge, a way up to the head house. */
function etGranDraw(H){
 const F=H.frame,S=H.slots,St=H.style,G=F.plinth,AP=ET_HEX_AP,Rb=F.Rb,bins=ETGRAN.binsOf(H),state=H.wealth==='state';
 const mk=S.bins==='bins_brick'?'brick':'block',bc=etTowerCol(mk),dk=new THREE.Color(bc).multiplyScalar(.88);
 const ls=P('limeShade'),sd=P('stoneD'),tim=P('timber'),rc=etKeyCol(St.roofMk),yb=F.yb,yt=F.yt,ap=Rb*AP;
 const near=(x,z)=>bins.some(b=>Math.hypot(b.x-x,b.z-z)<.3);

 /* the floor under each bin, the piers at the honeycomb's corners (a corner three bins share is one pier) */
 const seen={};
 for(const b of bins){
  W(b.x,0,b.z,0,()=>{prism('stone',etHex(Rb+.35),0,G,sd);prism('paving',etHex(Rb+.05),G-.02,G+.03,P('paving'));svFloor(etHex(Rb+.05),G+.03);});
  for(let c=0;c<6;c++){const a=c*PI/3,x=b.x+Rb*Math.cos(a),z=b.z+Rb*Math.sin(a),key=Math.round(x*4)+':'+Math.round(z*4);
   if(seen[key])continue;seen[key]=1;
   box('stone',x,0,z,.8,yb,.8,sd,PI/2-a);box(mk,x,yb,z,.56,yt-yb+.15,.56,dk,PI/2-a);}}

 for(const b of bins)W(b.x,0,b.z,0,()=>{
  /* the bin: its floor ring, the hopper and spout under it, the walls */
  prism('lime',etHex(Rb),yb-.35,yb,ls);
  cyl('verdigris',0,yb-.35-F.hop,0,.45,F.hop,P('verdigris'),6,Rb-1.2);cyl('bronze',0,yb-.85-F.hop,0,.24,.5,P('bronze'),8);
  prism(mk,etHex(Rb),yb,yt,bc);
  /* the outward faces: three lime bands, the gauge */
  for(let k=0;k<6;k++){const ph=PI/6+k*PI/3;
   if(near(b.x+F.pitch*Math.cos(ph),b.z+F.pitch*Math.sin(ph)))continue;
   W(ap*Math.cos(ph),0,ap*Math.sin(ph),PI/2-ph,()=>{
    for(const y of [yb,yb+(yt-yb)*.5-.1,yt-.26])box('lime',0,y,.05,Rb-.5,.22,.12,ls);
    if(state)box('alabaster',0,yb+.7,.03,.32,yt-yb-1.5,.05,P('alabaster'));
    if(S.floor==='floor_screened'){box('timber',0,G,0,Rb-.9,.1,.1,tim);box('timber',0,G+1.05,0,Rb-.9,.1,.1,tim);
     for(let i=0;i<5;i++)box('timber',-(Rb-.9)/2+.2+i*(Rb-1.3)/4,G,0,.08,1.1,.08,tim);}});}
  /* its cap, or the head house */
  if(b.bin){prism('lime',etHex(Rb+.12),yt,yt+.14,ls);etHexHip(Rb+.1,yt+.14,1.5,{mk:St.roofMk,ov:.3});}
  else{const Rh=Rb-.7,y1=yt+F.headH;
   prism('lime',etHex(Rh),yt,y1,etTowerCol('lime'));
   etHexFaces(Rh*AP,()=>{
    if(S.head==='head_lantern')box('alabaster',0,yt+.9,.03,Rh-1.2,F.headH-1.7,.05,P('alabaster'));
    else for(const sx of [-1,1])box('bronze',sx*Rh*.22,yt+1.1,.03,.7,1.3,.05,P('bronze'));
    box('lime',0,y1-.26,.08,Rh+.1,.26,.18,ls);});
   etHexHip(Rh+.3,y1,1.9,{mk:St.roofMk,ov:.4});cone('verdigris',0,y1+1.75,0,.2,.9,P('verdigris'),6);}
 });

 /* the chutes: from the head house to each outer bin's cap */
 for(const b of bins)if(b.bin){const d=Math.hypot(b.x,b.z),ux=b.x/d,uz=b.z/d,r0=(Rb-.7)*AP;
  beam('timber',[ux*r0,yt+F.headH*.55,uz*r0],[b.x,yt+1.5,b.z],.45,tim);}

 /* the elevator leg on the quay side: its boot, the casing, the gallery back to the head house; a jib crane beside it */
 {const L=F.leg,lm=S.leg==='leg_bronze'?'bronze':'timber',lc=P(lm),top=yt+F.headH*.85;
  box('stone',L.x,0,L.z+.9,1.7,.7,1.5,sd);box(lm,L.x,0,L.z,L.w,top,L.w,lc);box('lime',L.x,top,L.z,L.w+.3,.5,L.w+.3,ls);
  beam(lm,[L.x,top-.2,L.z],[0,yt+F.headH*.62,(Rb-.7)*AP],.7,lc);
  const cx=L.x+3.4;box('timber',cx,0,L.z,.3,6.4,.3,tim);beam('timber',[cx,6.2,L.z],[cx,7.0,L.z+1.8],.22,tim);beam('timber',[cx,4.2,L.z],[cx,6.7,L.z+1.1],.14,tim);
  box('bronze',cx,4.9,L.z+1.7,.05,2.1,.05,P('bronze'));box('bronze',cx,4.7,L.z+1.7,.3,.25,.12,P('bronze'));}

 /* the discharge floor's gear: a scale and a clerk's desk by the quay side, sacks and barrels under the spouts */
 FURNISH('eternian_common_weighing_scale',2.3,G+.03,F.pitch-2.4,PI);FURNISH('eternian_common_register_desk',-2.4,G+.03,F.pitch-2.4,PI);
 for(const b of bins)if(b.bin%2===0)FURNISH(b.bin%4===0?'generic_barrel':'generic_sack',b.x+1.3,G+.03,b.z-.9,0);
}

/* the def: variants 0 and 1 the Granary Office's, 2 a ward's own (o.owner overrides) */
if(typeof defBuilding==='function'){
 defBuilding({key:'et_mod_granary',name:'Comb granary',seed:7305,variants:3,cls:'building',w:27,d:30,h:18,budget:14000,front:{x:0,z:14.4,yaw:0},
  tags:{types:['industry'],wealth:'middle',style:'ministry',job:'warehousing'},
  note:'seven hexagonal grain bins in a honeycomb on piers over a discharge floor (Fulcrum, the store combs): hoppers and spouts for barrows and carts, a head house over the middle bin fed by an elevator leg from the quay, chutes to the six bins round it; about 2,100 t of grain in the State\'s, 1,450 t in a ward\'s (ETGRAN on core/modhouse)',
  build(o){const opt=o||{},v=opt.v|0,owner=opt.owner||(v===2?'ward':'state');
   const seed=opt.seed!=null?opt.seed:KMODHOUSE.seedFor(7305,0,v);
   const H=opt.house||ETGRAN.house({wealth:owner,seed,id:opt.id!=null?opt.id:('et_mod_granary#'+v),world:opt.world});
   if(typeof CURREC!=='undefined'&&CURREC)CURREC.etgran=H;
   etGranDraw(H);}});
}
