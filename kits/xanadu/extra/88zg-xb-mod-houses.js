/* ================================================================= THE BLACK NINTH: the houses' frames and the defs (XBMOD, PLAN-BANDITS.md XB1)
   [draw]. xbDraw(H) draws a record (88ze, XBMOD.house) at the lot's centre on the ground, front +z: the plinth of basalt
   flags, the frame (windbreak, hut, house, caves, hold), every slot through its part (88zf), the roof, its edge and its top,
   and the extra beside the house. The shattered stage draws everything sooted, a hut's or a house's roof fallen in and lying
   on its floor, the tent half struck (the page's core/ruins watch: targets/bandits/91u).
   The defs xa_xb_raider, xa_xb_sworn, xa_xb_ninth take o.v (mapped to a seed by KMODHOUSE.seedFor), o.seed, o.id, o.world,
   o.frame and o.stage, or o.house (a record, an edit of one). The record rides on the group (G.userData.xbmod).
   Seeds 36401-36499. */
function xbRoofEdge(key,top,y,H){const w=top.w,d=top.d,c=xbSoot(XB_COL.stone,H);
 if(key==='turf_lip'){for(const s of[-1,1]){vB('xbTurfB',0,y,s*(d/2-.12),w+.2,.22,.3,0,XB_COL.white);vB('xbTurfB',s*(w/2-.12),y,0,.3,.22,d-.2,0,XB_COL.white);}return y+.22;}
 const ph=key==='dung_parapet'?.45:.6;
 for(const s of[-1,1]){vB('xbBasB',0,y,s*(d/2-.15),w,ph,.3,0,c);vB('xbBasB',s*(w/2-.15),y,0,.3,ph,d-.6,0,c);}
 if(key==='dung_parapet'){const n=Math.max(3,Math.round(w/.55));for(let i=0;i<n;i++)for(const s of[-1,1])vB('xbDungB',-w/2+w*(i+.5)/n,y+ph,s*(d/2-.15),.42,.16,.3,0,XB_COL.white);return y+ph+.16;}
 if(key==='band_parapet'){for(const s of[-1,1]){vB('xPaint',0,y+ph-.22,s*(d/2+.005),w+.02,.2,.02,0,XB_COL.black);}vB('xPaint',0,y+ph,0,w+.04,.08,d+.04,0,XB_COL.violet);}
 if(key==='flag_parapet'||key==='band_parapet'){for(const sx of[-1,1])for(const sz of[-1,1])xnFlagpole(sx*(w/2-.2),y+ph,sz*(d/2-.2),2.4,XB_COL.black);}
 return y+ph;}
function xbTop(key,top,y,H){const w=top.w,d=top.d;
 if(key==='flag_line'){const a=[-w/2+.3,y,-d/2+.3],b=[w/2-.3,y+1.6,d/2-.3];vPst('xbPole',b[0],y,b[2],.05,1.7,XB_COL.jun);vPst('xbPole',a[0],y,a[2],.05,.2,XB_COL.jun);
  xnPennants([a[0],y+.2,a[2]],[b[0],y+1.7,b[2]],9,[XPAL.black,0x3a2a4a,XPAL.black,0x5a4a3a]);}
 else if(key==='banner_mast'){vPst('xbPole',-w/2+.6,y,-d/2+.6,.08,5.2,XB_COL.jun);const p=[-w/2+.6+.45,y+4.0,-d/2+.6];vB('xPaint',p[0],p[1],p[2],.8,1.1,.04,0,XB_COL.black);
  vB('xPaint',p[0],p[1]+.5,p[2]+.025,.3,.1,.01,0,XB_COL.violet);}
 else if(key==='wheel_gallery'){/* the roof gallery: black prayer wheels under a flat cloth canopy, turned widdershins */
  const n=Math.max(4,Math.round(w/1.0)),gz=-d/2+.9;
  for(let i=0;i<n;i++){const x=-w/2+.8+(w-1.6)*(i+.5)/n;vPst('xbWheel',x,y+.35,gz,.22,.7,XB_COL.black);vPst('xbPole',x,y,gz,.03,1.9,XB_COL.jun);
   vB('xPaint',x,y+.66,gz+.23,.06,.06,.02,0,XB_COL.violet);}
  for(const s of[-1,1])for(const t of[-.6,.6])vPst('xbPole',s*(w/2-.5),y,gz+t,.06,2.2,XB_COL.jun);
  vB('xbYakB',0,y+2.2,gz,w-.8,.06,1.6,0,XB_COL.white);}}
