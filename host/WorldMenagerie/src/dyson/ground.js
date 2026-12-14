// ---------- Mercury's surface, close ----------
// The works' ground is a mesh at 40 m, so nothing smaller than a house-sized crater is in it. What the eye reads as
// Mercury is smaller: craters on craters down to a pace across, rays from the young ones, rocks. Here are
//   groundMaterial   the mesh's material: craters at five sizes, grain, mottling, rays and the hollows, worked out for
//                    every pixel from where it lies, out of two baked tiles, each size fading out before it is too fine to draw
//   landforms        what is too big for it: a lobate scarp and a basin with a central peak, out on the plain
//   dress            the things on it: boulders, overburden and its dozers, wheel tracks, road posts, the road being
//                    sintered, the prospecting lines
import {mkRng,smooth} from '../core/rng.js';

const GLSL=`
  varying vec3 vGW;varying float vGrade;uniform vec3 uRay[6];uniform vec3 uHol[16];uniform vec4 uHolBox;
  uniform sampler2D uCr,uNo;
  float gn(vec2 p){return texture2D(uNo,p/64.0).r;}
  // one size of crater: the baked field at that size, turned by M so that no two sizes line up, and its slopes turned back
  vec3 craterLayer(vec2 p,mat2 M,float cell){vec3 t=texture2D(uCr,p*M/(cell*16.0)).xyz;return vec3(M*((t.xy-0.5)*1.5),t.z-0.25);}`;
// Craters on craters, sixteen cells to a tile that meets itself at the edges: red and green the slope, blue the brightness.
// Worked out once here, because working it out for every pixel of every frame took half the frame.
function craterTile(THREE){const N=16,S=1024,c=S/N,r0=mkRng(771),f=new Float32Array(S*S*3);
  for(let j=0;j<N;j++)for(let i=0;i<N;i++){if(r0()>0.6)continue;const b=r0(),R=(0.08+0.3*b*b)*c,cx=(i+0.15+0.7*r0())*c,cy=(j+0.15+0.7*r0())*c,age=r0(),dep=0.16+0.42*age,e0=Math.ceil(R*2);
    for(let y=-e0;y<=e0;y++)for(let x=-e0;x<=e0;x++){const px=Math.floor(cx)+x,py=Math.floor(cy)+y,dx=px+0.5-cx,dy=py+0.5-cy,l=Math.hypot(dx,dy)/R;if(l>2)continue;const k=(((py%S)+S)%S*S+((px%S)+S)%S)*3,nx=dx/(R*Math.max(l,1e-3)),ny=dy/(R*Math.max(l,1e-3)),e=(l-1)/0.3;
      const sl=(l<1?l*dep*(1-smooth(0.86,1,l)):0)-e*Math.exp(-e*e)*dep*0.62;f[k]+=nx*sl;f[k+1]+=ny*sl;f[k+2]+=(age>0.82?0.34:0.07)*(1-smooth(0.9,2,l))-0.07*(1-smooth(0,0.9,l));}}
  const d=new Uint8Array(S*S*4),q=v=>Math.max(0,Math.min(255,Math.round(v*255)));for(let k=0;k<S*S;k++){d[k*4]=q(f[k*3]/1.5+0.5);d[k*4+1]=q(f[k*3+1]/1.5+0.5);d[k*4+2]=q(f[k*3+2]+0.25);d[k*4+3]=255;}
  return tile(THREE,d,S);}
// smooth noise, sixty-four lumps to a tile
function noiseTile(THREE){const N=64,S=512,c=S/N,r=mkRng(772),v=Array.from({length:N*N},()=>r()),d=new Uint8Array(S*S*4),s=t=>t*t*(3-2*t),at=(i,j)=>v[(j%N)*N+i%N];
  for(let y=0;y<S;y++)for(let x=0;x<S;x++){const i=Math.floor(x/c),j=Math.floor(y/c),fx=s(x/c-i),fy=s(y/c-j),n=(at(i,j)*(1-fx)+at(i+1,j)*fx)*(1-fy)+(at(i,j+1)*(1-fx)+at(i+1,j+1)*fx)*fy,k=(y*S+x)*4;d[k]=d[k+1]=d[k+2]=Math.round(n*255);d[k+3]=255;}
  return tile(THREE,d,S);}
