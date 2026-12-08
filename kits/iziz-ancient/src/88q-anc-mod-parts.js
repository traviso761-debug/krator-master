/* ================================================================= ANCIENT IZIZ: Modular Parts, Crowns & Lifecycle Dressings (88q)
   [draw]. Renders IZANC_MOD crowns, fenestration bands, hollow lower-storey lobby cores, lifecycle dressings
   ('rehab', 'reclaimed', 'intact', 'ruined'), and the mini-tripodMarket of sagging Iziz-orange cloth awnings & stalls. */

const ANCM_HEX={
 ceramic_white:{shell:0xeeebe5,trim:0xdcb474,accent:0xe3a02e,tex:'p'},
 warm_sand:    {shell:0xe6bd7e,trim:0xcf9d5b,accent:0xd8893c,tex:'p'},
 saffron_panel:{shell:0xeeebe5,trim:0xe3a02e,accent:0xe8752a,tex:'p'},
 brut_sandstone:{shell:0xb9a58a,trim:0x9c8b70,accent:0xd4a05a,tex:'c'},
 ochre_gold:   {shell:0xe2ab5e,trim:0xbf8a44,accent:0xf1dba6,tex:'p'}
};

function ancmColors(H){
 const pal=ANCM_HEX[H.style.shell_palette]||ANCM_HEX.warm_sand;
 const mode=H.style.mode,worn=mode!=='intact';
 let baseMat=tsand(pal.shell,pal.tex);
 if(mode==='ruined'||mode==='reclaimed')baseMat=rustify(baseMat);
 const trimMat=mode==='ruined'?MAT.rust:tsand(pal.trim,'p');
 const accHex=pal.accent;
 return{
  mode,worn,pal,
  shellMat:baseMat,
  trimMat,
  glassMat:mode==='intact'?MAT.glass:(mode==='rehab'?MAT.winIntact:MAT.winDead),
  shellC:vC(pal.shell),
  trimC:vC(pal.trim),
  accC:vC(accHex),
  orangeC:vC(0xe07a2a),
  saffronC:vC(0xe3a02e),
  timberC:izsC(0xb88c58),
  plasterC:vC(0xe8dfd0),
  mullItem:worn?'mullR':'mullW',
  ringItem:mode==='ruined'?'ringR':'ringW',
  strutItem:worn?'strutR':'strutW',
  postItem:worn?'postR':'postW'
 };
}

/* Local fallbacks for altSweep & mullions when bundled without full Ancients megastructure helpers */
function ancmSweep(pts,rFn,nr,hole){
 if(typeof altSweep==='function')return altSweep(pts,rFn,nr,hole);
 const N=pts.length-1,X=new THREE.Vector3(1,0,0),Z=new THREE.Vector3(0,0,1);
 const fr=pts.map((p,i)=>{const a=pts[Math.max(0,i-1)],b=pts[Math.min(N,i+1)];
  const t=new THREE.Vector3(b[0]-a[0],b[1]-a[1],b[2]-a[2]).normalize();
  const n=new THREE.Vector3().crossVectors(t,Math.abs(t.x)>.9?Z:X).normalize();return[n,new THREE.Vector3().crossVectors(t,n)];});
 return gridSurface((u,v)=>{const i=Math.min(N,Math.round(v*N)),th=u*TAU,r=rFn(i/N),F=fr[i],p=pts[i];
  const c=Math.cos(th)*r,s=Math.sin(th)*r;
  return[p[0]+F[0].x*c+F[1].x*s,p[1]+F[0].y*c+F[1].y*s,p[2]+F[0].z*c+F[1].z*s];},nr==null?8:nr,N,{uS:2,vS:N/3,hole});
}
function ancmMullions(gx,gy,gz,r,h,n,d){
 if(typeof mullions==='function'){mullions(gx,gy,gz,r,h,n,d);return;}
 const it=d>0?'mullR':'mullW';
 for(let k=0;k<n;k++){const th=k/n*TAU;kput(it,[gx+r*Math.cos(th),gy+h/2,gz+r*Math.sin(th)],qEuler(0,-th,0),[.28,h,.28],null);}
}

