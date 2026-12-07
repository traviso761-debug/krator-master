// prefix: res
// ================================================================= RESOURCE NODES: sculpted natural geology & deposit varieties
// World resource nodes across 19 core kinds in three grades (low 3.2 m, medium 5.2 m, high 8.0 m), each manifesting 2-3
// distinct, unworked natural geological source formations (42t-res-sources.js: gossan lodes, banded iron, bog/laterite pans,
// malachite-azurite porphyry, native basalt copper, VMS sulfide chimneys, quartz reefs, alluvial river placers, epithermal
// sinters, greisen granite, pegmatites, carbonatites, eroded coal bluffs, anthracite hogbacks, petrified-log lignite, fumaroles,
// acid-brimstone pools, evaporite polygons, salt-dome karst, norite-pentlandite, garnierite laterite, calacatta/skarn/black
// marble bluffs, sphalerite/smithsonite, Muzo/pegmatite emerald, spiderweb/ironstone turquoise).
// Built exclusively from 3D KRAND.fbm-sculpted icosahedral tors, cleaved rock ribs, undulating strata ledges, crystallographic
// prisms/octahedra/blades, botryoidal mineral growths, alluvial gravel bars and regolith aprons (zero BoxGeometry crates,
// zero human quarry props or stacked cut blocks).

const RES_GEO_CACHE={};
function resIco(det){
 const key='ico'+det;if(RES_GEO_CACHE[key])return RES_GEO_CACHE[key];
 const src=new THREE.IcosahedronGeometry(1,det),pa=src.attributes.position,map=new Map(),u=[],idx=[];
 for(let i=0;i<pa.count;i++){
  const x=pa.getX(i),y=pa.getY(i),z=pa.getZ(i),L=Math.max(1e-6,Math.hypot(x,y,z)),ux=x/L,uy=y/L,uz=z/L;
  const k=Math.round(ux*1e4)+','+Math.round(uy*1e4)+','+Math.round(uz*1e4);
  let vi=map.get(k);if(vi===undefined){vi=u.length/3;u.push(ux,uy,uz);map.set(k,vi);}
  idx.push(vi);
 }
 return (RES_GEO_CACHE[key]={u:new Float32Array(u),idx:new Uint16Array(idx)});
}

function resK(k,fb){return MAT[k]&&MAT[k].map?k:fb;}
function resC(k,c){
 if(!(MAT[k]&&MAT[k].map))return c;
 const t=MAT[k].userData&&MAT[k].userData.lib&&MAT[k].userData.lib.tint!=null?MAT[k].userData.lib.tint:0.5;
 if(t>0&&t<.85)return c;
 const m=(a,b)=>Math.round(a+(b-a)*.78);
 return (m((c>>16)&255,255)<<16)|(m((c>>8)&255,255)<<8)|m(c&255,255);
}

function resVarOf(kind,o){
 o=o||{};
 const nSrc=(typeof RES_SOURCES!=='undefined'&&RES_SOURCES[kind])?RES_SOURCES[kind].length:2;
 if(o.v!=null)return ((o.v|0)%nSrc+nSrc)%nSrc;
 const e=CM.elements,wx=e[12],wz=e[14];
 let prov=o.province||null,ruin=!!o.ruin;
 if(!prov&&typeof RES_GEO!=='undefined'&&RES_GEO.data()){
  const cell=RES_GEO.at(wx,wz);if(cell){prov=cell.province;ruin=ruin||cell.ruin;}
 }
 if(typeof resSourceVariant==='function')return resSourceVariant(kind,{placer:o.placer,province:prov,ruin:ruin,x:wx,z:wz});
 if(o.placer)return 1%nSrc;
 return (KRAND.hash(0x524553,Math.round(wx),Math.round(wz))>>>0)%nSrc;
}

/* Helper: build crease-angle normals (cosCrease ~ 0.84 = 33 deg) so rock cleavage planes stay razor-sharp while domes curve smoothly */
function resBuildCreasedGeo(P,I,sh,cosCrease){
 const nf=I.length/3,fn=new Float32Array(nf*3),vertFaces=new Array(P.length/3);
 for(let v=0;v<vertFaces.length;v++)vertFaces[v]=[];
 for(let f=0;f<nf;f++){
  const i0=I[f*3],i1=I[f*3+1],i2=I[f*3+2];
  const ex=P[i1*3]-P[i0*3],ey=P[i1*3+1]-P[i0*3+1],ez=P[i1*3+2]-P[i0*3+2];
  const fx=P[i2*3]-P[i0*3],fy=P[i2*3+1]-P[i0*3+1],fz=P[i2*3+2]-P[i0*3+2];
  let nx=ey*fz-ez*fy,ny=ez*fx-ex*fz,nz=ex*fy-ey*fx;
  const L=Math.max(1e-8,Math.hypot(nx,ny,nz));
  fn[f*3]=nx/L;fn[f*3+1]=ny/L;fn[f*3+2]=nz/L;
  vertFaces[i0].push(f);vertFaces[i1].push(f);vertFaces[i2].push(f);
 }
 const pos=[],nor=[],uv=[],colr=[],idx=[];
 for(let f=0;f<nf;f++){
  const fnx=fn[f*3],fny=fn[f*3+1],fnz=fn[f*3+2],b=pos.length/3;
  for(let k=0;k<3;k++){
   const vi=I[f*3+k];
   pos.push(P[vi*3],P[vi*3+1],P[vi*3+2]);
   let sx=0,sy=0,sz=0;
   const adj=vertFaces[vi];
   for(let a=0;a<adj.length;a++){
    const g=adj[a],gnx=fn[g*3],gny=fn[g*3+1],gnz=fn[g*3+2];
    if(fnx*gnx+fny*gny+fnz*gnz>=cosCrease){sx+=gnx;sy+=gny;sz+=gnz;}
   }
   const L=Math.max(1e-8,Math.hypot(sx,sy,sz));
   nor.push(sx/L,sy/L,sz/L);uv.push(0,0);
   const sv=sh[vi];colr.push(sv,sv,sv);
  }
  idx.push(b,b+1,b+2);
 }
 return fixWind(mkGeo(pos,nor,uv,idx,colr));
}

/* Sculpted base-anchored rock mass: multi-scale 3D KRAND.fbm exfoliation + tilted geological cleavage planes + crease-shaded facets */
function resTor(mk,x,y,z,rx,ry,rz,col,o){
 o=o||{};
 const det=o.det==null?2:o.det,tpl=resIco(det),U=tpl.u,I=tpl.idx,nv=U.length/3;
 const sd=(rng()*0x7fffffff)|0,ox=rr(2,40),oy=rr(2,40),oz=rr(2,40);
 const gnarl=o.gnarl==null?.26:o.gnarl,freq=o.freq==null?2.2:o.freq,bury=o.bury==null?.025:o.bury;
 const nCleave=o.cleave==null?4:o.cleave,planes=[];
 for(let c=0;c<nCleave;c++){
  const az=rr(0,TAU),el=rr(-.2,.76),ce=Math.cos(el);
  planes.push([Math.cos(az)*ce,Math.sin(el),Math.sin(az)*ce,rr(.52,.78)]);
 }
 const strata=o.strata==null?0:o.strata,sheet=o.sheet==null?0:o.sheet,flatTop=o.flatTop==null?0:o.flatTop;
 const dipX=rr(-.35,.35),dipZ=rr(-.35,.35);
 const P=new Float32Array(nv*3),sh=new Float32Array(nv);
 for(let i=0;i<nv;i++){
  const ux=U[i*3],uy=U[i*3+1],uz=U[i*3+2];
  const fb=KRAND.fbm(ux*freq+ox,uy*freq+oy,uz*freq+oz,3,sd);
  let rad=.85+(fb-.5)*gnarl*2.3;
  if(strata>0){
   const bed=(uy+ux*dipX+uz*dipZ)*5.6+fb*.9;
   const st=Math.sin(bed*PI);
   rad+=strata*.14*(st>.2?.72:st<-.25?-.55:st);
  }
  if(sheet>0)rad*=1-sheet*.12*Math.abs(Math.sin((uy*3.8+fb*1.6)*PI));
  let cutAmt=0;
  for(let c=0;c<planes.length;c++){
   const pl=planes[c],d=ux*pl[0]+uy*pl[1]+uz*pl[2];
   if(d>pl[3]*.68){const lim=pl[3]/Math.max(.34,d);if(rad>lim){cutAmt+=rad-lim;rad=lim;}}
  }
  let px=ux*rad*rx,pz=uz*rad*rz;
  let hNorm=(uy*rad+.82)/1.64;
  if(flatTop>0&&hNorm>1-flatTop*.34){
   const cap=1-flatTop*.34;hNorm=cap+(hNorm-cap)*.16+(fb-.5)*.04;
  }
  let py;
  if(hNorm<=0){py=-bury*Math.min(1,-hNorm*3.5);}
  else{
   py=hNorm*ry;
   const flare=1+(o.flare==null?.15:o.flare)*Math.max(0,1-hNorm*2.1);
   px*=flare;pz*=flare;
  }
  P[i*3]=px;P[i*3+1]=py;P[i*3+2]=pz;
  const cav=clamp(.84+(fb-.46)*.4-cutAmt*.2,0.7,1.08);
  const grd=py<.15*ry?(.78+.22*Math.max(0,py)/Math.max(1e-3,.15*ry)):1;
  sh[i]=cav*grd*(.96+.08*clamp(hNorm,0,1));
 }
 const smooth=!!o.smooth||nCleave===0;
 let geo;
 if(!smooth){
  geo=resBuildCreasedGeo(P,I,sh,o.faceted?0.995:0.84);
 }else{
  const N=new Float32Array(nv*3),uv=new Float32Array(nv*2),colr=new Float32Array(nv*3);
  for(let t=0;t<I.length;t+=3){
   const i0=I[t],i1=I[t+1],i2=I[t+2];
   const ex=P[i1*3]-P[i0*3],ey=P[i1*3+1]-P[i0*3+1],ez=P[i1*3+2]-P[i0*3+2];
   const fx=P[i2*3]-P[i0*3],fy=P[i2*3+1]-P[i0*3+1],fz=P[i2*3+2]-P[i0*3+2];
   const nx=ey*fz-ez*fy,ny=ez*fx-ex*fz,nz=ex*fy-ey*fx;
   N[i0*3]+=nx;N[i0*3+1]+=ny;N[i0*3+2]+=nz;
   N[i1*3]+=nx;N[i1*3+1]+=ny;N[i1*3+2]+=nz;
   N[i2*3]+=nx;N[i2*3+1]+=ny;N[i2*3+2]+=nz;
  }
  for(let i=0;i<nv;i++){
   const L=Math.max(1e-6,Math.hypot(N[i*3],N[i*3+1],N[i*3+2]));
   N[i*3]/=L;N[i*3+1]/=L;N[i*3+2]/=L;
   colr[i*3]=sh[i];colr[i*3+1]=sh[i];colr[i*3+2]=sh[i];
  }
  geo=fixWind(mkGeo(Array.from(P),Array.from(N),Array.from(uv),Array.from(I),Array.from(colr)));
 }
 emit(mk,geo,TF(x,y,z,o.ry==null?0:o.ry,o.rx==null?0:o.rx,o.rz==null?0:o.rz),col);
}