function tile(THREE,d,S){const t=new THREE.DataTexture(d,S,S,THREE.RGBAFormat);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.magFilter=THREE.LinearFilter;t.minFilter=THREE.LinearMipmapLinearFilter;t.generateMipmaps=true;t.anisotropy=4;t.needsUpdate=true;return t;}
const MAIN=`
  {vec2 gp=vGW.xz;float fw=max(length(dFdx(gp)),length(dFdy(gp)));vec3 g=vec3(0.0);float rough=1.0-0.86*vGrade,w;   // a grade of 2 is ground just cut or tipped: no crater has had time to land on it
    w=smoothstep(170.0,50.0,fw)*rough;if(w>0.0)g+=w*craterLayer(gp+311.0,mat2(1.0,0.0,0.0,1.0),430.0);
    w=smoothstep(50.0,15.0,fw)*rough;if(w>0.0)g+=w*craterLayer(gp,mat2(0.8,0.6,-0.6,0.8),128.0);
    w=smoothstep(15.0,4.5,fw)*rough;if(w>0.0)g+=w*craterLayer(gp,mat2(0.28,0.96,-0.96,0.28),37.0);
    w=smoothstep(4.2,1.2,fw)*(0.25+0.75*rough);if(w>0.0)g+=0.85*w*craterLayer(gp+91.0,mat2(-0.5,0.866,-0.866,-0.5),10.5);
    w=smoothstep(1.2,0.35,fw)*(0.4+0.6*rough);if(w>0.0)g+=0.7*w*craterLayer(gp,mat2(0.6,0.8,-0.8,0.6),3.1);
    w=smoothstep(0.5,0.08,fw);if(w>0.0){float a=gn(gp*3.1);g.xy+=w*0.5*vec2(gn(gp*3.1+vec2(0.35,0.0))-a,gn(gp*3.1+vec2(0.0,0.35))-a);}
    // rolling ground between, and the plain's broad light and dark, a little warm and a little blue
    w=smoothstep(60.0,14.0,fw)*rough;if(w>0.0){float a=gn(gp/64.0);g.xy+=w*0.42*vec2(gn(gp/64.0+vec2(0.2,0.0))-a,gn(gp/64.0+vec2(0.0,0.2))-a);}
    float m=gn(gp/3100.0)*0.5+gn(gp/830.0+7.0)*0.3+gn(gp/190.0)*0.2;vec3 tint=mix(vec3(0.94,0.98,1.05),vec3(1.06,1.0,0.92),gn(gp/5200.0+3.0));
    float bright=0.74+0.5*m+g.z*0.6;
    for(int k=0;k<6;k++){vec2 d=gp-uRay[k].xy;float R=uRay[k].z,l=length(d)/R;if(l>16.0||l<0.02)continue;vec2 n=d/(R*l);float ry=gn(n*9.0+float(k)*13.0)*0.7+gn(n*23.0+float(k)*5.0)*0.3;
      bright+=(0.75*smoothstep(0.5,0.78,ry)*smoothstep(16.0,1.0,l)*(0.6+0.8*gn(d/(R*0.7)))+0.5*smoothstep(2.4,0.8,l));}
    diffuseColor.rgb*=bright*tint;
    // the hollows: flat-floored, ragged, with no rim, their floors and lips bright and bluish
    if(gp.x>uHolBox.x&&gp.x<uHolBox.z&&gp.y>uHolBox.y&&gp.y<uHolBox.w){float rag=(gn(gp/21.0)-0.5)*0.8+(gn(gp/8.0)-0.5)*0.2;
      for(int k=0;k<16;k++){vec2 d=gp-uHol[k].xy;float R=uHol[k].z;if(R<=0.0)continue;float l=length(d)/R;if(l>3.0)continue;float q=l+rag*smoothstep(0.1,0.7,l);
        diffuseColor.rgb=mix(diffuseColor.rgb,vec3(0.5,0.55,0.62),0.75*smoothstep(1.9,0.85,q));g.xy=mix(g.xy,g.xy*0.25,smoothstep(1.1,0.8,q));
        g.xy+=d/(R*max(l,0.01))*0.4*smoothstep(0.7,0.9,q)*smoothstep(1.14,0.94,q);}}
    gSlope=g.xy;}`;
