// The Novacula: the shot. Fan work (see ship.js); the physics is in cage.js and is followed here, step by step.
//
//   idle     the cage stands wide (18 M) with its mirror OFF: an open lattice traps nothing, so the bomb is safe
//   prep     she turns to the target; the cage draws in to its operating radius and the mirror comes on
//   charge   from ONE photon (h-bar w, about 1e-28 J) the trapped mode grows by ln(1 + Z) a round trip; every joule
//            it gains is taken from the hole's spin (dJ = m dE / w), so a falls and the horizon slows, until w = m W_H
//            and growth stops by itself. chargeRun() integrates it; here it is played back at its real proportions,
//            slowed so that the 20-odd milliseconds take nine seconds (the clock says by how much)
//   fire     the bow cap of the cage folds open; the stored light leaves in about the time light takes to cross the
//            cage, as a single-cycle pulse. Its wavelength (2 pi r_m / 2.744, about 1.5 km) is larger than the aperture,
//            so it DIFFRACTS: what leaves is a wide cone, a shell of light expanding at c, its phase turning once round
//            the axis (the mode's m = 1). That is 'Beam: diffraction (physics)'. The default, 'Beam: focused (fiction)',
//            draws instead what the series wants and a weapon would: a beam out of the aperture, held on the target,
//            its light twisting round its axis (the mode's angular momentum), the energy streaming down it.
//   after    whatever the shell (or the beam) has crossed has received its share of the energy and is turned to plasma
//   relax    the aperture closes, the mirror goes off, the cage stands wide again
// The hole keeps the spin it lost: the next shot starts from there. Spin up feeds it back.
import {flashScreen} from '../starship/warpfx.js';
import {readHash} from '../core/hash.js';
import {chargeRun,optimumRm,thresholdRm,modeW,omegaH,MODE_M,PHYS} from './cage.js';
import {buildTargets} from './targets.js';

const clamp=(x,a,b)=>Math.max(a,Math.min(b,x));
const ss=(a,b,x)=>{const t=clamp((x-a)/(b-a),0,1);return t*t*(3-2*t);};
const sci=(j,d)=>{if(!(j>0))return '0';const e=Math.floor(Math.log10(j));return (j/Math.pow(10,e)).toFixed(d==null?1:d)+'e'+e;};
const ms=s=>s<1e-3?(s*1e6).toFixed(1)+' µs':s<1?(s*1e3).toFixed(2)+' ms':s.toFixed(2)+' s';
const km=m=>m>=10000?Math.round(m/1000).toLocaleString()+' km':(m/1000).toFixed(1)+' km';
const C=PHYS.C;