/* Faceted crystal prism, basalt column or salt pinnacle: nSides polygon with optional pyramidal termination or slanted cleavage cap */
function resColumn(mk,x,y,z,r,h,sides,col,o){
 o=o||{};sides=Math.max(3,sides==null?6:sides);
 const tipH=o.tip==null?.24*h:o.tip,shaftH=Math.max(.01,h-tipH),taper=o.taper==null?.92:o.taper;
 const slantX=o.slantX==null?0:o.slantX,slantZ=o.slantZ==null?0:o.slantZ,jit=o.jit==null?.06:o.jit;
 const angs=[],rads=[];
 for(let i=0;i<sides;i++){angs.push(i/sides*TAU+rr(-jit,jit));rads.push(r*rr(1-jit,1+jit));}
 const pos=[],nor=[],uv=[],colr=[],idx=[];
 const baseS=o.baseShade==null?.78:o.baseShade,tipS=o.tipShade==null?1.06:o.tipShade;
 const putQuad=(a0,b0,b1,a1,s0,s1)=>{
  const ex=b0[0]-a0[0],ey=b0[1]-a0[1],ez=b0[2]-a0[2],fx=a1[0]-a0[0],fy=a1[1]-a0[1],fz=a1[2]-a0[2];
  let nx=ey*fz-ez*fy,ny=ez*fx-ex*fz,nz=ex*fy-ey*fx;const L=Math.max(1e-8,Math.hypot(nx,ny,nz));nx/=L;ny/=L;nz/=L;
  const b=pos.length/3;
  pos.push(a0[0],a0[1],a0[2],b0[0],b0[1],b0[2],b1[0],b1[1],b1[2],a1[0],a1[1],a1[2]);
  for(let k=0;k<4;k++){nor.push(nx,ny,nz);uv.push(0,0);}
  colr.push(s0,s0,s0,s0,s0,s0,s1,s1,s1,s1,s1,s1);
  idx.push(b,b+1,b+2,b,b+2,b+3);
 };
 const putTri=(a0,b0,pTop,s0,s1)=>{
  const ex=b0[0]-a0[0],ey=b0[1]-a0[1],ez=b0[2]-a0[2],fx=pTop[0]-a0[0],fy=pTop[1]-a0[1],fz=pTop[2]-a0[2];
  let nx=ey*fz-ez*fy,ny=ez*fx-ex*fz,nz=ex*fy-ey*fx;const L=Math.max(1e-8,Math.hypot(nx,ny,nz));nx/=L;ny/=L;nz/=L;
  const b=pos.length/3;
  pos.push(a0[0],a0[1],a0[2],b0[0],b0[1],b0[2],pTop[0],pTop[1],pTop[2]);
  for(let k=0;k<3;k++){nor.push(nx,ny,nz);uv.push(0,0);}
  colr.push(s0,s0,s0,s0,s0,s0,s1,s1,s1);
  idx.push(b,b+1,b+2);
 };
 const ring0=[],ring1=[];
 for(let i=0;i<sides;i++){
  const ca=Math.cos(angs[i]),sa=Math.sin(angs[i]),r0=rads[i],r1=r0*taper;
  ring0.push([ca*r0,-.015,sa*r0]);
  ring1.push([ca*r1,shaftH+ca*r1*slantX+sa*r1*slantZ,sa*r1]);
 }
 const midS=(baseS+tipS)*.5;
 for(let i=0;i<sides;i++){
  const j=(i+1)%sides;
  putQuad(ring0[j],ring0[i],ring1[i],ring1[j],baseS,tipH>1e-3?midS:tipS);
 }
 if(tipH>1e-3){
  const apex=[rr(-.08,.08)*r,h,rr(-.08,.08)*r];
  for(let i=0;i<sides;i++){const j=(i+1)%sides;putTri(ring1[j],ring1[i],apex,midS,tipS);}
 }else{
  const cTop=[0,shaftH,0];
  for(let i=0;i<sides;i++){const j=(i+1)%sides;putTri(ring1[j],ring1[i],cTop,tipS,tipS);}
 }
 emit(mk,fixWind(mkGeo(pos,nor,uv,idx,colr)),TF(x,y,z,o.ry==null?0:o.ry,o.rx==null?0:o.rx,o.rz==null?0:o.rz),col);
}

/* Multi-lobed natural regolith/scree footing skirt feathered softly into weathered earth (no circular coaster outline!) */
function resApron(mk,x,z,rx,rz,h,col,o){
 o=o||{};
 const sd=(rng()*0x7fffffff)|0,ox=rr(1,30),oz=rr(1,30),y0=o.y0==null?.006:o.y0;
 const p1=rr(0,TAU),p2=rr(0,TAU);
 const useEarth=o.keepMat?mk:resK('earth','earth');
 const baseCol=o.keepMat?col:resC(useEarth,0x98886e);
 psurf(useEarth,(u,v)=>{
  const a=u*TAU,ca=Math.cos(a),sa=Math.sin(a);
  const n=KRAND.gfbm(ca*2.1+ox,sa*2.1+oz,2,sd);
  const lobe=1+.18*Math.sin(a*2+p1)+.12*Math.cos(a*3+p2)+n*.24;
  const rFrac=(1-v*.95)*.82;
  const px=x+ca*rx*lobe*rFrac,pz=z+sa*rz*lobe*rFrac;
  const prof=Math.sin(v*PI*.5);
  const py=y0+prof*prof*h*.85*(1+n*.2);
  return [px,py,pz];
 },22,4,baseCol,{up:true,colf:(u,v)=>{const s=lerp(.98,.78,v*v);return new THREE.Color(s,s,s*.98);}});
}

/* Clustered polyhedral rock talus or water-worn river cobbles */
function resTalus(mk,S,n,cols,o){
 o=o||{};
 const round=!!o.round,rMin=o.rMin==null?.28:o.rMin,rMax=o.rMax==null?.68:o.rMax,yBase=o.y==null?0:o.y;
 const fans=Math.max(2,o.fans==null?4:o.fans),fanAng=[];
 for(let f=0;f<fans;f++)fanAng.push(rr(0,TAU));
 for(let i=0;i<n;i++){
  const fa=fanAng[i%fans]+rr(-.52,.52),t=rng(),r=lerp(rMin,rMax,t)*S;
  const sz=lerp(.052,.018,t)*S*rr(.75,1.35)*(o.scale==null?1:o.scale);
  const cx=(o.cx==null?0:o.cx)+Math.cos(fa)*r,cz=(o.cz==null?0:o.cz)+Math.sin(fa)*r;
  resTor(mk,cx,yBase,cz,sz*rr(.9,1.35),sz*(round?rr(.5,.7):rr(.58,.9)),sz*rr(.85,1.25),cols[i%cols.length],
   {det:1,cleave:round?0:4,smooth:round,gnarl:round?.14:.28,faceted:!round&&!o.smooth,bury:sz*.22,ry:rr(0,TAU),rx:rr(-.2,.2),rz:rr(-.2,.2)});
 }
}

/* Monolithic, continuous, ground-rooted 3D geological stratum/escarpment bench (zero floating shelves or pillow gaps!) */
function resStrataLedge(mk,x,y,z,w,h,d,col,o){
 o=o||{};
 const nx=14,nz=5,sd=(rng()*0x7fffffff)|0,ox=rr(2,35),oz=rr(2,35);
 const yTopBase=y+h,yFoot=o.seam?Math.max(0,y-h*.28):-.02;
 const dip=o.dip==null?0:o.dip,gnarl=o.gnarl==null?.22:o.gnarl,nJoints=3+((sd&3));
 const jPhase=rr(0,TAU);
 const topIdx=(ix,iz)=>iz*(nx+1)+ix;
 const nTop=(nx+1)*(nz+1);
 const P=[],sh=[];
 /* 1. Top plateau & cliff-brow vertices */
 for(let iz=0;iz<=nz;iz++){
  const v=iz/nz-.5;
  for(let ix=0;ix<=nx;ix++){
   const u=ix/nx-.5;
   const edge=Math.max(Math.abs(u)*2,Math.abs(v)*2);
   const fb=KRAND.fbm(u*3.6+ox,0,v*2.4+oz,3,sd);
   const joint=Math.pow(Math.abs(Math.sin((u*nJoints+fb*.35)*PI+jPhase)),6)*.14;
   const taperEnd=1-.28*u*u;
   const browJut=(fb-.48)*gnarl*d*1.15-joint*d*.8;
   const px=u*w*(1+(fb-.5)*.08);
   const pz=(v*d*taperEnd+browJut)*(edge>.92?1.02:1);
   const slopeDip=v*d*dip*.55;
   const rimDrop=edge>.82?(edge-.82)/.18*.16*h:0;
   const py=Math.max(yFoot+.02,yTopBase*taperEnd+slopeDip+(fb-.5)*gnarl*h*1.1-joint*h*.45-rimDrop);
   P.push(px,py,pz);
   sh.push(clamp(.92+(fb-.48)*.32-joint*1.1,0.72,1.08));
  }
 }
 /* 2. Perimeter ring indices around the top grid (counter-clockwise seen from above) */
 const ring=[];
 for(let ix=0;ix<=nx;ix++)ring.push(topIdx(ix,nz));
 for(let iz=nz-1;iz>=0;iz--)ring.push(topIdx(nx,iz));
 for(let ix=nx-1;ix>=0;ix--)ring.push(topIdx(ix,0));
 for(let iz=1;iz<nz;iz++)ring.push(topIdx(0,iz));
 const nRing=ring.length,baseStart=P.length/3;
 /* 3. Battered cliff-foot vertices rooted at yFoot */
 for(let r=0;r<nRing;r++){
  const ti=ring[r],tx=P[ti*3],ty=P[ti*3+1],tz=P[ti*3+2];
  const fb=KRAND.fbm(tx*1.7+ox+9,0,tz*1.7+oz+9,2,sd);
  const batter=o.seam?1.02:(1.08+.12*Math.max(0,ty)/Math.max(.2,w));
  P.push(tx*batter+(fb-.5)*.06*d,yFoot,tz*batter+(fb-.5)*.08*d);
  sh.push(o.seam?.82:.74);
 }
 const botCenter=P.length/3;
 P.push(0,yFoot,0);sh.push(.72);
 const I=[];
 /* Top surface triangles */
 for(let iz=0;iz<nz;iz++)for(let ix=0;ix<nx;ix++){
  const a=topIdx(ix,iz),b=topIdx(ix+1,iz),c=topIdx(ix+1,iz+1),d0=topIdx(ix,iz+1);
  I.push(a,d0,c,a,c,b);
 }
 /* Cliff-wall skirt triangles */
 for(let r=0;r<nRing;r++){
  const rn=(r+1)%nRing,t0=ring[r],t1=ring[rn],b0=baseStart+r,b1=baseStart+rn;
  I.push(t0,b0,b1,t0,b1,t1);
 }
 /* Bottom closure cap */
 for(let r=0;r<nRing;r++){
  I.push(botCenter,baseStart+(r+1)%nRing,baseStart+r);
 }
 const geo=resBuildCreasedGeo(new Float32Array(P),new Uint16Array(I),new Float32Array(sh),o.faceted?0.995:(o.cleave===0?0.5:0.84));
 emit(mk,geo,TF(x,0,z,o.ry==null?0:o.ry,0,0),col);
}

/* Clustered botryoidal / mammillary mineral growths or nodular seams */
function resBotryoid(mk,x,y,z,span,n,cols,o){
 o=o||{};
 for(let i=0;i<n;i++){
  const a=rr(0,TAU),r=rr(0,span),q=rr(.024,.056)*(o.S==null?4:o.S)*(o.scale==null?1:o.scale);
  resTor(mk,x+Math.cos(a)*r,y+rr(-.01,.02),z+Math.sin(a)*r,q*rr(.9,1.25),q*rr(.62,.9),q*rr(.9,1.2),cols[i%cols.length],
   {det:1,cleave:0,smooth:true,gnarl:.14,bury:q*.25,ry:rr(0,TAU)});
 }
}

/* Radiating crystal cluster: hexagonal prisms (quartz/emerald), bladed swords (selenite/barite), or octahedra/cubes */
function resCrystalCluster(mk,x,y,z,n,s,cols,o){
 o=o||{};
 const sides=o.sides==null?6:o.sides,spread=o.spread==null?.58:o.spread,blade=!!o.blade;
 for(let k=0;k<n;k++){
  const h=s*rr(.55,1.15),r=h*(blade?rr(.1,.18):rr(.15,.26));
  const tilt=k===0?rr(-.15,.15):rr(.18,spread),az=k/Math.max(1,n)*TAU+rr(-.35,.35);
  const ox=Math.cos(az)*s*rr(0,.28),oz=Math.sin(az)*s*rr(0,.28);
  WX(x+ox,y,z+oz,az,tilt,rr(-.15,.15),()=>{
   if(blade){
    resTor(mk,0,0,0,r*.45,h,r*1.35,cols[k%cols.length],{det:1,cleave:4,faceted:true,gnarl:.08,bury:.01});
   }else{
    resColumn(mk,0,0,0,r,h,sides,cols[k%cols.length],{tip:h*(o.tipFrac==null?.28:o.tipFrac),taper:o.taper==null?.94:o.taper,jit:.04});
   }
  });
 }
}

