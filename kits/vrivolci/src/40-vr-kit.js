/* prefix: vr */
// ================================================================= VRIVOLCI ARCHITECTURAL TOOLKIT
// Gaulish / Talovolci timber, murus-cribbing, gable-horns, and steep conical/pitched fern-thatch roofs overlaid onto
// Dalab battered cyclopean/trilithon massing and Shumari flood-basalt ishigaki + horizontal ablaq substrates.
// Dual-scale Giant (4.45 m) + human runaway freedman (2.20 m) portals & compound dual-tread stairs; 100% warm firelight.

function vrWireOpeningMats(){
 if(typeof MAT==='undefined'||typeof KMAT==='undefined'||KMAT.mode!=='lib')return;
 const rm=MAT.room,rt=SV_LIBTEX.room||SV_LIBTEX.tuff,rl=KMAT.packed(KIT.pack,SV_LIB.room||'tuff');
 if(rm&&rt&&rl){
  TILE.room=rl.scale[0];
  rm.map=rt.map;
  rm.normalMap=rt.normalMap||null;
  rm.roughnessMap=rt.roughnessMap||null;
  if(rm.normalMap){const ns=rl.normalScale==null?1:rl.normalScale;rm.normalScale.set(ns,ns);}
  rm.userData.lib=rl;
  matHook(rm,'lib'+KMAT.libKey(rl),sh=>KMAT.libHooks(sh,rl));
 }
 if(typeof svHwMat==='function'){
  const hw=svHwMat(),ht=SV_LIBTEX.bronzeCast,hl=KMAT.packed(KIT.pack,'bronzeCast');
  if(hw&&ht&&hl){
   hw.map=ht.map;
   hw.normalMap=ht.normalMap||null;
   hw.roughnessMap=ht.roughnessMap||null;
   if(hw.normalMap){const ns=hl.normalScale==null?1:hl.normalScale;hw.normalScale.set(ns,ns);}
   hw.roughness=.35;
   hw.metalness=.74;
   hw.userData.lib=hl;
   matHook(hw,'lib'+KMAT.libKey(hl),sh=>KMAT.libHooks(sh,hl));
  }
 }
}
vrWireOpeningMats();

let VR_CUR_DROP=0;
function vrWithDrop(drop,fn){const k=VR_CUR_DROP;VR_CUR_DROP=drop>0?+drop:0;try{return fn();}finally{VR_CUR_DROP=k;}}

function vrBindRec(d,o){
 if(!CURREC||!d)return;
 CURREC.giant=d.giant==null?true:!!d.giant;
 CURREC.dualScale=!!d.dualScale;
 CURREC.solidMarker=!!d.solidMarker;
 CURREC.vaultH=d.vaultH==null?(CURREC.giant?VR_GIANT_VAULT:3.4):d.vaultH;
 const dp=(o&&o.drop>0)?+o.drop:VR_CUR_DROP;
 if(dp>0)CURREC.drop=dp;
 CURREC.walkTargets=[];
 CURREC.sockets=[];
 CURREC._rootInv=CM.clone().invert();
 CURREC._frontDoors=[];
}

/* Sloped-kipuka & cliff-ledge battered polygonal flood-basalt ishigaki & cyclopean podium skirt (extends from y=-drop..0) */
function vrDropSkirt(w,d,drop,isDrum,R){
 if(!(drop>.08))return;
 const dp=Math.min(18,drop);
 svNoWalk(()=>{
  if(isDrum){
   const r0=R==null?w*.5:R;
   const nc=Math.max(2,Math.min(8,Math.ceil(dp/1.35)));
   const ch=dp/nc;
   for(let c=0;c<nc;c++){
    const y0=-dp+c*ch;
    const u0=c/nc,u1=(c+1)/nc;
    const rb=r0+.36+(1-u0)*Math.min(1.6,dp*.15);
    const rt=r0+.36+(1-u1)*Math.min(1.6,dp*.15);
    const mk=c===nc-1?'tuff':(c%2===0?'rubble':'basalt');
    cyl(mk,0,y0,0,rb,ch+.02,P(mk==='basalt'?'basaltDark':mk),16,rt,false);
   }
  }else{
   const nc=Math.max(2,Math.min(8,Math.ceil(dp/1.35)));
   const ch=dp/nc;
   for(let c=0;c<nc;c++){
    const y0=-dp+c*ch;
    const u0=c/nc;
    const pad=.36+(1-u0)*Math.min(1.8,dp*.16);
    const mk=c===nc-1?'tuff':(c%2===0?'rubble':'basalt');
    box(mk,0,y0,0,w+pad*2,ch+.02,d+pad*2,P(mk==='basalt'?'basaltDark':mk));
   }
   /* Downhill recessed cedar-and-basalt cellar portal on tall cliff-ledge podiums (drop >= 3.2 m) */
   if(dp>=3.2&&w>=7.0){
    const ay=-dp+.18,ah=Math.min(2.35,dp-.75),az=d*.5+.36+Math.min(1.8,dp*.08);
    box('basalt',0,ay,az,1.82,ah+.26,.26,P('basaltDark'));
    box('cedar',0,ay+.04,az+.06,1.32,ah-.06,.18,P('cedarDark'));
    vrSpiralBoss(0,ay+ah+.10,az+.16,0,.14,{mk:'bronze',backing:false});
   }
  }
 });
}

