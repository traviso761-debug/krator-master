// TARGET: keepwell — Keepwell drawn in its three registers (core/region/KEEPWELL-SCOPE.md section 4; K1-K3). [draw]
//   Talia: the precinct wall and its street gate, the Gate Court, the school, the lay ward, the core's ranges: white lime, the
//          orange in the reveals and the string courses, terracotta hip roofs (TKW_DRESS, drawn by kits/iziz-vernacular's vnhDraw
//          and vncDraw, read in place)
//   the Order: the core's gate, pool, galleries, band and the Assembly Drum under its cone (vncDraw's own parts, the Order's colours)
//   Oidong: the Command on its terrace behind the core, and the core's tower that rises beside it over the switchboard: battered white
//          walls, black trapezoid windows under corbelled lintels, the maroon twig band with gold roundels, the Red House on top
//          under a gilt roof, a chorten finial (kwCommand, kwOidongTower)
// The defs (this target only): tal_kw_core, tal_kw_school, tal_kw_ward, tal_kw_gate, tal_kw_command, tal_kw_wall; each draws its
// part of KW_PLAN (87kw) where the rows place it, o.cut 'ground' | 'upper' opening a storey. Seeds 39100-39199.
const TKW=KHALL.spec({name:'TKW',kitId:'keepwell',idPrefix:'kw-',idHead:'kw.',culture:'talia',reuse:false,pieces:{},order:true,   /* the Order's own house: its furniture in every part (KHALL.ORDER_PIECES) */

 emblem:{order:0x2a56a8,bourse:0x2a56a8},parts:{'gate.arch':{name:'the Order\'s parabolic gate'}}});
const KW_PLAN=KEEPWELL.plan(TKW);
const KW_OID={white:0xf2ede2,red:0xa8382a,maroon:0x6e2a2a,gold:0xe0b040,black:0x1c1a18,granite:0xb8b0a0};
/* the Oidong tower over the core's whisper cell: the switchboard's, the Command's (vncDraw adds the belfry and the aerial's finial) */
function kwOidongTower(t,col,H){const tx=(t.x0+t.x1)/2,tz=(t.z0+t.z1)/2,tw=t.x1-t.x0,pl=.45,h=t.h-pl,n=4;
 for(let k=0;k<n;k++){const w=tw-k*.35,y=pl+k*h/n;vB('vStone',tx,y,tz,w,h/n,w,0,vC(KW_OID.white));}
 vB('vStone',tx,pl,tz,tw+.4,.9,tw+.4,0,vC(KW_OID.granite));
 kwKemar(tx,t.h-1.3,tz,tw-1.0,tw-1.0);
 for(const f of['N','S','E','W'])for(let k=0;k<3;k++){const y=pl+2.5+k*h/3.4,ax=f==='N'||f==='S',x=f==='E'?t.x1-.2:f==='W'?t.x0+.2:tx,z=f==='S'?t.z1-.2:f==='N'?t.z0+.2:tz;
  if(k===0)continue;kwTrapWin(x,y,z,f,.7,1.1);}}
/* the maroon twig band with gold roundels round a block's top */
function kwKemar(x,y,z,w,d){vB('vWood',x,y,z,w+.12,.9,d+.12,0,vC(KW_OID.maroon));
 for(const f of['N','S','E','W']){const ax=f==='N'||f==='S',L=ax?w:d,n=Math.max(2,Math.floor(L/1.6));
  for(let i=0;i<n;i++){const a=-L/2+L*(i+.5)/n,px=ax?x+a:(f==='E'?x+w/2+.1:x-w/2-.1),pz=ax?(f==='S'?z+d/2+.1:z-d/2-.1):z+a;vBall('vBall',px,y+.45,pz,.2,vC(KW_OID.gold),.4);}}}
