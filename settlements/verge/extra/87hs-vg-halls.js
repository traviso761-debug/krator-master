/* ================================================================= VERGE: the Order's chapterhouse, drawn (vg_hall_chapter)
   [draw] The chapter's record (87hr, VGHALL: a KHALL.spec) drawn by the Vernacular helper layer's chapter drawer
   (kits/iziz-vernacular/extra/87hc, vncDraw, read in place) in Lower Verge's dress (core/hall PLAN-CHAPTERHOUSES.md, HM-09:
   "Yuni earth stepped down the scarp in two terraces; the galleries open over the cataract; the spire on the upper terrace, its
   aerial on the rim"). Yuni's earth, as the plan's answer 2 has it (banco, toron and the Sankore spire are Yuni's, worn where
   Yuni's earth is the host's): banco walls (the Locus pack's earth.banco, the set Yuni's buildings wear on Verge's own page),
   a battered talus at the foot of every outer wall, rows of torons (the scaffold sticks left in the wall), pinnacle-buttresses
   rising through the parapets, the flat roofs behind pinnacled parapets, deep-set windows in timber, laterite plinths. The
   tower is a Sankore spire: a tapering banco cone of a tower bristling with torons, ostrich eggs on its crown; the drawer stands
   the Order's bell on it and its finial is the aerial. The gate's pylons carry pinnacles and gilt balls; the street wall is
   buttressed by pinnacles. The Order's own parts keep the Order's colours (the drawer's VNC): the drum's cone terracotta, the
   blue in mosaic and glass, the saffron in cloth.
   THE SCARP (what the frame allows: the frame is one level): o.terrace lifts the chapter onto a banco terrace that many metres
   above the street (the lower terrace), with a flight up to the gate; behind it the laterite scarp rises to the upper terrace
   at the back range's wall head, the back range and the tower built into it, and a stair climbs the east flank to the rim.
   The galleries over the cataract are not drawn (Verge's KNOWN_ISSUES.md).
   o.v, o.seed, o.node, o.cut ('ground' | 'upper'), o.terrace (metres; 0: none). Seeds 38651-38799 (vncDraw takes the dress's + 50). */
MAT.vgBanco=MAT.plaster.clone();MAT.vgBanco.color.set(0xffffff);   /* bound to the Locus pack's banco (88y-vgch-matlib.js); ?mat=proc: the plaster's map */
MAT.vgRock=MAT.stone.clone();MAT.vgRock.color.set(0xffffff);     /* the scarp's laterite: the Vernacular pack's rubble rock (88y-vgch-matlib.js) */
kdef('vgBancoB',new THREE.BoxGeometry(1,1,1),MAT.vgBanco);
kdef('vgRockB',new THREE.BoxGeometry(1,1,1),MAT.vgRock);
kdef('vgPinE',vnWedgeGeo(.4,.4),MAT.vgBanco);        /* a pinnacle: a tapering banco post, base at y 0 */
kdef('vgTalus',vnWedgeGeo(1,.02),MAT.vgBanco);       /* the batter: a prism set half in the wall's face */
kdef('vgSpire',vnWedgeGeo(.62,.62),MAT.vgBanco);     /* the Sankore spire's body */
let VGC_TERRACE=0;
/* a base-at-y wedge item (vnWedgeGeo stands on 0) */
function vgcK(item,x,y,z,w,h,d,ry,c){kput(item,[x,y,z],ry?qEuler(0,ry,0):null,[w,h,d],c||null);}
/* a face of a range, outward: its line, its length, its rotation */
function vgcFace(g,f){const ax=f==='N'||f==='S';return{f,ax,a0:ax?g.x0:g.z0,l:ax?g.x1-g.x0:g.z1-g.z0,fx:f==='E'?g.x1:g.x0,fz:f==='S'?g.z1:g.z0,ry:vnhRy(f)};}
const vgcAt=(F,a)=>F.ax?[a,F.fz]:[F.fx,a];
/* one toron: a stick out of the face at (x, y, z), 0.45 proud */
function vgcToron(x,y,z,ry,c){const p=loc(x,z,0,.15,ry);vB('vWood',p[0],y,p[1],.09,.09,.6,ry,c);}
/* a pinnacle-buttress engaged to a face: w wide, proud p, from y0 to y1, its tip and (gilt) a ball */
function vgcPier(x,y0,z,ry,w,p,y1,c,ball){const q=loc(x,z,0,p/2-.06,ry);vgcK('vgPinE',q[0],y0,q[1],w,y1-y0,p+.12,ry,c);
 if(ball)vBall('vBall',q[0],y1+ball*.8,q[1],ball,ball>.14?vC(0xd8a838):vC(0xf2ece0));}
