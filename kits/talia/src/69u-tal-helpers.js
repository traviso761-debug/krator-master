// ================================================================= 69u. TALIA: building blocks (prefix tan; local frame, y = base)
// On top of the Vernacular's vn* helpers (69c). Every face helper takes the face's outward yaw ry like vnWin and vnDoor:
// (x, z) is a point ON the face, +z of the face is outward. The arch is the opening at every tier (PLAN.md section 2);
// the accent sits in the band and the reveal; every important mass ends in a drum and a dome.

// ---------------------------------------------------------------- arches
// a slab on a face: (x, z) on the face, yc the centre height, `out` how far its front stands proud, d its depth back from there
function tanSlab(item,x,yc,z,ry,w,h,out,d,c){const f=loc(x,z,0,out-d/2,ry);vBq(item,f[0],yc,f[1],w,h,d,vQ(ry,0,0),c);}
function tanDiscAt(item,x,yc,z,ry,r,out,d,c,half){const g=TA_GLZD[item];
 if(!g){const f=loc(x,z,0,out-d/2,ry);kput(item,[f[0],yc,f[1]],vQ(ry,0,0),[r,r,Math.max(.02,d-.02)],c||null);return;}
 // a glazed disc (real glass, 2026-11-03): the room card from its back to 16 mm short of its front, the pane in the front 12 mm;
 // half: the upper half only (a fanlight over a door, an arch's head over its rectangle)
 {const dd=Math.max(.01,d-.018),f=loc(x,z,0,out-.016-dd/2,ry);kput(half?'taHalfD':'taDiscD',[f[0],yc,f[1]],vQ(ry,0,0),[r,r,dd],null);}
 const f=loc(x,z,0,out-.006,ry);kput(half?TA_FILL[g][3]:item,[f[0],yc,f[1]],vQ(ry,0,0),[r,r,.012],c||null);}
// a glazed point (a pointed arch's head): the room card's wedge behind the pane's, as tanDiscAt; (x, z) on the face, yb its foot
function tanWedgeAt(fill,x,yb,z,ry,w,rise,out,d,c){const F=TA_FILL[fill],q=vQ(ry+Math.PI/2,0,0);
 if(!TA_GLZ[fill]){const f=loc(x,z,0,out-d/2,ry);kput(F[2],[f[0],yb,f[1]],q,[d,rise,w],c||null);return;}
 {const dd=Math.max(.01,d-.018),f=loc(x,z,0,out-.016-dd/2,ry);kput('taGableD',[f[0],yb,f[1]],q,[dd,rise,w],null);}
 const f=loc(x,z,0,out-.006,ry);kput(F[2],[f[0],yb,f[1]],vQ(ry+Math.PI/2,0,0),[.012,rise,w],c||null);}
// an arc of a band on a face: centre (x, yc, z) on the face, radius K to the band's middle, bw wide, dp deep, standing
// `out` proud, from angle a0 to a1 (from +x, counterclockwise seen from outside), in n straight segments
function tanArcBand(x,yc,z,ry,K,bw,dp,out,c,a0,a1,n,item){n=n||Math.max(4,Math.round((a1-a0)*K*3));const seg=(a1-a0)/n,L=2*K*Math.sin(seg/2)+bw*.6;
 for(let k=0;k<n;k++){const a=a0+(k+.5)*seg;const p=loc(x,z,Math.cos(a)*K,out-dp/2,ry);vBq(item||'vPlaster',p[0],yc+Math.sin(a)*K,p[1],bw,L,dp,vQ(ry,0,a),c);}}
const TA_FILL={D:['taRoomB','taDiscD','taGableD','taHalfD'],G:['taWinB','taWinDisc','taWinGable','taHalfG'],L:['vWinLit','taDiscL','taGableL','taHalfL'],W:['vPlaster','taDisc','vGablePl'],M:['taMarble','taDiscM','taGableM'],C:['taCobalt','taDiscC','taGableC','taHalfC']};
// the glazed fills (real glass, core/door's KGLASS: the owner, 2026-11-03): a pane with the room card behind it where nothing real
// is (a cut on a hollow face shows the room itself); the D fill is the card alone, no longer the void. The glasshouse's pale
// glass ('P', 325) has its own room behind it and takes no card. TA_GLZD: the glazed disc items tanDiscAt cards
const TA_GLZ={G:1,L:1,C:1},TA_GLZD={taWinDisc:'G',taDiscG:'G',taDiscL:'L',taDiscC:'C'};
// an arched opening of width w and height h (foot to apex) on a face. o = {kind: 'round' (default) | 'point' | 'cusp' |
// 'flat' (a square head), fill: 'D' dark | 'G' glass | 'L' lit | 'W' blind (wall colour) | 'M' marble | 'C' cobalt,
// fc: fill colour, band: the archivolt's colour (none: no band), bw: the band's width (.14), out: its stand-off (.06),
// jambs: true (default) draws the band down the sides too, key: a keystone colour, sill: a sill colour, rail: an iron
// rail's colour across the foot (a loggia), rev: the reveal (the fill set back into the wall), lobes: cusps (3),
// gilt: the band in gilt, card: false lays no room card behind a pane (the wall behind is open: a round hollow drum)}. Returns the top y.
// No dark voids (the owner, 2026-10-19): an opening asked for as 'D' (or with no fill) is a DOOR when it is door-shaped
// (2 m or more, taller than wide, no sill or rail; o.door overrides) and a WINDOW (fill 'G', the clear pane) otherwise.
// A door is timber leaves under a glazed fanlight: real leaves (core/door, 69e5's IZDOOR.leaf: a pair over 1.4 m wide, glazed from 2.4 m)
// that open on a hollow body and stand shut and locked on a solid one; a glazed fill gets glazing bars (o.bars false: none;
// o.barC their colour). On a hollow body the opening cuts the wall (vnHole; o.cut false keeps it whole), the window's pane
// standing in the cut (the room behind it), the door's leaves in the wall's middle; elsewhere a pane has the room card behind.
// o.gate: a door through a solid block the builder opened (tanPierBox), a court beyond: its leaves stand at the face and open;
// o.open: no fill at all (a gate passage's far face).
function tanArch(x,y,z,ry,w,h,o){o=o||{};const kind=o.kind||'round',bw=o.bw==null?.14:o.bw,out=o.out==null?.06:o.out,rev=(o.rev==null?0:o.rev),fc=o.fc||null;
 const r=w/2,rise=kind==='flat'?0:kind==='point'?w*.72:r,hb=Math.max(.05,h-rise),yc=y+hb/2,bi=o.gilt?'taGilt':'vPlaster';
 let fill=o.fill||'D';if(fill==='D')fill=(o.door!=null?o.door:(h>=2&&h>=w*1.15&&!o.sill&&!o.rail))?'DOOR':'G';
 if(o.open){}   /* o.open: a clear arch, no fill (a gate passage's far face, the builder's block opened by tanPierBox) */
 else if(fill==='DOOR')tanArchDoor(x,y,z,ry,w,h,kind,r,rise,hb,o);
 else{const F=TA_FILL[fill],glz=TA_GLZ[fill],cut=o.cut!==false&&fill!=='W'&&fill!=='M'&&typeof vnHole==='function'&&vnHole(x,y,z,ry,w,hb,false);
  if(glz){if(!cut&&o.card!==false)tanSlab('taRoomB',x,yc,z,ry,w,hb,.016-rev,.086,null);tanSlab(F[0],x,yc,z,ry,w,hb,.03-rev,.012,fc);}
  else tanSlab(F[0],x,yc,z,ry,w,hb,.03-rev,.1,fc);
  if(kind==='round'||kind==='cusp')tanDiscAt(F[1],x,y+hb,z,ry,r,.03-rev,.1,fc,true);
  else if(kind==='point')tanWedgeAt(fill,x,y+hb,z,ry,w,rise,.02-rev,.08,fc);
  if(o.bars!==false&&fill!=='W'&&fill!=='M')tanGlaze(x,y,z,ry,w,hb,kind,r,rise,.1-rev,o.barC);}
 if(o.band){const bc=o.band,K=r+bw/2;
  if(kind==='round'||kind==='cusp')tanArcBand(x,y+hb,z,ry,K,bw,.12,out,bc,0,Math.PI,null,bi);
  else if(kind==='point'){const R=(w*w/4+rise*rise)/w,cc=R-w/2,aT=Math.atan2(rise,cc);for(const s of[-1,1]){const p=loc(x,z,s*cc,0,ry);
    tanArcBand(p[0],y+hb,p[1],ry,R+bw/2,bw,.12,out,bc,s>0?Math.PI-aT:0,s>0?Math.PI:aT,6,bi);}}
  else tanSlab(bi,x,y+hb+bw/2,z,ry,w+2*bw,bw,out,.12,bc);
  if(o.jambs!==false)for(const s of[-1,1]){const p=loc(x,z,s*(r+bw/2),out-.06,ry);vB(bi,p[0],y-.02,p[1],bw,hb+.02,.12,ry,bc);}
  if(kind==='cusp'){const n=(o.lobes==null?3:o.lobes);for(let k=0;k<n;k++){const a=Math.PI*(k+.5)/n;const p=loc(x,z,Math.cos(a)*r*.84,out-.03,ry);
   kput(o.gilt?'taDiscGi':'taDisc',[p[0],y+hb+Math.sin(a)*r*.84,p[1]],vQ(ry,0,0),[r*.3,r*.3,.1],bc);}}
  if(o.key){const f=loc(x,z,0,out+.03,ry);vB('vPlaster',f[0],y+hb+rise-bw*.3,f[1],bw*1.6,bw*2,.14,ry,o.key);}}
 if(o.sill)tanSlab('vPlaster',x,y-.06,z,ry,w+2*bw+.1,.12,out+.06,.22,o.sill);
 if(o.rail){const f=loc(x,z,0,.08,ry);vB('vIron',f[0],y+.95,f[1],w,.04,.04,ry,o.rail);const n=Math.max(2,Math.round(w/.3));for(let k=0;k<=n;k++){const p=loc(x,z,-w/2+k*w/n,.08,ry);vB('vIron',p[0],y,p[1],.03,.95,.03,ry,o.rail);}}
 return y+h;}