/* Dress planned KratorInteriors stairs with side stringers, handrails, and solid treads on narrow ship-ladders */
function ancmDressIxStairs(H,col){
 if(!H.interior||typeof VHOLLOW==='undefined'||!VHOLLOW.plans)return;
 const inst=VHOLLOW.plans[H.interior.key];if(!inst||!inst.buildings)return;
 const stC=col.mode==='intact'?col.trimC:col.timberC,rlC=col.accC;
 const it=col.mode==='intact'?'vStone':'vWood';
 for(const Bd of inst.buildings){
  for(const S of Bd.stairs||[]){
   if(!S.foot||!S.top||!S.dir)continue;
   const d=S.dir,side=[-d[1],d[0]],hw=S.w*.5+.04;
   for(const sg of[-1,1]){
    const ox=side[0]*sg*hw,oz=side[1]*sg*hw;
    vBeam([S.foot[0]+ox,S.y0+.12,S.foot[1]+oz],[S.top[0]+ox,S.y1-.06,S.top[1]+oz],.14,stC,it);
    vBeam([S.foot[0]+ox,S.y0+.96,S.foot[1]+oz],[S.top[0]+ox,S.y1+.88,S.top[1]+oz],.06,rlC,it);
    vB(it,S.foot[0]+ox,S.y0,S.foot[1]+oz,.07,.96,.07,0,stC);
    vB(it,S.top[0]+ox,S.y1,S.top[1]+oz,.07,.88,.07,0,stC);
   }
   if(S.kind!=='stair'){
    const rise=S.y1-S.y0,n=Math.max(10,Math.round(rise/.22));
    for(let i=1;i<n;i++){
     const f=i/n;
     vB(it,S.foot[0]+(S.top[0]-S.foot[0])*f,S.y0+rise*f-.04,S.foot[1]+(S.top[1]-S.foot[1])*f,S.w,.05,.18,S.ry,stC);
    }
   }
  }
 }
}

/* Punch an open ground-level portal mouth in curved outer shells so the street lobby door & hollow rooms are unobstructed */
function ancmPortalCut(x,y,z,cx,zf,hw,hh){
 return y<hh&&z>zf-2.6&&Math.abs(x-cx)<hw;
}

/* Emit a single facade window/cell according to lifecycle mode & glaze slot */
function ancmPutWin(H,col,x,y,z,nx,nz,w,h,seedSalt){
 const mode=col.mode,glz=H.slots['glaze.0'],q=qFacing([nx,0,nz]);
 const roll=Math.abs(Math.sin(x*12.7+y*7.3+z*5.1+seedSalt*1.9))*43758.5453%1;
 if(glz==='glaze_porthole_band'){
  const r=Math.min(w,h)*.45;
  kput(mode==='intact'?'ovalI':'ovalD',[x,y,z],q,[r,r,.55],null);
  if(mode==='intact'&&roll<.45)kput('dot',[x-nx*.08,y,z-nz*.08],q,[r*.85,r*.85,.3],roll<.22?CYAN:WARM);
  else if(mode==='rehab'&&roll<.38)kput('dot',[x-nx*.08,y,z-nz*.08],q,[r*.85,r*.85,.3],WARM);
  else if(mode==='reclaimed'&&roll<.22)kput('vEmber',[x-nx*.1,y-.15,z-nz*.1],q,[r*.7,.22,.22],null);
  return;
 }
 if(mode==='intact'){
  kput('cell',[x,y,z],q,[w,h,.45],roll<.35?CYAN.clone().multiplyScalar(.85):roll<.72?WARM.clone().multiplyScalar(.8):new THREE.Color(0x162a3c));
  if(glz==='glaze_mullion_dark'||glz==='glaze_ribbon_collar'){
   kput('mullW',[x+nz*(w*.38),y,z-nx*(w*.38)],q,[.18,h+.12,.26],col.trimC);
  }
 }else if(mode==='rehab'){
  if(roll<.42)kput('cell',[x,y,z],q,[w,h,.45],WARM.clone().multiplyScalar(.78));
  else kput('cellD',[x,y,z],q,[w,h,.45],null);
  if(roll>.82){
   /* Settler timber shutter / corrugated patch over an old opening */
   kput(roll>.91?'vCorr':'tplank',[x+nx*.1,y,z+nz*.1],q,[w*1.05,h*1.02,.1],roll>.91?null:col.timberC);
  }
 }else if(mode==='reclaimed'){
  if(roll<.26){
   kput('cell',[x,y,z],q,[w*.9,h*.85,.45],WARM.clone().multiplyScalar(.95));
   kput('vEmber',[x+nx*.08,y-h*.32,z+nz*.08],q,[w*.55,.16,.24],null);
  }else{
   kput('cellD',[x,y,z],q,[w,h,.45],null);
  }
 }else{
  if(roll<.72)kput('cellD',[x,y,z],q,[w,h,.45],null);
 }
}