const VGC_DRESS={seed:38651,
 it:{wall:'vgBancoB',inner:'vPlaster',plinth:'vStone',yard:'vgBancoB',shed:'vgBancoB',earth:'vClayB'},
 cols(H){return{wall:vC(0xb98a62),inner:vC(0xe8d6bc),em:vC(H.style.emblem),band:vC(0x9a6a48),white:vC(0xf2ece0),stone:vC(0x8e5a3c),dark:vC(0x4a3424),
  tim:vC(0x6e5236),gold:vC(0xd8a838),earth:vC(0xa87650),straw:vC(0xc8b070),bronze:vC(0x9a7a3a),iron:vC(0x2e2a26),roof:vC(0xa87e5a),anc:vC(0xd2cec6)};},
 /* the Sahel flat roof: an earth slab behind a parapet, pinnacles along its long sides, spouts out over the faces */
 roof(x,y,z,w,d,ry,col,H,g){const pc=col.wall,rc=col.roof,ph=.8,t=.32,W=w+.2,Dd=d+.2;
  vB('vgBancoB',x,y-.02,z,W-.04,.24,Dd-.04,ry,rc);
  for(const s of[-1,1]){const p=loc(x,z,0,s*(Dd/2-t/2),ry);vB('vgBancoB',p[0],y,p[1],W,ph,t,ry,pc);const q=loc(x,z,s*(W/2-t/2),0,ry);vB('vgBancoB',q[0],y,q[1],t,ph,Dd-2*t,ry,pc);}
  const n=Math.max(2,Math.round(W/2.4));for(const s of[-1,1])for(let k=0;k<=n;k++){const p=loc(x,z,-W/2+.2+(W-.4)*k/n,s*(Dd/2-t/2),ry);vgcK('vgPinE',p[0],y+ph,p[1],.42,.62,.42,ry,pc);}
  if(g&&g.id!=='lodge'){const m=Math.max(1,Math.round(W/6));for(const s of[-1,1])for(let k=0;k<m;k++){const p=loc(x,z,-W/2+W*(k+.5)/m,s*(Dd/2+.3),ry);vB('vWood',p[0],y+.12,p[1],.16,.14,.8,ry,col.dark);}}},
 win(x,y,z,ry,w,h,col,H,slit){const ww=w*.78,hh=h*.86;vnWin(x,y+.06,z,ry,ww,hh,slit?'open':vLit()?'lit':'glass','vWood',col.dark,false);
  const p=loc(x,z,0,.16,ry);vB('vWood',p[0],y+hh+.12,p[1],ww+.7,.12,.3,ry,col.tim);vB('vgBancoB',p[0],y-.1,p[1],ww+.4,.12,.26,ry,col.wall);},
 door(x,y,z,ry,w,h,col,H){vnDoor(x,y,z,ry,w,h,'vWood',col.dark,col.tim,false);},
 drumWall:0xd2aa80,
 /* the Sankore spire: a laterite socle, the banco body tapering to six tenths of its foot, torons in rows up its four faces,
    a crown on which the drawer stands the Order's bell frame, pinnacles at the crown's mid-sides with ostrich eggs */
 tower(t,col,H){const tx=(t.x0+t.x1)/2,tz=(t.z0+t.z1)/2,tw=t.x1-t.x0,pl=.45,B=tw+.8,H1=t.h-pl-.9,top=B*.62;
  vB('vStone',tx,pl-.05,tz,B+.3,.5,B+.3,0,col.stone);
  vgcK('vgSpire',tx,pl+.45,tz,B,H1-.45,B,0,col.wall);
  vB('vgBancoB',tx,t.h-.9,tz,top+.5,.45,top+.5,0,col.wall);vB('vgBancoB',tx,t.h-.45,tz,top+.25,.45,top+.25,0,col.band);
  for(const[sx,sz]of[[0,1],[0,-1],[1,0],[-1,0]])vgcPier(tx+sx*(top/2+.05),t.h-.45,tz+sz*(top/2+.05),Math.atan2(sx,sz),.5,.4,t.h+1.1,col.wall,.13);
  const hw=y=>(B-(B-top)*(y-pl-.45)/(H1-.45))/2;
  for(let y=pl+1.6;y<t.h-1.6;y+=1.45){const h=hw(y),n=Math.max(3,Math.round(h*2/.95));
   for(const[f,ry]of[['S',0],['N',Math.PI],['E',Math.PI/2],['W',-Math.PI/2]])for(let k=0;k<n;k++){const a=-h+.45+(2*h-.9)*(k+.5)/n,
    x=f==='E'?tx+h:f==='W'?tx-h:tx+a,z=f==='S'?tz+h:f==='N'?tz-h:tz+a;vgcToron(x,y,z,ry,col.tim);}}},
 /* the street faces' dress: the talus, the pinnacle-buttresses between the windows, the torons in rows; on the faces that look
    out (and the front range's two ends), drawn when the chapter stands whole */
 band(g,y,col,H,rich){if(g.id==='lodge')return;const pl=.45,lv=g.levels,h0=lv[0],y2=pl+lv.reduce((a,b)=>a+b,0),Cp=H.frame.chapter,pas=Cp.passage;
  const faces=g.id==='front'?['S','W','E']:g.id==='left'?['W']:g.id==='right'?['E']:g.id==='back'&&!(VGC_TERRACE>0)?['N']:[];   /* the back range is built into the scarp */
  for(const f of faces){const F=vgcFace(g,f),end=g.id==='front'&&f!=='S',n=end?1:Math.max(1,Math.floor(F.l/3.4));
   {const c=vgcAt(F,F.a0+F.l/2);
    if(!(g.id==='front'&&f==='S'))vgcK('vgTalus',c[0],0,c[1],F.l+.2,1.0,1.2,F.ry,col.wall);
    else for(const s of[-1,1]){const a0=s<0?F.a0:pas.x1+.2,a1=s<0?pas.x0-.2:F.a0+F.l,q=vgcAt(F,(a0+a1)/2);vgcK('vgTalus',q[0],0,q[1],a1-a0,1.0,1.2,F.ry,col.wall);}}
   const piers=[];if(!end)for(let k=0;k<=n;k++){const a=F.a0+F.l*k/n;if(g.id==='front'&&f==='S'&&Math.abs(a)<pas.x1+.8)continue;piers.push(a);}
   for(const a of piers){const p=vgcAt(F,a);vgcPier(p[0],0,p[1],F.ry,.62,.5,y2+1.5,col.wall,a===F.a0||a===F.a0+F.l?.18:.1);}
   for(const yy of[pl+2.75,pl+h0+2.85].filter(v=>v<y2-.2)){const m=Math.max(2,Math.round(F.l/1.1));
    for(let k=0;k<m;k++){const a=F.a0+F.l*(k+.5)/m;if(piers.some(b=>Math.abs(b-a)<.55))continue;if(g.id==='front'&&f==='S'&&Math.abs(a)<pas.x1+.3)continue;const p=vgcAt(F,a);vgcToron(p[0],yy,p[1],F.ry,col.tim);}}}
  /* the Order's band on the street face of the front range, under the parapet: the blue between two white courses */
  if(g.id==='front'){const F=vgcFace(g,'S'),cx=(g.x0+g.x1)/2;vnhFace('vPlaster','S',cx,y-.42,g.z1,F.l+.1,.1,.06,0,vC(0xf2eee2));vnhFace('vPlaster','S',cx,y-.3,g.z1,F.l+.1,.16,.06,0,vC(0x2a56a8));
   vnhFace('vPlaster','S',cx,y-.14,g.z1,F.l+.1,.1,.06,0,vC(0xf2eee2));}},
 /* the terraces, the scarp and the street wall's pinnacles; the pylons' crowns */
 court(F,col,H,cutLv){const Cp=F.chapter,g=F.gate,gx=(g.x0+g.x1)/2,c=F.court,T=VGC_TERRACE,R=F.ranges.filter(q=>q.id!=='drum'&&q.id!=='lodge');
  const X0=Math.min(...R.map(q=>q.x0)),X1=Math.max(...R.map(q=>q.x1)),Z0=Math.min(...R.map(q=>q.z0)),Z1=c.z1,top=F.heights.plinth+F.heights.h0+F.heights.h1-.1;
  if(T>0){const tc=col.wall.clone().multiplyScalar(.9),xa=X0-1.2,xb=X1+4.6,za=Z0+.35,zb=Z1+.9;
   /* the lower terrace: a banco platform under the whole house, battered on its three open faces */
   vB('vgBancoB',(xa+xb)/2,-T,(za+zb)/2,xb-xa,T,zb-za,0,tc);
   const sw=3.4,run=.3,nst=Math.max(4,Math.round(T/.19)),rise=T/nst;
   for(const s of[-1,1]){const a0=s<0?xa:gx+sw/2+.3,a1=s<0?gx-sw/2-.3:xb;vgcK('vgTalus',(a0+a1)/2,-T,zb,a1-a0,T*.9,1.8,0,tc);}
   vgcK('vgTalus',xa,-T,(za+zb)/2,zb-za,T*.9,1.8,-Math.PI/2,tc);vgcK('vgTalus',xb,-T,(za+zb)/2,zb-za,T*.9,1.8,Math.PI/2,tc);
   /* the flight down from the gate to the street */
   for(let k=0;k<nst;k++)vB('vStone',gx,-T,zb+run*(nst-k-.5),sw,rise*(k+1),run+.01,0,col.stone);
   for(const s of[-1,1])vB('vgBancoB',gx+s*(sw/2+.2),-T,zb+run*nst/2,.4,T+.5,run*nst,0,col.wall);
   /* the scarp: laterite up to the upper terrace at the back range's wall head, the back range and the tower built into it */
   const zs0=Z0-11,ztop=top,sx0=xa-2,sx1=xb+3,lat=vC(0x9a5c3c);
   vB('vgRockB',(sx0+sx1)/2,-T,(zs0+za)/2,sx1-sx0,ztop+T,za-zs0,0,lat);
   vB('vgBancoB',(sx0+sx1)/2,ztop-.05,(zs0+za)/2-.5,sx1-sx0+.4,.12,za-zs0-1,0,col.earth);
   /* the rim's parapet beside the house, and the stair up the east flank to the upper terrace */
   for(const[a0,a1]of[[sx0+.2,X0-.3],[X1+.3,X1+1.1],[X1+4.2,sx1-.2]])if(a1-a0>.4)vB('vgBancoB',(a0+a1)/2,ztop,za-.25,a1-a0,.9,.36,0,col.wall);
   {const n=Math.round(ztop/.19),rr=ztop/n,rn=.32;for(let k=0;k<n;k++)vB('vStone',X1+2.65,0,za+rn*(n-k-.5),2,rr*(k+1),rn+.01,0,col.stone);}}
  if(cutLv==null||cutLv===0){const z=g.z,wt=3.2;
   /* pinnacle-buttresses on the street wall's face, torons between them; the pylons crowned */
   for(let x=c.x0+.3;x<=c.x1-.3+1e-6;x+=3.2){if(Math.abs(x-gx)<g.w/2+1.7)continue;vgcPier(x,0,z,0,.6,.5,wt+.95,col.wall,.1);
    for(const u of[1.1,2.1])if(x+u<c.x1-.3&&Math.abs(x+u-gx)>g.w/2+1.6)vgcToron(x+u,2.5,z,0,col.tim);}
   for(const sx of[-1,1]){const px=gx+sx*(g.w/2+.7),ph=g.h+1.6+.35;vgcK('vgPinE',px,ph,z-.3,.9,1.3,.8,0,col.wall);vBall('vBall',px,ph+1.45,z-.3,.2,col.gold);}}}};
/* the Order's chapterhouse at Verge (HM-09): KHALL.chapter in the Order's common form, drawn by vncDraw in this dress */
function vgcDrawChapter(G,o){const v=o.v|0,H=o.hall||VGHALL.hall({node:o.node||'HM-09',seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(38671,v,0)});
 const Hc=o.cut?Object.assign({},H,{id:H.id+'.'+o.cut}):H;G.userData.hall=Hc;VGC_TERRACE=o.terrace==null?0:o.terrace;vncDraw(G,VGHALL,Hc,VGC_DRESS,o);VGC_TERRACE=0;}
VERN.def({key:'vg_hall_chapter',name:'The Order\'s chapterhouse (the chapter at Verge)',family:'The Order of Historians',w:50,d:64,h:24,
 tags:{culture:'yuni-order',style:'verge',wealth:'civic',lit:true,role:'chapter',type:['civic','multi-family dwelling']},
 build:(G,o)=>{reseed(38671+(o.v|0));vgcDrawChapter(G,o);}});
