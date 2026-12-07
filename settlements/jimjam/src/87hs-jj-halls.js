/* ================================================================= JIMJAM: the Order's chapterhouse, drawn (jj_hall_chapter)
   [draw] The Long Count chapter's record (87hr, JJHALL: a KHALL.spec) drawn by the Vernacular helper layer's chapter drawer
   (kits/iziz-vernacular/extra/87hc, vncDraw, read in place) in Jimjam's dress (core/hall PLAN-CHAPTERHOUSES.md, HM-13a; sheet
   CH_G): banded red and yellow brick on a deep brick plinth, Cut-marble sills, jambs and copings, a cobalt mosaic string course
   between marble lines under every parapet (the Order's blue is at home here), flat roofs behind banded parapets, yellow brick
   headers over the windows, the drum in banded brick, a jharokha in marble over the inner passage, Cut-marble caps on the gate's
   pylons, and the tower a Tudor clustered chimney stack: six moulded brick shafts in the six reliefs (spiral, diamond, chevron,
   fleur, ogee, tracery) under one corbelled cap, the drawer's bell frame on the cap, and the tallest shaft at the outer corner
   carrying the aerial. The cone keeps the Order's terracotta (the owner's answer to question 3: only Kautoa and Roketstad differ).
   The sheet's older chapterhouse (jj_order_chapterhouse) is not touched: this stands beside it.
   Drawn inside JJ.place (the sheet lays it out as a JJ def): the build hands vncDraw the placement as VERN.cur, which the
   Vernacular helpers read, and the Jimjam helpers (jjBox, jjBrickShaft, jjDome) draw in the same group frame.
   o.v, o.seed, o.node, o.cut ('ground' | 'upper'). Seeds 38851-38899 (the halls' block). */
kdef('jjhBand',new THREE.BoxGeometry(1,1,1),JMAT.bandBrick);
kdef('jjhBrick',new THREE.BoxGeometry(1,1,1),JMAT.brick);
kdef('jjhDeep',new THREE.BoxGeometry(1,1,1),JMAT.brickDeep);
kdef('jjhYellow',new THREE.BoxGeometry(1,1,1),JMAT.brickYellow);
kdef('jjhMarble',new THREE.BoxGeometry(1,1,1),JMAT.marble);
kdef('jjhBlue',new THREE.BoxGeometry(1,1,1),JMAT.jjOrderBlue);
/* the drum hall in banded brick (vncDraw's D.drum): the closed drum and the cut drum's open low wall, unit radius and height */
kdef('jjhDrum',jjCylGeo(36).translate(0,.5,0),JMAT.bandBrick);
kdef('jjhDrumO',(()=>{const g=new THREE.CylinderGeometry(1,1,1,36,1,true),uv=g.attributes.uv;for(let i=0;i<uv.count;i++)uv.setX(i,uv.getX(i)*TAU);return g.translate(0,.5,0);})(),JMAT.bandBrick);
/* does another range of the frame (not the drum, the lodge or the tower) stand against face f of range g? Then no parapet there */
function jjhAbuts(H,g,f){const R=H.frame.ranges.filter(q=>q!==g&&q.id!=='drum'&&q.id!=='lodge'),e=.05;
 for(const q of R){if(f==='N'&&Math.abs(q.z1-g.z0)<e&&q.x1>g.x0+e&&q.x0<g.x1-e)return true;if(f==='S'&&Math.abs(q.z0-g.z1)<e&&q.x1>g.x0+e&&q.x0<g.x1-e)return true;
  if(f==='W'&&Math.abs(q.x1-g.x0)<e&&q.z1>g.z0+e&&q.z0<g.z1-e)return true;if(f==='E'&&Math.abs(q.x0-g.x1)<e&&q.z1>g.z0+e&&q.z0<g.z1-e)return true;}
 return false;}