export function weapon(api,S){
  const {THREE,C:CF,scene,animHooks}=api;
  const B=S.B,st=B.st,Mm=B.M;
  const K=Object.assign({prep:3.5,charge:9,fire:4.5,after:5,relax:3},CF.weapon||{});
  const rmIdle=st.rmMax;
  const TG=buildTargets(api);
  const add=o=>new THREE.MeshBasicMaterial(Object.assign({transparent:true,blending:THREE.AdditiveBlending,depthWrite:false},o));

  // ---------- the caption ----------
  const cap=document.createElement('div');
  cap.style.cssText='position:fixed;left:50%;bottom:54px;transform:translateX(-50%);max-width:min(820px,94vw);z-index:6;'+
    'font:14px/1.45 Georgia,serif;color:#f0e2c0;background:rgba(10,8,20,.74);border:1px solid rgba(201,154,85,.55);'+
    'padding:8px 14px;border-radius:4px;text-align:center;pointer-events:none;opacity:0;transition:opacity .6s';
  document.body.appendChild(cap);
  let capUntil=0;
  const say=(s,sec)=>{cap.textContent=s;cap.style.opacity='1';capUntil=performance.now()/1000+(sec||7);};

  // ---------- aim ----------
  let aim=Math.max(0,TG.list.findIndex(T=>T.name==='The moon'));
  const aimYaw=()=>{const p=TG.list[aim].pos;return Math.atan2(-p.z,p.x);};
  const angDiff=(a,b)=>{let d=a-b;while(d>Math.PI)d-=2*Math.PI;while(d<-Math.PI)d+=2*Math.PI;return d;};

  // ---------- the operating cage, and what it would give ----------
  let rmOp=clamp(CF.ship&&CF.ship.cage||optimumRm(st.a,st.mass),st.rmMin,rmIdle-1);
  let preview=null;
  const refreshPreview=()=>{preview=chargeRun(st.a,st.mass,rmOp,Mm);};
  refreshPreview();

  // ---------- the shot's light ----------
  const fireG=new THREE.Group();scene.add(fireG);
  // the diffracted pulse: a cap of a sphere, its pole on the axis, expanding at c; drawn twice (front and back of the
  // pulse, half a wavelength apart). Its brightness: an Airy-like fall to the rim, the m = 1 phase turning round the axis
  // once a wavelength (the light carries the mode's angular momentum), and a softened 1/r^2.
  const shellU={uOp:{value:0},uTurn:{value:0},uRim:{value:1}};
  const shellMat=new THREE.ShaderMaterial({uniforms:shellU,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,side:THREE.DoubleSide,
    vertexShader:'varying vec3 vP;void main(){vP=position;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
    fragmentShader:`uniform float uOp,uTurn,uRim;varying vec3 vP;
void main(){vec3 p=normalize(vP);float th=acos(clamp(p.y,-1.,1.)),az=atan(p.z,p.x);
  float airy=pow(cos(1.5708*clamp(th/uRim,0.,1.)),2.);
  float ph=0.5+0.5*cos(az-uTurn);
  vec3 c=mix(vec3(0.45,0.55,1.),vec3(1.,0.95,0.9),ph*airy);
  gl_FragColor=vec4(c*uOp*airy*(0.35+0.65*ph*ph),1.);}`});
  let shellA=null,shellB=null,thetaH=1;
  function makeShells(th){
    for(const s of [shellA,shellB])if(s){fireG.remove(s);s.geometry.dispose();}
    const g=new THREE.SphereGeometry(1,96,32,0,Math.PI*2,0,th);
    shellA=new THREE.Mesh(g,shellMat);shellB=new THREE.Mesh(g,shellMat);
    for(const s of [shellA,shellB]){s.rotation.z=-Math.PI/2;s.frustumCulled=false;s.userData.noWire=true;fireG.add(s);}
    shellU.uRim.value=th;
  }
  // the focused beam (fiction): three shells of light round the axis, each bright at its middle and soft at its edge
  // (the edge factor is the angle between the surface and the eye, so a cylinder reads as a glowing column), with the
  // energy streaming outward in bands a wavelength apart and a helix of brighter light twisting along it
  const glowTex=(()=>{const c=document.createElement('canvas');c.width=c.height=128;const x=c.getContext('2d'),r=x.createRadialGradient(64,64,0,64,64,64);
    r.addColorStop(0,'rgba(255,255,255,1)');r.addColorStop(0.15,'rgba(255,255,255,0.7)');r.addColorStop(0.45,'rgba(255,255,255,0.15)');r.addColorStop(1,'rgba(255,255,255,0)');
    x.fillStyle=r;x.fillRect(0,0,128,128);return new THREE.CanvasTexture(c);})();
  const beam=new THREE.Group();fireG.add(beam);
  const beamGeo=new THREE.CylinderGeometry(1,1,1,48,1,true);beamGeo.translate(0,0.5,0);beamGeo.rotateZ(-Math.PI/2);
  const layer=(col,width,pow,op,hel)=>{const u={uCol:{value:new THREE.Color(col)},uOp:{value:0},uTime:{value:0},uLen:{value:1},uPow:{value:pow},uLam:{value:1500},uHel:{value:hel}};
    const m=new THREE.Mesh(beamGeo,new THREE.ShaderMaterial({uniforms:u,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,side:THREE.DoubleSide,
      vertexShader:`varying float vE,vX,vA;
void main(){vec4 mv=modelViewMatrix*vec4(position,1.);vec3 n=normalize(normalMatrix*normal);vE=abs(dot(n,normalize(-mv.xyz)));
  vX=position.x;vA=atan(position.z,position.y);gl_Position=projectionMatrix*mv;}`,
      fragmentShader:`uniform vec3 uCol;uniform float uOp,uTime,uLen,uPow,uLam,uHel;varying float vE,vX,vA;
void main(){float x=vX*uLen,k=6.2832/uLam;
  float core=pow(vE,uPow);
  float flow=0.65+0.35*sin(x*k*0.5-uTime*36.);
  float hel=pow(0.5+0.5*cos(vA-x*k+uTime*22.),6.)*uHel;
  float tip=smoothstep(0.,uLam*0.8,(1.-vX)*uLen);
  gl_FragColor=vec4(uCol*core*(flow+hel)*uOp*tip,1.);}`}));
    m.frustumCulled=false;m.userData.width=width;m.userData.op=op;beam.add(m);return m;};
  const beamL=[layer(0xffffff,0.12,1.2,2.2,0),layer(0xa8d4ff,0.38,2.,1.0,1.4),layer(0x7060ff,1.0,3.5,0.45,0.8)];
  const spr=(col,s)=>{const m=new THREE.Sprite(new THREE.SpriteMaterial({map:glowTex,color:col,transparent:true,opacity:0,blending:THREE.AdditiveBlending,depthWrite:false}));
    m.scale.setScalar(s);m.frustumCulled=false;return m;};
  const apFlare=spr(0xdfeaff,1),apStreak=spr(0xa8c8ff,1),head=spr(0xffffff,1),impact=spr(0xfff0d8,1),impactRing=spr(0x9fc4ff,1);
  fireG.add(apFlare,apStreak);scene.add(head,impact,impactRing);
  for(const o of [head,impact,impactRing])o.userData.noWire=true;
  const flash=new THREE.Mesh(new THREE.SphereGeometry(1,32,20),add({color:0xdde8ff,opacity:0}));flash.frustumCulled=false;fireG.add(flash);
  const fireLight=new THREE.PointLight(0xcfe0ff,0,30000,1.5);fireG.add(fireLight);
  fireG.traverse(o=>{o.userData.noWire=true;});

  // ---------- sound: made here, started only from a click ----------
  let AC=null;
  const audio=()=>{try{if(!AC)AC=new (window.AudioContext||window.webkitAudioContext)();if(AC.state==='suspended')AC.resume();}catch(e){AC=null;}return AC;};
  function noiseBuf(ac,sec){const b=ac.createBuffer(1,ac.sampleRate*sec,ac.sampleRate),d=b.getChannelData(0);
    let last=0;for(let i=0;i<d.length;i++){last=(last+0.04*(Math.random()*2-1))/1.04;d[i]=last*3.2;}return b;}
  function tone(ac,out,type,f0,f1,t0,t1,peak){const o=ac.createOscillator(),g=ac.createGain();o.type=type;
    o.frequency.setValueAtTime(f0,t0);o.frequency.exponentialRampToValueAtTime(f1,t1);g.gain.setValueAtTime(0.0001,t0);
    g.gain.exponentialRampToValueAtTime(peak,t0+(t1-t0)*0.85);g.gain.exponentialRampToValueAtTime(0.0001,t1+0.3);
    o.connect(g).connect(out);o.start(t0);o.stop(t1+0.4);}
  const sCharge=sec=>{const ac=AC;if(!ac)return;const t0=ac.currentTime,o=ac.createGain();o.gain.value=0.45;o.connect(ac.destination);
    tone(ac,o,'sawtooth',30,110,t0,t0+sec,0.16);tone(ac,o,'sine',200,1800,t0,t0+sec,0.03);tone(ac,o,'triangle',45,90,t0,t0+sec,0.2);};
  const sShot=()=>{const ac=AC;if(!ac)return;const tf=ac.currentTime,o=ac.createGain();o.gain.value=0.5;o.connect(ac.destination);
    const n=ac.createBufferSource(),g=ac.createGain(),f=ac.createBiquadFilter();n.buffer=noiseBuf(ac,4);f.type='lowpass';
    f.frequency.setValueAtTime(4000,tf);f.frequency.exponentialRampToValueAtTime(200,tf+1.5);g.gain.setValueAtTime(0.0001,tf);
    g.gain.linearRampToValueAtTime(1,tf+0.02);g.gain.exponentialRampToValueAtTime(0.0001,tf+3.5);n.connect(f).connect(g).connect(o);n.start(tf);
    tone(ac,o,'sine',70,24,tf,tf+3,0.8);};
  const sBoom=()=>{const ac=AC;if(!ac)return;const t0=ac.currentTime,n=ac.createBufferSource(),g=ac.createGain(),f=ac.createBiquadFilter();
    n.buffer=noiseBuf(ac,6);f.type='lowpass';f.frequency.value=160;g.gain.setValueAtTime(0.0001,t0);
    g.gain.exponentialRampToValueAtTime(0.8,t0+0.3);g.gain.exponentialRampToValueAtTime(0.0001,t0+5.5);n.connect(f).connect(g).connect(ac.destination);n.start(t0);};

  // ---------- the sequence ----------
  const SLOW=(()=>{const v=+(readHash().get('slow')||1);return Number.isFinite(v)&&v>0?Math.min(1,v):1;})();
  let phase=null,pt0=0,seqNow=0,lastNow=0,yaw=0;
  let run=null,Eout=0,fieldAtFire=0,slowF=1e4,collimated=true,firedAt=null,lastSample=0,hudCharge=null,dStop=0,hitOn=false;
  const go=p=>{phase=p;pt0=seqNow;};
  const apertureWorld=new THREE.Vector3(),fwd=new THREE.Vector3(),tmpV=new THREE.Vector3();

  function fire(withSound){
    if(phase)return;
    if(!TG.list[aim].alive){if(!pickNext()){say('Nothing left to fire at. New targets brings them back.',5);return;}}
    if(withSound)audio();
    if(!B.unstable(rmOp)){
      const opt=optimumRm(st.a,st.mass);
      if(opt>rmIdle-0.5){say('The hole turns at a = '+st.a.toFixed(3)+': a cage wide enough to hold a wave slower than its horizon would not fit in the ring. Spin it up first.',8);return;}
      rmOp=clamp(opt,st.rmMin,rmIdle-1);refreshPreview();
      say('A cage of that size would hold a wave faster than the horizon turns (w > m W_H): the hole would only absorb it. Using '+rmOp.toFixed(1)+' M instead.',6);
    }
    run=chargeRun(st.a,st.mass,rmOp,Mm);
    if(!run){say('No growth possible at this spin.',6);return;}
    B.setRm(rmOp);go('prep');
    if(!(capUntil>performance.now()/1000+1))say('Turning to '+TG.list[aim].name.replace(/^The /,'the ')+'. The cage draws in from '+st.rm.toFixed(0)+' M to '+rmOp.toFixed(1)+
      ' M and its mirror comes on: from now a wave inside it has nowhere to go.',K.prep);
  }
  function startCharge(){
    go('charge');lastSample=0;if(AC)sCharge(K.charge/SLOW);
    const perTrip=Math.exp((run.lnE1-run.lnE0)/Math.max(1,run.trips))-1;
    say('One photon: '+sci(PHYS.HBAR*run.omegaPhys)+' J at '+(run.omegaPhys/(2*Math.PI)/1e3).toFixed(0)+' kHz. Each time it meets the hole it comes back about '+
      (perTrip*100).toFixed(1)+' per cent stronger, paid for out of the hole\'s spin. In '+ms(run.secs)+' and '+Math.round(run.trips).toLocaleString()+
      ' round trips it grows by e^'+(run.lnE1-run.lnE0).toFixed(0)+', until the horizon has slowed to the wave and growth stops.',K.charge);
  }
  function startFire(){
    go('fire');Eout=run.joules(Math.exp(run.lnE1));fieldAtFire=st.field;firedAt={a:run.samples[0].a,mass:run.samples[0].M};
    // the diffraction cone: first zero of the Airy pattern, 1.22 lambda / D, D the aperture's diameter (the bow cap of
    // the cage, 0.6 of its radius either side of the axis); capped at a hemisphere
    const D=2*0.6*rmOp*Mm;thetaH=Math.min(Math.PI/2,1.22*run.lambda/D);makeShells(thetaH);
    const T=TG.list[aim];
    // the focused beam reaches its target 40 per cent into the shot and is held on it for the rest; the diffracted
    // shell takes the whole shot to cross the same distance
    slowF=(collimated?K.fire*0.4:K.fire)/((T.dist+T.radius*1.5)/C);
    st.hit=1;st.cool=1;st.arcs=1;
    dStop=Math.max(1,T.pos.distanceTo(apertureWorld)-T.radius*0.6);
    flashScreen(0.95,'210,225,255');if(AC)sShot();
    const v=(Eout/C)/(Mm*st.mass*PHYS.KG_PER_M);
    say('The aperture opens. '+sci(Eout)+' J leaves in '+ms(2*rmOp*Mm/C)+', a pulse one wavelength ('+km(run.lambda)+') long. '+
      (collimated?'Drawn as the focused beam, held on '+T.name.replace(/^The /,'the ')+': the fiction. ':'The wavelength is longer than the aperture, so it spreads: a cone '+(thetaH*180/Math.PI).toFixed(0)+' degrees each side of the axis. ')+
      'Recoil: '+sci(v,1)+' m/s on the ship and her hole (not drawn: she would be gone).',K.fire+2);
  }

  animHooks.push(now=>{
    const tn=now/1000,dt=Math.min(0.05,tn-(lastNow||tn));lastNow=tn;
    const sdt=dt*SLOW;seqNow+=sdt;
    let t=seqNow-pt0;
    // ---- aim: she turns on her hole ----
    const want=aimYaw(),turn=phase==='prep'?1.1:phase===null?0.35:0;
    yaw+=angDiff(want,yaw)*Math.min(1,sdt*turn);S.ship.rotation.y=yaw;
    // ---- prep ----
    if(phase==='prep'){
      st.mirror=Math.min(1,st.mirror+sdt*0.5);
      if(t>K.prep*0.6&&Math.abs(st.rm-rmOp)<0.08&&Math.abs(angDiff(want,yaw))<0.01&&st.mirror>0.99){startCharge();t=0;}
    }
    // ---- charge: the integrated run, played back ----
    if(phase==='charge'){
      const u=clamp(t/K.charge,0,1),tau=u*run.tau,sm=run.samples;
      let i=lastSample;while(i<sm.length-1&&sm[i+1].tau<=tau)i++;lastSample=i;
      const a=sm[i],b=sm[Math.min(sm.length-1,i+1)],f=b.tau>a.tau?clamp((tau-a.tau)/(b.tau-a.tau),0,1):0;
      const lnE=a.lnE+(b.lnE-a.lnE)*f;
      st.a=a.a+(b.a-a.a)*f;st.mass=a.M+(b.M-a.M)*f;
      st.field=clamp((lnE-run.lnE0)/(run.lnE1-run.lnE0),0,1);st.glow=Math.pow(st.field,3)*1.2;
      st.shake=ss(0.9,1,st.field)*0.8;st.ph+=sdt*(1.2+6*st.field);
      st.trem=ss(0.78,1,st.field);st.arcs=ss(0.55,0.95,st.field)*0.9;st.cool=0;
      hudCharge={tPhys:tau*Mm/C,trips:a.trips+(b.trips-a.trips)*f,E:run.joules(Math.exp(lnE)),slow:K.charge/run.secs/SLOW};
      if(u>=1){startFire();t=0;}
    }
    // ---- fire: the pulse leaves; it crosses whatever is in its way ----
    const firing=phase==='fire'||phase==='after';
    const tPhysNow=firing?(phase==='fire'?t:K.fire+t)/slowF:0;
    st.open=firing?Math.min(1,st.open+sdt*4):Math.max(0,st.open-sdt*0.7);
    if(firing){st.field=fieldAtFire*Math.exp(-tPhysNow/(rmOp*Mm/C));st.glow=st.field;st.shake=0;st.trem=0;
      st.arcs=Math.max(0,st.arcs-sdt*2.5);st.hit=Math.max(0,st.hit-sdt*1.5);}
    if(phase!=='charge'&&!firing){st.trem=Math.max(0,st.trem-sdt);st.arcs=Math.max(0,st.arcs-sdt*2);st.hit=Math.max(0,st.hit-sdt*1.5);}
    if(phase!=='charge')st.cool=Math.max(0,st.cool-sdt*(firing?0.05:0.12));
    S.ship.updateMatrixWorld(true);
    apertureWorld.set(rmOp*Mm*0.9,0,0).applyMatrix4(S.ship.matrixWorld);fwd.set(1,0,0).transformDirection(S.ship.matrixWorld);
    fireG.position.copy(apertureWorld);fireG.rotation.set(0,yaw,0);
    const front=C*tPhysNow;
    if(firing){
      const fade=phase==='after'?1-ss(0,K.after,t):1;
      flash.visible=true;flash.scale.setScalar(rmOp*Mm*(0.4+1.5*ss(0,0.25,t)));flash.material.opacity=phase==='fire'?Math.exp(-t*3)*0.9:0;
      fireLight.intensity=phase==='fire'?3*Math.exp(-t*1.5):0;
      if(!collimated){
        beam.visible=false;
        for(const [s,off] of [[shellA,0],[shellB,-run.lambda*0.5]]){if(!s)continue;const r=front+off;s.visible=r>10;s.scale.setScalar(Math.max(10,r));}
        // 1/r^2, softened: a shell that faded as it should would be gone a few kilometres out
        shellU.uOp.value=fade*clamp(Math.pow((rmOp*Mm*3)/Math.max(1,front),0.55),0.12,1.4);
        shellU.uTurn.value=-front/run.lambda*Math.PI*2;
      }else{
        if(shellA)shellA.visible=shellB.visible=false;
        // the beam: from the aperture to its front, or to the target's face once it is there; then held on that place
        const T=TG.list[aim],len=Math.max(1,Math.min(front,dStop)),w=0.6*rmOp*Mm;
        hitOn=front>=dStop;
        const hold=phase==='fire'?1:1-ss(0,1.1,t),thin=Math.sqrt(Math.max(0,hold));
        beam.visible=hold>0.01;
        for(const m of beamL){const u=m.material.uniforms;m.scale.set(len,w*m.userData.width*thin*(1+0.06*Math.sin(lastNow*47)),w*m.userData.width*thin);
          u.uLen.value=len;u.uOp.value=m.userData.op*hold*(phase==='fire'?ss(0,0.15,t):1);u.uTime.value=lastNow;u.uLam.value=run.lambda;}
        tmpV.copy(fwd).multiplyScalar(len).add(apertureWorld);
        head.position.copy(tmpV);head.material.opacity=hitOn?0:hold;head.scale.setScalar(w*3.2*(0.85+0.3*Math.random()));
        impact.position.copy(tmpV);impactRing.position.copy(tmpV);
        impact.material.opacity=hitOn?hold*(0.8+0.2*Math.random()):0;impact.scale.setScalar(T.radius*(1.4+0.5*Math.sin(lastNow*31))*thin+w*4);
        impactRing.material.opacity=hitOn?0.5*hold:0;impactRing.scale.setScalar(T.radius*(3+1.5*((lastNow*1.7)%1))*thin);
      }
      // the aperture's flare: a glow and a horizontal streak, while light is leaving
      {const on=collimated?(phase==='fire'?1:1-ss(0,1.1,t)):(phase==='fire'?Math.exp(-t*1.2):0),w=0.6*rmOp*Mm;
       apFlare.material.opacity=on;apFlare.scale.setScalar(w*(5+1.5*Math.sin(lastNow*23)));
       apStreak.material.opacity=on*0.8;apStreak.scale.set(w*40,w*1.1,1);}
      // what the light has reached receives its share of the energy
      for(const T of TG.list){
        if(!T.alive)continue;
        const d=T.pos.distanceTo(apertureWorld);
        if(front<d-T.radius)continue;
        let E=0;
        if(collimated){if(T===TG.list[aim]&&front>=dStop)E=Eout;}
        else{const dir=tmpV.copy(T.pos).sub(apertureWorld).normalize(),ang=Math.acos(clamp(dir.dot(fwd),-1,1)),half=Math.asin(Math.min(1,T.radius/d));
          if(ang<thetaH+half){const Om=2*Math.PI*(1-Math.cos(thetaH)),share=Math.min(1,Math.PI*T.radius*T.radius/(Om*d*d)),
            airy=Math.pow(Math.cos(1.5708*clamp(ang/thetaH,0,1)),2);E=Eout*share*Math.max(0.05,airy);}}
        if(E>0){T.hit(E);if(AC)sBoom();refreshList();
          say(T.name+': '+sci(E)+' J received, '+sci(E/T.ebind,0)+' times what it takes to destroy it. It does not break: it is turned to plasma, '+
            'leaving at '+(Math.min(C/3,Math.sqrt(2*E/T.massKg))/C).toFixed(2)+' c (capped: really nearer light speed).',7);}
      }
    }else{flash.visible=false;fireLight.intensity=0;beam.visible=false;if(shellA)shellA.visible=shellB.visible=false;
      apFlare.material.opacity=apStreak.material.opacity=head.material.opacity=impact.material.opacity=impactRing.material.opacity=0;}
    if(phase==='fire'&&t>=K.fire){go('after');t=0;}
    if(phase==='after'&&t>=K.after){go('relax');t=0;B.setRm(rmIdle);if(!TG.list[aim].alive)pickNext();
      say('Spent. The hole turns at a = '+st.a.toFixed(3)+' (from '+firedAt.a.toFixed(3)+') and weighs '+((1-st.mass/firedAt.mass)*100).toFixed(1)+
        ' per cent less: that is where the shot came from. The mirror goes off and the cage stands wide.',8);}
    if(phase==='relax'){st.mirror=Math.max(0,st.mirror-sdt*0.6);if(t>K.relax&&Math.abs(st.rm-rmIdle)<0.2){phase=null;refreshPreview();}}
    if(!phase){st.field=Math.max(0,st.field-sdt);st.glow=st.field;st.shake=0;st.mirror=Math.max(0,st.mirror-sdt*0.6);
      if(Math.abs(st.rmTo-rmIdle)>0.01)B.setRm(rmIdle);}
    st.ergo=0.55+0.45*Math.sqrt(Math.max(0,st.a));
    // ---- the spine's rings: lit while the cage is closed and charging ----
    const n=S.rings.length;
    S.rings.forEach((m,i)=>{let e=0;
      if(phase==='prep')e=ss(i/n*K.prep*0.7,i/n*K.prep*0.7+0.4,t);else if(phase==='charge')e=1;else if(phase==='fire')e=1-ss(0,0.6,t);
      m.material.emissive.setRGB(e*(1-0.3*st.field),e*(0.65+0.3*st.field),e*(0.25+0.75*st.field)).multiplyScalar(0.85+0.15*Math.sin(lastNow*30+i));});
    // ---- engines, and the recoil drawn as a kick (not as the speed she would really leave at) ----
    const burn=phase==='fire'?1-ss(0,K.fire,t):phase==='prep'?0.6:phase==='charge'?0.4+0.4*st.field:0;
    for(const g of S.glows){g.plume.scale.y=700+2000*burn;g.plume.material.opacity=0.2+0.3*burn;g.disc.material.color.setRGB(0.5+0.5*burn,0.69+0.31*burn,1);}
    const kick=phase==='fire'?-160*Math.exp(-t*1.1)*Math.sin(Math.min(Math.PI/2,t*20)):0;
    S.ship.position.set(Math.cos(yaw)*kick,0,-Math.sin(yaw)*kick);
    // ---- the cage, and the targets' fireballs in the shot's slowed time ----
    S.placeStruts();B.frame(lastNow,dt);
    TG.frame(sdt/slowF);
    if(lastNow>capUntil)cap.style.opacity='0';
  });

  // ---------- the address ----------
  {const h=readHash();
   if(h.has('target')){const v=(h.get('target')||'').toLowerCase(),n=+v;
     const i=v!==''&&Number.isFinite(n)?n:TG.list.findIndex(T=>T.name.toLowerCase().includes(v));if(i>=0&&i<TG.list.length)aim=i;}
   if(h.has('kill')){for(const v of (h.get('kill')||'').split(',')){const i=+v;if(TG.list[i])TG.list[i].hit(TG.list[i].ebind*1e6);}}
   yaw=aimYaw();S.ship.rotation.y=yaw;
   if(h.has('diffraction'))collimated=false;
   if(h.has('cage')){const v=+h.get('cage');if(Number.isFinite(v)){rmOp=clamp(v,st.rmMin,rmIdle-1);refreshPreview();}}
   if(h.has('spin')){const v=+h.get('spin');if(Number.isFinite(v)){st.a=clamp(v,0.05,0.998);refreshPreview();}}
   if(h.has('penrose'))setTimeout(()=>B.penrose(),(+(h.get('penrose')||1))*1000);
   if(h.has('spinup'))setTimeout(()=>B.spinUp(),(+(h.get('spinup')||1))*1000);
   // #fire[=s] fires (silently: a browser plays no sound before a click); #ft=<s> skips the turn and starts that far into
   // the charge (past its end, into the shot)
   if(h.has('fire')){const d=+(h.get('fire')||2),ft=+(h.get('ft')||0);
     setTimeout(()=>{fire(false);if(phase==='prep'&&ft>0){st.rm=rmOp;st.rmTo=rmOp;st.mirror=1;yaw=aimYaw();startCharge();
       pt0-=Math.min(ft,K.charge+0.001);}},(Number.isFinite(d)?d:2)*1000);}}

  // ---------- the controls, and the list of what is left ----------
  const label=(old,txt)=>{const b=[...document.querySelectorAll('#ui button')].find(e=>e.textContent===old);if(b)b.textContent=txt;return txt;};
  const shortName=T=>T.name.replace(/^The /,'');
  let tgtLabel='Target: '+shortName(TG.list[aim]);
  let beamLabel=collimated?'Beam: focused (fiction)':'Beam: diffraction (physics)';
  const panel=document.createElement('div');
  panel.style.cssText='position:fixed;right:12px;top:52px;z-index:5;min-width:210px;font:13px/1.35 Georgia,serif;color:#e8dcc0;'+
    'background:rgba(10,8,20,.62);border:1px solid rgba(201,154,85,.45);border-radius:4px;padding:6px 0;user-select:none';
  document.body.appendChild(panel);
  function refreshList(){
    const alive=TG.list.map((T,i)=>[T,i]).filter(([T])=>T.alive);
    panel.innerHTML='<div style="padding:0 10px 4px;color:#c99a55;letter-spacing:.08em;font-size:11px">TARGETS · '+alive.length+' LEFT</div>'+
      (alive.length?alive.map(([T,i])=>'<div data-i="'+i+'" style="padding:2px 10px;cursor:pointer;display:flex;justify-content:space-between;gap:14px;'+
        (i===aim?'background:rgba(201,154,85,.28);color:#ffe9b8':'')+'"><span>'+(i===aim?'▸ ':'')+shortName(T)+'</span><span style="opacity:.65">'+km(T.dist)+'</span></div>').join(''):
        '<div style="padding:2px 10px;opacity:.7">none: New targets</div>');
  }
  panel.addEventListener('click',e=>{const r=e.target.closest('[data-i]');if(!r)return;if(phase&&phase!=='relax')return;setAim(+r.dataset.i);});
  function setAim(i){aim=i;tgtLabel=label(tgtLabel,'Target: '+(TG.list[aim].alive?shortName(TG.list[aim]):'none'));refreshList();refreshPreview();}
  // the next target still standing, after the present one; false if there is none
  function pickNext(){for(let k=1;k<=TG.list.length;k++){const i=(aim+k)%TG.list.length;if(TG.list[i].alive){setAim(i);return true;}}setAim(aim);return false;}
  refreshList();
  if(!TG.list[aim].alive)pickNext();
  const describe=()=>{const p=preview,W=MODE_M*omegaH(st.a)/st.mass;
    if(!p)return 'Cage '+rmOp.toFixed(1)+' M: w = '+modeW(rmOp).toFixed(3)+' > m W_H = '+W.toFixed(3)+': safe, the hole would absorb it. Widen it.';
    return 'Cage '+rmOp.toFixed(1)+' M ('+Math.round(rmOp*Mm)+' m): w = '+modeW(rmOp).toFixed(3)+' < m W_H = '+W.toFixed(3)+
      '. It would grow from one photon to '+sci(p.joules(p.Esat))+' J in '+ms(p.secs)+', leaving the hole at a = '+p.samples[p.samples.length-1].a.toFixed(3)+'. '+
      'Wider: more energy, more slowly. Tighter: less, faster, until at '+thresholdRm(st.a,st.mass).toFixed(1)+' M it does not grow at all.';};
  const step=d=>{if(phase)return;rmOp=clamp(rmOp+d,st.rmMin,rmIdle-1);refreshPreview();say(describe(),9);};
  const buttons={
    'Fire':()=>fire(true),
    [tgtLabel]:()=>{if(phase&&phase!=='relax')return;if(!pickNext()){say('Nothing left to fire at. New targets brings them back.',4);return;}
      const T=TG.list[aim];say(T.name+': '+km(T.dist)+' off.',4);},
    'Widen cage':()=>step(1),
    'Tighten cage':()=>step(-1),
    [beamLabel]:()=>{if(phase==='fire'||phase==='after')return;collimated=!collimated;
      beamLabel=label(beamLabel,collimated?'Beam: focused (fiction)':'Beam: diffraction (physics)');
      say(collimated?'Focused: a beam out of the aperture, held on the target, as the story wants. Not what this cage could make: its light is longer than its aperture.':
        'Diffraction: what an aperture smaller than the wavelength really sends out, a wide cone. Everything in it is hit.',6);},
    'Penrose process':()=>{if(phase)return;B.penrose();
      say('Matter falls into the ergosphere and splits. One half drops into the hole on an orbit of negative energy (red); the other leaves with more energy than the whole had (gold). The difference is the hole\'s spin.',9);},
    'Spin up':()=>{if(phase)return;B.spinUp();setTimeout(refreshPreview,5000);
      say('Co-rotating matter fed in whole: it brings mass and angular momentum, and spins the hole back up towards a = 0.99.',7);},
    'New targets':()=>{if(phase==='fire'||phase==='after')return;TG.reset();setAim(aim);say('Targets restored: '+TG.list.length+' of them.',3);},
  };
  return {
    buttons,
    pick:TG.pickables(),
    hud:()=>{
      const T=TG.list[aim],base='a = '+st.a.toFixed(3)+' · M '+(st.mass*100).toFixed(1)+'% · ';
      if(phase==='prep')return base+'aiming at '+T.name.replace(/^The /,'')+' · cage '+st.rm.toFixed(1)+' → '+rmOp.toFixed(1)+' M · mirror '+Math.round(st.mirror*100)+'%';
      if(phase==='charge'&&hudCharge){const h=hudCharge;
        return base+'t = '+ms(h.tPhys)+' · '+Math.round(h.trips).toLocaleString()+' round trips · stored '+sci(h.E)+' J · shown '+Math.round(h.slow).toLocaleString()+'x slower';}
      if(phase==='fire'||phase==='after'){const tp=(phase==='fire'?seqNow-pt0:K.fire+seqNow-pt0)/slowF;
        return base+'t = +'+ms(tp)+' · light front '+km(C*tp)+' · shown '+Math.round(slowF/SLOW).toLocaleString()+'x slower';}
      if(phase==='relax')return base+'cage opening to '+rmIdle+' M · mirror off';
      if(!T.alive)return base+'no target: New targets';
      return base+'aim: '+T.name.replace(/^The /,'')+' '+km(T.dist)+' · cage idle, mirror off · operating '+rmOp.toFixed(1)+' M'+
        (preview?': '+sci(preview.joules(preview.Esat))+' J in '+ms(preview.secs):': SAFE (w > m W_H)');
    },
  };
}