/* Push crown geometry into shellGeos/trimGeos and instanced finials/lanterns */
function ancmAddCrown(H,col,shellGeos,trimGeos,G,cx,topY,cz,rCrown,crownH){
 if(crownH<=.2)return;
 const crId=H.slots['F.crown'],mode=col.mode,broken=mode==='ruined';
 if(broken)return; /* Ruined buildings have jagged broken tops instead of intact crowns */
 const dHole=mode==='reclaimed'?.35:mode==='rehab'?.14:0;

 if(crId==='crown_petal'){
  const nP=6,rb=Math.max(1.2,rCrown*.56),hp=Math.max(1.6,crownH),pw=Math.max(1.1,rCrown*.68);
  for(let i=0;i<nP;i++){
   if(mode==='reclaimed'&&i===2)continue;
   const pg=petalGeo(rb,hp,pw,rCrown*.22,.55,dHole>0?(u,v)=>fbm(u*3+i,v*4,H.seed%97+i,2)<.25*dHole:null);
   pg.rotateY(-i/nP*TAU);pg.translate(cx,topY,cz);
   trimGeos.push(pg);
  }
  const gl=lathe({rFn:yy=>rb*.88*Math.pow(clamp(1-Math.pow(yy/(hp*.68),2),0,1),.6),H:Math.max(.8,hp*.68),nu:20,nv:5});
  mesh(gl,col.glassMat,G,cx,topY+.15,cz);
  if(mode==='intact')kput('finial',[cx,topY+hp*.82,cz],null,[.55,.95,.55],null);
 }else if(crId==='crown_lattice_dome'){
  const dh=Math.max(1.5,crownH);
  const dg=lathe({
   rFn:yy=>rCrown*.86*Math.pow(clamp(1-Math.pow(yy/dh,2),0,1),.55),
   H:dh,flutes:10,amp:.08,nu:36,nv:8,
   hole:(u,yy)=>Math.cos(u*TAU*10)<.28&&yy>dh*.16&&yy<dh*.78
  });
  dg.translate(cx,topY,cz);trimGeos.push(dg);
  const gl=lathe({rFn:yy=>rCrown*.80*Math.pow(clamp(1-Math.pow(yy/dh,2),0,1),.55),H:dh,nu:24,nv:6});
  mesh(gl,col.glassMat,G,cx,topY,cz);
  if(mode==='intact')kput('finial',[cx,topY+dh+.45,cz],null,[.5,.85,.5],null);
 }else if(crId==='crown_needle_spire'){
  const sh=Math.max(2.6,crownH),sr=Math.max(1.1,rCrown*.36);
  const sg=lathe({rFn:yy=>sr*(1-.58*yy/sh)+.16,H:sh,flutes:6,amp:.22,sharp:1.5,twist:.18,nu:24,nv:10});
  sg.translate(cx,topY,cz);trimGeos.push(sg);
  kput(col.ringItem,[cx,topY+sh*.38,cz],qEuler(Math.PI/2,0,0),[sr*1.25,sr*1.25,1.6],col.accC);
  kput(col.ringItem,[cx,topY+sh*.72,cz],qEuler(Math.PI/2,0,0),[sr*.85,sr*.85,1.4],col.accC);
  if(mode==='intact')kput('finial',[cx,topY+sh+.55,cz],null,[.5,.9,.5],null);
 }else if(crId==='crown_saffron_ring'){
  const rr=Math.max(1.5,rCrown*.64);
  kput(col.ringItem,[cx,topY+.25,cz],qEuler(Math.PI/2,0,0),[rr,rr,2.4],col.saffronC);
  const gl=lathe({rFn:yy=>rr*.92*Math.pow(clamp(1-Math.pow(yy/Math.max(1.1,crownH*.65),2),0,1),.55),H:Math.max(1.1,crownH*.65),nu:24,nv:5});
  mesh(gl,col.glassMat,G,cx,topY+.1,cz);
 }else if(crId==='crown_cowls'){
  const nc=(H.frame.cowls == null ? 4 : H.frame.cowls),ch=Math.max(1.6,crownH*.82);
  for(let i=0;i<nc;i++){
   const th=i/nc*TAU+.4,rr=rCrown*.52;
   const cg=lathe({rFn:yy=>.55*(.45+.55*Math.pow(clamp(1-yy/ch,0,1),.7))+.12*Math.sin(yy*2.4),H:ch,flutes:5,amp:.24,twist:1.1,sharp:1.4,nu:16,nv:6});
   cg.translate(cx+Math.cos(th)*rr,topY-.1,cz+Math.sin(th)*rr);
   trimGeos.push(cg);
  }
 }else if(crId==='crown_flat_collar'){
  kput(col.ringItem,[cx,topY+.18,cz],qEuler(Math.PI/2,0,0),[rCrown*.96,rCrown*.96,2.2],col.trimC);
  if(mode==='intact')stripRing(cx,topY+.42,cz,rCrown*.90,0,Math.max(8,Math.round(rCrown*1.8)));
 }
}

