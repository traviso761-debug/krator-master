/* ================================================================= THE BLACK NINTH: materials and the parts' drawers (XBMOD, PLAN-BANDITS.md XB1)
   [draw]. On the kit-local materials and items (88xe: the xb* families, drawn only by build.py --bandits) one drawer a part (XBMOD.PARTS), on the Xanadu helpers: xnWall's battered wedges, vnDoor (a shut leaf in core/door's
   KDOOR), vnWin and xnTibWin (boards, horn or glass over the room card), xnPane, xnRoom, xnFlagpole, xnPennants.
   Travis, 2026-12-10: no black void doors or windows. A doorway is a leaf, a hanging over the room card or a tent flap; a
   window is boards, a gut or horn pane, or the one stolen glass pane.
     xbWall(x,y,z,w,h,d,ry,c,kind)       a battered storey: kind 'basalt' (dry-laid frost-shattered basalt) or 'wash' (limewash)
     xbFaceZ(st, dy) / xbFaceX(st, dy)   where a battered storey's front / side face stands dy above its base
     xbOpening(st, face, u, y, w, h, part, c)  the part in an opening: its vertical surround block (the face leans back; the
                                         opening stands plumb, as the Tibetan window surrounds do), then the closer
     XB_COL                              the kit's colours (the library sets keep their own hue: drawn near white)
   Seeds 36401-36499. */
const XB_COL={stone:xC(0xf2eee8),wash:xC(XPAL.wash[0]),black:xC(XPAL.black),violet:xC(0x6a3a8a),jun:xC(0xe6dccb),felt:xC(0xb8ab92),
 feltDk:xC(0x6a5e4e),brocade:xC(XPAL.red),silk:xC(XPAL.saffron),lacq:xC(0xffffff),iron:xC(0x2e2a26),white:xC(0xffffff),
 soot:xC(0x6a625a),rock:xC(0xa8a296),tea:xC(0x5a3a22),crate:xC(0xa88a62)};
/* the shattered stage: soot on everything that stood */
function xbSoot(c,H){return H&&H.style.burnt?c.clone().multiplyScalar(.5):c;}

function xbWall(x,y,z,w,h,d,ry,c,kind){const k=xnBatterK(w,h,d);
 kput((kind==='wash'?'xBatW':'xbBat')+Math.round(k*100),[x,y,z],ry?qEuler(0,ry,0):null,[w,h,d],c||null);return k;}
/* a stack of battered storeys (xnStack's rule) at (0, y0, 0): the storeys [{y, h, w, d, k}] and the top {y, w, d} */
function xbStack(y0,w,d,hs,kinds,cs,line){let y=y0,ww=w,dd=d;const st=[];
 for(let i=0;i<hs.length;i++){const k=xbWall(0,y,0,ww,hs[i],dd,0,cs[i],kinds[i]);st.push({y,h:hs[i],w:ww,d:dd,k});y+=hs[i];
  if(i<hs.length-1&&line)vB('xPaint',0,y-.08,0,ww*k+.06,.1,dd*k+.06,0,line);ww*=k;dd*=k;}
 return{st,top:{y,w:ww,d:dd}};}
const xbFaceZ=(st,dy)=>st.d/2*(1-(1-st.k)*Math.max(0,Math.min(1,dy/st.h)));
const xbFaceX=(st,dy)=>st.w/2*(1-(1-st.k)*Math.max(0,Math.min(1,dy/st.h)));

/* a hanging over a doorway: the room card behind, the cloth a hand proud of it, a juniper pole over it */
/* on a hollow face (69e, the interiors on) an opening a part closes without vnDoor or vnWin is noted on its body as they note theirs
   (so the wall is cut round it and the furnishing keeps it clear), and the room card behind it is left out: the room is there */
function xbHollowOp(x,y,z,ry,w,h,door){const F=typeof vnFaceOf==='function'?vnFaceOf(x,y,z,ry):null;if(!F)return false;
 F.B.ops.push({face:F.face,u:F.u,w,y0:y-F.B.y,y1:y-F.B.y+h,door:!!door});return true;}
function xbHanging(x,y,z,ry,w,h,item,c){const r=loc(x,z,0,.03,ry),hollow=xbHollowOp(x,y,z,ry,w,h,true);if(!hollow)xnRoom(r[0],y,r[1],w,h,.04,ry);
 /* drawn across the doorway; on a hollow face pulled aside, bunched against the left jamb (the room is there) */
 if(hollow){const p=loc(x,z,-w/2+.12,.09,ry);vB(item,p[0],y+.04,p[1],.3,h-.02,.12,ry,c);}
 else{const p=loc(x,z,0,.09,ry);vB(item,p[0],y+.04,p[1],w+.12,h-.02,.05,ry,c);}
 const q=loc(x,z,0,.16,ry);vB('xbJunB',q[0],y+h+.02,q[1],w+.5,.12,.12,ry,XB_COL.jun);}
