// Paradise: the props engine for the five hundred (README, "/paradise", the lists; the rows are in ideas-town.js and
// ideas-works.js). A row is one idea: [name, where, when, motion, parts]; how many the where says.
//   parts: [shape, colour, x, y, z, sx, sy, sz, rx, ry, rz] in the prop's own frame, +z its front, y its foot.
//     shape b box (s full size), c cylinder, k cone, d disc (sx, sz radii, sy height), s sphere (radii; it sits on y).
//     A prefix makes a part a lamp: * always lit, ! lit at night, ~ blinking.
//   where: 'front|back|side|roof:p' (that share of the houses), 'walk|main|ring:step:off' (along the streets, step
//     metres apart, off beyond the kerb), 'corner:p', 'place:key:n:r[:any]' (round a place, out to clear ground unless any), 'spot:n:r' (clear ground in the town),
//     'lake:n:f', 'shore:n', 'hall:key:n:side' (side n, s or m), 'halls:n:side', 'corridor:step:side',
//     'hangar:n', 'apron:n', 'airfield:n', 'valley:n', 'slopes:n', 'summit:n', 'shops:p' (Main Street's fronts).
//   when: tokens all of which must hold (any may be negated with !): win aut sum spr !win night day morn eve dawn rain dry snow wind calm sat sun
//     wkend wkday open (8 to 20).
//   motion: '' still, 'spin:v', 'bob:a', 'sway:a', 'nod:a', 'orbit:r:v', 'shuttle:a:v', 'fly:r:h:v', 'drive:v',
//     'walk:v' (drive and walk follow the streets and the walks; density is then a count).
// Every placement is drawn from a hash of (row, index), never from the order of draws, so a row added or removed
// moves nothing else.
import {indoor} from './indoor.js';
import {LAKE,XP,PORTAL,ZC,HALLS,rho,mountH,ss,hash2} from './shape.js';
import {tools} from './extras.js';

