// Paradise: the town on the cavern's floor. Streets on a grid round Main Street and a ring road out by the trees, the
// houses and the flats, the shops, the civic buildings, the lake, the creek and the falls it comes down, the forest
// round the edge and the aspen groves; and what the weather needs down here: the fog lines along the shore and the
// trees, the snow guns at the cliff's foot, the grilles the air goes back out through, the street lamps and the cars.
import {A,B,ZC,TC,LAKE,CREEK,rho,floorY,lakeQ,creekD,fbm,ss,hash2} from './shape.js';
import {makeKits} from '../silo/kit.js';
import {canvasTex,floorMeshY} from './rock.js';

export function town({THREE,root,reg,U,weather,card,pick,R}){
  const out={},{kit}=makeKits(THREE),G=kit().G;
  const W0=-1300,D0=-900,CELL=4,NX=650,NZ=450,occ=new Uint8Array(NX*NZ);
  const mark=(x,z,r)=>{for(let i=Math.floor((x-r-W0)/CELL);i<=Math.floor((x+r-W0)/CELL);i++)for(let j=Math.floor((z-r-D0)/CELL);j<=Math.floor((z+r-D0)/CELL);j++)if(i>=0&&j>=0&&i<NX&&j<NZ)occ[j*NX+i]=1;};
  const free=(x,z,r)=>{for(let i=Math.floor((x-r-W0)/CELL);i<=Math.floor((x+r-W0)/CELL);i++)for(let j=Math.floor((z-r-D0)/CELL);j<=Math.floor((z+r-D0)/CELL);j++)if(i<0||j<0||i>=NX||j>=NZ||occ[j*NX+i])return false;return true;};
  const wet=lakeQ,okLand=(x,z,m=1.15)=>wet(x,z)>m&&creekD(x,z)>10;

  // ---- the streets ----
  const streets=[];      // polylines, for the cars and the lamps
  // each street one strip per layer, laid on the floor as drawn (floorMeshY) so it never sinks into it: the walk
  // under, the road 7 cm over it, the paint over that
  const SW={walk:{P:[],C:[],I:[]},road:{P:[],C:[],I:[]},paint:{P:[],C:[],I:[]}};
  const quad=(L,a,b,c,d,col)=>{const n=L.P.length/3;L.P.push(...a,...b,...c,...d);for(let k=0;k<4;k++)L.C.push(col[0],col[1],col[2]);L.I.push(n,n+1,n+2,n+1,n+3,n+2);};
  const resample=(pts,step)=>{const o=[];for(let i=0;i<pts.length-1;i++){const [ax,az]=pts[i],[bx,bz]=pts[i+1],n=Math.max(1,Math.ceil(Math.hypot(bx-ax,bz-az)/step));for(let k=0;k<n;k++)o.push([ax+(bx-ax)*k/n,az+(bz-az)*k/n]);}o.push(pts[pts.length-1]);return o;};
  const strip=(L,pts,o0,o1,dy,col,dash)=>{const q=resample(pts,dash?1.5:4);let acc=0;
    for(let i=0;i<q.length-1;i++){const [ax,az]=q[i],[bx,bz]=q[i+1],l=Math.hypot(bx-ax,bz-az)||1,nx=-(bz-az)/l,nz=(bx-ax)/l;acc+=l;
      if(dash&&(acc%dash[0])>dash[1])continue;
      const P=(x,z,o)=>{const X=x+nx*o,Z=z+nz*o;return [X,floorMeshY(X,Z)+dy,Z];};
      quad(L,P(ax,az,o0),P(ax,az,o1),P(bx,bz,o0),P(bx,bz,o1),col);}};
  const rgb=h=>[(h>>16&255)/255,(h>>8&255)/255,(h&255)/255];
  const street=(pts,w=12,main)=>{const hw=w/2;strip(SW.walk,pts,-hw-2.5,hw+2.5,0.12,rgb(0x9a968c));strip(SW.road,pts,-hw,hw,0.19,rgb(0x3a3b3d));
    strip(SW.paint,pts,-hw+0.3,-hw+0.45,0.22,rgb(0xd8d8d0));strip(SW.paint,pts,hw-0.45,hw-0.3,0.22,rgb(0xd8d8d0));        // the edge lines
    if(main){strip(SW.paint,pts,-0.3,-0.12,0.23,rgb(0xd8b030));strip(SW.paint,pts,0.12,0.3,0.23,rgb(0xd8b030));}            // a double yellow on the main roads
    else if(w>=7)strip(SW.paint,pts,-0.1,0.1,0.23,rgb(0xd8d0b8),[9,3]);                                                // a dashed centre
    for(const [x,z] of resample(pts,4))mark(x,z,hw+1);streets.push({pts,w});};
  const inTown=(x,z)=>rho(x,z)<0.72&&okLand(x,z,1.25);
  const runs=(fixed,from,to,step,horiz)=>{let cur=[];for(let s=from;s<=to;s+=step){const x=horiz?s:fixed,z=horiz?fixed:s;if(inTown(x,z))cur.push([x,z]);else{if(cur.length>2)street(cur);cur=[];}}if(cur.length>2)street(cur);};
  street([[-980,-60],[-760,-60],[-400,-60],[0,-60],[340,-60],[700,-60],[985,-60]],20,true);                 // Main Street, out to the ring both ways
  for(const z of [-390,-280,-170,50,160,270,380])runs(z,-820,420,10,true);
  for(let x=-760;x<=340;x+=110)runs(x,-460,460,10,false);
  {const ring=[];for(let i=0;i<=200;i++){const t=i/200*Math.PI*2;ring.push([A*0.76*Math.cos(t),B*0.76*Math.sin(t)]);}street(ring,11,true);}
  street([[-985,150],[-1120,168],[-1272,180]],12,true);street([[985,150],[1120,168],[1272,180]],10);              // to the road tunnel, and the service tunnel
  street([[-420,-690],[-380,-640],[-330,-560],[-300,-560*0.76/0.62]],7);

  // ---- the places: civic buildings, the park, the school's field, kept clear of houses ----
  const CK=kit(),glowK=kit();
  const civic=(key,x,z,w,d,h,col,roof,o={})=>{const y=floorY(x,z);CK.add('b',G.box,col,x,y+h/2,z,{sx:w,sy:h,sz:d});mark(x,z,Math.max(w,d)/2+4);
    // a pitched roof: a square bar turned 45° on its ridge, half of it hidden in the walls; the ridge along the long side
    if(roof==='gable'){if(d>=w)CK.add('b',G.box,o.rc||0x4a3a32,x,y+h,z,{sx:w/Math.SQRT2,sy:w/Math.SQRT2,sz:d+1,rz:Math.PI/4});
      else CK.add('b',G.box,o.rc||0x4a3a32,x,y+h,z,{sx:w+1,sy:d/Math.SQRT2,sz:d/Math.SQRT2,rx:Math.PI/4});}
    else CK.add('b',G.box,o.rc||0x5a5a5a,x,y+h+0.4,z,{sx:w+0.6,sy:0.8,sz:d+0.6});
    for(let i=0;i<Math.floor(w/4);i++)for(let f=0;f<Math.floor(h/4);f++)for(const s of [-1,1])glowK.add('g',G.box,0xffd9a0,x-w/2+2+i*4,y+2.2+f*4,z+s*(d/2+0.06),{sx:1.6,sy:1.8,sz:0.1});
    places.push({key,x,y,z,h});return y;};
  const places=[];
  {let y=civic('townhall',-200,-100,52,28,12,0xd8cfbe,'flat',{rc:0x6a6058});CK.add('b',G.box,0xe6dfd0,-200,y+18,-100,{sx:8,sy:12,sz:8});CK.add('b',G.cone,0x3a5a48,-200,y+27,-100,{sx:6.4,sy:6,sz:6.4});
    glowK.add('g',G.cyl,0xfff4d8,-200,y+20,-95.9,{sx:2.4,sy:0.1,sz:2.4,rx:Math.PI/2});
    for(let i=0;i<6;i++)CK.add('b',G.cyl,0xf0ece2,-220+i*8,y+6,-85.5,{sx:0.7,sy:12,sz:0.7});}
  civic('library',-310,-100,34,24,9,0xb8a48a,'flat',{rc:0x50463c});
  civic('firehouse',80,-98,30,24,9,0xa83a2a,'flat');civic('clinic',155,-140,56,36,14,0xe2e2dc,'flat',{rc:0x7a7e80});
  civic('grocery',-10,-12,70,40,8,0xc9b89c,'flat',{rc:0x6a6a66});
  {const y=civic('chapel',-700,-160,18,34,11,0xeee8dc,'gable',{rc:0x5a4a42});CK.add('b',G.box,0xeee8dc,-700,y+15,-140,{sx:6,sy:12,sz:6});CK.add('b',G.cone,0x5a4a42,-700,y+26,-140,{sx:4.6,sy:12,sz:4.6});}
  civic('school',-550,120,110,44,10,0xc28a5a,'flat',{rc:0x5a5a5a});civic('gym',-470,175,40,30,12,0xb07a4c,'flat');
  {const y=floorY(-560,240);CK.add('b',G.box,0x4f7a3a,-560,y+0.2,240,{sx:110,sy:0.3,sz:80});CK.add('b',G.cyl,0xa8805a,-590,y+0.25,262,{sx:22,sy:0.32,sz:22,ry:0.6});mark(-560,240,58);places.push({key:'field',x:-560,y,z:240,h:2});}
  {const y=floorY(-200,5);CK.add('b',G.box,0x5a8a40,-200,y+0.15,5,{sx:190,sy:0.3,sz:66});mark(-200,5,40);mark(-150,5,40);mark(-250,5,40);
    CK.add('b',G.cyl6,0xe8e4da,-200,y+1,5,{sx:7,sy:1.2,sz:7});for(let i=0;i<8;i++){const a=i/8*Math.PI*2;CK.add('b',G.box,0xe8e4da,-200+Math.cos(a)*6.4,y+3.6,5+Math.sin(a)*6.4,{sx:0.35,sy:4,sz:0.35});}
    CK.add('b',G.cone,0x7a3a32,-200,y+7.2,5,{sx:8,sy:3.2,sz:8});places.push({key:'park',x:-200,y,z:5,h:4});}
  {const y=civic('rise',-400,-705,40,26,9,0xd6cdbc,'gable',{rc:0x3a3a3c});CK.add('b',G.box,0x6a8aa0,-400,y+0.3,-680,{sx:16,sy:0.5,sz:8});}
  // the flagpole: the wind made visible
  {const y=floorY(-200,-80);CK.add('b',G.cyl6,0xd8d8d8,-200,y+9,-80,{sx:0.2,sy:18,sz:0.2});out.flagAt=new THREE.Vector3(-200,y+16.5,-80);}

  // ---- Main Street: shops two and three storeys, joined, awnings over the walk ----
  const SH=[],SHOPC=[0xb85a3a,0x8a6a4a,0xd8c8a8,0x5a6a7a,0x9a4a3a,0xc8a870,0x6a7a5a,0xe0d8c8,0x7a4a5a];
  for(const s of [-1,1]){let x=-740;while(x<320){const w=12+R()*10,d=16+R()*6,h=7+Math.floor(R()*3)*3.4,cx=x+w/2,cz=-60+s*(12.5+d/2);
      if(free(cx,cz,3)&&!(cx>-240&&cx<-160&&s<0)){SH.push([cx,cz,w,d,h,SHOPC[Math.floor(R()*SHOPC.length)],s>0?Math.PI:0]);mark(cx,cz,Math.max(w,d)/2);
        CK.add('b',G.box,[0x2a6a4a,0xa83a32,0x2a4a7a,0xc8a03a,0x5a3a6a][Math.floor(R()*5)],cx,floorY(cx,cz)+3.4,-60+s*13.4,{sx:w-1.2,sy:0.25,sz:2.6,rx:s*0.25});}
      x+=w;}}

  // ---- the houses, on the grid streets and round the ring; the blocks of flats near Main Street ----
  const HOUSEC=[0xc8b89a,0x9aa48a,0x8a9aa8,0xe6e2d8,0xa85a48,0x8a6a52,0xd8c49a,0x6a7a6a,0xb8b0a0],ROOFC=[0x3a3a3c,0x2a2c2e,0x5a4a3c,0x3a4a3e,0x6a3a32,0x4a4e52];
  const H=[];
  const lot=(x,z,ry,big)=>{if(rho(x,z)>0.79||!okLand(x,z))return;const w=(big?12:9)+R()*5,d=8+R()*4;if(!free(x,z,Math.max(w,d)/2+1))return;
    const flats=Math.abs(z-TC.z)<130&&Math.abs(x-TC.x)<330&&R()<0.55;const h=flats?9.5+Math.floor(R()*2)*3.2:(R()<0.45?6.4:3.6);
    H.push([x,z,flats?w*1.8:w,flats?d*1.4:d,h,HOUSEC[Math.floor(R()*HOUSEC.length)],ry,flats?0:2.4+R()*1.6,ROOFC[Math.floor(R()*ROOFC.length)]]);mark(x,z,Math.max(w,d)/2+(flats?6:3));};
  for(const st of streets)if(st.w<=12&&st.pts.length>2){for(let i=0;i<st.pts.length-1;i++){const [ax,az]=st.pts[i],[bx,bz]=st.pts[i+1],L=Math.hypot(bx-ax,bz-az),ux=(bx-ax)/L,uz=(bz-az)/L;
      for(let s=0;s<L;s+=7){if(R()<0.4)continue;for(const side of [-1,1]){const off=st.w/2+14+R()*3,x=ax+ux*s-uz*side*off,z=az+uz*s+ux*side*off;lot(x,z,-Math.atan2(uz,ux)+(side>0?Math.PI:0),st.w===11);}}}}        // each turned so its local +z, its front, faces the street
  // ---- instanced: bodies with windows that light up at night, and roofs ----
  const box=new THREE.BoxGeometry(1,1,1);
  // the walls, in the shader: a concrete footing, lap siding on houses and floor bands on flats, corner boards, windows
  // in white frames (lit at night, a share of them by U.lit), a front door with its porch light on local +z; on shops a
  // glazed front on the ground floor, lit while they are open (U.shop), and the sign band over it
  const winMat=(base,shop)=>{const m=reg(weather(base,{snow:0,wet:0.6}));const ob=m.onBeforeCompile;m.onBeforeCompile=s=>{ob(s);s.uniforms.uLit=U.lit;s.uniforms.uShop=U.shop;
      s.vertexShader='attribute vec4 aInfo;varying vec3 vLoc;varying vec3 vLn;varying vec4 vInfo;\n'+s.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\nvLoc=position;vLn=normal;vInfo=aInfo;');
      s.fragmentShader='uniform float uLit,uShop;varying vec3 vLoc;varying vec3 vLn;varying vec4 vInfo;\n'+s.fragmentShader.replace('#include <emissivemap_fragment>',`#include <emissivemap_fragment>
        if(abs(vLn.y)<0.5){bool sx=abs(vLn.x)>0.5,front=vLn.z>0.5;float u=sx?vLoc.z*vInfo.z:vLoc.x*vInfo.x,fw=sx?vInfo.z:vInfo.x,v=(vLoc.y+0.5)*vInfo.y,tall=step(8.0,vInfo.y);
          float aa=fwidth(v);vec3 base=diffuseColor.rgb;
          ${shop?'':'base*=1.0-0.09*(1.0-tall)*smoothstep(0.75,1.0,fract(v/0.28))*(1.0-smoothstep(0.08,0.2,aa));'}
          base=mix(base,base*0.82,tall*smoothstep(0.88,0.94,fract(v/3.2+0.06))*step(3.0,v)*(1.0-smoothstep(0.3,0.8,aa)));
          base=mix(base,vec3(0.86,0.85,0.8),(1.0-tall)*${shop?'0.0':'1.0'}*step(fw*0.5-0.18,abs(u)));
          base=mix(base,vec3(0.52,0.5,0.47),step(v,0.45));
          vec2 c=vec2(u/3.1,v/3.2);vec2 f=fract(c),id=floor(c);
          float lo=${shop?'4.8':'0.5'};
          float win=step(0.3,f.x)*step(f.x,0.72)*step(0.32,f.y)*step(f.y,0.78)*step(lo,v)*step(v,vInfo.y-0.6);
          float frm=step(0.26,f.x)*step(f.x,0.76)*step(0.27,f.y)*step(f.y,0.82)*step(lo,v)*step(v,vInfo.y-0.4)-win;
          float h=fract(sin(dot(id+vInfo.w*13.0,vec2(12.9898,78.233))+(vLn.x+vLn.z*2.0)*7.0)*43758.5453);
          vec3 em=win*step(h,uLit)*vec3(1.0,0.72,0.42)*(0.7+0.5*h);
          ${shop?`if(front){float g=step(0.35,v)*step(v,3.3)*step(abs(u),fw*0.5-0.5),mul=step(0.92,fract(u/2.4))*g,sgn=step(3.75,v)*step(v,4.6)*step(abs(u),fw*0.5-0.3);
            base=mix(base,vec3(0.1,0.12,0.13),g);base=mix(base,vec3(0.2,0.2,0.2),mul);base=mix(base,fract(vInfo.w*7.3)>0.5?vec3(0.12,0.16,0.3):vec3(0.35,0.08,0.06),sgn);
            em+=g*(1.0-mul)*uShop*vec3(1.0,0.82,0.55)*(0.7+0.4*h);em+=sgn*uShop*vec3(0.9,0.8,0.6)*0.35;}`
          :`if(front){float d0=(vInfo.w-0.5)*fw*0.45,door=step(abs(u-d0),0.5)*step(0.45,v)*step(v,2.6)*(1.0-tall)+tall*step(abs(u),1.0)*step(0.45,v)*step(v,2.8);
            win*=1.0-step(abs(u-d0),1.6)*step(v,3.0)*(1.0-tall);frm*=1.0-step(abs(u-d0),1.6)*step(v,3.0)*(1.0-tall);em*=1.0-step(abs(u-d0),1.6)*step(v,3.0)*(1.0-tall);
            vec3 dc=fract(vInfo.w*11.0)>0.6?vec3(0.45,0.1,0.08):fract(vInfo.w*11.0)>0.3?vec3(0.12,0.2,0.32):vec3(0.32,0.22,0.14);
            base=mix(base,vec3(0.9,0.89,0.85),step(abs(u-d0),0.62)*step(0.45,v)*step(v,2.72)*(1.0-tall));base=mix(base,dc,door);
            float pl=step(abs(u-d0-0.85),0.1)*step(abs(v-2.2),0.12)*(1.0-tall);em+=pl*step(0.12,uLit)*vec3(1.0,0.8,0.5)*1.4;}`}
          base=mix(base,vec3(0.9,0.89,0.86),frm);base=mix(base,vec3(0.16,0.19,0.22),win);
          diffuseColor.rgb=base;totalEmissiveRadiance+=em;}`);};
    m.customProgramCacheKey=()=>'paradise-win2-'+(shop?1:0);return m;};
  const inst=(geo,mat,rows,key,f)=>{const m=new THREE.InstancedMesh(geo,mat,rows.length),q=new THREE.Quaternion(),e=new THREE.Euler(),c=new THREE.Color(),m4=new THREE.Matrix4(),info=new Float32Array(rows.length*4);
    rows.forEach((r,i)=>{const t=f(r,i);e.set(0,t.ry||0,0);q.setFromEuler(e);m4.compose(new THREE.Vector3(t.x,t.y,t.z),q,new THREE.Vector3(t.sx,t.sy,t.sz));m.setMatrixAt(i,m4);m.setColorAt(i,c.set(t.c));info.set([t.sx,t.sy,t.sz,(i*0.618)%1],i*4);});
    geo.setAttribute('aInfo',new THREE.InstancedBufferAttribute(info,4));m.userData.info=card(key);pick.push(m);root.add(m);return m;};
  inst(box.clone(),winMat(new THREE.MeshLambertMaterial()),H,'houses',r=>({x:r[0],y:floorY(r[0],r[1])+r[4]/2,z:r[1],sx:r[2],sy:r[4],sz:r[3],ry:r[6],c:r[5]}));
  inst(box.clone(),winMat(new THREE.MeshLambertMaterial(),1),SH,'shops',r=>({x:r[0],y:floorY(r[0],r[1])+r[4]/2,z:r[1],sx:r[2],sy:r[4],sz:r[3],ry:r[6],c:r[5]}));
  {const g=new THREE.BufferGeometry(),P=[-0.5,0,-0.5, 0.5,0,-0.5, 0.5,1,0, -0.5,1,0, -0.5,0,0.5, 0.5,0,0.5],I=[0,3,1,1,3,2, 4,5,2,4,2,3, 0,4,3, 1,2,5, 0,1,4,1,5,4];
    g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setIndex(I);const ng=g.toNonIndexed();ng.computeVertexNormals();
    const roofs=H.filter(r=>r[7]>0);const rmat=reg(weather(new THREE.MeshLambertMaterial({side:THREE.DoubleSide}),{snow:1,wet:1})),rob=rmat.onBeforeCompile;
    rmat.onBeforeCompile=s=>{rob(s);s.vertexShader='attribute vec4 aInfo;varying float vRy;varying float vRh;\n'+s.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\nvRy=position.y*aInfo.y;vRh=aInfo.y;');
      s.fragmentShader='varying float vRy;varying float vRh;\n'+s.fragmentShader.replace('#include <emissivemap_fragment>','#include <emissivemap_fragment>\nfloat sw=fwidth(vRy);diffuseColor.rgb*=1.0-0.22*smoothstep(0.7,1.0,fract(vRy/0.22))*(1.0-smoothstep(0.05,0.12,sw));diffuseColor.rgb=mix(diffuseColor.rgb,diffuseColor.rgb*0.6,step(0.97,vRy/vRh));');};
    rmat.customProgramCacheKey=()=>'paradise-roof';
    inst(ng,rmat,roofs,'houses',r=>({x:r[0],y:floorY(r[0],r[1])+r[4],z:r[1],sx:r[2]+1,sy:r[7],sz:r[3]+1.2,ry:r[6],c:r[8]}));}
  // ---- what a box needs to read as a house: a porch and its roof, a chimney, a drive to the street; on the flats a
  // parapet, the lift's overrun and the plant on the roof; on the shops a cornice ----
  {const XK=kit(),loc=(r,lx,lz)=>{const c=Math.cos(r[6]),sn=Math.sin(r[6]);return [r[0]+lx*c+lz*sn,r[1]-lx*sn+lz*c];};
    const put=(r,col,lx,y,lz,sx,sy,sz,key='x')=>{const [x,z]=loc(r,lx,lz);XK.add(key,G.box,col,x,y+sy/2,z,{sx,sy,sz,ry:r[6]});};
    for(const r of H){const [w,d,h,y]=[r[2],r[3],r[4],floorY(r[0],r[1])],k=(r[0]*7.13+r[1]*3.7)%1,q=Math.abs(k);
      if(r[7]>0){const d0=((H.indexOf(r)*0.618)%1-0.5)*w*0.45,pw=Math.min(w*0.55,5.5),pc=Math.abs(d0)+pw/2>w/2-0.3?-Math.sign(d0)*0.5:0;
        put(r,0x8a8680,d0+pc,y,d/2+1.1,pw,0.45,2.2);                                              // the porch's deck
        put(r,0xe8e6e0,d0+pc-pw/2+0.2,y+0.45,d/2+2.0,0.18,2.3,0.18);put(r,0xe8e6e0,d0+pc+pw/2-0.2,y+0.45,d/2+2.0,0.18,2.3,0.18);
        put(r,r[8],d0+pc,y+2.75,d/2+1.15,pw+0.4,0.2,2.5);                                         // its roof
        put(r,q>0.5?0x8a5a48:0x7a7874,w*0.28,y+h,-d*0.12,0.9,r[7]*0.85+1.3,0.9);                    // the chimney
        put(r,0x8a8884,-w/2+1.8,y+0.05,d/2+7,3,0.12,12,'d');}                                      // the drive, out to the street
      else{put(r,0x8a8680,0,y+h,-d/2+0.15,w,0.9,0.3);put(r,0x8a8680,0,y+h,d/2-0.15,w,0.9,0.3);put(r,0x8a8680,-w/2+0.15,y+h,0,0.3,0.9,d);put(r,0x8a8680,w/2-0.15,y+h,0,0.3,0.9,d);
        put(r,0xa8a49c,w*0.2,y+h,-d*0.15,4,2.6,4);put(r,0x7a7e82,-w*0.22,y+h,d*0.1,3,1.2,2);put(r,0x7a7e82,-w*0.22+3.6,y+h,d*0.1,2,1.0,2);
        put(r,0x5a5a5a,0,y+0.45,d/2+0.9,3,0.15,1.8);put(r,0x5a5a5a,0,y+3,d/2+0.9,3.4,0.2,2);}}
    for(const r of SH){const y=floorY(r[0],r[1]);put(r,0xd8d2c4,0,y+r[4]-0.2,r[3]/2+0.25,r[2],0.6,0.5);put(r,0x6a6a66,0,y+r[4],0,r[2]-0.4,0.5,r[3]-0.4);}
    const xb=XK.build(),xm=reg(weather(new THREE.MeshLambertMaterial({vertexColors:true}),{snow:1,wet:0.8}));
    for(const k of ['x','d']){const m=new THREE.Mesh(xb[k],xm);m.userData.info=card('houses');pick.push(m);root.add(m);}}
  out.counts={houses:H.filter(r=>r[7]>0).length,flats:H.filter(r=>!r[7]).length,shops:SH.length};

  // ---- the lake, the creek, the falls ----
  {const g=new THREE.CircleGeometry(1,72);g.rotateX(-Math.PI/2);const wm=reg(new THREE.MeshPhongMaterial({color:0x2a4a5a,specular:0x99aabb,shininess:60,transparent:true,opacity:0.88}));out.waterMat=wm;
    const lake=new THREE.Mesh(g,wm);lake.scale.set(LAKE.a*1.08,1,LAKE.b*1.08);lake.position.set(LAKE.x,LAKE.y,LAKE.z);lake.userData.info=card('lake');pick.push(lake);root.add(lake);
    const WK=kit();for(let i=0;i<CREEK.length-1;i++){const [ax,az]=CREEK[i],[bx,bz]=CREEK[i+1],L=Math.hypot(bx-ax,bz-az),n=Math.ceil(L/10);
      for(let k=0;k<n;k++){const x0=ax+(bx-ax)*k/n,z0=az+(bz-az)*k/n,x1=ax+(bx-ax)*(k+1)/n,z1=az+(bz-az)*(k+1)/n,y0=floorY(x0,z0)+1.6,y1=floorY(x1,z1)+1.6;
        WK.add('w',G.box,0x2a4a5a,(x0+x1)/2,(y0+y1)/2,(z0+z1)/2,{ry:-Math.atan2(z1-z0,x1-x0),rz:Math.atan2(y1-y0,L/n),sx:L/n+1,sy:0.1,sz:6});}}
    const cm=new THREE.Mesh(WK.build().w,wm);cm.userData.info=card('creek');pick.push(cm);root.add(cm);
    // the dock and a few boats
    const DK=kit(),ly=LAKE.y;DK.add('b',G.box,0x6a5640,LAKE.x-120,ly+0.6,LAKE.z-100,{sx:3,sy:0.4,sz:34,ry:0.5});for(let i=0;i<6;i++)DK.add('b',G.box,[0xd8d8d0,0xa83a2a,0x2a5a8a][i%3],LAKE.x-60+R()*140,ly+0.3,LAKE.z-40+R()*80,{sx:5,sy:0.8,sz:1.8,ry:R()*3});
    const dm=new THREE.Mesh(DK.build().b,reg(new THREE.MeshLambertMaterial({vertexColors:true})));dm.userData.info=card('lake');pick.push(dm);root.add(dm);
    // the falls: the plant's treated water, back out of a culvert in the east cliff
    const [cx0,cz0]=CREEK[0],nx=cx0/A/A,nz=cz0/B/B,nl=Math.hypot(nx,nz),ux=-nx/nl,uz=-nz/nl,fx=cx0+ux*24,fz=cz0+uz*24,y0=floorY(fx,fz),top=y0+26;
    // out past the cliff's bulge: the culvert on a concrete apron, the water falling clear of the rock

    const ft=canvasTex(THREE,64,(u,v)=>{const s=0.5+0.5*Math.sin(u*60+Math.sin(v*6)*3);return [220,232,240,120+120*s];});ft.repeat.set(1,3);out.fallsTex=ft;
    const fm=reg(new THREE.MeshBasicMaterial({map:ft,transparent:true,depthWrite:false,side:THREE.DoubleSide}));
    const fg=new THREE.PlaneGeometry(10,top-y0,1,8);const pa=fg.attributes.position;for(let i=0;i<pa.count;i++){const v=(pa.getY(i)+(top-y0)/2)/(top-y0);pa.setZ(i,(1-v)*(1-v)*5);}
    const falls=new THREE.Mesh(fg,fm);falls.position.set(fx+ux*2,(top+y0)/2,fz+uz*2);falls.rotation.y=Math.atan2(ux,uz);falls.userData.info=card('falls');pick.push(falls);root.add(falls);
    const cu=new THREE.Mesh(new THREE.BoxGeometry(14,6,30),reg(new THREE.MeshLambertMaterial({color:0x8a8780})));cu.position.set(fx-ux*13,top+2,fz-uz*13);cu.rotation.y=Math.atan2(ux,uz);root.add(cu);
    out.fallsAt=new THREE.Vector3(fx,top,fz);}

  // ---- the trees: spruce and pine round the edge, aspen in groves, shade trees on the streets ----
  const T1=[],T2=[],T3=[];
  for(let i=0;i<26000&&T1.length<7200;i++){const th=R()*Math.PI*2,r=0.79+R()*0.19,x=A*r*Math.cos(th),z=B*r*Math.sin(th);if(!okLand(x,z,1.1)||!free(x,z,2.5)||Math.hypot(x-CREEK[0][0],z-CREEK[0][1])<90)continue;
    if(fbm(x/160,z/160,2,61)>0.6&&r<0.9){if(T2.length<3000){T2.push([x,z,9+R()*8]);mark(x,z,2);}continue;}T1.push([x,z,14+R()*16]);mark(x,z,3);}
  for(let i=0;i<9000&&T2.length<4200;i++){const x=-1100+R()*2200,z=-800+R()*1600,r=rho(x,z);if(r>0.8||r<0.5||fbm(x/130,z/130,2,63)<0.58||!okLand(x,z)||!free(x,z,2))continue;T2.push([x,z,8+R()*9]);mark(x,z,2);}
  for(const st of streets)if(st.w>=12&&st.w<=20)for(const [x,z] of st.pts.filter((_,i)=>i%2===0))for(const s of [-1,1]){const xx=x+R()*4,zz=z+s*(st.w/2+4.5);if(free(xx,zz,1.5)&&okLand(xx,zz)){T3.push([xx,zz,7+R()*4]);mark(xx,zz,1.5);}}
  const treeGeo=(cone)=>{const K=kit();if(cone){K.add('t',G.cyl6,0x4a3626,0,0.12,0,{sx:0.04,sy:0.24,sz:0.04});for(let i=0;i<3;i++)K.add('c',G.cone,0x2a4a30,0,0.32+i*0.22,0,{sx:0.24-i*0.06,sy:0.38,sz:0.24-i*0.06});}
    else{K.add('t',G.cyl6,0xd8d4c8,0,0.3,0,{sx:0.035,sy:0.6,sz:0.035});K.add('c',G.sph4,0x5a8a3a,0,0.68,0,{sx:0.24,sy:0.32,sz:0.24});K.add('c',G.sph4,0x5a8a3a,0.08,0.55,0.05,{sx:0.17,sy:0.2,sz:0.17});}
    const b=K.build();const parts=[b.t,b.c],n=parts.reduce((a,g)=>a+g.attributes.position.count,0),P=new Float32Array(n*3),N=new Float32Array(n*3),C=new Float32Array(n*3),Cr=new Float32Array(n);let o=0;
    parts.forEach((g,k)=>{const c=g.attributes.position.count;P.set(g.attributes.position.array,o*3);N.set(g.attributes.normal.array,o*3);C.set(g.attributes.color.array,o*3);Cr.fill(k,o,o+c);o+=c;});
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(P,3));g.setAttribute('normal',new THREE.BufferAttribute(N,3));g.setAttribute('color',new THREE.BufferAttribute(C,3));g.setAttribute('aCrown',new THREE.BufferAttribute(Cr,1));return g;};
  const treeMat=(kind)=>{const m=reg(weather(new THREE.MeshLambertMaterial({vertexColors:true}),{snow:kind==='spruce'?1:0.4,wet:0.3}));const ob=m.onBeforeCompile;
    m.onBeforeCompile=s=>{ob(s);Object.assign(s.uniforms,{uT:U.time,uWind:U.wind,uAutumn:U.autumn,uBare:U.bare});
      s.vertexShader='attribute float aCrown;varying float vCrown;varying vec3 vTw;uniform float uT,uWind;\n'+s.vertexShader.replace('#include <begin_vertex>',`#include <begin_vertex>
        vCrown=aCrown;float ph=instanceMatrix[3].x*0.05+instanceMatrix[3].z*0.07,hh=max(transformed.y,0.0);
        transformed.x+=uWind*0.05*hh*hh*(0.7+0.3*sin(uT*1.4+ph));transformed.z+=uWind*0.03*hh*hh*sin(uT*2.1+ph*1.3);
        vTw=(instanceMatrix*vec4(position,1.0)).xyz;`);
      s.fragmentShader='varying float vCrown;varying vec3 vTw;uniform float uAutumn,uBare;\n'+s.fragmentShader.replace('#include <color_fragment>',`#include <color_fragment>
        ${kind==='spruce'?'':`float hr=fract(sin(dot(floor(vTw.xz*0.3),vec2(12.9898,78.233)))*43758.5453);
        if(vCrown>0.5){diffuseColor.rgb=mix(diffuseColor.rgb,${kind==='aspen'?'vec3(0.98,0.74,0.16)':'vec3(0.85,0.32,0.12)'}*(0.75+0.4*vColor.g*2.0),uAutumn*(0.55+0.45*hr));
          if(fract(sin(dot(floor(vTw*1.7),vec3(12.9898,78.233,37.719)))*43758.5453)<uBare*0.92)discard;diffuseColor.rgb=mix(diffuseColor.rgb,vec3(0.42,0.38,0.34),uBare*0.8);}`}`);};
    m.customProgramCacheKey=()=>'paradise-tree-'+kind;return m;};
  const trees=(rows,geo,mat,key,cols)=>{const m=new THREE.InstancedMesh(geo,mat,rows.length),m4=new THREE.Matrix4(),q=new THREE.Quaternion(),c=new THREE.Color(),e=new THREE.Euler();
    rows.forEach((r,i)=>{e.set(0,R()*6.28,0);q.setFromEuler(e);const s=r[2];m4.compose(new THREE.Vector3(r[0],floorY(r[0],r[1])-0.3,r[1]),q,new THREE.Vector3(s,s,s));m.setMatrixAt(i,m4);m.setColorAt(i,c.set(cols[i%cols.length]).multiplyScalar(0.8+R()*0.4));});
    m.userData.info=card(key);pick.push(m);root.add(m);return m;};
  trees(T1,treeGeo(true),treeMat('spruce'),'forest',[0xffffff,0xd8e8d8,0xc8d0c0]);
  trees(T2,treeGeo(false),treeMat('aspen'),'aspens',[0xffffff,0xe8f0d0]);
  trees(T3,treeGeo(false),treeMat('shade'),'streettrees',[0xd8e8c8,0xffffff]);
  out.counts.trees=T1.length+T2.length+T3.length;

  // ---- the fog lines, the snow guns, the return-air grilles in the cliff ----
  const MK=kit(),fogAt=[],gunAt=[];
  for(let i=0;i<110;i++){const t=i/110*Math.PI*2,x=LAKE.x+LAKE.a*1.18*Math.cos(t),z=LAKE.z+LAKE.b*1.18*Math.sin(t);if(!free(x,z,0.5))continue;const y=floorY(x,z);MK.add('m',G.cyl6,0x7a7c7e,x,y+0.8,z,{sx:0.08,sy:1.6,sz:0.08});fogAt.push([x,y+1.6,z]);}
  for(let i=0;i<170;i++){const t=i/170*Math.PI*2,x=A*0.81*Math.cos(t),z=B*0.81*Math.sin(t);if(!free(x,z,0.5))continue;const y=floorY(x,z);MK.add('m',G.cyl6,0x7a7c7e,x,y+3,z,{sx:0.08,sy:6,sz:0.08});fogAt.push([x,y+6,z]);}
  for(let i=0;i<20;i++){const t=(i+0.5)/20*Math.PI*2,x=A*0.975*Math.cos(t),z=B*0.975*Math.sin(t),y=floorY(x,z);
    MK.add('m',G.cyl,0x8a8c8e,x,y+5,z,{sx:0.5,sy:10,sz:0.5});const ax=-Math.cos(t),az=-Math.sin(t);MK.pipe('m',0xd8d8d8,x,y+10,z,x+ax*5,y+12.5,z+az*5,1.3,G.cyl);gunAt.push([x+ax*5,y+12.5,z+az*5,ax,az]);}
  for(let i=0;i<160;i++){const t=i/160*Math.PI*2,x=A*0.997*Math.cos(t),z=B*0.997*Math.sin(t),y=floorY(x*0.999,z*0.999);MK.add('m',G.box,0x1e2022,x,y+5,z,{sx:7,sy:4.5,sz:0.6,ry:-Math.atan2(B*Math.sin(t)/B/B*A*A,A*Math.cos(t))+Math.PI/2});
    for(let k=0;k<5;k++)MK.add('m',G.box,0x5a5c5e,x,y+3.2+k*0.9,z,{sx:7,sy:0.12,sz:0.9,ry:-Math.atan2(B*Math.sin(t)/B/B*A*A,A*Math.cos(t))+Math.PI/2});}
  {const m=new THREE.Mesh(MK.build().m,reg(new THREE.MeshLambertMaterial({vertexColors:true})));m.userData.info=card('weathergear');pick.push(m);root.add(m);}
  // the fog: soft puffs drifting up off the lines when the program calls for it
  const soft=canvasTex(THREE,64,(u,v)=>{const d=Math.hypot(u-0.5,v-0.5);return [255,255,255,255*Math.max(0,1-d*2)**2];});out.soft=soft;
  const puffs=(rows,per,size,col,amtU,rise,spread,cap)=>{const n=rows.length*per,P=new Float32Array(n*3),Sd=new Float32Array(n*2);let k=0;
    for(const r of rows)for(let j=0;j<per;j++){P.set([r[0],r[1],r[2]],k*3);Sd.set([R(),R()],k*2);k++;}
    const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(P,3));g.setAttribute('aS',new THREE.BufferAttribute(Sd,2));
    if(rows[0]&&rows[0].length>3){const D=new Float32Array(n*2);k=0;for(const r of rows)for(let j=0;j<per;j++){D.set([r[3],r[4]],k*2);k++;}g.setAttribute('aD',new THREE.BufferAttribute(D,2));}
    const m=reg(new THREE.PointsMaterial({map:soft,size,color:col,transparent:true,depthWrite:false,opacity:0.5}));
    m.onBeforeCompile=s=>{s.uniforms.uT=U.time;s.uniforms.uA=amtU;s.uniforms.uWind=U.wind;s.vertexShader=`attribute vec2 aS;${cap?'attribute vec2 aD;':''}uniform float uT,uA,uWind;\n`+s.vertexShader.replace('#include <begin_vertex>',`vec3 transformed=position;
      float f=fract(uT*${rise}+aS.x);${cap?'transformed+=vec3(aD.x,0.0,aD.y)*f*38.0+vec3(0.0,f*14.0-f*f*22.0,0.0)+vec3(aS.y-0.5,0.0,aS.x-0.5)*f*12.0;':`transformed+=vec3((aS.y-0.5)*${spread}.0+uWind*f*30.0,f*9.0,(fract(aS.y*7.0)-0.5)*${spread}.0);`}
      if(aS.y>uA)transformed.y-=1e4;`).replace('gl_PointSize = size;','gl_PointSize = size*(0.6+f*1.4);');};
    m.customProgramCacheKey=()=>'paradise-puff-'+(cap?1:0);const o=new THREE.Points(g,m);o.frustumCulled=false;o.userData.noWire=true;root.add(o);return o;};
  puffs(fogAt,6,22,0xdde4ea,U.fog,0.012,24,false);
  puffs(gunAt,60,4,0xffffff,U.snowFall,0.25,0,true);

  // ---- street lamps, and the cars ----
  // each lamp on the walk, its arm out over the road; at night its head lit, a glow round it, and a pool of light on the
  // ground under it (a soft disc laid on the floor as drawn, added on)
  const LP=[];for(const st of streets)for(let i=0;i<st.pts.length;i+=(st.w>=20?2:3)){const [x,z]=st.pts[i],[x2,z2]=st.pts[Math.min(i+1,st.pts.length-1)],[x0,z0]=st.pts[Math.max(i-1,0)];
    const dx=x2-x0,dz=z2-z0,L=Math.hypot(dx,dz)||1,side=i%2?1:-1,o=st.w/2+1.8,px=x-dz/L*side*o,pz=z+dx/L*side*o;
    if(rho(px,pz)<0.85)LP.push([px,floorMeshY(px,pz),pz,dz/L*side,-dx/L*side]);}            // [x, y, z, and the arm's direction, toward the road]
  {const K2=kit();K2.add('p',G.cyl6,0x2a2c2e,0,4,0,{sx:0.14,sy:8,sz:0.14});K2.add('p',G.box,0x2a2c2e,1.1,7.9,0,{sx:2.4,sy:0.18,sz:0.25});K2.add('p',G.box,0x2a2c2e,0,0.3,0,{sx:0.5,sy:0.6,sz:0.5});
    const KH=kit();KH.add('h',G.box,0xffffff,2.1,7.72,0,{sx:0.9,sy:0.16,sz:0.45});
    const m=new THREE.InstancedMesh(K2.build().p,reg(new THREE.MeshLambertMaterial({vertexColors:true})),LP.length),hm=reg(new THREE.MeshBasicMaterial({color:0x605850}));
    const hd=new THREE.InstancedMesh(KH.build().h,hm,LP.length),m4=new THREE.Matrix4(),q=new THREE.Quaternion(),e=new THREE.Euler(),v=new THREE.Vector3(),one=new THREE.Vector3(1,1,1);
    LP.forEach((p,i)=>{e.set(0,-Math.atan2(p[4],p[3]),0);q.setFromEuler(e);m4.compose(v.set(p[0],p[1],p[2]),q,one);m.setMatrixAt(i,m4);hd.setMatrixAt(i,m4);});
    m.userData.info=card('lamps');pick.push(m);root.add(m);root.add(hd);
    const P=new Float32Array(LP.length*3);LP.forEach((p,i)=>P.set([p[0]+p[3]*2.1,p[1]+7.6,p[2]+p[4]*2.1],i*3));const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(P,3));
    const lm=reg(new THREE.PointsMaterial({map:soft,size:10,color:0xffc878,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending}));const pts=new THREE.Points(g,lm);pts.userData.noWire=true;root.add(pts);
    // the pools: a 5 by 5 patch per lamp, each vertex on the floor, 0.3 m up (over the road and its paint)
    const pool=canvasTex(THREE,64,(u,v)=>{const r=Math.min(1,Math.hypot(u-0.5,v-0.5)*2),a=Math.pow(Math.max(0,1-r),1.6);return [255,255,255,Math.round(255*a)];});pool.wrapS=pool.wrapT=THREE.ClampToEdgeWrapping;
    const N=5,RP=11,PP=[],UV=[],II=[];LP.forEach(p=>{const cx=p[0]+p[3]*2.6,cz=p[2]+p[4]*2.6,b=PP.length/3;
      for(let j=0;j<N;j++)for(let k=0;k<N;k++){const u=k/(N-1),w=j/(N-1),x=cx+(u-0.5)*2*RP,z=cz+(w-0.5)*2*RP;PP.push(x,floorMeshY(x,z)+0.3,z);UV.push(u,w);}
      for(let j=0;j<N-1;j++)for(let k=0;k<N-1;k++){const a=b+j*N+k;II.push(a,a+N,a+1,a+1,a+N,a+N+1);}});
    const pg=new THREE.BufferGeometry();pg.setAttribute('position',new THREE.Float32BufferAttribute(PP,3));pg.setAttribute('uv',new THREE.Float32BufferAttribute(UV,2));pg.setIndex(II);
    const pm=reg(new THREE.MeshBasicMaterial({map:pool,color:0xffb868,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,opacity:0}));
    const po=new THREE.Mesh(pg,pm);po.userData.noWire=true;po.renderOrder=2;root.add(po);
    out.poolTex=pool;out.tickLamps=n=>{lm.opacity=n;pm.opacity=0.95*n;hm.color.setRGB(0.38+0.62*n,0.35+0.5*n,0.31+0.25*n);};out.lampMat=lm;out.lamps=LP.length;}
  const glowM=reg(new THREE.MeshBasicMaterial({vertexColors:true}));out.glowM=glowM;
  {const m=new THREE.Mesh(CK.build().b,reg(weather(new THREE.MeshLambertMaterial({vertexColors:true}),{snow:1,wet:0.6})));m.userData.info=card('civic');pick.push(m);root.add(m);
    root.add(new THREE.Mesh(glowK.build().g,glowM));}
  {const rm=reg(weather(new THREE.MeshLambertMaterial({vertexColors:true}),{snow:0.7,wet:1.6}));
    for(const k of ['walk','road','paint']){const L=SW[k],g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(L.P,3));g.setAttribute('color',new THREE.Float32BufferAttribute(L.C,3));
      g.setIndex(L.I);g.computeVertexNormals();const m=new THREE.Mesh(g,rm);m.userData.info=card('streets');pick.push(m);root.add(m);}}
  out.streets=streets;
  {const KC=kit();KC.add('c',G.box,0xffffff,0,0.75,0,{sx:4.4,sy:1,sz:1.9});KC.add('c',G.box,0xffffff,-0.2,1.55,0,{sx:2.4,sy:0.75,sz:1.7});
    const cars=[],paths=streets.filter(s=>s.pts.length>3),NC=160,CARC=[0xd8d8d8,0x2a2c30,0x8a1a1a,0x2a4a7a,0x6a6a6a,0xc8c0a8,0x1a4a3a,0xf0f0ea];
    const m=new THREE.InstancedMesh(KC.build().c,reg(new THREE.MeshLambertMaterial()),NC),c=new THREE.Color();m.frustumCulled=false;
    for(let i=0;i<NC;i++){const p=paths[Math.floor(R()*paths.length)];let L=0;const cum=[0];for(let k=1;k<p.pts.length;k++){L+=Math.hypot(p.pts[k][0]-p.pts[k-1][0],p.pts[k][1]-p.pts[k-1][1]);cum.push(L);}
      cars.push({p,cum,L,s:R()*L,v:(6+R()*7)*(R()<0.5?1:-1),lane:p.w/4});m.setColorAt(i,c.set(CARC[i%CARC.length]));}
    m.userData.info=card('cars');pick.push(m);root.add(m);
    const LG=new THREE.BufferGeometry(),LPp=new Float32Array(NC*6),LC=new Float32Array(NC*6);for(let i=0;i<NC;i++){LC.set([1,0.95,0.8,0.9,0.1,0.05],i*6);}
    LG.setAttribute('position',new THREE.BufferAttribute(LPp,3));LG.setAttribute('color',new THREE.BufferAttribute(LC,3));
    const lmat=reg(new THREE.PointsMaterial({map:soft,size:3.2,vertexColors:true,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending}));const lp=new THREE.Points(LG,lmat);lp.frustumCulled=false;lp.userData.noWire=true;root.add(lp);
    const m4=new THREE.Matrix4(),q=new THREE.Quaternion(),e=new THREE.Euler(),pos=new THREE.Vector3(),one=new THREE.Vector3(1,1,1);
    out.tickCars=(dt,night)=>{lmat.opacity=0.15+0.85*night;cars.forEach((k,i)=>{k.s+=k.v*dt;if(k.s>k.L){k.s=k.L;k.v=-k.v;}if(k.s<0){k.s=0;k.v=-k.v;}
        let j=1;while(j<k.cum.length-1&&k.cum[j]<k.s)j++;const a=k.p.pts[j-1],b=k.p.pts[j],f=(k.s-k.cum[j-1])/Math.max(1e-6,k.cum[j]-k.cum[j-1]);
        const dx=b[0]-a[0],dz=b[1]-a[1],L=Math.hypot(dx,dz)||1,sg=Math.sign(k.v),x=a[0]+dx*f-dz/L*k.lane*sg,z=a[1]+dz*f+dx/L*k.lane*sg,y=floorMeshY(x,z)+0.2;
        e.set(0,-Math.atan2(dz*sg,dx*sg),0);q.setFromEuler(e);m4.compose(pos.set(x,y,z),q,one);m.setMatrixAt(i,m4);
        const fx=dx/L*sg,fz=dz/L*sg;LPp.set([x+fx*2.3,y+0.8,z+fz*2.3,x-fx*2.3,y+0.9,z-fz*2.3],i*6);});
      m.instanceMatrix.needsUpdate=true;LG.attributes.position.needsUpdate=true;};}
  out.places=places;out.H=H;out.SH=SH;out.LP=LP;out.soft=soft;out.free=free;out.mark=mark;out.okLand=okLand;
  return out;
}
