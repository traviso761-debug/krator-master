/* ================================================================= IZIZ VERNACULAR: the desert tier, materials and parts (88t)
   [draw]. The desert tier's own materials (bound to the library by the page's matlib, materials.json families dz*), its kit
   items (a barrel vault, a half-disc for a vault's end, the mud and brick domes) and IZD_DRAW: one function per IZDMOD part
   (88s) that the drawer (88u) calls with a context {H, col, c (the cell), O (its outline), e (edge), at (the point on the
   face), ry, y (floor), h, ...}. Read by the desert page only (build.py --desert); no other page takes this file. */

/* ---- materials: each a MAT key the library binds by name (materials.json: dzMud, dzBrick, ...) */
MAT.dzMud=new THREE.MeshStandardMaterial({color:0xffffff,roughness:.97,metalness:0,side:THREE.DoubleSide});      // mud plaster (earth.adobe)
MAT.dzBrick=new THREE.MeshStandardMaterial({color:0xffffff,roughness:.95,metalness:0,side:THREE.DoubleSide});    // coursed mudbrick (brick.mud.coursed)
MAT.dzKershef=new THREE.MeshStandardMaterial({color:0xffffff,roughness:.9,metalness:0,side:THREE.DoubleSide});   // salt-mud blocks (rock.halite.cut)
MAT.dzSand=new THREE.MeshStandardMaterial({color:0xffffff,roughness:.96,metalness:0,side:THREE.DoubleSide});     // sandstone rubble (rock.sandstone.red)
MAT.dzAshlar=new THREE.MeshStandardMaterial({color:0xffffff,roughness:.92,metalness:0,side:THREE.DoubleSide});   // red sandstone ashlar (stone.sandstone.ashlar)
MAT.dzGach=new THREE.MeshStandardMaterial({color:0xffffff,roughness:.9,metalness:0,side:THREE.DoubleSide});      // gypsum plaster (plaster.ganch.carved)
MAT.dzPalm=new THREE.MeshStandardMaterial({color:0xffffff,roughness:1,metalness:0,side:THREE.DoubleSide});       // palm fronds (leaf.palm.thatch)
MAT.dzReed=new THREE.MeshStandardMaterial({color:0xffffff,roughness:1,metalness:0,side:THREE.DoubleSide});       // reed matting (reed.mat.woven)
MAT.dzPalmwood=new THREE.MeshStandardMaterial({color:0xffffff,roughness:.95,metalness:0,side:THREE.DoubleSide}); // palm trunks (bark.palm)
MAT.dzOchre=new THREE.MeshStandardMaterial({color:0xffffff,roughness:.95,metalness:0,side:THREE.DoubleSide});    // the Iziz orange in ochre (render.orange.worn)
MAT.dzCane=new THREE.MeshStandardMaterial({color:0xffffff,roughness:.95,metalness:0,side:THREE.DoubleSide});     // cardon ribs (no set yet: fibre.cane stands in)
vWorldUV(MAT.dzMud,.5);vWorldUV(MAT.dzBrick,.5);vWorldUV(MAT.dzKershef,.5);vWorldUV(MAT.dzSand,.5);vWorldUV(MAT.dzAshlar,.5);
vWorldUV(MAT.dzGach,.5);vWorldUV(MAT.dzPalm,.5);vWorldUV(MAT.dzReed,.5);vWorldUV(MAT.dzPalmwood,.5);vWorldUV(MAT.dzOchre,.5);vWorldUV(MAT.dzCane,.5);