// glazing bars over a pane w wide whose rectangle is hb high from y: a mullion (from .7 m wide), a transom (from 1.2 m
// high), three radial bars in a round head (from 1 m wide), a bar up a pointed one; out: their stand-off from the face
function tanGlaze(x,y,z,ry,w,hb,kind,r,rise,out,c){c=c||vC(TAPAL.white[0]);const t=Math.min(.06,w*.05),f=loc(x,z,0,out,ry);
 if(w>=.7)vB('vPlaster',f[0],y,f[1],t,hb,.04,ry,c);if(hb>=1.2)vB('vPlaster',f[0],y+hb*.58,f[1],w,t,.04,ry,c);
 if((kind==='round'||kind==='cusp')&&w>=1){for(const a of[Math.PI/4,Math.PI/2,Math.PI*.75]){const p=loc(x,z,Math.cos(a)*r/2,out,ry);vBq('vPlaster',p[0],y+hb+Math.sin(a)*r/2,p[1],t,r,.04,vQ(ry,0,a-Math.PI/2),c);}
  vB('vPlaster',f[0],y+hb-t/2,f[1],w,t,.04,ry,c);}
 else if(kind==='point'){vB('vPlaster',f[0],y+hb,f[1],t,rise*.9,.04,ry,c);vB('vPlaster',f[0],y+hb-t/2,f[1],w,t,.04,ry,c);}}
// the leaves in a doorway w wide and h high from y on a face (core/door, 69e5's IZDOOR.leaf; the owner, 2026-11-03: doors that
// open and shut, and "replace the glazed double doors and make them functional"): over 1.4 m wide a double door, one record
// whose two leaves swing apart (KDOOR pair); glazed (French doors: a kick rail and glazing bars over the light, core/door's
// 'glazed' leaf, the clear glass) when asked, else panelled timber ('panel'). cut: the face is a hollow body's and was cut, so
// the leaves stand in the wall's middle and open; else shut and locked in front of the solid face (nothing behind it).
// Returns the records (one)
function tanDoorLeaves(x,y,z,ry,w,h,wood,cut,gate,glazed){const F=cut?vnOnHollow(x,y,z,ry):null,two=w>1.4;
 const m=loc(x,z,0,F?-F.B.t/2:.07,ry);
 return[IZDOOR.leaf(m[0],y,m[1],ry,w-(F?.03:.02)*(two?2:1),h-(F?.04:.02),F?.07:.08,wood,{locked:!F&&!gate,pair:two,style:glazed?'glazed+pull':'panel+pull'})];}   /* a bar pull each face (core/door's hardware, 2026-11-09) */
// a door in an arch (tanArch's DOOR fill): the leaves under a glazed fanlight in the head, a timber transom between
function tanArchDoor(x,y,z,ry,w,h,kind,r,rise,hb,o){const cut=!o.gate&&o.cut!==false&&typeof vnHole==='function'&&vnHole(x,y,z,ry,w,hb,true);
 const wood=o.leafC||vC(vPick(TAPAL.walnut));
 if(kind==='round'||kind==='cusp'){tanDiscAt('taWinDisc',x,y+hb,z,ry,r,.03,.1,null,true);tanGlaze(x,y+hb-.01,z,ry,w,.01,kind,r,rise,.1,o.barC);}
 else if(kind==='point'){tanWedgeAt('G',x,y+hb,z,ry,w,rise,.02,.08,null);tanGlaze(x,y+hb-.01,z,ry,w,.01,kind,r,rise,.1,o.barC);}
 const t=loc(x,z,0,.06,ry);vB('vWood',t[0],y+hb-.1,t[1],w,.1,.12,ry,wood);
 tanDoorLeaves(x,y,z,ry,w,hb-.1,wood,cut,!!o.gate,o.glazed==null?w>=2.4:!!o.glazed);   /* glazed double doors from 2.4 m wide, as Talia drew them */
 if(window.DOORS&&VERN.cur){const C=VERN.cur,sc=C.o.scale||1;const wp=loc(C.x,C.z,x*sc,z*sc,C.ry);DOORS.push({x:wp[0],z:wp[1],ry:ry+C.ry,y:(C.o.y||0)+y*sc,key:C.D.key});}}
// a door in a frame (the Vernacular's vnDoor without its dark recess): on a hollow face vnDoor itself (69f draws it open
// and cuts the wall); elsewhere shut, locked leaves (tanDoorLeaves) in the jambs and lintel, the step, the lamp under vLit()
function tanDoor(x,y,z,ry,w,h,frameItem,c,leafC,step){
 if(VERN.cur&&VERN.cur.hollow&&typeof vnFaceOf==='function'&&vnFaceOf(x,y,z,ry))return vnDoor(x,y,z,ry,w,h,frameItem,c,leafC,step);
 // a door on a solid frontispiece standing forward of a hollow body (the University's centre pavilions): the body's own door
 // is in its wall behind (vnDoor there: the wall cut, the leaves operable), through the reveal the builder leaves open in the
 // frontispiece (tanPierBox); the frame, the step and the lamp are drawn here on the frontispiece's face as before
 const back=tanDoorBehind(x,y,z,ry);
 frameItem=frameItem||'vWood';const wood=leafC||c||vC(vPick(TAPAL.walnut));
 if(back)vnDoor(back[0],y,back[1],ry,w,h,frameItem,c,wood,step);else tanDoorLeaves(x,y,z,ry,w,h,wood,false);
 for(const s of[-1,1]){const q=loc(x,z,s*(w/2+.09),.12,ry);vB(frameItem,q[0],y,q[1],.18,h+.18,.2,ry,c);}
 const p=loc(x,z,0,.12,ry);vB(frameItem,p[0],y+h+.06,p[1],w+.5,.2,.26,ry,c);
 if(step!==false){const s=loc(x,z,0,.5,ry);vB(frameItem==='vStone'?'vStone':'vWood',s[0],y-.18,s[1],w+.6,.18,.8,ry,c);}
 if(vLit())vnLamp(x,y+h+.5,z,ry);
 if(!back&&window.DOORS&&VERN.cur){const C=VERN.cur,sc=C.o.scale||1;const wp=loc(C.x,C.z,x*sc,z*sc,C.ry);DOORS.push({x:wp[0],z:wp[1],ry:ry+C.ry,y:(C.o.y||0)+y*sc,key:C.D.key});}}
// the point on a hollow body's face up to 1.2 m behind a door at (x, z) (a frontispiece's depth), or null: the middle of the
// depths vnFaceOf takes as that face (it takes a point within .4 m of it)
function tanDoorBehind(x,y,z,ry){if(!(VERN.cur&&VERN.cur.hollow&&typeof vnFaceOf==='function'))return null;let d0=null,d1=null;
 for(let d=.05;d<=1.6;d+=.05){const q=loc(x,z,0,-d,ry);if(vnFaceOf(q[0],y,q[1],ry)){if(d0==null)d0=d;d1=d;}else if(d0!=null)break;}
 return d0==null||d0<.06?null:loc(x,z,0,-(d0+d1)/2,ry);}
// a box (vB's arguments) with a doorway dw wide and dh high through it at the foot of its middle: two piers and a lintel. A
// frontispiece a door stands in (tanDoor: the door is the hollow body's, behind it), so the reveal is open
function tanPierBox(item,x,y,z,w,h,d,ry,c,dw,dh){const pw=(w-dw)/2;
 for(const s of[-1,1]){const p=loc(x,z,s*(dw/2+pw/2),0,ry);vB(item,p[0],y,p[1],pw,h,d,ry,c);}
 if(h>dh)vB(item,x,y+dh,z,dw+.02,h-dh,d,ry,c);}