/* a gut pane: the room card, the scraped gut stretched on a juniper frame */
function xbGutPane(x,y,z,ry,w,h){const r=loc(x,z,0,.03,ry);if(!xbHollowOp(x,y,z,ry,w,h,false))xnRoom(r[0],y,r[1],w,h,.04,ry);const g=loc(x,z,0,.07,ry);vB('xbGutB',g[0],y,g[1],w,h,.03,ry,XB_COL.white);
 for(const s of[-1,1]){const q=loc(x,z,s*(w/2+.05),.1,ry);vB('xbJunB',q[0],y-.06,q[1],.1,h+.12,.1,ry,XB_COL.jun);}
 const t=loc(x,z,0,.1,ry);vB('xbJunB',t[0],y+h,t[1],w+.2,.1,.1,ry,XB_COL.jun);vB('xbJunB',t[0],y-.1,t[1],w+.24,.1,.16,ry,XB_COL.jun);}

/* the closer a part draws, (x, z) on the face, ry outward, y its sill. Returns nothing; every branch closes the opening. */
function xbPart(key,x,y,z,ry,H){const P=XBMOD.PARTS[key];if(!P)return;const w=P.w,h=P.h,J=XB_COL.jun;
 switch(key){
  case'hurdle_door':vnDoor(x,y,z,ry,w,h,'xbJunB',J,xC(0x8a7a62),true);break;
  case'plank_door':vnDoor(x,y,z,ry,w,h,'xbJunB',J,xC(0x7a5a3a),true);break;
  case'studded_door':{vnDoor(x,y,z,ry,w,h,'xbJunB',J,xC(0x3a2a22),true);
   /* the inverted black wheel over the lintel: the Ninth's sign (eight spokes and a ninth, turned down) */
   const p=loc(x,z,0,.2,ry);kput('xDisc',[p[0],y+h+.62,p[1]],qEuler(0,ry,0).multiply(qEuler(Math.PI/2,0,0)),[.34,.05,.34],XB_COL.black);
   for(let i=0;i<9;i++){const a=Math.PI+i*Math.PI*2/9,q=loc(x,z,Math.sin(a)*.2,.24,ry);vB('xPaint',q[0],y+h+.62+Math.cos(a)*.2-.02,q[1],.04,.04,.03,ry,XB_COL.violet);}
   break;}
  case'lacquer_door':vnDoor(x,y,z,ry,w,h,'xbJunB',J,xC(0xa8302a),true);break;
  case'hidden_door':vnDoor(x,y,z,ry,w,h,'xbBasB',XB_COL.stone,xC(0x8a857c),true);break;
  case'felt_hanging':xbHanging(x,y,z,ry,w,h,'xbFeltB',XB_COL.felt);break;
  case'brocade_hanging':{const hol=typeof vnFaceOf==='function'&&!!vnFaceOf(x,y,z,ry);xbHanging(x,y,z,ry,w,h,'xPaint',XB_COL.brocade);if(!hol){const p=loc(x,z,0,.12,ry);vB('xPaint',p[0],y+h*.55,p[1],w+.1,.12,.02,ry,XB_COL.silk);}}break;
  case'slit_shutter':vnWin(x,y,z,ry,w,h,'shut','xbJunB',J,false);break;
  case'gut_pane':xbGutPane(x,y,z,ry,w,h);break;
  case'tib_shutter':xnTibWin(x,y,z,ry,w,h,'shut',xC(0x4a3a2a),{noVal:false,valC:XB_COL.black});break;
  case'horn_pane':xnTibWin(x,y,z,ry,w,h,'lit',xC(0x4a3a2a),{valC:XB_COL.black});break;
  case'lacquer_shutter':xnTibWin(x,y,z,ry,w,h,'shut',xC(0xa8302a),{valC:XB_COL.violet});break;
  case'glass_pane':xnTibWin(x,y,z,ry,w,h,'glass',XB_COL.black,{valC:XB_COL.violet});break;
 }}

/* an opening on a battered storey st (xbStack's): face 'F' front, 'B' back, 'E' east (+x); u along the face, y its sill above
   the storey's base. The surround stands plumb from the face at the sill out past the face at the head. */
function xbOpening(st,face,u,y,part,c){const P=XBMOD.PARTS[part];if(!P)return;const w=P.w,h=P.h,y0=st.y+y;
 const side=face==='E',sg=face==='B'?-1:1,ry=face==='E'?Math.PI/2:face==='B'?Math.PI:0;
 const f0=side?xbFaceX(st,y):xbFaceZ(st,y),f1=side?xbFaceX(st,y+h):xbFaceZ(st,y+h),lean=f0-f1,out=f0+.06;
 /* the surround: from just inside the head's face out to the sill's face */
 const dd=lean+.16,mid=out-dd/2,sw=w+.42,sh=h+.34;
 const at=(o)=>side?[o,u]:[u*sg,o*sg];
 const p=at(out),hollow=typeof vnFaceOf==='function'&&!!vnFaceOf(p[0],y0,p[1],ry);
 /* a solid wall: the surround one plate behind the closer; a hollow one: its jambs, head and sill, the opening clear through */
 if(!hollow){const m=at(mid);vB('xPaint',m[0],y0-.17,m[1],side?dd:sw,sh,side?sw:dd,0,c||XB_COL.black);}
 else for(const[du,dy,bw,bh]of[[-(w/2+.105),-.17,.21,sh],[w/2+.105,-.17,.21,sh],[0,h,w,.17],[0,-.17,w,.17]]){
  const q=side?[mid,u+du]:[(u+du)*sg,mid*sg];vB('xPaint',q[0],y0+dy,q[1],side?dd:bw,bh,side?bw:dd,0,c||XB_COL.black);}
 xbPart(part,p[0],y0,p[1],ry);}
