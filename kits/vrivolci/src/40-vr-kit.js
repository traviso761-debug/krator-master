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

function vrBindRec(d){
 if(!CURREC||!d)return;
 CURREC.giant=d.giant==null?true:!!d.giant;
 CURREC.dualScale=!!d.dualScale;
 CURREC.solidMarker=!!d.solidMarker;
 CURREC.vaultH=d.vaultH==null?(CURREC.giant?VR_GIANT_VAULT:3.4):d.vaultH;
 CURREC.walkTargets=[];
 CURREC.sockets=[];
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

/* Shumari/Dalab battered polygonal flood-basalt ishigaki plinth + travertine quoin coping + walkable flagstone slab */
function vrIshigakiPlinth(w,d,h,o){
 const opt=o||{};
 if(h<=.04)return;
 svNoWalk(()=>{
  box('rubble',0,0,0,w+.48,h*.42,d+.48,P('rubble'));
  box('basalt',0,h*.38,0,w+.24,h*.44,d+.24,P('basalt'));
  box('travertine',0,h*.80,0,w+.12,h*.20,d+.12,P('travShade'));
  for(const sx of [-1,1])for(const sz of [-1,1]){
   box('travertine',sx*(w*.5+.04),0,sz*(d*.5+.04),.38,h,.38,P('travertine'));
  }
 });
 box('paving',0,0,0,w,h,d,opt.floorCol||P('paving'));
}

/* Circular 16-gon Dalab/Shumari battered cyclopean-and-ablaq drum plinth + walkable interior floor */
function vrDrumPlinth(R,h){
 svNoWalk(()=>{
  cyl('rubble',0,0,0,R+.44,h*.48,P('rubble'),16,R+.24,false);
  cyl('basalt',0,h*.45,0,R+.24,h*.38,P('basalt'),16,R+.10,false);
  cyl('travertine',0,h*.82,0,R+.12,h*.18,P('travertine'),16,R+.04,false);
 });
 const sIn=R*1.42;
 box('paving',0,0,0,sIn,h,sIn,P('paving'));
 W(0,0,0,PI*.25,()=>box('paving',0,0,0,sIn,h,sIn,P('paving')));
}

/* Compound Giant (0.60 m basalt risers) + human freedman (0.20 m travertine steps) dual-tread stair registered on KWALK */
function vrCompoundStair(x,z,y0,y1,yaw,o){
 const opt=o||{};
 const rise=y1-y0;
 if(rise<=.05)return null;
 const w=Math.max(VR_STAIR_MIN_W,opt.w==null?3.0:opt.w);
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

/* Monolithic Dalab-trilithon / Shumari-ablaq Giant portal (4.45 m clear) crowned with defaced-Eye clockwise spiral & torc */
function vrGiantPortal(x,y0,z,yaw,w,h,o){
 const opt=o||{};
 const dw=w==null?2.45:w;
 const dh=Math.max(VR_GIANT_MIN_DOOR,h==null?VR_GIANT_DOOR:h);
 W(x,y0,z,yaw==null?0:yaw,()=>{
  svNoWalk(()=>{
   /* Battered Tiwanaku/Dalab monolithic basalt jambs + travertine impost blocks */
   for(const sx of [-1,1]){
    box('basalt',sx*(dw*.5+.22),0,0,.44,dh*.78,.54,P('basalt'));
    box('travertine',sx*(dw*.5+.20),dh*.78,0,.42,dh*.22,.52,P('travertine'));
    /* Giant-cut Ogham notches up the stone jamb */
    for(let k=0;k<4;k++)box('bronze',sx*(dw*.5+.22),.85+k*.78,.28,.16,.022,.024,P('bronze'));
   }
   /* Massive stepped trilithon lintel + defaced Dalab Eye recarved with clockwise spirla */
   box('basalt',0,dh,0,dw+1.08,.44,.62,P('basaltDark'));
   box('ironstone',0,dh+.44,0,dw+1.22,.16,.66,P('ironstone'));
   vrDefacedEyeBoss(0,dh+.24,.32,0,Math.min(1.65,dw*.68),.44,{});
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

/* Escaped human freedman doorway (2.20 m clear) in ablaq & carved cedar with bronze clockwise spiral boss */
function vrHumanDoor(x,y0,z,yaw,w,h,o){
 const opt=o||{};
 const dw=w==null?1.28:w;
 const dh=Math.min(VR_HUMAN_MAX_DOOR,h==null?VR_HUMAN_DOOR:h);
 W(x,y0,z,yaw==null?0:yaw,()=>{
  svNoWalk(()=>{
   for(const sx of [-1,1])box('travertine',sx*(dw*.5+.12),0,0,.24,dh+.14,.38,P('travertine'));
   box('ironstone',0,dh,0,dw+.56,.26,.42,P('ironstone'));
   vrSpiralBoss(0,dh+.13,.22,0,.14,{mk:'bronze',backing:false});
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

/* Transparent amber/lit KGLASS window framed in joggled ablaq & cedar (zero dark voids!) */
function vrDressWindow(op,t){
 const w=op.w,h=op.h;
 W(op.x,op.y,0,0,()=>{
  svNoWalk(()=>{
   box('travertine',0,0,0,w+.18,.12,t+.10,P('travShade'));
   box('basalt',-w*.5+.04,.09,0,.10,h-.18,t+.06,P('basalt'));
   box('basalt',w*.5-.04,.09,0,.10,h-.18,t+.06,P('basalt'));
   box('ironstone',0,h-.10,0,w+.22,.18,t+.10,P('ironstone'));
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
   modes:
     - 'ablaq-murus': Shumari horizontal ablaq (flood-basalt + cream travertine + crimson ironstone) lower courses
                      topped with Gaulish murus-gallicus tier-cedar tie-beam headers & iron spikes!
     - 'dalab-gaul':  Dalab battered cyclopean basalt + ochre rammed-earth/fret lower courses topped with cedar murus cribbing!
     - 'basalt-cork': Flood-basalt & sprawl-oak cork-bark/daub artisan framing! */
function vrHybridWall(L,y0,h,opens,o){
 const opt=o||{};
 const mode=opt.mode||'ablaq-murus';
 const t=opt.t==null?.58:opt.t;
 const ops=(opens||[]).slice().sort((a,b)=>a.x-b.x);
 const nc=Math.max(4,Math.round(h/.52));
 const ch=h/nc;
 const xMin=-L*.5,xMax=L*.5;

 for(let c=0;c<nc;c++){
  const cy0=y0+c*ch,cy1=cy0+ch;
  const u=c/nc;
  let mk='basalt',col=P('basalt'),dz=0;
  if(mode==='ablaq-murus'){
   if(u>=.68){mk=c%2===0?'rubble':'cedar';col=P(c%2===0?'rubble':'cedar');dz=.02;}
   else if(c%4===1){mk='travertine';col=P('travertine');dz=.012;}
   else if(c%4===3){mk='ironstone';col=P('ironstone');dz=.010;}
   else{mk='basalt';col=P('basalt');}
  }else if(mode==='dalab-gaul'){
   /* Battered Dalab cyclopean & ochre rammed-earth lower massing stepping inward as u rises, topped by Gaulish cedar cribbing */
   dz=(1-u)*.16;
   if(u>=.70){mk=c%2===0?'cedar':'rubble';col=P(c%2===0?'cedar':'rubble');}
   else if(c===2){mk='dalabFret';col=P('dalabFret');}
   else if(c%2===1){mk='rammed';col=P('rammed');}
   else{mk='basalt';col=P('basalt');}
  }else{
   if(c===0||c===1){mk='basalt';col=P('basalt');dz=.02;}
   else if(c===nc-1){mk='cedar';col=P('cedarDark');dz=.02;}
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
  /* Giant four-arm murus gallicus tier-cedar tie-beam headers & iron spikes in the upper Gaulish frieze band */
  if(u>=.62&&c<nc-1&&c%2===1){
   const step=1.55,nH=Math.max(2,Math.floor((L-.9)/step));
   for(let i=0;i<=nH;i++){
    const hx=-L*.5+.45+i*((L-.9)/Math.max(1,nH));
    const hitOp=ops.some(op=>cy1>op.y&&cy0<op.y+op.h&&Math.abs(hx-op.x)<op.w*.5+.24);
    if(hitOp)continue;
    svNoWalk(()=>{
     box('endgrain',hx,cy0+ch*.26,0,.24,.24,t+dz+.18,P('cedarDark'));
     box('iron',hx,cy0+ch*.34,(t+dz+.20)*.5,.06,.06,.04,P('iron'));
     box('iron',hx,cy0+ch*.34,-(t+dz+.20)*.5,.06,.06,.04,P('iron'));
    });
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

/* Hollow 4-wall rectangular shell on Dalab/Shumari substrate with corner monolith quoins */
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
   box('basalt',sx*(w*.5-.14),y0,sz*(d*.5-.14),.36,h*.65,.36,P('basaltDark'));
   box('travertine',sx*(w*.5-.14),y0+h*.65,sz*(d*.5-.14),.34,h*.35,.34,P('travertine'));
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
  /* Shumari/Dalab stepped travertine-and-ironstone stone cornice transition ring beneath the Gaulish thatch eaves! */
  cyl('travertine',0,y0-.24,0,R+.26,.16,P('travertine'),sides,R+.32,false);
  cyl('ironstone',0,y0-.08,0,R+.32,.12,P('ironstone'),sides,R+.36,false);
  /* Steep Gaulish thatch cone + radiating tier-cedar rafters */
  cyl(mk,0,y0+.04,0,eaveR,.32,P('thatch'),sides,eaveR-.16,false);
  cyl(mk,0,y0+.34,0,eaveR-.14,roofH*.48,col,sides,eaveR*.54,false);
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
  /* Oversized Gaulish gable-horn porch canopy over the Giant portal */
  if(opt.porch!==false){
   const pw=opt.porchW==null?3.65:opt.porchW;
   const pd=opt.porchD==null?1.75:opt.porchD;
   const py=y0+.28;
   for(const sx of [-1,1]){
    box('basalt',sx*(pw*.5-.20),opt.plinthY==null?0:opt.plinthY,R+pd-.22,.42,.75,.42,P('basaltDark'));
    pole('carvedWood',[sx*(pw*.5-.20),(opt.plinthY==null?0:opt.plinthY)+.75,R+pd-.22],[sx*(pw*.5-.20),py,R+pd-.22],.14,P('cedarDark'),8);
   }
   box('cedar',0,py-.12,R+pd*.5-.10,pw,.20,pd+.36,P('cedar'));
   for(const sx of [-1,1]){
    WX(sx*pw*.27,py+.42,R+pd*.5-.08,0,0,-sx*.58,()=>box(mk,0,0,0,pw*.64,.18,pd+.48,col));
   }
   /* Crossed Giant cedar gable horns + clockwise spiral boss */
   pole('carvedWood',[-.62,py+.68,R+pd+.14],[.28,py+1.38,R+pd+.14],.055,P('cedarPale'),6);
   pole('carvedWood',[.62,py+.68,R+pd+.14],[-.28,py+1.38,R+pd+.14],.055,P('cedarPale'),6);
   vrSpiralBoss(0,py+.52,R+pd+.16,0,.22,{mk:'bronze'});
  }
 });
}

/* Steep Gaulish cedar-and-thatch / slate gable roof with crossed gable-horns crowning a rectangular ablaq/cyclopean hall */
function vrGaulGableRoof(w,d,y0,rise,o){
 const opt=o||{};
 const mk=opt.mk||'thatch';
 const col=opt.col==null?P(mk==='slate'?'slate':(mk==='turf'?'turf':'thatch')):opt.col;
 const ov=opt.overhang==null?.68:opt.overhang;
 const rw=w+ov*2,rd=d+ov*2;
 const halfW=rw*.5;
 const slopeLen=Math.hypot(halfW,rise)+.16;
 const tilt=Math.atan2(rise,halfW);
 svNoWalk(()=>{
  /* Shumari-style ablaq travertine/ironstone cornice band under the Gaulish roof plate */
  box('travertine',0,y0-.18,0,w+.24,.18,d+.24,P('travertine'));
  for(const sz of [-1,1]){
   const gz=sz*(d*.5-.22);
   for(let k=0;k<5;k++){
    const f0=k/5,f1=(k+1)/5;
    const bw=w*(1-(f0+f1)*.5);
    if(bw>.25)box(k%2?'cedar':'daub',0,y0+f0*rise,gz,bw,(f1-f0)*rise+.03,.36,P(k%2?'cedarDark':'daub'));
   }
   /* Crossed Gaulish cedar gable horns with carved boar-tusk tips & clockwise bronze spirla at both peaks */
   const pkZ=gz+sz*(ov+.06);
   pole('carvedWood',[-.58,y0+rise-.18,pkZ],[.28,y0+rise+.58,pkZ],.055,P('cedarPale'),6);
   pole('carvedWood',[.58,y0+rise-.18,pkZ],[-.28,y0+rise+.58,pkZ],.055,P('cedarPale'),6);
   sph('bone',.30,y0+rise+.60,pkZ,.048,P('bone'),1,8);
   sph('bone',-.30,y0+rise+.60,pkZ,.048,P('bone'),1,8);
   vrSpiralBoss(0,y0+rise*.46,gz+sz*.22,sz>0?0:PI,Math.min(.34,rise*.18),{mk:'gold'});
  }
  for(const sx of [-1,1]){
   WX(sx*halfW*.5,y0+rise*.5,0,0,0,-sx*tilt,()=>box(mk,0,0,0,slopeLen,.20,rd,col));
  }
  box('timber',0,y0+rise-.05,0,.34,.22,rd+.10,P('timber'));
 });
}

/* Paired dual-scale Giant (4.45 m) + human freedman (2.20 m) front entry assembly */
function vrDualPortal(giantX,humanX,y0,z,o){
 const opt=o||{};
 vrGiantPortal(giantX,y0,z,0,opt.giantW==null?2.45:opt.giantW,opt.giantH==null?VR_GIANT_DOOR:opt.giantH,{name:opt.giantName||'dual-giant-door'});
 vrHumanDoor(humanX,y0,z,0,opt.humanW==null?1.28:opt.humanW,opt.humanH==null?VR_HUMAN_DOOR:opt.humanH,{name:opt.humanName||'dual-freedman-door'});
}

/* Heavy basalt-and-ironstone chimney stack with warm hearth smoke */
function vrChimney(x,y0,z,h){
 svNoWalk(()=>{
  box('basalt',x,y0,z,.84,h*.72,.84,P('basalt'));
  box('travertine',x,y0+h*.72,z,.88,h*.28,.88,P('travertine'));
  box('ironstone',x,y0+h,z,.98,.16,.98,P('ironstone'));
  if(typeof SMOKES!=='undefined'){
   const sp=new THREE.Vector3(x,y0+h+.28,z).applyMatrix4(CM);
   SMOKES.push({x:sp.x,y:sp.y,z:sp.z,s:.68});
  }
 });
}