// a window: the Vernacular's vnWin (an 'open' window is glazed): its clear glass is core/door's, the pane Talia's own is, so the
// second pane Talia laid over the Vernacular's dark glass (2026-10-19) is gone
function tanWin(x,y,z,ry,w,h,kind,frameItem,c,shutters){if(kind==='open')kind='glass';vnWin(x,y,z,ry,w,h,kind,frameItem,c,shutters);}
// an arcade along a face centred at (x, z): n arches of span w with piers `pier` wide between and at the ends (or
// columns of order o.col at the piers' places, radius pier*.4, standing o.colOut in front); o passes to tanArch;
// o.skip: the arches (0 at -x of the face) left for the builder to draw (a door in the run). Returns the run's length
function tanArcade(x,y,z,ry,n,w,h,pier,o){o=o||{};const len=n*w+(n+1)*pier;for(let k=0;k<n;k++){if(o.skip&&o.skip.indexOf(k)>=0)continue;const u=-len/2+pier+w/2+k*(w+pier);const p=loc(x,z,u,0,ry);tanArch(p[0],y,p[1],ry,w,h,o);}
 if(o.col)for(let k=0;k<=n;k++){const u=-len/2+pier/2+k*(w+pier);const p=loc(x,z,u,o.colOut==null?.3:o.colOut,ry);tanColumn(p[0],y,p[1],h,pier*.4,o.col,o.cc,o.capC);}
 return len;}

// ---------------------------------------------------------------- columns, balusters, entablature
// a column of height h and foot radius r: a square plinth, a torus base, the shaft (a lathe with entasis), the capital by
// order ('doric': an echinus and an abacus; 'ionic': the same with two volutes; 'corinthian': a bell and an abacus;
// 'plain': a small echinus), c the stone, capC the capital (gilt on the rich and civic; defaults to c). Returns the top y
function tanColumn(x,y,z,h,r,order,c,capC){order=order||'doric';capC=capC||c;const ab=r*.32,cap=order==='corinthian'?r*2.2:r*1.1,sh=h-ab*2-cap;
 vB('taMarble',x,y,z,r*2.4,ab,r*2.4,0,c);kput('taRingMs',[x,y+ab+r*.1,z],null,[r*1.0,r*1.0,r*1.0],c);
 vPst('taCol',x,y+ab,z,r,sh,c);
 const yt=y+ab+sh;
 if(order==='corinthian'){kput('taBellGi',[x,yt,z],null,[r*.95,cap,r*.95],capC);for(let k=0;k<4;k++){const a=k*Math.PI/2+Math.PI/4;kput('taGiltNub',[x+Math.sin(a)*r*1.15,yt+cap*.5,z+Math.cos(a)*r*1.15],null,[r*.3,r*.5,r*.3],capC);}}
 else if(order==='plain')kput('taEchinus',[x,yt,z],null,[r*1.1,cap,r*1.1],c);
 else{kput('taEchinus',[x,yt,z],null,[r*1.3,cap,r*1.3],capC);if(order==='ionic')for(const s of[-1,1])kput('taRingGiS',[x+s*r*1.3,yt+cap*.5,z],qEuler(0,0,Math.PI/2),[r*.42,r*.42,r*.42],capC);}
 vB('taMarble',x,yt+cap,z,r*2.4,ab,r*2.4,0,capC);
 return y+h;}
// a colonnade along a face: n+1 columns from -len/2 to len/2 about (x, z) on the face, standing `out` in front of it
function tanColonnade(x,y,z,ry,len,n,h,r,order,c,capC,out){for(let k=0;k<=n;k++){const p=loc(x,z,-len/2+k*len/n,(out==null?0:out),ry);tanColumn(p[0],y,p[1],h,r,order,c,capC);}}
// a balustrade along a face, centred at (x, z), `len` long, h high (1.0): a plinth rail, a baluster every .36 m, a top
// rail, a post at each end (o.ball: a ball on each post, o.gilt: in gilt). o.plain: the plaster items (poor and middle)
function tanBalustrade(x,y,z,ry,len,c,h,o){o=o||{};h=(h==null?1.0:h);const it=o.plain?'taBalusterP':'taBaluster',bx=o.plain?'vPlaster':'taMarble';
 vB(bx,x,y,z,len,.1,.26,ry,c);vB(bx,x,y+h-.12,z,len,.12,.24,ry,c);
 const n=Math.max(1,Math.round((len-.4)/.36));for(let k=0;k<=n;k++){const p=loc(x,z,-(len-.4)/2+k*(len-.4)/n,0,ry);kput(it,[p[0],y+.1,p[1]],null,[.34,h-.22,.34],c);}
 for(const s of[-1,1]){const p=loc(x,z,s*(len/2-.12),0,ry);vB(bx,p[0],y,p[1],.24,h+.1,.3,ry,c);if(o.ball)kput(o.gilt?'taGiltBall':'taBallM',[p[0],y+h+.22,p[1]],null,[.14,.14,.14],o.gilt||c);}}
// a balustrade round a block's roof edge (four sides), the block w x d centred at (x, z)
function tanParapet(x,y,z,w,d,ry,c,h,o){for(const [lx,lz,a,L] of[[0,d/2,0,w],[0,-d/2,Math.PI,w],[w/2,0,Math.PI/2,d],[-w/2,0,-Math.PI/2,d]]){const p=loc(x,z,lx,lz,ry);tanBalustrade(p[0],y,p[1],ry+a,L,c,h,o);}}
// an entablature over a block w x d at (x, z): an architrave, a frieze (friezeC: the orange or gilt band), a row of
// dentils and a cornice stepping out; returns the top y. o = {dentils: true, friezeH: .34, cornice: .38, proud: .12}
function tanEntablature(x,y,z,w,d,ry,c,friezeC,o){o=o||{};const pr=o.proud==null?.12:o.proud,fh=o.friezeH==null?.34:o.friezeH,ch=o.cornice==null?.38:o.cornice;let yy=y;
 vB('taMarble',x,yy,z,w+2*pr,.22,d+2*pr,ry,c);yy+=.22;
 vB('vPlaster',x,yy,z,w+2*pr+.04,fh,d+2*pr+.04,ry,friezeC||c);yy+=fh;
 if(o.dentils!==false){const dd=pr+.14;for(const [lx,lz,a,L] of[[0,d/2+dd,0,w+2*dd],[0,-d/2-dd,Math.PI,w+2*dd],[w/2+dd,0,Math.PI/2,d],[-w/2-dd,0,-Math.PI/2,d]]){
   const cc=loc(x,z,lx,lz,ry),n=Math.max(2,Math.round(L/.5));for(let k=0;k<n;k++){const p=loc(cc[0],cc[1],-L/2+(k+.5)*L/n,0,ry+a);vB('taMarble',p[0],yy,p[1],.22,.18,.24,ry+a,c);}}
  yy+=.18;}
 vB('taMarble',x,yy,z,w+2*pr+.3,.12,d+2*pr+.3,ry,c);yy+=.12;vB('taMarble',x,yy,z,w+2*pr+.5,ch-.12,d+2*pr+.5,ry,c);yy+=ch-.12;
 return yy;}
// a string course: a slab round a block standing `proud` of its walls
function tanString(x,y,z,w,d,ry,c,proud,h){proud=proud==null?.14:proud;h=(h==null?.18:h);vB('vPlaster',x,y,z,w+2*proud,h,d+2*proud,ry,c);}
// a pilaster: a flat strip proud of a face with a small capital and base, w wide, h high
function tanPilaster(x,y,z,ry,w,h,c,capC){const f=loc(x,z,0,.08,ry);vB('taMarble',f[0],y,f[1],w,h,.16,ry,c);const g=loc(x,z,0,.11,ry);vB('taMarble',g[0],y+h-.3,g[1],w+.2,.3,.22,ry,capC||c);vB('taMarble',g[0],y,g[1],w+.16,.22,.2,ry,c);}
// a pediment on a face: a triangular wedge w wide rising `rise`, standing out `out` and `depth` deep, a cornice bar under
// it; tympC paints the tympanum (a thinner inner wedge, proud) in another colour; ball: a gilt ball's colour on the apex
function tanPediment(x,y,z,ry,w,rise,c,out,depth,tympC,ball){out=out==null?.1:out;depth=(depth==null?.5:depth);const f=loc(x,z,0,out-depth/2,ry);
 kput('vGablePl',[f[0],y+.14,f[1]],vQ(ry+Math.PI/2,0,0),[depth,rise,w],c);vB('vPlaster',f[0],y,f[1],w+.2,.14,depth+.1,ry,c);
 if(tympC){const g=loc(x,z,0,out+.02,ry);kput('vGablePl',[g[0],y+.26,g[1]],vQ(ry+Math.PI/2,0,0),[.08,rise*.7,w*.72],tympC);}
 if(ball){vPst('taGiltPost',f[0],y+.14+rise-.02,f[1],.05,.16,ball);kput('taGiltBall',[f[0],y+.14+rise+.28,f[1]],null,[.16,.16,.16],ball);}}