/* Natural braided alluvial river gravel bar with S-curved stream, low slaty riffle ledges, black-sand pay-streak & nuggets */
function resPlacerBar(S,rich,o){
 o=o||{};
 const ck=resK('cobble','stone'),mk=resK('magsand','sand'),rk=resK(o.rockKey||'gneiss','stone');
 W(0,0,0,rr(-.35,.35),()=>{
  resApron(ck,0,0,.74*S,.64*S,.045*S,resC(ck,0xa8a090),{keepMat:true});
  /* Low braided shingle point-bar bank behind the channel */
  resStrataLedge(ck,-.06*S,0,-.16*S,S*.96,(.055+.012*rich)*S,.36*S,resC(ck,0x9e9686),{cleave:0,gnarl:.18});
  /* S-curved shallow stream channel */
  psurf('water',(u,v)=>{
   const t=(u-.5)*1.26*S,curve=Math.sin(u*TAU)*.09*S;
   const wHalf=(.14+.03*rich)*S*(.8+.3*Math.cos(u*PI));
   return [t,.024*S,.14*S+curve+(v-.5)*2*wHalf];
  },16,3,o.waterCol==null?0x3e6e76:o.waterCol,{up:true});
  /* 2-3 asymmetric low-profile scoured bedrock riffle shelves (not uniform loaves!) */
  for(let i=0;i<2+rich;i++){
   const rx=(i===0?-.24:i===1?.18:rr(-.3,.3))*S,rz=rr(-.08,.1)*S;
   resTor(rk,rx,.008*S,rz,rr(.14,.22)*S,(.048+.015*rich)*S,rr(.1,.16)*S,resC(rk,0x68645e),
    {det:2,cleave:4,strata:.6,ry:rr(0,TAU),rx:.12});
  }
  /* Heavy black magnetite pay-streak concentrated along the inner bend */
  resApron(mk,.06*S,.02*S,.38*S,.2*S,.034*S,resC(mk,0x2e2e34),{y0:.018,keepMat:true});
  resTalus(ck,S,12+rich*7,[resC(ck,0xaba292),resC(ck,0x847e72),resC(ck,0xbab2a2)],{round:true,rMin:.08,rMax:.58,y:.016*S});
  const pk=o.payMat||'brass',pCols=o.payCols||[0xe8b832];
  for(let i=0;i<7+rich*8;i++){
   const px=rr(-.36,.36)*S,pz=rr(-.12,.16)*S,q=rr(.015,.034)*S*(1+rich*.22);
   resTor(pk,px,.034*S,pz,q*1.25,q*.65,q,pCols[i%pCols.length],{det:1,cleave:o.payFacet?3:0,smooth:!o.payFacet,faceted:!!o.payFacet,gnarl:.16,bury:q*.15,ry:rr(0,TAU)});
  }
 });
}

/* Multi-lobe sculpted crag outcrop along a geological strike */
function resOutcrop(S,rich,fn,o){
 o=o||{};
 const hk=resK(o.hostKey||'stone','stone'),ak=resK(o.apronKey||'earth','earth');
 const strike=rr(0,PI),nb=4+rich*2;
 resApron(ak,0,0,.68*S,.58*S,.05*S,o.apronCol==null?resC(ak,0x9a8e78):o.apronCol);
 for(let i=0;i<nb;i++){
  const t=nb<2?0:i/(nb-1)-.5;
  const x=Math.cos(strike)*t*S*.62+rr(-.09,.09)*S,z=Math.sin(strike)*t*S*.62+rr(-.09,.09)*S;
  const bw=rr(.21,.32)*S,bd=rr(.18,.27)*S,bh=(.46-Math.abs(t)*.4)*S*rr(.84,1.08)*(o.hScale==null?1:o.hScale);
  const col=o.col?o.col(i):resC(hk,i%3?P('stoneD'):P('stone'));
  WX(x,0,z,strike+rr(-.28,.28),rr(-.14,.14),rr(-.16,.16),()=>{
   resTor(hk,0,0,0,bw,bh,bd,col,{det:2,cleave:o.cleave==null?4:o.cleave,smooth:!!o.smooth,strata:o.strata==null?0:o.strata,sheet:o.sheet==null?0:o.sheet,
    gnarl:o.gnarl==null?.26:o.gnarl,faceted:!!o.faceted,ry:rr(0,TAU)});
   if(fn)fn(i,bw,bh,bd);
  });
 }
}
function resLoose(S,n,cols,mk){resTalus(mk||'plain',S,n,cols,{rMin:.34,rMax:.68});}

const RES_LOOK={
 iron:{vein:[0x963e1c,0xb05420,0x742c14],lump:0x2c2826,pile:0x6e3a22,bif:[0x8c2e24,0x36383e,0xa23c28]},
 copper:{vein:[0x2e9460,0x248272,0x2452a8],lump:0x3e5446,pile:0x3e7458,nat:[0xc87038,0xd88248,0x4e8a64]},
 gold:{vein:[0xeeeae0,0xe2dcd0,0xf6f2ea],lump:0xe8b832,pile:0xa89878},
 tin:{vein:[0x2c221c,0x3c2e24,0xe8e4da],lump:0x201a16,pile:0x52463c,host:[0xb2aea2,0xa29e92]},
 silver:{vein:[0xc4c8d0,0xa4a8b2,0xf0ece4],lump:0x24242a,pile:0x747880,rhodo:[0xd87a8e,0xe496a6,0xb85e72]},
 'rare-earth':{vein:[0xcc7892,0x8e5cae,0xb05e3c],lump:0x3c3634,pile:0x625056,carb:[0xc89e68,0xb48852,0x3a3430]},
 coal:{vein:[0x18181c,0x222024],lump:0x141418,pile:0x1e1e22,bed:[0xb49e7c,0xa68e6e,0xc0aa88]},
 sulfur:{vein:[0xdec838,0xeee04c,0xc8a824],lump:0xf6e85c,pile:0xd4bc38},
 saltpeter:{vein:[0xf4f1e8,0xeae6da,0xfcfaf4],lump:0xf8f6f0,pile:0xe2ded0},
 potash:{vein:[0xd06856,0xe0886c,0xb84e3c],lump:0xf4eee6,pile:0xc89a6a},
 alkali:{vein:[0xecd8c4,0xf4e6d6,0xdec6b0],lump:0xfaf6ee,pile:0x6ea49c},
 oil:{vein:[0x100e0c,0x1c1816],lump:0x161412,pile:0x2c2622}
};
const RES_SET={iron:'gossan',copper:'malachite',gold:'quartz',tin:'cassiterite',silver:'galena','rare-earth':'pegmatite',coal:'coal',saltpeter:'efflor',potash:'potash',alkali:'soda',oil:'tar'};
const RES_EVLOOK={
 gypsum:{vein:[0xece8e0,0xdcd6ca,0xf6f3ec],lump:0xf8f6f0,pile:0xcac2b2},
 halite:{vein:[0xf6f2ee,0xf0e6e0,0xfcfaf8],lump:0xffffff,pile:0xdcd6ce}
};

function resEvap(kind,S,rich,v){
 const L=RES_EVLOOK[kind];
 if(kind==='gypsum'){
  const gk=resK('gypsum','stone'),sk=resK('selenite','bone');
  resApron(gk,0,0,.7*S,.6*S,.045*S,resC(gk,L.pile));
  if(v===1){
   /* Giant selenite crystal swords & desert-rose rosettes in an evaporite hollow */
   for(let i=0;i<3+rich;i++){
    const a=i/(3+rich)*TAU+rr(-.3,.3),r=rr(.28,.48)*S;
    resTor(gk,Math.cos(a)*r,0,Math.sin(a)*r,.22*S,.1*S*(1+rich*.2),.18*S,resC(gk,L.vein[i%3]),{det:2,strata:.7,ry:a});
   }
   resCrystalCluster(sk,0,.02*S,0,6+rich*4,(.14+.045*rich)*S,[resC(sk,L.lump),resC(sk,0xeeeae0)],{blade:true,spread:.72});
   resCrystalCluster('glass',.04*S,.02*S,-.03*S,3+rich*3,(.13+.04*rich)*S,[0xf6f8fa,0xe8eef2],{sides:4,spread:.68,tipFrac:.22});
   resTalus(gk,S,5+rich*4,[resC(gk,L.vein[0]),resC(sk,L.lump)],{rMin:.34,rMax:.68});
   return;
  }
  /* Bedded basin-rim gypsum ledges with silky satin-spar ribs */
  const strike=rr(0,PI),nb=3+rich;
  W(0,0,0,strike,()=>{
   for(let b=0;b<nb;b++){
    const t=b/(nb-1)-.5;
    resStrataLedge(gk,0,.01*S+b*.025*S,t*S*.52,S*(.92-b*.12),(.07+.022*rich)*S,.22*S,resC(gk,L.vein[b%3]),{dip:-.22,strata:.85});
    resTor(sk,rr(-.2,.2)*S,.03*S+b*.025*S,t*S*.52+.08*S,.28*S,.04*S,.05*S,resC(sk,L.lump),{det:1,cleave:4,faceted:true});
   }
  });
  resTalus(gk,S,5+rich*4,[resC(gk,L.vein[1]),resC(sk,L.lump)],{rMin:.38,rMax:.7});
  return;
 }
 /* Halite (rock salt) */
 const hk=resK('halite','stone');
 resApron(hk,0,0,.72*S,.64*S,.038*S,resC(hk,L.vein[1]));
 if(v===1){
  /* Dissolution-fluted salt-dome karst pinnacles (Dallol / Hormuz style) */
  const np=5+rich*4;
  for(let i=0;i<np;i++){
   const a=i/np*TAU+rr(-.25,.25),r=i===0?0:rr(.12,.48)*S;
   const h=(i<2?.18:.11)*S*(1+rich*.28)*rr(.75,1.15),rad=h*rr(.26,.4);
   resColumn(hk,Math.cos(a)*r,.015*S,Math.sin(a)*r,rad,h,5+(i%2),resC(hk,L.vein[i%3]),{tip:h*.36,taper:.68,rx:rr(-.1,.1),rz:rr(-.1,.1)});
  }
  resTalus(hk,S,5+rich*4,[resC(hk,L.lump),resC(hk,L.vein[0])],{rMin:.35,rMax:.68});
  return;
 }
 /* Heaved polygonal salt-pan pressure ridges with hoppered cubic halite crystals & brine pocket */
 psurf('water',(u,v)=>{const a=u*TAU,r=(.16+.04*rich)*S*v;return [Math.cos(a)*r,.026*S,Math.sin(a)*r*.82];},14,2,0x8ab8bc,{up:true});
 const nr=7+rich*4;
 for(let i=0;i<nr;i++){
  const a=i/nr*TAU+rr(-.15,.15),r=rr(.28,.6)*S;
  WX(Math.cos(a)*r,.014*S,Math.sin(a)*r,a+PI/2,rr(-.28,.28),rr(-.12,.12),()=>{
   resTor(hk,0,0,0,.22*S,.045*S*(1+rich*.2),.08*S,resC(hk,L.vein[i%3]),{det:1,cleave:4,faceted:true,flatTop:.6});
  });
 }
 for(let i=0;i<4+rich*4;i++){
  const a=rr(0,TAU),r=rr(.18,.48)*S,q=rr(.028,.055)*S*(1+rich*.18);
  resColumn(hk,Math.cos(a)*r,.02*S,Math.sin(a)*r,q,q*1.1,4,resC(hk,L.lump),{tip:0,taper:1,jit:.02,ry:rr(0,TAU),rx:rr(-.18,.18),rz:rr(-.18,.18)});
 }
}

