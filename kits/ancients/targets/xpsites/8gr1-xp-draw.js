// ================================================================= TARGET xpsites — two extraplanar sites of Greater Xanadu, drawn
// openworld/xanadu-sphere/PLAN-EXTRAPLANAR-SITES.md (X4, X5). The sites are core/delve records (core/delve/sites/31-delve-xanadu-xp.js,
// KDELVE.SITES.xanaduXP()); the guarded ruins' builder (targets/guarded/8gr0-guarded-draw.js, read in place) registers each in
// core/tags and draws its cells, openings, hazards, guardians, portal and finds. This fragment adds what that builder has no kind
// for, and decides nothing about where things go: the record says, this draws.
//  - THE TETHERED STORM: the mast above its 60 m foot (a tapering lattice to the crown at 120 m), the gallery's deck and the crown's
//    platform, the strike rail round the crown, the standing storm (a cloud cap pinned over the summit, its violet tint the solid's)
//    and one strike drawn as it lands; the fulgurites on the saddle.
//  - THE LONG MINUTE: the drum (the hall's walls dressed as a white drum, the round wall standing outside the room's box), the
//    Dawdler (a ring of bronze glyph drums round the tear on its frame, its leat's launder from the leat house), the Order's flag
//    line along the bench edge, and the held hunters frozen in their attack: the Crawler mid-rake, the Haloed's eyes open.
// Owed: the storm cell at its real size (kilometres) belongs to the volumetric weather on core/atmos; here it is a 420 m cap.
const XPS={stat:{strikes:0,drums:0,flags:0,held:0,cloud:0}};
function xpsSites(){const all=grSites();if(!all['gr-tether'])for(const s of KDELVE.SITES.xanaduXP())all[s.id]=s;return all;}
const XPS_BOLT=new THREE.MeshBasicMaterial({color:0xe8dcff}),XPS_GLOW=new THREE.MeshBasicMaterial({color:0xb090ff,transparent:true,opacity:.35,depthWrite:false});
const XPS_CLOUD=new THREE.MeshStandardMaterial({color:0x4a4458,roughness:1,metalness:0,transparent:true,opacity:.82,depthWrite:false});
const XPS_DRUM=new THREE.MeshStandardMaterial({color:0xa87a34,roughness:.45,metalness:.8});
const XPS_WHITE=new THREE.MeshStandardMaterial({color:0xe4e0d6,roughness:.9,metalness:0});
const XPS_FLAG=[0xd04030,0xe8c030,0x3070c0,0x30a050,0xf0f0f0];
// a segment between two points, as a thin cylinder (the bolt, the launder's rails)
function xpsRod(G,mat,a,b,r){const A=new THREE.Vector3(...a),B=new THREE.Vector3(...b),L=A.distanceTo(B);
 const m=mesh(new THREE.CylinderGeometry(r,r,L,6,1),mat,G,(a[0]+b[0])/2,(a[1]+b[1])/2,(a[2]+b[2])/2);
 m.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),B.sub(A).normalize());return m;}
// the held pose: the kit's attack clip advanced to the frame the wheel holds it at, once, at build time (no update runs after)
const XPS_HOLD={xp_crawler:1.25,xp_haloed:1.35};
function xpsHeld(fn){const XP=typeof KratorExtraplanar!=='undefined'?KratorExtraplanar:null;if(!XP)return fn();
 const b=XP.build;XP.build=function(k,o){const g=b.call(XP,k,o);if(XPS_HOLD[k]!=null){XP.attack(g);XP.update(g,XPS_HOLD[k],{ground:()=>0});XPS.stat.held++;}return g;};
 try{return fn();}finally{XP.build=b;}}

