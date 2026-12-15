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
  street([[-980,-60],[-760,-60],[-400,-60],[0,-60],[340,-60],[700,-60],[985,-60]],20,true);                 // Main Street, out to the ring both ways
  // ---- the plan (2026-12): a grid downtown, arterials out to the ring road, suburbs between them on two crescents with
  // cul-de-sacs, the civic buildings and the parks each inside a block, never across a street. Every street ends on
  // another street (or on its cul-de-sac's turning circle): a piece that would end in a lawn, the lake or a building is
  // pruned away, and so is what is left dangling by that.
  const RING_R=0.76,GX0=-860,GX1=460,GZ0=-390,GZ1=380,XS=[],ZS=[-390,-280,-170,-60,50,160,270,380],ART_X=new Set([-740,-500,-260,-20,220]),ART_Z=new Set([-280,160]),ARCS=[0.6,0.7];
  for(let x=GX0;x<=GX1;x+=120)XS.push(x);
  // what the streets go round: each civic building and park (a rectangle, with room for its walks), each pond
  const RES=[],PARKS=[],PONDS=[];
  const reserve=(x,z,w,d)=>RES.push([x-w/2-9,x+w/2+9,z-d/2-9,z+d/2+9]);
  for(const [x,z,w,d] of [[-200,-100,52,28],[-320,-100,34,24],[60,-115,30,24],[160,-115,56,36],[40,-5,70,40],[-680,-118,18,46],[-560,105,96,44],[-440,105,40,30],[-560,215,100,80],[-200,5,100,66]])reserve(x,z,w,d);
  for(const [key,x,z,w,d,pond] of [['aspenpark',-440,-335,100,90,22],['eastpark',280,-225,100,90,0]]){reserve(x,z,w,d);PARKS.push({key,x,z,w,d,pond});if(pond)PONDS.push([x,z,pond]);}
  for(const t of [2.3,-0.9]){const x=A*0.655*Math.cos(t),z=B*0.655*Math.sin(t);PARKS.push({key:'pondpark',x,z,r:44,pond:28});PONDS.push([x,z,28]);}
  const blocked=(x,z)=>{for(const r of RES)if(x>r[0]&&x<r[1]&&z>r[2]&&z<r[3])return true;for(const [px,pz,pr] of PONDS)if(Math.hypot(x-px,z-pz)<pr+14)return true;return false;};
  const ok=(x,z)=>rho(x,z)<RING_R-0.003&&okLand(x,z,1.22)&&creekD(x,z)>14&&!blocked(x,z);
  const inRect=(x,z,m=0)=>x>GX0-m&&x<GX1+m&&z>GZ0-m&&z<GZ1+m;
  const span=(c,horiz)=>{const k=RING_R*RING_R-(horiz?(c/B)**2:(c/A)**2);if(k<=0)return null;const h=Math.sqrt(k)*(horiz?A:B)-1;return [-h,h];};
  // the straight lines: x lines (z varies) and z rows (x varies); arterials run ring to ring, the rest stop at the grid's edge
  const LINES=[];
  for(const x of XS){const sp=span(x,false);if(!sp)continue;LINES.push({horiz:false,c:x,lo:ART_X.has(x)?sp[0]:Math.max(sp[0],GZ0),hi:ART_X.has(x)?sp[1]:Math.min(sp[1],GZ1),w:ART_X.has(x)?12:9});}
  for(const z of ZS){if(z===-60)continue;const sp=span(z,true);if(!sp)continue;LINES.push({horiz:true,c:z,lo:ART_Z.has(z)?sp[0]:Math.max(sp[0],GX0),hi:ART_Z.has(z)?sp[1]:Math.min(sp[1],GX1),w:ART_Z.has(z)?12:9});}
  const xy=(L,s)=>L.horiz?[s,L.c]:[L.c,s];
  const pieces=[];
  const valid=pts=>{for(let i=1;i<pts.length-1;i++)if(!ok(pts[i][0],pts[i][1]))return false;for(let i=0;i<pts.length-1;i++){const [ax,az]=pts[i],[bx,bz]=pts[i+1];for(const f of [0.25,0.5,0.75])if(!ok(ax+(bx-ax)*f,az+(bz-az)*f))return false;}return true;};
  for(const L of LINES){const nodes=[L.lo,L.hi];
    for(const M of LINES)if(M.horiz!==L.horiz&&M.c>L.lo&&M.c<L.hi&&L.c>M.lo&&L.c<M.hi)nodes.push(M.c);
    if(!L.horiz&&-60>L.lo&&-60<L.hi)nodes.push(-60);
    if(ART_X.has(L.c)||ART_Z.has(L.c))for(const r of ARCS){const k=r*r-(L.horiz?(L.c/B)**2:(L.c/A)**2);if(k>0){const h=Math.sqrt(k)*(L.horiz?A:B);nodes.push(h,-h);}}
    nodes.sort((a,b)=>a-b);
    for(let i=0;i<nodes.length-1;i++){const a=nodes[i],b=nodes[i+1];if(b-a<8)continue;const n=Math.max(1,Math.ceil((b-a)/10)),pts=[];for(let k=0;k<=n;k++)pts.push(xy(L,a+(b-a)*k/n));
      if(valid(pts))pieces.push({pts,w:L.w,line:L});}}
  // the crescents, outside the grid: split where they cross an arterial or the grid's edge
  for(const r of ARCS){const N=1440,P=[],t0=Math.asin(-60/(B*r));for(let i=0;i<=N;i++){const t=t0+i/N*Math.PI*2;P.push([A*r*Math.cos(t),B*r*Math.sin(t)]);}
    const cutsX=[...ART_X,GX0,GX1],cutsZ=[...ART_Z,GZ0,GZ1,-60];let cur=[P[0]];
    const flush=()=>{if(cur.length>3){const mid=cur[cur.length>>1];if(!inRect(mid[0],mid[1],-2)){const pts=cur.filter((_,i)=>i%4===0||i===cur.length-1);if(valid(pts))pieces.push({pts,w:8,arc:r});}}};
    for(let i=1;i<=N;i++){const [ax,az]=P[i-1],[bx,bz]=P[i];let cut=null;
      for(const c of cutsX)if((ax-c)*(bx-c)<0){const f=(c-ax)/(bx-ax);cut=[c,az+(bz-az)*f];}
      for(const c of cutsZ)if((az-c)*(bz-c)<0){const f=(c-az)/(bz-az);cut=[ax+(bx-ax)*f,c];}
      if(cut){cur.push(cut);flush();cur=[cut];}cur.push(P[i]);}
    flush();}
  // prune: a piece whose end touches no other street goes, until none is left dangling
  const near=(x,z,self)=>{if(Math.abs(z+60)<1.5&&Math.abs(x)<985)return true;if(Math.abs(rho(x,z)-RING_R)<0.004)return true;
    for(const q of pieces){if(q===self||q.dead)continue;const P=q.pts;for(let i=0;i<P.length-1;i++){const [ax,az]=P[i],[bx,bz]=P[i+1],dx=bx-ax,dz=bz-az,l2=dx*dx+dz*dz||1,f=Math.max(0,Math.min(1,((x-ax)*dx+(z-az)*dz)/l2));
      if(Math.hypot(ax+dx*f-x,az+dz*f-z)<2.5)return true;}}return false;};
  for(let changed=true;changed;){changed=false;for(const q of pieces){if(q.dead)continue;const a=q.pts[0],b=q.pts[q.pts.length-1];if(!near(a[0],a[1],q)||!near(b[0],b[1],q)){q.dead=true;changed=true;}}}
  // join what is left on one line into one street (for the cars and the lamps), and lay them
  const live=pieces.filter(q=>!q.dead),used=new Set();
  for(const q of live){if(used.has(q))continue;used.add(q);let pts=q.pts.slice();
    for(let grew=true;grew;){grew=false;for(const o of live){if(used.has(o)||o.w!==q.w||(o.line!==q.line)||(o.arc!==q.arc))continue;const e=pts[pts.length-1],s0=o.pts[0],s1=o.pts[o.pts.length-1],h=pts[0];
      if(Math.hypot(e[0]-s0[0],e[1]-s0[1])<0.5){pts=pts.concat(o.pts.slice(1));used.add(o);grew=true;}else if(Math.hypot(h[0]-s1[0],h[1]-s1[1])<0.5){pts=o.pts.slice(0,-1).concat(pts);used.add(o);grew=true;}}}
    street(pts,q.w);}
  // cul-de-sacs off the crescents: a short lane out from the curve and a turning circle, where it meets nothing
  const CULS=[],TURN=[];        // TURN: the turning circles, drawn as discs once the civic kit is made
  for(const st of streets.slice())if(st.w===8&&st.pts.length>8){for(let i=4;i<st.pts.length-4;i+=9){const [ax,az]=st.pts[i],[bx,bz]=st.pts[i+1],l=Math.hypot(bx-ax,bz-az)||1;
      for(const side of [1,-1]){const nx=-(bz-az)/l*side,nz=(bx-ax)/l*side,Ln=58,pts=[];for(let k=0;k<=6;k++)pts.push([ax+nx*Ln*k/6,az+nz*Ln*k/6]);const [ex,ez]=pts[6];
        if(!valid(pts.concat([[ex+nx*14,ez+nz*14]])))continue;if(!free(ex,ez,16)||!free(pts[3][0],pts[3][1],8))continue;
        if(Math.abs(rho(ex,ez)-RING_R)<0.03)continue;street(pts,7.5);CULS.push([ex,ez]);
        TURN.push([ex,ez]);mark(ex,ez,13);break;}}}
  const inTown=(x,z)=>rho(x,z)<0.72&&okLand(x,z,1.25);
  {const ring=[];for(let i=0;i<=200;i++){const t=i/200*Math.PI*2;ring.push([A*0.76*Math.cos(t),B*0.76*Math.sin(t)]);}street(ring,11,true);}
  street([[-985,150],[-1120,168],[-1272,180]],12,true);street([[985,150],[1120,168],[1272,180]],10);              // to the road tunnel, and the service tunnel
  street([[-420,-690],[-380,-640],[-330,-560],[-300,-652]],7);CULS.push([-420,-690]);        // the lane up the rise, from the ring road; its top is the lookout's turnaround

  // ---- the places: civic buildings, the park, the school's field, kept clear of houses ----
  const CK=kit(),glowK=kit();
  // the turning circles: a disc of asphalt in a ring of kerb and walk
  for(const [x,z] of TURN){const y=floorMeshY(x,z);CK.add('b',G.cyl,0x9a968c,x,y+0.06,z,{sx:11.5,sy:0.12,sz:11.5});CK.add('b',G.cyl,0x3a3b3d,x,y+0.1,z,{sx:9,sy:0.2,sz:9});}
  const CIV=[];const civic=(key,x,z,w,d,h,col,roof,o={})=>{const y=floorY(x,z);CIV.push([x,z,w,d,o.ry||0,key]);CK.add('b',G.box,col,x,y+h/2,z,{sx:w,sy:h,sz:d});mark(x,z,Math.max(w,d)/2+4);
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
  civic('library',-320,-100,34,24,9,0xb8a48a,'flat',{rc:0x50463c});
  civic('firehouse',60,-115,30,24,9,0xa83a2a,'flat');civic('clinic',160,-115,56,36,14,0xe2e2dc,'flat',{rc:0x7a7e80});
  civic('grocery',40,-5,70,40,8,0xc9b89c,'flat',{rc:0x6a6a66});
  {const y=civic('chapel',-680,-125,18,34,11,0xeee8dc,'gable',{rc:0x5a4a42});CK.add('b',G.box,0xeee8dc,-680,y+15,-102,{sx:6,sy:12,sz:6});CK.add('b',G.cone,0x5a4a42,-680,y+26,-102,{sx:4.6,sy:12,sz:4.6});}
  civic('school',-560,105,96,44,10,0xc28a5a,'flat',{rc:0x5a5a5a});civic('gym',-440,105,40,30,12,0xb07a4c,'flat');
  {const y=floorY(-560,215);CK.add('b',G.box,0x4f7a3a,-560,y+0.2,215,{sx:100,sy:0.3,sz:80});CK.add('b',G.cyl,0xa8805a,-585,y+0.25,222,{sx:20,sy:0.32,sz:20,ry:0.6});mark(-560,215,52);places.push({key:'field',x:-560,y,z:215,h:2});}
  {const y=floorY(-200,5);CK.add('b',G.box,0x5a8a40,-200,y+0.15,5,{sx:100,sy:0.3,sz:66});mark(-200,5,40);mark(-170,5,34);mark(-230,5,34);
    CK.add('b',G.cyl6,0xe8e4da,-200,y+1,5,{sx:7,sy:1.2,sz:7});for(let i=0;i<8;i++){const a=i/8*Math.PI*2;CK.add('b',G.box,0xe8e4da,-200+Math.cos(a)*6.4,y+3.6,5+Math.sin(a)*6.4,{sx:0.35,sy:4,sz:0.35});}
    CK.add('b',G.cone,0x7a3a32,-200,y+7.2,5,{sx:8,sy:3.2,sz:8});places.push({key:'park',x:-200,y,z:5,h:4});}
  {const y=civic('rise',-400,-705,40,26,9,0xd6cdbc,'gable',{rc:0x3a3a3c});CK.add('b',G.box,0x6a8aa0,-400,y+0.3,-680,{sx:16,sy:0.5,sz:8});}
  // the flagpole: the wind made visible
  {const y=floorY(-200,-80);CK.add('b',G.cyl6,0xd8d8d8,-200,y+9,-80,{sx:0.2,sy:18,sz:0.2});out.flagAt=new THREE.Vector3(-200,y+16.5,-80);}

  // ---- the parks: two in the grid (one with a pond), two round ponds in the suburbs; grass, paths, benches, a playground
  // (their trees are with the trees) ----
  const PARKTREES=[];
  for(const pk of PARKS){const hw=pk.r||pk.w/2,hd=pk.r||pk.d/2;let lo=1e9,hi=-1e9;for(let u=-1;u<=1;u+=0.25)for(let v=-1;v<=1;v+=0.25){const fy=floorMeshY(pk.x+u*hw,pk.z+v*hd);lo=Math.min(lo,fy);hi=Math.max(hi,fy);}
    pk.top=hi+0.05;const y=pk.top-0.12,sl=hi-lo+0.6;
    if(pk.r){CK.add('b',G.cyl,0x5a8a40,pk.x,pk.top-sl/2,pk.z,{sx:pk.r,sy:sl,sz:pk.r});CK.add('b',G.cyl,0xb8b0a0,pk.x,y+0.14,pk.z,{sx:pk.pond+6,sy:0.26,sz:pk.pond+6});
      for(let k=0;k<6;k++){const a=k/6*Math.PI*2+0.3;CK.add('b',G.box,0x6a4a2a,pk.x+Math.cos(a)*(pk.pond+8),y+0.5,pk.z+Math.sin(a)*(pk.pond+8),{sx:1.8,sy:0.45,sz:0.6,ry:-a+Math.PI/2});}
      for(let k=0;k<26;k++){const a=k/26*Math.PI*2,rr=pk.pond+14+(k%3)*6;PARKTREES.push([pk.x+Math.cos(a)*rr,pk.z+Math.sin(a)*rr,7+(k%4)*1.5]);}
      for(let a=0;a<6.28;a+=0.35)for(const rr of [pk.r*0.4,pk.r*0.75])mark(pk.x+Math.cos(a)*rr,pk.z+Math.sin(a)*rr,pk.r*0.3);mark(pk.x,pk.z,pk.pond+8);}
    else{CK.add('b',G.box,0x5a8a40,pk.x,pk.top-sl/2,pk.z,{sx:pk.w,sy:sl,sz:pk.d});
      // paths: round the edge and corner to corner
      for(const s of [-1,1]){CK.add('b',G.box,0xb8b0a0,pk.x,y+0.14,pk.z+s*(pk.d/2-4),{sx:pk.w-6,sy:0.26,sz:2.4});CK.add('b',G.box,0xb8b0a0,pk.x+s*(pk.w/2-4),y+0.14,pk.z,{sx:2.4,sy:0.26,sz:pk.d-6});
        CK.add('b',G.box,0xb8b0a0,pk.x,y+0.14,pk.z,{sx:Math.hypot(pk.w,pk.d)-12,sy:0.26,sz:2.2,ry:s*Math.atan2(pk.d,pk.w)});}
      if(pk.pond)CK.add('b',G.cyl,0x8a8478,pk.x,y+0.15,pk.z,{sx:pk.pond+2.5,sy:0.3,sz:pk.pond+2.5});
      else{// a playground: a frame, swings, a slide, a sandpit
        const px=pk.x+22,pz=pk.z+18;CK.add('b',G.box,0xd8c890,px,y+0.2,pz,{sx:18,sy:0.2,sz:14});for(const dx of [-4,4])CK.add('b',G.box,0xc83a2a,px+dx,y+1.6,pz,{sx:0.2,sy:3.2,sz:0.2});CK.add('b',G.box,0xc83a2a,px,y+3.2,pz,{sx:8.4,sy:0.2,sz:0.2});
        CK.add('b',G.box,0x2a6ab0,px-6,y+1,pz-4,{sx:1.4,sy:2,sz:1.4});CK.add('b',G.box,0xe8c020,px-6,y+0.8,pz-1.5,{sx:0.9,sy:0.15,sz:4,rx:0.45});}
      for(let k=0;k<8;k++){const a=k%2?1:-1;CK.add('b',G.box,0x6a4a2a,pk.x-pk.w/2+12+k*(pk.w-24)/7,y+0.5,pk.z+a*(pk.d/2-7),{sx:1.8,sy:0.45,sz:0.6});}
      for(let x=pk.x-pk.w/2+6;x<pk.x+pk.w/2-4;x+=12)for(const s of [-1,1])PARKTREES.push([x,pk.z+s*(pk.d/2-8.5),7+((x*7)%4)]);
      for(let k=0;k<10;k++){const tx=pk.x-pk.w/2+14+((k*37)%(pk.w-28)),tz=pk.z-pk.d/2+14+((k*53)%(pk.d-28));if(!pk.pond||Math.hypot(tx-pk.x,tz-pk.z)>pk.pond+6)PARKTREES.push([tx,tz,8+(k%3)*1.5]);}
      for(let x=pk.x-pk.w/2;x<=pk.x+pk.w/2;x+=8)for(let z=pk.z-pk.d/2;z<=pk.z+pk.d/2;z+=8)mark(x,z,5);}
    places.push({key:pk.key,x:pk.x,y,z:pk.z,h:2});}

  // ---- the farms: fields outside the ring road on the south-west, where the floor is open; a farmyard with a barn and
  // silos, a lane to it from the ring, an orchard, a hedgerow, and a tractor out in the fields ----
  const FARM={t0:1.75,t1:2.75,r0:0.8,r1:0.93,yt:2.25,yr:0.865},FARMTREES=[],FG={P:[],C:[],I:[]};
  {const yx=A*FARM.yr*Math.cos(FARM.yt),yz=B*FARM.yr*Math.sin(FARM.yt);FARM.yx=yx;FARM.yz=yz;
    const CROPS=[[0xa89448,0x9c8a42],[0x4a6e2c,0x426428],[0x52763a,0x5e5a34],[0x5e8442,0x587c3e],[0x6e5438,0x664e34],[0xb09a44,0x8a7438]];
    const at=(r,t)=>[A*r*Math.cos(t),B*r*Math.sin(t)];
    const bands=[0.8,0.842,0.886,0.93],dt=0.05;
    for(let bi=0;bi<bands.length-1;bi++)for(let t=FARM.t0;t<FARM.t1-1e-6;t+=dt){const r0=bands[bi]+0.003,r1=bands[bi+1]-0.003,t0=t+0.002,t1=t+dt-0.002,[cx,cz]=at((r0+r1)/2,(t0+t1)/2);
      if(Math.hypot(cx-yx,cz-yz)<60||!okLand(cx,cz,1.1))continue;
      const kind=Math.floor(hash2(Math.round(t*100),bi*7+3)*7);
      if(kind===6){// an orchard: rows of small trees on grass
        for(let a=0;a<4;a++)for(let b=0;b<3;b++){const [x,z]=at(r0+(r1-r0)*(b+0.5)/3,t0+(t1-t0)*(a+0.5)/4);FARMTREES.push([x,z,4.5+((a+b)%3)*0.6]);}}
      const col=kind===6?[0x6a9a48,0x649444]:CROPS[kind%6],NS=10,NR=8;
      for(let a=0;a<NS;a++)for(let b=0;b<NR;b++){const ta=t0+(t1-t0)*a/NS,tb=t0+(t1-t0)*(a+1)/NS,ra=r0+(r1-r0)*b/NR,rb=r0+(r1-r0)*(b+1)/NR,c=rgb(col[a%2]),n=FG.P.length/3;
        for(const [r,tt] of [[ra,ta],[ra,tb],[rb,ta],[rb,tb]]){const [x,z]=at(r,tt);FG.P.push(x,floorMeshY(x,z)+0.25,z);FG.C.push(...c);}FG.I.push(n,n+1,n+2,n+1,n+3,n+2);}
      for(let a=0;a<=4;a++)for(let b=0;b<=3;b++){const [x,z]=at(r0+(r1-r0)*b/3,t0+(t1-t0)*a/4);mark(x,z,9);}}
    // the hedgerow between the inner and middle fields
    for(let t=FARM.t0;t<FARM.t1;t+=0.012){const [x,z]=at(0.842,t);if(Math.hypot(x-yx,z-yz)>60)FARMTREES.push([x,z,5+((t*1000)%3)]);}
    // the lane from the ring, and the yard
    {const pts=[];for(let k=0;k<=8;k++){const [x,z]=at(RING_R+(FARM.yr-0.03-RING_R)*k/8,FARM.yt);pts.push([x,z]);}street(pts,7);CULS.push(pts[8]);}        // it ends in the yard
    {const y=floorY(yx,yz);CK.add('b',G.cyl,0x9a8a6a,yx,y+0.1,yz,{sx:40,sy:0.2,sz:40});mark(yx,yz,44);
      const ang=FARM.yt+Math.PI,ux=Math.cos(FARM.yt),uz=Math.sin(FARM.yt),vx=-uz,vz=ux,P=(a,b)=>[yx+ux*a+vx*b,yz+uz*a+vz*b];
      {const [x,z]=P(6,-18);civic('farmhouse',x,z,14,10,6.5,0xe8e0d0,'gable',{rc:0x3a3a3c});}
      {const [x,z]=P(4,16);civic('barn',x,z,18,28,9,0xa83a2a,'gable',{rc:0x4a3a32});}
      for(let k=0;k<2;k++){const [x,z]=P(18,4+k*8),yy=floorY(x,z);CK.add('b',G.cyl,0xd8d8d0,x,yy+9,z,{sx:3.2,sy:18,sz:3.2});CK.add('b',G.cone,0x8a8c90,x,yy+19.4,z,{sx:3.4,sy:2.8,sz:3.4});}
      {const [x,z]=P(-14,2);CK.add('b',G.box,0x7a7c80,x,floorY(x,z)+2.6,z,{sx:12,sy:5.2,sz:18});}
      places.push({key:'farmyard',x:yx,y,z:yz,h:4});}}
  // ---- Main Street: shops two and three storeys, joined, awnings over the walk ----
  // where a street crosses Main Street, [x, width]: no shop on it
  const CROSS=[];for(const st of streets)if(st.w<20)for(const [x,z] of st.pts)if(Math.abs(z+60)<0.5&&Math.abs(x)<900){CROSS.push([x,st.w]);break;}
  const SH=[],SHOPC=[0xb85a3a,0x8a6a4a,0xd8c8a8,0x5a6a7a,0x9a4a3a,0xc8a870,0x6a7a5a,0xe0d8c8,0x7a4a5a];
  for(const s of [-1,1]){let x=-740;while(x<320){const w=12+R()*10,d=16+R()*6,h=7+Math.floor(R()*3)*3.4,cx=x+w/2,cz=-60+s*(12.5+d/2);
      if(free(cx,cz,3)&&!CROSS.some(c=>Math.abs(c[0]-cx)<w/2+c[1]/2+3.5)&&!(cx>-240&&cx<-160&&s<0)){SH.push([cx,cz,w,d,h,SHOPC[Math.floor(R()*SHOPC.length)],s>0?Math.PI:0]);mark(cx,cz,Math.max(w,d)/2);
        CK.add('b',G.box,[0x2a6a4a,0xa83a32,0x2a4a7a,0xc8a03a,0x5a3a6a][Math.floor(R()*5)],cx,floorY(cx,cz)+3.4,-60+s*13.4,{sx:w-1.2,sy:0.25,sz:2.6,rx:s*0.25});}
      x+=w;}}

  // ---- the houses, on the grid streets and round the ring; the blocks of flats near Main Street ----
  const HOUSEC=[0xc8b89a,0x9aa48a,0x8a9aa8,0xe6e2d8,0xa85a48,0x8a6a52,0xd8c49a,0x6a7a6a,0xb8b0a0],ROOFC=[0x3a3a3c,0x2a2c2e,0x5a4a3c,0x3a4a3e,0x6a3a32,0x4a4e52];
  const H=[];
  const lot=(x,z,ry,big)=>{if(rho(x,z)>0.79||!okLand(x,z))return;const sub=rho(x,z)>0.55||!inRect(x,z),w=(big||sub?12:9)+R()*(sub?6:5),d=(sub?9.5:8)+R()*4;
    const flats=Math.abs(z-TC.z)<130&&Math.abs(x-TC.x)<330&&R()<0.55;if(!free(x,z,Math.max(flats?w*1.8:w,flats?d*1.4:d)/2+1))return;const h=flats?9.5+Math.floor(R()*2)*3.2:(R()<0.45?6.4:3.6);
    H.push([x,z,flats?w*1.8:w,flats?d*1.4:d,h,HOUSEC[Math.floor(R()*HOUSEC.length)],ry,flats?0:2.4+R()*1.6,ROOFC[Math.floor(R()*ROOFC.length)]]);mark(x,z,Math.max(w,d)/2+(flats?6:3));};
  for(const st of streets)if(st.w<=12&&st.pts.length>2){for(let i=0;i<st.pts.length-1;i++){const [ax,az]=st.pts[i],[bx,bz]=st.pts[i+1],L=Math.hypot(bx-ax,bz-az),ux=(bx-ax)/L,uz=(bz-az)/L;
      for(let s=0;s<L;s+=7){if(R()<0.4)continue;for(const side of [-1,1]){const off=st.w/2+14+R()*3,x=ax+ux*s-uz*side*off,z=az+uz*s+ux*side*off;lot(x,z,-Math.atan2(uz,ux)+(side>0?Math.PI:0),st.w===11);}}}}        // each turned so its local +z, its front, faces the street
  // round each turning circle, five houses facing it
  for(const [cx,cz] of CULS)for(let k=0;k<5;k++){const a=k/5*Math.PI*2+0.4,x=cx+Math.cos(a)*24,z=cz+Math.sin(a)*24;lot(x,z,-Math.atan2(-Math.cos(a),-Math.sin(a))+Math.PI,false);}
  // ---- instanced: bodies with windows that light up at night, and roofs ----
  // brick houses and flats: the same test the wall shader makes on the house's seed, (index × 0.618) mod 1
  const BRICKC=[0x8a4a36,0x7a3e30,0x9a5a40,0x6e4a3a,0xa06a50];
  H.forEach((r,i)=>{const sd=(i*0.618)%1,b=r[7]>0?(sd*5.13)%1>0.62:(sd*3.7)%1>0.5;if(b)r[5]=BRICKC[Math.floor(((sd*41.7)%1)*BRICKC.length)];});
  const box=new THREE.BoxGeometry(1,1,1);
  // the walls, in the shader: a concrete footing, lap siding on houses and floor bands on flats, corner boards, windows
  // in white frames (lit at night, a share of them by U.lit), a front door with its porch light on local +z; on shops a
  // glazed front on the ground floor, lit while they are open (U.shop), and the sign band over it
  const winMat=(base,shop)=>{const m=reg(weather(base,{snow:0,wet:0.6}));const ob=m.onBeforeCompile;m.onBeforeCompile=s=>{ob(s);s.uniforms.uLit=U.lit;s.uniforms.uShop=U.shop;
      s.vertexShader='attribute vec4 aInfo;varying vec3 vLoc;varying vec3 vLn;varying vec4 vInfo;\n'+s.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\nvLoc=position;vLn=normal;vInfo=aInfo;');
      s.fragmentShader='uniform float uLit,uShop;varying vec3 vLoc;varying vec3 vLn;varying vec4 vInfo;\n'+s.fragmentShader.replace('#include <emissivemap_fragment>',`#include <emissivemap_fragment>
        if(abs(vLn.y)<0.5){bool sx=abs(vLn.x)>0.5,front=vLn.z>0.5;const float SHOP=${shop?'1.0':'0.0'};
          float u=sx?vLoc.z*vInfo.z:vLoc.x*vInfo.x,fw=sx?vInfo.z:vInfo.x,v=(vLoc.y+0.5)*vInfo.y,HH=vInfo.y,tall=step(8.0,HH)*(1.0-SHOP),seed=vInfo.w;
          float aa=max(fwidth(u),fwidth(v)),near=1.0-smoothstep(0.03,0.1,aa);vec3 base=diffuseColor.rgb;
          // the cladding: brick (running bond, each brick its own shade), lap siding with its shadow lines, or render
          float brick=SHOP>0.5?step(4.3,v)*step(0.4,fract(seed*2.9)):(tall>0.5?step(0.5,fract(seed*3.7)):step(0.62,fract(seed*5.13)));
          if(brick>0.5){float row=floor(v/0.077),bu=u/0.225+0.5*mod(row,2.0),bh=fract(sin(dot(vec2(row,floor(bu))+seed*31.0,vec2(12.9898,78.233)))*43758.5453);
            base*=0.88+0.22*bh*near;base=mix(base,vec3(0.7,0.68,0.63),max(step(fract(v/0.077),0.14),step(fract(bu),0.05))*0.75*near);}
          else if(tall<0.5&&SHOP<0.5){float lap=fract(v/0.2);base*=1.0-0.16*smoothstep(0.7,1.0,lap)*near;base*=1.0+0.05*(1.0-lap)*near;
            base=mix(base,vec3(0.92,0.91,0.87),step(fw*0.5-0.16,abs(u)));}
          else base*=1.0-0.12*step(0.9,fract(v/3.2+0.05))*step(3.0,v)*near;
          base=mix(base,vec3(0.5,0.49,0.46),step(v,0.5));                                   // the footing
          // the windows: one to a bay, each on its floor at sill height; a frame, a sill, glazing bars, glass with the sky
          // in its upper half; shutters on some houses; on a house's sides only every other bay
          float fh=tall>0.5?3.2:(HH>5.0?3.1:3.4),lo=SHOP>0.5?4.4:0.5;
          float fl=floor((v-lo)/fh),dv=(v-lo)-fl*fh-(tall>0.5?0.85:0.95);
          float nb=max(1.0,floor(fw/(tall>0.5?3.0:2.9))),bw=fw/nb,bi=floor((u+fw*0.5)/bw),du=u+fw*0.5-(bi+0.5)*bw;
          float ww=tall>0.5?0.7:(SHOP>0.5?0.62:0.52),wh=tall>0.5?1.6:1.35;
          float rows=step(lo,v)*step(v,HH-0.55)*step(0.0,fl)*(sx&&tall<0.5&&SHOP<0.5?step(0.5,mod(bi+floor(seed*7.0),2.0)):1.0);
          float win=step(abs(du),ww)*step(0.0,dv)*step(dv,wh)*rows;
          float frm=step(abs(du),ww+0.09)*step(-0.09,dv)*step(dv,wh+0.1)*rows-win;
          float sil=step(abs(du),ww+0.17)*step(-0.2,dv)*step(dv,-0.09)*rows;
          float shut=(tall<0.5&&SHOP<0.5&&fract(seed*3.3)>0.45&&brick<0.5)?step(ww+0.12,abs(du))*step(abs(du),ww+0.52)*step(0.0,dv)*step(dv,wh)*rows:0.0;
          float mun=win*max(step(abs(du),0.03),step(abs(dv-wh*0.55),0.03))*near;
          // the front door (houses: off to one side, flats: in the middle), and no window where it is
          float d0=(vInfo.w-0.5)*fw*0.45,dz=front&&SHOP<0.5?(tall>0.5?step(abs(u),1.9):step(abs(u-d0),1.5))*step(v,3.0):0.0;
          win*=1.0-dz;frm*=1.0-dz;sil*=1.0-dz;shut*=1.0-dz;mun*=1.0-dz;
          float h=fract(sin(dot(vec2(bi,fl)+seed*13.0,vec2(12.9898,78.233))+(vLn.x+vLn.z*2.0)*7.0)*43758.5453);
          vec3 glass=mix(vec3(0.16,0.19,0.22),vec3(0.5,0.58,0.66),smoothstep(0.2,1.0,dv/wh))*(0.85+0.25*h);
          glass=mix(glass,vec3(0.78,0.74,0.64)*0.55,step(h,0.35)*step(dv,wh*0.3));            // a blind half down
          vec3 em=win*(1.0-mun)*step(h,uLit)*vec3(1.0,0.72,0.42)*(0.7+0.5*h);
          vec3 sc=fract(seed*17.0)>0.5?vec3(0.13,0.22,0.15):(fract(seed*17.0)>0.25?vec3(0.1,0.11,0.13):vec3(0.32,0.12,0.1));
          base=mix(base,sc*(0.85+0.15*step(0.5,fract(dv/0.11))),shut);
          ${shop?`if(front){float g=step(0.35,v)*step(v,3.3)*step(abs(u),fw*0.5-0.5),mul=step(0.92,fract(u/2.4))*g,sgn=step(3.75,v)*step(v,4.3)*step(abs(u),fw*0.5-0.3);
            base=mix(base,vec3(0.1,0.12,0.13),g);base=mix(base,vec3(0.2,0.2,0.2),mul);base=mix(base,fract(vInfo.w*7.3)>0.5?vec3(0.12,0.16,0.3):vec3(0.35,0.08,0.06),sgn);
            em+=g*(1.0-mul)*uShop*vec3(1.0,0.82,0.55)*(0.7+0.4*h);em+=sgn*uShop*vec3(0.9,0.8,0.6)*0.35;}`
          :`if(front){float door=tall>0.5?step(abs(u),1.0)*step(0.5,v)*step(v,2.8):step(abs(u-d0),0.48)*step(0.5,v)*step(v,2.6);
            float dfr=tall>0.5?step(abs(u),1.15)*step(0.5,v)*step(v,2.95)-door:step(abs(u-d0),0.6)*step(0.5,v)*step(v,2.72)-door;
            vec3 dc=tall>0.5?mix(vec3(0.16,0.19,0.22),vec3(0.45,0.52,0.58),step(0.5,fract(u)))*0.9:(fract(vInfo.w*11.0)>0.6?vec3(0.45,0.1,0.08):fract(vInfo.w*11.0)>0.3?vec3(0.12,0.2,0.32):vec3(0.32,0.22,0.14));
            dc*=1.0-0.15*step(0.9,fract((v-0.5)/0.7))*near*(1.0-tall);
            base=mix(base,vec3(0.9,0.89,0.85),dfr);base=mix(base,dc,door);
            float pl=tall>0.5?step(abs(u),1.0)*step(abs(v-3.1),0.08):step(abs(u-d0-0.85),0.1)*step(abs(v-2.2),0.12);em+=pl*step(0.12,uLit)*vec3(1.0,0.8,0.5)*1.4;
            em+=door*tall*uLit*vec3(1.0,0.85,0.6)*0.8;}`}
          base=mix(base,vec3(0.9,0.89,0.86),max(frm,sil));base=mix(base,glass,win);base=mix(base,vec3(0.9,0.89,0.86),mun);
          diffuseColor.rgb=base;totalEmissiveRadiance+=em;}`);};
    m.customProgramCacheKey=()=>'paradise-win2-'+(shop?1:0);return m;};
  const inst=(geo,mat,rows,key,f)=>{const m=new THREE.InstancedMesh(geo,mat,rows.length),q=new THREE.Quaternion(),e=new THREE.Euler(),c=new THREE.Color(),m4=new THREE.Matrix4(),info=new Float32Array(rows.length*4);
    rows.forEach((r,i)=>{const t=f(r,i);e.set(0,t.ry||0,0);q.setFromEuler(e);m4.compose(new THREE.Vector3(t.x,t.y,t.z),q,new THREE.Vector3(t.sx,t.sy,t.sz));m.setMatrixAt(i,m4);m.setColorAt(i,c.set(t.c));info.set([t.sx,t.sy,t.sz,(i*0.618)%1],i*4);});
    geo.setAttribute('aInfo',new THREE.InstancedBufferAttribute(info,4));m.userData.info=card(key);pick.push(m);root.add(m);return m;};
  inst(box.clone(),winMat(new THREE.MeshLambertMaterial()),H,'houses',r=>({x:r[0],y:floorY(r[0],r[1])+r[4]/2,z:r[1],sx:r[2],sy:r[4],sz:r[3],ry:r[6],c:r[5]}));
  inst(box.clone(),winMat(new THREE.MeshLambertMaterial(),1),SH,'shops',r=>({x:r[0],y:floorY(r[0],r[1])+r[4]/2,z:r[1],sx:r[2],sy:r[4],sz:r[3],ry:r[6],c:r[5]}));
  {const g=new THREE.BufferGeometry(),P=[-0.5,0,-0.5, 0.5,0,-0.5, 0.5,1,0, -0.5,1,0, -0.5,0,0.5, 0.5,0,0.5],I=[0,3,1,1,3,2, 4,5,2,4,2,3, 0,1,4,1,5,4];        // the slopes and the soffit: the gable ends are walls (below)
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
    // a gable end: the triangle under the roof's end, in the wall's colour (both faces)
    const GAB=(()=>{const g=new THREE.BufferGeometry(),P=[];for(const x of [-0.5,0.5]){const t=[[x,0,-0.5],[x,0,0.5],[x,1,0]];P.push(...t[0],...t[1],...t[2],...t[0],...t[2],...t[1]);}
      g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.computeVertexNormals();return g;})();
    const RPR=(()=>{const g=new THREE.BufferGeometry(),P=[-0.5,0,-0.5, 0.5,0,-0.5, 0.5,1,0, -0.5,1,0, -0.5,0,0.5, 0.5,0,0.5],I=[0,3,1,1,3,2, 4,5,2,4,2,3, 0,4,3, 1,2,5];
      g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setIndex(I);const ng=g.toNonIndexed();ng.computeVertexNormals();return ng;})();
    const at=(r,key,geo,col,lx,y,lz,o)=>{const [x,z]=loc(r,lx,lz);XK.add(key,geo,col,x,y,z,Object.assign({ry:r[6]},o));};
    // the streets, to keep a garage off them
    const RG=new Map(),RC=30;for(const st of streets)for(let i=0;i<st.pts.length-1;i++){const [ax,az]=st.pts[i],[bx,bz]=st.pts[i+1];
      for(let gi=Math.floor((Math.min(ax,bx)-10)/RC);gi<=Math.floor((Math.max(ax,bx)+10)/RC);gi++)for(let gj=Math.floor((Math.min(az,bz)-10)/RC);gj<=Math.floor((Math.max(az,bz)+10)/RC);gj++){const kk=gi+','+gj;if(!RG.has(kk))RG.set(kk,[]);RG.get(kk).push([ax,az,bx,bz,st.w]);}}
    const roadD=(x,z)=>{let b=1e9;for(const [ax,az,bx,bz,w] of RG.get(Math.floor(x/RC)+','+Math.floor(z/RC))||[]){const dx=bx-ax,dz=bz-az,l2=dx*dx+dz*dz||1,t=Math.max(0,Math.min(1,((x-ax)*dx+(z-az)*dz)/l2));b=Math.min(b,Math.hypot(ax+dx*t-x,az+dz*t-z)-w/2-2.5);}return b;};
    const HG=new Map(),HC=40;H.forEach((r,i)=>{const kk=Math.floor(r[0]/HC)+','+Math.floor(r[1]/HC);if(!HG.has(kk))HG.set(kk,[]);HG.get(kk).push(i);});
    const GAR=[];
    const clear=(x,z,rad,self)=>{for(let a=-1;a<=1;a++)for(let b=-1;b<=1;b++)for(const i of HG.get((Math.floor(x/HC)+a)+','+(Math.floor(z/HC)+b))||[]){if(i===self)continue;const o=H[i];if(Math.hypot(o[0]-x,o[1]-z)<rad+Math.max(o[2],o[3])/2+1)return false;}
      for(const g of GAR)if(Math.hypot(g[0]-x,g[1]-z)<rad*2)return false;return roadD(x,z)>rad;};
    H.forEach((r,hi)=>{const [w,d,h,y]=[r[2],r[3],r[4],floorY(r[0],r[1])],k=(r[0]*7.13+r[1]*3.7)%1,q=Math.abs(k),sd=(hi*0.618)%1;
      if(r[7]>0){
        // the gable ends, and the boards round the roof: fascia along the eaves, a rake up each verge
        at(r,'x',GAB,r[5],0,y+h,0,{sx:w,sy:r[7],sz:d});
        const ez=d/2+0.6,ang=Math.atan2(r[7],ez),rl=Math.hypot(r[7],ez);
        for(const sg of [-1,1]){at(r,'x',G.box,0xeeece6,0,y+h-0.12,sg*ez,{sx:w+1.05,sy:0.24,sz:0.08});
          for(const ex of [-1,1])at(r,'x',G.box,0xeeece6,ex*(w/2+0.52),y+h+r[7]/2-0.08,sg*ez/2,{sx:0.08,sy:0.24,sz:rl+0.1,rx:sg*ang});}
        // an attached garage in the suburbs: its door to the front, a low roof, the drive to it
        let gx=null;if(rho(r[0],r[1])>0.5&&h<6&&(sd*7.7)%1<0.65){const sg=(sd*3.1)%1<0.5?-1:1,lx=sg*(w/2+3.3),lz=d/2-3.6,[cx,cz]=loc(r,lx,lz);
          if(clear(cx,cz,4.2,hi)){gx=lx;GAR.push([cx,cz]);mark(cx,cz,4.5);
            at(r,'x',G.box,r[5],lx,y+1.5,lz,{sx:6.4,sy:3,sz:7});at(r,'x',RPR,r[8],lx,y+3,lz,{sx:7,sy:1.3,sz:7.8});
            at(r,'x',G.box,0xe6e2da,lx,y+1.15,lz+3.52,{sx:5,sy:2.3,sz:0.06});for(let k2=1;k2<4;k2++)at(r,'x',G.box,0xb8b4ac,lx,y+k2*0.575,lz+3.56,{sx:5,sy:0.04,sz:0.03});
            at(r,'x',G.box,0xeeece6,lx,y+2.36,lz+3.53,{sx:5.3,sy:0.12,sz:0.08});}}
        const d0=(sd-0.5)*w*0.45,pw=Math.min(w*0.55,5.5),pc=Math.abs(d0)+pw/2>w/2-0.3?-Math.sign(d0)*0.5:0;
        put(r,0x8a8680,d0+pc,y,d/2+1.1,pw,0.45,2.2);                                              // the porch's deck
        put(r,0xe8e6e0,d0+pc-pw/2+0.2,y+0.45,d/2+2.0,0.18,2.3,0.18);put(r,0xe8e6e0,d0+pc+pw/2-0.2,y+0.45,d/2+2.0,0.18,2.3,0.18);
        put(r,r[8],d0+pc,y+2.75,d/2+1.15,pw+0.4,0.2,2.5);                                         // its roof
        put(r,q>0.5?0x8a5a48:0x7a7874,w*0.28,y+h,-d*0.12,0.9,r[7]*0.85+1.3,0.9);                    // the chimney
        if(gx!==null)put(r,0x8a8884,gx,y+0.05,d/2+6,5.4,0.12,12,'d');else put(r,0x8a8884,-w/2+1.8,y+0.05,d/2+7,3,0.12,12,'d');}      // the drive, out to the street (to the garage door if there is one)
      else{put(r,0x8a8680,0,y+h,-d/2+0.15,w,0.9,0.3);put(r,0x8a8680,0,y+h,d/2-0.15,w,0.9,0.3);put(r,0x8a8680,-w/2+0.15,y+h,0,0.3,0.9,d);put(r,0x8a8680,w/2-0.15,y+h,0,0.3,0.9,d);
        put(r,0xa8a49c,w*0.2,y+h,-d*0.15,4,2.6,4);put(r,0x7a7e82,-w*0.22,y+h,d*0.1,3,1.2,2);put(r,0x7a7e82,-w*0.22+3.6,y+h,d*0.1,2,1.0,2);
        put(r,0x5a5a5a,0,y+0.45,d/2+0.9,3,0.15,1.8);put(r,0x5a5a5a,0,y+3,d/2+0.9,3.4,0.2,2);
        // balconies on the front, every other bay from the first floor up: a slab and a railing
        {const nb=Math.max(1,Math.floor(w/3)),bw=w/nb;for(let fl=1;0.5+fl*3.2<h-1;fl++)for(let bi=0;bi<nb;bi++){if((bi+fl)%2)continue;const lx=-w/2+(bi+0.5)*bw,yy=y+0.5+fl*3.2-0.15;
          put(r,0xa8a49c,lx,yy,d/2+0.6,bw*0.8,0.15,1.2);put(r,0x5a6a72,lx,yy+0.15,d/2+1.17,bw*0.8,1.0,0.05);put(r,0xd8d6d0,lx,yy+1.15,d/2+1.17,bw*0.8,0.06,0.08);}}}});
    for(const r of SH){const y=floorY(r[0],r[1]);put(r,0xd8d2c4,0,y+r[4]-0.2,r[3]/2+0.25,r[2],0.6,0.5);put(r,0x6a6a66,0,y+r[4],0,r[2]-0.4,0.5,r[3]-0.4);}
    const xb=XK.build(),xm=reg(weather(new THREE.MeshLambertMaterial({vertexColors:true}),{snow:1,wet:0.8}));
    out.garages=GAR.length;
    for(const k of ['x','d']){const m=new THREE.Mesh(xb[k],xm);m.userData.info=card('houses');pick.push(m);root.add(m);}}
  out.counts={garages:out.garages,houses:H.filter(r=>r[7]>0).length,flats:H.filter(r=>!r[7]).length,shops:SH.length};
  // the plan's audit: no building on a carriageway, and no street that ends in nothing (each end on another street, on
  // the ring road or on a turning circle); the probe reports both, and both should read 0
  {const SEG=new Map(),C=40,key=(i,j)=>i+','+j;
    streets.forEach((st,si)=>{for(let i=0;i<st.pts.length-1;i++){const [ax,az]=st.pts[i],[bx,bz]=st.pts[i+1];
      for(let gi=Math.floor((Math.min(ax,bx)-12)/C);gi<=Math.floor((Math.max(ax,bx)+12)/C);gi++)for(let gj=Math.floor((Math.min(az,bz)-12)/C);gj<=Math.floor((Math.max(az,bz)+12)/C);gj++){const k=key(gi,gj);if(!SEG.has(k))SEG.set(k,[]);SEG.get(k).push([ax,az,bx,bz,st.w,si]);}}});
    const dseg=(x,z,f)=>{const L=SEG.get(key(Math.floor(x/C),Math.floor(z/C)))||[];let best=1e9;for(const [ax,az,bx,bz,w,si] of L){if(f&&!f(si,w))continue;const dx=bx-ax,dz=bz-az,l2=dx*dx+dz*dz||1,t=Math.max(0,Math.min(1,((x-ax)*dx+(z-az)*dz)/l2)),d=Math.hypot(ax+dx*t-x,az+dz*t-z)-w/2;if(d<best)best=d;}return best;};
    const onRoad=(x,z,w,d,ry)=>{const c=Math.cos(ry),sn=Math.sin(ry);for(const [u,v] of [[0,0],[-0.45,-0.45],[0.45,-0.45],[-0.45,0.45],[0.45,0.45]]){const lx=u*w,lz=v*d;if(dseg(x+lx*c+lz*sn,z-lx*sn+lz*c)<0)return true;}return false;};
    const bad=[];for(const h of H)if(onRoad(h[0],h[1],h[2],h[3],h[6]))bad.push(['house',h[0],h[1]]);for(const h of SH)if(onRoad(h[0],h[1],h[2],h[3],h[6]))bad.push(['shop',h[0],h[1]]);
    for(const c of CIV)if(onRoad(c[0],c[1],c[2],c[3],c[4]))bad.push([c[5],c[0],c[1]]);
    const ends=[];streets.forEach((st,si)=>{for(const e of [st.pts[0],st.pts[st.pts.length-1]]){const [x,z]=e;if(CULS.some(([cx,cz])=>Math.hypot(cx-x,cz-z)<1)||Math.abs(x)>980||rho(x,z)>0.98)continue;
      if(dseg(x,z,(sj)=>sj!==si)>1)ends.push([x,z,st.w]);}});
    out.counts.onRoad=bad.length;out.counts.deadEnds=ends.length;out.audit={bad:bad.slice(0,20),ends:ends.slice(0,20)};}

  // ---- the lake, the creek, the falls ----
  {const g=new THREE.CircleGeometry(1,72);g.rotateX(-Math.PI/2);const wm=reg(new THREE.MeshPhongMaterial({color:0x2a4a5a,specular:0x99aabb,shininess:60,transparent:true,opacity:0.88}));out.waterMat=wm;
    const lake=new THREE.Mesh(g,wm);lake.scale.set(LAKE.a*1.08,1,LAKE.b*1.08);lake.position.set(LAKE.x,LAKE.y,LAKE.z);lake.userData.info=card('lake');pick.push(lake);root.add(lake);
    for(const [px,pz,pr] of PONDS){const pk=PARKS.find(q=>q.x===px&&q.z===pz),o=new THREE.Mesh(g,wm);o.scale.set(pr,1,pr);o.position.set(px,(pk?pk.top:floorY(px,pz))+0.2,pz);o.userData.info=card('pond');pick.push(o);root.add(o);}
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
  for(const st of streets)if(st.w>=7.5&&st.w<=20)for(let i=0;i<st.pts.length-1;i+=2){const [x,z]=st.pts[i],[x2,z2]=st.pts[i+1],L=Math.hypot(x2-x,z2-z)||1;for(const s of [-1,1]){const o=st.w/2+4.5,xx=x-(z2-z)/L*s*o,zz=z+(x2-x)/L*s*o;if(free(xx,zz,1.5)&&okLand(xx,zz)){T3.push([xx,zz,7+R()*4]);mark(xx,zz,1.5);}}}
  for(const t of PARKTREES)if(okLand(t[0],t[1]))T3.push(t);for(const t of FARMTREES)T3.push(t);
  for(const h of H){if(R()<0.55)continue;const b=h[3]/2+6+R()*4,xx=h[0]-Math.sin(h[6])*b+(R()-0.5)*6,zz=h[1]-Math.cos(h[6])*b;if(free(xx,zz,2)&&okLand(xx,zz)&&rho(xx,zz)<0.78){T3.push([xx,zz,6+R()*4]);mark(xx,zz,2);}}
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
    // where the lamps' light falls, for every lit material in the town (paradise.js weather()): a map over the town,
    // a soft disc under each street lamp and a smaller one at each front door, 1.3 m a pixel
    {const NW=2048,NH=Math.round(2048*900/1300),c=document.createElement('canvas');c.width=NW;c.height=NH;const g=c.getContext('2d');g.fillStyle='#000';g.fillRect(0,0,NW,NH);g.globalCompositeOperation='lighter';
      const disc=(x,z,r,a)=>{const px=(x+1300)/2600*NW,pz=(z+900)/1800*NH,pr=r/2600*NW,gr=g.createRadialGradient(px,pz,0,px,pz,pr);gr.addColorStop(0,'rgba(255,255,255,'+a+')');gr.addColorStop(0.45,'rgba(255,255,255,'+(a*0.45)+')');gr.addColorStop(1,'rgba(255,255,255,0)');g.fillStyle=gr;g.fillRect(px-pr,pz-pr,pr*2,pr*2);};
      for(const p of LP)disc(p[0]+p[3]*2.6,p[2]+p[4]*2.6,24,0.75);
      for(const h of H)if(h[7]>0)disc(h[0]+Math.sin(h[6])*(h[3]/2+1.5),h[1]+Math.cos(h[6])*(h[3]/2+1.5),7,0.35);
      for(const h of SH)disc(h[0],h[1]+(h[6]?-1:1)*(h[3]/2+3),12,0.5);
      const t=new THREE.CanvasTexture(c);t.wrapS=t.wrapT=THREE.ClampToEdgeWrapping;t.minFilter=THREE.LinearFilter;t.generateMipmaps=false;U.lampT.value=t;}
    out.poolTex=pool;out.tickLamps=n=>{U.lampOn.value=n;lm.opacity=n;pm.opacity=0.95*n;hm.color.setRGB(0.38+0.62*n,0.35+0.5*n,0.31+0.25*n);};out.lampMat=lm;out.lamps=LP.length;}
  const glowM=reg(new THREE.MeshBasicMaterial({vertexColors:true}));out.glowM=glowM;
  {const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(FG.P,3));g.setAttribute('color',new THREE.Float32BufferAttribute(FG.C,3));g.setIndex(FG.I);g.computeVertexNormals();
    const m=new THREE.Mesh(g,reg(weather(new THREE.MeshLambertMaterial({vertexColors:true}),{snow:1,wet:0.6})));m.userData.info=card('fields');pick.push(m);root.add(m);}
  {const m=new THREE.Mesh(CK.build().b,reg(weather(new THREE.MeshLambertMaterial({vertexColors:true}),{snow:1,wet:0.6})));m.userData.info=card('civic');pick.push(m);root.add(m);
    root.add(new THREE.Mesh(glowK.build().g,glowM));}
  {const rm=reg(weather(new THREE.MeshLambertMaterial({vertexColors:true}),{snow:0.7,wet:1.6}));
    for(const k of ['walk','road','paint']){const L=SW[k],g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(L.P,3));g.setAttribute('color',new THREE.Float32BufferAttribute(L.C,3));
      g.setIndex(L.I);g.computeVertexNormals();const m=new THREE.Mesh(g,rm);m.userData.info=card('streets');pick.push(m);root.add(m);}}
  out.streets=streets;
  {const KC=kit();KC.add('c',G.box,0xffffff,0,0.75,0,{sx:4.4,sy:1,sz:1.9});KC.add('c',G.box,0xffffff,-0.2,1.55,0,{sx:2.4,sy:0.75,sz:1.7});
    const cars=[],paths=streets.filter(s=>s.pts.length>12&&s.w>=8),NC=160,CARC=[0xd8d8d8,0x2a2c30,0x8a1a1a,0x2a4a7a,0x6a6a6a,0xc8c0a8,0x1a4a3a,0xf0f0ea];
    const m=new THREE.InstancedMesh(KC.build().c,reg(new THREE.MeshLambertMaterial()),NC),c=new THREE.Color();m.frustumCulled=false;
    for(let i=0;i<NC;i++){const p=paths[Math.floor(R()*paths.length)];let L=0;const cum=[0];for(let k=1;k<p.pts.length;k++){L+=Math.hypot(p.pts[k][0]-p.pts[k-1][0],p.pts[k][1]-p.pts[k-1][1]);cum.push(L);}
      cars.push({p,cum,L,s:R()*L,v:(6+R()*7)*(R()<0.5?1:-1),lane:p.w/4});m.setColorAt(i,c.set(CARC[i%CARC.length]));}
    m.userData.info=card('cars');pick.push(m);root.add(m);
    const LG=new THREE.BufferGeometry(),LPp=new Float32Array(NC*6),LC=new Float32Array(NC*6);for(let i=0;i<NC;i++){LC.set([1,0.95,0.8,0.9,0.1,0.05],i*6);}
    LG.setAttribute('position',new THREE.BufferAttribute(LPp,3));LG.setAttribute('color',new THREE.BufferAttribute(LC,3));
    const lmat=reg(new THREE.PointsMaterial({map:soft,size:3.2,vertexColors:true,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending}));const lp=new THREE.Points(LG,lmat);lp.frustumCulled=false;lp.userData.noWire=true;root.add(lp);
    const m4=new THREE.Matrix4(),q=new THREE.Quaternion(),e=new THREE.Euler(),pos=new THREE.Vector3(),one=new THREE.Vector3(1,1,1);
    const trac=new THREE.Group();{const KT=kit();KT.add('t',G.box,0x2a8a3a,0,1.2,0,{sx:3.2,sy:1.4,sz:1.8});KT.add('t',G.box,0x2a8a3a,-0.6,2.4,0,{sx:1.4,sy:1.4,sz:1.4});
      for(const [dx,r] of [[-1,0.9],[1.2,0.55]])for(const s of [-1,1])KT.add('t',G.cyl,0x1a1a1a,dx,r,s*1.05,{sx:r,sy:0.4,sz:r,rx:Math.PI/2});trac.add(new THREE.Mesh(KT.build().t,reg(new THREE.MeshLambertMaterial({vertexColors:true}))));}
    trac.userData.info=card('tractor');pick.push(trac);root.add(trac);let tracT=0;
    out.tickCars=(dt,night)=>{lmat.opacity=0.15+0.85*night;tracT+=dt;{const f=0.5-0.5*Math.cos(tracT*0.02),lane=Math.floor(tracT*0.01)%3,t=FARM.t0+0.06+(FARM.t1-FARM.t0-0.12)*f,r=0.81+0.012*lane,x=A*r*Math.cos(t),z=B*r*Math.sin(t);
      trac.position.set(x,floorMeshY(x,z),z);trac.rotation.y=-Math.atan2(B*Math.cos(t),-A*Math.sin(t))+(Math.sin(tracT*0.02)>0?0:Math.PI);}cars.forEach((k,i)=>{k.s+=k.v*dt;if(k.s>k.L){k.s=k.L;k.v=-k.v;}if(k.s<0){k.s=0;k.v=-k.v;}
        let j=1;while(j<k.cum.length-1&&k.cum[j]<k.s)j++;const a=k.p.pts[j-1],b=k.p.pts[j],f=(k.s-k.cum[j-1])/Math.max(1e-6,k.cum[j]-k.cum[j-1]);
        const dx=b[0]-a[0],dz=b[1]-a[1],L=Math.hypot(dx,dz)||1,sg=Math.sign(k.v),x=a[0]+dx*f-dz/L*k.lane*sg,z=a[1]+dz*f+dx/L*k.lane*sg,y=floorMeshY(x,z)+0.2;
        e.set(0,-Math.atan2(dz*sg,dx*sg),0);q.setFromEuler(e);m4.compose(pos.set(x,y,z),q,one);m.setMatrixAt(i,m4);
        const fx=dx/L*sg,fz=dz/L*sg;LPp.set([x+fx*2.3,y+0.8,z+fz*2.3,x-fx*2.3,y+0.9,z-fz*2.3],i*6);});
      m.instanceMatrix.needsUpdate=true;LG.attributes.position.needsUpdate=true;};}
  out.places=places;out.H=H;out.SH=SH;out.LP=LP;out.soft=soft;out.free=free;out.mark=mark;out.okLand=okLand;
  return out;
}
