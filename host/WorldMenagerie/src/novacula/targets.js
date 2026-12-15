// The Novacula: what it can be pointed at. Fan work (see ship.js); every target here is this project's own geometry.
//
// Eleven targets round the ship, all near her plane so that she aims by turning: a moon, a station, a squadron, a swarm
// of rocks, a dreadnought, a shipyard, a comet, a pair of habitats, a relay, an ice moon and, far out, a dwarf world. Each has a mass and an energy that destroys it (gravitational binding, 3/5 G M^2 / R,
// for the bodies; about 10 MJ a kilogram to vaporise for the ships and the station), so the page can say how many times
// over the shot exceeds it. With an energy of 10^42 J or more against 10^12 to 10^26, nothing is broken into pieces: it
// is turned to plasma, which leaves at a good fraction of light speed. That is what is drawn: a flash, a fireball
// whose colour follows its temperature as it expands and cools, a shock, and glowing debris gas.
//
// Each target's 'hit(E, tPhys)' is called by the weapon with the energy it received; 'frame(dt, slowFactor)' runs its
// fireball in the same slowed physical time as the shot.
import {lathe} from '../starship/parts.js';
const G=6.674e-11,C=2.99792458e8;
function mkRng(seed){let s=seed>>>0;return()=>{s=(s+0x6D2B79F5)>>>0;let t=s;t=Math.imul(t^(t>>>15),t|1);
  t^=t+Math.imul(t^(t>>>7),t|61);return((t^(t>>>14))>>>0)/4294967296;};}
const clamp=(x,a,b)=>Math.max(a,Math.min(b,x));
// the colour of a black body at T kelvin (the usual fit), for a fireball as it cools
export function kelvin(T,out){T=clamp(T,1000,40000)/100;
  const r=T<=66?1:clamp(1.292936*Math.pow(T-60,-0.1332047),0,1);
  const g=T<=66?clamp(0.3900816*Math.log(T)-0.6318414,0,1):clamp(1.1298909*Math.pow(T-60,-0.0755148),0,1);
  const b=T>=66?1:(T<=19?0:clamp(0.5432068*Math.log(T-10)-1.1962541,0,1));
  return out?out.setRGB(r,g,b):[r,g,b];}

