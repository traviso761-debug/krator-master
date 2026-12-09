/* ================================================================= YS: the Order's chapterhouse, drawn (ys_hall_chapter)
   [draw] The reef-scriptorium's record (87hr, YSHALL: a KHALL.spec) drawn by the Vernacular helper layer's chapter drawer
   (kits/iziz-vernacular/extra/87hc, vncDraw, read in place) in Ys's dress (core/hall PLAN-CHAPTERHOUSES.md, HM-17b): the ranges in
   calcareous shell on a barnacled socle under shell barrel vaults with glass lenses on their crowns, a porous skin of lipped round
   windows in nacre rings, a nacre inlay band under the vaults, bone door frames; the drum hall a conch body (shell with two helical
   ribs) grown on an Ancient host (board-formed concrete fins round its foot); nacre-pale pylons with nacre inlay on their flanks;
   a scallop fan over the parabolic gate (above its crown: the arch stays whole); the forecourt's pool a tide pool (a ring of
   barnacled boulders on a coping of the Order's blue mosaic, anemones in the water); and the tower an urchin spire: a round shell
   shaft rising from a square socle to a violet nacre urchin test bristling with bone spines, an apical disc on which the drawer stands the
   Order's bell and its aerial. The cone keeps the Order's terracotta (the owner's answer to question 3).
   Ys's own materials (60-hyk-mat.js, bound to the library by 79z-ys-matlib.js): the shell, barnacle, mosaic and concrete are cloned
   here with world-unit UVs (69a vWorldUV) because the drawer stretches one box over a whole wall; the nacre, bone and lips are Ys's
   instanced pieces as they are.
   o.v, o.seed, o.node, o.cut ('ground' | 'upper'). Seeds 38951-38999 (the halls' block). */
const YSH_MAT=(()=>{const w=(m,K)=>{const c=m.clone();c.color=new THREE.Color(0xffffff);c.side=THREE.FrontSide;return vWorldUV(c,K);};
 return{shell:w(MAT.hkShellI,.25),barn:w(MAT.hkBarnI,.25),mosaic:w(MAT.hkMosaicI,.25),anc:w(MAT.concrete,1/6),
  water:new THREE.MeshStandardMaterial({color:0xffffff,roughness:.08,metalness:.25})};})();
kdef('yshShell',new THREE.BoxGeometry(1,1,1),YSH_MAT.shell);
kdef('yshBarn',new THREE.BoxGeometry(1,1,1),YSH_MAT.barn);
kdef('yshMosaic',new THREE.BoxGeometry(1,1,1),YSH_MAT.mosaic);
kdef('yshAnc',new THREE.BoxGeometry(1,1,1),YSH_MAT.anc);
kdef('yshNacre',new THREE.BoxGeometry(1,1,1),MAT.hkNacreI);
/* a shell barrel vault: the upper half of a unit cylinder lying along x, base at y 0 (scale: length, rise, half span) */
kdef('yshVault',new THREE.CylinderGeometry(1,1,1,20,1,false,0,Math.PI).rotateZ(Math.PI/2),YSH_MAT.shell);
/* a tapering round shaft, base at y 0 (the urchin spire's) */
kdef('yshTaper',new THREE.CylinderGeometry(.8,1,1,28,1).translate(0,.5,0),YSH_MAT.shell);
kdef('yshDiscS',new THREE.CylinderGeometry(1,1,1,36,1).translate(0,.5,0),YSH_MAT.shell);
kdef('yshDiscM',new THREE.CylinderGeometry(1,1,1,40,1).translate(0,.5,0),YSH_MAT.mosaic);
kdef('yshWater',new THREE.CylinderGeometry(1,1,1,40,1).translate(0,.5,0),YSH_MAT.water);
/* the urchin's test (nacre, centred) and a spine (base at y 0, tip at +y) */
kdef('yshTest',new THREE.SphereGeometry(1,28,16),MAT.hkNacreI);
kdef('yshSpine',new THREE.ConeGeometry(1,1,6).translate(0,.5,0),MAT.hkBoneI);
kdef('yshRingN',new THREE.TorusGeometry(1,.06,6,40).rotateX(Math.PI/2),MAT.hkNacreI);
/* the scallop fan: a vertical half disc, its flat edge on y 0, thickness along z (scale: radius, radius, thickness) */
kdef('yshFan',new THREE.CylinderGeometry(1,1,1,24,1,false,Math.PI/2,Math.PI).rotateX(Math.PI/2),YSH_MAT.shell);
/* a lit round window's glow (unlit, tinted) */
kdef('yshGlow',new THREE.CircleGeometry(1,20),MAT.hkGlow);
/* the conch drum (vncDraw's D.drum): a unit drum whose shell runs in two helical ribs, the grooves pressed in (never out, so the
   drawer's relief rings, round windows and door stand on its face); the cut drum's open low wall the same, open */