/* a Tibetan window: black frame wider at the foot, the dark opening, the corbelled lintel over it */
function kwTrapWin(x,y,z,f,w,h){const ax=f==='N'||f==='S',s=f==='S'||f==='E'?1:-1,o=.06;
 const box=(wx,hy,dy,y0,c,it)=>{if(ax)vB(it||'vStone',x,y0,z+s*o+s*dy,wx,hy,.08,0,c);else vB(it||'vStone',x+s*o+s*dy,y0,z,.08,hy,wx,0,c);};
 box(w+.5,h*.5,0,y,vC(KW_OID.black));box(w+.3,h*.5,0,y+h*.5,vC(KW_OID.black));box(w,h,.03,y,null,'vDarkB');box(w+.6,.18,.06,y+h,vC(KW_OID.black),'vWood');box(w+.8,.12,.09,y+h+.18,vC(KW_OID.maroon),'vWood');}
/* the Talei dress for the halls' and the chapters' drawers */
const TKW_DRESS={seed:39101,
 it:{wall:'vPlaster',inner:'vPlaster',plinth:'vStone',yard:'vPlaster',shed:'vPlaster',earth:'vClayB'},
 cols(H){return{wall:vC(vPick(TAPAL.white)),inner:vC(vPick(TAPAL.marble)),em:vC(0x2a56a8),band:vC(vPick(TAPAL.orange)),white:vC(0xf6f3ec),stone:vC(vPick(TAPAL.stone)),
  dark:vC(vPick(TAPAL.walnut)),tim:vC(vPick(TAPAL.walnut)),gold:vC(vPick(TAPAL.gilt)),earth:vC(0xb08a5a),straw:vC(0xc8b070),bronze:vC(0x9a7a3a),iron:vC(vPick(TAPAL.iron)),
  roof:vC(vPick(TAPAL.tile)),anc:vC(0xd2cec6)};},
 drumWall:0xe8dcc6,
 roof(x,y,z,w,d,ry,col,H,g){vnHipRoof('vHipS',x,y,z,w,d,Math.max(1.4,Math.min(w,d)*.24),ry,col.roof,.55);},
 win(x,y,z,ry,w,h,col,H,slit){vnWin(x,y,z,ry,w,h,vLit()?'lit':'glass','vPlaster',col.band,false);},
 door(x,y,z,ry,w,h,col,H){vnDoor(x,y,z,ry,w,h,'vPlaster',col.band,col.dark,false);},
 band(g,y,col,H,rich){for(const f of['N','S','E','W']){const ax=f==='N'||f==='S';vnhFace('vPlaster',f,f==='E'?g.x1:f==='W'?g.x0:(g.x0+g.x1)/2,y-.55,f==='S'?g.z1:f==='N'?g.z0:(g.z0+g.z1)/2,(ax?g.x1-g.x0:g.z1-g.z0)+.12,.22,.05,0,col.band);
  vnhFace('vPlaster',f,f==='E'?g.x1:f==='W'?g.x0:(g.x0+g.x1)/2,y-.3,f==='S'?g.z1:f==='N'?g.z0:(g.z0+g.z1)/2,(ax?g.x1-g.x0:g.z1-g.z0)+.3,.3,.12,0,col.white);}},
 tower:kwOidongTower};