function xbExtra(key,F,H){const x0=F.W/2+.9,c=xbSoot(XB_COL.stone,H);
 if(key==='x_dung'){for(let r=0;r<4;r++)vB('xbDungB',x0+.2,r*.2,-F.D/4,1.0-r*.12,.2,.8-r*.08,0,XB_COL.white);}
 else if(key==='x_leanto'){vB('xbBasB',x0+1.2,0,0,.4,1.0,2.6,0,c);for(const z of[-1.2,1.2]){vPst('xbPole',x0+1.2,1.0,z,.06,.5,XB_COL.jun);vPst('xbPole',x0-.1,0,z,.06,1.8,XB_COL.jun);}
  kput('xbJunB',[x0+.55,1.65,0],qEuler(0,0,-.35),[1.6,.06,2.8],XB_COL.jun);}
 else if(key==='x_teabricks'){for(let r=0;r<5;r++)for(let i=0;i<4;i++)vB('xPaint',x0-.1+(r%2)*.1,r*.18,-1.0+i*.5,.36,.17,.48,0,XB_COL.tea);
  vB('xbFeltB',x0,.9,0,.7,.04,2.3,0,XB_COL.felt);}
 else if(key==='x_crates'){for(const [dx,dy,dz] of [[0,0,-.5],[0,0,.4],[.05,.62,0]])vB('vWood',x0+dx,dy,dz,.7,.6,.8,0,XB_COL.crate);}
 else if(key==='x_ladder'){/* the notched log to the roof, leant on the east wall */
  const hTop=F.hs.reduce((s,h)=>s+h,0)+F.plinth,len=Math.hypot(hTop,1.2);vBeam([F.W/2+1.0,0,F.D/4],[F.W/2*.84+.15,hTop,F.D/4],.2,XB_COL.jun,'xbJunB');
  for(let k=1;k<Math.floor(len/.45);k++){const t=k*.45/len;vB('xbJunB',F.W/2+1.0-t*(1.0+.15-F.W/2*.16),t*hTop,F.D/4,.1,.05,.26,0,XB_COL.jun);}}}

