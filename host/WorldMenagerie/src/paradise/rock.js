// Paradise: the rock. The mountain's surface, the cavern's floor and the cliff round it, the rock over the void, the
// shells of the halls, shafts and tunnels cut into it, and the two cut faces: the half cut's along z = ZC, and the
// quarter cut's along x = XC. Each face is one shape with the cavities through it as holes, so the section is exact.
import {indoor} from './indoor.js';
import {A,B,ZC,XC,XP,PORTAL,DEPTH,FRONT,RMAX,floorY,mountH,roofY,HALLS,RUNS,SHAFTS,shaftTop,tunnel,tunnelY,hallOutline,pocketOutline,fbm,ss,lakeQ,creekD} from './shape.js';

// the season's snow line on the mountain: white above U.snowLine (world y) on ground that faces up, ragged by a noise
// and after a strike the ground burnt (strike.js): brown where the front or the fire has passed, ash where it charred, and
// the fire line glowing as it climbs the slopes
function snowline(m){m.onBeforeCompile=s=>{s.uniforms.uSL=SNOWLINE;s.uniforms.uStrS=STRIKE.uS;s.uniforms.uStrB=STRIKE.uB;s.vertexShader='varying vec3 vWp2;varying vec3 vWn2;\n'+s.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\nvWp2=(modelMatrix*vec4(transformed,1.0)).xyz;vWn2=normalize(mat3(modelMatrix)*objectNormal);');
    s.fragmentShader='varying vec3 vWp2;varying vec3 vWn2;uniform float uSL;\n'+STRIKE_GLSL+s.fragmentShader.replace('#include <emissivemap_fragment>',`#include <emissivemap_fragment>
      {vec3 k=strike(vWp2);float n=sF(vWp2.xz/60.0),up=smoothstep(0.3,0.6,abs(vWn2.y));
        totalEmissiveRadiance+=vec3(1.0,0.32,0.06)*up*(k.z*1.3+k.y*0.06*smoothstep(0.72,0.85,n));}`).replace('#include <color_fragment>',`#include <color_fragment>
      float rag=40.0*sin(vWp2.x*0.011+sin(vWp2.z*0.007)*3.0)+25.0*sin(vWp2.z*0.023);diffuseColor.rgb=mix(diffuseColor.rgb,vec3(0.9,0.92,0.95),smoothstep(uSL-30.0,uSL+30.0,vWp2.y+rag)*smoothstep(0.45,0.75,abs(vWn2.y)));
      {vec3 k=strike(vWp2);float n=sF(vWp2.xz/500.0);
        diffuseColor.rgb=mix(diffuseColor.rgb,vec3(0.3,0.22,0.14)*(0.75+0.5*n),k.x*0.9);diffuseColor.rgb=mix(diffuseColor.rgb,vec3(0.13,0.12,0.11)*(0.7+0.6*n),k.y*(0.55+0.45*n));}`);};
  m.customProgramCacheKey=()=>'paradise-snowline';return m;}
export const SNOWLINE={value:1500};
import {STRIKE,STRIKE_GLSL} from './strike.js';
export function canvasTex(THREE,N,fn,rep){const c=document.createElement('canvas');c.width=c.height=N;const g=c.getContext('2d'),im=g.createImageData(N,N);
  for(let y=0;y<N;y++)for(let x=0;x<N;x++){const o=(y*N+x)*4,p=fn(x/N,y/N);im.data[o]=p[0];im.data[o+1]=p[1];im.data[o+2]=p[2];im.data[o+3]=p[3]===undefined?255:p[3];}
  g.putImageData(im,0,0);const t=new THREE.CanvasTexture(c);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.anisotropy=8;if(rep)t.repeat.set(rep,rep);return t;}
// a tiling noise on the unit square (period p cells)
const tn=(x,y,p,s)=>{x*=p;y*=p;const i=Math.floor(x),j=Math.floor(y);let u=x-i,v=y-j;u=u*u*(3-2*u);v=v*v*(3-2*v);const w=q=>((q%p)+p)%p;
  const h=(a,b)=>{let k=Math.imul(w(a),374761393)^Math.imul(w(b),668265263)^Math.imul(s,1442695041);k=Math.imul(k^(k>>>13),1274126177);return ((k^(k>>>16))>>>0)/4294967296;};
  return (h(i,j)*(1-u)+h(i+1,j)*u)*(1-v)+(h(i,j+1)*(1-u)+h(i+1,j+1)*u)*v;};