/* ---- geometry: a barrel vault (a half tube along local z, radius 1, length 1, springing at y 0) and its end (a half disc) */
const DZ_VAULT=new THREE.CylinderGeometry(1,1,1,14,1,true,-Math.PI/2,Math.PI).rotateX(-Math.PI/2);   /* the upper half, its run along z */
const DZ_VEND=new THREE.CircleGeometry(1,14,0,Math.PI);
const DZ_DOME=new THREE.SphereGeometry(1,16,8,0,TAU,0,Math.PI/2);
const DZ_DRUM=new THREE.CylinderGeometry(1,1,1,16).translate(0,.5,0);
const DZ_BOX=new THREE.BoxGeometry(1,1,1);
(function(){
 const S={dzMud:'Mud',dzBrick:'Brick',dzKershef:'Kershef',dzSand:'Sand',dzAshlar:'Ashlar',dzGach:'Gach',dzPalm:'Palm',dzReed:'Reed',dzPalmwood:'Palmwood',dzOchre:'Ochre',dzCane:'Cane'};
 for(const k in S){
  kdef('dzB'+S[k],DZ_BOX,MAT[k]);
  kdef('dzP'+S[k],VPOST,MAT[k]);
 }
 for(const k of['dzMud','dzBrick','dzKershef','dzAshlar','dzGach']){
  kdef('dzV'+S[k],DZ_VAULT,MAT[k]);kdef('dzE'+S[k],DZ_VEND,MAT[k]);kdef('dzD'+S[k],DZ_DOME,MAT[k]);kdef('dzR'+S[k],DZ_DRUM,MAT[k]);
 }
})();

/* ---- the wall material of a cell: its box, vault, dome and drum items, and its colour */
const IZD_WALL={
 wall_kershef: {b:'dzBKershef',v:'dzVKershef',e:'dzEKershef',d:'dzDMud',r:'dzRKershef',hex:[0xd8d2c4,0xe2dccd,0xcfc6b4]},
 wall_mudbrick:{b:'dzBMud',v:'dzVMud',e:'dzEMud',d:'dzDMud',r:'dzRMud',hex:[0xc8a27a,0xbf9670,0xd1ad86]},
 wall_dasri:   {b:'dzBBrick',v:'dzVMud',e:'dzEMud',d:'dzDMud',r:'dzRBrick',hex:[0xb48a64,0xa97f5a,0xbc946c]},
 wall_rubble:  {b:'dzBSand',v:'dzVMud',e:'dzEMud',d:'dzDMud',r:'dzRMud',hex:[0xb0644a,0xa45a42,0xbb7055]},
 wall_ashlar:  {b:'dzBAshlar',v:'dzVBrick',e:'dzEBrick',d:'dzDBrick',r:'dzRAshlar',hex:[0xc07250,0xb86a4a,0xc87c58]},
 wall_frond:   {b:'dzBPalm',v:'dzVMud',e:'dzEMud',d:'dzDMud',r:'dzRMud',hex:[0xa89060,0x9c8656,0xb09868]}
};

/* the point on cell c's face e at the opening slot i (the record's own run), world-local to the house */
/* the first of xs (points along a cell's street face) where a w-wide patch keeps 0.75 m clear of every opening there: null if none */
function izdClearX(H,c,w,xs){const E=H._edges||(H._edges=IZDMOD.cellEdges(H)),ed=E[c.id].S,P=[];
 for(let j=0;j<ed.n;j++)if(H.slots[c.id+'.S.'+j])P.push(izdSlotPoint(H,c,'S',j).x);
 for(const x of xs)if(P.every(px=>Math.abs(px-x)>=w/2+.75))return x;return null;}
function izdSlotPoint(H,c,e,i){
 const E=H._edges||(H._edges=IZDMOD.cellEdges(H)),ed=E[c.id][e],O=IZDMOD.cellOuter(H,c);
 const at=ed.fa+(ed.fb-ed.fa)*(i+.5)/ed.n;
 if(e==='S')return{x:at,z:O.z1,ry:0,run:(ed.fb-ed.fa)/ed.n};
 if(e==='N')return{x:at,z:O.z0,ry:Math.PI,run:(ed.fb-ed.fa)/ed.n};
 if(e==='E')return{x:O.x1,z:at,ry:Math.PI/2,run:(ed.fb-ed.fa)/ed.n};
 return{x:O.x0,z:at,ry:-Math.PI/2,run:(ed.fb-ed.fa)/ed.n};
}

