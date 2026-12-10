/* ================================================================= MARR: the Order's chapterhouse, drawn (mar_hall_chapter)
   [draw] The chapter's record (87hr, MRHALL: a KHALL.spec) drawn by the Vernacular helper layer's chapter drawer
   (kits/iziz-vernacular/extra/87hc, vncDraw, read in place) in Porta Marr's dress (core/hall PLAN-CHAPTERHOUSES.md, HM-11b;
   kits/marr/README.md, "Architectural Language"): ochre lime wash on a carved cantera plinth, cantera quoins at the outer corners,
   a cantera cornice over an Iziz-orange fascia and a storey band, hipped barrel-tile roofs (teja), shuttered colonial casements
   with wrought-iron rejas on the ground storey, round-headed cantera doorways, the gate's pylons in cantera, a New Orleans
   wrought-iron gallery along the street front's upper storey, iron lacework on the court's upper gallery, azulejo urns of citrus
   in the court's corners, the forecourt's pool a Korta de Plejar basin (its azulejo wall the Order's blue) with a tiered
   fountain, and the tower Marr's own: a Cadiz-style torre-mirador (a cantera socle over the sealed whisper cell, an ochre shaft
   with quoins and the harbour clock, an open arcaded belvedere where the harbour watch keeps its glass, a parapet with urns)
   with the port's signal mast and yard on its roof, whose halyards and the drawer's finial are the aerial. The chapter's own
   room is the harbour log (KHALL.CHAPTERS HM-11b: the tide and ship registers).
   o.v, o.seed, o.node, o.cut ('ground' | 'upper'). Seeds 38551-38599. */
kdef('mrhDiscC',new THREE.CylinderGeometry(1,1,1,40,1).translate(0,.5,0),MAT.maCantera);
kdef('mrhDiscAz',new THREE.CylinderGeometry(1,1,1,40,1).translate(0,.5,0),MAT.maAzulejo);
kdef('mrhWater',new THREE.CylinderGeometry(1,1,1,40,1).translate(0,.5,0),MAT.maWater);
/* the outer corners of the main block (the four ranges' box), quoined in cantera from the plinth to the eaves; the tower's corner
   is the tower's own (D.tower quoins it) */
function mrhQuoins(F,col){const R=F.ranges.filter(g=>/^(front|left|right|back)$/.test(g.id));if(!R.length)return;const ht=F.heights,pl=ht.plinth;
 const x0=Math.min(...R.map(g=>g.x0)),x1=Math.max(...R.map(g=>g.x1)),z0=Math.min(...R.map(g=>g.z0)),z1=Math.max(...R.map(g=>g.z1)),t=F.chapter.tower;
 for(const [cx,cz,sx,sz] of[[x0,z0,-1,-1],[x1,z0,1,-1],[x0,z1,-1,1],[x1,z1,1,1]]){
  if(cx>t.x0-.05&&cx<t.x1+.05&&cz>t.z0-.05&&cz<t.z1+.05)continue;
  const g=R.find(r=>cx>=r.x0-.05&&cx<=r.x1+.05&&cz>=r.z0-.05&&cz<=r.z1+.05),h=g?g.levels.reduce((a,b)=>a+b,0):ht.h0+ht.h1,n=Math.max(3,Math.floor(h/.55)),sh=h/n;
  for(let k=0;k<n;k++){const long=(k&1)===0,qx=long?.5:.34,qz=long?.34:.5;vB('maCantera',cx-sx*(qx/2-.04),pl+k*sh+.02,cz-sz*(qz/2-.04),qx,sh-.04,qz,0,col.stone);}}}