// ---------------------------------------------------------------- the Tethered Storm
function buildXpTether(scene,gx,gz,d){reseed(13101);const S=xpsSites()['gr-tether'],G=grBuild(scene,gx,gz,d,'gr-tether');
 const cell=id=>S.cells.find(c=>c.id===id),foot=cell('foot'),gal=cell('gallery'),cr=cell('crown');
 const X=gx+foot.at[0],Z=gz+foot.at[2],y0=foot.size[1],y1=cr.at[1],r0=foot.size[0]/2,r1=cr.size[0]/2-2.5;
 // the mast above the foot: four legs tapering from the foot's width to the crown's, braced every 6 m
 const rr=y=>r0+(r1-r0)*(y-y0)/(y1-y0);
 for(const [sx,sz] of [[-1,-1],[1,-1],[1,1],[-1,1]])beam('strutR',[X+sx*r0,y0,Z+sz*r0],[X+sx*r1,y1,Z+sz*r1],.32,.32);
 for(let y=y0+6;y<y1;y+=6){const r=rr(y);for(const [a,b] of [[[-r,-r],[r,-r]],[[r,-r],[r,r]],[[r,r],[-r,r]],[[-r,r],[-r,-r]]])
  beam('strutR',[X+a[0],y,Z+a[1]],[X+b[0],y,Z+b[1]],.18,.18);}
 // the gallery's deck at 60 m (its top at the cell's height, where its guardians stand) and its open rail
 kput('boxR',[X,gal.at[1]-.2,Z],null,[gal.size[0]+3,.4,gal.size[2]+3],null);
 for(let i=0;i<16;i++){const a=i/16*TAU,R=gal.size[0]/2+1.4;kput('strutR',[X+R*Math.cos(a),gal.at[1]+.55,Z+R*Math.sin(a)],null,[.08,1.1,.08],null);}
 // the crown: a platform, the strike rail round it (a ring of posts), the coil's housing at its middle
 kput('boxR',[X,y1-.3,Z],null,[cr.size[0],.6,cr.size[2]],null);
 for(let i=0;i<20;i++){const a=i/20*TAU,R=cr.size[0]/2-.4;kput('strutR',[X+R*Math.cos(a),y1+.9,Z+R*Math.sin(a)],null,[.12,1.8,.12],null);}
 stripRing(X,y1+1.85,Z,cr.size[0]/2-.4,0,20);
 kput('tube',[X,y1+1.2,Z],null,[1.6,2.4,1.6],null);kput('strip',[X,y1+2.5,Z],null,[2,1,1],new THREE.Color(.8,.65,1));
 // the strike, drawn as it lands: from the cloud's base down to the crown rail, jagged by KRAND on (site, i)
 const base=y1+150,top=[X+6,base,Z-4];let p=top;const B=new THREE.Group();B.name='The Tethered Storm: a strike';G.add(grDecor(B));
 for(let i=1;i<=9;i++){const f=i/9,q=i===9?[X+cr.size[0]/2-.4,y1+1.85,Z]:[X+6*(1-f)+(grU('ts',i,1)-.5)*16*(1-f*.6),base-(base-y1-1.85)*f,Z-4*(1-f)+(grU('ts',i,2)-.5)*16*(1-f*.6)];
  xpsRod(B,XPS_BOLT,p,q,.22);xpsRod(B,XPS_GLOW,p,q,.9);p=q;}
 XPS.stat.strikes++;
 // the standing storm: a cap of cloud pinned over the summit (dark grey, violet in its belly where the solid's light lies)
 const Cl=new THREE.Group();Cl.name='The Tethered Storm: the cloud that does not move';G.add(grDecor(Cl));
 for(let i=0;i<46;i++){const a=grU('tsc',i,1)*TAU,r=Math.sqrt(grU('tsc',i,2))*210,h=base+12+grU('tsc',i,3)*70*(1-r/260),s=40+grU('tsc',i,4)*45;
  const m=mesh(new THREE.SphereGeometry(1,24,12),XPS_CLOUD,Cl,X+r*Math.cos(a),h,Z+r*Math.sin(a));m.scale.set(s,s*.45,s);XPS.stat.cloud++;}
 const belly=mesh(new THREE.CircleGeometry(150,32),XPS_GLOW,Cl,X,base+4,Z);belly.rotation.x=Math.PI/2;
 // the fulgurites: sand glassed by strikes, fused tubes lying on the saddle
 const sd=cell('saddle');for(let i=0;i<14;i++){const fx=gx+sd.at[0]+(grU('tsf',i,1)-.5)*sd.size[0],fz=gz+sd.at[2]+(grU('tsf',i,2)-.5)*sd.size[2];
  kput('tube',[fx,.12,fz],qEuler(0,grU('tsf',i,3)*TAU,Math.PI/2),[.12,1+grU('tsf',i,4)*1.4,.12],null);}
 REGISTER({name:'The Tethered Storm: the mast',x:X,z:Z,r:r0+2,h:y1});
 return G;}