// a scroll gable: a pediment's cheeks curled (a half disc at each foot), the baroque crown over a bay
function tanScrollGable(x,y,z,ry,w,rise,c,out,ball){out=out==null?.1:out;tanPediment(x,y,z,ry,w*.72,rise,c,out,.4,null,ball);
 for(const s of[-1,1]){const p=loc(x,z,s*(w/2-rise*.28),out-.2,ry);kput('taDisc',[p[0],y+rise*.28,p[1]],vQ(ry,0,0),[rise*.28,rise*.28,.38],c);
  const q=loc(x,z,s*(w*.36-rise*.14),out-.2,ry);vB('vPlaster',q[0],y,q[1],rise*.28,rise*.28,.38,ry,c);}}

// ---------------------------------------------------------------- drums, domes, lanterns
// a finial: a gilt ball on a short spike, a smaller ball over it
function tanFinial(x,y,z,r,c){vPst('taGiltPost',x,y,z,r*.35,r*2.2,c);kput('taGiltBall',[x,y+r*2.2+r*.8,z],null,[r,r,r],c);kput('taGiltBall',[x,y+r*4.2,z],null,[r*.45,r*.7,r*.45],c);}
// a dome of radius r on (x, y, z): o = {kind: 'hemi' (default) | 'egg' | 'melon' | 'onion', item: the kit item (default
// by kind: tile), c: its colour, h: its height (default by kind), ribs: n (melon: 12), ribItem, ribC, finial: colour,
// fr: finial radius}. Returns the top y
function tanDome(x,y,z,r,o){o=o||{};const kind=o.kind||'hemi';let item=o.item,h=o.h;
 if(kind==='egg'){item=item||'taEggT';h=h||r*1.35;}else if(kind==='onion'){item=item||'taOnionT';h=h||r*1.5;}else{item=item||'taDome';h=h||r;}
 kput(item,[x,y,z],null,[r,h,r],o.c||null);
 const ribs=o.ribs==null?(kind==='melon'?12:0):o.ribs;
 if(ribs){const ri=o.ribItem||'taRib';for(let k=0;k<ribs;k++)kput(ri,[x,y,z],vQ(k*TAU/ribs,0,0),[r+.03,h+.03,r+.03],o.ribC||o.c||null);}
 if(o.finial)tanFinial(x,y+h-.02,z,o.fr||Math.max(.1,r*.08),o.finial);
 return y+h;}
// a drum of radius r and height h: a cylinder with n arched windows round it (dark; o.fill 'L' when lit), pilasters
// between when o.pil, a cornice ring on top. c the wall. o.round: the 24-sided drum (taDrum; else the 8-sided post);
// o.ww, o.wh: the windows' width and height (default by r and h); o.hollow: a ring wall .4 m thick (a room inside). Returns the top y
function tanDrum(x,y,z,r,h,n,c,o){o=o||{};if(o.hollow)tanArcRun(x,y,z,r-.2,0,TAU,.4,h,'vPlaster',c,Math.max(12,Math.round(TAU*r/1.2)));else vPst(o.round?'taDrum':'vPostS',x,y,z,r,h,c);
 const ww=o.ww==null?Math.min(1.2,r*.5):o.ww,wh=o.wh==null?Math.min(h-.5,ww*2.2):o.wh;
 for(let k=0;k<n;k++){const a=k*TAU/n+(o.a0||0);const p=[x+Math.sin(a)*r,z+Math.cos(a)*r];
  tanArch(p[0],y+(h-wh)/2,p[1],a,ww,wh,{fill:o.fill||'G',band:o.band,bw:.1,out:.04,gilt:o.gilt});
  if(o.pil){const b=(k+.5)*TAU/n+(o.a0||0);const q=[x+Math.sin(b)*r,z+Math.cos(b)*r];tanPilaster(q[0],y,q[1],b,.4,h-.1,o.pilC||c,o.capC);}}
 kput('taRing',[x,y+h,z],null,[r+.06,r+.06,1.2],o.corniceC||c);
 return y+h;}
// a lantern: a small drum of open arches under a small dome and a finial. Returns the top y (under the finial)
function tanLantern(x,y,z,r,h,c,domeC,finialC,o){o=o||{};tanDrum(x,y,z,r,h,(o.n==null?6:o.n),c,{fill:'G',band:o.band});
 return tanDome(x,y+h+.08,z,r+.1,{kind:o.kind||'hemi',c:domeC,item:o.item,finial:finialC,fr:Math.max(.08,r*.18)});}
// a drum and dome: the drum, its cornice, the dome, the lantern: the named ending of every important mass
// o = {drumH, n: windows (8), kind, drumC, domeC, item, ribs, ribItem, ribC, lantern: false to omit, lanternC, finial:
// colour, gilt: a colour (the ribs, the lantern's finial and the drum's capitals in it), lit: true (lit windows), band,
// pil: pilasters between the windows}
function tanDrumDome(x,y,z,r,o){o=o||{};const dh=o.drumH||r*.8,n=(o.n==null?8:o.n),gi=o.gilt||null,dc=o.drumC||vC(vPick(TAPAL.white));
 const yt=tanDrum(x,y,z,r,dh,n,dc,{fill:o.fill||(o.lit?'L':'D'),band:o.band,pil:o.pil,pilC:o.pilC,capC:gi||o.capC,gilt:!!gi,round:o.round,ww:o.ww,wh:o.wh});
 const yd=tanDome(x,yt,z,r+.1,{kind:o.kind,c:o.domeC,item:o.item,ribs:o.ribs,ribItem:gi?'taRibGi':o.ribItem,ribC:gi||o.ribC,finial:o.lantern===false?(o.finial||gi):null,fr:o.fr});
 if(o.lantern!==false)return tanLantern(x,yd-.08,z,Math.max(.4,r*.22),Math.max(.8,r*.4),dc,o.lanternC||o.domeC,o.finial||gi,{band:o.band});
 return yd;}
// a chhatri: a kiosk of n columns under a ribbed dome on a plinth (the roof kiosk, the stair head). Returns the top y
function tanKiosk(x,y,z,r,h,n,c,o){o=o||{};n=(n==null?6:n);vB('vPlaster',x,y,z,r*2.4,.25,r*2.4,0,c);
 for(let k=0;k<n;k++){const a=k*TAU/n;tanColumn(x+Math.sin(a)*r,y+.25,z+Math.cos(a)*r,h,Math.max(.1,r*.09),o.order||'plain',c,o.capC);}
 kput('taRing',[x,y+.25+h,z],null,[r+.14,r+.14,1.6],c);vB('vPlaster',x,y+.25+h,z,r*2.2,.14,r*2.2,0,c);
 return tanDome(x,y+.39+h,z,r*1.05,{kind:o.kind||'melon',c:o.domeC,item:o.item,ribs:o.ribs,ribC:o.ribC,ribItem:o.ribItem,finial:o.finial,fr:o.fr});}

// ---------------------------------------------------------------- bays, screens, stairs, paving
// a jharokha: a projecting bay on a face, w wide, h high, standing `out` from the wall, its floor at y: two corbels
// under it, a balustrade front, a cusped arch opening on the front between two colonnettes, small arches on the
// cheeks, a small ribbed dome over it (o.dome false: a flat cap). c the body, bandC the bands, o = {domeC, fill, finial}
function tanJharokha(x,y,z,ry,w,h,out,c,bandC,o){o=o||{};const f=loc(x,z,0,out/2,ry);
 vB('vPlaster',f[0],y-.22,f[1],w,.22,out,ry,c);
 for(const s of[-1,1]){const p=loc(x,z,s*(w/2-.3),out*.4,ry);vB('vPlaster',p[0],y-.7,p[1],.3,.5,out*.6,ry,c);vB('vPlaster',p[0],y-1.05,p[1],.3,.38,out*.3,ry,c);}
 for(const s of[-1,1]){const p=loc(x,z,s*(w/2-.08),out/2,ry);vB('vPlaster',p[0],y,p[1],.16,h,out,ry,c);
  const q=loc(x,z,s*(w/2),out/2,ry);tanArch(q[0],y+.95,q[1],ry+s*Math.PI/2,Math.min(.8,out*.6),Math.min(1.6,h-1.3),{kind:'cusp',fill:o.fill||'D',band:bandC,bw:.08,out:.04,lobes:3});}
 const fr=loc(x,z,0,out,ry);tanBalustrade(fr[0],y,fr[1],ry,w-.3,c,.95,{plain:true});
 if(o.jali!==false&&TAL_MATLIB.taJaliA)tanJali(fr[0],y+1.0,fr[1],ry,w-1.1,Math.max(.6,h-2.0),c,null,true);
 vB('vPlaster',fr[0],y+h-.3,fr[1],w,.3,.16,ry,c);
 tanArch(fr[0],y+.95,fr[1],ry,w-.7,h-1.25,{kind:'cusp',fill:o.fill||'D',band:bandC,bw:.1,out:.05,jambs:false,lobes:5});
 for(const s of[-1,1]){const p=loc(x,z,s*(w/2-.25),out-.1,ry);vPst('taColP',p[0],y+.95,p[1],.08,h-1.25,bandC);}
 vB('vPlaster',f[0],y+h,f[1],w+.2,.14,out+.2,ry,c);
 if(o.dome!==false)tanDome(f[0],y+h+.14,f[1],Math.min(w,out)*.5,{kind:'melon',c:o.domeC||bandC,ribs:8,ribC:c,finial:o.finial,fr:.06});
 return y+h+.14;}