/* ---------------------------------------------------------------- the frames */
function xbDrawWindbreak(H){const F=H.frame,S=H.slots,st=H.style,P=F.plinth,c=xbSoot(XB_COL.stone,H),torn=st.stage==='shattered';
 /* the ring wall, dry stone, a gap at the front for the flap */
 const rw=F.W+.8,rd=F.D+.8,t=.5,g=F.ringGap,rh=F.ringH;
 vB('xbBasB',0,0,-rd/2,rw,rh,t,0,c);for(const s of[-1,1])vB('xbBasB',s*rw/2,0,0,t,rh,rd,0,c);
 const half=(rw-g)/2;for(const s of[-1,1])vB('xbBasB',s*(g/2+half/2),0,rd/2,half,rh,t,0,c);
 if(S['R.0']==='ring_dung'){const n=Math.round(rw/.6);for(let i=0;i<n;i++){const x=-rw/2+rw*(i+.5)/n;vB('xbDungB',x,rh,-rd/2,.48,.16,.4,0,XB_COL.white);if(Math.abs(x)>g/2+.3)vB('xbDungB',x,rh,rd/2,.48,.16,.4,0,XB_COL.white);}}
 /* the floor: felt over flags */
 vB('xbFlagB',0,0,0,F.tentW,P,F.tentD,0,XB_COL.white);vB('xbRugB',0,P,0,F.tentW-.6,.03,F.tentD-.6,0,XB_COL.white);
 /* the tent: on its poles, its cloth patched, a silk panel sewn in, or half struck and torn */
 const ph=torn?F.ph*.62:F.ph;
 kput('xbTentG',[0,P,0],torn?qEuler(0,0,.06):null,[F.tentW,ph,F.tentD],xbSoot(XB_COL.white,H));
 for(const s of[-1,0,1])vPst('xbPole',s*(F.tentW/2-.4),P,0,.06,ph+(torn?-.1:.45),XB_COL.jun);
 const wall=ph*.62,fy=P;
 if(S['T.0']==='tent_patched'){for(const[u,v,pw,phh]of[[-.3,.42,.9,.45],[.3,.6,.6,.35],[.12,.08,1.2,.3]])vB('xbFeltB',u*F.tentW,P+v*ph*.62,F.tentD/2+.02,pw,phh,.02,0,XB_COL.feltDk);}
 if(S['T.0']==='tent_silk'){vB('xPaint',-F.tentW*.3,P+wall*.15,F.tentD/2+.02,1.4,wall*.7,.02,0,XB_COL.silk);}
 if(torn){/* the struck half lying on the ground inside the ring, by the back wall */vB('xbTentB',F.tentW*.18,0,-F.tentD*.2,F.tentW*.4,.06,F.tentD*.4,0,XB_COL.white);}
 /* the flap: shut, or tied back on the lit, furnished room; a torn flap over the room card */
 const fp=XBMOD.PARTS[S['D.0']]||{w:1.2,h:1.6},fw=fp.w,fh=Math.min(fp.h,wall-.06),z=F.tentD/2;
 const cl=S['D.0']==='flap_brocade'?['xPaint',XB_COL.brocade]:S['D.0']==='flap_felt'?['xbFeltB',XB_COL.felt]:['xbYakB',XB_COL.white];
 if(st.flaps==='tied'){vB('vWinLit',0,fy,z+.01,fw,fh,.02,0);vPst('xbPole',0,fy+fh,z+.08,.12,.01,XB_COL.jun);
  kput(cl[0],[0,fy+fh+.1,z+.12],qEuler(0,0,Math.PI/2),[.22,fw+.1,.22],cl[1]);}
 else{xnRoom(0,fy,z+.01,fw,fh,.02,0);vB(cl[0],0,fy,z+.05,fw+.14,fh+.04,.04,0,cl[1]);if(st.flaps==='torn')vB(cl[0],.2,fy+fh*.35,z+.08,.4,.06,.03,0,XB_COL.soot);}
 if(S['P.0']&&S['P.0']!=='top_none')xbTop(S['P.0'],{w:F.tentW,d:.4},P+ph,H);
 if(S['X.0'])xbExtra(S['X.0'],F,H);}