function resNode(kind,grade,o){
 const G=RES_ORE.grades[grade],S=G.size,rich=G.rank,v=resVarOf(kind,o);
 if(kind==='gypsum'||kind==='halite'){resEvap(kind,S,rich,v);return;}
 const L=RES_LOOK[kind];

 if(kind==='iron'){
  if(v===1){
   /* Banded Iron Formation (BIF): tilted crimson jasper & steel-grey hematite strata ledges */
   const ik=resK('ironstone','stone'),mk=resK('magnetite','iron');
   resApron(ik,0,0,.7*S,.58*S,.05*S,resC(ik,0x6e3628));
   W(0,0,0,rr(-.4,.4),()=>{
    const nb=3+rich;
    for(let b=0;b<nb;b++){
     const y=b*(.09+.02*rich)*S,z=(b-(nb-1)*.5)*-.18*S;
     resStrataLedge(ik,0,y,z,S*(1.04-b*.12),(.13+.025*rich)*S,.28*S,resC(ik,L.bif[b%3]),{dip:-.24,strata:.9,cleave:5,faceted:true});
     resTor(mk,rr(-.25,.25)*S,y+.04*S,z+.1*S,.24*S,.06*S*(1+rich*.2),.09*S,resC(mk,0x34363c),{det:1,cleave:4,faceted:true});
    }
   });
   resTalus(ik,S,6+rich*5,[resC(ik,L.bif[0]),resC(mk,L.bif[1])],{rMin:.36,rMax:.7});
   return;
  }
  if(v===2){
   /* Bog-iron & pisolitic laterite ferricrete pan around iron-filmed seep pools */
   const lk=resK('laterite','earth'),gk=resK('gossan','stone');
   resApron(lk,0,0,.74*S,.66*S,.055*S,resC(lk,0x8a4222));
   for(let p=0;p<1+rich;p++){
    const a=p*2.2+rr(-.3,.3),r=p?rr(.18,.3)*S:0,pr=(.18+.03*rich)*S;
    psurf('water',(u,vv)=>{const aa=u*TAU;return [Math.cos(a)*r+Math.cos(aa)*pr*vv,.028*S,Math.sin(a)*r+Math.sin(aa)*pr*.8*vv];},14,2,0x5a3018,{up:true});
   }
   const nh=5+rich*3;
   for(let i=0;i<nh;i++){
    const a=i/nh*TAU+rr(-.25,.25),r=rr(.24,.54)*S;
    resTor(i%2?lk:gk,Math.cos(a)*r,.015*S,Math.sin(a)*r,rr(.12,.2)*S,rr(.08,.15)*S*(1+rich*.22),rr(.1,.18)*S,resC(i%2?lk:gk,L.vein[i%3]),{det:2,cleave:1,gnarl:.3});
   }
   resBotryoid(gk,0,.04*S,0,.52*S,8+rich*6,[resC(gk,L.vein[0]),resC(lk,L.lump)],{S:S,scale:.85});
   return;
  }
  /* v=0: Gossan-capped magnetite-hematite lode crag */
  const gk=resK('gossan','stone'),mk=resK('magnetite','iron');
  resOutcrop(S,rich,(i,bw,bh,bd)=>{
   resTor(gk,0,bh*.62,0,bw*.92,bh*.42,bd*.92,resC(gk,L.vein[i%3]),{det:2,cleave:3,gnarl:.32});
   for(let k=0;k<1+rich;k++){
    const side=k%2?1:-1;
    resTor(mk,rr(-.22,.22)*bw,bh*rr(.15,.55),side*bd*.62,bw*.48,bh*.28,bd*.35,resC(mk,L.lump),{det:1,cleave:4,faceted:true});
   }
  },{hostKey:'magnetite',apronKey:'gossan',apronCol:resC(gk,0x7a381e),col:i=>resC(mk,i%2?0x2e2c2e:0x3c3838)});
  resTalus(gk,S,5+rich*6,[resC(gk,L.vein[0]),resC(mk,L.lump)],{rMin:.38,rMax:.72});
  return;
 }

 if(kind==='copper'){
  if(v===1){
   /* Native metallic copper sheets & amygdales in polygonal vesicular flood basalt (Keweenaw) */
   const bk=resK('columnar','stone'),vk=resK('vbasalt','stone'),ck=resK('copperm','brass'),mk=resK('malachite','plain');
   resApron(vk,0,0,.68*S,.6*S,.05*S,resC(vk,0x3c3e42));
   const nc=6+rich*4;
   for(let i=0;i<nc;i++){
    const a=i/nc*TAU+rr(-.2,.2),r=i<2?rr(0,.14)*S:rr(.16,.46)*S;
    const h=(i<3?.44:.28)*S*(1+rich*.14)*rr(.75,1.12),rad=rr(.09,.14)*S;
    resColumn(bk,Math.cos(a)*r,0,Math.sin(a)*r,rad,h,6,resC(bk,i%2?0x383a40:0x46484e),{tip:0,taper:.97,slantX:rr(-.18,.18),slantZ:rr(-.18,.18),rx:rr(-.12,.12),rz:rr(-.12,.12)});
    if(i%2===0||rich>0){
     resTor(ck,Math.cos(a)*(r+rad*.65),h*rr(.25,.72),Math.sin(a)*(r+rad*.65),rad*.85,h*.22,rad*.45,resC(ck,L.nat[i%2]),{det:1,cleave:4,faceted:true,gnarl:.32});
    }
   }
   resBotryoid(mk,0,.04*S,.12*S,.42*S,4+rich*4,[resC(mk,L.vein[0]),resC(ck,L.nat[0])],{S:S,scale:.75});
   resTalus(vk,S,5+rich*5,[resC(vk,0x3a3c40),resC(ck,L.nat[0])],{rMin:.38,rMax:.7});
   return;
  }
  if(v===2){
   /* Massive sulfide hydrothermal vent chimney mound (rift / black-smoker VMS) */
   const sk=resK('sulfide','stone'),gk=resK('gossan','earth'),ck=resK('copperm','brass'),mk=resK('malachite','plain');
   resApron(gk,0,0,.7*S,.62*S,.06*S,resC(gk,0x8a5224));
   resTor(sk,0,.01*S,0,.44*S,.14*S*(1+rich*.16),.38*S,resC(sk,0x4c4238),{det:2,cleave:2,gnarl:.32});
   const ns=4+rich*3;
   for(let i=0;i<ns;i++){
    const a=i/ns*TAU+rr(-.25,.25),r=i===0?0:rr(.14,.42)*S;
    const h=(i===0?.48:.32)*S*(1+rich*.12)*rr(.82,1.08),rad=h*rr(.26,.36);
    const cx=Math.cos(a)*r,cz=Math.sin(a)*r;
    resColumn(sk,cx,.01*S,cz,rad,h,8,resC(sk,i%2?0x48403a:0x5e4e3a),{tip:0,taper:.56,jit:.15,rx:rr(-.08,.08),rz:rr(-.08,.08)});
    resTor('stone',cx,h*.92,cz,rad*.44,h*.08,rad*.44,0x1a1816,{det:1,cleave:2,flatTop:.85});
    resTor(sk,cx,h*.52,cz,rad*.95,h*.14,rad*.95,resC(sk,0x68543c),{det:1,cleave:3,gnarl:.34});
    resBotryoid(ck,cx,h*.38,cz,rad*.88,2+rich,[resC(ck,0xc88a38),resC(mk,L.vein[0])],{S:S,scale:.52});
    if(i===0)smokeAt(cx,h+.04*S,cz,{r:.045*S*(1+rich*.4)});
   }
   resTalus(sk,S,5+rich*5,[resC(sk,0x484038),resC(ck,0xb87830)],{rMin:.36,rMax:.68});
   return;
  }
  /* v=0: Malachite & azurite encrusted oxidized porphyry gossan */
  const mk=resK('malachite','plain'),ak=resK('azurite','plain'),gk=resK('gossan','earth');
  resOutcrop(S,rich,(i,bw,bh,bd)=>{
   resTor(mk,rr(-.1,.1)*bw,bh*.46,bd*.46,bw*.68,bh*.2,bd*.3,resC(mk,L.vein[i%2]),{det:1,cleave:4,faceted:true});
   resTor(ak,rr(-.14,.14)*bw,bh*.32,-bd*.46,bw*.56,bh*.18,bd*.28,resC(ak,L.vein[2]),{det:1,cleave:4,faceted:true});
   resBotryoid(mk,0,bh*.58,bd*.5,bw*.44,3+rich*2,[resC(mk,L.vein[0]),resC(mk,L.vein[1])],{S:S,scale:.8});
   resBotryoid(ak,rr(-.2,.2)*bw,bh*.42,-bd*.5,bw*.36,2+rich*2,[resC(ak,L.vein[2]),resC(mk,L.vein[0])],{S:S,scale:.72});
  },{apronKey:'gossan',apronCol:resC(gk,0x6e4e3c)});
  resTalus(mk,S,5+rich*6,[resC(mk,L.vein[0]),resC(ak,L.vein[2]),P('stoneD')],{rMin:.38,rMax:.7});
  return;
 }

 if(kind==='gold'){
  if(v===1){
   /* Alluvial river placer gravel bar with black magnetite sand & gold nuggets */
   const gk=resK('goldm','brass');
   resPlacerBar(S,rich,{payMat:gk,payCols:[resC(gk,0xf0c43e),resC(gk,0xdca628)],rockKey:'gneiss'});
   return;
  }
  if(v===2){
   /* Epithermal hot-spring banded silica sinter terrace with electrum & ginguro veins */
   const sk=resK('sinter','stone'),gk=resK('goldm','brass');
   resApron(sk,0,0,.72*S,.64*S,.055*S,resC(sk,0xdcd6c8));
   for(let b=0;b<2+rich;b++){
    const r=(.52-b*.13)*S,y=.02*S+b*.075*S;
    resStrataLedge(sk,0,y,-b*.08*S,r*1.7,.085*S,r*1.1,resC(sk,b%2?0xe8e2d4:0xd2cab8),{flatTop:.8,strata:.8,cleave:2});
   }
   psurf('water',(u,vv)=>{const a=u*TAU,r=(.16+.03*rich)*S*vv;return [Math.cos(a)*r,.045*S+(1+rich)*.05*S,Math.sin(a)*r*.8-.08*S];},14,2,0x58989e,{up:true});
   resBotryoid(gk,0,.09*S,.12*S,.36*S,5+rich*5,[resC(gk,0xf2cc52),resC(gk,0xe0b034)],{S:S,scale:.55});
   resTalus(sk,S,4+rich*4,[resC(sk,0xe4ded0),resC(gk,0xe4b434)],{rMin:.38,rMax:.68});
   return;
  }
  /* v=0: Auriferous milky-quartz hogback reef (quartz strictly < 3.2 m for dzagh-vardzi invariant) */
  const qk=resK('quartz','stone'),gk=resK('goldm','brass'),rk=resK('gossan','earth');
  resApron(rk,0,0,.68*S,.56*S,.05*S,resC(rk,0x8a6c4e));
  const strike=rr(0,PI),nb=4+rich*2;
  for(let i=0;i<nb;i++){
   const t=i/(nb-1)-.5,x=Math.cos(strike)*t*S*.62,z=Math.sin(strike)*t*S*.62;
   const qh=Math.min(3.05,(.36-Math.abs(t)*.26)*S*(1+rich*.1));
   WX(x,0,z,strike+rr(-.2,.2),rr(-.12,.12),rr(-.18,.18),()=>{
    resTor('stone',0,0,-.08*S,.24*S,qh*.82,.22*S,P('stoneD'),{det:2,cleave:4});
    resTor(qk,0,.02*S,.04*S,.22*S,qh,.15*S,resC(qk,L.vein[i%3]),{det:2,cleave:5,faceted:true,gnarl:.22});
    for(let f=0;f<2+rich*2;f++){
     const fq=rr(.016,.034)*S;
     resTor(gk,rr(-.14,.14)*S,qh*rr(.25,.78),(.09+rr(0,.03))*S,fq*1.4,fq*.8,fq*.7,resC(gk,L.lump),{det:1,cleave:3,faceted:true});
    }
   });
  }
  resTalus('stone',S,5+rich*5,[P('stone'),resC(gk,L.lump)],{rMin:.38,rMax:.7});
  return;
 }

 if(kind==='tin'){
  const ck=resK('cassiterite','stone'),gk=resK('granite','stone'),pk=resK('pegmatite','stone'),qk=resK('qsand','sand');
  if(v===1){
   /* Stream-tin alluvial placer gravel bar ("toad's-eye" black cassiterite pebbles) */
   resPlacerBar(S,rich,{payMat:ck,payCols:[resC(ck,0x28201a),resC(ck,0x3a2c22)],rockKey:'granite'});
   return;
  }
  if(v===2){
   /* Coarse pegmatite dyke shedding heavy black cassiterite shoad cobbles down a granite grus apron */
   resApron(qk,0,0,.72*S,.62*S,.06*S,resC(qk,0xc8c0b0));
   const nb=3+rich*2,st=rr(0,PI);
   for(let i=0;i<nb;i++){
    const t=i/(nb-1)-.5;
    WX(Math.cos(st)*t*S*.58,0,Math.sin(st)*t*S*.58,st+rr(-.2,.2),0,rr(-.2,.2),()=>{
     resTor(pk,0,0,0,.25*S,(.42-Math.abs(t)*.28)*S,.18*S,resC(pk,0xd8cec2),{det:2,cleave:5,faceted:true});
     resCrystalCluster(ck,0,.18*S,.1*S,2+rich,.08*S,[resC(ck,L.lump)],{sides:4,spread:.5});
    });
   }
   resTalus(ck,S,7+rich*6,[resC(ck,L.lump),resC(pk,0xc8beb0)],{round:true,rMin:.28,rMax:.68});
   return;
  }
  /* v=0: Spheroidal greisen granite tor with quartz-mica stringers & cassiterite crystals */
  resOutcrop(S,rich,(i,bw,bh,bd)=>{
   resTor(ck,0,bh*.48,bd*.55,bw*.62,bh*.2,bd*.32,resC(ck,L.vein[2]),{det:1,cleave:4,faceted:true});
   resCrystalCluster(ck,rr(-.2,.2)*bw,bh*.52,bd*.62,2+rich*2,.055*S,[resC(ck,L.lump),resC(ck,L.vein[0])],{sides:4,spread:.48});
  },{hostKey:'granite',apronKey:'qsand',apronCol:resC(qk,0xbcb4a4),cleave:1,sheet:.7,col:i=>resC(gk,L.host[i%2])});
  resTalus(gk,S,5+rich*5,[resC(gk,L.host[0]),resC(ck,L.lump)],{round:true,rMin:.38,rMax:.7});
  return;
 }

 if(kind==='silver'){
  const gk=resK('galena','iron'),gn=resK('gneiss','stone'),gos=resK('gossan','earth'),mq=resK('mquartz','stone');
  if(v===1){
   /* Wire-silver & acanthite in manganese-black oxidized vuggy gossan */
   resOutcrop(S*.95,rich,(i,bw,bh,bd)=>{
    resTor(gos,0,bh*.5,bd*.45,bw*.65,bh*.38,bd*.4,resC(gos,0x2e282c),{det:2,cleave:2,gnarl:.35});
    for(let w=0;w<3+rich*2;w++){
     const a=rr(0,TAU);
     tube('iron',t=>[Math.cos(a+t*2.4)*(.03+t*.03)*S,bh*.45+t*(.06+.02*rich)*S,bd*.55+Math.sin(a+t*2.4)*.03*S],
      t=>[(.008*(1-t*.6))*S,(.008*(1-t*.6))*S],5,5,0xe4e8f0,{caps:true});
    }
   },{hostKey:'gossan',apronKey:'gossan',apronCol:resC(gos,0x483c3e),col:i=>resC(gos,i%2?0x3a3236:0x524244)});
   resTalus(gk,S,5+rich*5,[resC(gk,L.vein[0]),resC(gos,0x2e282c)],{rMin:.36,rMax:.68});
   return;
  }
  if(v===2){
   /* Epithermal crustiform rose rhodochrosite & milky-quartz silver-sulfosalt reef */
   resOutcrop(S*.95,rich,(i,bw,bh,bd)=>{
    resTor(mq,0,bh*.45,bd*.48,bw*.7,bh*.34,bd*.32,resC(mq,L.rhodo[i%3]),{det:2,strata:.85,cleave:4});
    resCrystalCluster(gk,0,bh*.52,bd*.58,2+rich*2,.055*S,[resC(gk,L.lump),resC(gk,L.vein[0])],{sides:4,spread:.5});
   },{hostKey:'gneiss',apronKey:'earth',col:i=>resC(gn,0x6e6a70)});
   resTalus(mq,S,5+rich*5,[resC(mq,L.rhodo[0]),resC(gk,L.vein[0])],{rMin:.38,rMax:.7});
   return;
  }
  /* v=0: Argentiferous cubic galena & white quartz-barite lode in banded gneiss */
  resOutcrop(S,rich,(i,bw,bh,bd)=>{
   resTor(mq,0,bh*.48,bd*.52,bw*.68,bh*.24,bd*.3,resC(mq,L.vein[2]),{det:1,cleave:4,faceted:true});
   for(let c=0;c<3+rich*2;c++){
    const q=rr(.022,.044)*S;
    resColumn(gk,rr(-.32,.32)*bw,bh*rr(.34,.64),bd*.58,q,q*1.05,4,resC(gk,L.vein[c%2]),{tip:0,taper:1,jit:.02,ry:rr(0,TAU),rx:rr(-.25,.25),rz:rr(-.25,.25)});
   }
  },{hostKey:'gneiss',apronKey:'stone',col:i=>resC(gn,i%2?0x5c5e64:0x72747c)});
  resTalus(gk,S,5+rich*6,[resC(gk,L.vein[0]),resC(gn,0x64666e)],{rMin:.38,rMax:.7});
  return;
 }

 if(kind==='rare-earth'){
  const pk=resK('pegmatite','stone'),fk=resK('ferromn','iron'),tk=resK('tufa','stone'),sm=resK('smoky','stone');
  if(v===1){
   /* Rift ferrocarbonatite ring-ledge with bastnaesite & magnetite bands */
   resApron(tk,0,0,.7*S,.62*S,.055*S,resC(tk,L.carb[1]));
   const nr=5+rich*2;
   for(let i=0;i<nr;i++){
    const a=i/nr*TAU+rr(-.2,.2),r=rr(.18,.44)*S;
    resTor(tk,Math.cos(a)*r,0,Math.sin(a)*r,.24*S,(.28+.05*rich)*S*rr(.8,1.15),.18*S,resC(tk,L.carb[i%2]),{det:2,strata:.8,ry:a+PI/2});
    resCrystalCluster(pk,Math.cos(a)*r,.16*S,Math.sin(a)*r,2+rich,.065*S,[resC(pk,L.vein[0]),resC(pk,L.vein[2])],{sides:6,spread:.55});
   }
   resTalus(tk,S,5+rich*5,[resC(tk,L.carb[0]),resC(pk,L.vein[0])],{rMin:.36,rMax:.68});
   return;
  }
  if(v===2){
   /* Botryoidal ferromanganese & rose-ochre ion-adsorption regolith crust */
   resApron('earth',0,0,.72*S,.64*S,.06*S,0xa86e5c);
   for(let i=0;i<4+rich*3;i++){
    const a=i/(4+rich*3)*TAU+rr(-.2,.2),r=i===0?0:rr(.2,.48)*S;
    resTor(fk,Math.cos(a)*r,.01*S,Math.sin(a)*r,rr(.16,.26)*S,rr(.12,.22)*S*(1+rich*.22),rr(.15,.24)*S,resC(fk,0x38323e),{det:2,cleave:0,gnarl:.3});
   }
   resBotryoid(pk,0,.05*S,0,.48*S,6+rich*5,[resC(pk,L.vein[0]),resC(pk,L.vein[1])],{S:S,scale:.75});
   return;
  }
  /* v=0: Monazite-bastnaesite granite pegmatite dyke with smoky quartz books */
  resOutcrop(S,rich,(i,bw,bh,bd)=>{
   resCrystalCluster(pk,0,bh*.45,bd*.52,3+rich*2,.065*S,[resC(pk,L.vein[0]),resC(pk,L.vein[1]),resC(pk,L.vein[2])],{sides:6,spread:.62});
   if(i%2===0)resCrystalCluster(sm,-.15*bw,bh*.55,-bd*.48,2+rich,.07*S,[resC(sm,0x4a3e38)],{sides:6,spread:.45});
  },{hostKey:'pegmatite',apronKey:'earth',cleave:5,faceted:true,col:i=>resC(pk,i%2?0xc8a89e:0x9e8884)});
  resTalus(pk,S,5+rich*5,[resC(pk,L.vein[0]),resC(pk,L.vein[1])],{rMin:.38,rMax:.7});
  return;
 }

 if(kind==='coal'){
  const ck=resK('coal','stone'),wk=resK('petrified','wood');
  if(v===1){
   /* Steeply tilted tectonic anthracite hogback jutting from dark shale talus */
   resApron(ck,0,0,.7*S,.6*S,.055*S,resC(ck,0x2a2a2e));
   const strike=rr(-.35,.35),nr=4+rich*2;
   W(0,0,0,strike,()=>{
    for(let i=0;i<nr;i++){
     const t=i/(nr-1)-.5;
     WX(t*S*.68,0,rr(-.08,.08)*S,rr(-.1,.1),.48,-.28,()=>{
      resTor(i%3===1?'stone':ck,0,0,0,.18*S,(.38-Math.abs(t)*.2)*S*(1+rich*.16),.28*S,
       i%3===1?0x505258:resC(ck,L.vein[i%2]),{det:2,cleave:5,faceted:true,strata:.7});
     });
    }
   });
   resTalus(ck,S,7+rich*6,[resC(ck,L.lump),0x484a50],{rMin:.34,rMax:.7});
   return;
  }
  if(v===2){
   /* Eroded floodplain lignite & compressed petrified-trunk mudstone bank */
   resApron('earth',0,0,.72*S,.62*S,.055*S,0x584a3c);
   W(0,0,0,rr(-.3,.3),()=>{
    resStrataLedge('earth',0,.01*S,-.14*S,S*1.06,.16*S,.34*S,0x6a5a48,{strata:.6,flatTop:.7});
    resStrataLedge(ck,0,.12*S,-.1*S,S*1.02,(.11+.025*rich)*S,.3*S,resC(ck,0x2a221c),{seam:true,strata:.85,faceted:true});
    resStrataLedge('earth',0,.21*S,-.18*S,S*.9,.12*S,.26*S,0x7c6c56,{seam:true,strata:.5,flatTop:.65});
    for(let l=0;l<2+rich;l++){
     const lx=(l-(1+rich)*.5)*.32*S;
     tube(wk,t=>[lx+t*.06*S,.11*S+t*.02*S,-.02*S+t*(.24+.04*rich)*S],t=>[(.038-.008*t)*S,(.032-.006*t)*S],6,7,resC(wk,0x4a3828),{caps:true});
    }
   });
   resTalus(ck,S,5+rich*5,[resC(ck,0x28201a),resC(wk,0x4e3c2c)],{rMin:.34,rMax:.68});
   return;
  }
  /* v=0: Natural stream-eroded bituminous coal seams interlayered with weathered sandstone ledges */
  resApron('earth',0,0,.72*S,.62*S,.05*S,P('earth'));
  W(0,0,0,rr(-.32,.32),()=>{
   const beds=3+rich;let y=.01*S;
   for(let b=0;b<beds;b++){
    const bh=(.075+.012*rich)*S,back=-b*.09*S,sw=S*(1.08-b*.09);
    resStrataLedge('stone',0,y,back,sw,bh,.34*S,L.bed[b%3],{strata:.75,flatTop:.72,dip:-.08});
    y+=bh*.86;
    if(b<beds-1){
     const sh=(.048+.016*rich)*S*(b===1?1.35:1);
     resStrataLedge(ck,0,y,back+.03*S,sw*.98,sh,.32*S,resC(ck,L.vein[b%2]),{seam:true,strata:.9,cleave:5,faceted:true});
     y+=sh*.86;
    }
   }
  });
  resTalus(ck,S,6+rich*6,[resC(ck,L.lump),L.bed[0]],{rMin:.34,rMax:.7});
  return;
 }

 if(kind==='sulfur'){
  const sm=resK('sulphur','stone'),sc=resK('sulfcrust','stone'),gk=resK('gypsum','stone');
  if(v===1){
   /* Boiling acid-sulfate brimstone pool with terraced yellow-chartreuse sinter rim */
   resApron(sc,0,0,.72*S,.64*S,.055*S,resC(sc,0xc8b848));
   const pr=(.28+.04*rich)*S;
   psurf('water',(u,vv)=>{const a=u*TAU;return [Math.cos(a)*pr*vv,.038*S,Math.sin(a)*pr*.85*vv];},16,2,0x8ea478,{up:true});
   const nr=8+rich*4;
   for(let i=0;i<nr;i++){
    const a=i/nr*TAU+rr(-.15,.15),r=pr*rr(.95,1.35);
    resTor(i%2?sm:sc,Math.cos(a)*r,.012*S,Math.sin(a)*r,.14*S,(.06+.02*rich)*S,.11*S,resC(i%2?sm:sc,L.vein[i%3]),{det:1,cleave:1,flatTop:.65});
   }
   resCrystalCluster(sm,pr*.85,.04*S,0,4+rich*3,.055*S,[resC(sm,L.lump)],{sides:4,spread:.65});
   smokeAt(0,.06*S,0,{r:.05*S*(1+rich*.45)});
   return;
  }
  if(v===2){
   /* Evaporite cap-rock gypsum-limestone dome split open with bright native sulfur crystal vugs */
   resApron(gk,0,0,.68*S,.6*S,.05*S,resC(gk,0xd8d2c2));
   for(let i=0;i<3+rich;i++){
    const a=i/(3+rich)*TAU+rr(-.25,.25),r=rr(.14,.32)*S;
    resTor(gk,Math.cos(a)*r,0,Math.sin(a)*r,.26*S,(.2+.04*rich)*S,.22*S,resC(gk,0xe4dfd2),{det:2,strata:.65,cleave:3,ry:a});
   }
   resCrystalCluster(sm,0,.06*S,0,7+rich*5,(.08+.025*rich)*S,[resC(sm,L.lump),resC(sm,L.vein[1])],{sides:4,spread:.75});
   resTalus(sm,S,5+rich*4,[resC(sm,L.lump),resC(gk,0xdcd6c8)],{rMin:.34,rMax:.66});
   return;
  }
  /* v=0: Steaming volcanic fumarole solfatara cone ringed with acicular sulfur needles */
  const hm=(.16+.04*rich)*S;
  resApron(sm,0,0,.72*S,.64*S,hm*.55,resC(sm,0xa89858));
  resTor(sm,0,.01*S,0,.46*S,hm,.42*S,resC(sm,L.vein[0]),{det:2,cleave:1,flatTop:.55,gnarl:.22});
  resTor('stone',0,hm*.72,0,.11*S,hm*.22,.1*S,0x241e18,{det:1,cleave:3,flatTop:.8});
  resCrystalCluster(sm,0,hm*.78,0,8+rich*6,(.055+.018*rich)*S,[resC(sm,L.lump),resC(sm,L.vein[1])],{sides:4,spread:.82,tipFrac:.42});
  resBotryoid(sc,0,.025*S,0,.52*S,5+rich*4,[resC(sc,L.vein[1]),resC(sm,L.vein[2])],{S:S,scale:.8});
  smokeAt(0,hm+.04*S,0,{r:.055*S*(1+rich*.5)});
  return;
 }

 if(kind==='saltpeter'){
  const ek=resK('efflor','plain');
  if(v===1){
   /* Dry cliff-overhang / cavern lip draped with botryoidal white nitrocalcite & amber guano crust */
   resApron(ek,0,.06*S,.68*S,.58*S,.048*S,resC(ek,L.pile));
   W(0,0,0,rr(-.3,.3),()=>{
    resTor('stone',0,0,-.12*S,.52*S,(.36+.06*rich)*S,.28*S,0x4e4238,{det:2,cleave:4,strata:.6});
    resTor('stone',0,(.22+.04*rich)*S,.04*S,.48*S,.16*S,.26*S,0x5a4c40,{det:2,cleave:3,strata:.5});
    resBotryoid(ek,0,(.18+.03*rich)*S,.12*S,.34*S,6+rich*5,[resC(ek,L.lump),resC(ek,L.vein[0])],{S:S,scale:.75});
    resBotryoid('earth',0,.03*S,.08*S,.32*S,4+rich*3,[0x7a5632,0x684828],{S:S,scale:.65});
   });
   return;
  }
  if(v===2){
   /* Eroded dark siltstone badland hummocks furred with capillary saltpeter needle-blooms */
   resApron(ek,0,0,.7*S,.62*S,.045*S,resC(ek,L.pile));
   const nh=4+rich*3;
   for(let i=0;i<nh;i++){
    const a=i/nh*TAU+rr(-.25,.25),r=i===0?0:rr(.2,.48)*S,h=(.22+.04*rich)*S*rr(.75,1.15);
    resTor('earth',Math.cos(a)*r,0,Math.sin(a)*r,rr(.16,.24)*S,h,rr(.15,.22)*S,0x584434,{det:2,cleave:1,strata:.55,gnarl:.28});
    resTor(ek,Math.cos(a)*r,h*.42,Math.sin(a)*r+.04*S,.15*S,h*.36,.12*S,resC(ek,L.vein[i%3]),{det:1,cleave:0,gnarl:.24});
   }
   return;
  }
  /* v=0: Blistered arid desert caliche nitratine hardpan */
  resApron('earth',0,0,.72*S,.64*S,.045*S,0x7a6248);
  const np=6+rich*4;
  for(let i=0;i<np;i++){
   const a=i/np*TAU+rr(-.2,.2),r=i<2?rr(0,.16)*S:rr(.2,.54)*S;
   WX(Math.cos(a)*r,.012*S,Math.sin(a)*r,a,rr(-.24,.24),rr(-.18,.18),()=>{
    resTor(ek,0,0,0,rr(.16,.26)*S,(.06+.02*rich)*S,rr(.14,.22)*S,resC(ek,L.vein[i%3]),{det:2,cleave:3,flatTop:.65});
   });
  }
  resBotryoid(ek,0,.04*S,0,.44*S,5+rich*4,[resC(ek,L.lump)],{S:S,scale:.65});
  return;
 }

 if(kind==='potash'){
  const pk=resK('potash','stone'),hk=resK('halite','stone');
  if(v===1){
   /* Domed pink-orange carnallite evaporite diapir blister oozing crimson bittern brine */
   resApron(pk,0,0,.7*S,.62*S,.042*S,resC(pk,L.pile));
   resTor(pk,0,.01*S,-.04*S,.42*S,(.12+.03*rich)*S,.36*S,resC(pk,L.vein[0]),{det:2,cleave:2,gnarl:.28});
   psurf('water',(u,vv)=>{const a=u*TAU,r=(.18+.04*rich)*S*vv;return [Math.cos(a)*r,.03*S,Math.sin(a)*r*.75+.22*S];},14,2,0xb8463c,{up:true});
   resCrystalCluster(hk,0,(.08+.02*rich)*S,-.04*S,5+rich*4,.065*S,[resC(pk,L.vein[1]),resC(hk,L.lump)],{sides:4,spread:.72,tipFrac:0});
   return;
  }
  /* v=0: Buckled polygonal sylvite-carnallite salt-pan thrust plates */
  resApron(pk,0,0,.74*S,.64*S,.035*S,resC(pk,L.pile));
  psurf('water',(u,vv)=>{const a=u*TAU,r=(.2+.04*rich)*S*vv;return [Math.cos(a)*r,.026*S,Math.sin(a)*r*.78];},14,2,0xc45244,{up:true});
  const np=7+rich*4;
  for(let i=0;i<np;i++){
   const a=i/np*TAU+rr(-.15,.15),r=rr(.26,.58)*S;
   WX(Math.cos(a)*r,.014*S,Math.sin(a)*r,a+PI/2,rr(-.26,.26),rr(-.12,.12),()=>{
    resTor(i%3?pk:hk,0,0,0,.22*S,.042*S*(1+rich*.2),.14*S,resC(i%3?pk:hk,i%3?L.vein[i%3]:L.lump),{det:1,cleave:4,flatTop:.7,faceted:true});
   });
  }
  return;
 }

 if(kind==='alkali'){
  const sk=resK('soda','stone'),tk=resK('tufa','stone');
  if(v===1){
   /* Alkaline borate tufa spring chimneys & white ulexite ("cottonball") concretions */
   resApron(sk,0,0,.7*S,.62*S,.04*S,resC(sk,L.vein[1]));
   const nc=3+rich*2;
   for(let i=0;i<nc;i++){
    const a=i/nc*TAU+rr(-.25,.25),r=i===0?0:rr(.18,.42)*S,h=(i===0?.28:.18)*S*(1+rich*.2);
    resColumn(tk,Math.cos(a)*r,.01*S,Math.sin(a)*r,h*.36,h,8,resC(tk,0xe6dfd0),{tip:h*.12,taper:.58,jit:.14});
   }
   resBotryoid('bone',0,.02*S,.16*S,.48*S,6+rich*5,[L.lump,0xeeeae2],{S:S,scale:.72});
   return;
  }
  /* v=0: Curled peach-white trona teepee thrust-plates round a pink-teal natron brine pool */
  resApron(sk,0,0,.74*S,.64*S,.032*S,resC(sk,L.vein[1]));
  psurf('water',(u,vv)=>{const a=u*TAU,r=(.22+.05*rich)*S*vv;return [Math.cos(a)*r,.026*S,Math.sin(a)*r*.8];},16,2,L.pile,{up:true});
  const np=8+rich*5;
  for(let i=0;i<np;i++){
   const a=i/np*TAU+rr(-.12,.12),r=rr(.26,.58)*S;
   WX(Math.cos(a)*r,.012*S,Math.sin(a)*r,a+PI/2,rr(.12,.34),rr(-.1,.1),()=>{
    resTor(sk,0,0,0,.2*S,.036*S*(1+rich*.18),.13*S,resC(sk,L.vein[i%3]),{det:1,cleave:4,flatTop:.75});
   });
  }
  resCrystalCluster('bone',.18*S,.02*S,-.16*S,4+rich*3,.055*S,[L.lump],{blade:true,spread:.75});
  return;
 }

 if(kind==='oil'){
  const tk=resK('tar','earth');
  if(v===1){
   /* Oil-gas mud-volcano gryphon cones weeping viscous black crude streaks */
   resApron('earth',0,0,.74*S,.66*S,.048*S,0x645e56);
   const nc=2+rich;
   for(let i=0;i<nc;i++){
    const a=i/nc*TAU+rr(-.3,.3),r=i===0&&nc===2?-.14*S:(i===0?0:rr(.22,.38)*S);
    const h=(i===0?.22:.14)*S*(1+rich*.2),rad=h*1.65;
    const cx=Math.cos(a)*r,cz=Math.sin(a)*r;
    resTor('earth',cx,.01*S,cz,rad,h,rad*.92,0x6e6860,{det:2,cleave:1,flatTop:.62,gnarl:.16});
    psurf('water',(u,vv)=>{const aa=u*TAU;return [cx+Math.cos(aa)*rad*.28*vv,h*.94,cz+Math.sin(aa)*rad*.28*vv];},10,2,0x12100e,{up:true});
    for(let s=0;s<2+rich;s++){
     const sa=rr(0,TAU);
     tube(tk,t=>[cx+Math.cos(sa)*rad*(.28+t*.78),h*(.92-t*.88),cz+Math.sin(sa)*rad*(.28+t*.78)],t=>[(.02+.02*t)*S,.012*S],5,5,resC(tk,L.vein[0]),{caps:true});
    }
   }
   return;
  }
  if(v===2){
   /* Bleeding tar-sandstone bluff oozing crude into a basal seep pool */
   resApron(tk,0,.08*S,.7*S,.58*S,.04*S,resC(tk,L.pile));
   W(0,0,0,rr(-.3,.3),()=>{
    resStrataLedge('stone',0,.01*S,-.14*S,S*.98,(.22+.04*rich)*S,.32*S,0x9e8c72,{strata:.8,flatTop:.65});
    for(let s=0;s<3+rich*2;s++){
     const sx=rr(-.36,.36)*S;
     tube(tk,t=>[sx,(.2+.03*rich)*S*(1-t*.88),-.02*S+t*.18*S],t=>[(.024+.018*t)*S,.014*S],5,5,resC(tk,L.vein[0]),{caps:true});
    }
    psurf('water',(u,vv)=>{const a=u*TAU;return [Math.cos(a)*(.28+.04*rich)*S*vv,.028*S,.22*S+Math.sin(a)*(.16+.03*rich)*S*vv];},14,2,0x0e0c0a,{up:true});
   });
   return;
  }
  /* v=0: Bubbling asphaltic crude-oil seep pools in weathered ropy tar aprons */
  resApron(tk,0,0,.74*S,.66*S,.042*S,resC(tk,0x2c2622));
  const np=1+rich;
  for(let p=0;p<np;p++){
   const a=p/np*TAU+rr(-.3,.3),r=np>1?rr(.16,.28)*S:0,pr=rr(.18,.26)*S*(1+rich*.14);
   const px=Math.cos(a)*r,pz=Math.sin(a)*r;
   resApron(tk,px,pz,pr*1.28,pr*1.05,.048*S,resC(tk,L.vein[1]),{y0:.014});
   psurf('water',(u,vv)=>{const aa=u*TAU;return [px+Math.cos(aa)*pr*vv,.038*S,pz+Math.sin(aa)*pr*.82*vv];},14,2,0x0c0a0e,{up:true});
   for(let k=0;k<3+rich*2;k++){
    const b=rr(0,TAU),br=rr(0,.62)*pr,bq=rr(.012,.024)*S;
    resTor(tk,px+Math.cos(b)*br,.036*S,pz+Math.sin(b)*br*.82,bq,bq*.75,bq,resC(tk,L.lump),{det:1,cleave:0,gnarl:.1});
   }
  }
  resTalus('stone',S,3+rich*3,[0xb4ac9c,0x8e8678],{round:true,rMin:.48,rMax:.72});
  return;
 }
}

