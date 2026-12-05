// ================================================================= CLIFF LUNGS — the 20 native forms drawn: rings, bores, sphincters, mouths, collars,
// combs, bells, fringes, husks, breath meadows (fall-out lawns, dew coils, rime caps), and the 10 bespoke breath-guild fungoids:
//   Intake-bell & cloud-foot guild: holdclaw (Garbocingos), mistfunnel (Nantocornos), sumpfilter (Lutosagros), ribwalk (Costovijos)
//   Stair & mid-flue pressure-seam guild: ventvalve (Anatlovos), gutterskin (Rinolinos), huskmoss (Marvosamos)
//   Exhale-mouth & paramo breath-meadow guild: sporesail (Venosaglos), warmcup (Tepekrateros), frostlip (Argantolavos)
// The builders draw the records LUNG.layout (41) and LUNG.flora (50) made; they decide nothing about where. Every item is a unit geometry on the
// biome core (BIO.def / BIO.put) with bounded BIO.range and packed library detail maps.
// NOTHING GLOWS (the owner, 2026-11-02): zero emissive, zero emissiveIntensity, zero additive blending.
(function(){const {TAU,clamp,smooth,mix}=BIO.fn;
const T3=BIO.host.THREE;
BIO.kit('lung');
const LP=n=>(typeof KMAT!=='undefined'&&KMAT.mode==='lib'&&KMAT.packed)?KMAT.packed('lung',n):null;
const TX=n=>{const L=LP(n);if(!L)return null;const t=KMAT.textures(L,{aniso:4});[t.map,t.normalMap,t.roughnessMap].forEach(m=>{if(m){m.wrapS=m.wrapT=T3.RepeatWrapping;}});return t;};
const white=g=>{const n=g.attributes.position.count,c=new Float32Array(n*3).fill(1);g.setAttribute('color',new T3.BufferAttribute(c,3));if(!g.attributes.uv){const uv=new Float32Array(n*2);for(let i=0;i<n;i++){uv[i*2]=g.attributes.position.getX(i)*.5+.5;uv[i*2+1]=g.attributes.position.getY(i);}g.setAttribute('uv',new T3.BufferAttribute(uv,2));}return g;};
const RIBS=6,RIBAMP=.045;
const ridge=f=>{const c=.5+.5*Math.cos(TAU*f);return c*c*c;};

// ---------------------------------------------------------------- unit tubes & geometry builders (all helical forms spiral right-handed)
function tube(R,nr,ny,inner,ribAmp){const pos=[],nor=[],uv=[],col=[],idx=[];
 for(let j=0;j<=ny;j++){const y=j/ny;for(let i=0;i<=nr;i++){const a=i/nr*TAU,f=RIBS*a/TAU+y,rg=ridge(f-Math.floor(f)),r=R*(1+(inner?-1:1)*ribAmp*rg);
  pos.push(Math.cos(a)*r,y,Math.sin(a)*r);nor.push(Math.cos(a)*(inner?-1:1),0,Math.sin(a)*(inner?-1:1));uv.push(i/nr*4,y*2);const c=inner?.7+.3*rg:.8+.2*rg;col.push(c,c,c);}}
 for(let j=0;j<ny;j++)for(let i=0;i<nr;i++){const a=j*(nr+1)+i,b=a+nr+1;if(inner)idx.push(a,a+1,b,b,a+1,b+1);else idx.push(a,b,a+1,b,b+1,a+1);}
 const g=new T3.BufferGeometry();g.setAttribute('position',new T3.Float32BufferAttribute(pos,3));g.setAttribute('normal',new T3.Float32BufferAttribute(nor,3));
 g.setAttribute('uv',new T3.Float32BufferAttribute(uv,2));g.setAttribute('color',new T3.Float32BufferAttribute(col,3));g.setIndex(idx);return g;}

function mergeNI(G){const P=[],N=[],U=[];G.forEach(g=>{const ng=g.index?g.toNonIndexed():g,pa=ng.attributes.position,na=ng.attributes.normal,ua=ng.attributes.uv;
 P.push(...pa.array);N.push(...na.array);if(ua)U.push(...ua.array);else for(let i=0;i<pa.count;i++)U.push(pa.getX(i)+.5,pa.getY(i));});
 const m=new T3.BufferGeometry();m.setAttribute('position',new T3.Float32BufferAttribute(P,3));m.setAttribute('normal',new T3.Float32BufferAttribute(N,3));
 m.setAttribute('uv',new T3.Float32BufferAttribute(U,2));return m;}

const lathe=(pts,seg)=>white(new T3.LatheGeometry(pts.map(p=>new T3.Vector2(p[0],p[1])),seg==null?20:seg));

function gridGeo(nu,nv,fn,wrapU){const pos=[],uv=[],col=[],idx=[];
 for(let j=0;j<=nv;j++){const v=j/nv;for(let i=0;i<=nu;i++){const u=i/nu,q=fn(u,v);pos.push(q[0],q[1],q[2]);uv.push(u*(q[6]==null?1:q[6]),v*(q[7]==null?1:q[7]));col.push(q[3],q[4],q[5]);}}
 for(let j=0;j<nv;j++)for(let i=0;i<nu;i++){const a=j*(nu+1)+i,b=a+nu+1;idx.push(a,b,a+1,b,b+1,a+1);}
 const g=new T3.BufferGeometry();g.setAttribute('position',new T3.Float32BufferAttribute(pos,3));g.setAttribute('uv',new T3.Float32BufferAttribute(uv,2));
 g.setAttribute('color',new T3.Float32BufferAttribute(col,3));g.setIndex(idx);g.computeVertexNormals();return g;}

// ---------------------------------------------------------------- materials (packed library textures; 0 emissive, 0 soot)
const BM=(key,o)=>BIO.animMat('lung:'+key,Object.assign({mode:'breath',vertexColors:true},o));
const skinT=TX('lung.skin'),boreT=TX('lung.bore'),collarT=TX('lung.collar'),huskT=TX('lung.husk'),combT=TX('lung.comb');
const chitinT=TX('lung.chitin'),funnelT=TX('lung.funnel'),sieveT=TX('lung.sieve'),bracketT=TX('lung.bracket'),valveT=TX('lung.valve');
const gutterT=TX('lung.gutter'),velvetT=TX('lung.velvet'),vaneT=TX('lung.vane'),chaliceT=TX('lung.chalice'),crustT=TX('lung.crust');
const withMaps=(m,t,ns)=>{if(t){if(t.normalMap){m.normalMap=t.normalMap;m.normalScale=new T3.Vector2(ns==null?.8:ns,ns==null?.8:ns);}if(t.roughnessMap)m.roughnessMap=t.roughnessMap;}return m;};

const M={
 skin:withMaps(BM('skin',{tex:skinT&&skinT.map,pbr:{roughness:.72},breath:{key:'lungsheen',shape:'bulge',amp:.012,albedo:.72,rough:-.42}}),skinT),
 bore:withMaps(BM('bore',{tex:boreT&&boreT.map,pbr:{roughness:.45},breath:{key:'lungsheen',shape:'bulge',amp:0,rough:-.3}}),boreT),
 joint:withMaps(BM('joint',{tex:skinT&&skinT.map,pbr:{roughness:.6},breath:{key:'lungslack',shape:'bulge',amp:-.16}}),skinT),
 husk:withMaps(new T3.MeshStandardMaterial({vertexColors:true,map:huskT&&huskT.map,roughness:.95,metalness:0,side:T3.DoubleSide}),huskT,.6),
 huskbore:new T3.MeshLambertMaterial({vertexColors:true,map:boreT&&boreT.map,side:T3.DoubleSide}),
 mouth:withMaps(new T3.MeshStandardMaterial({vertexColors:true,map:skinT&&skinT.map,roughness:.6,metalness:0,side:T3.DoubleSide}),skinT),
 collar:withMaps(new T3.MeshStandardMaterial({vertexColors:true,map:collarT&&collarT.map,roughness:.22,metalness:0,side:T3.DoubleSide}),collarT,1),
 comb:withMaps(new T3.MeshStandardMaterial({vertexColors:true,map:combT&&combT.map,roughness:.3,metalness:0,side:T3.DoubleSide}),combT,1),
 drip:BM('drip',{pbr:{roughness:.08},breath:{key:'lungdrip',shape:'stream',amp:.6}}),
 fringe:BM('fringe',{tex:combT&&combT.map,breath:{key:'lungdraw',shape:'stream',amp:.9,top:1}}),
 fringeOut:BM('fringeout',{tex:combT&&combT.map,breath:{key:'lungcold',shape:'stream',amp:.9,top:1}}),
 hold:new T3.MeshStandardMaterial({vertexColors:true,map:chitinT&&chitinT.map,roughness:.78,metalness:0,side:T3.DoubleSide}),
 funnel:BM('funnel',{tex:funnelT&&funnelT.map,pbr:{roughness:.52},side:T3.DoubleSide,breath:{key:'lungdraw',shape:'stream',amp:.14,top:1}}),
 sieve:new T3.MeshStandardMaterial({vertexColors:true,map:sieveT&&sieveT.map,roughness:.48,metalness:0,side:T3.DoubleSide}),
 bracket:new T3.MeshStandardMaterial({vertexColors:true,map:bracketT&&bracketT.map,roughness:.74,metalness:0,side:T3.DoubleSide}),
 valve:BM('valve',{tex:valveT&&valveT.map,pbr:{roughness:.58},side:T3.DoubleSide,breath:{key:'lungslack',shape:'bulge',amp:.14}}),
 gutter:new T3.MeshStandardMaterial({vertexColors:true,map:gutterT&&gutterT.map,roughness:.32,metalness:0,side:T3.DoubleSide}),
 plant:new T3.MeshStandardMaterial({vertexColors:true,map:gutterT&&gutterT.map,roughness:.46,metalness:0,side:T3.DoubleSide}),
 velvet:new T3.MeshStandardMaterial({vertexColors:true,map:velvetT&&velvetT.map,roughness:.88,metalness:0,side:T3.DoubleSide}),
 vane:BM('vane',{tex:vaneT&&vaneT.map,pbr:{roughness:.62},side:T3.DoubleSide,breath:{key:'lungdraw',shape:'stream',amp:.18,top:1}}),
 chalice:new T3.MeshStandardMaterial({vertexColors:true,map:chaliceT&&chaliceT.map,roughness:.42,metalness:0,side:T3.DoubleSide}),
 crust:new T3.MeshStandardMaterial({vertexColors:true,map:crustT&&crustT.map,roughness:.68,metalness:0,side:T3.DoubleSide}),
 lawn:new T3.MeshLambertMaterial({vertexColors:true,side:T3.DoubleSide})
};

const SHEEN_W=.3;LUNG.SHEEN_W=SHEEN_W;
if(typeof KHOOK!=='undefined')[M.skin,M.bore].forEach(m=>KHOOK.add(m,'lung:sheenband',{vertex:{at:[{at:' vBrK = _br();',after:' vBrK = smoothstep(0.0,'+KHOOK.glf(SHEEN_W*.25)+',uBreath-aP1.x)*(1.0-smoothstep('+KHOOK.glf(SHEEN_W*.5)+','+KHOOK.glf(SHEEN_W)+',uBreath-aP1.x));'}]}},{key:'lung-sheenband'}));
LUNG.sheenK=(s,lag,w)=>{w=w===undefined?SHEEN_W:w;const c=(v,a,b)=>v<a?a:v>b?b:v,sm=(a,b,x)=>{const t=c((x-a)/(b-a),0,1);return t*t*(3-2*t);};return w==null?c((s-lag)/Math.max(1-lag,.001),0,1):sm(0,w*.25,s-lag)*(1-sm(w*.5,w,s-lag));};

// ---------------------------------------------------------------- existing 10 core forms' geometries
function huskTube(){const nr=36,ny=6,R=1,pos=[],nor=[],uv=[],col=[],idx=[];
 const split=(a,y)=>{const f=RIBS*a/TAU+y,k=Math.floor(f),fr=f-k;return (((k%RIBS)+RIBS)%RIBS===1||((k%RIBS)+RIBS)%RIBS===4)?fr:-1;};
 for(let j=0;j<=ny;j++){const y=j/ny;for(let i=0;i<=nr;i++){const a=i/nr*TAU,f=RIBS*a/TAU+y,rg=ridge(f-Math.floor(f)),sp=split(a,y),curl=sp>=0?.1*Math.max(0,1-Math.abs(sp-.5)*3):0,r=R*(1+RIBAMP*rg+curl);
  pos.push(Math.cos(a)*r,y,Math.sin(a)*r);nor.push(Math.cos(a),0,Math.sin(a));uv.push(i/nr*4,y*2);const c=.78+.22*rg-(curl>0?.12:0);col.push(c,c,c);}}
 for(let j=0;j<ny;j++)for(let i=0;i<nr;i++){const am=(i+.5)/nr*TAU,ym=(j+.5)/ny,sp=split(am,ym);if(sp>.35&&sp<.65)continue;
  const a=j*(nr+1)+i,b=a+nr+1;idx.push(a,b,a+1,b,b+1,a+1);}
 const g=new T3.BufferGeometry();g.setAttribute('position',new T3.Float32BufferAttribute(pos,3));g.setAttribute('normal',new T3.Float32BufferAttribute(nor,3));
 g.setAttribute('uv',new T3.Float32BufferAttribute(uv,2));g.setAttribute('color',new T3.Float32BufferAttribute(col,3));g.setIndex(idx);return g;}

const huskG=huskTube();
const ringG=tube(1,24,4,false,RIBAMP),boreG=tube(.7,16,2,true,.06),ringLoG=tube(1,10,1,false,0);
const jointG=lathe([[.98,-.06],[1.09,-.03],[1.12,0],[1.09,.03],[.98,.06],[.86,.02],[.84,-.02]],20);
const mouthG=lathe([[1,0],[1.02,.35],[1.12,.7],[1.32,.95],[1.5,1.08],[1.56,1.14],[1.46,1.16],[1.24,1.06],[.92,.92]],22);
const collarG=lathe([[.55,.55],[.85,.5],[1.15,.32],[1.35,.12],[1.42,-.05],[1.4,-.4]],24);
const combG=(function(){const g=tube(.86,16,1,true,0);g.translate(0,.15,0);g.scale(1,.75,1);return g;})();
const dripG=(function(){const g=new T3.SphereGeometry(1,6,4);g.scale(.5,1,.5);return white(g);})();
const bellG=lathe([[1,0],[1.06,.25],[1.22,.5],[1.55,.72],[2.05,.88],[2.55,1.0],[2.7,1.06],[2.58,1.1],[2.3,1.02]],24);
const fringeG=(function(){const g=new T3.PlaneGeometry(.35,1,1,4);g.translate(0,-.5,0);return white(g);})();
const holdG=(function(){const g=new T3.CylinderGeometry(.35,.6,1,6,1);g.translate(0,.5,0);return white(g);})();

const dewG=(function(){const P=[];for(let k=0;k<=10;k++)P.push(new T3.Vector3(0,k/10*.45,0));
 for(let k=1;k<=40;k++){const t=k/40,a=Math.PI-t*TAU*1.25,r=.2*(1-.78*t);P.push(new T3.Vector3(.2+Math.cos(a)*r,.45+Math.sin(a)*r,0));}
 const g=new T3.TubeGeometry(new T3.CatmullRomCurve3(P),48,.035,5,false);const parts=[g];
 [.3,.55,.8].forEach(t=>{const a=Math.PI-t*TAU*1.25,r=.2*(1-.78*t),s=new T3.SphereGeometry(.03,5,4);s.translate(.2+Math.cos(a)*r,.45+Math.sin(a)*r+.03,0);parts.push(s);});
 const m=mergeNI(parts);
 const n=m.attributes.position.count,c=new Float32Array(n*3);for(let i=0;i<n;i++){const y=m.attributes.position.getY(i);const v=.75+.25*clamp(y/.6,0,1);c[i*3]=v;c[i*3+1]=v;c[i*3+2]=v;}
 m.setAttribute('color',new T3.BufferAttribute(c,3));return m;})();

const rimeG=(function(){const g=new T3.SphereGeometry(1,14,6,0,TAU,0,Math.PI*.5);const p=g.attributes.position,n=p.count,c=new Float32Array(n*3);
 for(let i=0;i<n;i++){const x=p.getX(i),y=p.getY(i),z=p.getZ(i),a=Math.atan2(z,x),f=1+.08*Math.cos(5*a+6*y);p.setXYZ(i,x*f,y*.42,z*f);const w=smooth(.55,.95,y),v=.55+.4*w;c[i*3]=v;c[i*3+1]=v;c[i*3+2]=v+.04*w;}
 g.setAttribute('color',new T3.BufferAttribute(c,3));g.computeVertexNormals();return g;})();

const lawnG=(function(){const P=[],Cc=[],tri=(a,b,c,ca,cb,cc)=>{P.push(...a,...b,...c);Cc.push(...ca,...cb,...cc);};const STEM=[.55,.62,.4],LEAF=[.75,1,.6],TIP=[.95,1,.75];
 for(let k=0;k<3;k++){const a=k*2.1+.4,ox=Math.cos(a)*.18*(k?1:0),oz=Math.sin(a)*.18*(k?1:0),h=.55+.25*k%2,lean=.08;
  const top=[ox+Math.cos(a)*lean,h,oz+Math.sin(a)*lean];tri([ox-.02,0,oz],[ox+.02,0,oz],top,STEM,STEM,STEM);
  for(const sd of[-1,1]){const dx=Math.cos(a+sd*1.4)*.32,dz=Math.sin(a+sd*1.4)*.32,px=-dz*.35,pz=dx*.35,tip=[top[0]+dx,top[1]+.06,top[2]+dz],m1=[top[0]+dx*.5+px,top[1]+.05,top[2]+dz*.5+pz],m2=[top[0]+dx*.5-px,top[1]+.02,top[2]+dz*.5-pz];
   tri(top,m1,tip,LEAF,LEAF,TIP);tri(top,tip,m2,LEAF,TIP,LEAF);}}
 const g=new T3.BufferGeometry();g.setAttribute('position',new T3.Float32BufferAttribute(P,3));g.setAttribute('color',new T3.Float32BufferAttribute(Cc,3));g.computeVertexNormals();return g;})();

// ---------------------------------------------------------------- the 10 new bespoke breath-coupled fungoid geometries
/* 11. holdclaw (Garbocingos): 4 right-handed twisted chitinous root-talons gripping rock from a central tendon boss */
const clawG=(function(){const parts=[];
 const boss=new T3.SphereGeometry(.28,6,4,0,TAU,0,Math.PI*.6);boss.scale(1,.9,1);boss.translate(0,.02,0);parts.push(boss);
 for(let k=0;k<4;k++){const a0=k/4*TAU+.35,pts=[];
  for(let j=0;j<=5;j++){const t=j/5,ang=a0+t*.58,rr=.14+t*.82,yy=.22*(1-t)-.08*t*t+.09*Math.sin(t*Math.PI);
   pts.push(new T3.Vector3(Math.cos(ang)*rr,yy,Math.sin(ang)*rr));}
  const tg=new T3.TubeGeometry(new T3.CatmullRomCurve3(pts),5,.11,4,false);
  const pa=tg.attributes.position;for(let i=0;i<pa.count;i++){const r=Math.hypot(pa.getX(i),pa.getZ(i)),k2=clamp(1.15-.75*r,0.22,1.1);pa.setY(i,pa.getY(i)*k2);}
  tg.computeVertexNormals();parts.push(tg);}
 const m=mergeNI(parts),n=m.attributes.position.count,c=new Float32Array(n*3);
 for(let i=0;i<n;i++){const y=m.attributes.position.getY(i),v=.74+.24*clamp((y+.1)/.35,0,1);c[i*3]=v;c[i*3+1]=v*.92;c[i*3+2]=v*.88;}
 m.setAttribute('color',new T3.BufferAttribute(c,3));return m;})();

/* 12. mistfunnel (Nantocornos): right-handed fluted intake-draft trumpet with asymmetric droplet-catching hood */
const funnelG=gridGeo(10,6,(u,v)=>{const a=u*TAU,tw=v*TAU*.46,r=(.12+.06*Math.sin(v*Math.PI)+.46*Math.pow(v,2.1))*(1+.11*Math.cos(8*(a-tw)));
 const lean=.16*v*v,hood=1+.24*v*Math.max(0,Math.cos(a-tw*.3));const w=.74+.24*v;
 return[Math.cos(a)*r+lean,(-.03+1.03*v)*hood,Math.sin(a)*r,w*.92,w,w*1.02,2,1.5];});

/* 13. sumpfilter (Lutosagros): radially pleated fleshy floor mat in a right-handed whorl round a central sieve pore */
const sieveG=gridGeo(12,4,(u,v)=>{const a=u*TAU,r=.08+.92*v,pleat=Math.cos(12*(a-.75*v)),y=-.02+.13*Math.sin(v*Math.PI*.88)+.035*pleat*(.3+.7*v);
 const w=.72+.22*(.5+.5*pleat)*v;return[Math.cos(a)*r,y,Math.sin(a)*r,w*.9,w,w*.94,2,1];});

/* 14. ribwalk (Costovijos): 3 tiered cartilaginous shelf-brackets stepping upward in a right-handed spiral */
const bracketG=(function(){const parts=[];
 for(let k=0;k<3;k++){const y0=(k-1)*.26,aOff=(k-1)*.42,s=1-.14*Math.abs(k-1);
  const sh=gridGeo(7,3,(u,v)=>{const a=(u-.5)*Math.PI*1.08+aOff,r=(.12+.88*v)*s,rib=.025*Math.cos(9*a)*v;
   const thick=.11*(1-v*.72),y=y0+thick*(u>.02&&u<.98?1:0)+rib-.06*v*v;const w=.76+.22*v;
   return[Math.sin(a)*r,y,Math.cos(a)*r,w,w*.95,w*.88,1.5,1];});
  parts.push(sh);}
 const m=mergeNI(parts),n=m.attributes.position.count,c=new Float32Array(n*3);
 for(let i=0;i<n;i++){const z=m.attributes.position.getZ(i),v=.74+.24*clamp(z,0,1);c[i*3]=v;c[i*3+1]=v*.95;c[i*3+2]=v*.88;}
 m.setAttribute('color',new T3.BufferAttribute(c,3));return m;})();

/* 15. ventvalve (Anatlovos): 3 imbricated pressure-relief valve pads overlapping right-handed */
const valveG=(function(){const parts=[];
 for(let k=0;k<3;k++){const a0=k/3*TAU+.2,pad=gridGeo(5,3,(u,v)=>{const loc=(u-.5)*2.1,a=a0+loc*.58+.22*v,r=.14+.82*v;
  const dome=.16*Math.sin(v*Math.PI)*(1-.35*loc*loc)+.04*k,rib=.02*Math.cos(6*loc)*v;
  return[Math.cos(a)*r,dome+rib,Math.sin(a)*r,.85,.82,.78,1,1];});parts.push(pad);}
 const m=mergeNI(parts),n=m.attributes.position.count,c=new Float32Array(n*3);
 for(let i=0;i<n;i++){const y=m.attributes.position.getY(i),v=.76+.22*clamp(y/.28,0,1);c[i*3]=v;c[i*3+1]=v*.93;c[i*3+2]=v*.88;}
 m.setAttribute('color',new T3.BufferAttribute(c,3));return m;})();

/* 16. gutterskin (Rinolinos): right-handed spiral U-channelled condensate trough */
const gutterG=gridGeo(6,6,(u,v)=>{const s=(u-.5)*2,tw=v*.65,cx=Math.sin(tw)*.18,cz=Math.cos(tw)*.08;
 const x0=s*.48,z0=.28*(1-s*s),ca=Math.cos(tw*.5),sa=Math.sin(tw*.5);
 const x=cx+x0*ca-z0*sa,z=cz+x0*sa+z0*ca,w=.74+.24*Math.abs(s);
 return[x,v,z,w*.92,w,w*.94,1,2];});

/* 17. huskmoss (Marvosamos): domed decomposer felt cushion studded with 5 right-handed coiled sporocarp clubs */
const velvetG=(function(){const parts=[];
 const dome=gridGeo(9,3,(u,v)=>{const a=u*TAU,r=v,bump=1+.08*Math.cos(6*(a-.9*v)),y=-.03+.24*Math.cos(v*Math.PI*.5)*bump;
  return[Math.cos(a)*r*bump,y,Math.sin(a)*r*bump,.85,.82,.74,1.5,1.5];});parts.push(dome);
 for(let k=0;k<5;k++){const a0=k/5*TAU+.4,rr=.18+.38*(k%2?.85:.42),pts=[];
  for(let j=0;j<=5;j++){const t=j/5,ca=a0+t*TAU*.85,cr=.06*(1-.5*t);
   pts.push(new T3.Vector3(Math.cos(a0)*rr+Math.cos(ca)*cr,.12+t*.28,Math.sin(a0)*rr+Math.sin(ca)*cr));}
  parts.push(new T3.TubeGeometry(new T3.CatmullRomCurve3(pts),5,.038,3,false));}
 const m=mergeNI(parts),n=m.attributes.position.count,c=new Float32Array(n*3);
 for(let i=0;i<n;i++){const y=m.attributes.position.getY(i),v=.76+.24*clamp(y/.4,0,1);c[i*3]=v;c[i*3+1]=v*.95;c[i*3+2]=v*.82;}
 m.setAttribute('color',new T3.BufferAttribute(c,3));return m;})();

/* 18. sporesail (Venosaglos): tall right-handed helical chitinous plume-vane fin */
const vaneG=gridGeo(6,8,(u,v)=>{const s=(u-.5)*2,wEnv=Math.sin(Math.pow(v,.65)*Math.PI*.92)*(.42+.06*Math.cos(5*v)),tw=v*TAU*.42;
 const x0=s*wEnv,z0=.07*(1-s*s)+.025*Math.cos(6*s),lean=.18*v*v;
 const x=x0*Math.cos(tw)-z0*Math.sin(tw),z=x0*Math.sin(tw)+z0*Math.cos(tw)+lean,c=.74+.25*Math.abs(s)*.6+.12*v;
 return[x,-.03+1.03*v,z,c,c*.92,c*.86,1,2];});

/* 19. warmcup (Tepekrateros): cluster of 3 rosy-cream right-handed fluted steam-condensate chalices */
const chaliceG=(function(){const parts=[];
 [[0,0,1],[.34,.18,.76],[-.28,.26,.66]].forEach(cfg=>{const ox=cfg[0],oz=cfg[1],sc=cfg[2];
  const cup=gridGeo(9,4,(u,v)=>{const a=u*TAU,tw=v*.65,flute=1+.09*Math.cos(7*(a-tw))*v;
   const r=(.11+.34*Math.pow(v,1.45))*flute*sc,y=(-.03+.92*v+.04*Math.sin(7*(a-tw))*v)*sc;
   return[ox+Math.cos(a)*r,y,oz+Math.sin(a)*r,.92,.86,.84,1.5,1];});parts.push(cup);
  const pool=new T3.CircleGeometry(.26*sc,7);pool.rotateX(-Math.PI*.5);pool.translate(ox,.62*sc,oz);parts.push(pool);});
 const m=mergeNI(parts),n=m.attributes.position.count,c=new Float32Array(n*3);
 for(let i=0;i<n;i++){const y=m.attributes.position.getY(i),v=.78+.22*clamp(y/.9,0,1);c[i*3]=v;c[i*3+1]=v*.92;c[i*3+2]=v*.88;}
 m.setAttribute('color',new T3.BufferAttribute(c,3));return m;})();

/* 20. frostlip (Argantolavos): curled frost-rimmed right-handed involute chitinous scroll */
const scrollG=gridGeo(12,4,(u,v)=>{const a=u*TAU*1.35,r=.48*(1-.66*u),y=-.03+(.22+.48*v)*(1-.18*u)+.08*u;
 const rime=smooth(.58,.96,v),base=.68+.3*rime;
 return[Math.cos(a)*r,y,Math.sin(a)*r,base*(.86+.14*rime),base*(.88+.12*rime),base*(.94+.06*rime),2,1];});

// ---------------------------------------------------------------- single-line BIO.def registrations (checked by check_cells.py)
const A2=['aP0','aP1'];
BIO.def('lring',ringG,M.skin,{attrs:A2,label:'Lung ring (ringos): a coral-like colony\'s individual, banded by the pressure it was born at',cap:20000,capWhy:'a ring is drawn every 10 m of a 3 km lung'});
BIO.def('lringlo',ringLoG,M.skin,{attrs:A2,label:'Lung ring (ringos), far'});
BIO.def('lbore',boreG,M.bore,{attrs:A2,label:'The bore: the lung\'s ribbed inside, the film running down it'});
BIO.def('ljoint',jointG,M.joint,{attrs:A2,label:'A ring\'s joint: the sphincter that meters the bore'});
BIO.def('lhusk',huskG,M.husk,{label:'Husk (huscos): a dead lung, dry and pale, split along its ribs, banded even dead'});
BIO.def('lhuskbore',boreG,M.huskbore,{label:'A husk\'s bore: a dry hollow road'});
BIO.def('lmouth',mouthG,M.mouth,{label:'Mouth (Uxomouthos): the lung\'s growing end on the lip'});
BIO.def('lcollar',collarG,M.collar,{label:'The weeping collar: wet black flesh dripping the day\'s condensate (Clivodeuos) into the well'});
BIO.def('lcomb',combG,M.comb,{label:'Throat comb (combos): wet black combs holding the film and the catch'});
BIO.def('ldrip',dripG,M.drip,{attrs:A2,label:'The collar\'s drip'});
BIO.def('lbell',bellG,M.mouth,{label:'Intake bell (Andemouthos): the lung\'s root end in the canopy, gaping north'});
BIO.def('lfringe',fringeG,M.fringe,{attrs:A2,label:'Strainer fringe (Siltovilos): streams inward on the draw'});
BIO.def('lfringeout',fringeG,M.fringeOut,{attrs:A2,label:'Strainer fringe (Siltovilos): streams outward on the cold breath'});
BIO.def('lhold',holdG,M.hold,{label:'A bell\'s holdfast: it grips and eats the rock'});
BIO.def('ldewcoil',dewG,M.plant,{label:'Dew coil (Deuocoilos): a crozier that never unrolls, holding the condensate in its curl'});
BIO.def('lrimecap',rimeG,M.crust,{label:'Rime cap (Argantocapos): crusted white every night, wet every noon'});
BIO.def('lfallout',lawnG,M.lawn,{label:'Fall-out lawn (Gunglomagos): the hyperjungle\'s seedlings, sprouted in the exhale',cap:60000,capWhy:'a lawn of seedlings downwind of every live mouth'});
BIO.def('lholdclaw',clawG,M.hold,{label:'Crag-claw holdfast (Garbocingos): right-handed chitinous root-tendons gripping cliff rock'});
BIO.def('lmistfunnel',funnelG,M.funnel,{attrs:A2,label:'Draft-horn (Nantocornos): right-handed fluted intake-draft trumpet catching low cloud mist'});
BIO.def('lsumpfilter',sieveG,M.sieve,{label:'Sump-sieve mat (Lutosagros): pleated fleshy floor mat round intake drip-aprons'});
BIO.def('lribwalk',bracketG,M.bracket,{label:'Rib-shelf bracket (Costovijos): tiered cartilaginous shelf fungus stepping up outer lung seams'});
BIO.def('lventvalve',valveG,M.valve,{attrs:A2,label:'Breath-flap (Anatlovos): overlapping pressure-relief valve pads along ring joints'});
BIO.def('lgutterskin',gutterG,M.gutter,{label:'Condensate-gutter (Rinolinos): right-handed spiral drainage trough channelling warm flue water'});
BIO.def('lhuskmoss',velvetG,M.velvet,{label:'Husk-velvet (Marvosamos): grey-ochre decomposer felt digesting collapsed huscos rings'});
BIO.def('lsporesail',vaneG,M.vane,{attrs:A2,label:'Plume-vane (Venosaglos): right-handed helical spore-catching fin leaning into the warm updraft'});
BIO.def('lwarmcup',chaliceG,M.chalice,{label:'Plume-chalice (Tepekrateros): clustered rosy-cream steam-condensate cups in the thaw ring'});
BIO.def('lfrostlip',scrollG,M.crust,{label:'Rime-scroll (Argantolavos): curled frost-rimmed chitinous scroll at the outer cold edge'});

// ---------------------------------------------------------------- the drawing
const lin=c=>{const q=new T3.Color(c[0],c[1],c[2]);return q;};
const BONE=[.86,.83,.76],PALE=[.84,.8,.72];
const m4=new T3.Matrix4(),vx=new T3.Vector3(),vy=new T3.Vector3(),vz=new T3.Vector3();
function frame(dir,n){vy.set(dir[0],dir[1],dir[2]).normalize();vz.set(n[0],n[1],n[2]);vz.addScaledVector(vy,-vz.dot(vy));if(vz.lengthSq()<1e-6)vz.set(0,0,1).addScaledVector(vy,-vy.z);vz.normalize();
 vx.crossVectors(vy,vz);m4.makeBasis(vx,vy,vz);return new T3.Quaternion().setFromRotationMatrix(m4);}
const qUpTo=(d)=>new T3.Quaternion().setFromUnitVectors(new T3.Vector3(0,1,0),new T3.Vector3(d[0],d[1],d[2]).normalize());

LUNG.DRAWN={rings:[],segs:0,mouths:0,bells:0,husks:0,lawn:0,dew:0,rime:0,holdclaw:0,mistfunnel:0,sumpfilter:0,ribwalk:0,ventvalve:0,gutterskin:0,huskmoss:0,sporesail:0,warmcup:0,frostlip:0,shedHusks:0};

LUNG.build=function(opt){opt=opt||{};const L=opt.layout,ground=opt.ground||BIO.terrainH,normal=opt.normal,deckY=opt.deckY==null?-1e9:opt.deckY,q=opt.quality==null?1:opt.quality;
 if(!L)throw new Error('LUNG.build: opt.layout (LUNG.layout\'s result)');
 const out={lungs:L.lungs.length,segs:0,tris:0};const D=LUNG.DRAWN;const k0=BIO.kitName;BIO.kit('lung');const r0=BIO.range;
 BIO.cur='lung/lungs';
 for(const l of L.lungs){const F=l.pts.slice().reverse(),acc=[0];for(let i=1;i<F.length;i++)acc.push(acc[i-1]+Math.hypot(F[i][0]-F[i-1][0],F[i][1]-F[i-1][1],F[i][2]-F[i-1][2]));
  const total=acc[acc.length-1];let ri=0;
  for(let i=0;i+1<F.length;i++){const a=F[i],b=F[i+1];if(a[1]<deckY-70&&b[1]<deckY-70)continue;const mid=(acc[i]+acc[i+1])/2;
   while(ri+1<l.rings.length&&acc[i]>=0&&mid>sumLen(l,ri+1))ri++;const R=l.rings[ri];
   const d=[b[0]-a[0],b[1]-a[1],b[2]-a[2]],len=Math.hypot(d[0],d[1],d[2]),mx=(a[0]+b[0])/2,mz=(a[2]+b[2])/2,nn=normal?normal(mx,mz):[0,1,0];
   const Q=frame(d,nn),rr=R.r*(total-mid<25&&!l.dead?mix(.82,1,clamp((total-mid)/25,0,1)):1);
   const band=LUNG.bandAt(R.atm).col,tip=!l.dead&&total-mid<25?clamp(1-(total-mid)/25,0,1):0;
   let c=band.map((v,j)=>v+(PALE[j]-v)*tip*.8);if(l.dead)c=band.map((v,j)=>v+(BONE[j]-v)*.68);
   BIO.owner=[mx,mz];const lag=.85*clamp(mid/total,0,1);
   BIO.range=7000;
   if(l.dead){BIO.put('lhusk',a,Q,[rr*l.hand,len,rr],lin(c));BIO.range=500;BIO.put('lhuskbore',a,Q,[rr*l.hand,len,rr],lin([.52,.48,.42]));}
   else{BIO.put('lring',a,Q,[rr*l.hand,len,rr],lin(c),{aP0:[0,0,0,1],aP1:[lag,0,0,0],label:'Lung ring (ringos) '+(R.n+1)+' of '+l.rings.length+' of '+l.id});
    BIO.range=500;BIO.put('lbore',a,Q,[rr*l.hand,len,rr],lin([.82,.76,.72]),{aP0:[0,0,0,1],aP1:[lag,0,0,0]});}
   const js=!l.dead?ringStart(l,acc,i):0;if(js){BIO.range=1600;BIO.put('ljoint',l.rings[js].a,Q,[rr,rr,rr],lin(c.map(v=>v*.85)),{aP0:[0,0,0,1],aP1:[0,0,0,0]});}
   if(opt.walk){const fy=rr*.55,fw=rr*.62;opt.walk.strip({a:[a[0],a[2],a[1]-fy],b:[b[0],b[2],b[1]-fy],w:fw,name:(l.dead?'the husk ':'the bore of ')+l.id,tag:'lung-bore'});out.walk=(out.walk||0)+1;}
   out.segs++;}
  if(l.mouth){const Mo=L.mouths.find(m=>m.id===l.mouth),gy=ground(Mo.x,Mo.z),ax=[Mo.lean[0]*.42,1,Mo.lean[1]*.42],Q=qUpTo(ax),c=LUNG.bandAt(l.atm1).col.map((v,j)=>v+(PALE[j]-v)*.55);
   BIO.owner=[Mo.x,Mo.z];BIO.range=6000;const y0=gy-Mo.r*.25;
   BIO.put('lmouth',[Mo.x,y0,Mo.z],Q,[Mo.r,Mo.r*1.3,Mo.r],lin(l.dead?BONE:c));
   BIO.range=2500;BIO.put('lcollar',[Mo.x,gy-.2,Mo.z],null,[Mo.collar,Mo.r*.55,Mo.collar],lin(l.dead?[.55,.52,.46]:[.24,.22,.2]));
   if(!l.dead){BIO.range=450;BIO.put('lcomb',[Mo.x,y0,Mo.z],Q,[Mo.r,Mo.r*1.3,Mo.r],lin([.24,.22,.2]));
    BIO.range=300;for(let k=0;k<18;k++){const a=k/18*TAU,rx=Mo.collar*1.36,x=Mo.x+Math.cos(a)*rx,z=Mo.z+Math.sin(a)*rx;BIO.put('ldrip',[x,ground(x,z)+.25,z],null,.06,lin([.7,.74,.76]),{aP0:[0,-1,0,1],aP1:[KRAND.unit(KRAND.hash(0x1A6,k,D.mouths,0xD41))*.6,0,0,0]});}}
   D.mouths++;}
  if(l.bell){const B=L.bells.find(b=>b.id===l.bell),out2=[B.face[0]*.75,.65,B.face[1]*.75],Q=qUpTo(out2),c=LUNG.bandAt(l.atm0).col;
   BIO.owner=[B.x,B.z];BIO.range=4000;const s=B.r/2.6;BIO.put('lbell',[B.x,B.y,B.z],Q,[s*l.hand,s*1.4,s],lin(l.dead?BONE:c));
   for(let k=0;k<4;k++){const a=k/4*TAU+.4,hx=B.x+Math.cos(a)*s*1.25,hz=B.z+Math.sin(a)*s*1.25,hy=ground(hx,hz);if(B.y-hy<.3)continue;BIO.range=1500;BIO.put('lhold',[hx,hy-.5,hz],null,[s*.5,B.y-hy+.5+s*.15,s*.5],lin([.46,.38,.35]));}
   if(!l.dead){BIO.range=450;BIO.put('lcomb',[B.x,B.y,B.z],Q,[s*1.12*l.hand,s*.95,s*1.12],lin([.24,.22,.2]));
    const ax=new T3.Vector3(out2[0],out2[1],out2[2]).normalize(),lip=new T3.Vector3(),p=new T3.Vector3();BIO.range=900;
    for(let k=0;k<28;k++){const a=k/28*TAU;lip.set(Math.cos(a)*2.55*s,1.05*s*1.4,Math.sin(a)*2.55*s).applyQuaternion(Q);p.set(B.x,B.y,B.z).add(lip);
     const inw=lip.clone().multiplyScalar(-1).addScaledVector(ax,-.4).normalize(),outw=lip.clone().normalize().addScaledVector(ax,.6).normalize(),len=s*(1.6+.8*KRAND.unit(KRAND.hash(0x1A6,k,D.bells,0xF51)));
     const fq=new T3.Quaternion().setFromUnitVectors(new T3.Vector3(0,-1,0),new T3.Vector3(0,-1,0));
     BIO.put(k%2?'lfringeout':'lfringe',[p.x,p.y,p.z],fq,[s,len,s],lin(k%2?[.48,.36,.6]:[.42,.3,.54]),{aP0:k%2?[outw.x,outw.y,outw.z,1]:[inw.x,inw.y,inw.z,1],aP1:[0,0,0,0]});}}
   D.bells++;}
  if(l.dead)D.husks++;
  BIO.record({name:(l.dead?'Husk (huscos) ':l.mirror?'Mirror lung (Levtobrethos) ':'Cliff lung (Clivobrethos) ')+l.id+': '+l.rings.length+' rings, '+l.len+' m, '+l.atm0.toFixed(2)+' to '+l.atm1.toFixed(2)+' atm',kind:'lung',lung:l.id,
   x:l.pts[0][0],z:l.pts[0][2],y:l.pts[l.pts.length-1][1],r:l.r,h:l.pts[0][1]-l.pts[l.pts.length-1][1]});}
 D.segs+=out.segs;

 // ---- THE BREATH MEADOWS: fall-out lawn, dew coils, rime caps
 BIO.cur='lung/meadow';
 for(const W of L.lawns){const n=Math.round(W.len*W.w/6*q),u=(k,c)=>KRAND.unit(KRAND.hash(0x1A6,W.lung.length*131+k,c,0x1A3));
  for(let k=0;k<n;k++){const a=(u(k,1)*2-1),b=(u(k,2)*2-1),qq=Math.hypot(a,b);if(qq>1.15)continue;const x=W.x+W.ax*a*W.len*.5-W.az*b*W.w*.5,z=W.z+W.az*a*W.len*.5+W.ax*b*W.w*.5;
   if(BIO.waterH(x,z)>-1e8)continue;const y=ground(x,z),edge=smooth(.55,1.1,qq);
   BIO.owner=[x,z];
   if(qq<1&&u(k,3)>.08){BIO.range=650;const s=.3+.35*u(k,4)*(1-.6*edge);
    const c=[.42+.35*edge*u(k,5),.62-.22*edge,.22+.05*edge];BIO.put('lfallout',[x,y-.02,z],BIO.fn.qEuler(0,u(k,6)*TAU,0),[s*1.4,s,s*1.4],lin(c));D.lawn++;}
   else if(qq<1.05&&u(k,3)<.08){BIO.range=320;const s=.5+.5*u(k,7);BIO.put('ldewcoil',[x,y-.02,z],BIO.fn.qEuler(0,u(k,8)*TAU,0),s,lin([.58,.5,.44]));D.dew++;}
   else if(qq>=1){BIO.range=500;const s=.25+.35*u(k,9);BIO.put('lrimecap',[x,y-.05,z],BIO.fn.qEuler(0,u(k,10)*TAU,0),s,lin([.72,.74,.76]));D.rime++;}}}
 for(const Mo of L.mouths){if(!Mo.live)continue;for(let k=0;k<10;k++){const u=c=>KRAND.unit(KRAND.hash(0x1A6,k,c,Mo.lung.length*7+0x1D3)),a=u(1)*TAU,r=Mo.collar*(1.5+u(2)*1.4),x=Mo.x+Math.cos(a)*r,z=Mo.z+Math.sin(a)*r;
  if(BIO.waterH(x,z)>-1e8)continue;BIO.owner=[x,z];BIO.range=320;BIO.put('ldewcoil',[x,ground(x,z)-.02,z],BIO.fn.qEuler(0,u(3)*TAU,0),.6+.5*u(4),lin([.58,.5,.44]));D.dew++;}}

 // ---- THE 10 BESPOKE BREATH-COUPLED FUNGOID GUILDS (50-biome-lung-species.js LUNG.flora)
 if(typeof LUNG.flora==='function'){
  const FL=LUNG.flora(L,{ground,waterH:BIO.waterH,normal,deckY,station:opt.station,quality:q,clip:opt.clip});
  LUNG.FLORA=FL;

  /* shed collapsed huscos ring drums on talus/benches */
  BIO.cur='lung/lungs';
  for(const H of FL.shedHusks){
   const Q=frame([Math.sin(H.yaw),0,Math.cos(H.yaw)],[0,1,0]);
   const c=H.col.map((v,j)=>v+(BONE[j]-v)*.72);
   BIO.owner=[H.x,H.z];BIO.range=2200;
   BIO.put('lhusk',[H.x-Math.sin(H.yaw)*H.len*.5,H.y,H.z-Math.cos(H.yaw)*H.len*.5],Q,[H.r,H.len,H.r],lin(c));
   BIO.range=450;BIO.put('lhuskbore',[H.x-Math.sin(H.yaw)*H.len*.5,H.y,H.z-Math.cos(H.yaw)*H.len*.5],Q,[H.r,H.len,H.r],lin([.52,.48,.42]));
   D.shedHusks++;
  }

  /* cliff & ring epibionts: holdclaw, ribwalk, ventvalve, gutterskin, huskmoss */
  for(const P of FL.holdclaw){
   BIO.owner=[P.x,P.z];BIO.range=900;
   BIO.put('lholdclaw',[P.x,P.y,P.z],BIO.fn.qEuler(0,P.yaw,0),[P.s*P.hand,P.s*.85,P.s],lin([.48,.36,.32]));D.holdclaw++;
  }
  for(const P of FL.ribwalk){
   const Q=frame(P.dir,P.out),band=LUNG.bandAt(P.atm).col,c=[mix(band[0],.62,.5),mix(band[1],.52,.5),mix(band[2],.38,.5)];
   BIO.owner=[P.x,P.z];BIO.range=850;
   BIO.put('lribwalk',[P.x,P.y,P.z],Q,[P.s*P.hand,P.s,P.s],lin(c));D.ribwalk++;
  }
  for(const P of FL.ventvalve){
   const Q=frame(P.out,P.dir);
   BIO.owner=[P.x,P.z];BIO.range=750;
   BIO.put('lventvalve',[P.x,P.y,P.z],Q,[P.s*P.hand,P.s,P.s],lin([.58,.46,.36]),{aP0:[0,0,0,1],aP1:[P.lag,0,0,0]});D.ventvalve++;
  }
  for(const P of FL.gutterskin){
   const Q=frame(P.dir,P.out);
   BIO.owner=[P.x,P.z];BIO.range=850;
   BIO.put('lgutterskin',[P.x,P.y,P.z],Q,[P.w*P.hand,P.len,P.w],lin([.4,.5,.4]));D.gutterskin++;
  }
  for(const P of FL.huskmoss){
   const Q=(P.ny<.98)?qUpTo([P.nx,P.ny,P.nz]):BIO.fn.qEuler(0,P.yaw,0);
   BIO.owner=[P.x,P.z];BIO.range=550;
   BIO.put('lhuskmoss',[P.x,P.y,P.z],Q,[P.s*P.hand,P.s,P.s],lin([.68,.62,.46]));D.huskmoss++;
  }

  /* intake-bell & breath-meadow ground specialists: mistfunnel, sumpfilter, sporesail, warmcup, frostlip */
  BIO.cur='lung/meadow';
  for(const P of FL.mistfunnel){
   const dx=Math.cos(P.yaw),dz=Math.sin(P.yaw);
   BIO.owner=[P.x,P.z];BIO.range=550;
   BIO.put('lmistfunnel',[P.x,P.y,P.z],BIO.fn.qEuler(0,-P.yaw,0),[P.s*P.hand,P.s*1.2,P.s],lin([.34,.48,.52]),{aP0:[dx*.35,.15,dz*.35,1],aP1:[P.lag,0,0,0]});D.mistfunnel++;
  }
  for(const P of FL.sumpfilter){
   BIO.owner=[P.x,P.z];BIO.range=500;
   BIO.put('lsumpfilter',[P.x,P.y,P.z],BIO.fn.qEuler(0,P.yaw,0),[P.s*P.hand,P.s,P.s],lin([.34,.44,.4]));D.sumpfilter++;
  }
  for(const P of FL.sporesail){
   const dx=Math.cos(P.yaw),dz=Math.sin(P.yaw);
   BIO.owner=[P.x,P.z];BIO.range=600;
   BIO.put('lsporesail',[P.x,P.y,P.z],BIO.fn.qEuler(0,-P.yaw,0),[P.s*P.hand,P.s*1.35,P.s],lin([.72,.52,.38]),{aP0:[dx*.4,.2,dz*.4,1],aP1:[P.lag,0,0,0]});D.sporesail++;
  }
  for(const P of FL.warmcup){
   BIO.owner=[P.x,P.z];BIO.range=420;
   BIO.put('lwarmcup',[P.x,P.y,P.z],BIO.fn.qEuler(0,P.yaw,0),[P.s*P.hand,P.s,P.s],lin([.84,.68,.62]));D.warmcup++;
  }
  for(const P of FL.frostlip){
   BIO.owner=[P.x,P.z];BIO.range=460;
   BIO.put('lfrostlip',[P.x,P.y,P.z],BIO.fn.qEuler(0,-P.yaw,0),[P.s*P.hand,P.s,P.s],lin([.78,.8,.86]));D.frostlip++;
  }
 }

 BIO.owner=null;BIO.range=r0;BIO.cur=null;BIO.kit(k0||'');
 return Object.assign(out,{
  mouths:D.mouths,bells:D.bells,husks:D.husks,lawn:D.lawn,dew:D.dew,rime:D.rime,
  holdclaw:D.holdclaw,mistfunnel:D.mistfunnel,sumpfilter:D.sumpfilter,ribwalk:D.ribwalk,
  ventvalve:D.ventvalve,gutterskin:D.gutterskin,huskmoss:D.huskmoss,
  sporesail:D.sporesail,warmcup:D.warmcup,frostlip:D.frostlip
 });};

function sumLen(l,i){let s=0;for(let k=0;k<i&&k<l.rings.length;k++)s+=l.rings[k].len;return s;}
function ringStart(l,acc,i){for(let k=1;k<l.rings.length;k++){const s=sumLen(l,k);if(s>=acc[i]-1e-6&&s<acc[i+1])return k;}return 0;}
LUNG.dress=function(){return null;};
LUNG.flues=function(L){return (L||LUNG.L||{lungs:[]}).lungs.filter(l=>l.live).map(l=>l.id);};
BIO.kitEnd(LUNG);
})();