/* ---- the parts. ctx: {H, col, c, O, p (slot point), y (floor), h (wall height), slot} */
const IZD_DRAW={
 /* doors (vnDoor cuts the hollow wall; the leaf stands in the room) */
 door_curtain:function(k){const w=.85;vnDoor(k.p.x,k.y,k.p.z,k.p.ry,w,1.85,'dzPPalmwood',k.col.wood,k.col.leaf,false);
  /* the curtain tied back to one jamb, its rod across the head: the way stays open (the as-built probe read a drawn-across
     curtain as a wall, and a walker cannot part one) */
  const q=loc(k.p.x,k.p.z,-w/2+.12,.16,k.p.ry),r=loc(k.p.x,k.p.z,0,.16,k.p.ry);
  vB('vClothB',q[0],k.y+.25,q[1],.22,1.55,.08,k.p.ry,k.col.cloth);vB('dzBPalmwood',r[0],k.y+1.8,r[1],w+.2,.05,.05,k.p.ry,k.col.wood);},
 door_palmboard:function(k){vnDoor(k.p.x,k.y,k.p.z,k.p.ry,.9,1.95,'dzBPalmwood',k.col.wood,k.col.wood,true);},
 door_barred:function(k){vnDoor(k.p.x,k.y,k.p.z,k.p.ry,.9,1.95,'dzBPalmwood',k.col.wood,k.col.wood,true);
  for(const dy of[.6,1.3]){const q=loc(k.p.x,k.p.z,0,.24,k.p.ry);vB('vIron',q[0],k.y+dy,q[1],1.2,.07,.07,k.p.ry);}},
 door_framed:function(k){vnDoor(k.p.x,k.y,k.p.z,k.p.ry,1.0,2.05,'dzBOchre',k.col.ochre,k.col.leaf,true);},
 door_perron:function(k){vnDoor(k.p.x,k.y,k.p.z,k.p.ry,1.4,2.4,'dzBAshlar',k.col.ashlar,k.col.leaf,false);
  const n=Math.max(2,Math.round(k.y/.18));vnStairs(...(function(){const q=loc(k.p.x,k.p.z,0,.4+n*.16,k.p.ry);return[q[0],0,q[1]];})(),k.p.ry,2.2,k.y,n,'dzBAshlar',k.col.ashlar);
  for(const s of[-1,1]){const q=loc(k.p.x,k.p.z,s*1.15,.2,k.p.ry);vB('dzBAshlar',q[0],k.y,q[1],.45,2.9,.4,k.p.ry,k.col.ashlar);}
  const t=loc(k.p.x,k.p.z,0,.2,k.p.ry);vB('dzBAshlar',t[0],k.y+2.9,t[1],2.8,.4,.45,k.p.ry,k.col.ashlar);},
 door_iwan:function(k){
  /* the iwan: the cell's court face is a tall open arch (a hole in the hollow wall, a dark plate on a solid one), with an
     ochre band over it */
  const w=Math.max(1.2,k.c.w-2*k.O.t-.4),h=k.h-.45;
  const cut=typeof vnHole==='function'&&vnHole(k.p.x,k.y,k.p.z,k.p.ry,w,h,true);
  if(!cut){const q=loc(k.p.x,k.p.z,0,.03,k.p.ry);vB('vPlaster',q[0],k.y,q[1],w,h,.06,k.p.ry,IZ_ROOMC);}   /* on a solid body: the room's back (69e5's room card), never a void */
  const b=loc(k.p.x,k.p.z,0,.08,k.p.ry);vB('dzBOchre',b[0],k.y+h,b[1],w+.6,.25,.16,k.p.ry,k.col.ochre);},
 door_gate:function(k){const q=loc(k.p.x,k.p.z,0,0,k.p.ry);
  for(const s of[-1,1]){const r=loc(q[0],q[1],s*1.0,0,k.p.ry);vB('dzBMud',r[0],0,r[1],.55,2.6,.55,k.p.ry,k.col.wall);}
  vB('vWood',q[0],0,q[1],1.5,2.1,.1,k.p.ry,k.col.leaf);
  for(let i=0;i<4;i++)for(let j=0;j<3;j++){const r=loc(q[0],q[1],-.55+i*.37,.06,k.p.ry);vBall('vBall',r[0],.5+j*.6,r[1],.035);}},
 /* windows */
 win_vent:function(k){vnWin(k.p.x,k.y+k.h-.75,k.p.z,k.p.ry,.35,.3,'open','dzBPalmwood',k.col.wood);},
 win_grille:function(k){const w=.7,h=.8,y=k.y+1.2;vnWin(k.p.x,y,k.p.z,k.p.ry,w,h,'open','dzBBrick',k.col.wall);
  for(let i=1;i<4;i++){const q=loc(k.p.x,k.p.z,-w/2+i*w/4,.04,k.p.ry);vB('dzBBrick',q[0],y,q[1],.06,h,.08,k.p.ry,k.col.wall);}
  for(let j=1;j<4;j++){const q=loc(k.p.x,k.p.z,0,.04,k.p.ry);vB('dzBBrick',q[0],y+j*h/4-.03,q[1],w,.06,.08,k.p.ry,k.col.wall);}},
 win_shutter:function(k){vnWin(k.p.x,k.y+1.1,k.p.z,k.p.ry,.8,1.1,'open','dzBPalmwood',k.col.trim,true);},
 win_glass:function(k){vnWin(k.p.x,k.y+1.0,k.p.z,k.p.ry,.85,1.3,'glass','dzBAshlar',k.col.ashlar,true);},
 win_lit:function(k){vnWin(k.p.x,k.y+1.0,k.p.z,k.p.ry,.85,1.3,'lit','dzBAshlar',k.col.ashlar,true);},
 win_blank:null,
 /* roof tops (k: {H, col, c, O, top: roof top y}) */
 top_badgir:function(k){const s=1.4,h=2.6,x=k.O.x1-s/2-.2,z=k.O.z0+s/2+.2;
  vB('dzBMud',x,k.top,z,s,h,s*.7,0,k.col.wall);
  for(let i=0;i<3;i++){const q=loc(x,z,-s/2+.3+i*.4,s*.35+.01,0);vnOpening(q[0],k.top+h-1.5,q[1],0,.16,1.2,'shut',k.col.wood);}   /* the wind-catcher's louvres */
  vB('dzBMud',x,k.top+h,z,s+.2,.18,s*.7+.2,0,k.col.wall);},
 top_badgir4:function(k){const s=2.0,h=k.tall?4.6:3.6,x=k.c.shaft?k.O.x:k.O.x1-s/2-.3,z=k.c.shaft?k.O.z:k.O.z0+s/2+.3;
  vB('dzBBrick',x,k.top,z,s,h,s,0,k.col.wall);
  for(const ry of[0,Math.PI/2,Math.PI,-Math.PI/2])for(let i=0;i<3;i++){const q=loc(x,z,-.5+i*.5,s/2+.01,ry);vnOpening(q[0],k.top+h-2.0,q[1],ry,.2,1.6,'shut',k.col.wood);}
  vB('dzBOchre',x,k.top+h,z,s+.3,.22,s+.3,0,k.col.ochre);
  vB('dzBBrick',x,k.top+h+.22,z,s*.5,.3,s*.5,0,k.col.wall);},
 top_ladder:function(k){const q=[k.O.x0+.6,k.O.z1+.35];vnLadder(q[0],0,q[1],0,k.top+.9,k.col.wood);},
 top_jars:function(k){for(let i=0;i<3;i++)vBall('vGourd',k.O.x-.6+i*.55,k.top+.3,k.O.z-.4,.26,k.col.jar,.34);},
 top_sleepframe:function(k){const x=k.O.x+.4,z=k.O.z+.2;for(const s of[-1,1])for(const t of[-1,1])vPst('dzPPalmwood',x+s*.9,k.top,z+t*.45,.04,.6,k.col.wood);
  vB('dzBReed',x,k.top+.55,z,1.9,.06,1.0,0,k.col.reed);},
 top_dovecote:function(k){const x=k.O.x-k.O.w*.25,z=k.O.z;vPst('dzRMud',x,k.top,z,.7,1.6,k.col.wall);vBall('dzDMud',x,k.top+1.6,z,.7,k.col.wall,.6);
  for(let i=0;i<8;i++){const a=i*TAU/8,q=[x+Math.sin(a)*.71,z+Math.cos(a)*.71];vB('dzBPalmwood',q[0],k.top+.9,q[1],.16,.03,.14,a,k.col.wood);}}   /* perches at the pigeon holes */
};

