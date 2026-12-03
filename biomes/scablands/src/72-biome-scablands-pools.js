// ================================================================= SCABLANDS — the pools' own flora (the overlay's)
// The plants that mean nothing without the scour (biomes/nsemiarid/PLAN.md section 3: an overlay has only the flora that
// does): the potholes the flood drilled hold rain in a semiarid land, and the falls' foot keeps a seep where its spray
// fell. Their own kit registry ('scablands'), beside the n semiarid kit's; placed from records the stage hands over
// (SCABLANDS.place), every draw a core/rand hash of its place, nothing read from the host but through BIO.host.
//   kolk lilies     pads floating on a pothole's water, some in white flower (they need still, sheltered water)
//   pothole quills  stiff rosettes ringing the waterline (the rain rises and falls; they live on the line)
//   seep sedge      tufts on the wet rims and along the plunge lake's shore
//   spray ferns     fronds in the seeps at the foot of the falls' cliff
// Textured from this overlay's own pack (materials.json: whole sheets cut by cell here), plain colours without it.
(function(){BIO.kit('scablands');const T=BIO.host.THREE,TAU=Math.PI*2,u=(h,k)=>KRAND.unit(KRAND.hash(h,k)),lr=(a,b,t)=>a+(b-a)*t;
 const WHITE2=(function(){const d=new Uint8Array(16);for(let i=0;i<16;i++)d[i]=255;const t=new T.DataTexture(d,2,2);t.colorSpace=T.SRGBColorSpace;t.needsUpdate=true;return t;})();
 // ---- the geometry (deterministic: no draws)
 // a DISC in the xz plane, front up, its rim raised by `cup` (a rosette's leaves rise from the middle); uv over the cell
 // (the card's cell is in the uvs: cl = [i, j] of a 3 x 3 sheet, so every cell of a sheet shares one texture and one
 // material; 2026-10-23: a texture cloned per cell before its image had loaded never got it, and drew nothing)
 const CU=(cl,u,v)=>[(cl[0]+.015+u*.97)/3,(cl[1]+.015+v*.97)/3];
 function disc(n,cup,cl){const pos=[],nor=[],uv=[];for(let s=0;s<n;s++){const a0=s/n*TAU,a1=(s+1)/n*TAU,P=a=>[Math.cos(a)*.5,cup==null?0:cup,Math.sin(a)*.5];
   [[0,0,0],P(a1),P(a0)].forEach(p=>{pos.push(p[0],p[1],p[2]);nor.push(0,1,0);uv.push(...CU(cl,.5+p[0],.5+p[2]));});}return BIO.geo._make(pos,nor,uv);}
 // a TUFT: three upright quads at 60 degrees, base at y 0, top y 1 (v 0 at the top: a card is not flipped)
 function tuft(cl){const pos=[],nor=[],uv=[];for(let k=0;k<3;k++){const a=k/3*Math.PI+.25,c=Math.cos(a),s=Math.sin(a);
   const Q=[[-.5,0,1],[.5,0,1],[.5,1,0],[-.5,1,0]].map(q=>[c*q[0],q[1],s*q[0],q[0]+.5,q[2]]);
   [0,1,2,0,2,3].forEach(i=>{const q=Q[i];pos.push(q[0],q[1],q[2]);nor.push(-s,0,c);uv.push(...CU(cl,q[3],q[4]));});}return BIO.geo._make(pos,nor,uv);}
 // bespoke solid procedural geometries (unit scale, origin at base, vertex colours for shading)
 function dome(seg,rings,h,lump,seed){const pos=[],nor=[],uv=[],col=[];
  const V=(ir,is)=>{const t=ir/rings,a=is/seg*TAU,r=Math.sin(t*Math.PI*.5)*(1+(lump?lump*(KRAND.unit(KRAND.hash(seed,ir,is))-.5):0)),y=Math.cos(t*Math.PI*.5)*h;return[Math.cos(a)*r,y,Math.sin(a)*r,t];};
  for(let ir=0;ir<rings;ir++)for(let is=0;is<seg;is++){const p0=V(ir,is),p1=V(ir+1,is),p2=V(ir+1,is+1),p3=V(ir,is+1);
   [[p0,p2,p1],[p0,p3,p2]].forEach(tri=>tri.forEach(p=>{pos.push(p[0],p[1],p[2]);const L=Math.hypot(p[0],p[1]+.2,p[2])||1;nor.push(p[0]/L,(p[1]+.2)/L,p[2]/L);uv.push(.5,.5);const sh=.72+.28*(1-p[3]*.6);col.push(sh,sh,sh);}));}
  return BIO.geo._make(pos,nor,uv,col);}
 function cupGeo(seg,h,rim){const pos=[],nor=[],uv=[],col=[];
  for(let s=0;s<seg;s++){const a0=s/seg*TAU,a1=(s+1)/seg*TAU,r0=.18,r1=rim;
   const b0=[Math.cos(a0)*r0,0,Math.sin(a0)*r0],b1=[Math.cos(a1)*r0,0,Math.sin(a1)*r0],t0=[Math.cos(a0)*r1,h,Math.sin(a0)*r1],t1=[Math.cos(a1)*r1,h,Math.sin(a1)*r1];
   [[b0,b1,t1],[b0,t1,t0],[b0,t1,b1],[b0,t0,t1]].forEach((tri,ti)=>tri.forEach((p,pi)=>{pos.push(p[0],p[1],p[2]);nor.push(0,ti<2?1:-1,0);uv.push(.5,.5);const sh=ti<2?(p[1]>0?1.05:.65):.8;col.push(sh,sh,sh);}));}
  return BIO.geo._make(pos,nor,uv,col);}
 function bushGeo(n,h,spread,seed){const pos=[],nor=[],uv=[],col=[];
  for(let k=0;k<n;k++){const hk=KRAND.hash(seed,k),a=u(hk,1)*TAU,tlt=lr(.12,spread,u(hk,2)),L=h*lr(.65,1.05,u(hk,3)),w=.045;
   const dx=Math.cos(a)*Math.sin(tlt)*L,dy=Math.cos(tlt)*L,dz=Math.sin(a)*Math.sin(tlt)*L,px=-Math.sin(a)*w,pz=Math.cos(a)*w;
   const p0=[-px,0,-pz],p1=[px,0,pz],p2=[dx,dy,dz],sh=lr(.75,1.05,u(hk,4));
   [[p0,p1,p2],[p1,p0,p2]].forEach(tri=>tri.forEach(p=>{pos.push(p[0],p[1],p[2]);nor.push(0,1,0);uv.push(.5,.5);col.push(sh,sh,sh);}));}
  return BIO.geo._make(pos,nor,uv,col);}
 function rosetteGeo(n,h,seed){const pos=[],nor=[],uv=[],col=[];
  for(let k=0;k<n;k++){const hk=KRAND.hash(seed,k),a=k/n*TAU+lr(-.15,.15,u(hk,1)),L=lr(.35,.55,u(hk,2)),w=L*.36,y=h*lr(.5,1.1,u(hk,3));
   const ca=Math.cos(a),sa=Math.sin(a),p0=[0,.02,0],p1=[ca*L*.5-sa*w,y*.55,sa*L*.5+ca*w],p2=[ca*L,y,sa*L],p3=[ca*L*.5+sa*w,y*.55,sa*L*.5-ca*w];
   const sh=lr(.8,1.08,u(hk,4));
   [[p0,p1,p2],[p0,p2,p3]].forEach(tri=>tri.forEach(p=>{pos.push(p[0],p[1],p[2]);nor.push(0,1,0);uv.push(.5,.5);col.push(sh,sh,sh);}));}
  return BIO.geo._make(pos,nor,uv,col);}
 // ---- the materials: one a sheet (the cells are in the geometry's uvs), plus WHITE2 solid materials for new species
 const LIB=n=>(typeof KMAT!=='undefined'&&KMAT.mode==='lib'&&KMAT.packed)?KMAT.packed('scablands',n):null;
 function sheet(n){const L=LIB(n);if(!L)return null;const t=KMAT.textures(L,{aniso:4,flipY:false}).map;t.generateMipmaps=true;t.minFilter=T.LinearMipmapLinearFilter;return t;}
 const mat=(n,key,o)=>BIO.leafMat(sheet(n),key,Object.assign({swayW:'0.0',swayA:0,alphaTest:.4},o||{}));
 const solidM=(r)=>new T.MeshStandardMaterial({color:0xffffff,map:WHITE2,roughness:r==null?.78:r,metalness:0,vertexColors:true,side:T.DoubleSide});
 const M={lily:mat('card.lily','kolklily'),quill:mat('card.quill','quill'),sedge:mat('card.sedge','sedge',{swayW:'(position.y)',swayA:.08}),
  fern:mat('card.fern','sprayfern',{swayW:'(position.y)',swayA:.05}),solid:solidM(.8),waxy:solidM(.52)};
 BIO.def('kolkPad',disc(14,0,[1,0]),M.lily,{label:'Kolk lily pads'});
 BIO.def('kolkBloom',disc(14,0,[1,1]),M.lily,{label:'Kolk lilies in flower'});
 BIO.def('quillA',disc(10,.22,[0,0]),M.quill,{label:'Pothole quills'});
 BIO.def('quillB',disc(10,.22,[1,1]),M.quill,{label:'Pothole quills'});
 BIO.def('sedgeA',tuft([0,0]),M.sedge,{label:'Seep sedge'});
 BIO.def('sedgeB',tuft([2,1]),M.sedge,{label:'Seep sedge'});
 BIO.def('fernA',tuft([1,0]),M.fern,{label:'Spray ferns'});
 BIO.def('fernB',tuft([1,1]),M.fern,{label:'Spray ferns'});
 // 13 new native scablands species geometries
 BIO.def('scStonecrop',rosetteGeo(10,.16,7101),M.waxy,{label:'Coulee stonecrop'});
 BIO.def('scShadeMoss',dome(10,4,.36,.28,7102),M.solid,{label:'Erratic shade-moss'});
 BIO.def('scGlasswort',bushGeo(14,.42,.42,7103),M.waxy,{label:'Alkali glasswort'});
 BIO.def('scLiverwort',rosetteGeo(8,.08,7104),M.waxy,{label:'Cataract liverwort'});
 BIO.def('scThistle',rosetteGeo(12,.38,7105),M.solid,{label:'Scour thistle'});
 BIO.def('scMint',dome(9,3,.18,.22,7106),M.solid,{label:'Kolk pennyroyal'});
 BIO.def('scRustLich',rosetteGeo(9,.04,7107),M.solid,{label:'Rust-crust lichen'});
 BIO.def('scBarRush',bushGeo(18,.95,.28,7108),M.solid,{label:'Bar-trough rush'});
 BIO.def('scLedgeBell',bushGeo(9,.46,.55,7109),M.waxy,{label:'Cliff-ledge harebell'});
 BIO.def('scCress',dome(8,3,.22,.25,7110),M.waxy,{label:'Pothole cress'});
 BIO.def('scBroom',bushGeo(20,1.05,.62,7111),M.solid,{label:'Talus broom'});
 BIO.def('scThyme',dome(10,3,.22,.3,7112),M.solid,{label:'Red-bed thyme'});
 BIO.def('scCaliche',cupGeo(9,.22,.46),M.solid,{label:'Caliche cup-fungus'});
 const inside=(P,x,z)=>{let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];if((a[1]>z)!==(b[1]>z)&&x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0])c=!c;}return c;};
 const q=(yaw)=>new T.Quaternion().setFromAxisAngle(new T.Vector3(0,1,0),yaw);
 const col=(h,base)=>{const v=lr(.86,1.06,u(h,50));return new T.Color(base[0]*v,base[1]*v,base[2]*v);};
 // PLACE. o: {potholes:[{x,z,level,poly}], lake:{x,z,level,poly}, cliff:[[x,z],...] (the falls' foot), erratics:[...], ground(x,z)}.
 // Returns what it placed, by item, and the records the checks read (each instance's place and the water it answers)
 SCABLANDS.place=function(o){BIO.cur='scablands/pools';const g=o.ground,out={lily:[],quill:[],sedge:[],fern:[],count:{}},
  put=(name,p,qq,s,c)=>{BIO.put(name,p,qq,s,c);out.count[name]=(out.count[name]||0)+1;};
  o.potholes.forEach((P,pi)=>{const hp=KRAND.hash(6181,Math.round(P.x),Math.round(P.z));let rx=0;for(const v of P.poly)rx=Math.max(rx,Math.hypot(v[0]-P.x,v[1]-P.z));
   // lilies: the pads float, a few in flower; as many as the water holds (one a 6 m^2, 2 to 16)
   const area=Math.PI*rx*rx*.7,n=Math.max(2,Math.min(16,Math.round(area/6)));
   for(let k=0,tries=0;k<n&&tries<n*8;tries++){const h=KRAND.hash(hp,tries),a=u(h,1)*TAU,r=Math.sqrt(u(h,2))*rx*.9,x=P.x+Math.cos(a)*r,z=P.z+Math.sin(a)*r;
    if(!inside(P.poly,x,z)||g(x,z)>P.level-.15)continue;k++;const s=lr(.7,1.6,u(h,3)),bloom=u(h,4)<.3;
    put(bloom?'kolkBloom':'kolkPad',[x,P.level+.03,z],q(u(h,5)*TAU),[s,1,s],col(h,[1,1,1]));out.lily.push([x,P.level+.03,z,pi]);}
   // quills, sedge, kolk pennyroyal, and pothole cress round the rim
   for(let k=0;k<P.poly.length;k++){const a=P.poly[k],b=P.poly[(k+1)%P.poly.length],L=Math.hypot(b[0]-a[0],b[1]-a[1]);
    for(let t=0;t<L;t+=1.1){const h=KRAND.hash(hp,k,Math.round(t*10)),f=t/L,x=a[0]+(b[0]-a[0])*f,z=a[1]+(b[1]-a[1])*f,dx=x-P.x,dz=z-P.z,dl=Math.hypot(dx,dz)||1,o2=lr(-.25,.5,u(h,1));
     const px=x+dx/dl*o2,pz=z+dz/dl*o2,y=g(px,pz);if(y<P.level-.25||y>P.level+.8)continue;const s=lr(.35,.75,u(h,2));
     put(u(h,3)<.5?'quillA':'quillB',[px,Math.max(y,P.level)+.02,pz],q(u(h,4)*TAU),[s,s*.8,s],col(h,[1,1,1]));out.quill.push([px,Math.max(y,P.level),pz,pi]);
     if(u(h,5)<.35){const o3=lr(.8,2.2,u(h,6)),sx=x+dx/dl*o3,sz=z+dz/dl*o3,sy=g(sx,sz);if(sy>P.level)put(u(h,7)<.5?'sedgeA':'sedgeB',[sx,sy-.05,sz],q(u(h,8)*TAU),[lr(.7,1.2,u(h,9)),lr(.6,1.1,u(h,10)),lr(.7,1.2,u(h,9))],col(h,[1,1,1])),out.sedge.push([sx,sy,sz]);}
     if(u(h,11)<.22){const o4=lr(.4,1.6,u(h,12)),mx=x+dx/dl*o4,mz=z+dz/dl*o4,my=g(mx,mz);if(my>P.level+.02&&my<P.level+1.1){const ms=lr(.3,.65,u(h,13));put('scMint',[mx,my-.01,mz],q(u(h,14)*TAU),[ms,ms*.6,ms],col(h,[.34,.58,.4]));}}
     if(u(h,15)<.18&&y>P.level-.15&&y<P.level+.35){const cs=lr(.25,.5,u(h,16));put('scCress',[px,Math.max(y,P.level)+.01,pz],q(u(h,17)*TAU),[cs,cs*.7,cs],col(h,[.48,.68,.38]));}}}});
  // the plunge lake: sedge along its shore, quills in its shallows, alkali glasswort on its salt rim
  const Lk=o.lake;if(Lk)for(let k=0;k<Lk.poly.length;k++){const a=Lk.poly[k],b=Lk.poly[(k+1)%Lk.poly.length],L=Math.hypot(b[0]-a[0],b[1]-a[1]);
   for(let t=0;t<L;t+=3){const h=KRAND.hash(7331,k,Math.round(t)),f=t/L,x=a[0]+(b[0]-a[0])*f,z=a[1]+(b[1]-a[1])*f,dx=x-Lk.x,dz=z-Lk.z,dl=Math.hypot(dx,dz)||1;
    if(u(h,1)<.7){const o2=lr(0,3,u(h,2)),sx=x+dx/dl*o2,sz=z+dz/dl*o2,sy=g(sx,sz);if(sy>Lk.level&&sy<Lk.level+2.5){put(u(h,3)<.5?'sedgeA':'sedgeB',[sx,sy-.05,sz],q(u(h,4)*TAU),[lr(.8,1.4,u(h,5)),lr(.7,1.3,u(h,6)),lr(.8,1.4,u(h,5))],col(h,[1,1,1]));out.sedge.push([sx,sy,sz]);}}
    if(u(h,7)<.3){const o2=lr(-1.2,.3,u(h,8)),px=x+dx/dl*o2,pz=z+dz/dl*o2,py=g(px,pz);if(py>Lk.level-.25&&py<Lk.level+.6){const s=lr(.35,.7,u(h,9));put(u(h,10)<.5?'quillA':'quillB',[px,Math.max(py,Lk.level)+.02,pz],q(u(h,11)*TAU),[s,s*.8,s],col(h,[1,1,1]));out.quill.push([px,Math.max(py,Lk.level),pz,-1]);}}
    if(u(h,12)<.42){const o3=lr(2.5,7.5,u(h,13)),gx=x+dx/dl*o3,gz=z+dz/dl*o3,gy=g(gx,gz);if(gy>Lk.level+.1&&gy<Lk.level+4){const gs=lr(.35,.75,u(h,14));put('scGlasswort',[gx,gy-.02,gz],q(u(h,15)*TAU),[gs,gs*.9,gs],col(h,[.62,.42,.36]));}}}}
  // the spray ferns, cataract liverwort, and cliff-ledge harebells along the falls' foot and lower ledges
  for(let k=0;k<o.cliff.length;k++){const c=o.cliff[k],h=KRAND.hash(9049,k);for(let m=0,n=4+Math.floor(u(h,1)*5);m<n;m++){const hm=KRAND.hash(h,m),x=c[0]+lr(-4,4,u(hm,1)),z=c[1]+lr(-4,4,u(hm,2)),y=g(x,z);
   if(o.water&&o.water(x,z)>-1e8)continue;const s=lr(1.4,2.8,u(hm,3));put(u(hm,4)<.5?'fernA':'fernB',[x,y-.05,z],q(u(hm,5)*TAU),[s*.8,s,s*.8],col(hm,[1,1,1]));out.fern.push([x,y,z,k]);
   if(u(hm,6)<.45){const ls=lr(.3,.7,u(hm,7));put('scLiverwort',[x+lr(-1.5,1.5,u(hm,8)),y+.01,z+lr(-1.5,1.5,u(hm,9))],q(u(hm,10)*TAU),[ls,ls*.6,ls],col(hm,[.22,.46,.28]));}
   if(u(hm,11)<.28){const bs=lr(.35,.7,u(hm,12));put('scLedgeBell',[x+lr(-2.5,2.5,u(hm,13)),y-.02,z+lr(-2.5,2.5,u(hm,14))],q(u(hm,15)*TAU),[bs,bs,bs],col(hm,[.48,.42,.68]));}}}
  // erratic shadows: shade-moss, rust-crust lichen (on dam concrete), and caliche cup-fungus in the cool lee
  if(o.erratics)o.erratics.forEach((e,ei)=>{const he=KRAND.hash(8231,ei,Math.round(e.x));const r=Math.max(e.sx,e.sz)*.65;
   for(let k=0;k<3;k++){const hk=KRAND.hash(he,k),a=-Math.PI*.5+lr(-.9,.9,u(hk,1)),d=r+lr(.25,1.4,u(hk,2)),px=e.x+Math.cos(a)*d,pz=e.z+Math.sin(a)*d,py=g(px,pz);
    if(o.water&&o.water(px,pz)>-1e8)continue;const s=lr(.25,.6,u(hk,3));put('scShadeMoss',[px,py-.01,pz],q(u(hk,4)*TAU),[s,s*.75,s],col(hk,[.28,.48,.38]));
    if(u(hk,5)<.45){const cs=lr(.15,.35,u(hk,6));put('scCaliche',[px+lr(-.4,.4,u(hk,7)),py-.01,pz+lr(-.4,.4,u(hk,8))],q(u(hk,9)*TAU),[cs,cs,cs],col(hk,[.78,.74,.66]));}}
   if(e.kind!=='boulder'){for(let k=0;k<2;k++){const hk=KRAND.hash(he,10+k),lx=e.x+lr(-e.sx*.35,e.sx*.35,u(hk,1)),lz=e.z+lr(-e.sz*.35,e.sz*.35,u(hk,2)),ls=lr(.25,.55,u(hk,3));
    put('scRustLich',[lx,e.y+e.sy*.52,lz],q(u(hk,4)*TAU),[ls,ls*.4,ls],col(hk,[.78,.42,.18]));}}});
  // coulee floor, gravel bars, talus, and basalt ledges: deterministic KRAND cell lattice
  const F=n=>(x,z)=>BIO.field(n,x,z),R=1600,step=18,N=Math.ceil(R*2/step);
  for(let iz=0;iz<N;iz++)for(let ix=0;ix<N;ix++){const hc=KRAND.cell(8819,ix,iz),x=-R+(ix+u(hc,1))*step,z=-R+(iz+u(hc,2))*step;
   if(BIO.lodD(x,z)>950||(o.water&&o.water(x,z)>-1e8))continue;
   const y=g(x,z),rk=F('rock')(x,z),sc=F('scour')(x,z),bar=F('bar')(x,z),rp=F('ripple')(x,z),sl=F('slope')(x,z),roll=u(hc,3);
   if(sc>.25&&rk>.35&&sl<.45&&roll<.38){const s=lr(.22,.48,u(hc,4));put('scStonecrop',[x,y-.01,z],q(u(hc,5)*TAU),[s,s*.8,s],col(hc,[.56,.58,.36]));}
   else if(bar>.25&&rp<.45&&sl<.28&&roll<.45){const s=lr(.55,1.15,u(hc,6));put('scBarRush',[x,y-.03,z],q(u(hc,7)*TAU),[s*.8,s,s*.8],col(hc,[.58,.56,.38]));}
   else if(bar>.2&&sl<.35&&roll<.65){const s=lr(.35,.75,u(hc,8));put('scThistle',[x,y-.02,z],q(u(hc,9)*TAU),[s,s*.95,s],col(hc,[.52,.58,.48]));}
   else if(rk>.4&&sl>.22&&sl<.62&&roll<.55){const s=lr(.55,1.2,u(hc,10));put('scBroom',[x,y-.04,z],q(u(hc,11)*TAU),[s*.85,s,s*.85],col(hc,[.38,.48,.32]));}
   else if(rk>.35&&sl>.15&&sl<.45&&roll<.78){const s=lr(.28,.62,u(hc,12));put('scThyme',[x,y-.01,z],q(u(hc,13)*TAU),[s,s*.6,s],col(hc,[.46,.52,.4]));}}
  BIO.cur=null;return out;};
 BIO.kitEnd(SCABLANDS);})();
