// prefix: et
/* ================================================================= ETERNIAN: the comb house, drawn (etCombDraw) and its def
   The drawer of extra/88v-et-comb-record.js (ETCOMB): it draws a record and decides nothing. A hexagonal ring of six wings
   round a court. A wing is drawn in its own frame (the building's turned a sixth a wing), its street face on +z at the
   ring's apothem, its court face at the court's, its party walls on the two radial lines: so a wing is a trapezoid, and the
   same code draws all six.
     a wing: three storeys of walls (the street's with the ground part's door and windows, the court's with a door or a
     window), the party wall on its -x side (the next wing draws the other), floors less the flight's well, a straight flight
     a storey against that party wall, the furniture its rooms ask for (the record's roomsOf), and its roof: a tiled loft
     (two slopes to a ridge, a dormer), a drying roof (racks and cloths behind a parapet) or a roof garden.
     On every party line a low firewall and a chimney stack at the ridge: the stoves stand against it below.
   Owed (KNOWN_ISSUES.md): rooms inside a storey (a household's floor is one room), a gallery round the court, a way onto
   the flat roofs. */
function etCombDraw(H){
 const F=H.frame,S=H.slots,St=H.style,G=F.plinth,AP=ET_HEX_AP,Ro=F.Ro,Rc=F.Rc,apO=Ro*AP,apC=Rc*AP,poor=H.wealth==='poor',SQ3=Math.sqrt(3);
 const col=etTowerCol,fr=k=>new THREE.Color(col(k)).multiplyScalar(.9),ls=P('limeShade'),sd=P('stoneD'),tim=P('timber');
 const ys=[G,G+F.gsh,G+F.gsh+F.sh],hs=[F.gsh,F.sh,F.sh],Y=F.top,rh=F.roofH,rc=etKeyCol(St.roofMk);
 /* the wing's trapezoid, its -x party line (A at the street, B at the court), the line's run and its normal into the wing */
 const T=[[Rc/2,apC],[Ro/2,apO],[-Ro/2,apO],[-Rc/2,apC]],A=[-Ro/2,apO],dir=[.5,-AP],nrm=[AP,.5],plen=Ro-Rc;
 const run=Math.min(4.6,plen-4.2),s0=1.9,at=(s,off)=>[A[0]+dir[0]*s+nrm[0]*off,A[1]+dir[1]*s+nrm[1]*off];
 const well=at(0,1.35),main=svClip(T,well,nrm),strip=svClip(T,well,[-nrm[0],-nrm[1]]);
 const ends=[svClip(strip,at(s0,0),[-dir[0],-dir[1]]),svClip(strip,at(s0+run,0),dir)];
 const zr=(apO+apC)/2,xr=zr/SQ3,ze=apO+.45,xe=ze/SQ3,zc=apC-.3,xc=zc/SQ3;
 const win=(op,x,w,h,y,steel,head)=>op.push({x,w,h,y,steel:!!steel,shut:false,head});

 /* a storey's openings on the street face */
 const street=(s,gk)=>{const op=[];
  if(s===0){
   if(gk==='ground_gate'){op.push({x:0,w:F.door.w,h:F.door.h,door:true,mask:true,maskMetal:poor?'lead':'terracotta',leaf:S.gate==='gate_bronze'?P('bronze'):tim});
    win(op,-4.3,1.1,1.5,1.0);win(op,4.3,1.1,1.5,1.0);}
   else if(gk==='ground_shop'){op.push({x:-3.1,w:1.2,h:2.3,door:true,mask:true,maskMetal:'lead'});win(op,1.9,poor?2.6:4.0,1.9,.75,!poor,'flat');}
   else if(gk==='ground_workroom'){op.push({x:-3.1,w:1.6,h:2.4,door:true,mask:false});win(op,.8,1.4,1.6,1.0,false,'flat');win(op,4.0,1.4,1.6,1.0,false,'flat');}
   else{op.push({x:-3.1,w:1.0,h:2.2,door:true,mask:true,maskMetal:'lead'});win(op,.8,1.1,1.5,1.0);win(op,4.0,1.1,1.5,1.0);}
   return op;}
  const st=S.upper==='upper_steel';for(const x of [-4.3,0,4.3])win(op,x,st?1.4:1.2,st?1.8:1.6,.9,st,s===2?undefined:'flat');
  return op;};
 /* and on the court face (drawn turned about: its +x is the wing's -x) */
 const court=(s,gk)=>{const op=[];
  if(s===0){if(gk==='ground_gate')op.push({x:0,w:F.door.w,h:F.door.h,gap:true});else op.push({x:-.9,w:1.0,h:2.2,door:true,mask:false});}
  else win(op,-.6,1.3,1.5,.95,false,'flat');
  return op;};
 /* what a room's use asks for: [key, x, z, turn] in the wing's frame */
 const furn=(use,s)=>{const o1=apO-1.5,c1=apC+.5,hx=xr-.48,hz=zr+.28;
  if(use==='gate')return [['eternian_common_tube_rack',2.8,apO-1.0,PI],['eternian_common_bench',3.3,apO-3.4,-PI/2],['eternian_common_mask_shelf',1.9,c1,0],['eternian_common_bench',-1.2,apO-.8,PI]];
  if(use==='shop')return [['eternian_common_register_desk',1.9,apO-2.5,PI],['eternian_common_weighing_scale',4.0,apO-2.3,PI],['eternian_common_archive_shelf',2.1,c1,0],['eternian_common_chest',3.2,zr-.6,-PI/2]];
  if(use==='workroom')return [[poor?'eternian_common_bench':'eternian_common_mask_bench',1.4,apO-1.2,PI],['eternian_common_table',1.3,zr-.4,0],['eternian_common_bench',3.3,zr+.9,-PI/2],['eternian_common_chest',2.1,c1,0]];
  if(poor)return [['eternian_poor_hearth',hx,hz,-PI/3],['eternian_poor_reed_mat',3.4,o1,PI],['eternian_poor_reed_mat',-.4,o1,PI],['generic_storage_jar',2.1,c1,0]].concat(s?[['eternian_poor_mask_board',-.3,apC+.4,0]]:[]);
  return [['eternian_common_stove',hx,hz,-PI/3],['eternian_common_bed',3.6,o1,PI],['eternian_common_bed',-.4,o1,PI],['eternian_common_table',1.0,zr-.8,0],['eternian_common_chest',2.1,c1,0]]
   .concat(s?[['eternian_common_mask_shelf',-.3,apC+.4,0]]:[]);};

 /* the plinth under the whole ring, the court's paving */
 prism('stone',etHex(Ro+.3),0,G,sd);
 prism('paving',etHex(Rc),G-.02,G+.04,P('paving'));svFloor(etHex(Rc),G+.04);
 /* the corner piers: the ground's material below, the upper above, carried a little past the eaves */
 for(let c=0;c<6;c++){const a=c*PI/3,x=Ro*Math.cos(a),z=Ro*Math.sin(a);
  box(St.mk,x,0,z,.8,ys[1],.8,fr(St.mk),PI/2-a);box(St.upMk,x,ys[1],z,.64,Y-ys[1]+.5,.64,fr(St.upMk),PI/2-a);box('lime',x,Y+.5,z,.8,.12,.8,ls,PI/2-a);}

 const rooms=ETCOMB.roomsOf(H);
 for(let k=0;k<F.wings;k++)W(0,0,0,k*PI/3,()=>{
  const gk=S['ground.'+k],rk=S['roof.'+k],um=St.upMk;
  /* the walls */
  for(let s=0;s<3;s++){const y=ys[s],h=hs[s],m=s?um:St.mk,c=col(m);
   W(0,0,apO,0,()=>etWall(Ro,y,h,m,c,street(s,gk),{frame:fr(m)}));
   W(0,0,apC,PI,()=>etWall(Rc,y,h,m,c,court(s,gk),{frame:fr(m)}));
   box(m,-xr,y,zr,plen,h,.3,c,PI/3);}
  /* the ground floor, the floors over it less the well, a flight a storey against the party wall */
  prism('paving',T,G-.02,G+.03,P('paving'));svFloor(T,G+.03);
  for(let s=1;s<3;s++){const y=ys[s],foot=at(s0,.72);
   for(const p of [main].concat(ends))if(p.length>=3){prism('timber',p,y-.2,y,tim);svFloor(p,y);}
   svStair(foot[0],foot[1],ys[s-1]+(s===1?.03:0),y,5*PI/6,{w:.95,run,col:P('timberL'),scol:tim,rail:'left'});}
  prism('lime',T,Y-.15,Y,ls);
  /* the street face's courses, the court's cornice */
  box('lime',0,Y-.28,apO+.2,Ro+.2,.28,.3,ls);box('lime',0,ys[1]-.1,apO+.17,Ro-.8,.2,.1,ls);
  box('lime',0,Y-.2,apC-.16,Rc-.3,.2,.2,ls);
  if(gk==='ground_gate'){/* the gate's bay: two piers carried past the eaves, a stepped head between them, a frieze over the leaf */
   for(const sx of [-1,1]){const x=sx*(F.door.w/2+.62);box('lime',x,G,apO+.28,.5,Y-G+.9,.26,ls);if(!poor)etFlutes(x-.2,x+.2,G+.3,Y+.5,.42+apO,2,col('lime'));}
   box(um,0,Y,apO+.05,F.door.w+1.7,.9,.3,col(um));box(um,0,Y+.9,apO+.05,F.door.w+.5,.5,.3,col(um));box('lime',0,Y+1.4,apO+.05,F.door.w+.7,.1,.4,ls);
   if(!poor)box('celadon',0,ys[1]+.28,apO+.17,F.door.w+.4,.46,.05,etKeyCol('celadon'));}
  if(gk==='ground_shop'){/* a timber canopy over the shop's window */
   const cw=(poor?2.6:4.0)+.6;box('timber',1.9,G+2.85,apO+.75,cw,.08,1.4,tim);
   for(const sx of [-1,1])beam('timber',[1.9+sx*(cw/2-.15),G+2.0,apO+.16],[1.9+sx*(cw/2-.15),G+2.85,apO+1.35],.09,tim);}
  /* the roof */
  if(rk==='roof_loft'){const so=Math.hypot(ze-zr,rh),sc=Math.hypot(zr-zc,rh),uc=col(um);
   etPolyUV(St.roofMk,[[-xe,Y,ze],[xe,Y,ze],[xr,Y+rh,zr],[-xr,Y+rh,zr]],[[-xe,0],[xe,0],[xr,so],[-xr,so]],rc);
   etPolyUV(St.roofMk,[[-xr,Y+rh,zr],[xr,Y+rh,zr],[xc,Y,zc],[-xc,Y,zc]],[[-xr,0],[xr,0],[xc,sc],[-xc,sc]],rc);
   box('lime',0,Y+rh-.06,zr,2*xr-.4,.16,.32,ls);
   for(const sx of [-1,1]){const g=[[sx*Ro/2,Y,apO],[sx*xr,Y+rh,zr],[sx*Rc/2,Y,apC]];
    etPolyUV(um,g,[[0,0],[plen/2,rh],[plen,0]],uc);etPolyUV(um,g.slice().reverse(),[[plen,0],[plen/2,rh],[0,0]],uc);}
   /* a dormer on the street slope */
   const dz=(ze+zr)/2+.35;box(um,0,Y+.2,dz,1.5,1.55,1.3,uc);box(St.roofMk,0,Y+1.75,dz+.05,1.8,.1,1.6,rc);
   box('timber',0,Y+.75,dz+.66,.9,.8,.04,poor?tim:P('bronze'));}
  else{
   prism('paving',T,Y,Y+.06,P('paving'));
   box('lime',0,Y,apO-.1,Ro-.3,.9,.24,col('lime'));box('lime',0,Y+.9,apO-.1,Ro-.2,.08,.34,ls);
   box('lime',0,Y,apC+.1,Rc+.2,.8,.2,col('lime'));
   if(rk==='roof_rack'){const cloth=[0xd8d2c0,0x8fa7a0,0xb86a4a,0xe6dfc8];
    for(let j=0;j<2;j++){const z=apO-2.0-j*2.3,hw=z/SQ3-1.5;
     for(const sx of [-1,1])box('timber',sx*hw,Y+.06,z,.1,1.9,.1,tim);
     box('timber',0,Y+1.9,z,2*hw+.2,.08,.08,tim);
     for(let i=0;i<4;i++)box('plain',-hw+.65+i*(2*hw-1.3)/3,Y+.8,z,.9,1.08,.03,new THREE.Color(cloth[(i+j+k)%4]));}}
   else{/* a garden: three tubbed trees, a pergola by the court */
    for(const q of [[-3.4,apO-1.4],[3.4,apO-1.4],[0,apO-3.5]]){cyl('glaze',q[0],Y+.06,q[1],.45,.55,etKeyCol('glaze'),10);cone('plain',q[0],Y+.6,q[1],.62,1.7,new THREE.Color(0x3e5e3a),8);}
    for(const z of [apC+1.2,apC+3.0]){for(const sx of [-1,1])box('timber',sx*1.2,Y+.06,z,.12,2.1,.12,tim);box('timber',0,Y+2.1,z,3.0,.1,.1,tim);}
    for(const x of [-1.2,-.4,.4,1.2])box('timber',x,Y+2.2,apC+2.1,.08,.08,2.4,tim);}}
  /* the firewall on the party line, the chimney stack at the ridge */
  box(um,-xr,Y,zr,plen+.5,1.0,.34,col(um),PI/3);box('lime',-xr,Y+1.0,zr,plen+.6,.1,.44,ls,PI/3);
  box(um,-xr,Y+1.0,zr,2.4,rh-.2,.5,col(um),PI/3);box('lime',-xr,Y+rh+.8,zr,2.6,.12,.62,ls,PI/3);
  for(const t of [-.65,.65])cyl('brick',-xr+dir[0]*t,Y+rh+.92,zr+dir[1]*t,.17,.5,col('brick'),8);
  /* the furniture, a storey at a time */
  for(const r of rooms)if(r.wing===k)for(const q of furn(r.use,r.storey))FURNISH(q[0],q[1],r.storey?ys[r.storey]:G+.03,q[2],q[3]);
 });

 /* the court's middle */
 if(S.court==='court_tree'){cyl('glaze',0,G+.04,0,.95,.6,etKeyCol('glaze'),12);cyl('timber',0,G+.6,0,.16,1.6,tim,8);cone('plain',0,G+1.9,0,1.7,3.8,new THREE.Color(0x3e5e3a),8);}
 else if(S.court==='court_basin'){cyl('stone',0,G+.04,0,1.6,.45,sd,14);cyl('plain',0,G+.44,0,1.4,.06,new THREE.Color(ET_WATER),14);cyl('alabaster',0,G+.04,0,.24,1.3,P('alabaster'),8);}
 else{cyl('stone',0,G+.04,0,1.0,.8,sd,12);cyl('plain',0,G+.78,0,.82,.05,new THREE.Color(ET_WATER),12);
  for(const sx of [-1,1])box('timber',sx*1.1,G+.04,0,.14,2.2,.14,tim);box('timber',0,G+2.2,0,2.5,.14,.14,tim);cyl('timber',0,G+1.95,0,.2,.26,tim,8);}
}

/* the def: variants 0, 1 and 3 the common dress, 2 the poor (o.dress overrides) */
if(typeof defBuilding==='function'){
 defBuilding({key:'et_mod_comb',name:'Comb house',seed:7304,variants:4,cls:'building',cut:true,w:30,d:28,h:14,budget:40000,
  tags:{types:['dwelling-multi'],wealth:'middle',style:'common'},
  note:'six houses in a hexagonal ring round a light court on a flower of seven lots (Fulcrum, the dense combs): three storeys, party walls with a chimney stack on each, one gate through the ring; a shop, a workroom or a dwelling on the ground, a household a storey above, lofts, drying roofs and roof gardens (ETCOMB on core/modhouse)',
  build(o){const opt=o||{},v=opt.v|0,dress=opt.dress||(v===2?'poor':'common');
   const seed=opt.seed!=null?opt.seed:KMODHOUSE.seedFor(7304,0,v);
   const H=opt.house||ETCOMB.house({wealth:dress,seed,id:opt.id!=null?opt.id:('et_mod_comb#'+v),world:opt.world});
   if(typeof CURREC!=='undefined'&&CURREC)CURREC.etcomb=H;
   etCombDraw(H);}});
}