const RES_NAME={iron:'Iron ore',copper:'Copper ore',gold:'Gold ore',tin:'Tin ore',silver:'Silver ore','rare-earth':'Rare earth',coal:'Coal seam',sulfur:'Sulfur',saltpeter:'Saltpeter',potash:'Potash',alkali:'Alkali salts',oil:'Oil seep'};
const RES_H={iron:.68,copper:.68,gold:.64,tin:.66,silver:.66,'rare-earth':.66,coal:.62,sulfur:.36,saltpeter:.52,potash:.22,alkali:.34,oil:.34};
function resNodeDef(kind,grade){
 const G=RES_ORE.grades[grade],S=G.size,K=RES_ORE.kinds[kind],W=RES_ORE.works[K.works];
 return {name:RES_NAME[kind]+', '+grade+' grade',cls:'prop',kind:'res-node',w:S*1.75,d:S*1.75,h:S*RES_H[kind],budget:20000,front:{x:0,z:S*.6,yaw:0},
  tags:{culture:'generic',role:'resource node',rock:kind,level:grade,harvest:{item:K.item,efficiency:G.yield,works:K.works}},
  note:RES_NAME[kind]+', '+grade+' grade: a '+K.works+' within '+W.radius+' m takes '+K.item+' from it at '+G.yield+'x the base yield',
  build(o){resNode(kind,grade,o);}};
}

