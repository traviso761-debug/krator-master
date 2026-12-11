// ---------- the Dyson page's kit ----------
// What the three stages share: a builder that bakes boxes and cylinders into one vertex-coloured geometry (so a
// machine is one draw call, and an instanced fleet of them is one more), a soft glow, labels that stay the same size
// on the screen, a chart panel, and the year bar along the foot of the screen that every stage reads.
export function makeKit(THREE){
  // ---- the builder ----
  // B.box(w,h,d, x,y,z, colour, {rx,ry,rz}) and friends push parts; B.geo() bakes them: positions, normals and a
  // colour per vertex, no index. A part's rotation is applied before its position, about its own centre.
  function builder(){
    const parts=[];const m=new THREE.Matrix4(),q=new THREE.Quaternion(),e=new THREE.Euler(),v=new THREE.Vector3(),s=new THREE.Vector3(1,1,1);
    const add=(g,x,y,z,c,o={})=>{e.set(o.rx||0,o.ry||0,o.rz||0,o.order||'XYZ');q.setFromEuler(e);v.set(x,y,z);
      if(o.s)s.set(o.s[0],o.s[1],o.s[2]);else s.set(1,1,1);m.compose(v,q,s);
      const gg=g.index?g.toNonIndexed():g.clone();gg.applyMatrix4(m);parts.push([gg,new THREE.Color(c)]);return B;};
    const B={
      box:(w,h,d,x,y,z,c,o)=>add(new THREE.BoxGeometry(w,h,d),x,y,z,c,o),
      cyl:(rt,rb,h,seg,x,y,z,c,o)=>add(new THREE.CylinderGeometry(rt,rb,h,seg||12,1,!!(o&&o.open)),x,y,z,c,o),
      sphere:(r,x,y,z,c,o)=>add(new THREE.SphereGeometry(r,(o&&o.seg)||14,(o&&o.seg)?Math.round(o.seg*0.6):9),x,y,z,c,o),
      torus:(r,t,x,y,z,c,o)=>add(new THREE.TorusGeometry(r,t,(o&&o.rs)||6,(o&&o.ts)||20),x,y,z,c,o),
      cone:(r,h,seg,x,y,z,c,o)=>add(new THREE.ConeGeometry(r,h,seg||12),x,y,z,c,o),
      geom:(g,x,y,z,c,o)=>add(g,x,y,z,c,o),
      // a beam from a to b (each [x,y,z]), square in section
      beam:(a,b,t,c)=>{const dx=b[0]-a[0],dy=b[1]-a[1],dz=b[2]-a[2],L=Math.hypot(dx,dy,dz);if(L<1e-6)return B;
        const g=new THREE.BoxGeometry(t,L,t);const dir=new THREE.Vector3(dx,dy,dz).normalize();
        const qq=new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(0,1,0),dir);
        const mm=new THREE.Matrix4().compose(new THREE.Vector3((a[0]+b[0])/2,(a[1]+b[1])/2,(a[2]+b[2])/2),qq,new THREE.Vector3(1,1,1));
        const gg=g.toNonIndexed();gg.applyMatrix4(mm);parts.push([gg,new THREE.Color(c)]);return B;},
      get count(){return parts.length;},
      geo(){let n=0;for(const [g] of parts)n+=g.attributes.position.count;
        const P=new Float32Array(n*3),N=new Float32Array(n*3),C=new Float32Array(n*3);let o=0;
        for(const [g,c] of parts){const p=g.attributes.position,nn=g.attributes.normal;
          for(let i=0;i<p.count;i++){P[o*3]=p.getX(i);P[o*3+1]=p.getY(i);P[o*3+2]=p.getZ(i);
            N[o*3]=nn.getX(i);N[o*3+1]=nn.getY(i);N[o*3+2]=nn.getZ(i);C[o*3]=c.r;C[o*3+1]=c.g;C[o*3+2]=c.b;o++;}
          g.dispose();}
        const out=new THREE.BufferGeometry();out.setAttribute('position',new THREE.BufferAttribute(P,3));
        out.setAttribute('normal',new THREE.BufferAttribute(N,3));out.setAttribute('color',new THREE.BufferAttribute(C,3));
        out.computeBoundingSphere();parts.length=0;return out;}};
    return B;}
  const vmat=(o={})=>new THREE.MeshLambertMaterial(Object.assign({vertexColors:true},o));
  // a baked mesh, with a card on it
  const mesh=(geo,mat,info)=>{const m=new THREE.Mesh(geo,mat||vmat());if(info)m.userData.info=info;return m;};

  // ---- glow ----
  const soft=(()=>{const c=document.createElement('canvas');c.width=c.height=64;const g=c.getContext('2d'),gr=g.createRadialGradient(32,32,0,32,32,32);
    gr.addColorStop(0,'rgba(255,255,255,1)');gr.addColorStop(0.3,'rgba(255,255,255,0.5)');gr.addColorStop(1,'rgba(255,255,255,0)');g.fillStyle=gr;g.fillRect(0,0,64,64);return new THREE.CanvasTexture(c);})();
  const glow=(col,s,op=1)=>{const sp=new THREE.Sprite(new THREE.SpriteMaterial({map:soft,color:col,transparent:true,opacity:op,depthWrite:false,blending:THREE.AdditiveBlending}));sp.scale.setScalar(s);sp.userData.noWire=true;return sp;};

  // ---- labels: a dark plate with a copper edge, the same size on the screen however far off ----
  function label(t){const c=document.createElement('canvas');c.height=64;let g=c.getContext('2d');g.font='26px Georgia, serif';
    const w=Math.min(720,Math.ceil(g.measureText(t).width)+32);c.width=w;g=c.getContext('2d');g.fillStyle='rgba(12,10,8,0.84)';g.fillRect(0,0,w,64);
    g.fillStyle='#d8803a';g.fillRect(0,0,6,64);g.fillStyle='#f0e6d6';g.font='26px Georgia, serif';g.textBaseline='middle';g.fillText(t,18,33,w-24);
    const s=new THREE.Sprite(new THREE.SpriteMaterial({map:new THREE.CanvasTexture(c),depthTest:false,transparent:true,sizeAttenuation:false}));
    s.scale.set(0.3*w/640,0.03,1);s.center.set(0,0.5);s.renderOrder=10;s.userData.noWire=true;return s;}

  // ---- the chart panel, top right ----
  const chartBox=document.createElement('div');
  chartBox.style.cssText='position:fixed;right:12px;top:52px;width:min(330px,calc(100vw - 32px));padding:8px 10px 6px;box-sizing:border-box;background:rgba(12,10,8,.86);border-left:3px solid #d8803a;color:#f0e6d6;font:12px/1.4 Georgia,serif;display:none;z-index:7;pointer-events:none';
  const chartTitle=document.createElement('div'),chartCv=document.createElement('canvas'),chartNote=document.createElement('div');
  chartCv.width=620;chartCv.height=260;chartCv.style.cssText='width:100%;height:auto;display:block;margin:4px 0';chartNote.style.color='#c0b4a0';
  chartBox.append(chartTitle,chartCv,chartNote);document.body.appendChild(chartBox);
  let chartOn=true;
  const chart={g:chartCv.getContext('2d'),w:620,h:260,
    show(title,note){chartTitle.textContent=title;chartNote.textContent=note||'';chartBox.style.display=chartOn?'block':'none';},
    note(t){if(chartNote.textContent!==t)chartNote.textContent=t;},
    hide(){chartBox.style.display='none';},
    toggle(){chartOn=!chartOn;chartBox.style.display=chartOn&&chartTitle.textContent?'block':'none';},
    get on(){return chartOn;}};

  // ---- the year bar ----
  const bar=document.createElement('div');
  bar.style.cssText='position:fixed;left:50%;transform:translateX(-50%);bottom:calc(var(--barh,56px) + 10px);width:min(620px,calc(100vw - 24px));box-sizing:border-box;display:flex;gap:10px;align-items:center;padding:7px 12px;background:rgba(12,10,8,.86);border-left:3px solid #d8803a;color:#f0e6d6;font:13px Georgia,serif;z-index:8';
  const play=document.createElement('button');play.type='button';play.textContent='▶';play.title='Run the years';
  play.style.cssText='background:#2a2018;color:#f0e6d6;border:1px solid #8a5a30;border-radius:2px;width:34px;height:28px;cursor:pointer;font:14px Georgia,serif';
  const range=document.createElement('input');range.type='range';range.min='0';range.step='0.01';range.style.cssText='flex:1;accent-color:#d8803a';range.setAttribute('aria-label','Year');
  const yl=document.createElement('div');yl.style.cssText='min-width:190px;text-align:right;white-space:nowrap';
  // the slider, and a row of year marks under it (the model places them: the scale is not even)
  const track=document.createElement('div');track.style.cssText='flex:1;position:relative;display:flex;flex-direction:column;gap:1px';
  range.style.width='100%';const ticks=document.createElement('div');ticks.style.cssText='position:relative;height:13px;font:11px Georgia,serif;color:#c0b4a0';
  track.append(range,ticks);
  bar.append(play,track,yl);document.body.appendChild(bar);

  return {builder,vmat,mesh,soft,glow,label,chart,yearBar:{bar,play,range,ticks,label:yl}};
}

// the ground under a point on a polyline, and the polyline's length: a path the haulers and the ore drive along
export function polyline(pts){
  const L=[0];for(let i=1;i<pts.length;i++)L.push(L[i-1]+Math.hypot(pts[i][0]-pts[i-1][0],pts[i][1]-pts[i-1][1],pts[i][2]-pts[i-1][2]));
  const total=L[L.length-1];
  function at(s,out){s=((s%total)+total)%total;let i=1;while(i<L.length-1&&L[i]<s)i++;const a=pts[i-1],b=pts[i],f=(s-L[i-1])/((L[i]-L[i-1])||1);
    out[0]=a[0]+(b[0]-a[0])*f;out[1]=a[1]+(b[1]-a[1])*f;out[2]=a[2]+(b[2]-a[2])*f;out[3]=Math.atan2(-(b[2]-a[2]),b[0]-a[0]);
    out[4]=Math.atan2(b[1]-a[1],Math.hypot(b[0]-a[0],b[2]-a[2]));return out;}
  return {pts,total,at};
}