export function groundMaterial(THREE,rays,hollows){
  const pad=(a,n)=>{const o=a.slice(0,n).map(q=>new THREE.Vector3(...q));while(o.length<n)o.push(new THREE.Vector3(0,0,0));return o;};
  const xs=hollows.map(q=>q[0]),zs=hollows.map(q=>q[1]),box=hollows.length?[Math.min(...xs)-200,Math.min(...zs)-200,Math.max(...xs)+200,Math.max(...zs)+200]:[0,0,0,0];
  const cr=craterTile(THREE),no=noiseTile(THREE),m=new THREE.MeshPhongMaterial({vertexColors:true,specular:0x000000,shininess:1,extensions:{derivatives:true}});
  m.onBeforeCompile=s=>{s.uniforms.uCr={value:cr};s.uniforms.uNo={value:no};s.uniforms.uRay={value:pad(rays,6)};s.uniforms.uHol={value:pad(hollows,16)};s.uniforms.uHolBox={value:new THREE.Vector4(...box)};
    s.vertexShader=s.vertexShader.replace('#include <common>','#include <common>\nattribute float aGrade;varying vec3 vGW;varying float vGrade;').replace('#include <begin_vertex>','#include <begin_vertex>\nvGW=(modelMatrix*vec4(position,1.0)).xyz;vGrade=aGrade;');
    s.fragmentShader=s.fragmentShader.replace('#include <common>','#include <common>\n'+GLSL).replace('#include <color_fragment>','#include <color_fragment>\nvec2 gSlope=vec2(0.0);'+MAIN)
      .replace('#include <normal_fragment_maps>','#include <normal_fragment_maps>\n// a steep face turned square to the Sun would burn out white: fresh rock there is a little darker\ndiffuseColor.rgb*=mix(0.5,1.0,smoothstep(0.82,0.985,dot(normal,normalize((viewMatrix*vec4(0.0,1.0,0.0,0.0)).xyz))));\nnormal=normalize(normal-gSlope.x*(viewMatrix*vec4(1.0,0.0,0.0,0.0)).xyz-gSlope.y*(viewMatrix*vec4(0.0,0.0,1.0,0.0)).xyz);');};
  return m;}

// What stands on the horizon. The scarp: Mercury shrank as it cooled, and its crust broke and rode up over itself in
// cliffs hundreds of kilometres long. The basin: wide enough that its floor rebounded into a peak and its walls slumped.
export function landforms(noise,sunAz){
  const dx=-Math.cos(sunAz),dz=-Math.sin(sunAz),O=[3500,4000],SD=30000,SH=1700,B={x:-15800,z:-14000,R:9000};
  const scarpS=(x,z)=>{const u=(x-O[0])*dx+(z-O[1])*dz,v=-(x-O[0])*dz+(z-O[1])*dx;return [u-SD-5200*(noise.vn(v/14000+3,1.5)-0.5)-1500*(noise.vn(v/3600,7.5)-0.5),v];};
  function add(x,z){let h=0;
    if((x-O[0])*dx+(z-O[1])*dz>SD-8000){const [s,v]=scarpS(x,z);const g=noise.vn(v/1500,s/5200+11)-0.5,k=noise.vn(v/4800+9,2.5);h+=SH*(0.7+0.5*k)*smooth(-1500+900*g,1500+1600*g,s)*(1-0.75*smooth(5000,24000,s))*(1-smooth(42000,60000,Math.abs(v)));}
    const r=Math.hypot(x-B.x,z-B.z)/B.R;if(r<1.6){const w=noise.vn(x/900,z/900)-0.5;
      if(r<1){const t=smooth(0.62,1,r),st=t*4,k=Math.floor(st);h+=-950+950*((k+smooth(0.45,1,st-k))/4)+90*w*smooth(0.5,0.9,r);}
      h+=330*Math.exp(-Math.pow((r-1)/0.11,2))+(r>1?120*w*(1.6-r):0);
      const p=Math.hypot(x-B.x-300,(z-B.z)*1.25)/B.R;h+=Math.max(0,1-p/0.17)*(820+700*w);}
    return h;}
  return {add,basin:B,scarp:v=>{const s=SD;return [O[0]+dx*s-dz*v,O[1]+dz*s+dx*v];}};}