/* Interior U-shaped shoulder-height (+2.35 m) freedman mezzanine gallery so human tribunes stand eye-to-eye with Giants */
function vrFreedmanGallery(w,d,yFloor,galH,o){
 const opt=o||{};
 const gh=galH==null?2.35:galH;
 const gw=opt.depth==null?2.05:opt.depth;
 const yG=yFloor+gh;
 const hw=w*.5-.42,hd=d*.5-.42;
 /* Rear + left + right walkable cedar deck planks on Ogham-notched stave piers */
 box('timber',0,yG-.14,-hd+gw*.5,hw*2,.14,gw,P('timber'));
 for(const sx of [-1,1]){
  box('timber',sx*(hw-gw*.5),yG-.14,gw*.5,gw,.14,hd*2-gw,P('timber'));
 }
 svNoWalk(()=>{
  const postXs=[-hw+gw,-hw+gw+(hw*2-gw*2)*.5,hw-gw];
  for(const px of postXs){
   box('cedar',px,yFloor,-hd+gw-.14,.26,gh-.14,.26,P('cedarDark'));
   box('cedar',px,yG,-hd+gw-.08,.18,.96,.18,P('cedar'));
  }
  for(const sx of [-1,1]){
   for(const pz of [-hd+gw+2.2,hd-2.6]){
    const px=sx*(hw-gw+.14);
    box('cedar',px,yFloor,pz,.26,gh-.14,.26,P('cedarDark'));
    box('cedar',px,yG,pz,.18,.96,.18,P('cedar'));
   }
   box('carvedWood',sx*(hw-gw+.08),yG+.84,gw*.5,.10,.12,hd*2-gw-.2,P('cedarPale'));
   box('cedar',sx*(hw-gw+.08),yG+.42,gw*.5,.08,.08,hd*2-gw-.2,P('cedar'));
  }
  box('carvedWood',0,yG+.84,-hd+gw-.08,hw*2-gw*2+.2,.12,.10,P('cedarPale'));
  box('cedar',0,yG+.42,-hd+gw-.08,hw*2-gw*2+.2,.08,.08,P('cedar'));
  for(const bx of [-3.4,3.4]){
   if(Math.abs(bx)<hw-gw-.6)vrBreacanBanner(bx,yG-.05,-hd+gw+.04,0,.78,1.55,{});
  }
  /* Twin human-scale 0.20 m-riser travertine & cedar stairs rising along the side galleries */
  const nSt=12,sRise=gh/nSt,sRun=.26;
  for(const sx of [-1,1]){
   const stX=sx*(hw-gw*.5);
   for(let i=0;i<nSt;i++){
    const stZ=hd-.55-i*sRun;
    const topY=yFloor+(i+1)*sRise;
    box('cedar',stX,topY-.12,stZ,gw*.68,.12,sRun+.03,P('cedarDark'));
    box('travertine',stX,topY-.03,stZ,gw*.66,.03,sRun+.02,P('travertine'));
   }
  }
 });
 if(svWalkOn()){
  for(const sx of [-1,1]){
   const stX=sx*(hw-gw*.5);
   KWALK.strip({a:svWP(stX,yFloor,hd-.45),b:svWP(stX,yG,hd-.45-12*.26),w:1.15,name:'gallery-stair',tag:'stair:'+CURKEY});
  }
 }
}

function vrWalkTarget(name,x,y,z,o){
 if(!CURREC||PLACE_DRY)return;
 const opt=o||{};
 const p=new THREE.Vector3(x,y,z).applyMatrix4(CM);
 if(!CURREC.walkTargets)CURREC.walkTargets=[];
 CURREC.walkTargets.push({name,x:p.x,y:p.y,z:p.z,outside:!!opt.outside});
}

const vrWM=new THREE.Matrix4(),vrWP=new THREE.Vector3(),vrWQ=new THREE.Quaternion(),vrWS=new THREE.Vector3();
function vrWalkPier(cx,y0,cz,w,h,d){
 if((typeof WKOFF!=='undefined'&&WKOFF)||PLACE_DRY||typeof KWALK==='undefined'||typeof KWALKBOX==='undefined'||!CURREC||CURREC.cls!=='building')return;
 vrWM.compose(vrWP.set(cx,y0+h*.5,cz),vrWQ.identity(),vrWS.set(w,h,d));
 vrWM.premultiply(CM);
 KWALKBOX.add(KWALK,vrWM.elements,{tag:'box:'+CURKEY});
}

/* Strictly warm hearth / rille-forge / amber oil light (0xffa63c / 0xffba5c — zero cold teal Dalab God-light!) */
function vrWarmLamp(x,y,z,big){
 if(PLACE_DRY)return;
 const p=new THREE.Vector3(x,y,z).applyMatrix4(CM);
 const c=hc(big?0xffa83e:0xffbe64);
 HALOS.push({x:p.x,y:p.y,z:p.z,r:c.r,g:c.g,b:c.b,big:!!big});
}

/* Battered polygonal flood-basalt drystone (ishigaki) & cyclopean plinth + volcanic tuff coping + walkable flagstone slab */
function vrIshigakiPlinth(w,d,h,o){
 const opt=o||{};
 const drop=opt.drop!=null?opt.drop:(CURREC&&CURREC.drop>0?CURREC.drop:0);
 if(drop>.08)vrDropSkirt(w,d,drop,false,0);
 if(h<=.04)return;
 svNoWalk(()=>{
  box('rubble',0,0,0,w+.54,h*.46,d+.54,P('rubble'));
  box('basalt',0,h*.42,0,w+.28,h*.42,d+.28,P('basaltDark'));
  box('tuff',0,h*.82,0,w+.14,h*.18,d+.14,P('tuff'));
  for(const sx of [-1,1])for(const sz of [-1,1]){
   box('basalt',sx*(w*.5+.05),0,sz*(d*.5+.05),.42,h,.42,P('basaltDark'));
  }
 });
 box('paving',0,0,0,w,h,d,opt.floorCol||P('paving'));
}