/* annexes, the yard and the dress: ctx {H, col, at: [x, z], ry} */
const IZD_ANNEX={
 ann_cistern:function(k){const[x,z]=k.at;vPst('dzRMud',x,0,z,1.25,1.0,k.col.wall);vBall('dzDMud',x,1.0,z,1.25,k.col.wall,.9);
  vB('dzBMud',x+1.0,0,z,.5,1.6,.5,0,k.col.wall);vnOpening(x,0,z+1.25,0,.6,.9,'door',k.col.wood);},
 ann_oven:function(k){const[x,z]=k.at;vBall('dzDMud',x,0,z,.75,k.col.wall,1.0);vB('dzBPalmwood',x,.12,z+.74,.4,.34,.05,0,k.col.wood);},   /* the oven's mouth, its board on */
 ann_pen:function(k){const[x,z]=k.at;vnFence(x,0,z,2.6,2.2,0,k.col.wood,true,1.1);},
 ann_resinstore:function(k){izdStore(k,k.col.wall);for(let i=0;i<3;i++)vBall('vGourd',k.at[0]-.6+i*.6,.25,k.at[1]+1.2,.22,k.col.jar,.32);},
 ann_datestore:function(k){izdStore(k,k.col.wall);vnSacks(k.at[0],0,k.at[1]+1.25,3);},
 ann_saltstore:function(k){izdStore(k,k.col.salt);for(let i=0;i<4;i++)vB('dzBKershef',k.at[0]-.7+i*.45,0,k.at[1]+1.2,.4,.3,.3,0,k.col.salt);},
 ann_hideframe:function(k){const[x,z]=k.at;for(const s of[-1,1])vPst('dzPPalmwood',x+s*.9,0,z,.05,2.0,k.col.wood);
  vB('dzPPalmwood',x,1.9,z,2.0,.08,.08,0,k.col.wood);vB('vClothB',x,.5,z,1.6,1.3,.03,0,k.col.hide);}
};
function izdStore(k,c){const[x,z]=k.at;vB('dzBMud',x,0,z,2.2,1.8,2.0,0,c);
 const V=kput('dzVMud',[x,1.8,z],null,[1.1,.6,2.0],c);vnOpening(x,0,z+1.0,0,.7,1.4,'door',c);}