defBuilding({key:'node-iron-low',seed:5800,...resNodeDef('iron','low')});
defBuilding({key:'node-iron-medium',seed:5801,...resNodeDef('iron','medium')});
defBuilding({key:'node-iron-high',seed:5802,...resNodeDef('iron','high')});
defBuilding({key:'node-copper-low',seed:5810,...resNodeDef('copper','low')});
defBuilding({key:'node-copper-medium',seed:5811,...resNodeDef('copper','medium')});
defBuilding({key:'node-copper-high',seed:5812,...resNodeDef('copper','high')});
defBuilding({key:'node-gold-low',seed:5820,...resNodeDef('gold','low')});
defBuilding({key:'node-gold-medium',seed:5821,...resNodeDef('gold','medium')});
defBuilding({key:'node-gold-high',seed:5822,...resNodeDef('gold','high')});
defBuilding({key:'node-tin-low',seed:5880,...resNodeDef('tin','low')});
defBuilding({key:'node-tin-medium',seed:5881,...resNodeDef('tin','medium')});
defBuilding({key:'node-tin-high',seed:5882,...resNodeDef('tin','high')});
defBuilding({key:'node-silver-low',seed:5890,...resNodeDef('silver','low')});
defBuilding({key:'node-silver-medium',seed:5891,...resNodeDef('silver','medium')});
defBuilding({key:'node-silver-high',seed:5892,...resNodeDef('silver','high')});
defBuilding({key:'node-rare-earth-low',seed:5830,...resNodeDef('rare-earth','low')});
defBuilding({key:'node-rare-earth-medium',seed:5831,...resNodeDef('rare-earth','medium')});
defBuilding({key:'node-rare-earth-high',seed:5832,...resNodeDef('rare-earth','high')});
defBuilding({key:'node-coal-low',seed:5840,...resNodeDef('coal','low')});
defBuilding({key:'node-coal-medium',seed:5841,...resNodeDef('coal','medium')});
defBuilding({key:'node-coal-high',seed:5842,...resNodeDef('coal','high')});
defBuilding({key:'node-sulfur-low',seed:5850,...resNodeDef('sulfur','low')});
defBuilding({key:'node-sulfur-medium',seed:5851,...resNodeDef('sulfur','medium')});
defBuilding({key:'node-sulfur-high',seed:5852,...resNodeDef('sulfur','high')});
defBuilding({key:'node-saltpeter-low',seed:5860,...resNodeDef('saltpeter','low')});
defBuilding({key:'node-saltpeter-medium',seed:5861,...resNodeDef('saltpeter','medium')});
defBuilding({key:'node-saltpeter-high',seed:5862,...resNodeDef('saltpeter','high')});
defBuilding({key:'node-potash-low',seed:5900,...resNodeDef('potash','low')});
defBuilding({key:'node-potash-medium',seed:5901,...resNodeDef('potash','medium')});
defBuilding({key:'node-potash-high',seed:5902,...resNodeDef('potash','high')});
defBuilding({key:'node-alkali-low',seed:5910,...resNodeDef('alkali','low')});
defBuilding({key:'node-alkali-medium',seed:5911,...resNodeDef('alkali','medium')});
defBuilding({key:'node-alkali-high',seed:5912,...resNodeDef('alkali','high')});
defBuilding({key:'node-oil-low',seed:5870,...resNodeDef('oil','low')});
defBuilding({key:'node-oil-medium',seed:5871,...resNodeDef('oil','medium')});
defBuilding({key:'node-oil-high',seed:5872,...resNodeDef('oil','high')});