/* Circular 16-gon Dalab/Shumari battered cyclopean flood-basalt drum plinth + walkable interior floor */
function vrDrumPlinth(R,h){
 const drop=CURREC&&CURREC.drop>0?CURREC.drop:0;
 if(drop>.08)vrDropSkirt(R*2,R*2,drop,true,R);
 svNoWalk(()=>{
  cyl('rubble',0,0,0,R+.50,h*.48,P('rubble'),16,R+.28,false);
  cyl('basalt',0,h*.45,0,R+.28,h*.38,P('basaltDark'),16,R+.12,false);
  cyl('tuff',0,h*.82,0,R+.12,h*.18,P('tuff'),16,R+.04,false);
 });
 const sIn=R*1.42;
 box('paving',0,0,0,sIn,h,sIn,P('paving'));
 W(0,0,0,PI*.25,()=>box('paving',0,0,0,sIn,h,sIn,P('paving')));
}

/* Dedicated human-scale (0.20 m travertine risers) entry flight aligned directly to a freedman doorway */
function vrHumanStairFlight(x,z,y0,y1,yaw,w){
 const rise=y1-y0;
 if(rise<=.05)return null;
 const fw=Math.max(1.55,w==null?1.95:w);
 const nSt=Math.max(3,Math.ceil(rise/.20-1e-9));
 const hRiser=rise/nSt,hGoing=.28,run=nSt*hGoing;
 const ux=Math.sin(yaw==null?0:yaw),uz=Math.cos(yaw==null?0:yaw);
 const px=uz,pz=-ux;
 const at=(s,r)=>[x+ux*s+px*r,z+uz*s+pz*r];
 const yawB=Math.atan2(ux,uz);
 svNoWalk(()=>{
  for(let i=0;i<nSt;i++){
   const s0=i*hGoing,s1=(i+1)*hGoing+.02;
   const topY=y0+(i+1)*hRiser;
   const q=at((s0+s1)*.5,0);
   box('basalt',q[0],y0,q[1],fw,Math.max(.04,topY-y0-.05),s1-s0,P('basaltDark'),yawB);
   box('travertine',q[0],topY-.05,q[1],fw+.02,.05,s1-s0+.02,P('travertine'),yawB);
  }
  for(const sd of [-1,1]){
   const fNewel=at(.14,sd*(fw*.5+.14));
   box('basalt',fNewel[0],y0,fNewel[1],.28,.56,.28,P('basaltDark'),yawB);
   sph('bronze',fNewel[0],y0+.62,fNewel[1],.09,P('bronze'),1,8);
  }
 });
 if(svWalkOn()){
  const f=at(0,0),t=at(run,0);
  KWALK.strip({a:svWP(f[0],y0,f[1]),b:svWP(t[0],y1,t[1]),w:fw,name:'freedman-stair',tag:'stair:'+CURKEY});
 }
 SV_STAIR.n++;
 return {w:fw,run,foot:at(0,0),top:at(run,0)};
}

/* Compound Giant (0.60 m basalt risers) + human freedman (0.20 m travertine steps) dual-tread stair registered on KWALK */
function vrCompoundStair(x,z,y0,y1,yaw,o){
 const opt=o||{};
 const rise=y1-y0;
 if(rise<=.05)return null;
 /* Auto-align front entry stairs (`yaw ~ PI`) directly to declared Giant & Human front doors so steps never miss a portal! */
 if(!opt._direct&&CURREC&&CURREC._frontDoors&&CURREC._frontDoors.length>0&&Math.abs(Math.abs(yaw==null?0:yaw)-PI)<.25){
  const fds=CURREC._frontDoors;
  const gd=fds.find(d=>d.kind==='giant');
  const hd=fds.find(d=>d.kind==='human');
  if(gd&&hd){
   const gRes=vrCompoundStair(gd.x,z,y0,y1,yaw,Object.assign({},opt,{w:Math.max(gd.w+1.12,3.45),_direct:true}));
   vrHumanStairFlight(hd.x,z-(Math.max(3,Math.ceil(rise/.21-1e-9))%3===0?Math.max(3,Math.ceil(rise/.21-1e-9)):Math.max(3,Math.ceil(rise/.21-1e-9))+(3-(Math.max(3,Math.ceil(rise/.21-1e-9))%3)))*.30+Math.max(3,Math.ceil(rise/.20-1e-9))*.28,y0,y1,yaw,hd.w+.72);
   return gRes;
  }
  const d0=gd||hd||fds[0];
  if(d0&&Math.abs(d0.x-x)>.08){
   return vrCompoundStair(d0.x,z,y0,y1,yaw,Object.assign({},opt,{w:gd?Math.max(opt.w==null?3.0:opt.w,gd.w+1.05):Math.max(2.0,d0.w+.82),_direct:true}));
  }
 }
 const w=Math.max(opt._direct?1.8:VR_STAIR_MIN_W,opt.w==null?3.0:opt.w);
 const humanN=Math.max(3,Math.ceil(rise/.21-1e-9));
 const mult3=humanN%3===0?humanN:humanN+(3-(humanN%3));
 const giantN=Math.max(1,mult3/3);
 const hRiser=rise/mult3;
 const gRiser=rise/giantN;
 const hGoing=.30,gGoing=hGoing*3;
 const run=mult3*hGoing;
 const sideW=.68,midW=w-sideW*2;
 const ux=Math.sin(yaw==null?0:yaw),uz=Math.cos(yaw==null?0:yaw);
 const px=uz,pz=-ux;
 const at=(s,r)=>[x+ux*s+px*r,z+uz*s+pz*r];
 const yawB=Math.atan2(ux,uz);

 svNoWalk(()=>{
  for(let g=0;g<giantN;g++){
   const s0=g*gGoing,s1=(g+1)*gGoing+.02;
   const topY=y0+(g+1)*gRiser;
   const q=at((s0+s1)*.5,0);
   box('basalt',q[0],y0,q[1],midW,Math.max(.06,topY-y0-.05),s1-s0,P('basalt'),yawB);
   box('paving',q[0],topY-.05,q[1],midW+.02,.05,s1-s0+.03,P('paving'),yawB);
  }
  for(const sd of [-1,1]){
   const rOff=sd*(midW*.5+sideW*.5);
   for(let i=0;i<mult3;i++){
    const s0=i*hGoing,s1=(i+1)*hGoing+.02;
    const topY=y0+(i+1)*hRiser;
    const q=at((s0+s1)*.5,rOff);
    box('basalt',q[0],y0,q[1],sideW,Math.max(.04,topY-y0-.05),s1-s0,P('basaltDark'),yawB);
    box('travertine',q[0],topY-.05,q[1],sideW,.05,s1-s0+.02,P('travertine'),yawB);
   }
   const fNewel=at(.15,sd*(w*.5+.18));
   box('basalt',fNewel[0],y0,fNewel[1],.38,.74,.38,P('basaltDark'),yawB);
   sph('bronze',fNewel[0],y0+.82,fNewel[1],.12,P('bronze'),1,8);
  }
 });

 if(svWalkOn()){
  const f=at(0,0),t=at(run,0);
  const A=svWP(f[0],y0,f[1]),B=svWP(t[0],y1,t[1]);
  const tag='stair:'+CURKEY;
  KWALK.strip({a:A,b:B,w:w,name:'stair',tag});
  const Ppad=[[run-.15,-w*.5],[run+.45,-w*.5],[run+.45,w*.5],[run-.15,w*.5]].map(p=>{
   const q=at(p[0],p[1]);
   return svWP(q[0],y1,q[1]);
  });
  KWALK.poly({pts:Ppad,name:'landing',tag});
 }
 SV_STAIR.n++;
 return {w,run,foot:at(0,0),top:at(run,0)};
}