// the temple's rose window: the star disc card (TAL_MATLIB.taRose) on a face, radius r, its centre at y (the card's disc
// fills .93 of its square); without the library, a cobalt disc
function tanRoseWindow(x,y,z,ry,r){const f=loc(x,z,0,.06,ry);if(TAL_MATLIB.taRose){kput('taRose',[f[0],y,f[1]],vQ(ry,0,0),[r*2.15,r*2.15,1],null);return;}
 kput('taDiscC',[f[0],y,f[1]],vQ(ry,0,0),[r,r,.08],null);}
// a jali: a lattice screen filling a rectangle on a face: vertical and horizontal bars of the wall colour over a dark
// ground (rich only)
// with the library bound (TAL_MATLIB.taJaliA, taJaliG: the owner's cut-out cards, one tile a metre, chosen by place) the
// lattice is one card plane; `bare` leaves out the ground (a lit opening behind shows through the cut-out). The ground is
// the room's dim card (taRoomB), not a pane: a jali is unglazed
function tanJali(x,y,z,ry,w,h,c,pitch,bare){pitch=(pitch==null?.22:pitch);const f=loc(x,z,0,.02,ry);const nx=Math.round(w/pitch),ny=Math.round(h/pitch);
 if(TAL_MATLIB.taJaliA){if(!bare)vB('taRoomB',f[0],y,f[1],w,h,.04,ry);const g=loc(x,z,0,.08,ry);
  kput(((Math.round(x*7+z*13)&1)?'taJaliG':'taJaliA'),[g[0],y+h/2,g[1]],vQ(ry,0,0),[w,h,1],c||null);return;}
 vB('taRoomB',f[0],y,f[1],w,h,.04,ry);for(let k=0;k<=nx;k++){const p=loc(x,z,-w/2+k*w/nx,.05,ry);vB('vPlaster',p[0],y,p[1],.04,h,.05,ry,c);}
 for(let k=0;k<=ny;k++)vB('vPlaster',f[0],y+k*h/ny-.02,f[1],w,.04,.1,ry,c);}
// an outside straight stair along a wall face: its foot at (x, z) on the face, climbing along the face toward local
// x * dir, w wide, `rise` over `steps`; treads in treadC (orange on Talia) with a sloping stringer wall in c on the open side
function tanWallStair(x,y,z,ry,dir,rise,steps,w,c,treadC){const run=steps*.32;const p=loc(x,z,dir*run/2,w/2+.02,ry);
 vnStairs(p[0],y,p[1],ry-dir*Math.PI/2,w,rise,steps,'vPlaster',treadC);
 const q=loc(x,z,dir*run/2,w+.14,ry),ang=Math.atan2(rise,run);kput('vPlaster',[q[0],y+rise/2+.35,q[1]],vQ(ry,0,dir*ang),[Math.hypot(run,rise)+.3,.9,.2],c);
 for(let k=0;k<steps;k++){const t=(k+.5)/steps;const s=loc(x,z,dir*run*t,w/2+.02,ry);vB('vPlaster',s[0],y,s[1],.34,rise*k/steps+.01,w,ry,c);}}
// an imperial stair up to a terrace of height `rise` whose edge is the face at (x, z): two flights beside each other
// climb from the ground to a landing at half height, turn, and one broad flight... no: Talia's (talia (2).jpg) is the
// other way: one broad lower flight from the ground to a landing, then two narrower flights turning back to the
// terrace either side of it. Balustrades on the open sides, a runner in treadC on the lower flight, balls on the
// newels (o.gilt: a colour, in gilt). w the lower flight's width. Returns the stair's reach out from the face
function tanImperialStair(x,y,z,ry,w,rise,c,treadC,o){o=o||{};const h1=rise/2,n1=Math.max(3,Math.round(h1/.17)),run1=n1*.32,n2=n1,run2=run1,LD=1.5,uw=w*.42,W=w+2*uw+.5;
 // the upper flights, from the landing's ends up to the face; the wall between them under the terrace; the fill under each
 for(const s of[-1,1]){const p=loc(x,z,s*(w/2+uw/2+.25),run2/2,ry);vnStairs(p[0],y+h1,p[1],ry,uw,h1,n2,'taMarble',c);vB('taMarble',p[0],y,p[1],uw,h1,run2,ry,c);
  const q=loc(x,z,s*(W/2-.12),run2/2,ry),ang=Math.atan2(h1,run2);kput('taMarble',[q[0],y+h1*1.5+.45,q[1]],vQ(ry,ang,0),[.24,.9,Math.hypot(run2,h1)],c);}
 const M=loc(x,z,0,run2/2,ry);vB('taMarble',M[0],y,M[1],w,h1+.3,run2,ry,c);tanArch(loc(x,z,0,run2,ry)[0],y,loc(x,z,0,run2,ry)[1],ry,Math.min(1.6,w*.5),h1-.1,{fill:'M',band:c,bw:.12});
 // the landing and the lower flight beyond it
 const L=loc(x,z,0,run2+LD/2,ry);vB('taMarble',L[0],y,L[1],W,h1,LD,ry,c);
 const F=loc(x,z,0,run2+LD+run1/2,ry);vnStairs(F[0],y,F[1],ry,w,h1,n1,'taMarble',c);
 const ang1=Math.atan2(h1,run1);kput('vPlaster',[F[0],y+h1/2+.09,F[1]],vQ(ry,ang1,0),[w*.4,.03,Math.hypot(run1,h1)-.2],treadC);
 for(const s of[-1,1]){const p=loc(x,z,s*(w/2+.12),run2+LD+run1/2,ry);kput('taMarble',[p[0],y+h1/2+.4,p[1]],vQ(ry,ang1,0),[.24,.9,Math.hypot(run1,h1)+.2],c);
  const q=loc(x,z,s*(w/2+.12),run2+LD+run1+.15,ry);vB('taMarble',q[0],y,q[1],.42,.95,.42,ry,c);kput(o.gilt?'taGiltBall':'taBallM',[q[0],y+1.12,q[1]],null,[.18,.18,.18],o.gilt||c);
  const e=loc(x,z,s*(W/2-.12),run2+LD/2,ry);tanBalustrade(e[0],y+h1,e[1],ry+s*Math.PI/2,LD,c,.95,{ball:o.gilt||c,gilt:o.gilt});
  const g=loc(x,z,s*(w/2+uw+.25+.12),run2+LD-.12,ry);tanBalustrade(g[0],y+h1,g[1],ry,uw+.26,c,.95,{});}
 return run2+LD+run1;}
// a ring medallion in the paving: an orange ring round a white disc with an orange boss, laid flat at y
function tanMosaicRing(x,y,z,r,c1,c2){const M=!!TAL_MATLIB.taMosaic;kput('taRing',[x,y+.02,z],null,[r,.3,r],c1);if(M)kput('taDiscMo',[x,y+.008,z],qEuler(Math.PI/2,0,0),[r*.95,r*.95,.02],null);kput('taDisc',[x,y+.012,z],qEuler(Math.PI/2,0,0),[r*(M?.6:.88),r*(M?.6:.88),.02],c2);kput('taDisc',[x,y+.03,z],qEuler(Math.PI/2,0,0),[r*.3,r*.3,.02],c1);}
// a meander border: a strip round a rectangle w x d at y with small white squares along it (the key pattern's reading)
function tanMeander(x,y,z,w,d,ry,c,t){t=(t==null?.3:t);const wh=vC(0xf4f1ea),M=!!TAL_MATLIB.taMeander&&Math.abs(t-.3)<.01;/* M: the library's band (taMeanderB, .3 m wide) */
 for(const [lx,lz,a,L] of[[0,d/2-t/2,0,w],[0,-d/2+t/2,Math.PI,w],[w/2-t/2,0,Math.PI/2,d-2*t],[-w/2+t/2,0,-Math.PI/2,d-2*t]]){const p=loc(x,z,lx,lz,ry);vB(M?'taMeanderB':'vPlaster',p[0],y,p[1],L,.03,t,ry+a,M?null:c);
  if(M)continue;const n=Math.max(1,Math.round(L/(t*2)));for(let k=0;k<n;k++){const q=loc(p[0],p[1],-L/2+(k+.5)*L/n,0,ry+a);vB('vPlaster',q[0],y+.03,q[1],t*.5,.012,t*.5,ry+a,wh);}}}
