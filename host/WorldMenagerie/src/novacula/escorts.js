// The Novacula's company: four frigates holding station on her, shuttles running between them and her heel, and the sun.
// Fan work (see ship.js); every shape is this project's own geometry, in the same Imperial manner as the Novacula: each
// frigate is a small razor, a blade hull with a gold ridge and a stepped tower, her engines blue.
// They fly on their own, not locked to her: each steers for a post off her stern (a spring with damping, a top speed,
// heading where it is going and banking into the turn), so when she swings to a new target they come round after her,
// late, each by its own path, and settle again on her new heading.
function mkRng(seed){let s=seed>>>0;return()=>{s=(s+0x6D2B79F5)>>>0;let t=s;t=Math.imul(t^(t>>>15),t|1);
  t^=t+Math.imul(t^(t>>>7),t|61);return((t^(t>>>14))>>>0)/4294967296;};}

export function buildEscorts(api,ship,K){
  const {THREE,scene,animHooks,fold}=api;
  const rnd=mkRng(812);
  const hull=new THREE.MeshPhongMaterial({color:0x2e3138,specular:0x4a4438,shininess:28,flatShading:true});
  const panel=new THREE.MeshPhongMaterial({color:0x383b43,specular:0x4a4438,shininess:24,flatShading:true});
  const gold=new THREE.MeshPhongMaterial({color:0xb48c3c,specular:0xffe2a0,shininess:70,flatShading:true});
  const lit=new THREE.MeshBasicMaterial({color:0xffd49a}),eng=new THREE.MeshBasicMaterial({color:0x8fc0ff});
  const frigates=[];
  const posts=K&&K.posts||[[-3300,700,3600],[-3500,-600,-3800],[-8600,1300,2600],[-8900,-1100,-2700]];
  posts.forEach((p,k)=>{
    const g=new THREE.Group(),P=[],L=1100;
    // a blade: two wedges back to back, flat, the edge outboard
    const sh=new THREE.Shape();sh.moveTo(L/2,0);sh.lineTo(-L*0.1,170);sh.lineTo(-L/2,150);sh.lineTo(-L/2,-150);sh.lineTo(-L*0.1,-170);sh.lineTo(L/2,0);
    for(const s of [1,-1]){const ge=new THREE.ExtrudeGeometry(sh,{depth:40,bevelEnabled:true,bevelThickness:30,bevelSize:20,bevelSegments:1});
      ge.rotateX(Math.PI/2);ge.translate(0,s>0?0:-40,0);P.push(new THREE.Mesh(ge,hull));}
    const ridge=new THREE.Mesh(new THREE.BoxGeometry(L*0.9,14,16),gold);ridge.position.set(0,74,0);P.push(ridge);
    let y=60;[[260,200,50],[190,150,46],[120,100,44],[60,60,70]].forEach(([w,d,h],i)=>{
      const b=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),i%2?panel:hull);b.position.set(-L*0.28,y+h/2,0);P.push(b);
      const band=new THREE.Mesh(new THREE.BoxGeometry(w+8,6,d+8),gold);band.position.set(-L*0.28,y+h-3,0);P.push(band);
      for(let j=0;j<Math.round(d/24);j++){const wn=new THREE.Mesh(new THREE.BoxGeometry(4,h*0.25,10),lit);wn.position.set(-L*0.28+w/2+2,y+h*0.45,-d/2+(j+0.5)*24);P.push(wn);}
      y+=h;});
    const sp=new THREE.Mesh(new THREE.CylinderGeometry(3,12,180,6),gold);sp.position.set(-L*0.28,y+90,0);P.push(sp);
    for(let i=0;i<30;i++){const m=new THREE.Mesh(new THREE.BoxGeometry(30+rnd()*90,8,20+rnd()*60),rnd()<0.5?panel:hull);
      m.position.set((rnd()-0.6)*L*0.8,44,(rnd()-0.5)*220);P.push(m);}
    for(let i=0;i<20;i++){const m=new THREE.Mesh(new THREE.BoxGeometry(10,5,4),lit);m.position.set(-L*0.4+i*30,0,(i%2?1:-1)*(150-i*3));P.push(m);}
    for(const z of [-90,0,90]){const n=new THREE.Mesh(new THREE.CylinderGeometry(42,52,80,12),hull);n.rotation.z=Math.PI/2;n.position.set(-L/2-30,0,z);P.push(n);}
    fold(g,P);
    const glows=[];
    for(const z of [-90,0,90]){const d=new THREE.Mesh(new THREE.CircleGeometry(40,14),eng);d.rotation.y=-Math.PI/2;d.position.set(-L/2-72,0,z);g.add(d);
      const pl=new THREE.Mesh(new THREE.ConeGeometry(40,1,14,1,true),new THREE.MeshBasicMaterial({color:0x6a9cff,transparent:true,opacity:0.3,
        blending:THREE.AdditiveBlending,depthWrite:false,side:THREE.DoubleSide}));pl.geometry.translate(0,0.5,0);pl.rotation.z=Math.PI/2;
      pl.position.set(-L/2-72,0,z);pl.scale.set(1,260,1);pl.userData.noWire=true;g.add(pl);glows.push(pl);}
    g.position.set(...p);scene.add(g);
    g.userData.info={name:'Escort frigate '+['Aster','Brand','Cinder','Dirk'][k],info:'One of four frigates that keep station on the '+
      'Novacula, 1.1 km long: the same blade and stepped tower in small. They hold their posts aft of the cage, out of the cone '+
      'the weapon fires into.'};
    frigates.push({g,base:new THREE.Vector3(...p),ph:rnd()*6,glows,vel:new THREE.Vector3(),yaw:0,roll:0,want:new THREE.Vector3()});
  });

  // shuttles: from a frigate to the heel's dock and back, an engine light and a short trail each
  const NS=6,TRL=10;
  const spos=new Float32Array(NS*TRL*3),scol=new Float32Array(NS*TRL*3);
  const sg=new THREE.BufferGeometry();sg.setAttribute('position',new THREE.BufferAttribute(spos,3));sg.setAttribute('color',new THREE.BufferAttribute(scol,3));
  const dot=(()=>{const c=document.createElement('canvas');c.width=c.height=32;const x=c.getContext('2d'),r=x.createRadialGradient(16,16,0,16,16,16);
    r.addColorStop(0,'rgba(255,255,255,1)');r.addColorStop(1,'rgba(255,255,255,0)');x.fillStyle=r;x.fillRect(0,0,32,32);return new THREE.CanvasTexture(c);})();
  const sp=new THREE.Points(sg,new THREE.PointsMaterial({size:60,map:dot,vertexColors:true,transparent:true,blending:THREE.AdditiveBlending,depthWrite:false}));
  sp.frustumCulled=false;sp.userData.noWire=true;scene.add(sp);
  const dock=new THREE.Vector3(-5700,420,0);
  const runs=[];for(let i=0;i<NS;i++)runs.push({from:frigates[i%frigates.length],T:18+rnd()*10,ph:rnd(),arc:(rnd()-0.5)*1800});
  const a=new THREE.Vector3(),b=new THREE.Vector3(),m=new THREE.Vector3();
  const dockW=new THREE.Vector3();
  const at=(r,u,out)=>{const s=u<0.5?u*2:2-u*2,e=s*s*(3-2*s);a.copy(r.from.g.position);b.copy(dockW);
    m.copy(a).add(b).multiplyScalar(0.5);m.y+=r.arc;
    // a quadratic curve through the lifted midpoint
    return out.set((1-e)*(1-e)*a.x+2*(1-e)*e*m.x+e*e*b.x,(1-e)*(1-e)*a.y+2*(1-e)*e*m.y+e*e*b.y,(1-e)*(1-e)*a.z+2*(1-e)*e*m.z+e*e*b.z);};
  const tv=new THREE.Vector3();

  // the sun: where the key light comes from, a long way off
  {const c=document.createElement('canvas');c.width=c.height=256;const x=c.getContext('2d'),r=x.createRadialGradient(128,128,0,128,128,128);
   r.addColorStop(0,'rgba(255,255,250,1)');r.addColorStop(0.08,'rgba(255,244,220,1)');r.addColorStop(0.25,'rgba(255,210,150,0.35)');r.addColorStop(1,'rgba(255,180,120,0)');
   x.fillStyle=r;x.fillRect(0,0,256,256);
   const s=new THREE.Sprite(new THREE.SpriteMaterial({map:new THREE.CanvasTexture(c),transparent:true,blending:THREE.AdditiveBlending,depthWrite:false,fog:false}));
   const az=-0.6,el=0.5,D=1400000;s.position.set(Math.cos(az)*Math.cos(el)*D,Math.sin(el)*D,Math.sin(az)*Math.cos(el)*D);s.scale.setScalar(260000);
   s.userData.noWire=true;s.frustumCulled=false;scene.add(s);}

  const angDiff=(x,y)=>{let d=x-y;while(d>Math.PI)d-=2*Math.PI;while(d<-Math.PI)d+=2*Math.PI;return d;};
  const KS=0.035,DAMP=0.34,VMAX=1100;   // spring (1/s^2), damping (1/s), top speed (m/s): a swing of a minute or so
  let last=0,init=false;const acc=new THREE.Vector3();
  animHooks.push(now=>{
    const t=now/1000,dt=Math.min(0.1,last?t-last:0);last=t;
    ship.updateMatrixWorld(true);const shipYaw=ship.rotation.y;
    dockW.copy(dock).applyMatrix4(ship.matrixWorld);
    for(const f of frigates){
      // the post: her offset in the Novacula's frame, with a slow wander of its own
      f.want.set(f.base.x+Math.sin(t*0.07+f.ph)*60,f.base.y+Math.sin(t*0.11+f.ph)*40,f.base.z+Math.cos(t*0.05+f.ph)*50).applyMatrix4(ship.matrixWorld);
      if(!init){f.g.position.copy(f.want);f.yaw=shipYaw;}
      acc.copy(f.want).sub(f.g.position).multiplyScalar(KS).addScaledVector(f.vel,-DAMP);
      f.vel.addScaledVector(acc,dt);if(f.vel.length()>VMAX)f.vel.setLength(VMAX);
      f.g.position.addScaledVector(f.vel,dt);
      const sp=Math.hypot(f.vel.x,f.vel.z),head=sp>80?Math.atan2(-f.vel.z,f.vel.x):shipYaw;
      const turn=angDiff(head,f.yaw)*Math.min(1,dt*0.5*(sp>80?1.5:0.6));f.yaw+=turn;
      f.roll+=(Math.max(-0.5,Math.min(0.5,-turn/Math.max(dt,1e-3)*1.5))-f.roll)*Math.min(1,dt*1.5);
      f.g.rotation.set(0,f.yaw,f.roll+Math.sin(t*0.09+f.ph)*0.02,'YXZ');
      const burn=Math.min(1,sp/VMAX);
      for(const p of f.glows)p.scale.y=(240+30*Math.sin(t*9+f.ph))*(1+2.5*burn);
    }
    init=true;
    runs.forEach((r,i)=>{const u=((t/r.T)+r.ph)%1;
      for(let j=0;j<TRL;j++){const uj=((u-j*0.004)%1+1)%1;at(r,uj,tv);const o=(i*TRL+j)*3;spos[o]=tv.x;spos[o+1]=tv.y;spos[o+2]=tv.z;
        const f=1-j/TRL;scol[o]=f;scol[o+1]=0.85*f;scol[o+2]=0.6*f;}});
    sg.attributes.position.needsUpdate=true;sg.attributes.color.needsUpdate=true;
  });
  return {frigates,pick:frigates.map(f=>f.g)};
}