Object.assign(RES_NAME,{gypsum:'Gypsum',halite:'Rock salt'});Object.assign(RES_H,{gypsum:.28,halite:.32});
defBuilding({key:'node-gypsum-low',seed:5920,...resNodeDef('gypsum','low')});
defBuilding({key:'node-gypsum-medium',seed:5921,...resNodeDef('gypsum','medium')});
defBuilding({key:'node-gypsum-high',seed:5922,...resNodeDef('gypsum','high')});
defBuilding({key:'node-halite-low',seed:5930,...resNodeDef('halite','low')});
defBuilding({key:'node-halite-medium',seed:5931,...resNodeDef('halite','medium')});
defBuilding({key:'node-halite-high',seed:5932,...resNodeDef('halite','high')});

RES_LOOK.nickel={vein:[0xb8903c,0xcc9e4a,0x8e6c2e],lump:0x242820,pile:0x5e4e36,host:[0x2e342a,0x384032],garn:[0x42b868,0x58ca78]};
RES_LOOK.marble={vein:[0xc8c6c0,0xa8a8b0,0xe2dfd8],lump:0xf4f2ec,pile:0xe4e2dc};
function resNickel(S,rich,v){
 const L=RES_LOOK.nickel,pk=resK('peridotite','stone'),gk=resK('gossan','earth'),lk=resK('laterite','earth'),sk=resK('serpentinite','stone');
 if(v===1){
  /* Garnierite tropical nickel-laterite: brick-red limonite cap eroded open to vivid apple-green garnierite saprolite */
  resApron(lk,0,0,.7*S,.62*S,.055*S,resC(lk,0x8e3a1e));
  W(0,0,0,rr(-.35,.35),()=>{
   resStrataLedge(sk,0,.01*S,-.06*S,S*.96,.16*S,.34*S,resC(sk,0x3e6246),{strata:.5,gnarl:.26});
   resStrataLedge(lk,0,.14*S,-.12*S,S*.88,(.16+.03*rich)*S,.3*S,resC(lk,0x983e20),{seam:true,strata:.65,gnarl:.28});
   resBotryoid('plain',0,.11*S,.1*S,.38*S,6+rich*5,L.garn,{S:S,scale:.75});
  });
  resTalus(lk,S,5+rich*5,[resC(lk,0x8e3a1e),L.garn[0]],{rMin:.36,rMax:.68});
  return;
 }
 if(v===2){
  /* Komatiite ultramafic spinifex flow ledges pooling basal bronze sulfide lenses */
  resApron(sk,0,0,.7*S,.6*S,.048*S,resC(sk,0x303c32));
  const nb=3+rich;
  for(let i=0;i<nb;i++){
   const t=i/(nb-1)-.5;
   resStrataLedge(pk,0,.01*S+i*.07*S,t*S*.44,S*(.96-i*.12),.12*S,.28*S,resC(pk,L.host[i%2]),{strata:.75,cleave:4,faceted:true});
   resTor('brass',rr(-.2,.2)*S,.03*S+i*.07*S,t*S*.44+.12*S,.22*S,.05*S*(1+rich*.2),.09*S,L.vein[i%3],{det:1,cleave:3,faceted:true});
  }
  resTalus(pk,S,5+rich*5,[resC(pk,L.host[0]),L.vein[0]],{rMin:.36,rMax:.68});
  return;
 }
 /* v=0: Melt-sheet norite tors under rust gossan with net-textured brassy pentlandite blebs */
 resOutcrop(S*.92,rich,(i,bw,bh,bd)=>{
  resTor(gk,0,bh*.68,0,bw*.88,bh*.32,bd*.88,resC(gk,0x8a3e1e),{det:1,cleave:3});
  resBotryoid('brass',0,bh*.38,bd*.52,bw*.44,3+rich*2,L.vein,{S:S,scale:.62});
 },{hostKey:'peridotite',apronKey:'gossan',apronCol:resC(gk,0x6a3c24),col:i=>resC(pk,L.host[i%2])});
 resTalus(pk,S,5+rich*5,[resC(pk,L.lump),L.vein[0]],{rMin:.38,rMax:.7});
}