export function props(P,TW,ROWS){
  const T=tools(P,TW),{THREE,reg,card,pick,kit,G,fy,free,mark,streets,path,at}=T,root=new T.THREE.Group();T.root.add(root);
  const SH={b:'box',c:'cyl',k:'cone',d:'disc',s:'sph'},Z0=ZC-64,Z1=ZC-4,F=PORTAL.face,zc=PORTAL.zc;
  const H={};for(const [k,x0,x1,y0,y1] of HALLS)H[k]={x0,x1,y0,y1};
  const hh=(i,s,k=0)=>{let h=Math.imul(i+1,0x9E3779B1)^Math.imul(s+7,0x85EBCA77)^Math.imul(k+3,0xC2B2AE3D);h^=h>>>16;h=Math.imul(h,0x7feb352d);h^=h>>>15;h=Math.imul(h,0x846ca68b);h^=h>>>16;return (h>>>0)/4294967296;};
  const MAIN=streets.find(s=>s.w===20),RING=streets.find(s=>s.w===11&&s.pts.length>150),place=k=>TW.places.find(p=>p.key===k);
  const ew=streets.filter(s=>s.w===12&&s.pts.length>2&&Math.abs(s.pts[0][1]-s.pts[s.pts.length-1][1])<1),ns=streets.filter(s=>s.w===12&&s.pts.length>2&&Math.abs(s.pts[0][0]-s.pts[s.pts.length-1][0])<1);
  const on=(s,x,z)=>s.pts.some(p=>Math.abs(p[0]-x)<6&&Math.abs(p[1]-z)<6);
  const X=[];for(const a of ew)for(const b of ns){const x=b.pts[0][0],z=a.pts[0][1];if(on(a,x,z)&&on(b,x,z))X.push([x,z]);}
  const loc=(r,lx,lz)=>{const c=Math.cos(r[6]),s=Math.sin(r[6]);return [r[0]+lx*c+lz*s,r[1]-lx*s+lz*c];};
  const along=(list,step,off,salt)=>{const o=[];for(const st of list){const p=st.pts;let acc=hh(salt,list.indexOf(st))*step;for(let i=0;i<p.length-1;i++){const [ax,az]=p[i],[bx,bz]=p[i+1],L=Math.hypot(bx-ax,bz-az);if(L<1e-3)continue;
      const ux=(bx-ax)/L,uz=(bz-az)/L;for(;acc<L;acc+=step){const side=(o.length%2)?1:-1,d=st.w/2+off,x=ax+ux*acc-uz*side*d,z=az+uz*acc+ux*side*d;if(rho(x,z)<0.95)o.push([x,fy(x,z),z,Math.atan2(uz*side,-ux*side)]);}acc-=L;}}return o;};
  // where: the placements, [x, y, z, ry]
  const where=(w,salt)=>{const a=w.split(':'),k=a[0],n1=+a[1],o=[];
    if(k==='front'||k==='back'||k==='side'||k==='roof'){TW.H.forEach((r,i)=>{if(!r[7]||hh(i,salt)>=n1)return;const w2=r[2],d=r[3],u=hh(i,salt,1)-0.5,v=hh(i,salt,2);let lx,lz,ry=r[6],y=fy(r[0],r[1]);
        if(k==='front'){lx=u*w2*0.8;lz=d/2+2+v*3;}else if(k==='back'){lx=u*w2*0.8;lz=-d/2-3-v*8;ry+=Math.PI;}else if(k==='side'){lx=(u<0?-1:1)*(w2/2+2.2);lz=(v-0.5)*d*0.6;ry+=u<0?-Math.PI/2:Math.PI/2;}else{lx=u*w2*0.4;lz=(v-0.5)*d*0.3;y+=r[4]+r[7]*0.45;}
        const [x,z]=loc(r,lx,lz);if(k!=='back'||free(x,z,0.5))o.push([x,y,z,ry]);});return o;}
    if(k==='walk')return along(streets.filter(s=>s.pts.length>2&&s!==MAIN),n1,+a[2]||1,salt);
    if(k==='main')return MAIN?along([MAIN],n1,+a[2]||1,salt):o;
    if(k==='ring')return RING?along([RING],n1,+a[2]||1,salt):o;
    if(k==='corner'){X.forEach(([x,z],i)=>{if(hh(i,salt)<n1){const s=hh(i,salt,1)<0.5?-1:1,t=hh(i,salt,2)<0.5?-1:1,px=x+s*9,pz=z+t*9;o.push([px,fy(px,pz),pz,Math.atan2(-s,-t)]);}});return o;}
    if(k==='shops'){TW.SH.filter(r=>Math.abs(r[1]+60)<45).forEach((r,i)=>{if(hh(i,salt)>=n1)return;const s=Math.sign(-60-r[1])||1,x=r[0]+(hh(i,salt,1)-0.5)*r[2]*0.6,z=r[1]+s*(r[3]/2+1.4);o.push([x,fy(x,z),z,s>0?0:Math.PI]);});return o;}
    if(k==='place'){const p=place(a[1]);if(!p)return o;const n=+a[2],R=+a[3];const open=a[1]==='park'||a[1]==='field'||a[4]==='any';for(let i=0;i<n;i++){const ang=hh(i,salt)*6.283;for(let r=R*(0.3+0.7*hh(i,salt,1));r<R+110;r+=2.5){const x=p.x+Math.cos(ang)*r,z=p.z+Math.sin(ang)*r;if(open||(free(x,z,0.8)&&TW.okLand(x,z))){o.push([x,fy(x,z),z,hh(i,salt,2)*6.283]);break;}}}return o;}
    if(k==='spot'){const n=+a[1],R=+a[2];for(let i=0,tries=0;o.length<n&&tries<n*400;tries++,i++){const x=-800+hh(i,salt)*1250,z=-450+hh(i,salt,1)*900;if(rho(x,z)<0.88&&TW.okLand(x,z,1.3)&&free(x,z,R)){mark(x,z,R);o.push([x,fy(x,z),z,hh(i,salt,2)*6.283]);}}return o;}
    if(k==='lake'||k==='shore'){const n=+a[1],f=+a[2]||0.8;for(let i=0;i<n;i++){const ang=hh(i,salt)*6.283,r=k==='lake'?f*Math.sqrt(hh(i,salt,1)):1.06+0.06*hh(i,salt,1),x=LAKE.x+Math.cos(ang)*LAKE.a*r,z=LAKE.z+Math.sin(ang)*LAKE.b*r;
        o.push([x,k==='lake'?LAKE.y+0.2:fy(x,z),z,k==='shore'?-ang+Math.PI/2:hh(i,salt,2)*6.283]);}return o;}
    if(k==='hall'||k==='halls'){const keys=k==='hall'?[a[1]]:Object.keys(H).filter(q=>q!=='lobby'&&q!=='hangar'),n=+(k==='hall'?a[2]:a[1]),side=k==='hall'?a[3]:a[2];
      keys.forEach((q,j)=>{const h=H[q];if(!h)return;for(let i=0;i<n;i++){const x=h.x0+8+(h.x1-h.x0-16)*((i+0.5)/n+(hh(i,salt+j)-0.5)/n*0.6),zz=side==='n'?Z1-2.2:side==='s'?Z0+2.2:Z0+8+hh(i,salt+j,1)*(Z1-Z0-16);o.push([x,h.y0,zz,side==='n'?Math.PI:0]);}});return o;}
    if(k==='corridor'){for(let x=-1060;x<1060;x+=n1){const z=a[2]==='n'?ZC+5:ZC-11;o.push([x,-13,z,a[2]==='n'?Math.PI:0]);}return o;}
    if(k==='hangar'){for(let i=0;i<n1;i++){const x=F+20+hh(i,salt)*220,z=hh(i,salt,1)<0.5?ZC-67:ZC+17;o.push([x,200,z,z<ZC?0:Math.PI]);}return o;}
    const out=(i,x,z)=>o.push([x,mountH(x,z),z,hh(i,salt,2)*6.283]);
    if(k==='apron'){for(let i=0;i<n1;i++)out(i,XP-70-hh(i,salt)*200,zc+(hh(i,salt,1)-0.5)*110);return o;}
    if(k==='airfield'){const [r0,r1]=PORTAL.run;for(let i=0;i<n1;i++)out(i,r0+hh(i,salt)*(r1-r0),zc+(hh(i,salt,1)<0.5?-1:1)*(45+hh(i,salt,3)*60));return o;}
    if(k==='valley'){for(let i=0;i<n1;i++)out(i,-9000+hh(i,salt)*(XP-400+9000),zc+250+hh(i,salt,1)*350);return o;}
    if(k==='slopes'){for(let i=0,t=0;o.length<n1&&t<n1*40;t++,i++){const x=-6000+hh(i,salt)*12000,z=-7000+hh(i,salt,1)*13000,h=mountH(x,z);if(rho(x,z)>1.2&&h>320&&h<1000)out(i,x,z);}return o;}
    if(k==='summit'){for(let i=0;i<n1;i++)out(i,-180+(hh(i,salt)-0.5)*120,-160+(hh(i,salt,1)-0.5)*120);return o;}
    return o;};
  const COND={win:s=>s.season==='winter',aut:s=>s.season==='autumn',sum:s=>s.season==='summer',spr:s=>s.season==='spring','!win':s=>s.season!=='winter',night:s=>s.night>0.5,day:s=>s.day>0.4,
    morn:s=>s.hour>6&&s.hour<10,eve:s=>s.hour>17&&s.hour<22,dawn:s=>s.hour>5&&s.hour<8,rain:s=>s.rain>0.25,dry:s=>s.rain<0.15&&s.snow<0.15,snow:s=>s.snow>0.2,wind:s=>s.wind>0.4,calm:s=>s.wind<0.3,
    sat:s=>s.dow===6,sun:s=>s.dow===0,wkend:s=>s.dow===6||s.dow===0,wkday:s=>s.dow>0&&s.dow<6,open:s=>s.hour>8&&s.hour<20};
  const test=c=>{if(!c)return ()=>true;const f=c.split(',').map(q=>{const g=COND[q]||(q[0]==='!'&&COND[q.slice(1)]&&(s=>!COND[q.slice(1)](s)));if(!g)throw new Error('props: no condition '+q);return g;});return s=>f.every(g=>g(s));};
  const M={e:reg(P.weather(new THREE.MeshLambertMaterial({vertexColors:true}),{snow:0.6,wet:0.5})),g:reg(new THREE.MeshBasicMaterial({vertexColors:true})),
    n:reg(new THREE.MeshBasicMaterial({vertexColors:true,transparent:true,opacity:0})),k:reg(new THREE.MeshBasicMaterial({vertexColors:true,transparent:true})),
    // a row in the halls or the corridor is lit by their lamps, the same at any hour (indoor.js)
    i:indoor(reg(new THREE.MeshLambertMaterial({vertexColors:true})))};
  const keyOf=s=>s[0]==='*'?'g':s[0]==='!'?'n':s[0]==='~'?'k':'e';
  const q=new THREE.Quaternion(),q2=new THREE.Quaternion(),e=new THREE.Euler(),v=new THREE.Vector3(),up=new THREE.Vector3(0,1,0);
  // a part into kit KK, the prop standing at (x,y,z) turned ry
  const part=(KK,pt,x,y,z,ry,ind)=>{const s=pt[0].replace(/^[*!~]/,''),k0=keyOf(pt[0]),key=ind&&k0==='e'?'i':k0,[,col,lx,ly,lz,sx,sy,sz,rx=0,pry=0,rz=0]=pt,c=Math.cos(ry),sn=Math.sin(ry);
    const cy=s==='s'?ly+sy:ly+sy/2;q.setFromAxisAngle(up,ry);q2.setFromEuler(e.set(rx,pry,rz));q.multiply(q2);
    KK.add(key,G[SH[s]],col,x+lx*c+lz*sn,y+cy,z-lx*sn+lz*c,{sx,sy,sz,q:q.clone()});};
  const groups=new Map(),anims=[],counts=[];
  ROWS.forEach((row,ri)=>{const [name,w,when,mo,parts]=row,salt=ri*13+7,ind=/^(hall|halls|corridor):/.test(w);let pl=where(w,salt);
    if(mo&&(mo.startsWith('drive')||mo.startsWith('walk'))){const n=+w.split(':')[1]||4;pl=[];for(let i=0;i<n;i++)pl.push([0,0,0,0]);}
    counts.push([name,pl.length]);if(!pl.length)return;
    if(!mo){let g=groups.get(when);if(!g){g={K:kit(),f:test(when)};groups.set(when,g);}for(const p of pl)for(const pt of parts)part(g.K,pt,p[0],p[1],p[2],p[3],ind);return;}
    const KK=kit();for(const pt of parts)part(KK,pt,0,0,0,0,ind);const geos=KK.build(),meshes=[];
    for(const [key,gg] of Object.entries(geos)){const m=new THREE.InstancedMesh(gg,M[key],pl.length);m.frustumCulled=false;m.userData.noWire=key!=='e'&&key!=='i';root.add(m);meshes.push(m);}
    const [kind,a1,a2,a3]=mo.split(':'),A1=+a1,A2=+a2,A3=+a3,f=test(when),m4=new THREE.Matrix4(),one=new THREE.Vector3(1,1,1);
    let paths=null,st0=null;if(kind==='drive'||kind==='walk'){const list=kind==='drive'?streets.filter(s=>s.pts.length>3):streets.filter(s=>s.pts.length>3);paths=pl.map((_,i)=>{const s=list[Math.floor(hh(i,salt)*list.length)];return path(s.pts,kind==='drive'?(i%2?2.8:-2.8):(s.w/2+1.5)*(i%2?1:-1));});st0=pl.map((_,i)=>hh(i,salt,1));}
    const o={};anims.push((t,dt,st)=>{const vis=f(st);for(const m of meshes)m.visible=vis;if(!vis)return;
      pl.forEach((p,i)=>{let [x,y,z,ry]=p,ph=hh(i,salt,4)*6.283,rx=0,rz=0;
        if(kind==='spin')ry+=t*A1+ph;else if(kind==='bob')y+=A1*Math.sin(t*1.3+ph);else if(kind==='sway')rz=A1*Math.sin(t*1.7+ph);else if(kind==='nod')rx=A1*Math.sin(t*1.1+ph);
        else if(kind==='orbit'){const a=t*A2+ph;x+=Math.cos(a)*A1;z+=Math.sin(a)*A1;ry=-a;}
        else if(kind==='shuttle'){x+=A1*Math.sin(t*A2+ph);ry=Math.cos(t*A2+ph)>0?ry:ry+Math.PI;}
        else if(kind==='fly'){const a=t*A3+ph;x+=Math.cos(a)*A1;z+=Math.sin(a)*A1;y+=A2+3*Math.sin(t*0.5+ph);ry=-a;}
        else if(paths){const pa=paths[i],s=(st0[i]*pa.L+t*A1*(i%3?1:-1))%pa.L;at(pa,s<0?s+pa.L:s,o);x=o.x;y=o.y;z=o.z;ry=-o.h-Math.PI/2+(A1*(i%3?1:-1)<0?Math.PI:0);}
        q.setFromEuler(e.set(rx,ry,rz,'YXZ'));m4.compose(v.set(x,y,z),q,one);for(const m of meshes)m.setMatrixAt(i,m4);});for(const m of meshes)m.instanceMatrix.needsUpdate=true;});});
  const gl=[];for(const [w,g] of groups){const b=g.K.build(),ms=[];for(const [key,gg] of Object.entries(b)){const m=new THREE.Mesh(gg,M[key]);root.add(m);if(key==='e'||key==='i'){m.userData.info=card('props');pick.push(m);}ms.push(m);}gl.push([g.f,ms]);}
  return {counts,root,tick:(t,dt,st)=>{M.n.opacity=st.night;M.k.opacity=Math.sin(t*5)>0?1:0.15;for(const [f,ms] of gl){const v=f(st);for(const m of ms)m.visible=v;}for(const a of anims)a(t,dt,st);}};
}