function xbDrawBuilt(H){const F=H.frame,S=H.slots,st=H.style,P=F.plinth,burnt=st.burnt;
 const kinds=F.hs.map((_,i)=>F.kind==='hold'?'wash':st.wash==='part_lime'&&i>0?'wash':'basalt');
 const cs=kinds.map(k=>xbSoot(k==='wash'?XB_COL.wash:XB_COL.stone,H));
 vB('xbFlagB',0,0,0,F.W+.4,P,F.D+.4,0,xbSoot(XB_COL.white,H));
 const R=xbStack(P,F.W,F.D,F.hs,kinds,cs,F.kind==='hold'?XB_COL.black:null),top=R.top;
 /* the hold's black band under the parapet, the violet line over it (the Violet Storm the Abbot left) */
 if(F.kind==='hold'){const L=R.st[R.st.length-1];vB('xPaint',0,top.y-.9,0,top.w+.06,.75,top.d+.06,0,xbSoot(XB_COL.black,H));vB('xPaint',0,top.y-.98,0,top.w+.1,.08,top.d+.1,0,XB_COL.violet);}
 const bw=F.W/F.bays;
 for(const k in S){const m=/^([FEB])\.(\d+)\.(\d+)$/.exec(k);if(!m)continue;const s=+m[2],b=+m[3],L=R.st[s],part=S[k],P0=XBMOD.PARTS[part];if(!L||!P0)continue;
  const isDoor=P0.slot==='door',yy=isDoor?(s===0?0:.1):Math.max(.8,L.h-P0.h-.75);
  const u=m[1]==='F'?-F.W/2*L.w/F.W+L.w/F.bays*(b+.5):0;
  xbOpening(L,m[1],u*(m[1]==='F'?1:1),yy,part,F.kind==='hold'?XB_COL.black:xC(0x2a2420));}
 /* the back way out (the hold) */
 if(S['D.1'])xbOpening(R.st[0],'B',R.st[0].w*.25,0,S['D.1'],XB_COL.black);
 /* the vault's hatch: an iron-banded leaf in a kerb of flags, in front of the hold's west corner, shut */
 if(S['V.0']){const x=-F.W/2+1.0,z=F.D/2+1.5;vB('xbFlagB',x,0,z,1.6,.18,1.3,0,XB_COL.white);vB('xbJunB',x,.18,z,1.1,.07,.85,0,xC(0x5a4632));
  for(const t of[-.25,.25])vB('vIron',x,.25,z+t,1.14,.02,.08,0,XB_COL.iron);vPst('vPost',x+.4,.25,z,.04,.06,XB_COL.iron);}
 /* the roof: juniper pole ends along the front, the earth and turf slab; fallen in when shattered */
 if(!burnt){const n=Math.max(4,Math.round(top.w/.55));for(let i=0;i<n;i++)vPst('xbPole',-top.w/2+.3+(top.w-.6)*i/(n-1),top.y-.22,top.d/2-.4,.07,.01,XB_COL.jun);
  for(let i=0;i<n;i++)kput('xbPole',[-top.w/2+.3+(top.w-.6)*i/(n-1),top.y-.15,top.d/2+.12],qEuler(Math.PI/2,0,0),[.07,.5,.07],XB_COL.jun);
  vB('xbJunB',0,top.y,0,top.w+.1,.12,top.d+.1,0,XB_COL.jun);vB('xbTurfB',0,top.y+.12,0,top.w+.2,.2,top.d+.2,0,XB_COL.white);
  const y=xbRoofEdge(S['R.0'],top,top.y+.32,H);if(S['P.0']&&S['P.0']!=='top_none')xbTop(S['P.0'],top,top.y+.32,H);}
 else{/* fallen in: the roof's slab lies broken on the ground storey's floor inside the walls, the poles across it */
  const L=R.st[0],iw=L.w*L.k-1.2,id=L.d*L.k-1.2;vB('xbTurfB',-iw*.2,P,0,iw*.5,.2,id*.8,0,XB_COL.soot);vB('xbTurfB',iw*.25,P,id*.1,iw*.4,.18,id*.6,0,XB_COL.soot);
  for(let i=0;i<4;i++)vB('xbJunB',-iw/2+.4+i*(iw-.8)/3,P+.2,0,.14,.12,id*.85,0,XB_COL.soot);}
 if(S['X.0']&&!burnt)xbExtra(S['X.0'],F,H);}