// a rounded block: a box whose vertical edges are rounded by r (a cross of two boxes and four corner posts); the deeper
// box through vnBody so a hollow set can take it later. c the wash
// With an interior (VERN.cur.hollow: the def has an item in kits/interiors/sets/talia.js and the page asks for interiors)
// the cross of two boxes would fill the room, so it draws ONE hollow body w x d with a round pier on each corner (69e
// draws four straight walls); a world without interiors keeps the true rounded corners.
function tanRoundBox(x,y,z,w,h,d,ry,c,r){r=(r==null?.3:r);
 if(VERN.cur&&VERN.cur.hollow){vnBody('vPlaster',x,y,z,w,h,d,ry,c,{t:.3});for(const sx of[-1,1])for(const sz of[-1,1]){const p=loc(x,z,sx*w/2,sz*d/2,ry);vPst('vPostS',p[0],y,p[1],r,h,c);}return;}
 vnBody('vPlaster',x,y,z,w,h,d-2*r,ry,c,{t:.3});vB('vPlaster',x,y,z,w-2*r,h,d,ry,c);
 for(const sx of[-1,1])for(const sz of[-1,1]){const p=loc(x,z,sx*(w/2-r),sz*(d/2-r),ry);vPst('vPostS',p[0],y,p[1],r,h,c);}}
// a flat roof's parapet: a low wall round the block with a coping (poor and middle: no balusters)
function tanParapetWall(x,y,z,w,d,ry,c,h,capC){h=(h==null?.7:h);for(const [lx,lz,a,L] of[[0,d/2-.12,0,w],[0,-d/2+.12,0,w],[w/2-.12,0,Math.PI/2,d],[-w/2+.12,0,Math.PI/2,d]]){const p=loc(x,z,lx,lz,ry);vB('vPlaster',p[0],y,p[1],L,h,.24,ry+a,c);vB('vPlaster',p[0],y+h,p[1],L+.06,.08,.32,ry+a,capC||c);}}
// a potted plant: a terracotta pot with leaves, on poor and middle terraces
function tanPot(x,y,z,r,c){kput('vClayPot',[x,y,z],null,[r,r*1.5,r],c||vC(vPick(TAPAL.tile)));for(let k=0;k<9;k++)rng();if(typeof kFloraSocket==='function')kFloraSocket('planter',x,y+r*1.5,z,0,{r:+(r*1.1).toFixed(2)});}
// hanging plants over a rail: biome-flora vine sockets along a face from y
function tanTrail(x,y,z,ry,w,n){for(let k=0;k<n*4;k++)rng();if(typeof kFloraSocket==='function')kFloraSocket('vine',x,y,z,ry||0,{w:+w.toFixed(2),n});}

// ---------------------------------------------------------------- vaults, courts, shop fronts (the trade buildings, 71t)
// a barrel vault: its springing at y, centred at (x, z), radius r, len long along local z (ry turns it), the shell in
// item ('taVault' plaster, 'taVaultT' tile) tinted c, a tympanum disc in endC closing each end (standing .04 proud of
// the end wall, whose top is buried in it). Returns the crown y
function tanVault(x,y,z,ry,r,len,c,item,endC){kput(item||'taVault',[x,y,z],vQ(ry,0,0),[r,r,len-.1],c);
 for(const s of[-1,1]){const p=loc(x,z,0,s*len/2,ry);kput('taDisc',[p[0],y,p[1]],vQ(ry,0,0),[r,r,.08],endC||c);}return y+r;}
// one storey of a gallery round a court: the court's inner faces (the ranges' walls) IW x ID about (x, z); on each face
// an arch per bay (dark: the rooms off the walk; o.fill), columns (o.order, radius o.r) standing `walk` in front at
// every bay, arch bands between their tops in bandC, the walk's slab at y + h in c with its court edge in bandC.
// o.rail: a balustrade along the slab's court edge at y (an upper storey; o.plain for plaster balusters, o.ball and
// o.gilt as tanBalustrade). o.gate: a half-width about the front face's axis kept clear of columns (a gate's bay).
// o.bay the bay (3.2), o.cc the columns' colour, o.capC their capitals. Each corner column is drawn once
function tanCourtGallery(x,y,z,IW,ID,h,walk,c,bandC,o){o=o||{};const bay=o.bay==null?3.2:o.bay,cr=o.r==null?.18:o.r,cc=o.cc||c,G=o.gate||0;
 [[0,-ID/2,0,IW],[0,ID/2,Math.PI,IW],[IW/2,0,-Math.PI/2,ID],[-IW/2,0,Math.PI/2,ID]].forEach(([lx,lz,a,L],i)=>{
  const f=loc(x,z,lx,lz,0),run=L-2*walk,n=Math.max(2,Math.round(run/bay)),b=run/n,r=b/2-cr-.12,hc=h-r-.3,gate=G&&a===Math.PI;
  for(let k=0;k<n;k++){const u=-run/2+k*b,ub=u+b/2;const w=loc(f[0],f[1],ub,0,a);tanArch(w[0],y,w[1],a,b-.9,h-.6,{fill:o.fill||'D',band:bandC,bw:.12,door:o.fill?undefined:k%2===0});
   if(!(gate&&Math.abs(u)<G)){const p=loc(f[0],f[1],u,walk,a);tanColumn(p[0],y,p[1],hc,cr,o.order||'doric',cc,o.capC);}
   if(!(gate&&Math.abs(ub)<G+b/2)){const q=loc(f[0],f[1],ub,walk,a);tanArcBand(q[0],y+hc+.1,q[1],a,r+.07,.16,.4,0,bandC,0,Math.PI,10);}}
  const s=loc(f[0],f[1],0,walk/2,a);if(i<2)vB('vPlaster',s[0],y+h,s[1],L,.3,walk+.2,a,c);else vB('vPlaster',s[0],y+h+.01,s[1],run-.4,.28,walk+.2,a,c);
  const e=loc(f[0],f[1],0,walk+.05,a);vB('vPlaster',e[0],y+h+.3,e[1],run+(i<2?.3:-.3),.1,.26,a,bandC);
  if(o.rail){const g=loc(f[0],f[1],0,walk-.15,a);tanBalustrade(g[0],y,g[1],a,run-2*cr-.6,cc,.95,{plain:o.plain,ball:o.ball,gilt:o.gilt});}});}
// a shop front on a face: an opening w wide and h high in a band of bandC (flat-headed; o.kind 'round'), the leaf of a
// timber door folded back at its left jamb, a counter board across the rest with goods on it (crates, pots, a sack), an
// awning over it (o.awning false to omit; o.awnC its cloth) and a sign board on a bracket at its right (o.sign: colour)
function tanShopFront(x,y,z,ry,w,h,bandC,o){o=o||{};const wood=o.woodC||vC(vPick(VPAL.woodMid));tanArch(x,y,z,ry,w,h,{kind:o.kind||'flat',fill:'G',band:bandC,bw:.14,key:o.key});
 const l=loc(x,z,-w/2+.3,.42,ry);kput('vWood',[l[0],y+h/2-.1,l[1]],vQ(ry,0,0).multiply(qEuler(0,-1.15,0)),[.9,h-.2,.06],o.leafC||wood);
 const cw=w-1.4,b=loc(x,z,.4,.35,ry);vB('vWood',b[0],y,b[1],cw,.9,.6,ry,wood);
 for(let k=0;k<3;k++){const g=loc(x,z,.4-cw/2+(k+.5)*cw/3,.35,ry);const t=rng();if(t<.4)vnCrate(g[0],y+.9,g[1],.38,ry+rr(-.3,.3));else if(t<.7)vPst('vClayPot',g[0],y+.9,g[1],.16,.38,vC(vPick(TAPAL.tile)));else kput('vSack',[g[0],y+1.06,g[1]],null,[.2,.17,.2],vC(vPick(VPAL.awning)));}
 if(o.awning!==false)vnAwning(x,y+2.7,z,ry,w+.6,1.4,o.awnC);
 if(o.sign){const s=loc(x,z,w/2+.5,0,ry);vnSign(s[0],y+2.9,s[1],ry,o.sign);}}