export function buildTargets(api){
  const {THREE,scene,animHooks}=api;
  const list=[];
  const phong=(c,o)=>new THREE.MeshPhongMaterial(Object.assign({color:c,specular:0x333840,shininess:24,flatShading:true},o||{}));
  const lit=new THREE.MeshBasicMaterial({color:0xffd49a}),litB=new THREE.MeshBasicMaterial({color:0x9fd0ff});
  const add=o=>new THREE.MeshBasicMaterial(Object.assign({transparent:true,blending:THREE.AdditiveBlending,depthWrite:false},o));
  const merge=(parts,mat)=>api.mergeParts(parts,mat);
  const fold=(g,parts)=>api.fold(g,parts);

  // ---- a cratered rocky body, shared by the moon, the rocks and the dwarf world ----
  function rockBody(R,seed,o){
    const k=o||{},rnd=mkRng(seed),seg=k.seg||160;
    const g=new THREE.SphereGeometry(R,seg,Math.round(seg*0.66)),p=g.attributes.position,v=new THREE.Vector3(),cols=[];
    const cr=[];for(let i=0;i<(k.craters||46);i++){const u=rnd()*2-1,t=rnd()*Math.PI*2,s=Math.sqrt(1-u*u);
      cr.push({d:new THREE.Vector3(s*Math.cos(t),u,s*Math.sin(t)),r:0.04+Math.pow(rnd(),2.2)*0.3});}
    const a1=rnd()*9,a2=rnd()*9,sq=k.squash||[1,1,1],base=k.colour||[0.98,0.92,0.84],lump=k.lump==null?0.012:k.lump;
    for(let i=0;i<p.count;i++){
      v.fromBufferAttribute(p,i).normalize();
      let h=lump*(Math.sin(v.x*7+a1)*Math.sin(v.y*6+a2)*Math.sin(v.z*8)+0.5*Math.sin(v.x*17+v.z*13+a2)),shade=0;
      for(const c of cr){const ang=Math.acos(clamp(v.dot(c.d),-1,1))/c.r;
        if(ang<1.25){h+=ang<1?-0.05*c.r*(1-ang*ang):0.03*c.r*(1-(ang-1)/0.25);shade+=ang<1?-0.12*(1-ang):0.1*(1.25-ang);}}
      p.setXYZ(i,v.x*R*(1+h)*sq[0],v.y*R*(1+h)*sq[1],v.z*R*(1+h)*sq[2]);
      let b=0.46+shade+0.06*Math.sin(v.x*13+v.z*11);
      if(k.bands)b*=0.85+0.15*Math.sin(v.y*k.bands+a1);
      cols.push(b*base[0],b*base[1],b*base[2]);
    }
    g.setAttribute('color',new THREE.Float32BufferAttribute(cols,3));g.computeVertexNormals();
    return new THREE.Mesh(g,new THREE.MeshLambertMaterial({vertexColors:true}));
  }

  // ---- what a target becomes: a fireball, a shock and gas ----
  const tmpC=new THREE.Color(),ash=new THREE.Color(0x6a3a2a);
  const dot=(()=>{const c=document.createElement('canvas');c.width=c.height=64;const x=c.getContext('2d'),r=x.createRadialGradient(32,32,0,32,32,32);
    r.addColorStop(0,'rgba(255,255,255,1)');r.addColorStop(0.35,'rgba(255,255,255,0.5)');r.addColorStop(1,'rgba(255,255,255,0)');
    x.fillStyle=r;x.fillRect(0,0,64,64);return new THREE.CanvasTexture(c);})();
  function makeFX(T){
    const R=T.radius,fx=new THREE.Group();fx.visible=false;T.group.add(fx);
    const ball=new THREE.Mesh(new THREE.SphereGeometry(1,48,32),add({color:0xffffff,opacity:1}));fx.add(ball);
    const halo=new THREE.Mesh(new THREE.SphereGeometry(1,48,32),add({color:0xffffff,opacity:0.3,side:THREE.BackSide}));fx.add(halo);
    const shock=new THREE.Mesh(new THREE.RingGeometry(0.97,1,160),add({color:0xcfe4ff,opacity:0.5,side:THREE.DoubleSide}));
    shock.rotation.set(Math.PI/2+0.3,0.2,0);fx.add(shock);
    const n=1800,pos=new Float32Array(n*3),dir=new Float32Array(n*3),rnd=mkRng(T.seed+5);
    for(let i=0;i<n;i++){const u=rnd()*2-1,t=rnd()*Math.PI*2,s=Math.sqrt(1-u*u),k=0.3+0.7*Math.pow(rnd(),0.5);
      dir[i*3]=s*Math.cos(t)*k;dir[i*3+1]=u*k;dir[i*3+2]=s*Math.sin(t)*k;}
    const pg=new THREE.BufferGeometry();pg.setAttribute('position',new THREE.BufferAttribute(pos,3));
    const gas=new THREE.Points(pg,new THREE.PointsMaterial({color:0xffc890,size:R*0.05,map:dot,transparent:true,opacity:0.8,
      blending:THREE.AdditiveBlending,depthWrite:false}));gas.frustumCulled=false;fx.add(gas);
    const light=new THREE.PointLight(0xffd0a0,0,R*40,1.2);fx.add(light);
    fx.traverse(o=>{o.userData.noWire=true;});
    return {fx,ball,halo,shock,gas,dir,pos,light};
  }
  function runFX(T,dt){
    if(!T.fx||!T.fx.fx.visible)return;
    const F=T.fx,R=T.radius;
    T.tPhys+=dt;               // seconds of physical time since the hit (dt arrives already divided by the slow factor)
    // the plasma front: v from the energy per kilogram, (2 E / m)^1/2 capped well under c
    const rad=R+T.vExp*T.tPhys,f=R/rad;
    // temperature falls as the ball grows (adiabatic, T ~ 1/r for a radiation-dominated ball), from far past white
    const Tk=Math.min(40000,T.T0*f);
    kelvin(Tk,tmpC);
    const fade=Math.pow(f,1.2);
    F.ball.scale.setScalar(rad);F.ball.material.color.copy(tmpC);F.ball.material.opacity=clamp(1.6*fade,0,1);
    F.halo.scale.setScalar(rad*1.35);F.halo.material.color.copy(tmpC);F.halo.material.opacity=0.35*fade;
    F.shock.scale.setScalar(rad*1.8);F.shock.material.opacity=0.55*Math.pow(f,0.6);
    for(let i=0;i<F.dir.length;i++)F.pos[i]=F.dir[i]*rad*1.25;F.gas.geometry.attributes.position.needsUpdate=true;
    F.gas.material.size=R*0.06*Math.sqrt(rad/R);F.gas.material.opacity=0.9*Math.pow(f,1.5);
    F.gas.material.color.copy(tmpC).lerp(ash,clamp(1-f*3,0,0.8));
    F.light.intensity=3*fade;
    const done=fade<0.02;
    F.ball.visible=F.halo.visible=!done;F.gas.visible=F.shock.visible=f>0.08;
  }

  // a target: its group sits at its place; 'pick' holds the body (and the words for a click) while it exists, and is
  // emptied when it is destroyed, so a cloud of plasma is not clickable. opts.face turns the body's +x to the Novacula.
  function target(name,info,pos,radius,massKg,ebind,seed,build,opts){
    const T={name,info,pos:pos.clone(),radius,massKg,ebind,seed,alive:true,group:new THREE.Group(),pick:new THREE.Group(),body:null,fx:null,
      tPhys:0,vExp:0,T0:0,dist:pos.length(),tick:null};
    T.group.position.copy(pos);T.group.add(T.pick);scene.add(T.group);
    T.pick.userData.info={name,info:info+' Mass about '+massKg.toExponential(1)+' kg; it takes about '+ebind.toExponential(1)+' J to destroy.'};
    T.build=()=>{if(T.body){T.pick.remove(T.body);T.body.traverse(o=>{if(o.geometry)o.geometry.dispose();});}
      T.body=build();T.body.traverse(o=>{o.userData.noWire=true;});T.pick.add(T.body);
      if(opts&&opts.face)T.body.rotation.y=Math.atan2(pos.z,-pos.x)+(opts.face===true?0:opts.face);
      T.tick=T.body.userData.tick||null;
      if(T.fx){T.group.remove(T.fx.fx);}T.fx=makeFX(T);T.alive=true;T.tPhys=0;};
    T.hit=(E)=>{if(!T.alive)return;T.alive=false;T.pick.remove(T.body);T.fx.fx.visible=true;T.tPhys=0;T.Ehit=E;
      // E per kilogram sets how fast the plasma leaves, capped at a third of c (relativistic, but not drawn as such)
      T.vExp=Math.min(C/3,Math.sqrt(2*E/massKg));
      T.T0=1e9;};
    T.frame=dt=>runFX(T,dt);
    T.build();list.push(T);return T;
  }
  const at=(dist,az)=>new THREE.Vector3(Math.cos(az)*dist,0,-Math.sin(az)*dist);
  const bodyBind=(R,rho)=>{const M=4/3*Math.PI*R*R*R*rho;return {M,E:0.6*G*M*M/R};};

  // ---- the moon ----
  {const R=11000,b=bodyBind(R,2600);
   target('The moon','A dead moon, 22 km across, 80 km off.',at(80000,0),R,b.M,b.E,77,()=>rockBody(R,77));}

  // ---- the station: a ring and a hub, docks and solar wings ----
  {const R=4200;
   target('The station','A rebel station: a ring 8 km across round a hub, with docks and solar wings. 70 km off.',at(70000,0.55),R,2e11,2e18,91,()=>{
     const g=new THREE.Group(),rnd=mkRng(91),P=[],Pd=[],Pl=[],Pg=[];
     const hull=phong(0x6a6e74),dark=phong(0x2c2f34),gold=phong(0x9c7c44),panel=phong(0x1c2a44,{specular:0x6a80a0,shininess:60});
     const ring=new THREE.Mesh(new THREE.TorusGeometry(3600,340,16,128),hull);ring.rotation.x=Math.PI/2;P.push(ring);
     const ring2=new THREE.Mesh(new THREE.TorusGeometry(3600,360,8,128,Math.PI*2),dark);ring2.rotation.x=Math.PI/2;ring2.scale.set(1,1,0.35);Pd.push(ring2);
     for(let i=0;i<6;i++){const a=i/6*Math.PI*2,s=new THREE.Mesh(new THREE.CylinderGeometry(110,110,3000,10),hull);
       s.rotation.z=Math.PI/2;s.rotation.y=a;s.position.set(Math.cos(a)*1800,0,-Math.sin(a)*1800);P.push(s);}
     const hub=new THREE.Mesh(new THREE.CylinderGeometry(700,900,2600,24),hull);P.push(hub);
     for(const y of [-1500,1500]){const c=new THREE.Mesh(new THREE.ConeGeometry(700,700,24),dark);c.position.y=y+Math.sign(y)*-0;c.rotation.x=y<0?Math.PI:0;c.position.y=y;Pd.push(c);}
     const mast=new THREE.Mesh(new THREE.CylinderGeometry(40,40,7000,8),dark);Pd.push(mast);
     for(const y of [-3200,3200])for(let k=0;k<2;k++){const w=new THREE.Mesh(new THREE.BoxGeometry(2400,20,700),panel);
       w.position.set((k?1:-1)*1500,y,0);Pg.push(w);const sp=new THREE.Mesh(new THREE.BoxGeometry(2400,40,40),gold);sp.position.copy(w.position);Pd.push(sp);}
     for(let i=0;i<220;i++){const a=rnd()*Math.PI*2,side=rnd()<0.5?-1:1;
       const m=new THREE.Mesh(new THREE.BoxGeometry(60,30,30),rnd()<0.7?lit:litB);
       m.position.set(Math.cos(a)*(3600+side*345),(rnd()-0.5)*260,-Math.sin(a)*(3600+side*345));Pl.push(m);}
     for(let i=0;i<8;i++){const a=i/8*Math.PI*2+0.2,d=new THREE.Mesh(new THREE.BoxGeometry(500,260,260),dark);
       d.position.set(Math.cos(a)*4100,0,-Math.sin(a)*4100);d.rotation.y=a;Pd.push(d);
       const l=new THREE.Mesh(new THREE.BoxGeometry(30,30,30),new THREE.MeshBasicMaterial({color:i%2?0xff4030:0x40ff70}));
       l.position.set(Math.cos(a)*4380,0,-Math.sin(a)*4380);Pl.push(l);}
     for(let i=0;i<140;i++){const y=(rnd()-0.5)*2400,a=rnd()*Math.PI*2;const m=new THREE.Mesh(new THREE.BoxGeometry(40,24,24),lit);
       m.position.set(Math.cos(a)*(820-y*0.08),y,-Math.sin(a)*(820-y*0.08));Pl.push(m);}
     fold(g,P.concat(Pd,Pl,Pg));g.rotation.set(0.35,0.4,0.15);return g;});}

  // ---- the squadron: seven warships in a wedge ----
  {const n=7,len=900;
   target('The squadron','Seven rebel warships, each 900 m long, in a wedge 60 km off.',at(60000,-0.55),3200,n*4e9,n*4e16,55,()=>{
     const g=new THREE.Group(),P=[],rnd=mkRng(55);
     const hull=phong(0x7c7468),dark=phong(0x34302c),red=phong(0x8a2e24),eng=new THREE.MeshBasicMaterial({color:0xffa060});
     for(let k=0;k<n;k++){
       const row=Math.ceil(k/2),side=k===0?0:(k%2?1:-1),ox=-row*650,oz=side*row*700,oy=(rnd()-0.5)*300;
       const s=new THREE.Group();
       const body=new THREE.Mesh(new THREE.CylinderGeometry(60,150,len,6),hull);body.rotation.z=-Math.PI/2;s.add(body);
       const spine=new THREE.Mesh(new THREE.BoxGeometry(len*0.7,60,60),dark);spine.position.set(-60,140,0);s.add(spine);
       for(const z of [-1,1]){const pod=new THREE.Mesh(new THREE.CylinderGeometry(50,60,len*0.45,8),dark);pod.rotation.z=-Math.PI/2;pod.position.set(-len*0.25,-40,z*190);s.add(pod);
         const e=new THREE.Mesh(new THREE.CircleGeometry(48,12),eng);e.rotation.y=-Math.PI/2;e.position.set(-len*0.48,-40,z*190);s.add(e);
         const w=new THREE.Mesh(new THREE.BoxGeometry(300,16,190),hull);w.position.set(-len*0.2,-40,z*95);s.add(w);}
       const tower=new THREE.Mesh(new THREE.BoxGeometry(120,110,70),dark);tower.position.set(-len*0.3,210,0);s.add(tower);
       const stripe=new THREE.Mesh(new THREE.BoxGeometry(len*0.5,8,100),red);stripe.position.set(80,130,0);s.add(stripe);
       for(let i=0;i<14;i++){const w=new THREE.Mesh(new THREE.BoxGeometry(18,10,6),lit);w.position.set(-300+i*40,30,(i%2?1:-1)*95);s.add(w);}
       const e=new THREE.Mesh(new THREE.CircleGeometry(110,16),eng);e.rotation.y=-Math.PI/2;e.position.set(-len/2-2,0,0);s.add(e);
       s.position.set(ox,oy,oz);s.rotation.y=Math.PI;   // facing the Novacula
       s.updateMatrixWorld(true);s.traverse(o=>{if(o.isMesh){const m=o.clone();m.matrix.copy(o.matrixWorld);m.matrix.decompose(m.position,m.quaternion,m.scale);P.push(m);}});
     }
     fold(g,P);return g;});}

  // ---- the swarm: rocks loosely bound, 30 km off ----
  {const R=6000;
   target('The swarm','A swarm of forty-odd rocks, the biggest 1.6 km, loosely bound, 35 km off.',at(35000,-1.15),R,3e14,1e10,31,()=>{
     const g=new THREE.Group(),rnd=mkRng(31);
     for(let i=0;i<44;i++){const r=200+Math.pow(rnd(),2.5)*1400,u=rnd()*2-1,t=rnd()*Math.PI*2,s=Math.sqrt(1-u*u),d=R*Math.cbrt(rnd());
       const m=rockBody(r,100+i,{seg:i<8?40:20,craters:i<8?10:4,lump:0.08,squash:[1,0.6+rnd()*0.4,0.7+rnd()*0.3],colour:[0.86,0.8,0.74]});
       m.position.set(s*Math.cos(t)*d,u*d*0.4,s*Math.sin(t)*d);m.rotation.set(rnd()*6,rnd()*6,rnd()*6);g.add(m);}
     return g;});}

  // ---- the dwarf world, far out ----
  {const R=300000,b=bodyBind(R,2200);
   target('The dwarf world','An airless world 600 km across, 1,100 km off: banded ice and rock, cratered.',at(1100000,0.22),R,b.M,b.E,404,
     ()=>rockBody(R,404,{seg:200,craters:90,bands:9,colour:[0.86,0.88,0.94]}));}

  // ---- the dreadnought: one capital ship, 7 km, turned to face the Novacula ----
  {const L=7000;
   target('The dreadnought','A rebel dreadnought, 7 km long: a wedge of armour, eight turrets, a bridge tower and five drives. 55 km off.',
     at(55000,1.15),3600,1.2e12,1.2e19,61,()=>{
     const g=new THREE.Group(),P=[],rnd=mkRng(61);
     const hull=phong(0x7a7268),dark=phong(0x3a3530),red=phong(0x8a2e24),metal=phong(0x5a5650),eng=new THREE.MeshBasicMaterial({color:0xffa060});
     const wedge=(len,w,back,th,y,mat)=>{const sh=new THREE.Shape();sh.moveTo(len/2,0);sh.lineTo(-len*0.3,w);sh.lineTo(-len/2,back);sh.lineTo(-len/2,-back);sh.lineTo(-len*0.3,-w);sh.lineTo(len/2,0);
       const ge=new THREE.ExtrudeGeometry(sh,{depth:th,bevelEnabled:true,bevelThickness:th*0.15,bevelSize:th*0.15,bevelSegments:1});ge.rotateX(Math.PI/2);ge.translate(0,y+th,0);
       P.push(new THREE.Mesh(ge,mat));};
     wedge(L,900,780,420,-420,hull);wedge(L*0.78,640,560,200,0,metal);wedge(L*0.5,420,380,160,200,hull);
     // the bridge tower, stepped
     let y=360;[[700,520,160],[520,380,150],[360,260,140],[200,160,180]].forEach(([w,d,h],i)=>{
       const b=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),i%2?dark:hull);b.position.set(-L*0.33,y+h/2,0);P.push(b);
       for(let j=0;j<Math.round(d/40);j++){const wn=new THREE.Mesh(new THREE.BoxGeometry(6,h*0.22,18),lit);wn.position.set(-L*0.33+w/2+3,y+h*0.5,-d/2+(j+0.5)*40);P.push(wn);}
       y+=h;});
     // turrets: a drum and two barrels, along the dorsal decks
     for(let i=0;i<8;i++){const x=L*0.32-i*480,side=i<4?0:(i%2?1:-1),z=side*260,yy=i<4?360:200;
       const d=new THREE.Mesh(new THREE.CylinderGeometry(110,130,70,14),dark);d.position.set(x,yy+35,z);P.push(d);
       for(const k of [-1,1]){const b=new THREE.Mesh(new THREE.CylinderGeometry(16,20,380,8),metal);b.rotation.z=-Math.PI/2;b.position.set(x+220,yy+50,z+k*40);P.push(b);}}
     // livery, windows down both flanks, the hangar under the bow
     for(const k of [-1,1]){const st=new THREE.Mesh(new THREE.BoxGeometry(L*0.55,14,60),red);st.position.set(L*0.05,362,k*300);P.push(st);}
     for(let i=0;i<260;i++){const u=rnd(),k=rnd()<0.5?-1:1,x=L/2-u*L*0.8,zEdge=u<0.79?u/0.79*900:900-(u-0.79)*600;
       const w=new THREE.Mesh(new THREE.BoxGeometry(22,10,8),rnd()<0.8?lit:litB);w.position.set(x,-200+rnd()*360,k*(zEdge*0.97+6));P.push(w);}
     const bay=new THREE.Mesh(new THREE.BoxGeometry(1400,60,500),new THREE.MeshBasicMaterial({color:0xffc070}));bay.position.set(L*0.1,-430,0);P.push(bay);
     for(const z of [-560,-280,0,280,560]){const n=new THREE.Mesh(new THREE.CylinderGeometry(150,190,260,16),dark);n.rotation.z=Math.PI/2;n.position.set(-L/2-120,-150,z);P.push(n);
       const e=new THREE.Mesh(new THREE.CircleGeometry(140,16),eng);e.rotation.y=-Math.PI/2;e.position.set(-L/2-252,-150,z);P.push(e);}
     fold(g,P);return g;},{face:true});}

  // ---- the shipyard: two dock frames, a hull in each, half plated ----
  {target('The shipyard','A rebel shipyard: two open dock frames 6 km long, each round a cruiser half built, and the yard\'s offices. 48 km off.',
     at(48000,-1.75),4600,6e11,6e18,73,()=>{
     const g=new THREE.Group(),P=[],rnd=mkRng(73),beam=phong(0x8a8478),dark=phong(0x2e2c2a),plate=phong(0x6e6a62),yel=phong(0xb09030);
     const bar=(a,b,r,mat)=>{const A=new THREE.Vector3(...a),B=new THREE.Vector3(...b),m=new THREE.Mesh(new THREE.BoxGeometry(r,A.distanceTo(B),r),mat);
       m.position.copy(A).add(B).multiplyScalar(0.5);m.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),B.clone().sub(A).normalize());P.push(m);};
     const blink=[];
     for(const oz of [-1500,1500]){const Lx=6000,H=1300;
       for(const y of [-H/2,H/2])for(const z of [-H/2,H/2])bar([-Lx/2,y,oz+z],[Lx/2,y,oz+z],50,beam);
       for(let i=0;i<=12;i++){const x=-Lx/2+i*Lx/12;
         bar([x,-H/2,oz-H/2],[x,H/2,oz-H/2],34,i%3?beam:yel);bar([x,-H/2,oz+H/2],[x,H/2,oz+H/2],34,i%3?beam:yel);
         bar([x,H/2,oz-H/2],[x,H/2,oz+H/2],34,beam);bar([x,-H/2,oz-H/2],[x,-H/2,oz+H/2],34,beam);
         if(i<12){bar([x,H/2,oz-H/2],[x+Lx/12,-H/2,oz-H/2],18,dark);bar([x,H/2,oz+H/2],[x+Lx/12,-H/2,oz+H/2],18,dark);}
         blink.push([x,H/2+40,oz-H/2],[x,H/2+40,oz+H/2]);}
       // the hull: plated forward, bare ribs aft
       const hl=new THREE.Mesh(new THREE.CylinderGeometry(320,420,2600,16),plate);hl.rotation.z=Math.PI/2;hl.position.set(1200,0,oz);P.push(hl);
       const nose=new THREE.Mesh(new THREE.ConeGeometry(320,900,16),plate);nose.rotation.z=-Math.PI/2;nose.position.set(2950,0,oz);P.push(nose);
       for(let i=0;i<10;i++){const r=new THREE.Mesh(new THREE.TorusGeometry(420,22,6,24),dark);r.rotation.y=Math.PI/2;r.position.set(-200-i*240,0,oz);P.push(r);}
       bar([-2400,0,oz],[0,0,oz],90,dark);
       for(let i=0;i<60;i++){const w=new THREE.Mesh(new THREE.BoxGeometry(16,8,6),lit);const a=rnd()*Math.PI*2;w.position.set(100+rnd()*2200,Math.cos(a)*400,oz+Math.sin(a)*400);P.push(w);}
       // welding sparks
       for(let i=0;i<5;i++){const m=new THREE.Mesh(new THREE.BoxGeometry(14,14,14),new THREE.MeshBasicMaterial({color:0xcfe8ff}));m.position.set(-200-rnd()*2000,(rnd()-0.5)*800,oz+(rnd()-0.5)*800);P.push(m);}
     }
     const off=new THREE.Mesh(new THREE.BoxGeometry(900,700,600),dark);off.position.set(-3700,0,0);P.push(off);
     for(let i=0;i<70;i++){const w=new THREE.Mesh(new THREE.BoxGeometry(18,12,6),lit);w.position.set(-4150+rnd()*900,(rnd()-0.5)*600,rnd()<0.5?-303:303);P.push(w);}
     bar([-3250,0,0],[-3000,0,-1500],80,beam);bar([-3250,0,0],[-3000,0,1500],80,beam);
     fold(g,P);
     // the work lights, blinking
     const bp=new Float32Array(blink.length*3);blink.forEach((v,i)=>bp.set(v,i*3));
     const bg=new THREE.BufferGeometry();bg.setAttribute('position',new THREE.BufferAttribute(bp,3));
     const bm=new THREE.PointsMaterial({color:0xff5030,size:90,transparent:true,blending:THREE.AdditiveBlending,depthWrite:false});
     g.add(new THREE.Points(bg,bm));
     g.rotation.set(0.2,0.6,0.1);
     g.userData.tick=t=>{bm.opacity=(t%1.4)<0.25?1:0.15;};
     return g;});}

  // ---- the comet: a dark nucleus, its coma and two tails, the tails pointing away from the sun ----
  const SUN=new THREE.Vector3(Math.cos(-0.6)*Math.cos(0.5),Math.sin(0.5),Math.sin(-0.6)*Math.cos(0.5)).normalize();
  const glowTex=(()=>{const c=document.createElement('canvas');c.width=c.height=128;const x=c.getContext('2d'),r=x.createRadialGradient(64,64,0,64,64,64);
    r.addColorStop(0,'rgba(255,255,255,1)');r.addColorStop(0.2,'rgba(255,255,255,0.45)');r.addColorStop(1,'rgba(255,255,255,0)');x.fillStyle=r;x.fillRect(0,0,128,128);
    return new THREE.CanvasTexture(c);})();
  {const R=3500,b=bodyBind(R,600);
   target('The comet','A comet passing: a dark nucleus 7 km across, its coma, a dust tail and a blue ion tail, both away from the sun. 140 km off.',
     at(140000,1.75),R*1.5,b.M,b.E,88,()=>{
     const g=new THREE.Group();
     g.add(rockBody(R,88,{seg:64,craters:20,lump:0.14,squash:[1.4,0.8,0.9],colour:[0.42,0.4,0.38]}));
     const coma=new THREE.Sprite(new THREE.SpriteMaterial({map:glowTex,color:0x9fc0d0,transparent:true,opacity:0.35,blending:THREE.AdditiveBlending,depthWrite:false}));
     coma.scale.setScalar(22000);g.add(coma);
     // a tail: an open cone from the nucleus outward, soft at its edges (bright where the eye looks through most of it)
     // and fading along its length
     const tail=(r0,r1,len,col,dir)=>{const ge=new THREE.CylinderGeometry(r0,r1,len,32,1,true);ge.translate(0,-len/2,0);
       const m=new THREE.Mesh(ge,new THREE.ShaderMaterial({uniforms:{uCol:{value:new THREE.Color(col)},uLen:{value:len}},transparent:true,
         depthWrite:false,blending:THREE.AdditiveBlending,side:THREE.DoubleSide,
         vertexShader:'varying float vE,vY;void main(){vec4 mv=modelViewMatrix*vec4(position,1.);vE=abs(dot(normalize(normalMatrix*normal),normalize(-mv.xyz)));vY=position.y;gl_Position=projectionMatrix*mv;}',
         fragmentShader:'uniform vec3 uCol;uniform float uLen;varying float vE,vY;void main(){float u=-vY/uLen;gl_FragColor=vec4(uCol*pow(vE,2.5)*pow(1.-u,1.8)*smoothstep(0.,0.03,u)*0.22,1.);}'}));
       m.quaternion.setFromUnitVectors(new THREE.Vector3(0,-1,0),dir);m.frustumCulled=false;return m;};
     const anti=SUN.clone().negate();
     g.add(tail(2500,26000,120000,0xd8c8a8,anti.clone().add(new THREE.Vector3(0.25,0,0.2)).normalize()));
     g.add(tail(1200,7000,190000,0x5a8cff,anti));
     const jets=[];for(let i=0;i<3;i++){const j=new THREE.Mesh(new THREE.ConeGeometry(500,6000,10,1,true),new THREE.MeshBasicMaterial({color:0xcfe0ff,transparent:true,opacity:0.25,
       blending:THREE.AdditiveBlending,depthWrite:false}));j.geometry.translate(0,-3000,0);
       const d=SUN.clone().add(new THREE.Vector3(Math.sin(i*2.1),Math.cos(i*1.7),Math.sin(i*3.3)).multiplyScalar(0.5)).normalize();
       j.quaternion.setFromUnitVectors(new THREE.Vector3(0,-1,0),d);g.add(j);jets.push(j);}
     g.userData.tick=t=>{jets.forEach((j,i)=>{j.material.opacity=0.18+0.12*Math.sin(t*1.3+i*2);});coma.material.opacity=0.32+0.04*Math.sin(t*0.4);};
     return g;});}

  // ---- the habitats: two cylinders turning against each other, each with three windows and three mirrors ----
  {const L=9000,Rh=1500;
   target('The habitats','A pair of rebel habitats, cylinders 9 km long turning against each other for their gravity, a million people between them. 95 km off.',
     at(95000,2.45),6000,4e13,4e20,95,()=>{
     const g=new THREE.Group(),land=phong(0x4a5a3c),glass=new THREE.MeshBasicMaterial({color:0x4a6a90}),dark=phong(0x3a3a3e),mir=phong(0xb8c4d0,{specular:0xffffff,shininess:90});
     const spins=[];
     for(const [ox,dir] of [[-2600,1],[2600,-1]]){
       const c=new THREE.Group(),P=[];c.position.x=ox;
       for(let k=0;k<6;k++)P.push(new THREE.Mesh(new THREE.CylinderGeometry(Rh,Rh,L,8,1,true,k*Math.PI/3,Math.PI/3),k%2?glass:land));
       for(let i=0;i<=9;i++){const r=new THREE.Mesh(new THREE.TorusGeometry(Rh+20,30,6,48),dark);r.rotation.x=Math.PI/2;r.position.y=-L/2+i*L/9;P.push(r);}
       for(const y of [-L/2,L/2]){const cap=new THREE.Mesh(new THREE.SphereGeometry(Rh,24,10,0,Math.PI*2,0,Math.PI/2),dark);cap.position.y=y;if(y<0)cap.rotation.x=Math.PI;P.push(cap);
         const sp=new THREE.Mesh(new THREE.CylinderGeometry(160,160,900,12),dark);sp.position.y=y+Math.sign(y)*1500;P.push(sp);}
       for(let k=0;k<3;k++){const a=(k*2+1)*Math.PI/3+Math.PI/6,h=new THREE.Group();h.rotation.y=-a;
         const m=new THREE.Mesh(new THREE.BoxGeometry(30,L,Rh*1.0),mir);m.geometry.translate(0,0,Rh*0.5);m.position.set(Rh,0,0);
         m.rotation.y=0;const hinge=new THREE.Group();hinge.position.set(Rh,-L/2,0);m.position.set(0,L/2,0);m.rotation.z=0;hinge.add(m);hinge.rotation.z=-0.35;h.add(hinge);c.add(h);}
       // the windows' light from inside: lit flecks of towns
       const rnd=mkRng(95+ox);for(let i=0;i<120;i++){const k=Math.floor(rnd()*3)*2+1,a=(k+rnd())*Math.PI/3,w=new THREE.Mesh(new THREE.BoxGeometry(20,40,20),lit);
         w.position.set(Math.sin(a)*(Rh-10),(rnd()-0.5)*L*0.9,Math.cos(a)*(Rh-10));P.push(w);}
       fold(c,P);g.add(c);spins.push([c,dir]);}
     const truss=new THREE.Mesh(new THREE.BoxGeometry(5200,200,200),dark);truss.position.y=-L/2-1500;g.add(truss);
     const t2=truss.clone();t2.position.y=L/2+1500;g.add(t2);
     g.rotation.set(0.5,0,-0.4);
     g.userData.tick=t=>{for(const [c,d] of spins)c.rotation.y=d*t*0.06;};
     return g;});}

  // ---- the relay: a mast, a dish turned on the fleet, solar wings and a beacon ----
  {target('The relay','The rebels\' signal relay: a mast 2 km tall, a dish 1.2 km across, solar wings and a beacon. 28 km off.',
     at(28000,-2.4),1300,2e9,2e16,47,()=>{
     const g=new THREE.Group(),P=[],tr=phong(0x9a948a),dark=phong(0x2e2c2a),pan=phong(0x1c2a44,{specular:0x6a80a0,shininess:60});
     for(const [x,z] of [[-60,-60],[60,-60],[60,60],[-60,60]]){const m=new THREE.Mesh(new THREE.BoxGeometry(14,2000,14),tr);m.position.set(x,0,z);P.push(m);}
     for(let i=0;i<=20;i++){const y=-1000+i*100;for(const [a,b] of [[[-60,-60],[60,-60]],[[60,-60],[60,60]],[[60,60],[-60,60]],[[-60,60],[-60,-60]]]){
       const m=new THREE.Mesh(new THREE.BoxGeometry(Math.hypot(b[0]-a[0],b[1]-a[1]),8,8),tr);m.position.set((a[0]+b[0])/2,y,(a[1]+b[1])/2);m.rotation.y=-Math.atan2(b[1]-a[1],b[0]-a[0]);P.push(m);}}
     const dish=lathe(THREE,[[10,0],[200,25],[420,90],[600,190]],32,phong(0xc8ccd0,{side:THREE.DoubleSide,flatShading:false}));
     dish.rotation.z=-Math.PI/2;dish.position.set(80,900,0);P.push(dish);
     const feed=new THREE.Mesh(new THREE.CylinderGeometry(6,6,520,6),dark);feed.rotation.z=Math.PI/2;feed.position.set(80+300,900,0);P.push(feed);
     for(const k of [-1,1])for(const y of [-600,-200]){const w=new THREE.Mesh(new THREE.BoxGeometry(80,10,900),pan);w.position.set(0,y,k*560);P.push(w);
       const a=new THREE.Mesh(new THREE.BoxGeometry(10,10,1000),tr);a.position.set(0,y,k*500);P.push(a);}
     const hab=new THREE.Mesh(new THREE.BoxGeometry(200,240,200),dark);hab.position.y=-1100;P.push(hab);
     for(let i=0;i<12;i++){const w=new THREE.Mesh(new THREE.BoxGeometry(12,12,4),lit);w.position.set(-80+i*14,-1100,101);P.push(w);}
     fold(g,P);
     const bc=new THREE.Mesh(new THREE.SphereGeometry(30,8,6),new THREE.MeshBasicMaterial({color:0xff3020}));bc.position.y=1040;g.add(bc);
     const bs=new THREE.Sprite(new THREE.SpriteMaterial({map:glowTex,color:0xff4030,transparent:true,blending:THREE.AdditiveBlending,depthWrite:false}));bs.position.y=1040;bs.scale.setScalar(600);g.add(bs);
     g.userData.tick=t=>{const on=(t%2)<0.3;bc.visible=on;bs.material.opacity=on?1:0.05;};
     return g;},{face:true});}

  // ---- the ice moon ----
  {const R=45000,b=bodyBind(R,1600);
   target('The ice moon','An ice moon 90 km across, 300 km off: water ice over an ocean, its surface cracked into bands, plumes at its south pole.',
     at(300000,-0.2),R,b.M,b.E,909,()=>{
     const g=new THREE.Group();g.add(rockBody(R,909,{seg:170,craters:28,bands:16,lump:0.006,colour:[0.84,0.92,1.04]}));
     const pl=[];for(let i=0;i<4;i++){const j=new THREE.Mesh(new THREE.ConeGeometry(4000,30000,12,1,true),new THREE.MeshBasicMaterial({color:0xcfe4ff,transparent:true,opacity:0.12,
       blending:THREE.AdditiveBlending,depthWrite:false,side:THREE.DoubleSide}));j.geometry.translate(0,-15000,0);
       const d=new THREE.Vector3(Math.sin(i*1.6)*0.25,-1,Math.cos(i*1.6)*0.25).normalize();j.quaternion.setFromUnitVectors(new THREE.Vector3(0,-1,0),d);
       j.position.copy(d).multiplyScalar(R*0.98);g.add(j);pl.push(j);}
     g.userData.tick=t=>{pl.forEach((j,i)=>{j.material.opacity=0.035+0.025*Math.sin(t*0.7+i*1.9);});};
     g.rotation.z=0.25;return g;});}

  list.sort((x,y)=>x.dist-y.dist);   // nearest first, as the list on the page shows them
  // the targets' own motions (lights, spin, plumes), in display time
  animHooks.push(now=>{const t=now/1000;for(const T of list)if(T.alive&&T.tick)T.tick(t);});

  return {list,
    reset(){for(const T of list)T.build();},
    frame(dtPhys){for(const T of list)T.frame(dtPhys);},
    pickables:()=>list.map(T=>T.pick)};
}