/* Walkable hollow lower-storey core + street lobby portal */
function ancmHollowCore(H,col,gctx){
 if(!H.interior)return null;
 const F=H.frame,fp=IZANC_MOD.interiorFootprint(F),b=H.interior.bodies[0];
 const lvH=b.levels.reduce((s,l)=>s+l.h,0)+(b.levels.length-1)*.25;
 const y0=F.plinth,zf=fp.cz+fp.d/2,doorW=b.doors[0].w,doorH=H.wealth==='rich'?2.55:2.20;

 /* Plinth pad + hollow masonry lobby walls */
 vB('vStone',fp.cx,0,fp.cz,fp.w+.5,y0,fp.d+.5,0,col.trimC);
 vnBody('vPlaster',fp.cx,y0,fp.cz,fp.w,lvH,fp.d,0,col.plasterC,{t:.30});
 vnBand('vStone',fp.cx,y0+lvH-.18,fp.cz,fp.w+.14,.20,fp.d+.14,0,col.trimC,.32);

 /* Operable street door + Ancient portal surround */
 const doorId=H.slots['door.0'];
 vnDoor(fp.cx,y0,zf,0,doorW,doorH,col.mode==='intact'?'vStone':'vWood',col.mode==='intact'?col.trimC:col.timberC,col.accC,false);
 vnStairs(fp.cx,0,zf+.52,0,doorW+.9,y0,Math.max(2,Math.round(y0/.16)),'vStone',col.trimC);

 if(doorId==='portal_intact_arch'){
  for(const sx of[-1,1])vB('vPlaster',fp.cx+sx*(doorW/2+.22),y0,zf+.12,.36,doorH+.55,.28,0,col.accC);
  vB('vPlaster',fp.cx,y0+doorH+.25,zf+.14,doorW+1.1,.38,.32,0,col.accC);
  kput('strip',[fp.cx,y0+doorH+.68,zf+.22],null,[doorW+.9,1,1],CYAN);
 }else if(doorId==='portal_rehab_corr'){
  vnShedRoof(fp.cx,y0+doorH+.32,zf+.58,doorW+1.3,1.15,.28,0,'vCorr',null,.16,.10);
  for(const sx of[-1,1])vPst('tpole',fp.cx+sx*(doorW/2+.48),0,zf+1.05,.75,y0+doorH+.08,null);
 }else{
  /* portal_rehab_timber: timber frame & Iziz-orange lintel canopy */
  vB('tplank',fp.cx,y0+doorH+.14,zf+.14,doorW+.9,.24,.28,0,col.timberC);
  kput('vClothB',[fp.cx,y0+doorH+.48,zf+.56],vQ(0,.28,0),[doorW+1.2,.06,1.05],col.orangeC);
 }

 /* Real glass windows into the hollow ground & second storey rooms */
 const winXOff=Math.max(1.45,fp.w*.28),wKind=H.wealth==='rich'?'lit':'glass',wFrame=col.mode==='intact'?'vStone':'vWood',wCol=col.mode==='intact'?col.accC:col.timberC;
 for(const sx of[-1,1]){
  if(winXOff+1.0<fp.w/2){
   vnWin(fp.cx+sx*winXOff,y0+.88,zf,0,1.05,1.18,wKind,wFrame,wCol,false);
   gctx.wins.push({x:fp.cx+sx*winXOff,y:y0+.88,z:zf,ry:0,w:1.05,h:1.18});
  }
  vnWin(fp.cx+sx*(fp.w/2),y0+.92,fp.cz,sx*Math.PI/2,1.10,1.18,wKind,wFrame,wCol,false);
  if(b.levels.length>1){
   vnWin(fp.cx+sx*(fp.w/2),y0+3.25+.85,fp.cz,sx*Math.PI/2,1.05,1.15,wKind,wFrame,wCol,false);
  }
 }

 gctx.door={x:fp.cx,y:y0,z:zf+.12,ry:0,w:doorW,h:doorH};
 gctx.roof={x:fp.cx,y:y0+lvH,z:fp.cz,w:fp.w,d:fp.d,ry:0};
 return{fp,topY:y0+lvH,zf};
}