/* the Command: the Oidong house on its terrace (KW_PLAN.parts.command: storeys either side of a spine corridor, the Red House on top) */
function kwCommand(G,o){const C=KW_PLAN.parts.command.C,cut=o.cut||null,cutLv=cut==='ground'?0:cut==='upper'?1:null,h=C.h,W=C.w,Dd=C.d,col=TKW_DRESS.cols({});
 vnReg('Keepwell: the Command',0,0,Math.max(W,Dd)/2,4*h+4);
 const pseudo={id:'kw.command'+(cut?'.'+cut:''),frame:{rooms:C.rooms.map(q=>Object.assign({},q,{face:q.z0<0?'S':'N',door:[r2c((q.x0+q.x1)/2),q.z0<0?q.z1:q.z0],range:'command'})),scale:1}};
 const L=KHALL.layout(pseudo,{}),site={id:pseudo.id,H:{id:pseudo.id,frame:{kind:'command',rooms:pseudo.frame.rooms}},cut,pieces:0,layout:L};
 const white=vC(KW_OID.white),red=vC(KW_OID.red);
 /* the terrace it stands on, granite faced, down to the ground (the site is placed at the terrace's height), and its stair */
 {const T=KW_PLAN.terrace,p=KW_PLAN.parts.command,x0=T.x0-p.x,x1=T.x1-p.x,z0=T.z0-p.z,z1=T.z1-p.z,ty=T.y,gr=vC(KW_OID.granite);
  vB('vStone',(x0+x1)/2,-ty,(z0+z1)/2,x1-x0,ty,z1-z0,0,gr);vnReg('the Command\'s terrace',(x0+x1)/2,(z0+z1)/2,Math.max(x1-x0,z1-z0)/2,1);
  const sx=x0+3,n=Math.round(ty/.18);for(let k=0;k<n;k++)vB('vStone',sx,-ty,z1+.3*(n-k)-.15,2.4,(k+1)*ty/n,.3,0,gr);}
 for(let f=0;f<4;f++){const top=f===3,w=(top?C.top.w:W)-f*.3,y=f*h;
  if(cutLv!=null&&f>cutLv)break;
  if(cutLv===f){for(const q of pseudo.frame.rooms.filter(r=>r.level===f))vnhRoom(site.H,TKW_DRESS,col,q,L,site,VERN.cur,0,1);continue;}
  vB('vStone',0,y,0,w,h,Dd-f*.3,0,top?red:white);
  if(top||f===2)kwKemar(0,y+h-.9,0,w-.2,Dd-f*.3-.2);
  for(const s of['S','N'])for(let i=0;i<Math.max(2,Math.floor(w/3.2));i++){const n=Math.max(2,Math.floor(w/3.2)),x=-w/2+w*(i+.5)/n;kwTrapWin(x,y+1.1,s==='S'?(Dd-f*.3)/2:-(Dd-f*.3)/2,s,.7,1.2);}}
 if(cutLv==null){const tw=C.top.w;vB('vStone',0,4*h,0,tw+.4,.3,Dd-.5,0,vC(KW_OID.granite));vnHipRoof('vHipS',0,4*h+.3,0,tw*.55,Dd*.45,2.2,0,vC(KW_OID.gold),.4);
  vPst('vPostS',0,4*h+2.5,0,.55,.8,white);vBall('vBall',0,4*h+3.5,0,.5,white);kput('vConeI',[0,4*h+3.9,0],null,[.32,1.6,.32],vC(KW_OID.gold));
  for(const sx of[-1,1])vnLampPost(sx*(W/2+1),-0,Dd/2+1.2,2.6);}
 VNH_SITES.push(site);return site;}
const r2c=v=>Math.round(v*100)/100;
/* the precinct wall: white, round-topped merlons capped in orange, a corner tower at each corner, the street gate on the axis
   (two drum towers, the arch, a gilt sunburst) and the pass-road gate east */