// ---------------------------------------------------------------- P4: tiers, petals, rays, coffers, niches (72t-73t)
// a run of boxes round a horizontal arc centred (x, z): mid radius r, yaw a0 to a1 (a point at yaw a is (x + sin a r,
// z + cos a r), as the drums place theirs), each box dr deep radially and h high from y, in n pieces (default by length):
// a theatre's tier, a curved wall, a ring's coping
function tanArcRun(x,y,z,r,a0,a1,dr,h,item,c,n){n=n==null?Math.max(3,Math.round(Math.abs(a1-a0)*r/1.2)):n;const seg=(a1-a0)/n,L=2*r*Math.abs(Math.sin(seg/2))+.06;
 for(let k=0;k<n;k++){const a=a0+(k+.5)*seg;vB(item||'vPlaster',x+Math.sin(a)*r,y,z+Math.cos(a)*r,L,h,dr,a,c);}}
// a ring of n lotus petals round (x, z) at radius r, from y up h: white ellipsoids leaning out by tilt, each backed by a
// slightly larger, thinner one in rimC (gilt: the edge that shows round the petal); returns the petals' top y
function tanLotus(x,y,z,r,h,n,c,rimC,tilt){tilt=tilt==null?.32:tilt;const pw=Math.max(.12,r*Math.sin(Math.PI/n)*1.25),pt=Math.max(.05,h*.07);
 for(let k=0;k<n;k++){const a=k*TAU/n,px=x+Math.sin(a)*r*.82,pz=z+Math.cos(a)*r*.82,q=vQ(a,tilt,0);
  kput('taBallM',[px,y+h*.48,pz],q,[pw,h*.52,pt],c);
  if(rimC){const b=loc(px,pz,0,-pt*.7,a);kput('taGiltBall',[b[0],y+h*.48,b[1]],q,[pw*1.1,h*.56,pt*.6],rimC);}}
 return y+h;}
// a lotus roof (refs/talia ornament.jpg): tiers of petals rising and narrowing round a white egg core, a gilt finial;
// r the base radius at y. Returns the top y (under the finial)
function tanLotusRoof(x,y,z,r,c,rimC,tiers){tiers=tiers==null?4:tiers;kput('taEgg',[x,y,z],null,[r*.78,r*2.3,r*.78],c);
 for(let k=0;k<tiers;k++){const kr=r*(1-k*.2),ky=y+k*r*.52,kh=r*.95*(1-k*.13);tanLotus(x,ky,z,kr,kh,Math.max(6,12-2*k),c,rimC,.3-k*.05);}
 const top=y+r*2.3-.05;if(rimC)tanFinial(x,top,z,Math.max(.12,r*.12),rimC);return top;}
// a sunburst on a face: n rays (long and short alternating) from r0 to r1 round a gilt disc of r0, centred at yc on
// the face (x, z), standing out .08; half: the upper half only (over an arch). c the rays (gilt)
function tanSunburst(x,yc,z,ry,r0,r1,n,c,half){tanDiscAt('taDiscGi',x,yc,z,ry,r0,.1,.1,c);const a1=half?Math.PI:TAU,m=half?n+1:n;
 for(let k=0;k<m;k++){const a=half?k*Math.PI/n:k*TAU/n,re=k%2?r0+(r1-r0)*.7:r1,rm=(r0+re)/2;if(half&&(a<0||a>a1))continue;
  const p=loc(x,z,Math.cos(a)*rm,.05,ry);vBq('taGilt',p[0],yc+Math.sin(a)*rm,p[1],(k%2?.08:.12),re-r0,.05,vQ(ry,0,a-Math.PI/2),c);}}
// a coffered soffit: a slab w x d whose underside is at y (c: the vault's orange), with a grid of ribs hanging under it
// every `pitch` both ways (gridC: white), turned by ry about (x, z): the cloister walks' ceilings (talia-cloisters.jpg)
function tanCoffers(x,y,z,w,d,ry,c,gridC,pitch){pitch=pitch==null?1.1:pitch;vB('vPlaster',x,y,z,w,.14,d,ry,c);
 const nx=Math.max(1,Math.round(w/pitch)),nz=Math.max(1,Math.round(d/pitch));
 for(let k=0;k<=nx;k++){const p=loc(x,z,-w/2+k*w/nx,0,ry);vB('vPlaster',p[0],y-.14,p[1],.12,.14,d,ry,gridC);}
 for(let k=0;k<=nz;k++){const p=loc(x,z,0,-d/2+k*d/nz,ry);vB('vPlaster',p[0],y-.14,p[1],w,.14,.12,ry,gridC);}}
// a statue on a plinth (a figure of marble), standing at (x, y, z) facing ry; s its scale (1: life size)
function tanStatue(x,y,z,ry,s,c,plinthC){s=s==null?1:s;vB('taMarble',x,y,z,.7*s,.6*s,.7*s,ry,plinthC||c);kput('taStatueBody',[x,y+.6*s,z],qEuler(0,ry,0),[s*1.05,s,s*1.05],c);kput('taBallM',[x,y+.6*s+1.62*s,z],null,[.16*s,.2*s,.16*s],c);}
// a statue niche on a face: a round-headed recess (fill marble in a shade darker than the wall) in a band, a statue in it
function tanNiche(x,y,z,ry,w,h,c,bandC,statueC){tanArch(x,y,z,ry,w,h,{fill:'M',fc:c.clone().multiplyScalar(.8),band:bandC,bw:.12,sill:bandC});
 const p=loc(x,z,0,.38,ry);tanStatue(p[0],y,p[1],ry,Math.min(1,(h-.8)/2.4),statueC||c);}
// a pane fill for tanArch (fill 'P': the glasshouse's pale glass, taPaneB / taDiscP; a pointed head stays dark glass)
TA_FILL.P=['taPaneB','taDiscP','taGableG'];
// a spandrel: the face between an arch of radius R centred at yc and a level line `top`, over the half-width hw (<= R)
// about (x, z) on a face, filled with n vertical strips dp deep whose front stands `out` from the face: closes the
// corners over a vaulted passage's ends, or the bridge's face between its arch and its deck
function tanSpandrel(x,yc,z,ry,R,hw,top,dp,out,c,n){n=n==null?Math.max(6,Math.round(hw*4)):n;const sw=2*hw/n;
 for(let k=0;k<n;k++){const u=-hw+(k+.5)*sw,ua=Math.min(R,Math.abs(u)),yb=yc+Math.sqrt(Math.max(0,R*R-ua*ua));if(yb>=top-.01)continue;
  const p=loc(x,z,u,out-dp/2,ry);vB('vPlaster',p[0],yb,p[1],sw+.01,top-yb,dp,ry,c);}}
// a round window on a face: a lit (fill 'L'), cobalt ('C') or clear ('G') pane over the room card (tanDiscAt) of radius r in a ring band, centred at yc
function tanOculus(x,yc,z,ry,r,fill,bandC,gilt){tanDiscAt(fill==='C'?'taDiscC':fill==='G'?'taDiscG':'taDiscL',x,yc,z,ry,r,.03,.1,null);
 tanArcBand(x,yc,z,ry,r+.08,.16,.12,.07,bandC,0,TAU,14,gilt?'taGilt':'vPlaster');}

// ---------------------------------------------------------------- interiors: ceilings, and storey slabs as rings (2026-10-19)
// A hollow body (69e) is four walls and a floor: a flat-roofed Talia building had its solid box's top for a roof, so with an
// interior the rooms showed from above, and a thin slab a builder draws across the body (a string course, a band, a floor
// band) cut through the rooms or lay on the planner's floor (z-fighting). After each Talia builder, while the hollow list
// is open: every such slab that spans a room is redrawn as a ring round it (as 69e's vnBand), when it lies above the room's
// floor and below its top, or within a quarter metre of a floor the planner draws (the item's levels); a slab whose top
// is a room's floor stays (the hill stack's tiers). Then a ceiling closes every hollow body just under its top: a flat
// roof's underside, which on a stacked storey lies inside the planner's floor slab.
function tanHollowTidy(C,snap){const H=C.hollow;if(!H||!H.length)return;
 const inv=KXF?new THREE.Matrix4().copy(KXF.m).invert():null,qi=KXF?KXF.q.clone().invert():null,v=new THREE.Vector3();
 const planes=[];for(const b of ((C.ixItem&&C.ixItem.bodies)||[])){if(!Array.isArray(b.levels))continue;let y=b.y||0;for(let k=0;k<b.levels.length-1;k++){y+=b.levels[k].h+.25;planes.push(y);}}
 for(const [name,n0] of snap){const L=KIT.items[name];
  for(let i=L.length-1;i>=n0;i--){const r=L[i],s=r.s;if(typeof s==='number'||s[1]>.45)continue;
   v.set(r.p[0]-KOFF[0],r.p[1]-KOFF[1],r.p[2]-KOFF[2]);if(inv)v.applyMatrix4(inv);
   const q=(r.q?r.q.clone():new THREE.Quaternion());if(qi)q.premultiply(qi);if(Math.abs(q.x)>1e-3||Math.abs(q.z)>1e-3)continue;
   const yaw=2*Math.atan2(q.y,q.w),y0=v.y-s[1]/2,y1=v.y+s[1]/2;
   for(const B of H){
    const inRoom=y1>B.y+.06&&y0<B.y+B.h-.05,onFloor=planes.some(P=>P>=B.y-.3&&P<=B.y+B.h+.3&&y0<P+.02&&y1>P-.27);if(!inRoom&&!onFloor)continue;
    let d=((yaw-B.ry)%Math.PI+Math.PI)%Math.PI;const quarter=Math.abs(d-Math.PI/2)<1e-3,straight=d<1e-3||Math.abs(d-Math.PI)<1e-3;if(!quarter&&!straight)continue;
    const ex=(quarter?s[2]:s[0])/2,ez=(quarter?s[0]:s[2])/2,c=Math.cos(B.ry),sn=Math.sin(B.ry),dx=v.x-B.x,dz=v.z-B.z;
    const bx=dx*c-dz*sn,bz=dx*sn+dz*c,iw=B.w/2-B.t,id=B.d/2-B.t,x0=bx-ex,x1=bx+ex,z0=bz-ez,z1=bz+ez;
    if(x0>-iw*.85||x1<iw*.85||z0>-id*.85||z1<id*.85)continue;
    L.splice(i,1);
    const strip=(a0,a1,b0,b1)=>{if(a1-a0<.01||b1-b0<.01)return;const p=loc(B.x,B.z,(a0+a1)/2,(b0+b1)/2,B.ry);vB(name,p[0],y0,p[1],a1-a0,s[1],b1-b0,B.ry,r.c);};
    strip(x0,x1,id,z1);strip(x0,x1,z0,-id);strip(x0,-iw,-id,id);strip(iw,x1,-id,id);break;}}}
 for(const B of H)if(!B.noCeil)vB(B.item,B.x,B.y+B.h-.22,B.z,B.w-2*B.t+.02,.2,B.d-2*B.t+.02,B.ry,B.c);}   /* noCeil: a storey with its own storey on it (the palace's block, split per storey), whose wells the plan's floor leaves open */