/* Mini-tripodMarket hung from the 3 splayed legs of mini_tripod_tower in 'rehab' / 'reclaimed' mode */
function ancmTripodMarket(H,col,G,legs,legFootR,joinY){
 const clothCols=[0xe07a2a,0xc9442a,0xe3a02e],recl=col.mode==='reclaimed';
 const ya=Math.min(joinY*.68,8.2),yp=4.2,mastR=Math.min(H.lot.w*.43,legFootR*1.12);
 for(let k=0;k<3;k++){
  const thA=legs[k],thB=legs[(k+1)%3];
  const rAttach=legFootR*.62;
  const a=[Math.cos(thA)*rAttach,Math.sin(thA)*rAttach];
  const b=[Math.cos(thB)*rAttach,Math.sin(thB)*rAttach];
  let tm=(thA+thB)*.5;if(Math.abs(thB-thA)>Math.PI)tm+=Math.PI;
  const ap=[Math.cos(tm)*mastR,Math.sin(tm)*mastR];

  /* Subdivided sagging triangular Iziz-orange cloth canopy */
  const pos=[],uv=[],N=7;
  const pt=(u,v)=>{
   const w=1-u-v,sag=-1.15*Math.sin(Math.PI*Math.min(1,u+v))*(1-Math.abs(u-v));
   return[a[0]*w+b[0]*u+ap[0]*v,ya*(w+u)+yp*v+sag,a[1]*w+b[1]*u+ap[1]*v];
  };
  for(let i=0;i<N;i++){
   for(let j=0;j<N-i;j++){
    for(const tri of(i+j<N-1?[[[i,j],[i+1,j],[i,j+1]],[[i+1,j],[i+1,j+1],[i,j+1]]]:[[[i,j],[i+1,j],[i,j+1]]])){
     for(const[ii,jj]of tri){const p=pt(ii/N,jj/N);pos.push(p[0],p[1],p[2]);uv.push(p[0]*.4,p[2]*.4);}
    }
   }
  }
  const cg=new THREE.BufferGeometry();
  cg.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));
  cg.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));
  cg.computeVertexNormals();
  const cm=MAT.tarp.clone();cm.color=izsC(clothCols[k%3]);
  if(MAT.tarp.onBeforeCompile)cm.onBeforeCompile=MAT.tarp.onBeforeCompile;
  mesh(cg,cm,G);

  /* Outer timber mast, finial ball & twin guy ropes */
  vPst('tpole',ap[0],0,ap[1],1.2,yp+.45,null);
  vBall('tbulb',ap[0],yp+.55,ap[1],.75,WARM);
  for(const s2 of[-1,1]){
   const gx=ap[0]-Math.sin(tm)*s2*1.6+Math.cos(tm)*.8,gz=ap[1]+Math.cos(tm)*s2*1.6+Math.sin(tm)*.8;
   rbeam('tpole',[ap[0],yp+.25,ap[1]],[gx,0,gz],.05,.05,col.timberC);
  }

  /* Shaded bazaar stall counter & crates under each great awning (kept clear of the +z lobby path) */
  const sx=(a[0]*.35+b[0]*.35+ap[0]*.30),sz=(a[1]*.35+b[1]*.35+ap[1]*.30);
  if(!(sz>2.0&&Math.abs(sx)<2.6)){
   const yaw=tm+Math.PI/2;
   vB('tplank',sx,0,sz,2.2,.82,.95,yaw,col.timberC);
   vB('vClothB',sx,.82,sz,2.3,.08,1.05,yaw,vC(clothCols[(k+1)%3]));
   vB('tplank',sx+Math.cos(tm)*.9,0,sz+Math.sin(tm)*.9,.65,.55,.65,yaw+.3,col.timberC);
   if(recl)vB('vEmber',sx-Math.cos(tm)*.85,.08,sz-Math.sin(tm)*.85,.48,.16,.48,0,null);
  }
 }
}