function kwWall(G,o){const P=KW_PLAN.precinct,col=TKW_DRESS.cols({}),h=KW_PLAN.wall.h,t=.9,gx=KW_PLAN.wall.gate.x,gw=KW_PLAN.wall.gate.w;
 vnReg('Keepwell: the precinct wall',(P.x0+P.x1)/2,(P.z0+P.z1)/2,Math.max(P.x1-P.x0,P.z1-P.z0)/2,h+4);
 const seg=(x0,z0,x1,z1)=>{const L=Math.hypot(x1-x0,z1-z0),ax=Math.abs(z1-z0)<.01;vB('vPlaster',(x0+x1)/2,0,(z0+z1)/2,ax?L:t,h,ax?t:L,0,col.wall);
  const n=Math.floor(L/1.6);for(let i=0;i<n;i++){const a=(i+.5)/n,x=x0+(x1-x0)*a,z=z0+(z1-z0)*a;vB('vPlaster',x,h,z,ax?.8:t,.5,ax?t:.8,0,col.wall);vB('vPlaster',x,h+.5,z,ax?.86:t+.06,.14,ax?t+.06:.86,0,col.band);   /* the merlon's orange cap: a box (a dome a merlon was 185 000 triangles) */}};
 seg(P.x0,P.z1,gx-gw/2-2.6,P.z1);seg(gx+gw/2+2.6,P.z1,P.x1,P.z1);seg(P.x0,P.z0,P.x1,P.z0);seg(P.x0,P.z0,P.x0,P.z1);
 const eg=(P.z0+P.z1)/2;seg(P.x1,P.z0,P.x1,eg-3);seg(P.x1,eg+3,P.x1,P.z1);
 for(const c of[[P.x0,P.z0],[P.x1,P.z0],[P.x0,P.z1],[P.x1,P.z1]]){kput('vncDrum',[c[0],0,c[1]],null,[2.6,h+3,2.6],col.wall);kput('vDomeP',[c[0],h+3,c[1]],null,[2.7,1.6,2.7],col.band);}
 for(const sx of[-1,1]){const x=gx+sx*(gw/2+1.3);kput('vncDrum',[x,0,P.z1],null,[1.6,h+4,1.6],col.wall);vB('vPlaster',x,h+1.6,P.z1,3.4,.3,3.4,0,col.band);kput('vDomeP',[x,h+4,P.z1],null,[1.7,1.2,1.7],col.band);}
 vncParabola(gx-gw/2,gx+gw/2,0,P.z1,h+1,.5,t,col.wall,'vPlaster');vB('vPlaster',gx,h+1.6,P.z1,gw+.6,1.4,t,0,col.wall);
 for(let k=0;k<9;k++){const a=-Math.PI/2+k*Math.PI/8;vB('vPlaster',gx+Math.cos(a)*.9,h+2.6+Math.sin(-a)*.9*.1,P.z1+.5,.1,.9,.04,0,col.gold);}
 vBall('vBall',gx,h+2.7,P.z1+.5,.4,col.gold,.3);
}
/* the parts, each where the rows place it, on the halls' and the chapters' drawers */
function kwPart(G,o,id){const p=KW_PLAN.parts[id],H=p.H,Hc=o.cut?Object.assign({},H,{id:H.id+'.'+o.cut}):H;G.userData.hall=Hc;
 if(id==='core')vncDraw(G,TKW,Hc,TKW_DRESS,o);else vnhDraw(G,TKW,Hc,TKW_DRESS,o);}
const KW_TAG={type:['civic','multi-family dwelling'],wealth:'civic',lit:true,role:'order'};
const kwDims=id=>{const b=KW_PLAN.boxes[id];return{w:Math.ceil(b.x1-b.x0),d:Math.ceil(b.z1-b.z0)};};
VERN.def({key:'tal_kw_core',name:'Keepwell: the Order\'s core (the Assembly Drum, the cells, the scriptorium, the library)',family:'Keepwell',tags:KW_TAG,w:kwDims('core').w,d:kwDims('core').d,h:24,build:(G,o)=>{reseed(39111);kwPart(G,o,'core');}});
VERN.def({key:'tal_kw_school',name:'Keepwell: the School of Operatives',family:'Keepwell',tags:KW_TAG,w:kwDims('school').w,d:kwDims('school').d,h:14,build:(G,o)=>{reseed(39121);kwPart(G,o,'school');}});
VERN.def({key:'tal_kw_ward',name:'Keepwell: the lay ward and the mule yard',family:'Keepwell',tags:KW_TAG,w:kwDims('ward').w,d:kwDims('ward').d,h:14,build:(G,o)=>{reseed(39131);kwPart(G,o,'ward');}});
VERN.def({key:'tal_kw_gate',name:'Keepwell: the Gate Court (the hospice, the public reading room)',family:'Keepwell',tags:KW_TAG,w:kwDims('gate').w,d:kwDims('gate').d,h:14,build:(G,o)=>{reseed(39141);kwPart(G,o,'gate');}});
VERN.def({key:'tal_kw_command',name:'Keepwell: the Command (the Oidong house)',family:'Keepwell',tags:KW_TAG,w:kwDims('command').w,d:kwDims('command').d,h:22,build:(G,o)=>{reseed(39151);kwCommand(G,o);}});
VERN.def({key:'tal_kw_wall',name:'Keepwell: the precinct wall and its gates',family:'Keepwell',tags:KW_TAG,w:Math.ceil(KW_PLAN.precinct.x1-KW_PLAN.precinct.x0),d:Math.ceil(KW_PLAN.precinct.z1-KW_PLAN.precinct.z0),h:10,
 build:(G,o)=>{reseed(39161);kwWall(G,o);}});