export const tfbm=(x,y,p,s,n=4)=>{let t=0,a=0.5,w=0;for(let k=0;k<n;k++){t+=a*tn(x,y,p<<k,s+k);w+=a;a*=0.5;}return t/w;};

export function rock({THREE,root,reg,U,weather,card,pick}){
  const out={};
  // ---- textures: the cut (beds of sandstone and granite, the joints through them), shotcrete for the shells ----
  const strata=canvasTex(THREE,512,(u,v)=>{const n=tfbm(u,v,4,3,5),b=tfbm(u*0.25,v+0.3*n,8,5,3),bed=0.5+0.5*Math.sin((v*26+n*3)*Math.PI);
    const joint=ss(0.94,0.99,1-Math.abs(2*tn(u+0.15*n,v*0.2,6,9)-1))*0.55;let l=118+70*n+28*bed-34*b-60*joint;return [l*1.06,l*0.93,l*0.8];});
  const shot=canvasTex(THREE,256,(u,v)=>{const n=tfbm(u,v,8,11,4);const l=150+60*(n-0.5)*2;return [l,l*0.99,l*0.96];});
  const MAT={
    cut:new THREE.MeshLambertMaterial({map:strata,side:THREE.DoubleSide}),   // the faces take indoor() after their clone: a section drawing, not lit by the sky
    shell:indoor(reg(new THREE.MeshLambertMaterial({map:shot,color:0xb0aca4,side:THREE.DoubleSide}))),   // the halls' walls: lit by their lamps, not the sky (indoor.js)
    mount:reg(snowline(new THREE.MeshLambertMaterial({vertexColors:true,side:THREE.DoubleSide}))),
    floor:reg(weather(new THREE.MeshLambertMaterial({vertexColors:true}),{snow:1,wet:1})),
    cliff:reg(weather(new THREE.MeshLambertMaterial({vertexColors:true,side:THREE.DoubleSide}),{snow:0.5,wet:1})),
    roof:reg(new THREE.MeshLambertMaterial({map:shot,color:0x6e6a64,side:THREE.DoubleSide})),
  };
  out.MAT=MAT;
  const mesh=(g,m,info)=>{const o=new THREE.Mesh(g,m);root.add(o);if(info){o.userData.info=info;pick.push(o);}return o;};
  const grid=(nu,nv,f,flip)=>{const P=new Float32Array((nu+1)*(nv+1)*3),C=new Float32Array((nu+1)*(nv+1)*3),I=[];
    for(let j=0;j<=nv;j++)for(let i=0;i<=nu;i++){const k=j*(nu+1)+i,r=f(i/nu,j/nv);P.set(r[0],k*3);C.set(r[1],k*3);if(i<nu&&j<nv){const a=k,b=k+1,c=k+nu+1,d=c+1;if(flip)I.push(a,b,c,b,d,c);else I.push(a,c,b,b,c,d);}}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(P,3));g.setAttribute('color',new THREE.BufferAttribute(C,3));g.setIndex(I);g.computeVertexNormals();return g;};

  // ---- the mountain: forest low, bare rock high, snow on the top; a skirt down to the cut's foot all round ----
  const mcol=(x,h,z)=>{const e=8,sl=Math.hypot(mountH(x+e,z)-mountH(x-e,z),mountH(x,z+e)-mountH(x,z-e))/(2*e),n=fbm(x/180,z/180,3,7);
    let c=[0.34,0.36,0.24];                                                       // the valley's grass
    const forest=ss(260,300,h)*(1-ss(1020,1120,h+80*n))*(1-ss(0.7,1.1,sl));c=mix(c,[0.17,0.22,0.15],forest);
    c=mix(c,[0.46,0.43,0.4],Math.max(ss(1000,1120,h+90*n),ss(0.75,1.0,sl)));       // rock: above the trees, and wherever it is steep
    c=mix(c,[0.9,0.92,0.95],ss(1180,1240,h+70*n)*(1-ss(0.9,1.3,sl)));              // snow
    if(x<PORTAL.face+2&&Math.abs(z-PORTAL.zc)<PORTAL.half+1&&h<201)c=[0.42,0.41,0.38];    // the cutting's gravel floor
    const k=0.8+0.4*n;return [c[0]*k,c[1]*k,c[2]*k];};
  {const X0=-10000,X1=10000,Z0=-12000,Z1=11000,NX=360,NZ=400,BOT=-420,DX=(X1-X0)/NX,DZ=(Z1-Z0)/NZ;
    const g=grid(NX+2,NZ+2,(u,v)=>{const i=Math.round(u*(NX+2))-1,j=Math.round(v*(NZ+2))-1,edge=i<0||j<0||i>NX||j>NZ;
      const x=X0+DX*Math.max(0,Math.min(NX,i)),z=Z0+DZ*Math.max(0,Math.min(NZ,j)),h=edge?BOT:mountH(x,z);return [[x,h,z],mcol(x,h,z)];});
    // the portal's ground at 4 m, in a hole cut out of the 50 m mesh on its grid lines: its edge follows the coarse
    // mesh exactly (each coarse triangle is flat), its middle the true ground, so the two meet without a crack
    const PX0=XP-450,PX1=XP+170,PZ0=ZC-270,PZ1=ZC+220,inP=(x,z)=>x>PX0-0.1&&x<PX1+0.1&&z>PZ0-0.1&&z<PZ1+0.1;
    {const I=g.index.array,P=g.attributes.position.array,keep=[];for(let t=0;t<I.length;t+=3){let cx=0,cz=0;for(let k=0;k<3;k++){cx+=P[I[t+k]*3];cz+=P[I[t+k]*3+2];}
        if(!inP(cx/3,cz/3))keep.push(I[t],I[t+1],I[t+2]);}g.setIndex(keep);}
    const coarse=(x,z)=>{const fi=(x-X0)/DX,fj=(z-Z0)/DZ,i=Math.floor(fi),j=Math.floor(fj),fx=fi-i,fz=fj-j,H=(a,b)=>mountH(X0+DX*a,Z0+DZ*b);
      if(fx+fz<1){const ha=H(i,j);return ha+fx*(H(i+1,j)-ha)+fz*(H(i,j+1)-ha);}const hd=H(i+1,j+1);return hd+(1-fx)*(H(i,j+1)-hd)+(1-fz)*(H(i+1,j)-hd);};
    const NU=Math.round((PX1-PX0)/4),NV=Math.round((PZ1-PZ0)/4);
    const pg=grid(NU,NV,(u,v)=>{const x=PX0+(PX1-PX0)*u,z=PZ0+(PZ1-PZ0)*v,w=ss(0,45,Math.min(x-PX0,PX1-x,z-PZ0,PZ1-z)),h=coarse(x,z)*(1-w)+mountH(x,z)*w;return [[x,h,z],mcol(x,h,z)];});
    // the portal's mouth: no ground where the headwall, the tunnel's first stretch and the fill over it stand (plant.js)
    {const I=pg.index.array,P=pg.attributes.position.array,keep=[],F=PORTAL.face;for(let t=0;t<I.length;t+=3){let cx=0,cz=0;for(let k=0;k<3;k++){cx+=P[I[t+k]*3];cz+=P[I[t+k]*3+2];}
        cx/=3;cz/=3;if(!(cx>F-7&&cx<F+3&&Math.abs(cz-PORTAL.zc)<48))keep.push(I[t],I[t+1],I[t+2]);}pg.setIndex(keep);}
    out.mountain=mesh(g,MAT.mount,card('mountain'));out.portalGround=mesh(pg,MAT.mount,card('portal'));
    // the rock face over the hangar's lintel, standing in the hole: rough, a metre or two in and out, its top row run
    // back to meet the ground at x = F+2.5
    {const F=PORTAL.face,NZ=60,NY=36,za=PORTAL.zc-49,zb=PORTAL.zc+49,P=[],C=[],I=[];
      for(let j=0;j<=NY+1;j++)for(let i=0;i<=NZ;i++){const z=za+(zb-za)*i/NZ,top=mountH(F+2.5,z),f=Math.min(j,NY)/NY,yy=246+(top-246)*f;
        const x=j>NY?F+2.5:F-3+2.4*(fbm(z/9,yy/9,3,91)-0.5)-0.6*f,n=fbm(z/14,yy/14,2,92),k=0.75+0.4*n;P.push(x,j>NY?top:yy,z);C.push(0.44*k,0.41*k,0.37*k);}
      for(let j=0;j<=NY;j++)for(let i=0;i<NZ;i++){const a=j*(NZ+1)+i,b=a+NZ+1;I.push(a,b,a+1,a+1,b,b+1);}
      const fg=new THREE.BufferGeometry();fg.setAttribute('position',new THREE.Float32BufferAttribute(P,3));fg.setAttribute('color',new THREE.Float32BufferAttribute(C,3));fg.setIndex(I);fg.computeVertexNormals();
      out.portalFace=mesh(fg,MAT.mount,card('portal'));}}

  // ---- the cavern's floor: polar, so its edge is the foot of the cliff exactly ----
  {const NR=120,NT=360;
    const g=grid(NT,NR,(u,v)=>{const th=u*Math.PI*2,r=Math.pow(v,0.8),x=A*r*Math.cos(th),z=B*r*Math.sin(th),y=floorY(x,z),n=fbm(x/90,z/90,3,8);
      let c=[0.36,0.44,0.22];                                                           // meadow
      c=mix(c,[0.22,0.25,0.15],ss(0.78,0.86,r+0.05*n));                                 // the forest's floor, needles
      const q=lakeQ(x,z);c=mix(c,[0.4,0.37,0.3],1-ss(0.95,1.08,q));c=mix(c,[0.42,0.4,0.36],1-ss(2,7,creekD(x,z)));
      const k=0.82+0.35*n;return [[x,y,z],[c[0]*k,c[1]*k,c[2]*k]];},true);
    out.floor=mesh(g,MAT.floor,card('floor'));}

  // ---- the cliff band, the floor to the screen's lower edge: bulging in a little below, and planted ledges ----
  {const NT=480,NV=14;
    const g=grid(NT,NV,(u,v)=>{const th=u*Math.PI*2,cx=Math.cos(th),cz=Math.sin(th),x1=A*cx,z1=B*cz,y0=floorY(x1*0.999,z1*0.999),y=y0+(45-y0)*v;
      const n=fbm(th*40,y/14,3,21),bul=(1-v)*v*4*0.012*(n-0.2),r=1-Math.max(0,bul)-0.004*v*(1-v);
      const k=0.7+0.5*n,ledge=ss(0.62,0.7,fbm(th*55,y/6,2,23))*(v<0.9?1:0);const c=mix([0.48,0.44,0.38],[0.25,0.32,0.18],ledge*0.8);
      return [[A*r*cx,y,B*r*cz],[c[0]*k,c[1]*k,c[2]*k]];});
    out.cliff=mesh(g,MAT.cliff,card('cliff'));}

  // ---- the rock over the void ----
  {const NR=60,NT=240;const g=grid(NT,NR,(u,v)=>{const th=u*Math.PI*2,r=v*RMAX;return [[A*r*Math.cos(th),roofY(r),B*r*Math.sin(th)],[1,1,1]];});
    out.roof=mesh(g,MAT.roof,card('roof'));}

  // ---- the cavities: halls, runs, shafts and the road tunnel, as shells, and as holes in the cut ----
  const holesZ=[],holesX=[],shells=new THREE.Group();root.add(shells);
  const extrude=(pts,z0,z1,key)=>{const sh=new THREE.Shape(pts.map(p=>new THREE.Vector2(p[0],p[1])));const g=new THREE.ExtrudeGeometry(sh,{depth:z1-z0,bevelEnabled:false,curveSegments:4});
    g.translate(0,0,z0);const m=new THREE.Mesh(g,MAT.shell);m.userData.info=card(key);pick.push(m);shells.add(m);return m;};
  // the hangar's shell is open at its west end, where the doors are: its outline as strips along z, its two ends capped
  const openShell=(P,z0,z1,key)=>{const pos=[],idx=[];for(let i=0;i<P.length-1;i++){const [ax,ay]=P[i],[bx,by]=P[i+1],n=pos.length/3;pos.push(ax,ay,z0,bx,by,z0,ax,ay,z1,bx,by,z1);idx.push(n,n+1,n+2,n+1,n+3,n+2);}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setIndex(idx);g.computeVertexNormals();
    const uv=[];for(let i=0;i<pos.length;i+=3)uv.push(pos[i]/8+pos[i+2]/8,pos[i+1]/8);g.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));
    const sh=new THREE.ShapeGeometry(new THREE.Shape(P.map(p=>new THREE.Vector2(p[0],p[1]))));const a=sh.clone(),b=sh.clone();a.translate(0,0,z0);b.translate(0,0,z1);
    for(const gg of [g,a,b]){const m=new THREE.Mesh(gg,MAT.shell);m.userData.info=card(key);pick.push(m);shells.add(m);}};
  for(const [k,x0,x1,y0,y1,v] of HALLS){const P=hallOutline(x0,x1,y0,y1,v);holesZ.push(P);if(k==='hangar')openShell(P,ZC-DEPTH,ZC+FRONT,k);else extrude(P,ZC-DEPTH,ZC+FRONT,k);
    if(x0<XC&&x1>XC){const f=(XC-x0)/(x1-x0),top=y1+v*Math.sin(Math.PI*f);holesX.push([[ZC-DEPTH,y0],[ZC+FRONT,y0],[ZC+FRONT,top],[ZC-DEPTH,top]]);}}
  for(const [k,x0,x1,y0,y1,v,z0,z1] of RUNS){const P=hallOutline(x0,x1,y0,y1,v*2,8);holesZ.push(P);extrude(P,z0,z1,k);
    if(x0<XC&&x1>XC)holesX.push([[z0,y0],[z1,y0],[z1,y1],[z0,y1]]);}
  for(const s of SHAFTS){const [k,x,w,y0]=s,y1=shaftTop(s),P=[[x-w/2,y0],[x+w/2,y0],[x+w/2,y1],[x-w/2,y1]];holesZ.push(P);extrude(P,ZC-w/2-2,ZC+w/2+2,k);}
  {const n=60,P=[];for(let i=0;i<=n;i++){const x=tunnel.x0+(tunnel.x1-tunnel.x0)*i/n;P.push([x,tunnelY(x)]);}
    for(let i=n;i>=0;i--){const x=tunnel.x0+(tunnel.x1-tunnel.x0)*i/n;P.push([x,tunnelY(x)+tunnel.h]);}
    holesZ.push(P);extrude(P,ZC-6,ZC+6,'tunnel');}
  holesZ.push(pocketOutline(s=>[s,ZC],-6000,6000));
  holesX.push(pocketOutline(s=>[XC,s],-5000,11000));

  // ---- the cut faces ----
  const face=(line,s0,s1,holes,n)=>{const P=[];for(let i=0;i<=n;i++){const s=s0+(s1-s0)*i/n,p=line(s);P.push(new THREE.Vector2(s,mountH(p[0],p[1])));}
    P.push(new THREE.Vector2(s1,-650),new THREE.Vector2(s0,-650));const sh=new THREE.Shape(P.reverse());
    for(const h of holes)sh.holes.push(new THREE.Path(h.map(p=>new THREE.Vector2(p[0],p[1]))));
    const g=new THREE.ShapeGeometry(sh,4);const uv=g.attributes.uv;for(let i=0;i<uv.count;i++)uv.setXY(i,uv.getX(i)/520,uv.getY(i)/260);return g;};
  {const g=face(s=>[s,ZC],-6000,6000,holesZ,600);g.translate(0,0,ZC-0.05);out.faceZ=mesh(g,indoor(MAT.cut.clone()),card('cut'));}
  {const g=face(s=>[XC,s],-5000,11000,holesX,1000);g.rotateY(-Math.PI/2);g.translate(XC-0.05,0,0);out.faceX=mesh(g,indoor(MAT.cut.clone()),card('cut'));}
  for(const f of [out.faceZ,out.faceX]){f.material.clippingPlanes=[];f.userData.noWire=false;}
  out.shells=shells;
  return out;
}
// the floor as drawn: its polar grid's triangles (rock.js's floor, NR 120, NT 360, r = v^0.8), not floorY itself, which
// bulges above or below a 15-25 m triangle by up to half a metre: a road laid on floorY sinks into the drawn floor
export function floorMeshY(x,z){const NR=120,NT=360;let th=Math.atan2(z/B,x/A);if(th<0)th+=Math.PI*2;
  const fi=th/(Math.PI*2)*NT,fj=Math.pow(Math.min(1,Math.hypot(x/A,z/B)),1/0.8)*NR,i=Math.min(NT-1,Math.floor(fi)),j=Math.min(NR-1,Math.floor(fj)),fx=fi-i,fz=fj-j;
  const H=(a,b)=>{const t=a/NT*Math.PI*2,r=Math.pow(b/NR,0.8);return floorY(A*r*Math.cos(t),B*r*Math.sin(t));};
  if(fx+fz<1){const ha=H(i,j);return ha+fx*(H(i+1,j)-ha)+fz*(H(i,j+1)-ha);}const hd=H(i+1,j+1);return hd+(1-fx)*(H(i,j+1)-hd)+(1-fz)*(H(i+1,j)-hd);}
export const mix=(a,b,t)=>[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t];