// ---------------------------------------------------------------- the Long Minute
function buildXpLongMinute(scene,gx,gz,d){reseed(13102);const S=xpsSites()['gr-longminute'];
 const G=xpsHeld(()=>grBuild(scene,gx,gz,d,'gr-longminute'));
 const cell=id=>S.cells.find(c=>c.id===id),hall=cell('hall'),tear=S.portals[0].at,H=hall.size[1];
 // the drum: a white round wall standing just outside the hall's box (the hall is drawn square; the drum is its dress), its door
 // cut where the porch meets it, a cornice of cyan strips under the roof
 const HX=gx+hall.at[0],HZ=gz+hall.at[2],R=hall.size[0]/2*1.42+.4,n=40,gap=Math.atan2(cell('porch').size[2]/2+.6,R);
 for(let i=0;i<n;i++){const a=(i+.5)/n*TAU;const ang=Math.atan2(Math.sin(a),Math.cos(a));if(Math.abs(ang)<gap||Math.PI-Math.abs(ang)<gap)continue;   // the porch's opening (+x), the clock room's stair (-x)
  const m=mesh(new THREE.BoxGeometry(TAU*R/n+.3,H+1.4,.7),XPS_WHITE,G,HX+R*Math.cos(a),(H+1.4)/2,HZ+R*Math.sin(a));m.rotation.y=-a+Math.PI/2;m.name='The Long Minute: the drum';}
 stripRing(HX,H+.9,HZ,R-.45,d,n);
 // the Dawdler: twelve bronze glyph drums on a ring frame round the tear, a hub over it, the launder that drives it
 const TX=gx+tear[0],TZ=gz+tear[2],DR=4.6,W=new THREE.Group();W.name='The Long Minute: the Dawdler';G.add(grDecor(W));
 for(let i=0;i<12;i++){const a=i/12*TAU,x=TX+DR*Math.cos(a),z=TZ+DR*Math.sin(a);
  mesh(new THREE.CylinderGeometry(.55,.55,2.2,16),XPS_DRUM,W,x,1.6,z);XPS.stat.drums++;
  kput('strip',[x,2.85,z],qEuler(0,-a,0),[.9,.6,.6],GR_AMBER);}
 const ring=mesh(new THREE.TorusGeometry(DR,.16,8,48),XPS_DRUM,W,TX,.45,TZ);ring.rotation.x=Math.PI/2;
 const ring2=mesh(new THREE.TorusGeometry(DR,.16,8,48),XPS_DRUM,W,TX,2.85,TZ);ring2.rotation.x=Math.PI/2;
 for(let i=0;i<4;i++){const a=i/4*TAU+TAU/8;xpsRod(W,XPS_DRUM,[TX+DR*Math.cos(a),2.9,TZ+DR*Math.sin(a)],[TX,H-.6,TZ],.12);}
 mesh(new THREE.CylinderGeometry(.9,.9,.6,16),XPS_DRUM,W,TX,H-.6,TZ);
 const lt=cell('leat');xpsRod(W,XPS_DRUM,[gx+lt.at[0]-lt.size[0]/2,3.2,gz+lt.at[2]],[TX+DR,2.9,TZ],.1);   // the shaft from the water wheel
 // the leat house's water wheel, outside its wall on the bench side, and the leat's channel along the bench
 const LX=gx+lt.at[0],LZ=gz+lt.at[2]+lt.size[2]/2+1.2,ww=mesh(new THREE.CylinderGeometry(2.2,2.2,.8,18),MAT.mud||XPS_DRUM,G,LX,2.3,LZ);ww.rotation.x=Math.PI/2;ww.name='The Long Minute: the leat\'s water wheel';
 kput('boxCR',[LX+14,.25,LZ+.2],null,[28,.5,1.2],null);
 // the flag line along the bench edge: posts and strung flags in the Order's five colours (the edge's tell)
 const ed=cell('edge'),ex=gx+ed.at[0],ez=gz+ed.at[2]+ed.size[2]/2-.6,len=ed.size[0];
 for(let i=0;i<=6;i++)kput('strutR',[ex-len/2+i*len/6,1.4,ez],null,[.1,2.8,.1],null);
 for(let i=0;i<30;i++){const x=ex-len/2+(i+.5)*len/30,y=2.4-.35*Math.sin((i%5+.5)/5*Math.PI);
  const f=mesh(new THREE.PlaneGeometry(.7,.5),new THREE.MeshStandardMaterial({color:XPS_FLAG[i%5],side:THREE.DoubleSide,roughness:1}),G,x,y,ez);f.name='The Long Minute: the flag line';XPS.stat.flags++;}
 REGISTER({name:'The Long Minute: the drum',x:HX,z:HZ,r:R+1,h:H+1.4});
 return G;}