function vrRecordFrontDoor(kind,dw,y0){
 if(!CURREC||!CURREC._rootInv||!CURREC._frontDoors)return;
 const mRel=CURREC._rootInv.clone().multiply(CM);
 const e=mRel.elements;
 const relYaw=Math.atan2(e[8],e[10]);
 if(Math.abs(relYaw)<.16&&e[14]>1.2){
  CURREC._frontDoors.push({kind,x:e[12],y:y0,z:e[14],w:dw});
 }
}

/* Monolithic Dalab-trilithon / Shumari-ablaq Giant portal (4.45 m clear) crowned with defaced-Eye clockwise spiral & torc */
function vrGiantPortal(x,y0,z,yaw,w,h,o){
 const opt=o||{};
 const dw=w==null?2.45:w;
 const dh=Math.max(VR_GIANT_MIN_DOOR,h==null?VR_GIANT_DOOR:h);
 W(x,y0,z,yaw==null?0:yaw,()=>{
  vrRecordFrontDoor('giant',dw,y0);
  svNoWalk(()=>{
   /* Battered Tiwanaku/Dalab monolithic basalt jambs + volcanic tuff impost blocks */
   for(const sx of [-1,1]){
    box('basalt',sx*(dw*.5+.24),0,0,.48,dh*.82,.56,P('basaltDark'));
    box('tuff',sx*(dw*.5+.22),dh*.82,0,.46,dh*.18,.54,P('tuff'));
    /* Giant-cut Ogham notches up the stone jamb */
    for(let k=0;k<4;k++)box('bronze',sx*(dw*.5+.24),.85+k*.78,.29,.16,.022,.024,P('bronze'));
   }
   /* Massive stepped basalt trilithon lintel + tier-cedar hood + defaced Dalab Eye recarved with clockwise spirla */
   box('basalt',0,dh,0,dw+1.14,.46,.64,P('basaltDark'));
   box('cedar',0,dh+.46,0,dw+1.26,.16,.68,P('cedarDark'));
   vrDefacedEyeBoss(0,dh+.24,.33,0,Math.min(1.65,dw*.68),.44,{});
  });
  svLeaf(0,0,.02,0,dw,dh,{
   pair:true,
   style:opt.doorStyle||'banded',
   mk:'cedar',
   col:P('cedar'),
   locked:!!opt.locked,
   name:opt.name||'giant-portal'
  });
  door(0,0,.28,0,dw,dh,true);
 });
}

/* Escaped human freedman doorway (2.20 m clear) in Gaulish carved cedar & basalt with bronze clockwise spiral boss */
function vrHumanDoor(x,y0,z,yaw,w,h,o){
 const opt=o||{};
 const dw=w==null?1.28:w;
 const dh=Math.min(VR_HUMAN_MAX_DOOR,h==null?VR_HUMAN_DOOR:h);
 W(x,y0,z,yaw==null?0:yaw,()=>{
  vrRecordFrontDoor('human',dw,y0);
  svNoWalk(()=>{
   for(const sx of [-1,1]){
    box('basalt',sx*(dw*.5+.13),0,0,.26,.42,.40,P('basaltDark'));
    box('cedar',sx*(dw*.5+.12),.42,0,.24,dh-.28,.38,P('cedarDark'));
   }
   box('carvedWood',0,dh,0,dw+.58,.26,.44,P('cedarPale'));
   vrSpiralBoss(0,dh+.13,.23,0,.14,{mk:'bronze',backing:false});
  });
  svLeaf(0,0,.02,0,dw,dh,{
   pair:false,
   style:'plank',
   mk:'cedar',
   col:P('cedarDark'),
   locked:!!opt.locked,
   name:opt.name||'freedman-door'
  });
  if(opt.frontDoor)door(0,0,.22,0,dw,dh,true);
 });
}

