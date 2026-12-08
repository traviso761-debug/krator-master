/* ================================================================= BLAKHED: the Order's chapterhouse, drawn (bk_hall_chapter)
   [draw] The chapter's record (87hr, BKHALL: a KHALL.spec) drawn by the Vernacular helper layer's chapter drawer
   (kits/iziz-vernacular/extra/87hc, vncDraw, read in place) in Blakhed's dress (core/hall PLAN-CHAPTERHOUSES.md, HM-18: "stone
   and the ice house: a battered rim priory at 2,180 m, the cone in stone slabs, the court a wind break"). The town's stone:
   rubble walls in the Fellgangs' old stone (the Tungang pack's rock.old_stone_wall, the set Blakhed's own houses wear) on a
   battered talus round every outer wall, low hips of basalt slabs (rock.basalt.flowbanded), deep-set windows and doors in
   dressed surrounds under slab lintels, a slab drip course under the eaves, the gate's pylons in dark dressed stone. The drum
   hall is built of the same rubble; its cone is laid in stone slabs, the one departure from the Order's terracotta the plan's
   table gives Blakhed (at 2,180 m tile would not last a winter): the drawer's cone is coloured slate and a slab cone with its
   drip courses is laid over it. The forecourt's walls are raised to a wind break, buttressed and coped with slabs. The tower
   is a battered stone tower with a corbelled crown and slits; the drawer stands the Order's bell on it and its finial is the
   aerial. The ice house, the chapter's own room, keeps its ice in a corbelled store beside the forecourt, turfed over.
   o.v, o.seed, o.node, o.cut ('ground' | 'upper'). Seeds 38851-38999 (vncDraw takes the dress's + 50). */