const JJH_DRESS={seed:38851,
 it:{wall:'jjhBand',inner:'vPlaster',plinth:'jjhDeep',yard:'jjhBrick',shed:'jjhBrick',earth:'vClayB'},
 cols(H){return{wall:vC(0xffffff),inner:vC(0xf1e6d2),em:vC(H.style.emblem),band:vC(0x1b4f9c),white:vC(0xf1ece2),stone:vC(0xe6dccb),dark:vC(0x3e2a26),
  tim:vC(0x7a4e30),gold:vC(0xd9a520),earth:vC(0xa86a48),straw:vC(0xc8b070),bronze:vC(0x9a7a3a),iron:vC(0x3a3634),roof:vC(0xffffff),anc:vC(0xd2cec6)};},
 /* a flat roof behind a banded parapet with a Cut-marble coping; no parapet where another range stands against the face */
 roof(x,y,z,w,d,ry,col,H,g){const W=ry?d:w,Dd=ry?w:d,x0=x-W/2,x1=x+W/2,z0=z-Dd/2,z1=z+Dd/2,ph=.95,t=.32,nN=!jjhAbuts(H,g,'N'),nS=!jjhAbuts(H,g,'S');
  vB('jjhDeep',x,y,z,W,.16,Dd,0,col.wall);
  /* the long faces run the full length; the end faces stop inside them, so no two copings overlap at a corner */
  for(const f of['N','S','E','W']){if(jjhAbuts(H,g,f))continue;const ax=f==='N'||f==='S',e0=ax?x0:z0+(nN?t:0),e1=ax?x1:z1-(nS?t:0),l=e1-e0,
   cx=ax?x:f==='E'?x1-t/2:x0+t/2,cz=ax?(f==='S'?z1-t/2:z0+t/2):(e0+e1)/2,ov=ax?.06:0;
   vB('jjhBand',cx,y+.16,cz,ax?l:t,ph,ax?t:l,0,col.wall);vB('jjhMarble',cx,y+.16+ph,cz,ax?l+2*ov:t+.12,.12,ax?t+.12:l-.12,0,col.white);}},
 /* a window in a Cut-marble surround and sill (vnWin's frame), a yellow brick header over it */
 win(x,y,z,ry,w,h,col,H,slit){vnWin(x,y,z,ry,w,h,slit?'open':vLit()?'lit':'glass','jjhMarble',col.white,false);
  const p=loc(x,z,0,.12,ry);vB('jjhYellow',p[0],y+h+.14,p[1],w+.5,.22,.16,ry,col.wall);},
 door(x,y,z,ry,w,h,col,H){vnDoor(x,y,z,ry,w,h,'jjhMarble',col.white,col.dark,false);},
 drumWall:0xffffff,drum:{closed:'jjhDrum',open:'jjhDrumO'},
 /* the cobalt mosaic string course between two Cut-marble lines, under the parapet, on every face that looks out */
 band(g,y,col,H,rich){for(const f of['N','S','E','W']){if(jjhAbuts(H,g,f))continue;const ax=f==='N'||f==='S',x=f==='E'?g.x1:f==='W'?g.x0:(g.x0+g.x1)/2,z=f==='S'?g.z1:f==='N'?g.z0:(g.z0+g.z1)/2,l=(ax?g.x1-g.x0:g.z1-g.z0)+.16;
  vnhFace('jjhMarble',f,x,y-.86,z,l,.1,.08,0,col.white);vnhFace('jjhBlue',f,x,y-.76,z,l,.34,.06,0,col.wall);vnhFace('jjhMarble',f,x,y-.42,z,l,.1,.08,0,col.white);}},
 /* the Tudor clustered chimney stack: a banded brick base above the parapets, six moulded shafts (three by two) in the six reliefs,
    one corbelled cap on which the drawer stands the Order's bell frame, and at the outer corner the tallest shaft with the aerial */
 tower(t,col,H){const tx=(t.x0+t.x1)/2,tz=(t.z0+t.z1)/2,tw=t.x1-t.x0,pl=.45,yb=Math.min(t.h-5,9.2),yc=t.h-1.0,r=Math.min(.85,tw*.12),gp=Math.min(2.2,tw*.31);
  vB('jjhDeep',tx,pl,tz,tw+.2,.6,tw+.2,0,col.wall);vB('jjhBand',tx,pl+.6,tz,tw,yb-pl-.6,tw,0,col.wall);
  vB('jjhMarble',tx,yb,tz,tw+.3,.22,tw+.3,0,col.white);vB('jjhBlue',tx,yb-.62,tz,tw+.08,.3,tw+.08,0,col.wall);
  const pats=['spiral','diamond','chevron','fleur','ogee','tracery'];let k=0;
  for(const sz of[-1,1])for(const sx of[-1,0,1]){const px=tx+sx*gp,pz=tz+sz*gp*.5;
   jjBox(px,yb+.22+.2,pz,r*2.5,.4,r*2.5,'brickDeep');jjBrickShaft(px,yb+.62,pz,r,yc-yb-.62,{pattern:pats[k],section:k%3===2?'octagon':'round',base:false,cap:'none'});k++;}
  vB('jjhDeep',tx,yc,tz,tw-.3,.22,tw-.3,0,col.wall);vB('jjhYellow',tx,yc+.22,tz,tw,.28,tw,0,col.wall);vB('jjhBand',tx,yc+.5,tz,tw+.3,.36,tw+.3,0,col.wall);
  vB('jjhMarble',tx,t.h-.14,tz,tw+.4,.14,tw+.4,0,col.white);
  const ax=tx+Math.sign(tx||-1)*(tw/2-.55),az=tz+Math.sign(tz||-1)*(tw/2-.55);
  jjBrickShaft(ax,t.h,az,.36,3.2,{pattern:'spiral',section:'round',base:false,cap:'crenel'});vPst('vPipeC',ax,t.h+3.7,az,.03,2.4,null);vBall('vBall',ax,t.h+6.1,az,.08,col.bronze);},
 court(F,col,H,cutLv){const Cp=F.chapter,g=F.gate,gx=(g.x0+g.x1)/2,pl=F.heights.plinth,h0=F.heights.h0,front=F.ranges.find(q=>q.id==='front');
  /* Cut-marble caps on the gate's pylons */
  if(cutLv==null||cutLv===0)for(const sx of[-1,1]){const px=gx+sx*(g.w/2+.7),ph=g.h+1.6;vB('jjhMarble',px,ph+.35,g.z-.3,1.3,.16,1.1,0,col.white);}
  /* the jharokha over the inner passage: a marble oriel on two brackets on the front range's forecourt face, a small ribbed dome */
  if(cutLv==null&&front&&F.storeys>1){const z=front.z1,y=pl+h0+.35,w=2.6,dp=.9;
   for(const sx of[-1,1])jjBox(sx*(w/2-.25),y-.35,z+dp*.45,.3,.7,dp*.9,'marble');
   jjBox(0,y+.06,z+dp/2,w,.12,dp,'marble');jjBox(0,y+.12+.42,z+dp-.06,w-.1,.84,.1,'marble');
   for(const sx of[-1,-.33,.33,1])jjBox(sx*(w/2-.08),y+1.45,z+dp-.08,.14,.98,.14,'marble');
   jjBox(0,y+1.45,z+dp-.3,w-.5,.98,.04,'dark');jjBox(0,y+2.0,z+dp/2,w+.2,.14,dp+.2,'marble');
   jjDome(0,y+2.07,z+dp/2,.75,{kind:'terracotta',shape:'ribbed'});}}};
/* the Order's chapterhouse at Jimjam (HM-13): KHALL.chapter in the Order's common form, drawn by vncDraw in this dress */
function jjhDrawChapter(G,o){const v=o.v|0,H=o.hall||JJHALL.hall({node:o.node||'HM-13',seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(38871,v,0)});
 const Hc=o.cut?Object.assign({},H,{id:H.id+'.'+o.cut}):H;G.userData.hall=Hc;
 const J=JJ.cur;VERN.cur={D:J.D,G,x:J.x,z:J.z,ry:J.ry,o,r0:REG.length};
 try{vncDraw(G,JJHALL,Hc,JJH_DRESS,o);}finally{VERN.cur=null;}}
/* apart: the sheet does not lay it in a row of its own; 89z-rows.js stands it, whole and cut, beside the Civic row's end */
JJ.def({key:'jj_hall_chapter',name:'The Order\'s chapterhouse (the Long Count chapter)',family:'civic',row:'Civic',apart:true,w:40,d:50,h:22,r:30,
 tags:{type:['civic','multi-family dwelling'],wealth:'civic',lit:true,role:'chapter'},
 build:(G,o)=>{reseed(38871+(o.v|0));jjhDrawChapter(G,o);}});