/* Transparent amber/lit KGLASS window framed in Gaulish carved cedar & dark basalt sill (zero dark voids!) */
function vrDressWindow(op,t){
 const w=op.w,h=op.h;
 W(op.x,op.y,0,0,()=>{
  svNoWalk(()=>{
   box('basalt',0,0,0,w+.20,.12,t+.12,P('basaltDark'));
   box('cedar',-w*.5+.04,.09,0,.10,h-.18,t+.08,P('cedarDark'));
   box('cedar',w*.5-.04,.09,0,.10,h-.18,t+.08,P('cedarDark'));
   box('carvedWood',0,h-.10,0,w+.24,.18,t+.12,P('cedarPale'));
   if(w>=.76)pole('bronze',[0,.09,0],[0,h-.10,0],.022,P('bronze'),6);
  });
  svPane(0,.09,.01,0,Math.max(.18,w-.16),Math.max(.22,h-.18),{
   kind:op.glassKind||'amber',
   solid:false
  });
  windowAt(0,0,t*.5,0,w,h,op.y);
 });
}

/* Hybrid wall builder along local X [-L/2..L/2]:
   Gaulish timber/murus/wattle styling overlaid onto heavy battered Dalab/Shumari cyclopean & drystone substrates:
     - 'ablaq-murus' / 'murus-basalt': Battered flood-basalt & fieldstone lower massing + Four-Arm Gaulish murus gallicus
       timber-laced stone courses with horizontal tier-cedar tie-beams, vertical studs & iron-spiked header butts!
     - 'dalab-gaul':  Battered Dalab cyclopean stone & ochre rammed-earth/fret lower substrate supporting classic Gaulish
       half-timbered wattle-and-daub & carved cedar framing!
     - 'basalt-cork': Flood-basalt drystone sockel + Gaulish sprawl-oak cork, wicker wattle & daub framing! */
function vrHybridWall(L,y0,h,opens,o){
 const opt=o||{};
 const mode=opt.mode||'ablaq-murus';
 const t=opt.t==null?.58:opt.t;
 const ops=(opens||[]).slice().sort((a,b)=>a.x-b.x);
 const nc=Math.max(5,Math.round(h/.54));
 const ch=h/nc;
 const xMin=-L*.5,xMax=L*.5;

 for(let c=0;c<nc;c++){
  const cy0=y0+c*ch,cy1=cy0+ch;
  const u=c/nc;
  let mk='basalt',col=P('basalt'),dz=0;
  if(mode==='ablaq-murus'||mode==='murus-basalt'){
   dz=(1-u)*.14;
   if(c===nc-1){mk='cedar';col=P('cedarDark');dz+=.03;}
   else if(u>=.36&&c%2===1){mk='timber';col=P('cedar');dz+=.02;}
   else if(c===0||c===2){mk='rubble';col=P('rubble');}
   else{mk='basalt';col=P(c%3===0?'basaltDark':'basalt');}
  }else if(mode==='dalab-gaul'){
   dz=u<.45?(1-u/.45)*.20:0;
   if(c===0){mk='basalt';col=P('basaltDark');dz+=.03;}
   else if(c===1){mk='rammed';col=P('rammed');}
   else if(c===2){mk='dalabFret';col=P('dalabFret');}
   else if(c===nc-1||c===3){mk='cedar';col=P('cedarDark');dz+=.02;}
   else{mk=c%3===0?'wicker':'daub';col=P(c%3===0?'wicker':'daub');}
  }else{
   dz=u<.32?(1-u/.32)*.12:0;
   if(c===0||c===1){mk=c===0?'rubble':'basalt';col=P(c===0?'rubble':'basaltDark');dz+=.02;}
   else if(c===nc-1){mk='cedar';col=P('cedarDark');dz+=.02;}
   else{mk=c%2?'daub':'cork';col=P(c%2?'daub':'cork');}
  }

  let curX=xMin;
  for(const op of ops){
   const oy0=op.y,oy1=op.y+op.h;
   if(cy1<=oy0+.002||cy0>=oy1-.002)continue;
   const ox0=Math.max(xMin,op.x-op.w*.5),ox1=Math.min(xMax,op.x+op.w*.5);
   if(ox0>curX+.02){
    const segW=ox0-curX;
    svNoWalk(()=>box(mk,curX+segW*.5,cy0,0,segW,ch,t+dz,col));
   }
   curX=Math.max(curX,ox1);
  }
  if(xMax>curX+.02){
   const segW=xMax-curX;
   svNoWalk(()=>box(mk,curX+segW*.5,cy0,0,segW,ch,t+dz,col));
  }
  /* Giant four-arm murus gallicus tier-cedar cross-headers & forged iron spikes */
  if(((mode==='ablaq-murus'||mode==='murus-basalt')&&u>=.34&&c<nc-1&&c%2===1)||(mode==='dalab-gaul'&&c===3)){
   const step=1.55,nH=Math.max(2,Math.floor((L-.9)/step));
   for(let i=0;i<=nH;i++){
    const hx=-L*.5+.45+i*((L-.9)/Math.max(1,nH));
    const hitOp=ops.some(op=>cy1>op.y&&cy0<op.y+op.h&&Math.abs(hx-op.x)<op.w*.5+.24);
    if(hitOp)continue;
    svNoWalk(()=>{
     box('endgrain',hx,cy0+ch*.24,0,.24,.24,t+dz+.18,P('cedarDark'));
     box('iron',hx,cy0+ch*.32,(t+dz+.20)*.5,.06,.06,.04,P('iron'));
     box('iron',hx,cy0+ch*.32,-(t+dz+.20)*.5,.06,.06,.04,P('iron'));
    });
   }
  }
 }
 /* Vertical Gaulish oak/cedar timber wall-studs on half-timbered upper bays (dalab-gaul & basalt-cork) */
 if(mode==='dalab-gaul'||mode==='basalt-cork'){
  const yStud0=y0+h*(mode==='dalab-gaul'?.42:.30),sh=y0+h-yStud0-.06;
  if(sh>.4){
   const nSt=Math.max(2,Math.round(L/2.3));
   for(let s=1;s<nSt;s++){
    const sx=-L*.5+s*(L/nSt);
    if(ops.some(op=>op.y+op.h>yStud0&&Math.abs(sx-op.x)<op.w*.5+.26))continue;
    svNoWalk(()=>box('cedar',sx,yStud0,0,.16,sh,t+.06,P('cedarDark')));
   }
  }
 }
 for(const op of ops){
  if(op.kind==='window')vrDressWindow(op,t);
 }
 const doorOps=ops.filter(op=>op.y<=y0+.55).sort((a,b)=>a.x-b.x);
 if(!opt.noWalk){
  let wx=xMin;
  for(const op of doorOps){
   const ox0=Math.max(xMin,op.x-op.w*.5),ox1=Math.min(xMax,op.x+op.w*.5);
   if(ox0>wx+.08){
    const pw=ox0-wx;
    vrWalkPier(wx+pw*.5,y0+.02,0,pw,Math.max(.9,h-.04),t*.78);
   }
   wx=Math.max(wx,ox1);
  }
  if(xMax>wx+.08){
   const pw=xMax-wx;
   vrWalkPier(wx+pw*.5,y0+.02,0,pw,Math.max(.9,h-.04),t*.78);
  }
 }
}