function xbDrawCaves(H){const F=H.frame,S=H.slots,P=F.plinth,c=xbSoot(XB_COL.stone,H),rockH=P+F.tiers*F.tierH+2.4;
 /* the cliff: the Hollow's west wall, the cells cut into it; the fronts stand proud of it */
 vB('xRockB',0,0,-.35,F.W+3.4,rockH,F.D-.7,0,XB_COL.rock);
 const fz=F.D/2-.7;
 for(let t=0;t<F.tiers;t++){const y=P+t*F.tierH;
  for(let i=0;i<F.cells[t];i++){const k='C.'+t+'.'+i,part=S[k],Pt=XBMOD.PARTS[part];if(!Pt)continue;const x=-F.W/2+.6+F.cellW*(i+.5),fw=F.cellW-.3,fh=F.cellH+.4;
   const hid=!!Pt.hidden,item=hid?'xRockB':'xbBasB',cc=hid?XB_COL.rock:c;
   vB(item,x,y,fz+.15,fw,fh,.3,0,cc);
   const dx=x-fw/2+.9,zf=fz+.3;
   if(part==='front_hanging')xbHanging(dx,y,zf,0,1.0,1.9,'xbYakB',XB_COL.white);
   else vnDoor(dx,y,zf,0,.9,1.85,hid?'xRockB':'xbJunB',hid?XB_COL.rock:XB_COL.jun,hid?xC(0x8a857c):Pt.cage?xC(0x8a7052):xC(0x7a5a3a),t===0);
   /* the captives' door is a juniper grating: its bars and rails stand on the shut leaf */
   if(Pt.cage){for(let b=0;b<5;b++)vB('xbJunB',dx-.36+b*.18,y+.05,zf+.17,.07,1.75,.05,0,XB_COL.jun);for(const yy of[.35,1.5])vB('vIron',dx,y+yy,zf+.2,.92,.07,.03,0,XB_COL.iron);}
   /* the front's window: a shuttered slit, or the cage's barred window over the lamp behind */
   const wx=x+fw/2-.7;
   if(Pt.cage){vB('vWinLit',wx,y+1.0,zf+.01,.7,.6,.02,0);for(let b=0;b<4;b++)vB('vIron',wx-.27+b*.18,y+.98,zf+.05,.04,.64,.04,0,XB_COL.iron);}
   else if(!hid)vnWin(wx,y+1.0,zf,0,.35,.7,'shut','xbJunB',XB_COL.jun,false);}
  /* the gallery along the tier and the ladder up to it */
  if(t>0&&S['G.'+t]){const rope=S['G.'+t]==='gal_rope',gw=F.cells[t]*F.cellW+.4,gx=-F.W/2+.6+gw/2-.2,gd=rope?.8:1.1;
   vB('xbJunB',gx,y-.12,fz+.3+gd/2,gw,.12,gd,0,XB_COL.jun);
   for(let i=0;i<=Math.round(gw/1.6);i++)vB('xbJunB',gx-gw/2+.1+i*(gw-.2)/Math.round(gw/1.6),y-.3,fz+.3+gd/2,.16,.18,gd+.3,0,XB_COL.jun);
   if(rope)kput('vRope',[gx+gw/2,y+.95,fz+.3+gd-.05],qEuler(0,0,Math.PI/2),[.03,gw,.03],xC(0x6a5a48));
   else{vB('xbJunB',gx,y+.95,fz+.3+gd-.05,gw,.08,.08,0,XB_COL.jun);for(let i=0;i<=Math.round(gw/1.2);i++)vPst('xbPole',gx-gw/2+i*gw/Math.round(gw/1.2),y,fz+.3+gd-.05,.04,.95,XB_COL.jun);}
   const lx=gx+gw/2-.4,yb=y-F.tierH;vBeam([lx,yb,fz+.3+gd+.9],[lx,y,fz+.3+gd-.2],.18,XB_COL.jun,'xbJunB');}}
 vnReg('Black Ninth sky caves',0,F.D/2,F.W/2+1.7,rockH);}

function xbDraw(H){reseed(36401+(H.seed%97));const F=H.frame;
 const nm='Black Ninth '+F.kind+' ('+H.wealth+', '+H.style.stage+')';
 if(F.kind==='windbreak'){vnReg(nm,0,0,Math.max(F.W,F.D)/2+.4,F.ph+F.plinth);xbDrawWindbreak(H);}
 else if(F.kind==='caves')xbDrawCaves(H);
 else{vnReg(nm,0,0,Math.max(F.W,F.D)/2,F.plinth+F.hs.reduce((s,h)=>s+h,0)+1);xbDrawBuilt(H);}}

/* ---------------------------------------------------------------- the defs */
function xbBuild(wealth,G,o){const v=o.v|0,si={raider:0,sworn:1,ninth:2}[wealth];
 const H=o.house||XBMOD.house({wealth,seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(36401,si,v),id:o.id!=null?o.id:'xa_xb_'+wealth+(o.frame?'.'+o.frame:'')+(o.stage?'.'+o.stage:'')+'#'+v,
  world:o.world,stage:o.stage,frame:o.frame});
 G.userData.xbmod=H;xbDraw(H);}
function buildXbRaider(G,o){reseed(36411+(o.v|0));xbBuild('raider',G,o);}
function buildXbSworn(G,o){reseed(36421+(o.v|0));xbBuild('sworn',G,o);}
function buildXbNinth(G,o){reseed(36431+(o.v|0));xbBuild('ninth',G,o);}
XA.def({key:'xa_xb_raider',name:'Black Ninth raider house',family:'Black Ninth camp houses (modular) - raider',tags:XTAG_DW('poor'),w:17,d:12,h:12,fw:16,fd:11,nv:8,build:buildXbRaider});
XA.def({key:'xa_xb_sworn',name:'Black Ninth sworn house',family:'Black Ninth camp houses (modular) - sworn',tags:XTAG_DW('middle'),w:17,d:12,h:12,fw:16,fd:11,nv:8,build:buildXbSworn});
XA.def({key:'xa_xb_ninth',name:'Black Ninth keep',family:'Black Ninth camp houses (modular) - ninth',tags:XTAG_DW('rich'),w:18,d:16,h:18,fw:17,fd:15,nv:8,build:buildXbNinth});
