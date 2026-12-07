/* ================================================================= DALAB: the Order's chapterhouse, drawn (dalab_hall_chapter)
   [draw] The regional chapter's record (87hr, DAHALL: a KHALL.spec) drawn by the Vernacular helper layer's chapter drawer
   (kits/iziz-vernacular/extra/87hc, vncDraw, read in place) in Dalab's dress (core/hall PLAN-CHAPTERHOUSES.md, HM-17): cream
   render on an andesite plinth, an andesite cornice with a relief course on the street, shingle hips, glazed windows in
   andesite surrounds, the gate's pylons in grey andesite with relief on their flanks, a Thracian crepis round the drum, and the
   tower a plain stone stele-tower with a relief face and a squared head. NO RED AND NO TEAL: the red marks what is holy and the
   God's light is the priests'; the Order is a guest, "colder but cordial". So no God windows, no fret, no glaze: the Order's
   blue and saffron are its own (VNC), and the cone keeps the Order's terracotta (PLAN-CHAPTERHOUSES.md, question 3: the only
   exceptions are Kautoa's and Roketstad's).
   o.v, o.seed, o.node, o.cut ('ground' | 'upper'). Seeds 38451-38499 (the halls' block). */
const DAH_DRESS={seed:38451,
 it:{wall:'vPlaster',inner:'vPlaster',plinth:'vStone',yard:'vStone',shed:'vStone',earth:'vClayB'},
 cols(H){return{wall:dCol(DPAL.cream),inner:vC(0xece2cc),em:vC(H.style.emblem),band:dCol(DPAL.stone),white:dCol(DPAL.cream),stone:dCol(DPAL.stone),dark:dCol(DPAL.woodGrey),
  tim:dCol(DPAL.wood),gold:dCol(DPAL.gold),earth:dCol(DPAL.earth),straw:dCol(DPAL.thatch),bronze:vC(0x9a7a3a),iron:vC(0x2e2a26),roof:dCol(DPAL.shingle),anc:vC(0xd2cec6)};},
 roof(x,y,z,w,d,ry,col,H,g){vnHipRoof('vHipS',x,y,z,w,d,Math.max(1.4,d*.26),ry,col.roof,.6);},
 win(x,y,z,ry,w,h,col,H,slit){vnWin(x,y,z,ry,w,h,slit?'open':vLit()?'lit':'glass','vStone',col.stone,false);},
 door(x,y,z,ry,w,h,col,H){vnDoor(x,y,z,ry,w,h,'vStone',col.stone,col.dark,false);},
 drumWall:0xe8dcc0,pylon:0x8a8478,
 /* the stele-tower: an andesite shaft on a stepped base, a relief course up its street face, a squared head on which the drawer
    stands the Order's bell frame */
 tower(t,col,H){const tx=(t.x0+t.x1)/2,tz=(t.z0+t.z1)/2,tw=t.x1-t.x0,pl=.45,st=col.stone,hd=st.clone().multiplyScalar(1.08);
  vB('vStone',tx,pl,tz,tw+.5,.5,tw+.5,0,st);vB('vStone',tx,pl+.5,tz,tw+.2,.4,tw+.2,0,hd);
  vB('vStone',tx,pl+.9,tz,tw,t.h-pl-1.6,tw,0,st);
  dnReliefBand(tx,pl+1.4,t.z1,0,tw*.5,t.h-pl-3.4,st);
  vB('vStone',tx,t.h-.7,tz,tw+.4,.4,tw+.4,0,hd);vB('vStone',tx,t.h-.3,tz,tw+.2,.3,tw+.2,0,st);},
 band(g,y,col,H,rich){for(const f of['N','S','E','W']){const ax=f==='N'||f==='S',x=f==='E'?g.x1:f==='W'?g.x0:(g.x0+g.x1)/2,z=f==='S'?g.z1:f==='N'?g.z0:(g.z0+g.z1)/2,l=(ax?g.x1-g.x0:g.z1-g.z0)+.16;
  vnhFace('vStone',f,x,y-.5,z,l,.32,.1,0,col.stone);}
  /* the street face of the front range carries a relief course under its cornice */
  if(g.id==='front')dnReliefBand((g.x0+g.x1)/2,y-1.25,g.z1,0,g.x1-g.x0-.6,.62,col.stone);},
 court(F,col,H,cutLv){const Cp=F.chapter,dr=Cp.drum,g=F.gate,gx=(g.x0+g.x1)/2,st=col.stone,trim=st.clone().multiplyScalar(1.08);
  /* the Thracian crepis round the drum, opened at its door */
  dnTumulusCrepis(dr.x,0,dr.z,dr.r+.62,F.heights.plinth*.6+.25,0,2.4,st,trim);
  /* relief on the outer flanks of the gate's pylons */
  if(cutLv==null||cutLv===0)for(const sx of[-1,1]){const px=gx+sx*(g.w/2+.7);dnReliefBand(px+sx*.7,.6,g.z-.3,sx*Math.PI/2,.8,g.h,st);}}};
/* the Order's chapterhouse at Dalab (HM-17): KHALL.chapter in the Order's common form, drawn by vncDraw in this dress */
function dahDrawChapter(G,o){const v=o.v|0,H=o.hall||DAHALL.hall({node:o.node||'HM-17',seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(38471,v,0)});
 const Hc=o.cut?Object.assign({},H,{id:H.id+'.'+o.cut}):H;G.userData.hall=Hc;vncDraw(G,DAHALL,Hc,DAH_DRESS,o);}
dDef({key:'dalab_hall_chapter',name:'The Order\'s chapterhouse (the regional chapter at Dalab)',family:'civic',w:76,d:56,h:22,
 tags:{culture:'yuni-order',type:['civic','multi-family dwelling'],wealth:'civic',lit:true,role:'chapterhouse'},
 build:(G,o)=>{reseed(38471+(o.v|0));dahDrawChapter(G,o);}});