/* Hollow 4-wall rectangular shell on battered cyclopean/drystone substrate with basalt & Gaulish timber corner posts */
function vrHollowBox(w,d,y0,h,o){
 const opt=o||{};
 const t=opt.t==null?.58:opt.t;
 const mode=opt.mode||'ablaq-murus';
 W(0,0,d*.5-t*.5,0,()=>vrHybridWall(w,y0,h,opt.front||[],{t,mode,noWalk:opt.noWalk}));
 W(0,0,-d*.5+t*.5,PI,()=>vrHybridWall(w,y0,h,opt.back||[],{t,mode,noWalk:opt.noWalk}));
 W(-w*.5+t*.5,0,0,-PI*.5,()=>vrHybridWall(d-t*1.9,y0,h,opt.left||[],{t,mode,noWalk:opt.noWalk}));
 W(w*.5-t*.5,0,0,PI*.5,()=>vrHybridWall(d-t*1.9,y0,h,opt.right||[],{t,mode,noWalk:opt.noWalk}));
 svNoWalk(()=>{
  for(const sx of [-1,1])for(const sz of [-1,1]){
   box('basalt',sx*(w*.5-.14),y0,sz*(d*.5-.14),.42,h*.48,.42,P('basaltDark'));
   box('cedar',sx*(w*.5-.14),y0+h*.48,sz*(d*.5-.14),.34,h*.52,.34,P('cedarDark'));
  }
 });
}

/* Hollow 16-sided Dalab/Shumari cyclopean-and-ablaq drum wall (with Giant portal at facet 0 and optional human door at facet 2!) */
function vrHollowDrum(R,y0,h,o){
 const opt=o||{};
 const sides=16;
 const mode=opt.mode||'dalab-gaul';
 const t=opt.t==null?.58:opt.t;
 const doorW=opt.doorW==null?2.45:opt.doorW;
 const doorH=Math.max(VR_GIANT_MIN_DOOR,opt.doorH==null?VR_GIANT_DOOR:opt.doorH);
 const dual=!!opt.dualScale;
 const winIndices=opt.winFacets||[4,7,10,13];
 const chord=2*R*Math.sin(PI/sides)+.08;
 const apothem=R*Math.cos(PI/sides);

 for(let i=0;i<sides;i++){
  const ang=i*(TAU/sides);
  const cx=Math.sin(ang)*(apothem-t*.45);
  const cz=Math.cos(ang)*(apothem-t*.45);
  W(cx,0,cz,ang,()=>{
   if(i===0){
    if(h>doorH+.14){
     svNoWalk(()=>box('basalt',0,y0+doorH,0,Math.max(chord,doorW+.3),h-doorH,t,P('basalt')));
    }
    vrGiantPortal(0,y0,t*.35,0,doorW,doorH,{name:opt.doorName||'drum-giant-door'});
   }else if((i===1||i===sides-1)&&doorW>chord-.20){
    const trim=(doorW-(chord-.26))*.5;
    const rem=Math.max(.24,chord-trim);
    const shift=(i===1?1:-1)*(trim*.5);
    W(shift,0,0,0,()=>vrHybridWall(rem,y0,h,[],{t,mode}));
   }else if(dual&&i===2){
    /* Secondary human-scale runaway freedman door on adjacent front-right chord! */
    const hDoorW=Math.min(1.28,chord-.36);
    vrHybridWall(chord,y0,h,[{x:0,y:y0,w:hDoorW,h:VR_HUMAN_DOOR,kind:'door'}],{t,mode});
    vrHumanDoor(0,y0,t*.35,0,hDoorW,VR_HUMAN_DOOR,{name:(opt.doorName||'drum')+'-freedman-door'});
   }else{
    const hasWin=winIndices.indexOf(i)>=0;
    const ops=hasWin?[{
     x:0,y:y0+Math.min(2.15,h*.38),w:Math.min(.96,chord*.54),h:Math.min(1.65,h*.36),
     kind:'window',glassKind:opt.glassKind||'amber'
    }]:[];
    vrHybridWall(chord,y0,h,ops,{t,mode});
   }
  });
 }
 /* Interior ring of Giant tier-cedar posts + elevated human council gallery rim on large drums */
 if(R>=5.6){
  const pR=R*.60,nP=8;
  svNoWalk(()=>{
   for(let k=0;k<nP;k++){
    const a=(k+.5)*(TAU/nP);
    cyl('cedar',Math.sin(a)*pR,y0,Math.cos(a)*pR,.18,h+.55,P('cedarDark'),10,.15,false);
   }
   ring('cedar',0,y0+h-.14,0,pR,.14,P('cedar'),PI*.5,0,0,16);
  });
 }
}