// every Talia def's builder runs the tidy inside 69e's wrapper (wrapped before 69e wraps it, so the hollow list is open)
(function(){const prev=VERN.def;
 VERN.def=function(D){if(D&&typeof D.key==='string'&&D.key.indexOf('tal_')===0&&typeof D.build==='function'){const b=D.build;
   D.build=function(G,o){const C=VERN.cur,snap=KIT.order.filter(n=>KIT.defs[n].geo===VBOX).map(n=>[n,KIT.items[n].length]);
    const out=b.apply(this,arguments);if(C&&C.hollow)tanHollowTidy(C,snap);if(typeof tanWalkSolids==='function')tanWalkSolids(snap);return out;};}
  return prev.apply(this,arguments);};})();

// ---------------------------------------------------------------- walking (F) on the floors (the owner, 2026-10-19)
// The page handed the camera no walk registry, so the walker stood on the flat ground everywhere: through the terraces,
// under the raised floors, never up a storey. With window.TALIA_WALK (the kit target sets it, and its views fragment hands
// KWALK to KHOST.take) every placed building registers what a walker stands on, in the world frame: the floors the
// interiors planner lays on every level and its stairs (as strips that rise), every flight drawn with vnStairs (the
// terraces' and podiums' stairs, the imperial stairs, the outside stairs), and the tops of the large level solids a
// Talia builder draws (the podiums and terraces, area 3 m2 or more, tops from .15 to 6.5 m). Walls are not blocks yet; a
// floor is its outline's bounding rectangle (exact for a building square to the world, as every sheet placement is).
function tanWalkOn(){return typeof KWALK!=='undefined'&&typeof window!=='undefined'&&!!window.TALIA_WALK;}
function tanWalkInterior(C,item){if(!tanWalkOn()||typeof KratorInteriors==='undefined')return;
 const inst=KratorInteriors.sets.instantiate(item,C.x,C.z,C.ry,{baseY:C.o.y||0,register:false,seed:0,prefix:'walk.'});
 for(const Bd of inst.buildings){for(const F of Bd.floors){const xs=F.poly.map(q=>q[0]),zs=F.poly.map(q=>q[1]);if(xs.length<3)continue;KWALK.floor({rect:[Math.min(...xs),Math.max(...xs),Math.min(...zs),Math.max(...zs)],y:F.y,name:C.D.key+' floor '+(F.level|0),tag:'floor'});}
  for(const S of Bd.stairs){if(!S.foot||!S.top)continue;KWALK.strip({a:[S.foot[0],S.foot[1],S.y0],b:[S.top[0],S.top[1],S.y1],w:S.w||.9,name:C.D.key+' stair',tag:'stair'});}}}
function tanWalkSolids(snap){if(!tanWalkOn())return;
 for(const [name,n0] of snap){const it=KIT.items[name];if(['taMarble','vStone','vPlaster','taMosaicB'].indexOf(name)<0)continue;
  for(let i=n0;i<it.length;i++){const r=it[i],s=r.s;if(typeof s==='number'||s[1]<.12||s[0]*s[2]<3)continue;const top=r.p[1]+s[1]/2;if(top<.15||top>6.5)continue;
   const q=r.q||null;if(q&&(Math.abs(q.x)>1e-3||Math.abs(q.z)>1e-3))continue;const yaw=q?2*Math.atan2(q.y,q.w):0,c=Math.abs(Math.cos(yaw)),sn=Math.abs(Math.sin(yaw));
   if(c>1e-3&&sn>1e-3)continue;const ex=(c>sn?s[0]:s[2])/2,ez=(c>sn?s[2]:s[0])/2;
   KWALK.floor({rect:[r.p[0]-ex,r.p[0]+ex,r.p[2]-ez,r.p[2]+ez],y:top,name:'solid top',tag:'terrace'});}}}
(function(){const _ixs=vnIxStructure;vnIxStructure=function(C,item){_ixs(C,item);tanWalkInterior(C,item);};
 const _vs=vnStairs;vnStairs=function(x,y,z,ry,w,rise,steps,item,c){_vs.apply(this,arguments);if(!tanWalkOn()||!VERN.cur||!(rise>.1))return;
  const K=VERN.cur,sc=K.o.scale||1,run=steps*.32,a=loc(x,z,0,run/2,ry),b=loc(x,z,0,-run/2,ry),wa=loc(K.x,K.z,a[0]*sc,a[1]*sc,K.ry),wb=loc(K.x,K.z,b[0]*sc,b[1]*sc,K.ry),by=K.o.y||0;
  KWALK.strip({a:[wa[0],wa[1],by+y*sc],b:[wb[0],wb[1],by+(y+rise)*sc],w:w*sc,name:K.D.key+' steps',tag:'stair'});};})();

// ---------------------------------------------------------------- the civic dress (the owner, 2026-10-19: more elaborate)
// a row of n statues along a ledge at y on a face centred at (x, z), facing ry, s their scale
function tanStatueRow(x,y,z,ry,len,n,s,c){for(let k=0;k<n;k++){const p=loc(x,z,n>1?-len/2+k*len/(n-1):0,0,ry);tanStatue(p[0],y,p[1],ry,s,c);}}
// a mosaic icon panel on a face: the orange-gold mosaic (plain orange without the library set) in a gilt frame
function tanMosaicPanel(x,y,z,ry,w,h,gi){const f=loc(x,z,0,.04,ry);vB('taMosaicB',f[0],y,f[1],w,h,.06,ry,TAL_MATLIB.taMosaic?null:vC(TAPAL.orange[0]));
 for(const [dx,dy,ww,hh] of[[0,-.08,w+.16,.08],[0,h,w+.16,.08],[-w/2-.04,0,.08,h],[w/2+.04,0,.08,h]]){const q=loc(x,z,dx,.08,ry);vB('taGilt',q[0],y+dy,q[1],ww,hh,.05,ry,gi);}}
// a banner hung from a gilt rod on a face, its top at y: the cloth in c, a gilt sun on it, gilt knobs on the rod
function tanBanner(x,y,z,ry,w,h,c,gi){const f=loc(x,z,0,.12,ry);vB('vClothB',f[0],y-h,f[1],w,h,.03,ry,c);vB('taGilt',f[0],y,f[1],w+.3,.06,.06,ry,gi);
 tanDiscAt('taDiscGi',x,y-h*.38,z,ry,Math.min(w*.3,.45),.16,.03,gi);
 for(const s of[-1,1]){const t=loc(f[0],f[1],s*(w/2+.18),0,ry);kput('taGiltBall',[t[0],y+.03,t[1]],null,[.07,.07,.07],gi);}}
// a cartouche on a face: a white disc in a gilt ring with a gilt sunburst, centred at yc
function tanCartouche(x,yc,z,ry,r,c,gi){tanDiscAt('taDisc',x,yc,z,ry,r,.06,.08,c);tanArcBand(x,yc,z,ry,r+.06,.12,.1,.09,gi,0,TAU,16,'taGilt');tanSunburst(x,yc,z,ry,r*.25,r*.85,12,gi,false);}