// ---- the things on the ground ----
export function dress({THREE,kit,group,add,lab,card,H,ground,nearSite,craters,roads,PIT,pitRad,thC,SPP,seed,glowAt,terrMat}){
  const rnd=mkRng(seed+4242),ticks=[],m4=new THREE.Matrix4(),q=new THREE.Quaternion(),e=new THREE.Euler(),v=new THREE.Vector3(),s=new THREE.Vector3(),c=new THREE.Color();
  const PAINT=0xc8902c,STEEL=0x7a7c80,DARK=0x2c2c2e,WHITE=0xd8d8d0;
  const inst=(geo,mat,rows,k,cast=true)=>{const m=new THREE.InstancedMesh(geo,mat,rows.length);rows.forEach((r,i)=>{v.set(r[0],r[1],r[2]);e.set(r[3]||0,r[4]||0,r[5]||0);q.setFromEuler(e);s.set(r[6],r[7],r[8]);m4.compose(v,q,s);m.setMatrixAt(i,m4);if(r[9]!=null)m.setColorAt(i,c.setHSL(0.09,0.05,r[9]));});
    m.frustumCulled=false;m.castShadow=cast;m.receiveShadow=true;add(m,k,cast);return m;};
  const inNear=(x,z,p)=>x>-4480+p&&x<11480-p&&z>-4230+p&&z<12230-p;
  // how far a point is from any road's middle
  const segs=[];for(const r of roads)for(let i=1;i<r.length;i++)segs.push([r[i-1][0],r[i-1][2],r[i][0],r[i][2]]);
  const roadD=(x,z)=>{let d=1e9;for(const [ax,az,bx,bz] of segs){const ux=bx-ax,uz=bz-az,t=Math.max(0,Math.min(1,((x-ax)*ux+(z-az)*uz)/(ux*ux+uz*uz||1)));d=Math.min(d,Math.hypot(x-ax-ux*t,z-az-uz*t));}return d;};

  // ---- boulders: thrown out by the young craters, thickest at their rims, and a scatter everywhere ----
  {const geos=[0,1,2].map(k=>{const g=new THREE.IcosahedronGeometry(1,1),p=g.attributes.position,r=mkRng(90+k),map=new Map();
      for(let i=0;i<p.count;i++){const key=[p.getX(i),p.getY(i),p.getZ(i)].map(n=>n.toFixed(3)).join();if(!map.has(key))map.set(key,0.68+0.5*r());const f=map.get(key);p.setXYZ(i,p.getX(i)*f,p.getY(i)*f*0.8,p.getZ(i)*f);}g.computeVertexNormals();return g;});
    const rows=[[],[],[]],near=craters.filter(([x,z,R,a])=>R<900&&a>0.45&&inNear(x,z,0)),size=()=>0.5*Math.pow(1-rnd()*0.995,-0.55);
    const put=(x,z,d)=>{if(!inNear(x,z,20)||nearSite(x,z,d)||roadD(x,z)<12+d)return;const y=ground(x,z);rows[Math.floor(rnd()*3)].push([x,y+d*0.15,z,rnd()*6,rnd()*6,rnd()*6,d*(0.8+rnd()*0.5),d*(0.7+rnd()*0.4),d*(0.8+rnd()*0.5),0.17+rnd()*0.16]);};
    for(let i=0;i<5200&&near.length;i++){const [x,z,R,a]=near[Math.floor(rnd()*near.length)],t=rnd()*6.283,r=R*(0.75+2.1*Math.pow(rnd(),1.9));put(x+Math.cos(t)*r,z+Math.sin(t)*r,Math.min(9,size()*(0.8+a*0.8+R/300)));}
    for(let i=0;i<5200;i++)put(-4480+rnd()*15960,-4230+rnd()*16460,Math.min(6,size()));
    for(let i=0;i<1500;i++){const t=rnd()*6.283,r=pitRad(t)+30+rnd()*rnd()*420,x=PIT.x+Math.cos(t)*r,z=PIT.z+Math.sin(t)*r,d=Math.min(5,size()*1.3);if(roadD(x,z)>14&&inNear(x,z,20)&&Math.abs(t-((thC+6.283)%6.283))>0.16)rows[i%3].push([x,H(x,z)+d*0.15,z,rnd()*6,rnd()*6,0,d,d*0.8,d,0.22+rnd()*0.14]);}
    const mat=new THREE.MeshPhongMaterial({color:0xffffff,specular:0,flatShading:true});const plain=new THREE.IcosahedronGeometry(0.95,0);rows.forEach((r,k)=>{const big=r.filter(q=>q[6]>2.1),small=r.filter(q=>q[6]<=2.1);if(big.length)inst(geos[k],mat,big,'boulders');if(small.length)inst(plain,mat,small,'boulders',false);});}

  // ---- overburden: what lay over the ore, heaped back from the pit's edge, and the dozers that push it ----
  {const A0=0.95,A1=2.95,P=[],I=[],C=[],rock=new THREE.Color(0.4,0.375,0.34);const NA=420,NR=30;
    for(let i=0;i<=NA;i++)for(let j=0;j<=NR;j++){const a=A0+(A1-A0)*i/NA,R=pitRad(a)+115+j/NR*150,x=PIT.x+Math.cos(a)*R,z=PIT.z+Math.sin(a)*R,t=j/NR,end=smooth(0,0.07,i/NA)*smooth(1,0.93,i/NA);
      // tipped in heaps from a line: each its own cone, run together
      let h=0;for(let k=-1;k<=1;k++){const u=Math.round(i/8)+k;for(let n=0;n<2;n++){const rr=mkRng(u*7+3+n*977),cu=u*8+(rr()-0.5)*7,ct=0.25+rr()*0.5,d=Math.hypot((i-cu)/(5+rr()*3),(t-ct)/(0.24+rr()*0.12));h=Math.max(h,(1-d)*(13+rr()*17));}}if(h>0)h+=(rnd()-0.5)*1.5;
      P.push(x,H(x,z)-1+Math.max(0,h)*end,z);const f=0.85+0.3*rnd();C.push(rock.r*f,rock.g*f,rock.b*f);}
    for(let i=0;i<NA;i++)for(let j=0;j<NR;j++){const a=i*(NR+1)+j,b=a+1,d=a+NR+1,g=d+1;I.push(a,d,b,b,d,g);}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setAttribute('color',new THREE.Float32BufferAttribute(C,3));g.setAttribute('aGrade',new THREE.Float32BufferAttribute(new Float32Array(P.length/3).fill(2),1));g.setIndex(I);g.computeVertexNormals();if(g.attributes.normal.getY(0)<0){for(let i=0;i<I.length;i+=3){const q=I[i];I[i]=I[i+1];I[i+1]=q;}g.setIndex(I);g.computeVertexNormals();}
    add(new THREE.Mesh(g,terrMat),'overburden');{const a=2,R=pitRad(a)+190;lab(card('overburden').name,PIT.x+Math.cos(a)*R,H(PIT.x+Math.cos(a)*R,PIT.z+Math.sin(a)*R)+70,PIT.z+Math.sin(a)*R);}
    const B=kit.builder();for(const z of [-3,3])B.box(9,2.6,1.7,0,1.3,z,DARK);B.box(7,2.6,4.2,-0.4,3.4,0,PAINT).box(2.6,2.4,3.4,-1.6,5.8,0,0x223040).box(0.7,3.4,9,6.2,1.9,0,STEEL,{rz:-0.12}).box(6,0.5,0.5,3.4,1.8,3.9,STEEL).box(6,0.5,0.5,3.4,1.8,-3.9,STEEL).box(2.4,1,0.6,-4.6,2.4,0,DARK).box(0.3,0.5,3,0,7.2,0,0xfff0d0);
    const n=5,dz=new THREE.InstancedMesh(B.geo(),kit.vmat(),n);dz.instanceMatrix.setUsage(THREE.DynamicDrawUsage);dz.frustumCulled=false;add(dz,'overburden');
    ticks.push(t=>{for(let i=0;i<n;i++){const a=1.1+i*0.4+0.12*Math.sin(t*0.021+i),u=(t/26+i*0.37)%2,back=u>1,f=back?2-u:u,R=pitRad(a)+52+f*54,x=PIT.x+Math.cos(a)*R,z=PIT.z+Math.sin(a)*R;m4.makeRotationY(-a).setPosition(x,H(x,z)+0.2,z);dz.setMatrixAt(i,m4);}dz.instanceMatrix.needsUpdate=true;});}

  // ---- wheel tracks: two ruts down every road, and the prospectors' own, out where there is no road ----
  const PR={x:9350,z:700},rigs=[[-900,-1300],[0,-1500],[850,-900],[-700,0],[250,150],[1250,500],[-300,1300]];
  const trail=(pts,wob)=>{const o=[];for(let i=1;i<pts.length;i++){const a=pts[i-1],b=pts[i],L=Math.hypot(b[0]-a[0],b[1]-a[1]),n=Math.ceil(L/14);for(let k=(i===1?0:1);k<=n;k++){const f=k/n,w=wob*Math.sin(f*Math.PI)*Math.sin(f*9+i*2);o.push([a[0]+(b[0]-a[0])*f-(b[1]-a[1])/L*w,a[1]+(b[1]-a[1])*f+(b[0]-a[0])/L*w]);}}return o;};
  const trails=[];for(const r of roads){const p=trail(r.map(q=>[q[0],q[2]]),0);trails.push([p,0.75,1.9],[p,0.6,-4.6],[p,0.6,4.8]);}
  const home=[2300,900];trails.push([trail([home,[5200,400],[7900,200],[PR.x-700,PR.z]],30),0.55,1.1]);
  for(let i=0;i<rigs.length;i++){const a=rigs[i],b=rigs[(i+1)%rigs.length];trails.push([trail([[PR.x+a[0],PR.z+a[1]],[PR.x+b[0],PR.z+b[1]]],45),0.5,1.1]);}
  {const P=[],I=[];let b=0;for(const [p,w,off] of trails)for(const sd of [-1,1]){const o=off>3||off<-3?off+sd*0.95:sd*off;
      for(let i=0;i<p.length;i++){const a=p[Math.max(0,i-1)],c2=p[Math.min(p.length-1,i+1)],dx=c2[0]-a[0],dz=c2[1]-a[1],L=Math.hypot(dx,dz)||1,nx=-dz/L,nz=dx/L;for(const e2 of [-w/2,w/2]){const x=p[i][0]+nx*(o+e2),z=p[i][1]+nz*(o+e2);P.push(x,ground(x,z)+0.55,z);}if(i)I.push(b+i*2-2,b+i*2-1,b+i*2,b+i*2-1,b+i*2+1,b+i*2);}b+=p.length*2;}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setIndex(I);g.computeVertexNormals();const m=new THREE.Mesh(g,new THREE.MeshLambertMaterial({color:0x2a2723,polygonOffset:true,polygonOffsetFactor:-5,polygonOffsetUnits:-5,side:THREE.DoubleSide}));add(m,'roads',false);m.receiveShadow=true;}
  // the posts along them, a lamp on each, and the low bank the grader leaves
  {const posts=[],heads=[],bank=[];for(const r of roads){const p=trail(r.map(q=>[q[0],q[2]]),0);for(let i=2;i<p.length-2;i++){const dx=p[i+1][0]-p[i-1][0],dz=p[i+1][1]-p[i-1][1],L=Math.hypot(dx,dz)||1;for(const sd of [-1,1]){const x=p[i][0]-dz/L*12*sd,z=p[i][1]+dx/L*12*sd;if(roadD(x,z)<11.5)continue;const y=ground(x,z);
        if(i%5===0){posts.push([x,y+1.1,z,0,0,0,0.12,2.2,0.12]);heads.push([x,y+2.3,z,0,0,0,0.3,0.35,0.3]);}bank.push([x-dz/L*2*sd,y,z+dx/L*2*sd,0,-Math.atan2(dz,dx),0,8.4,0.9+rnd()*0.5,1.5,0.3+rnd()*0.06]);}}}
    inst(new THREE.BoxGeometry(1,1,1),new THREE.MeshLambertMaterial({color:WHITE}),posts,'roads');inst(new THREE.BoxGeometry(1,1,1),new THREE.MeshBasicMaterial({color:0xffb050}),heads,'roads',false);inst(new THREE.SphereGeometry(1,7,5),new THREE.MeshLambertMaterial({color:0xffffff}),bank,'roads',false);}
  // what the landers' engines did to the ground round the pads: swept clean in streaks, dark near, pale far
  {const cv=document.createElement('canvas');cv.width=cv.height=256;const g=cv.getContext('2d');for(let i=0;i<420;i++){const a=rnd()*6.283,r0=34+rnd()*20,r1=r0+20+rnd()*72,k=rnd();g.strokeStyle=k<0.5?'rgba(22,20,18,0.28)':'rgba(190,180,165,0.16)';g.lineWidth=0.6+rnd()*3;g.beginPath();g.moveTo(128+Math.cos(a)*r0,128+Math.sin(a)*r0);g.lineTo(128+Math.cos(a)*r1,128+Math.sin(a)*r1);g.stroke();}
    const tex=new THREE.CanvasTexture(cv);for(const [dx,dz] of [[-150,0],[0,-90],[150,0]]){const g2=new THREE.PlaneGeometry(330,330,24,24).rotateX(-Math.PI/2),p=g2.attributes.position;for(let i=0;i<p.count;i++)p.setY(i,ground(SPP.x+dx+p.getX(i),SPP.z+dz+p.getZ(i))+0.5);g2.computeVertexNormals();
      const m=new THREE.Mesh(g2,new THREE.MeshLambertMaterial({map:tex,transparent:true,depthWrite:false,polygonOffset:true,polygonOffsetFactor:-6}));m.position.set(SPP.x+dx,0,SPP.z+dz);m.userData.noWire=true;group.add(m);}}

  // ---- the road being made: a paver that melts the ground behind it into glass ----
  {const a=[-3550,-500],b=[-4380,700],L=Math.hypot(b[0]-a[0],b[1]-a[1]),ux=(b[0]-a[0])/L,uz=(b[1]-a[1])/L,hd=Math.atan2(-uz,ux),B=kit.builder();
    for(const z of [-5,5])B.box(16,3,2,0,1.5,z,DARK);B.box(14,3,12,0,4.6,0,PAINT).box(4,3,4,4,7.4,-3,0x223040).box(5,4,10,-4,7.6,0,0x8a8c90).box(1,1.4,15,-8.5,1.4,0,STEEL).box(5,1.2,15,11,1,0,STEEL).cyl(0.2,0.2,7,6,3,11,4,STEEL);for(let i=0;i<7;i++)B.cyl(0.5,0.5,1.8,8,-8.5,3,-6+i*2,0xb8703c);
    const pv=kit.mesh(B.geo());add(pv,'paver');const glass=new THREE.Mesh(new THREE.PlaneGeometry(1,15).rotateX(-Math.PI/2),new THREE.MeshPhongMaterial({color:0x201d1b,specular:0x8a8478,shininess:70,polygonOffset:true,polygonOffsetFactor:-7}));add(glass,'paver',false);
    const cv=document.createElement('canvas');cv.width=128;cv.height=4;const g=cv.getContext('2d'),gr=g.createLinearGradient(0,0,128,0);gr.addColorStop(0,'rgba(120,20,0,0)');gr.addColorStop(0.6,'rgba(220,60,8,0.7)');gr.addColorStop(1,'rgba(255,190,90,1)');g.fillStyle=gr;g.fillRect(0,0,128,4);
    const hot=new THREE.Mesh(new THREE.PlaneGeometry(70,14).rotateX(-Math.PI/2),new THREE.MeshBasicMaterial({map:new THREE.CanvasTexture(cv),transparent:true,depthWrite:false,polygonOffset:true,polygonOffsetFactor:-9}));hot.userData.noWire=true;group.add(hot);const gl=glowAt(0xff8a30,34,0.5,a[0],ground(a[0],a[1]),a[1],0.2);
    lab(card('paver').name,a[0]+ux*L*0.5,ground(a[0]+ux*L*0.5,a[1]+uz*L*0.5)+45,a[1]+uz*L*0.5);
    // it lays a few metres an hour; here the last stretch is laid over and over, a pace at a time
    ticks.push(t=>{const at=(d,o)=>{const x=a[0]+ux*d,z=a[1]+uz*d;o.position.set(x,ground(x,z)+0.7,z);o.rotation.y=hd;},d=L*0.5+(t*0.5)%120;at(d,pv);at((d-9)/2,glass);glass.scale.x=d-9;at(d-9-35,hot);gl.position.set(a[0]+ux*(d-11),pv.position.y+1.5,a[1]+uz*(d-11));});}

  // ---- prospecting: a grid of holes over the next ore body, the rigs on it, and the geophones that listen ----
  {const B=kit.builder(),lamps=[];rigs.forEach(([dx,dz],i)=>{const x=PR.x+dx,z=PR.z+dz,y=ground(x,z);
      for(let k=0;k<3;k++){const a=k/3*6.283+i;B.beam([x+Math.cos(a)*6,y,z+Math.sin(a)*6],[x,y+21,z],0.5,PAINT);B.box(2,0.4,2,x+Math.cos(a)*6,y+0.2,z+Math.sin(a)*6,STEEL);}B.cyl(0.3,0.3,24,8,x,y+12,z,STEEL).box(2.4,3,2.4,x,y+13-i%4*2,z,DARK).cyl(1.4,1.6,1,12,x,y+0.5,z,STEEL);
      B.box(8,3,4,x+13,y+2.4,z,WHITE).box(0.2,5,9,x+13,y+6,z-4,0x101a34,{rz:0.5});for(const s2 of [-2.6,2.6])for(const s3 of [-2,2])B.cyl(0.8,0.8,0.6,10,x+13+s2,y+0.8,z+s3,DARK,{rx:Math.PI/2});
      // the cores, laid out in boxes in the order they came up; the cuttings in a cone
      for(let k=0;k<6;k++){B.box(5,0.4,1.1,x-12,y+0.3,z-5+k*1.6,0x6a5a48);for(let j=0;j<3;j++)B.cyl(0.13,0.13,4.6,6,x-12,y+0.6,z-5.3+k*1.6+j*0.3,[0x9a9488,0x6a5f52,0x7c6a58,0x4a4640][(k+j+i)%4],{rz:Math.PI/2});}B.cone(3.4,1.8,14,x+3,y+0.8,z+8,0x787064);
      lamps.push([x,y+24.5,z]);});add(kit.mesh(B.geo()),'prospect');for(const [x,y,z] of lamps)glowAt(0xffe0b0,7,0.9,x,y,z,0);
    const st=[],fl=[],geo=[];for(let i=-7;i<=8;i++)for(let j=-8;j<=8;j++){const x=PR.x+i*200,z=PR.z+j*200;if(!inNear(x,z,30))continue;const y=ground(x,z);st.push([x,y+0.9,z,0,0,0,0.08,1.8,0.08]);fl.push([x+0.45,y+1.6,z,0,0,0,0.8,0.45,0.04]);if((i+j)%2===0)geo.push([x+4,y+0.3,z,0,0,0,0.6,0.6,0.6]);}
    inst(new THREE.BoxGeometry(1,1,1),new THREE.MeshLambertMaterial({color:WHITE}),st,'prospect');inst(new THREE.BoxGeometry(1,1,1),new THREE.MeshLambertMaterial({color:0xe05028,emissive:0x401000}),fl,'prospect');inst(new THREE.CylinderGeometry(1,1.3,1,10),new THREE.MeshLambertMaterial({color:0xc8a040}),geo,'prospect');
    lab(card('prospect').name,PR.x,ground(PR.x,PR.z)+80,PR.z);}
  return {tick:t=>{for(const f of ticks)f(t);},PR,rigs};
}