/* Steep Gaulish giant-fern / reed conical thatch roof crowning a Dalab/Shumari stone drum */
function vrConicalGaulRoof(R,y0,roofH,o){
 const opt=o||{};
 const sides=16;
 const mk=opt.mk||'thatch';
 const col=opt.col==null?P(mk==='slate'?'slate':(mk==='turf'?'turf':'thatchFern')):opt.col;
 const eaveR=R+(opt.overhang==null?.82:opt.overhang);
 svNoWalk(()=>{
  /* Heavy Gaulish tier-cedar wall-plate ring & basalt corbel course beneath the thatch eaves */
  cyl('basalt',0,y0-.24,0,R+.22,.14,P('basaltDark'),sides,R+.28,false);
  cyl('cedar',0,y0-.10,0,R+.28,.14,P('cedarDark'),sides,R+.34,false);
  /* Steep Gaulish thatch cone + radiating tier-cedar rafters (sealed overlap) */
  cyl(mk,0,y0+.02,0,eaveR,.32,P('thatch'),sides,eaveR-.16,false);
  cyl(mk,0,y0+.30,0,eaveR-.14,roofH*.50,col,sides,eaveR*.54,false);
  cone(mk,0,y0+roofH*.50,0,eaveR*.56,roofH*.52,col,sides);
  for(let i=0;i<sides;i++){
   const a=i*(TAU/sides);
   pole('cedar',[Math.sin(a)*(R-.10),y0+.12,Math.cos(a)*(R-.10)],[Math.sin(a)*(eaveR+.10),y0-.12,Math.cos(a)*(eaveR+.10)],.068,P('cedarDark'),6);
  }
  /* Forge/hearth louvered smoke-hood + Freedman's Torc & clockwise spirla finial */
  const topY=y0+roofH;
  cyl('wicker',0,topY-.38,0,.68,.42,P('wicker'),10,.52,false);
  cone('bronze',0,topY+.04,0,.78,.28,P('bronze'),10);
  pole('bronze',[0,topY+.30,0],[0,topY+1.05,0],.042,P('bronze'),8);
  vrTorcBoss(0,topY+.88,0,0,.28,{mk:'gold'});
  vrSpiralBoss(0,topY+1.16,0,0,.28,{mk:'gold',backing:false});
  if(opt.smoke!==false&&typeof SMOKES!=='undefined'){
   const sp=new THREE.Vector3(0,topY+.42,0).applyMatrix4(CM);
   SMOKES.push({x:sp.x,y:sp.y,z:sp.z,s:.75});
  }
  /* Oversized Gaulish gable-horn porch canopy tucked cleanly (-0.42 m) into the main thatch cone */
  if(opt.porch!==false){
   const pw=opt.porchW==null?3.65:opt.porchW;
   const pd=opt.porchD==null?1.75:opt.porchD;
   const py=opt.porchY==null?y0+.28:opt.porchY;
   for(const sx of [-1,1]){
    box('basalt',sx*(pw*.5-.20),opt.plinthY==null?0:opt.plinthY,R+pd-.22,.42,.75,.42,P('basaltDark'));
    pole('carvedWood',[sx*(pw*.5-.20),(opt.plinthY==null?0:opt.plinthY)+.75,R+pd-.22],[sx*(pw*.5-.20),py,R+pd-.22],.14,P('cedarDark'),8);
   }
   box('cedar',0,py-.12,R+pd*.5-.10,pw,.20,pd+.36,P('cedar'));
   const prd=pd+1.15,ph=.78,ptilt=Math.atan2(ph,pw*.5);
   const pdDrop=.22*(ph/(pw*.5));
   const psl=Math.hypot(pw*.5+.22,ph+pdDrop)+.05;
   W(0,py+.06,R+pd*.5-.35,0,()=>{
    for(const sx of [-1,1]){
     WX(sx*(pw*.5+.22)*.5,(ph-pdDrop)*.5,0,0,0,-sx*ptilt,()=>box(mk,0,0,0,psl,.18,prd,col));
    }
    WX(0,0,prd*.5-.20,0,-PI*.5,0,()=>{
     prism('daub',[[-pw*.46,0],[pw*.46,0],[0,ph-.04]],-.10,.10,P('daub'));
    });
    /* Crossed Giant cedar gable horns + clockwise spiral boss */
    pole('carvedWood',[-.62,ph-.06,prd*.5-.02],[.28,ph+.64,prd*.5-.02],.055,P('cedarPale'),6);
    pole('carvedWood',[.62,ph-.06,prd*.5-.02],[-.28,ph+.64,prd*.5-.02],.055,P('cedarPale'),6);
    vrSpiralBoss(0,ph*.42,prd*.5+.02,0,.21,{mk:'bronze'});
   });
  }
 });
}