const IZD_YARD={
 yard_mudwall:function(k){izdYardWall(k,'dzBMud',1.7);},
 yard_palmfence:function(k){const b=k.box;vnFence((b.x0+b.x1)/2,0,(b.z0+b.zh)/2,b.x1-b.x0,b.zh-b.z0,Math.PI,k.col.wood,false,1.4);},
 yard_court:function(k){const C=k.H.frame.court;if(C){vB('dzBGach',C.x,.02,C.z,C.w-.6,.06,C.l-.6,0,k.col.pave);
   vB('dzBAshlar',C.x,0,C.z,Math.min(2.4,C.w*.35),.4,Math.min(3.2,C.l*.4),0,k.col.ashlar);vB('vWinGlass',C.x,.38,C.z,Math.min(2.4,C.w*.35)-.3,.04,Math.min(3.2,C.l*.4)-.3,0);
   for(const s of[-1,1])vnPlanter(C.x+s*(C.w/2-.9),0,C.z,.9,1.6,0,k.col.pave);}
  else izdYardWall(k,'dzBMud',1.7);},
 yard_weighyard:function(k){izdYardWall(k,'dzBMud',1.7);const b=k.box,x=(b.x0+b.x1)/2,z=b.z0+1.6;
  for(const s of[-1,1])vPst('dzPPalmwood',x+s*1.4,0,z,.09,2.6,k.col.wood);vB('dzPPalmwood',x,2.5,z,3.0,.12,.12,0,k.col.wood);
  vB('vWood',x,1.6,z,.1,.9,.1,0,k.col.wood);vB('vWood',x,1.2,z,1.8,.08,.08,0,k.col.wood);vnSacks(x+1,0,z+.8,4);}
};
/* the back yard's wall: three sides round the annex row behind the house (the house closes the fourth) */
function izdYardWall(k,item,h){const b=k.box,c=k.col.wall,t=.4;
 vB(item,(b.x0+b.x1)/2,0,b.z0,b.x1-b.x0,h,t,0,c);
 vB(item,b.x0,0,(b.z0+b.zh)/2,t,h,b.zh-b.z0,0,c);vB(item,b.x1,0,(b.z0+b.zh)/2,t,h,b.zh-b.z0,0,c);}

