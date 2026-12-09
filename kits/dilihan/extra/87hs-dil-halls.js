/* ================================================================= DILIHAN: the Order's chapterhouse, drawn (dil_hall_chapter)
   [draw] The chapter's record (87hr, DLHALL: a KHALL.spec) drawn by the Vernacular helper layer's chapter drawer
   (kits/iziz-vernacular/extra/87hc, vncDraw, read in place) in Dilihan's dress (core/hall PLAN-CHAPTERHOUSES.md, HM-13b):
   oxblood and red kiln brick on a laterite plinth, cream lime stringcourses with Iziz-orange fascias, hipped terracotta roofs
   with louvered monitors on the long ranges, jalousie-shuttered windows under sun hoods, the upper gallery's parapet a brick
   jali, the forecourt's pool a turquoise impluvium (the Order's blue in its coping), zeer jars in the galleries, Iziz-orange
   shade sails over the court's corners, the drum hall in banded ochre brick, and the tower a malqaf wind-catcher (the aerial in
   its shaft).
   o.v, o.seed, o.node, o.cut ('ground' | 'upper'). Seeds 39851-39899. */
/* the drum hall in banded ochre brick (vncDraw's D.drum): a closed drum and the cut drum's open low wall, on the kit's ochre brick */
kdef('dlhDrum',new THREE.CylinderGeometry(1,1,1,36,1).translate(0,.5,0),MAT.dlBrickOchre);
kdef('dlhDrumO',new THREE.CylinderGeometry(1,1,1,36,1,true).translate(0,.5,0),MAT.dlBrickOchre);
const DLH_DRESS={seed:39851,
 it:{wall:'dlBrickB',inner:'vPlaster',plinth:'dlLateriteB',yard:'vStone',shed:'vStone',earth:'vClayB'},
 cols(H){return{wall:vC(dlnPick(DL_PAL.brickDeep)),inner:vC(0xeadcc0),em:vC(H.style.emblem),band:vC(dlnPick(DL_PAL.orange)),white:vC(dlnPick(DL_PAL.mortar)),
  stone:vC(dlnPick(DL_PAL.laterite)),dark:vC(dlnPick(DL_PAL.louver)),tim:vC(dlnPick(DL_PAL.louver)),gold:vC(dlnPick(DL_PAL.gilt)),earth:vC(0xa86a48),straw:vC(0xc8b070),
  bronze:vC(0x9a7a3a),iron:vC(0x4a4a4e),roof:vC(dlnPick(DL_PAL.tile)),anc:vC(0xd2cec6)};},
 /* hipped terracotta over an orange fascia; a louvered monitor on a range long enough to need one */
 roof(x,y,z,w,d,ry,col,H,g){dlnMonitorRoof(x,y+.2,z,w,d,Math.max(1.3,d*.24),ry,{over:.7,monitor:w>=14,monW:Math.min(w*.5,10)});},
 win(x,y,z,ry,w,h,col,H,slit){dlnOpenWin(x,y,z,ry,w,h,{hoodOut:.5});},
 door(x,y,z,ry,w,h,col,H){vnDoor(x,y,z,ry,w,h,'dlMortarB',col.band,col.dark,false);},
 drumWall:0xfff0dc,drum:{closed:'dlhDrum',open:'dlhDrumO'},
 /* the malqaf: a banded brick shaft on a laterite socle, the four-way scoop head (corner piers, the X baffle, louver slats), a
    flat lime cap under an orange fascia on which the drawer stands the Order's bell frame */
 tower(t,col,H){const tx=(t.x0+t.x1)/2,tz=(t.z0+t.z1)/2,tw=t.x1-t.x0,pl=.45,head=Math.min(2.4,t.h*.18),sh=t.h-pl-head-.3;
  dlnPlinth(tx,pl-.6,tz,tw,tw,.8,0);
  vB('dlBrickBandB',tx,pl+.2,tz,tw,sh-.2,tw,0,col.wall);dlnRingBox('dlMortarB',tx,pl+sh*.5,tz,tw+.18,.22,tw+.18,.24,0,col.white);
  dlnRingBox('dlMortarB',tx,pl+sh,tz,tw+.24,.18,tw+.24,.28,0,col.white);
  const sy=pl+sh+.18,pw=Math.max(.45,tw*.14);
  for(const sx of[-1,1])for(const sz of[-1,1])vB('dlBrickB',tx+sx*(tw/2-pw/2),sy,tz+sz*(tw/2-pw/2),pw,head,pw,0,col.wall);
  for(const r of[Math.PI/4,-Math.PI/4])vB('dlMortarB',tx,sy,tz,tw*1.2,head,.12,r,col.white);
  for(let k=1;k<4;k++)dlnRingBox('vWood',tx,sy+head*k/4,tz,tw-.02,.06,tw-.02,.1,0,col.dark);
  dlnRingBox('vWood',tx,sy+head,tz,tw+.5,.14,tw+.5,.24,0,col.band);vB('dlMortarB',tx,sy+head+.14,tz,tw+.6,t.h-(sy+head+.14)+.1,tw+.6,0,col.white);},
 band(g,y,col,H,rich){for(const f of['N','S','E','W']){const ax=f==='N'||f==='S',x=f==='E'?g.x1:f==='W'?g.x0:(g.x0+g.x1)/2,z=f==='S'?g.z1:f==='N'?g.z0:(g.z0+g.z1)/2,l=(ax?g.x1-g.x0:g.z1-g.z0)+.16;
  vnhFace('dlMortarB',f,x,y-.62,z,l,.22,.08,0,col.white);vnhFace('vWood',f,x,y-.4,z,l,.1,.06,0,col.band);}},
 /* the turquoise impluvium: a square basin on the pool's circle, its coping banded in the Order's blue */
 pool(p,col,H){const w=p.r*2+.6;dlnImpluvium(p.x,0,p.z,w,w,0,{fountain:true});dlnRingBox('vPlaster',p.x,.34,p.z,w,.04,w,.32,0,vC(0x2a56a8));},
 court(F,col,H,cutLv){const Cp=F.chapter,I=Cp.inner,dr=Cp.drum,pl=F.heights.plinth,gal=F.gallery?F.gallery.w:2.2,pas=Cp.passage,two=F.storeys>1,gy=pl+F.heights.h0;
  /* the upper gallery's parapet: a brick jali in each bay between the piers */
  if(two&&cutLv!==0)for(const s of[['N',I.z0],['S',I.z1],['W',I.x0],['E',I.x1]]){const f=s[0],ax=f==='N'||f==='S',a0=ax?I.x0:I.z0,a1=ax?I.x1:I.z1,l=a1-a0,n=Math.max(2,Math.round(l/3.2));
   const line=s[1]+(f==='N'||f==='W'?gal:-gal),ry=f==='N'?0:f==='S'?Math.PI:f==='W'?Math.PI/2:-Math.PI/2;
   for(let k=0;k<n;k++){const a=a0+l*(k+.5)/n,bw=l/n-.62;if(bw<.8)continue;dlnJali(ax?a:line,gy+.12,ax?line:a,ry,bw,.72,{openBack:true,c:col.wall});}}
  /* zeer jars in the galleries, against the inner walls */
  if(cutLv!==0)for(const s of[['N',I.z0],['W',I.x0],['E',I.x1]]){const f=s[0],ax=f==='N',in1=f==='N'||f==='W'?.55:-.55,mid=ax?(I.x0+I.x1)/2:(I.z0+I.z1)/2;
   for(const off of[-4,4])dlnZeerCluster(ax?mid+off:s[1]+in1,pl*.6,ax?s[1]+in1:mid+off,3,ax?0:Math.PI/2);}
  /* Iziz-orange shade sails over the court's four corners, clear of the drum's cone and of the galleries, on posts */
  if(cutLv==null){const hx=(I.x1-I.x0)/2,hz=(I.z1-I.z0)/2,cone=dr.r+1.2,sz=Math.min(5.5,Math.min(hx,hz)-gal-.4-cone/Math.SQRT2);
   if(sz>=1.6)for(const sx of[-1,1])for(const szn of[-1,1]){const cx=sx*(hx-gal-.4-sz/2),cz=I.cz+szn*(hz-gal-.4-sz/2),y=gy+(two?2.9:.4);
    dlnShadeSail(cx,y,cz,sz,sz,0,{orange:true,posts:true,postH:y-pl*.6,tiltX:.06*szn,tiltZ:-.05*sx});}}}};
/* the Order's chapterhouse at Dilihan (HM-13b): KHALL.chapter in the Order's common form, drawn by vncDraw in this dress */
function dlhDrawChapter(G,o){const v=o.v|0,H=o.hall||DLHALL.hall({node:o.node||'HM-13b',seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(39871,v,0)});
 const Hc=o.cut?Object.assign({},H,{id:H.id+'.'+o.cut}):H;G.userData.hall=Hc;vncDraw(G,DLHALL,Hc,DLH_DRESS,o);}
VERN.def({key:'dil_hall_chapter',name:'The Order\'s chapterhouse (the chapter at Dilihan)',family:'The Order of Historians',w:40,d:50,h:20,
 tags:{culture:'iziz',style:'dilihan',wealth:'civic',lit:true,role:'chapter',type:['civic','multi-family dwelling']},
 build:(G,o)=>{reseed(39871+(o.v|0));dlhDrawChapter(G,o);}});