/* Sloped lean-to / breacan awning helper along Z from (zBack, yBack) down to (zFront, yFront) */
function vrLeanToRoof(w,zBack,zFront,yBack,yFront,o){
 const opt=o||{};
 const mk=opt.mk||'tartan';
 const col=opt.col==null?P(mk):opt.col;
 const th=opt.th==null?.10:opt.th;
 const eave=opt.eave==null?.22:opt.eave;
 const backPad=.06;
 const dz=zFront-zBack,dy=yBack-yFront;
 const L0=Math.hypot(dz,dy);
 const tilt=Math.atan2(dy,dz);
 const span=L0+backPad+eave;
 const sMid=(L0+eave-backPad)*.5;
 const cz=zBack+Math.cos(tilt)*sMid;
 const cy=yBack-Math.sin(tilt)*sMid;
 svNoWalk(()=>{
  WX(0,cy,cz,0,tilt,0,()=>box(mk,0,0,0,w,th,span,col));
 });
}

/* Steep Gaulish cedar-and-thatch / slate gable roof with flush triangular wattle-and-daub tympanum & crossed gable-horns */
function vrGaulGableRoof(w,d,y0,rise,o){
 const opt=o||{};
 const mk=opt.mk||'thatch';
 const col=opt.col==null?P(mk==='slate'?'slate':(mk==='turf'?'turf':'thatch')):opt.col;
 const ov=opt.overhang==null?.68:opt.overhang;
 const rd=d+ov*2;
 const halfWall=w*.5;
 const tilt=Math.atan2(rise,halfWall);
 const dropEave=ov*(rise/halfWall);
 const halfSpan=halfWall+ov;
 const slopeLen=Math.hypot(halfSpan,rise+dropEave)+.08;
 svNoWalk(()=>{
  /* Gaulish tier-cedar wall-plate beam under the overhanging eaves */
  box('cedar',0,y0-.18,0,w+.24,.18,d+.24,P('cedarDark'));
  for(const sz of [-1,1]){
   const gz=sz*(d*.5-.22);
   /* Flush triangular prism gable tympanum (zero stepped sawtooth spandrels peeking through roof!) */
   WX(0,y0,gz,0,-PI*.5,0,()=>{
    prism('daub',[[-halfWall+.04,0],[halfWall-.04,0],[0,rise-.04]],-.18,.18,P('daub'));
   });
   /* Gaulish half-timber king-post, tie-beam & side struts strictly below the roof line */
   box('cedar',0,y0,gz,.24,.18,.40,P('cedarDark'));
   box('cedar',0,y0+.18,gz,.22,Math.max(.2,rise-.28),.40,P('cedarDark'));
   for(const sx of [-1,1]){
    const stX=sx*halfWall*.44,stH=Math.max(.2,rise*.52-.12);
    box('cedar',stX,y0+.18,gz,.16,stH,.38,P('cedarDark'));
    /* Raking cedar bargeboards along both verge edges */
    const bz=sz*(rd*.5-.10);
    beam('cedar',[sx*halfSpan,y0-dropEave+.02,bz],[0,y0+rise+.05,bz],.15,P('cedarDark'),false,4,.20);
   }
   /* Crossed Gaulish cedar gable horns with carved boar-tusk tips & clockwise bronze spirla at both peaks */
   const pkZ=gz+sz*(ov-.08);
   pole('carvedWood',[-.58,y0+rise-.12,pkZ],[.28,y0+rise+.64,pkZ],.055,P('cedarPale'),6);
   pole('carvedWood',[.58,y0+rise-.12,pkZ],[-.28,y0+rise+.64,pkZ],.055,P('cedarPale'),6);
   sph('bone',.30,y0+rise+.66,pkZ,.048,P('bone'),1,8);
   sph('bone',-.30,y0+rise+.66,pkZ,.048,P('bone'),1,8);
   vrSpiralBoss(0,y0+rise*.42,gz+sz*.22,sz>0?0:PI,Math.min(.34,rise*.17),{mk:'gold'});
  }
  const midY=y0+(rise-dropEave)*.5;
  for(const sx of [-1,1]){
   WX(sx*halfSpan*.5,midY,0,0,0,-sx*tilt,()=>box(mk,0,0,0,slopeLen,.20,rd,col));
  }
  box('timber',0,y0+rise+.02,0,.34,.22,rd+.10,P('timber'));
 });
}

/* Paired dual-scale Giant (4.45 m) + human freedman (2.20 m) front entry assembly */
function vrDualPortal(giantX,humanX,y0,z,o){
 const opt=o||{};
 vrGiantPortal(giantX,y0,z,0,opt.giantW==null?2.45:opt.giantW,opt.giantH==null?VR_GIANT_DOOR:opt.giantH,{name:opt.giantName||'dual-giant-door'});
 vrHumanDoor(humanX,y0,z,0,opt.humanW==null?1.28:opt.humanW,opt.humanH==null?VR_HUMAN_DOOR:opt.humanH,{name:opt.humanName||'dual-freedman-door'});
}

/* Heavy flood-basalt, rubble & ironstone-capped chimney stack with warm hearth smoke */
function vrChimney(x,y0,z,h){
 svNoWalk(()=>{
  box('basalt',x,y0,z,.86,h*.68,.86,P('basaltDark'));
  box('rubble',x,y0+h*.68,z,.88,h*.32,.88,P('rubble'));
  box('ironstone',x,y0+h,z,.98,.16,.98,P('ironstone'));
  if(typeof SMOKES!=='undefined'){
   const sp=new THREE.Vector3(x,y0+h+.28,z).applyMatrix4(CM);
   SMOKES.push({x:sp.x,y:sp.y,z:sp.z,s:.68});
  }
 });
}