function yshConchGeo(open){const g=new THREE.CylinderGeometry(1,1,1,72,open?2:28,open).translate(0,.5,0),P=g.attributes.position;
 for(let i=0;i<P.count;i++){const x=P.getX(i),y=P.getY(i),z=P.getZ(i),r=Math.hypot(x,z);if(r<.999)continue;
  const a=Math.atan2(x,z),rib=Math.pow(.5+.5*Math.sin(a*2+y*Math.PI*4.4),5),k=1-.032*(1-rib);P.setX(i,x*k);P.setZ(i,z*k);}
 g.computeVertexNormals();return g;}
kdef('yshConch',yshConchGeo(false),YSH_MAT.shell);
kdef('yshConchO',yshConchGeo(true),YSH_MAT.shell);
const YSH_DRESS={seed:38951,
 it:{wall:'yshShell',inner:'vPlaster',plinth:'yshBarn',yard:'yshShell',shed:'yshShell',earth:'vClayB'},
 cols(H){return{wall:vC(0xf3ece0),inner:vC(0xf1e9d8),em:vC(H.style.emblem),band:vC(0xf4f0ea),white:vC(0xf6efe2),stone:vC(0xcdc8bd),dark:vC(0x2a2622),
  tim:vC(0xe9e0cc),gold:vC(0xd8c890),earth:vC(0xa88a6a),straw:vC(0xc8b070),bronze:vC(0x9a7a3a),iron:vC(0x3a3634),roof:vC(0xe9d9c2),anc:vC(0xffffff),
  nacre:vC(0xf4f0ea),coral:vC(0xe8a08c),teal:vC(0x3e9c96),urchin:vC(0x5b4060),spine:vC(0xeadcd6)};},
 /* a shell barrel vault along the range, its crown set with glass lenses */
 roof(x,y,z,w,d,ry,col,H,g){const rise=Math.min(2.2,d*.3),q=ry?qEuler(0,ry,0):null;kput('yshVault',[x,y,z],q,[w+.3,rise,d/2+.18],col.roof);
  const n=Math.max(1,Math.floor(w/3.2));for(let k=0;k<n;k++){const p=loc(x,z,-w/2+w*(k+.5)/n,0,ry);vBall('hkLens',p[0],y+rise-.04,p[1],.32,null,.2);}},
 /* a lipped round window: a nacre ring proud of the wall round a dark (or lit) disc */
 win(x,y,z,ry,w,h,col,H,slit){const r=Math.min(w,h)*(slit?.32:.55),yc=y+h/2,q=qEuler(0,ry,0),d=loc(x,z,0,.03,ry),l=loc(x,z,0,.08,ry);
  kput(vLit()&&!slit?'yshGlow':'hkDisc',[d[0],yc,d[1]],q,[r,r,1],vLit()&&!slit?vC(0xffd9a0):null);
  kput('hkLipN',[l[0],yc,l[1]],q,[r*1.12,r*1.12,r*1.6],col.nacre);},
 door(x,y,z,ry,w,h,col,H){vnDoor(x,y,z,ry,w,h,'hkTread',col.tim,col.dark,false);},
 drumWall:0xf6efe4,drum:{closed:'yshConch',open:'yshConchO'},pylon:0xe8e2ec,
 /* the nacre inlay band between two bone lines, under the vault, on every face */
 band(g,y,col,H,rich){for(const f of['N','S','E','W']){const ax=f==='N'||f==='S',x=f==='E'?g.x1:f==='W'?g.x0:(g.x0+g.x1)/2,z=f==='S'?g.z1:f==='N'?g.z0:(g.z0+g.z1)/2,l=(ax?g.x1-g.x0:g.z1-g.z0)+.12;
  vnhFace('hkTread',f,x,y-.78,z,l,.08,.07,0,col.tim);vnhFace('yshNacre',f,x,y-.7,z,l,.26,.05,0,col.nacre);vnhFace('hkTread',f,x,y-.44,z,l,.08,.07,0,col.tim);}},
 /* the urchin spire: a barnacled socle, a square shell shaft above the vaults, a round tapering shaft ringed in nacre, the violet
    urchin test (nacre) bristling with bone spines, and the apical disc on which the drawer stands the bell frame and the aerial */
 tower(t,col,H){const tx=(t.x0+t.x1)/2,tz=(t.z0+t.z1)/2,tw=t.x1-t.x0,pl=.45,ys=Math.min(t.h-7,10.2),R0=tw*.36,ru=tw*.41,rv=tw*.29,yc=t.h-rv-.15,y1=yc-rv*.55;
  vB('yshBarn',tx,pl,tz,tw+.2,.8,tw+.2,0,col.stone);vB('yshShell',tx,pl+.8,tz,tw,ys-pl-.8,tw,0,col.wall);
  vB('yshNacre',tx,ys-.5,tz,tw+.08,.26,tw+.08,0,col.nacre);vB('hkTread',tx,ys,tz,tw+.3,.2,tw+.3,0,col.tim);
  kput('yshTaper',[tx,ys+.2,tz],null,[R0,y1-ys-.2,R0],col.wall);
  for(const f of[.33,.7]){const yy=ys+.2+(y1-ys-.2)*f,rr=R0*(1-.2*f);kput('yshRingN',[tx,yy,tz],null,[rr+.02,1,rr+.02],col.nacre);}
  kput('yshTest',[tx,yc,tz],null,[ru,rv,ru],col.urchin);
  /* the spines: rings of latitude from 35 degrees under the equator to 30 over it, each spine along the test's outward normal */
  const up=new THREE.Vector3(0,1,0);let ring=0;
  for(const lat of[-35,-20,-5,10,22,30]){const f=lat*Math.PI/180,n=Math.round(17*Math.cos(f)),o=(ring++%2)*.5;
   for(let k=0;k<n;k++){const a=(k+o)/n*Math.PI*2,cx=Math.cos(f)*Math.sin(a),cz=Math.cos(f)*Math.cos(a),sy=Math.sin(f);
    const dir=new THREE.Vector3(cx/ru,sy/rv,cz/ru).normalize(),len=1.8+rng()*1.0,th=.08+rng()*.03;
    kput('yshSpine',[tx+cx*ru*.97,yc+sy*rv*.97,tz+cz*ru*.97],new THREE.Quaternion().setFromUnitVectors(up,dir),[th,len,th],col.spine);}}
  kput('yshDiscS',[tx,t.h-.36,tz],null,[tw*.47,.36,tw*.47],col.wall);kput('yshRingN',[tx,t.h-.18,tz],null,[tw*.47+.02,2.4,tw*.47+.02],col.nacre);},
 /* the tide pool: a coping of the Order's blue mosaic, the water, a ring of barnacled boulders, anemones and an urchin */
 pool(p,col,H){kput('yshDiscM',[p.x,0,p.z],null,[p.r+.3,.22,p.r+.3],vC(0x2a56a8));kput('yshWater',[p.x,0,p.z],null,[p.r-.1,.26,p.r-.1],vC(0x2f8a86));
  const n=13;for(let k=0;k<n;k++){const a=(k+.5)/n*Math.PI*2+rng()*.2,rr=p.r+.1+rng()*.25,s=.32+rng()*.3;
   vBall('hkBarnB',p.x+Math.sin(a)*rr,.12+s*.25,p.z+Math.cos(a)*rr,s,col.stone,s*.62);}
  for(let k=0;k<5;k++){const a=k/5*Math.PI*2+.6,rr=p.r*.55;vBall('hkBall',p.x+Math.sin(a)*rr,.26,p.z+Math.cos(a)*rr,.16,k%2?col.coral:col.teal,.1);}
  vBall('hkBall',p.x+.4,.26,p.z-.5,.2,col.dark,.14);},
 court(F,col,H,cutLv){const Cp=F.chapter,dr=Cp.drum,g=F.gate,gx=(g.x0+g.x1)/2,pl=F.heights.plinth;
  /* the Ancient host: board-formed concrete fins round the drum's foot, clear of its door, under its relief ring */
  if(cutLv!==0){const n=10;for(let k=0;k<n;k++){const a=(k+.5)/n*Math.PI*2;if(Math.cos(a)>.9)continue;
   vB('yshAnc',dr.x+Math.sin(a)*(dr.r+.42),pl*.6,dr.z+Math.cos(a)*(dr.r+.42),.5,dr.h*.34+pl*.4,1.0,a,col.anc);}}
  if(cutLv==null||cutLv===0){
   /* nacre inlay on the outer flanks of the gate's pylons */
   for(const sx of[-1,1]){const px=gx+sx*(g.w/2+.7);vB('yshNacre',px+sx*.72,.6,g.z-.3,.05,g.h,.8,0,col.nacre);}
   /* the scallop fan over the parabolic arch, its foot on the arch's crown, its ears in the pylons: ribs on both faces, a
      scalloped rim of shell beads */
   const fr=g.w/2+.15,fy=g.h-.25,fz=g.z-.3;kput('yshFan',[gx,fy,fz],null,[fr,fr,.22],col.roof);
   const nr=9;for(let k=0;k<nr;k++){const s=(k+.5)/nr*Math.PI;kput('hkTread',[gx+Math.cos(s)*fr*.5,fy+Math.sin(s)*fr*.5,fz],qEuler(0,0,s),[fr*.98,.09,.32],col.nacre);
    if(k<nr-1){const s2=(k+1)/nr*Math.PI;vBall('hkBall',gx+Math.cos(s2)*fr,fy+Math.sin(s2)*fr,fz,.12,col.roof);}}}}};
/* the Order's chapterhouse at Ys (HM-17b): KHALL.chapter in the Order's common form, drawn by vncDraw in this dress */
function yshDrawChapter(G,o){const v=o.v|0,H=o.hall||YSHALL.hall({node:o.node||'HM-17b',seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(38971,v,0)});
 const Hc=o.cut?Object.assign({},H,{id:H.id+'.'+o.cut}):H;G.userData.hall=Hc;vncDraw(G,YSHALL,Hc,YSH_DRESS,o);}
VERN.def({key:'ys_hall_chapter',name:'The Order\'s chapterhouse (the reef-scriptorium at Ys)',family:'The Order of Historians',w:40,d:50,h:20,
 tags:{culture:'hykkousoi',wealth:'civic',lit:true,role:'chapter',type:['civic','multi-family dwelling']},
 build:(G,o)=>{reseed(38971+(o.v|0));yshDrawChapter(G,o);}});