function resMarble(S,rich,v){
 const L=RES_LOOK.marble,ck=resK('calacatta','stone'),mk=resK('marble','stone'),sk=resK('skarn','stone'),bk=resK('bmarble','stone');
 if(v===1){
  /* Folded skarn-contact & cipollino marble bluff interbanded with green calc-silicate skarn */
  resApron(mk,0,0,.7*S,.6*S,.05*S,resC(mk,L.pile));
  W(0,0,0,rr(-.3,.3),()=>{
   for(let s=0;s<3+rich;s++){
    const y=s*(.095+.018*rich)*S,z=-s*.12*S;
    resStrataLedge(s%2?sk:mk,0,y,z,S*(1.04-s*.12),(.13+.02*rich)*S,.32*S,resC(s%2?sk:mk,s%2?0x688068:L.lump),{strata:.85,dip:.16,gnarl:.22});
   }
  });
  resTalus(mk,S,5+rich*5,[resC(mk,L.lump),resC(sk,0x5e765e)],{rMin:.36,rMax:.68});
  return;
 }
 if(v===2){
  /* Charcoal-black crystalline marble crags slashed by razor-sharp white calcite veins */
  resOutcrop(S*.95,rich,(i,bw,bh,bd)=>{
   resTor(ck,0,bh*.45,bd*.5,bw*.72,bh*.16,bd*.28,resC(ck,0xf6f4ee),{det:1,cleave:5,faceted:true});
  },{hostKey:'bmarble',apronKey:'stone',cleave:4,faceted:true,col:i=>resC(bk,i%2?0x26282c:0x32343a)});
  resTalus(bk,S,5+rich*5,[resC(bk,0x282a2e),resC(ck,0xf4f2ec)],{rMin:.38,rMax:.7});
  return;
 }
 /* v=0: Naturally weathered, solution-fluted white Calacatta marble karst bluff (zero sawn ashlar stacks!) */
 resApron(ck,0,0,.72*S,.62*S,.05*S,resC(ck,L.pile));
 W(0,0,0,rr(-.3,.3),()=>{
  const steps=3+rich;
  for(let s=0;s<steps;s++){
   const h=(.11+.022*rich)*S,y=s*h*.84,z=-s*.14*S;
   resStrataLedge(ck,0,y,z,S*(1.06-s*.13),h*1.08,.34*S,resC(ck,s%2?L.vein[2]:L.lump),{strata:.65,sheet:.5,cleave:3,flatTop:.58});
  }
 });
 resTalus(ck,S,6+rich*5,[resC(ck,L.lump),resC(ck,L.vein[0])],{round:false,rMin:.34,rMax:.7});
}

{const node0=resNode;resNode=function(kind,grade,o){const G=RES_ORE.grades[grade],v=resVarOf(kind,o);
 if(kind==='nickel')return resNickel(G.size,G.rank,v);if(kind==='marble')return resMarble(G.size,G.rank,v);return node0(kind,grade,o);};}
Object.assign(RES_NAME,{nickel:'Nickel ore',marble:'Marble'});Object.assign(RES_H,{nickel:.62,marble:.66});
defBuilding({key:'node-nickel-low',seed:5940,...resNodeDef('nickel','low')});
defBuilding({key:'node-nickel-medium',seed:5941,...resNodeDef('nickel','medium')});
defBuilding({key:'node-nickel-high',seed:5942,...resNodeDef('nickel','high')});
defBuilding({key:'node-marble-low',seed:5950,...resNodeDef('marble','low')});
defBuilding({key:'node-marble-medium',seed:5951,...resNodeDef('marble','medium')});
defBuilding({key:'node-marble-high',seed:5952,...resNodeDef('marble','high')});

RES_LOOK.zinc={vein:[0xd09c30,0xe0b246,0xb07e26],lump:0x38281a,pile:0xeae8e0,host:[0x543a24,0x64462c],smith:[0x78c4c8,0x8ed4c2,0x9cd8dc]};
function resZinc(S,rich,v){
 const L=RES_LOOK.zinc,spk=resK('sphalerite','stone'),gk=resK('gossan','earth'),ek=resK('efflor','plain'),sul=resK('sulfide','stone'),gal=resK('galena','iron');
 if(v===1){
  /* Botryoidal pearly blue-green smithsonite / calamine karst replacement */
  resOutcrop(S*.9,rich,(i,bw,bh,bd)=>{
   resBotryoid('bone',0,bh*.48,bd*.48,bw*.48,4+rich*3,L.smith,{S:S,scale:.82});
  },{hostKey:'skarn',apronKey:'stone',cleave:2,gnarl:.3,col:()=>0x8e8a80});
  resBotryoid('bone',0,.03*S,.2*S,.42*S,4+rich*3,L.smith,{S:S,scale:.7});
  return;
 }
 if(v===2){
  /* Rift hydrothermal sphalerite-galena-barite sulfide mound */
  resApron(sul,0,0,.68*S,.6*S,.055*S,resC(sul,0x4e443c));
  for(let i=0;i<3+rich*2;i++){
   const a=i/(3+rich*2)*TAU+rr(-.2,.2),r=i===0?0:rr(.18,.42)*S,h=(i===0?.44:.28)*S*(1+rich*.14);
   resTor(sul,Math.cos(a)*r,0,Math.sin(a)*r,.22*S,h,.2*S,resC(sul,0x483e36),{det:2,cleave:3,gnarl:.3});
   resCrystalCluster(spk,Math.cos(a)*r,h*.55,Math.sin(a)*r,3+rich,.055*S,[resC(spk,L.vein[0]),resC(gal,0xb0b4bc)],{sides:4,spread:.65});
  }
  resCrystalCluster('bone',.14*S,.04*S,.18*S,4+rich*2,.06*S,[0xf2efe8],{blade:true,spread:.7});
  return;
 }
 /* v=0: Resinous blackjack & honey sphalerite lode under gossan with white goslarite bloom */
 resOutcrop(S*.92,rich,(i,bw,bh,bd)=>{
  resTor(gk,0,bh*.68,0,bw*.88,bh*.3,bd*.88,resC(gk,0x8a4a26),{det:1,cleave:3});
  resCrystalCluster(spk,0,bh*.42,bd*.52,3+rich*2,.06*S,[resC(spk,L.vein[0]),resC(spk,L.vein[1])],{sides:4,spread:.58});
 },{hostKey:'sphalerite',apronKey:'efflor',apronCol:resC(ek,L.pile),col:i=>resC(spk,L.host[i%2])});
 resTalus(spk,S,5+rich*5,[resC(spk,L.lump),resC(spk,L.vein[0])],{rMin:.38,rMax:.7});
}
{const node1=resNode;resNode=function(kind,grade,o){const G=RES_ORE.grades[grade];if(kind==='zinc')return resZinc(G.size,G.rank,resVarOf(kind,o));return node1(kind,grade,o);};}
Object.assign(RES_NAME,{zinc:'Zinc ore (sphalerite)'});Object.assign(RES_H,{zinc:.62});
defBuilding({key:'node-zinc-low',seed:5960,...resNodeDef('zinc','low')});
defBuilding({key:'node-zinc-medium',seed:5961,...resNodeDef('zinc','medium')});
defBuilding({key:'node-zinc-high',seed:5962,...resNodeDef('zinc','high')});

RES_LOOK.emerald={vein:[0xf0ece2,0xf6f4ee],lump:0x189658,pile:0x34463c,host:[0x26322e,0x303c36],gem:[0x169856,0x22b068,0x108248]};
RES_LOOK.turquoise={vein:[0x48b8ac,0x36aaa0,0x6cc8ba],lump:0x58beb2,pile:0xb8a88c,host:[0xdacdb4,0xccbea2]};
function resEmerald(S,rich,v){
 const L=RES_LOOK.emerald,mk=resK('schistem','stone'),pk=resK('pegmatite','stone'),gn=resK('gneiss','stone'),sm=resK('smoky','stone');
 if(v===1){
  /* Biotite-gneiss & granite pegmatite contact pocket with hexagonal beryl & smoky quartz prisms */
  resOutcrop(S*.88,rich,(i,bw,bh,bd)=>{
   resTor(pk,0,bh*.42,bd*.45,bw*.66,bh*.32,bd*.32,resC(pk,0xd8ccc0),{det:1,cleave:4,faceted:true});
   resCrystalCluster('glass',0,bh*.48,bd*.58,3+rich*2,(.06+.018*rich)*S,L.gem,{sides:6,spread:.55,tipFrac:.12,taper:.98});
   if(i%2===0)resCrystalCluster(sm,-.14*bw,bh*.46,bd*.52,2+rich,.055*S,[resC(sm,0x483c36)],{sides:6,spread:.48});
  },{hostKey:'gneiss',apronKey:'stone',col:i=>resC(gn,i%2?0x424648:0x54585c)});
  resTalus(gn,S,4+rich*5,[resC(gn,0x484c4e),L.lump],{rMin:.36,rMax:.68});
  return;
 }
 /* v=0: Muzo carbonaceous dark shale/schist slashed by snow-white calcite veins & vivid green emerald prisms */
 resOutcrop(S*.88,rich,(i,bw,bh,bd)=>{
  resTor('bone',0,bh*.45,bd*.5,bw*.74,bh*.18,bd*.26,L.vein[i%2],{det:1,cleave:5,faceted:true});
  resCrystalCluster('glass',0,bh*.48,bd*.58,3+rich*3,(.058+.018*rich)*S,L.gem,{sides:6,spread:.58,tipFrac:.1,taper:.98});
 },{hostKey:'schistem',apronKey:'schistem',apronCol:resC(mk,L.pile),strata:.6,cleave:4,col:i=>resC(mk,L.host[i%2])});
 resTalus(mk,S,4+rich*5,[resC(mk,L.host[0]),L.lump],{rMin:.36,rMax:.68});
}

function resTurquoise(S,rich,v){
 const L=RES_LOOK.turquoise,tk=resK('turq','plain'),ik=resK('ironstone','stone');
 if(v===1){
  /* Desert-varnished dark ironstone fracture studded with botryoidal robin-egg turquoise nodules */
  resOutcrop(S*.88,rich,(i,bw,bh,bd)=>{
   resBotryoid(tk,0,bh*.48,bd*.5,bw*.48,4+rich*3,[resC(tk,L.vein[0]),resC(tk,L.lump)],{S:S,scale:.72});
  },{hostKey:'ironstone',apronKey:'earth',cleave:4,col:i=>resC(ik,i%2?0x4e362a:0x5e4030)});
  resTalus(ik,S,4+rich*5,[resC(ik,0x52382c),resC(tk,L.lump)],{rMin:.36,rMax:.68});
  return;
 }
 /* v=0: Bleached arid porphyry tors netted with sky-blue spiderweb turquoise veinlets */
 resOutcrop(S*.88,rich,(i,bw,bh,bd)=>{
  for(let k=0;k<2+rich;k++){
   const side=k%2?1:-1;
   resTor(tk,rr(-.18,.18)*bw,bh*rr(.28,.68),side*bd*.52,bw*.58,bh*.18,bd*.26,resC(tk,L.vein[k%3]),{det:1,cleave:4,faceted:true});
  }
  resBotryoid(tk,0,bh*.52,bd*.52,bw*.38,2+rich*2,[resC(tk,L.lump)],{S:S,scale:.6});
 },{hostKey:'stone',apronKey:'earth',apronCol:L.pile,cleave:3,col:i=>L.host[i%2]});
 resTalus(tk,S,4+rich*5,[resC(tk,L.lump),L.host[0]],{rMin:.36,rMax:.68});
}

{const node2=resNode;resNode=function(kind,grade,o){const G=RES_ORE.grades[grade],v=resVarOf(kind,o);
 if(kind==='emerald')return resEmerald(G.size,G.rank,v);if(kind==='turquoise')return resTurquoise(G.size,G.rank,v);return node2(kind,grade,o);};}
Object.assign(RES_NAME,{emerald:'Emerald',turquoise:'Turquoise'});Object.assign(RES_H,{emerald:.58,turquoise:.58});
defBuilding({key:'node-emerald-low',seed:6810,...resNodeDef('emerald','low')});
defBuilding({key:'node-emerald-medium',seed:6811,...resNodeDef('emerald','medium')});
defBuilding({key:'node-emerald-high',seed:6812,...resNodeDef('emerald','high')});
defBuilding({key:'node-turquoise-low',seed:6820,...resNodeDef('turquoise','low')});
defBuilding({key:'node-turquoise-medium',seed:6821,...resNodeDef('turquoise','medium')});
defBuilding({key:'node-turquoise-high',seed:6822,...resNodeDef('turquoise','high')});