const IZD_DRESS={
 dress_ochreband:function(k){if(!k.door)return;const p=k.door,q=loc(p.x,p.z,0,.03,p.ry);
  vB('dzBOchre',q[0],k.y-.05,q[1],1.7,.12,.04,p.ry,k.col.ochre);vB('dzBOchre',q[0],k.y+2.25,q[1],1.7,.2,.04,p.ry,k.col.ochre);
  for(const s of[-1,1]){const r=loc(p.x,p.z,s*.8,.03,p.ry);vB('dzBOchre',r[0],k.y,r[1],.12,2.3,.04,p.ry,k.col.ochre);}},
 dress_sunorb:function(k){if(!k.door)return;const p=k.door,q=loc(p.x,p.z,0,.08,p.ry),y=k.y+2.75;
  kput('vDomeP',[q[0],y,q[1]],vQ(p.ry,Math.PI/2,0),[.32,.08,.32],k.col.ochre);
  for(let i=0;i<8;i++){const a=i*TAU/8,r=loc(p.x,p.z,Math.cos(a)*.48,.07,p.ry);vB('dzBOchre',r[0],y+Math.sin(a)*.48-.05,r[1],.1,.1,.04,p.ry,k.col.ochre);}},
 dress_banner:function(k){const O=k.O0,x=O.x1-.3,z=O.z1+.2;vnBannerPole(x,k.top,z,0,2.4,k.col.ochre);},
 dress_trophy:function(k){if(!k.door)return;const p=k.door,q=loc(p.x,p.z,0,.25,p.ry),y=k.y+2.6;
  kput('vConeT',[q[0],y,q[1]],vQ(p.ry,Math.PI/2,0),[.28,.7,.22],k.col.chitin);
  for(const s of[-1,1]){const r=loc(p.x,p.z,s*.22,.3,p.ry);vBall('vBall',r[0],y+.12,r[1],.08,k.col.eye);
   const a=loc(p.x,p.z,s*.35,.4,p.ry);kput('vConeT',[a[0],y+.2,a[1]],vQ(p.ry,.9,s*.6),[.04,.9,.04],k.col.chitin);}},
 dress_saltcrust:function(k){for(const c of k.H.frame.cells){const O=IZDMOD.cellOuter(k.H,c);
  vB('dzBKershef',O.x,0,O.z,O.w+.04,.35,O.l+.04,0,k.col.salt);}},
 dress_patch:function(k){const O=k.O0,x=izdClearX(k.H,k.H.frame.cells[0],1.0,[O.x1-.8,O.x0+.8,O.x]);if(x==null)return;
  /* two sheets of a known size (vnPatch draws them up to 2.8 m wide, over the door beside them) */
  kput('vSheet',[x,k.y+1.4,O.z1+.1],vQ(0,0,.05),[.95,1.05,1],null);kput('vPlateW',[x+.18,k.y+1.0,O.z1+.11],vQ(0,0,-.07),[.6,.7,1],null);}
};