/* Lifecycle mode surface & rooftop/foot dressings ('rehab', 'reclaimed', 'intact', 'ruined') */
function ancmLifecycleDress(H,col,G,cx,cz,rShell,topY,cutY,gctx){
 const F=H.frame,mode=col.mode,dressId=H.slots['dress.0'];

 if(mode==='intact'){
  /* Pristine cyan & warm-amber luminary collar strips */
  stripRing(cx,Math.max(3.2,topY-1.2),cz,rShell*.96,0,Math.max(8,Math.round(rShell*2.0)));
  if(F.storeys>=5)stripRing(cx,topY*.52,cz,rShell*.98,0,Math.max(8,Math.round(rShell*1.8)));
  return;
 }

 if(mode==='rehab'){
  /* 1. Subtle moss/stain weathering + plank/corrugate hole patches on the Ancient shell */
  const nPatch=clamp(Math.round(F.storeys*1.4),3,12);
  for(let i=0;i<nPatch;i++){
   const th=(i*2.39996+H.seed*.13)%TAU,py=2.6+((i+.5)/nPatch)*(topY-3.6);
   const px=cx+Math.cos(th)*(rShell+.08),pz=cz+Math.sin(th)*(rShell+.08),q=qFacing([Math.cos(th),0,Math.sin(th)]);
   const usePlank=(i+H.seed)%2===0;
   kput(usePlank?'tplank':'tscrap',[px,py,pz],q,[1.2+(i%3)*.35,.75+(i%2)*.35,.14],
    izsC(usePlank?TPLANK[i%3]:TSCRAP[i%5]));
   if(i%4===0)kput('tbulb',[px+Math.cos(th)*.35,py+.35,pz+Math.sin(th)*.35],null,.85,WARM);
  }
  /* 2. Pole-mounted Iziz-orange rooftop shade tarp + rooftop planters */
  const tr=clamp(rShell*.62,2.4,6.2),ty=topY+1.85;
  const tg=gridSurface((u,v)=>{
   const a=u*TAU,r=v*tr;
   return[cx+r*Math.cos(a),ty+1.35-1.15*v*v+.18*Math.sin(a*5),cz+r*Math.sin(a)];
  },18,4,{uS:tr*2,vS:tr*.5});
  const tm=MAT.tarp.clone();tm.color=izsC(dressId==='dress_rehab_tarps'?0xe07a2a:0xe0a030);
  if(MAT.tarp.onBeforeCompile)tm.onBeforeCompile=MAT.tarp.onBeforeCompile;
  mesh(tg,tm,G);
  for(let k=0;k<5;k++){
   const a=k/5*TAU+.35,px=cx+Math.cos(a)*(tr*.92),pz=cz+Math.sin(a)*(tr*.92);
   kput('tpole',[px,topY+(ty-topY)/2,pz],null,[.85,ty-topY+.3,.85],null);
  }
  /* Rooftop & street planters */
  for(let k=0;k<3;k++){
   const a=k/3*TAU+1.1,pr=rShell*.45;
   kput('planter',[cx+Math.cos(a)*pr,topY+.35,cz+Math.sin(a)*pr],qEuler(0,a,0),[1.8,.65,1.0],null);
   kput('leafCard',[cx+Math.cos(a)*pr,topY+.95,cz+Math.sin(a)*pr],null,[.75,.65,.75],null);
  }
  if(dressId==='dress_rehab_awning_garden'&&gctx.door){
   const d=gctx.door;
   kput('planter',[d.x-d.w-.9,.32,d.z+.45],null,[1.5,.62,.85],null);
   kput('leafCard',[d.x-d.w-.9,.88,d.z+.45],null,[.65,.55,.65],null);
  }
  return;
 }

 if(mode==='reclaimed'){
  /* 1. Squatter corrugated lean-to shanties at the foot & broken upper rim */
  const rimY=cutY;
  for(let k=0;k<2;k++){
   const a=k*2.4+.8,sr=rShell*.42,sx=cx+Math.cos(a)*sr,sz=cz+Math.sin(a)*sr;
   kput('shantyBox',[sx,rimY+1.15,sz],qEuler(0,a,0),[2.6,2.2,2.4],null);
   kput('shantyRoof',[sx,rimY+2.38,sz],qEuler(.12,a,0),[3.2,.85,3.0],null);
  }
  /* Ground squatter lean-to on side of shell */
  const sideX=cx-(rShell+.95);
  if(Math.abs(sideX)+1.6<H.lot.w*.47){
   kput('shantyBox',[sideX,1.15,cz-.8],qEuler(0,.15,0),[2.4,2.2,3.0],null);
   kput('shantyRoof',[sideX,2.35,cz-.8],qEuler(0,0,.18),[2.9,.8,3.5],null);
  }
  /* 2. Sagging laundry / tarp lines & pitched break tarp */
  for(let k=0;k<3;k++){
   const a0=k*2.1+.2,a1=a0+.95,ly=Math.min(rimY-1.2,3.8+k*2.8);
   const p0=[cx+Math.cos(a0)*(rShell+.35),ly,cz+Math.sin(a0)*(rShell+.35)];
   const p1=[cx+Math.cos(a1)*(rShell+.35),ly-.35,cz+Math.sin(a1)*(rShell+.35)];
   rbeam('tpole',p0,p1,.04,.04,col.timberC);
   const mx=(p0[0]+p1[0])*.5,my=(p0[1]+p1[1])*.5-.38,mz=(p0[2]+p1[2])*.5;
   kput('vClothB',[mx,my,mz],qFacing([-Math.sin(a0),0,Math.cos(a0)]),[1.15,.72,.05],
    vC(k===0?0xe07a2a:k===1?0x3a7a8a:0xe3a02e));
  }
  kput('patchTarp',[cx,rimY+1.65,cz],qEuler(-Math.PI/2+.16,.4,0),[Math.min(6.5,rShell*1.1),Math.min(5.2,rShell*.95),1],null);
  /* 3. Night braziers (vEmber) & rooftop crops / rain-butts */
  const bzX=cx+rShell*.55,bzZ=cz+rShell+.9;
  if(Math.abs(bzZ)<H.lot.d*.46){
   vB('vIron',bzX,0,bzZ,.68,.42,.68,0,vC(0x3a3632));
   vB('vEmber',bzX,.42,bzZ,.54,.16,.54,0,null);
   kput('tbulb',[bzX,.95,bzZ],null,.7,WARM);
  }
  vB('vEmber',cx-rShell*.28,rimY+.12,cz+rShell*.25,.56,.16,.56,0,null);
  kput('planter',[cx+rShell*.32,rimY+.34,cz-rShell*.28],qEuler(0,.5,0),[2.2,.65,1.2],null);
  for(let j=0;j<3;j++)kput('leafCard',[cx+rShell*.32+(j-1)*.55,rimY+.92,cz-rShell*.28],null,[.62,.55,.62],null);
  kput('waterButt',[cx-rShell*.48,rimY+.95,cz-rShell*.22],null,[.95,1.9,.95],null);
  return;
 }

 /* ---- mode === 'ruined': exposed floor slabs/ribs, hanging wall vines, moss & rubble talus ---- */
 for(let s=1;s<=F.storeys;s++){
  const sy=s*F.fh;
  if(sy>cutY-F.fh*1.4&&sy<cutY+1.2){
   kput('slabCR',[cx,sy,cz],qEuler(.04*(s%2?1:-1),s*.7,-.06),[rShell*.88,.34,rShell*.88],null);
  }
 }
 /* Hanging wall vines from broken upper rim */
 const nVine=clamp(Math.round(rShell*1.3),5,12);
 for(let i=0;i<nVine;i++){
  const th=(i/nVine)*TAU+.22,vx=cx+Math.cos(th)*(rShell+.14),vz=cz+Math.sin(th)*(rShell+.14);
  const vy=Math.max(3.2,cutY-.4-(i%3)*1.1),vL=Math.min(vy-.4,2.4+(i%4)*1.6);
  kput('vine',[vx,vy,vz],qEuler(.05,th,-.04),[1.35,vL,1.35],null);
 }
 /* Rubble talus & moss strictly inside the lot boundary */
 const maxR=Math.min(H.lot.w,H.lot.d)*.44,nRub=clamp(Math.round(rShell*3.2),14,34);
 for(let i=0;i<nRub;i++){
  const th=(i*2.39996+H.seed*.19)%TAU,q=(i%5)/5;
  const rr=Math.min(maxR-.6,rShell*.88+q*2.6),sz=.42+(1-q)*.68;
  kput('rubble',[cx+Math.cos(th)*rr,sz*.32,cz+Math.sin(th)*rr],qEuler(i*1.1,i*1.7,i*.6),
   [sz*1.2,sz*.75,sz*1.05],new THREE.Color().setHSL(.07,.16,.38+(i%3)*.06));
  if(i%3===0)kput('moss',[cx+Math.cos(th)*(rr+.2),.14,cz+Math.sin(th)*(rr+.2)],null,[.75,.28,.75],null);
 }
}