MAT.bkcRubble=MAT.stone.clone();MAT.bkcRubble.color.set(0xffffff);   /* bound to the Tungang pack's stone (88y-bkch-matlib.js); ?mat=proc: the stone's map */
MAT.bkcSlab=MAT.stone.clone();MAT.bkcSlab.color.set(0xffffff);       /* bound to the Tungang pack's hewn basalt */
kdef('bkcRubbleB',new THREE.BoxGeometry(1,1,1),MAT.bkcRubble);
kdef('bkcSlabB',new THREE.BoxGeometry(1,1,1),MAT.bkcSlab);
kdef('bkcHipSlab',vnWedgeGeo(.5,.04),MAT.bkcSlab);        /* a low hip of slabs (the Vernacular's vHip* shape) */
kdef('bkcTalus',vnWedgeGeo(1,.02),MAT.bkcRubble);         /* the batter: a prism set half in the wall's face */
kdef('bkcTower',vnWedgeGeo(.8,.8),MAT.bkcRubble);         /* the battered tower's shaft */
kdef('bkcDrum',new THREE.CylinderGeometry(1,1,1,36,1).translate(0,.5,0),MAT.bkcRubble);
kdef('bkcDrumO',new THREE.CylinderGeometry(1,1,1,36,1,true).translate(0,.5,0),MAT.bkcRubble);
kdef('bkcCone',new THREE.ConeGeometry(1,1,36).translate(0,.5,0),MAT.bkcSlab);
kdef('bkcDome',new THREE.SphereGeometry(1,20,10,0,Math.PI*2,0,Math.PI/2),MAT.bkcRubble);
/* a base-at-y wedge item (vnWedgeGeo stands on 0) */
function bkcK(item,x,y,z,w,h,d,ry,c){kput(item,[x,y,z],ry?qEuler(0,ry,0):null,[w,h,d],c||null);}
const BKC_DRESS={seed:38851,
 it:{wall:'bkcRubbleB',inner:'vPlaster',plinth:'vStone',yard:'bkcRubbleB',shed:'bkcRubbleB',earth:'vClayB'},
 cols(H){return{wall:vC(0xd6cec0),inner:vC(0xe4ddd0),em:vC(H.style.emblem),band:vC(0x6e6a62),white:vC(0xe8e2d4),stone:vC(0x8a857a),dark:vC(0x3a332c),
  tim:vC(0x5a4a3a),gold:vC(0xc8a040),earth:vC(0x6a5a44),straw:vC(0xb8a070),bronze:vC(0x9a7a3a),iron:vC(0x2e2a26),roof:vC(0xa8a49c),anc:vC(0xd2cec6)};},
 /* a low hip of basalt slabs over a slab eaves course */
 roof(x,y,z,w,d,ry,col,H,g){const lo=g&&g.id==='lodge';   /* the lodge's eaves stop short of the wind break behind it */
  vnHipRoof('bkcHipSlab',x,y,z,lo?w-.24:w,lo?d-.24:d,Math.max(1.2,d*.22),ry,col.roof,lo?0:.55);},
 win(x,y,z,ry,w,h,col,H,slit){const ww=w*.72,hh=h*.82;vnWin(x,y+.08,z,ry,ww,hh,slit?'open':vLit()?'lit':'glass','vStone',col.stone,false);
  const p=loc(x,z,0,.12,ry);vB('bkcSlabB',p[0],y+hh+.16,p[1],ww+.8,.22,.34,ry,col.band);vB('vStone',p[0],y-.06,p[1],ww+.5,.14,.32,ry,col.stone);},
 door(x,y,z,ry,w,h,col,H){vnDoor(x,y,z,ry,w,h,'vStone',col.stone,col.dark,false);const p=loc(x,z,0,.14,ry);vB('bkcSlabB',p[0],y+h+.26,p[1],w+1,.24,.36,ry,col.band);},
 drumWall:0xbdb5a6,drum:{closed:'bkcDrum',open:'bkcDrumO'},cone:0x7e7b74,pylon:0x6e6a62,
 /* the battered tower: a dressed socle, the rubble shaft drawn in to eight tenths of its foot, slits up its two open faces (west and north), a slab
    string course, a corbelled crown on which the drawer stands the Order's bell frame */
 tower(t,col,H){const tx=(t.x0+t.x1)/2,tz=(t.z0+t.z1)/2,tw=t.x1-t.x0,pl=.45,B=tw+1.2,H1=t.h-pl-1.2,top=B*.8;
  vB('vStone',tx,pl-.05,tz,B+.3,.55,B+.3,0,col.stone);
  bkcK('bkcTower',tx,pl+.5,tz,B,H1-.5,B,0,col.wall);
  const hw=y=>(B-(B-top)*(y-pl-.5)/(H1-.5))/2;
  for(const y of[pl+4.2,pl+8.4])vB('bkcSlabB',tx,y,tz,2*hw(y)+.36,.18,2*hw(y)+.36,0,col.band);
  for(const y of[pl+2.4,pl+6.4,pl+10.6])for(const[sx,sz]of[[-1,0],[0,-1]]){const h=hw(y+.5);vB('vDarkB',tx+sx*h,y,tz+sz*h,sx?.3:.2,1.1,sz?.3:.2,0);}
  vB('bkcSlabB',tx,t.h-1.2,tz,top+.6,.3,top+.6,0,col.band);vB('bkcRubbleB',tx,t.h-.9,tz,top+.35,.6,top+.35,0,col.wall);vB('bkcSlabB',tx,t.h-.3,tz,top+.55,.3,top+.55,0,col.band);},
 /* the outer faces: the battered talus and the slab drip course under the eaves */
 band(g,y,col,H,rich){if(g.id==='lodge')return;const pas=H.frame.chapter.passage;
  const faces=g.id==='front'?['S','W','E']:g.id==='left'?['W']:g.id==='right'?['E']:g.id==='back'?['N','E']:[];
  for(const f of faces){const ax=f==='N'||f==='S',l=ax?g.x1-g.x0:g.z1-g.z0,a0=ax?g.x0:g.z0,fx=f==='E'?g.x1:g.x0,fz=f==='S'?g.z1:g.z0,ry=vnhRy(f);
   const at=a=>ax?[a,fz]:[fx,a],seg=(s0,s1)=>{const c=at((s0+s1)/2);bkcK('bkcTalus',c[0],0,c[1],s1-s0+.2,1.1,1.0,ry,col.wall);};
   if(g.id==='front'&&f==='S'){seg(a0,pas.x0-.2);seg(pas.x1+.2,a0+l);}else seg(a0,a0+l);
   const c=at(a0+l/2);vnhFace('bkcSlabB',f,c[0],y-.34,c[1],l+.3,.16,.2,0,col.band);}},
 /* the stone-slab cone and its drip courses, the wind-break walls of the forecourt, the ice store */
 court(F,col,H,cutLv){const Cp=F.chapter,dr=Cp.drum,g=F.gate,gx=(g.x0+g.x1)/2,c=F.court,pl=F.heights.plinth;
  if(cutLv!==0){const R=dr.r+.7,cy=pl+dr.h,cn=dr.cone;kput('bkcCone',[dr.x,cy-.08,dr.z],null,[R+.14,cn+.2,R+.14],col.roof);
   for(const u of[.12,.3,.48])kput('vncRing',[dr.x,cy-.08+(cn+.2)*u,dr.z],null,[(R+.14)*(1-u)+.03,1.4,(R+.14)*(1-u)+.03],col.band);}
  if(cutLv==null||cutLv===0){const z=g.z,t=.5,w0=3.2,w1=5.0,cw=.66;
   /* the wind break: the street wall and the forecourt's side walls raised and coped with slabs; battered buttresses outside */
   const up=(x0,x1,z0,z1)=>{if(x1-x0<.05&&z1-z0<.05)return;const cx=(x0+x1)/2,cz=(z0+z1)/2,lw=Math.max(cw,x1-x0+.1),ld=Math.max(cw,z1-z0+.1);
    vB('bkcRubbleB',cx,w0,cz,lw,w1-w0,ld,0,col.wall);vB('bkcSlabB',cx,w1,cz,lw+.24,.16,ld+.24,0,col.band);};
   up(c.x0,g.x0-1.4,z-t,z);up(g.x1+1.4,c.x1,z-t,z);up(c.x0,c.x0+t,c.z0,c.z1);up(c.x1-t,c.x1,c.z0,c.z1);
   for(let x=c.x0+.5;x<=c.x1-.5+1e-6;x+=4.2){if(Math.abs(x-gx)<g.w/2+2.4)continue;bkcK('bkcTalus',x,0,z-t/2,.9,w1-.6,1.8,0,col.wall);}
   for(const sx of[-1,1])for(let zz=c.z0+2;zz<c.z1-.6;zz+=4){const x=sx<0?c.x0+t/2:c.x1-t/2;bkcK('bkcTalus',x,0,zz,.9,w1-.6,1.8,Math.PI/2,col.wall);}
   /* the ice store: a corbelled rubble beehive turfed over, its low door toward the street, beside the forecourt */
   const ix=c.x1+4.6,iz=(c.z0+c.z1)/2,ir=3.1;vPst('bkcDrum',ix,0,iz,ir,1.3,col.wall);kput('bkcDome',[ix,1.3,iz],null,[ir,2.2,ir],col.wall);
   kput('bkcDome',[ix,1.6,iz],null,[ir*.8,2,ir*.8],vC(0x5e6a3e));vB('bkcRubbleB',ix,0,iz+ir-.3,1.6,1.9,1.4,0,col.wall);
   vnDoor(ix,0,iz+ir+.4,0,.9,1.55,'vStone',col.stone,col.dark,false);vB('bkcSlabB',ix,1.9,iz+ir+.1,2,.2,1.8,0,col.band);
   vnReg('the ice store',ix,iz,ir,3.6);}}};
/* the Order's chapterhouse at Blakhed (HM-18): KHALL.chapter in the Order's common form, drawn by vncDraw in this dress */
function bkcDrawChapter(G,o){const v=o.v|0,H=o.hall||BKHALL.hall({node:o.node||'HM-18',seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(38871,v,0)});
 const Hc=o.cut?Object.assign({},H,{id:H.id+'.'+o.cut}):H;G.userData.hall=Hc;vncDraw(G,BKHALL,Hc,BKC_DRESS,o);}
VERN.def({key:'bk_hall_chapter',name:'The Order\'s chapterhouse (the rim priory at Blakhed)',family:'The Order of Historians',w:50,d:50,h:22,
 tags:{culture:'yuni-order',style:'blakhed',wealth:'civic',lit:true,role:'chapter',type:['civic','multi-family dwelling']},
 build:(G,o)=>{reseed(38871+(o.v|0));bkcDrawChapter(G,o);}});
