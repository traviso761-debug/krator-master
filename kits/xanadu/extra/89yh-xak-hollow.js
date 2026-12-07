// ================================================================= 89yh. XAK's hollow mode (kit_bundle.bundle(hollow=True), 2026-12-05)
// The Godot export's kit packs (tools/kit_pack.py, the xanadu and qiblai specs with 'hollow') built with the interiors on, as
// settlements/xanadu's ?interiors=1 builds them (its src/89y-xa-interiors.js, lines "the kit's own mass and flights with the
// interiors on": the same wraps, without its furnishing pass, its citadel hold or its walk audit): a battered block (xnWall)
// that matches a shell of the def's interior set item is four walls cut at the doors and windows (69e6 vaBattered), an iwan
// is two piers and a lintel round its passage, and the kit's doorways, panes and rooms cut the hollow faces. The doors are
// unlocked (XAK.proto's door records). A def without an item in the set builds exactly as before.
// The rooms the walls enclose are the set item's (kits/interiors/sets/xanadu.js, qiblai.js): tools/kit_rooms.py writes them
// for Godot with the same instantiate call 69e's plan drawer makes (origin, seed 0, prefix 'local.').
VERN.interiors=true;
{const w0=xnWall;xnWall=function(x,y,z,w,h,d,ry,c,kind){const k=xnBatterK(w,h,d),flat={wash:'xWashB',earth:'xEarthB',stone:'xRubB',dressed:'vStone'}[kind||'wash'];
  if(vaBattered(flat,x,y,z,w,h,d,ry,c,k))return k;return w0.apply(this,arguments);};}
{const iw0=xnIwan;xnIwan=function(x,y,z,ry,w,h,d,c,o){const C=VERN.cur;if(!(C&&C.hollow&&C.ixItem))return iw0.apply(this,arguments);
  o=o||{};c=c||xC(xPick(XPAL.wash));const P=(u,v)=>loc(x,z,u,v,ry),aw=w*.78,ah=h*.86,dw=Math.min(2.2,aw*.4),dh=Math.min(3.2,ah*.5),pw=(w-dw)/2;
  for(const sg of[-1,1]){const q=P(sg*(dw/2+pw/2),d/2);vB('xWashB',q[0],y,q[1],pw,h,d,ry,c);}
  {const q=P(0,d/2);vB('xWashB',q[0],y+dh,q[1],dw,h-dh,d,ry,c);}
  const a=P(0,d+.02);kput(o.mosaic===false?'xArchW':'xArchM',[a[0],y,a[1]],qEuler(0,ry,0),[aw,ah,.14],o.mosaic===false?c:null);
  const b=P(0,d+.05);xvFr(b[0],y+ah+.05,b[1],w-.4,Math.max(.5,(h-ah)*.55),.12,ry);
  const f=P(0,d/2);vB('xPaint',f[0],y+h,f[1],w+.2,.14,d+.2,ry,xC(XPAL.white));
  xnDoorway(x,y,z,ry,dw,dh,{});const fr=P(0,d);vaThreshold(fr[0],y,fr[1],ry,dw,d+.2);};}
// the Qiblai kit's crisp cube (kits/qiblai 89q0 qnCube: a lightly battered block, its storeys stacked by qnStack and stepped
// by qnTerraces) when the bundle carries it: a cube that matches a shell of the def's item (kits/interiors/sets/qiblai.js) is
// drawn hollow as xnWall is
if(typeof qnCube==='function'){const q0=qnCube;qnCube=function(x,y,z,w,h,d,ry,c,kind){const k=qnBatK(w,h,d),
  flat={wash:'xWashB',dressed:'vStone',earth:'xEarthB',stone:'xRubB',ashlar:'qAshB'}[kind||'wash'];
  if(vaBattered(flat,x,y,z,w,h,d,ry,c,k))return k;return q0.apply(this,arguments);};}
xnDoorway=vaWrapDoorway(xnDoorway);xnPane=vaWrapPane(xnPane,{stained:'xStainedB',frosted:'xFrostedB'});xnRoom=vaWrapRoom(xnRoom);