const MRH_DRESS={seed:38551,
 it:{wall:'vPlaster',inner:'vPlaster',plinth:'maCantera',yard:'maCantera',shed:'vPlaster',earth:'vClayB'},
 cols(H){return{wall:MA_OCHRE(),inner:vC(0xeee2c8),em:vC(H.style.emblem),band:MA_OR(),white:MA_LIME(),stone:MA_CANT(),stoneD:MA_CANTD(),dark:MA_WOOD(),tim:MA_WOOD(),
  gold:vC(0xc8a23a),earth:vC(0xa87a50),straw:vC(0xc8b070),bronze:vC(0x9a7a3a),iron:MA_IRON(),roof:MA_TILE(),anc:vC(0xd2cec6),leaf:vC(vPick(MPAL.foliage))};},
 /* hipped barrel-tile roofs (teja) over a short eave, as Marr's houses and civic wings have */
 roof(x,y,z,w,d,ry,col,H,g){vnHipRoof('maHipTile',x,y+.12,z,w,d,Math.max(1.5,d*.28),ry,col.roof,.4);},
 /* the colonial casement: cantera reveal, muntins, louvered shutters; a wrought-iron reja on the ground storey */
 win(x,y,z,ry,w,h,col,H,slit){if(slit){vnWin(x,y,z,ry,w,h,'open','maCantera',col.stone,false);return;}
  maShutterWin(x,y,z,ry,w,h,vLit(),col.stone,col.dark,y<H.frame.heights.plinth+H.frame.heights.h0?col.iron:null);},
 /* a round-headed doorway in a cantera surround with its keystone */
 door(x,y,z,ry,w,h,col,H){maArch(x,y,z,ry,w,h,{fill:'DOOR',band:col.stone,key:col.stone,leafC:col.dark,bw:.14,sill:false});},
 drumWall:MPAL.lime[0],pylon:MPAL.cantera[0],
 /* a cantera cornice over an Iziz-orange fascia at the eaves, and a cantera storey band where a range has two storeys */
 band(g,y,col,H,rich){const pl=y-g.levels.reduce((a,b)=>a+b,0);
  for(const f of['N','S','E','W']){const ax=f==='N'||f==='S',x=f==='E'?g.x1:f==='W'?g.x0:(g.x0+g.x1)/2,z=f==='S'?g.z1:f==='N'?g.z0:(g.z0+g.z1)/2,l=(ax?g.x1-g.x0:g.z1-g.z0)+.2;
   vnhFace('maCantera',f,x,y-.78,z,l,.26,.12,0,col.stone);vnhFace('vPlaster',f,x,y-1.0,z,l-.04,.14,.06,0,col.band);
   if(g.levels.length>1)vnhFace('maCantera',f,x,pl+g.levels[0]-.1,z,l,.2,.1,0,col.stone);}},
 /* the torre-mirador: a rusticated cantera socle (the whisper cell's storey: no window), an ochre shaft with quoins, shuttered
    windows where it rises clear of the ranges, the harbour clock on the court side, the open belvedere (two round arches a face,
    the harbour watch's glass on its tripod), a cantera roof with a parapet and urns, and the signal mast with its yard and
    flags; the drawer stands the Order's bell frame and the finial on the roof (at t.h + 0.1) */
 tower(t,col,H){const tx=(t.x0+t.x1)/2,tz=(t.z0+t.z1)/2,tw=t.x1-t.x0,ht=H.frame.heights,pl=ht.plinth,s0=pl+ht.h0,head=3.6,top=t.h,by=top-head,hw=tw/2;
  vB('maCantera',tx,pl,tz,tw+.12,ht.h0,tw+.12,0,col.stone);
  for(let k=1;k<4;k++)vB('maCantera',tx,pl+k*ht.h0/4-.03,tz,tw+.2,.06,tw+.2,0,col.stoneD);
  vB('maCantera',tx,s0,tz,tw+.28,.24,tw+.28,0,col.stone);
  vB('vPlaster',tx,s0+.24,tz,tw,by-s0-.24,tw,0,col.wall);maQuoins(tx,s0+.24,tz,tw,by-s0-.24,tw,0,col.stone,.5);
  /* windows: the outward faces (N, W) on two storeys, the east face high; the south face carries the clock */
  const face=(f,y,w,h)=>{const ax=f==='N'||f==='S',x=f==='E'?tx+hw:f==='W'?tx-hw:tx,z=f==='S'?tz+hw:f==='N'?tz-hw:tz;MRH_DRESS.win(x,y,z,vnhRy(f),w,h,col,H,false);};
  for(const f of['N','W']){face(f,s0+1.1,.9,1.4);face(f,by-2.5,.9,1.4);}face('E',by-2.5,.9,1.4);
  {const yc=by-1.75,fz=tz+hw;vnhFace('maCantera','S',tx,yc-1.05,fz,2.1,2.1,.1,0,col.stone);kput('maDisc',[tx,yc,fz+.13],null,[.82,.82,.05],col.white);
   kput('maRing',[tx,yc,fz+.13],vQ(0,Math.PI/2,0),[.86,.86,.5],col.stone);
   for(let k=0;k<12;k++){const a=k/12*Math.PI*2;vB('vIron',tx+Math.sin(a)*.68,yc+Math.cos(a)*.68-.04,fz+.17,.05,.08,.02,0,col.iron);}
   vB('vIron',tx,yc,fz+.18,.05,.62,.02,0,col.iron);vB('vIron',tx+.2,yc-.025,fz+.19,.42,.05,.02,0,col.iron);vBall('vBall',tx,yc,fz+.19,.05,col.gold);}
  /* the belvedere: its floor cornice, an open arcade on each face, corner piers, the roof slab and the parapet */
  vB('maCantera',tx,by,tz,tw+.5,.3,tw+.5,0,col.stone);
  const ay=by+.3,ah=2.7,pw=.6,span=(tw-3*pw)/2;
  for(const f of['N','S','E','W']){const x=f==='E'?tx+hw:f==='W'?tx-hw:tx,z=f==='S'?tz+hw:f==='N'?tz-hw:tz;maArcade(x,ay,z,vnhRy(f),2,span,ah,pw,col.stone,col.band,{fill:'O'});}
  for(const sx of[-1,1])for(const sz of[-1,1])vB('maCantera',tx+sx*(hw+.05),ay,tz+sz*(hw+.05),.5,ah,.5,0,col.stone);
  vB('maCantera',tx,ay+ah,tz,tw+.6,top+.1-(ay+ah),tw+.6,0,col.stone);
  maParapet(tx,top+.1,tz,tw+.4,tw+.4,0,col.wall,col.stone,.55,true);
  /* the harbour watch's glass on its tripod in the belvedere, trained on the harbour mouth */
  {const gx=tx+hw*.45,gz=tz+hw*.45,gy=ay+1.25;for(let k=0;k<3;k++){const a=k/3*Math.PI*2;vBeam([gx+Math.sin(a)*.45,ay,gz+Math.cos(a)*.45],[gx,gy,gz],.035,col.dark);}
   vBeam([gx-.35,gy+.05,gz-.35],[gx+.45,gy+.22,gz+.45],.075,col.bronze,'vIron');}
  /* the signal mast in the roof's outward corner: the yard, the harbour's flags, the halyards (the aerial's wires) */
  {const mx=tx-hw+.75,mz=tz-hw+.75,my=top+.1,mh=6.2,yy=my+mh-1.1,fl=[0xc83a2a,0xe8c040,0x2a56a8,0xf2ece0];
   vPst('vPost',mx,my,mz,.1,mh,col.dark);vBall('vBall',mx,my+mh+.08,mz,.13,col.gold);
   vB('vWood',mx,yy,mz,3.4,.1,.1,0,col.dark);
   for(let k=0;k<4;k++){const x=mx-1.35+k*.9;vB('vIron',x,yy-.7,mz,.015,.7,.015,0,col.iron);vB('vClothB',x,yy-1.25,mz,.5,.55,.02,0,vC(fl[k]));}
   for(const s of[-1,1])vBeam([mx+s*1.65,yy,mz],[tx+s*(hw-.3),my+.45,tz-hw+.08],.018,col.iron,'vIron');}},
 /* the forecourt's pool as a Korta de Plejar basin: a cantera footing, the basin's azulejo wall in the Order's blue, a cantera
    rim, the water, and a tiered fountain on a cantera shaft */
 pool(p,col,H){const blue=vC(0x2a56a8);kput('mrhDiscC',[p.x,0,p.z],null,[p.r+.55,.2,p.r+.55],col.stone);
  kput('mrhDiscAz',[p.x,0,p.z],null,[p.r+.3,.5,p.r+.3],blue);kput('mrhWater',[p.x,0,p.z],null,[p.r+.2,.52,p.r+.2],vC(MPAL.water[0]));
  kput('maRing',[p.x,.5,p.z],null,[p.r+.3,1.5,p.r+.3],col.stone);
  vPst('maDrumC',p.x,.52,p.z,.3,.85,col.stone);kput('mrhDiscAz',[p.x,1.37,p.z],null,[.85,.14,.85],blue);kput('maRing',[p.x,1.51,p.z],null,[.86,1,.86],col.stone);
  kput('maUrnAz',[p.x,1.51,p.z],null,[.36,.62,.36],blue);},
 /* Marr in the court: the New Orleans iron gallery on the street front, iron lacework on the court's upper gallery, azulejo urns
    of citrus in the court's corners, cantera quoins at the outer corners */
 court(F,col,H,cutLv){const Cp=F.chapter,I=Cp.inner,dr=Cp.drum,pl=F.heights.plinth,gal=F.gallery?F.gallery.w:2.2,two=F.storeys>1,gy=pl+F.heights.h0;
  if(cutLv==null){mrhQuoins(F,col);
   const g=F.ranges.find(r=>r.id==='front');
   if(g&&two)maIronGallery((g.x0+g.x1)/2,gy,g.z1,0,g.x1-g.x0-1.2,1.2,F.heights.h1-.1,col.iron,col.dark,{storeys:1,roof:true,tileC:col.roof,pots:true,groundPosts:false});}
  /* the court gallery's lacework: pickets and a low rail on the deck's edge between the inner corners, a frieze under the deck */
  if(two&&cutLv!==0)for(const s of[['N',I.z0],['S',I.z1],['W',I.x0],['E',I.x1]]){const f=s[0],ax=f==='N'||f==='S',a0=(ax?I.x0:I.z0)+gal,a1=(ax?I.x1:I.z1)-gal,l=a1-a0;
   if(l<1)continue;const line=s[1]+(f==='N'||f==='W'?gal:-gal),cx=ax?(a0+a1)/2:line,cz=ax?line:(a0+a1)/2,n=Math.round(l/.3);
   for(let k=1;k<n;k++){const a=a0+l*k/n;vB('vIron',ax?a:line,gy,ax?line:a,.024,.88,.024,0,col.iron);}
   vB('vIron',cx,gy+.14,cz,ax?l:.035,.035,ax?.035:l,0,col.iron);
   vB('vIron',cx,gy-.72,cz,ax?l:.03,.27,ax?.03:l,0,col.iron);}
  /* azulejo urns of citrus in the court's corners, clear of the stair and the drum */
  if(cutLv!==0){const hx=(I.x1-I.x0)/2,hz=(I.z1-I.z0)/2,st=F.stair,fy=pl*.6;
   for(const sx of[-1,1])for(const sz of[-1,1]){const x=(I.x0+I.x1)/2+sx*(hx-gal-1),z=I.cz+sz*(hz-gal-1);
    if(st&&x>st.x0-1.2&&x<st.x1+1.2&&z>st.z0-1.2&&z<st.z1+1.2)continue;if(Math.hypot(x-dr.x,z-dr.z)<dr.r+1.6)continue;
    kput('maUrnAz',[x,fy,z],null,[1.1,1.1,1.1],vC(0x2a56a8));vPst('vPost',x,fy+.95,z,.07,1.2,col.dark);vBall('vBallW',x,fy+2.45,z,.72,col.leaf,.8);
    for(let k=0;k<5;k++){const a=k/5*Math.PI*2+(sx+sz)*.3;vBall('vBall',x+Math.sin(a)*.62,fy+2.3+(k%2)*.22,z+Math.cos(a)*.62,.08,col.band);}}}}};
/* the Order's chapterhouse at Porta Marr (HM-11b): KHALL.chapter in the Order's common form, drawn by vncDraw in this dress */
function mrhDrawChapter(G,o){const v=o.v|0,H=o.hall||MRHALL.hall({node:o.node||'HM-11b',seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(38571,v,0)});
 const Hc=o.cut?Object.assign({},H,{id:H.id+'.'+o.cut}):H;G.userData.hall=Hc;vncDraw(G,MRHALL,Hc,MRH_DRESS,o);}
VERN.def({key:'mar_hall_chapter',name:'The Order\'s chapterhouse (the chapter at Porta Marr)',family:'The Order of Historians',w:40,d:50,h:24,
 tags:{culture:'iziz',style:'marr',wealth:'civic',lit:true,role:'chapter',type:['civic','multi-family dwelling']},
 build:(G,o)=>{reseed(38571+(o.v|0));mrhDrawChapter(G,o);}});
