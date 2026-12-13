/* ================================================================= ARCHMEN: the fixed pieces, the record (PLAN.md, step A3)
   [G data]: plain records and pure functions; no three.js, no DOM. The town's and the villages' shared buildings, drawn by
   88s-am-fixed.js from these numbers:
     greatHouse   the chief's great house (the Kanak grande case): a tall cone on a raised earth mound, the carved spire, the
                  broad ancestor jambs, and the avenue of column pines before its door where the people gather
     councilShade the council shade: an oval hipped roof of thatch on posts over a ring of log benches and the Tziip's stone seat
     granaries    the granary group of the laterite plateau: shell-lime domes on stone stilts round a threshing floor, their
                  hatches lidded with clay, a notched-log ladder
     platformShrine the stepped shrine of the rift lakes: three terraces of rubble faced with travertine, one stair, a small
                  na shrine on top
     flameShrine  the flame shrine at a hydrogen seep: a ring of basalt round the pale flame, four carved posts hung with shells,
                  the offering stones
     canoeShed    the canoe shed: a long hipped roof on posts over two outrigger canoes, paddles and nets
     greenstone   the greenstone (nephrite) workshop: a round hut, its grinding bench under a lean-to, the river boulders
     refugeMound  the refuge mound: an earth mound above the flash floods' reach with a palisade ring, a lookout and water jars
   Each piece's lot (w, d), its height and, where it has rooms, its kits/interiors item. Front is +z; the lot is centred on 0. */
const AMFIX=(function(){
 'use strict';
 const r3=v=>Math.round(v*1000)/1000;
 const M=(typeof AMMOD!=='undefined')?AMMOD:(typeof require==='function'?require('./88p-am-mod-record.js'):null);
 const WALL_T=M.WALL_T,DOOR_H=Math.max(M.DOOR_H_MIN,1.75),DOOR_W=Math.max(M.DOOR_W_MIN,1.0);
 const PIECES={
  greatHouse:{name:'chief\'s great house and its avenue',w:17,d:40,h:19,R:5.6,mound:.6,wallH:2.1,roofH:8.6,spire:3.4,cz:-12.5,
   avenue:{z0:-5.3,z1:19,w:3.2,pines:7,gap:3.4},types:['civic'],role:'chief-house',door:{w:1.1,h:1.78},room:'hall'},
  councilShade:{name:'council shade',w:12,d:9.5,h:6.5,L:9,W:6,postH:2.3,ridge:2.6,types:['civic'],role:'council'},
  granaries:{name:'granary group',w:12.5,d:12.5,h:4.6,n:5,ring:3.8,R:1.0,stilt:.55,domeH:1.9,types:['farm'],role:'granary',job:'farming'},
  platformShrine:{name:'stepped platform shrine',w:12,d:15,h:9.5,base:10,step:1.2,rise:1.0,tiers:3,na:{L:4.2,W:2.9,wallH:2.0,ridge:2.4},
   cz:-2.2,types:['religious'],role:'shrine',job:'worship',door:{w:1.0,h:1.78},room:'shrine'},
  flameShrine:{name:'flame shrine at a hydrogen seep',w:9,d:9,h:4.6,R:1.2,posts:3.4,types:['religious'],role:'shrine',job:'worship'},
  canoeShed:{name:'canoe shed',w:14,d:8,h:6,L:12,W:5,postH:2.2,ridge:2.4,types:['industry'],role:'boatshed',job:'shipwrighting'},
  greenstone:{name:'greenstone workshop',w:11,d:10.5,h:8.5,R:3.0,wallH:1.9,roofH:4.4,cx:-1.4,cz:-1.2,types:['industry'],role:'workshop',
   job:'knapping',door:{w:1.0,h:1.75},room:'workshop'},
  refugeMound:{name:'refuge mound',w:22,d:25,h:10,R0:9,R1:6,H:3.5,cz:-1.5,types:['infrastructure'],role:'refuge'}
 };
 function circlePoly(r,n,cx,cz){return M.circlePoly(r,n,cx,cz);}
 /* the item of a piece with rooms (null for an open one): one round room for the great house and the workshop, one oval
    room for the shrine's na; the door to the street on the front */
 function item(id){const P=PIECES[id];if(!P||!P.room)return null;let rooms;
  if(id==='platformShrine'){const N=P.na,y=P.rise*P.tiers,cz=P.cz;   /* the na stands in the middle of the top terrace */
   const inner=M.stadium(N.L-2*WALL_T,N.W-2*WALL_T,0,cz,0,5);
   rooms=[{id:'na',kind:P.room,poly:inner,y,h:r3(N.wallH+.3),level:0,doors:[{at:[0,r3(cz+N.W/2-WALL_T)],w:P.door.w,swing:'none',to:'street'}]}];}
  else{const cx=P.cx==null?0:P.cx,cz=P.cz==null?0:P.cz,y=P.mound==null?.15:P.mound,rIn=r3(P.R-WALL_T);
   rooms=[{id:'main',kind:P.room,poly:circlePoly(rIn,16,cx,cz),y,h:r3(P.wallH+.3),level:0,doors:[{at:M.onRingAt(rIn,16,cx,cz,0),w:P.door.w,swing:'none',to:'street'}]}];}
  return{key:'am-fix-'+id,name:'Archmen '+P.name,set:'archmen',culture:'archmen',wealth:id==='greatHouse'?.9:.5,
   types:P.types.slice(),residence:id==='greatHouse',house:id==='greatHouse',units:1,lot:[P.w,P.d],bodies:[],rooms};}
 /* the rules a piece keeps: doors a body passes, the shrine's stair reaches its top, the mound stands over the floods */
 function check(id){const P=PIECES[id],o=[];if(!P)return['unknown piece '+id];
  if(P.door&&(P.door.h<M.DOOR_H_MIN||P.door.w<M.DOOR_W_MIN))o.push(id+': door '+P.door.w+' x '+P.door.h+' too small');
  if(id==='refugeMound'&&P.H<3)o.push('the refuge mound stands under 3 m');
  if(id==='granaries'&&P.stilt<.45)o.push('granaries stand under 0.45 m off the ground (rats)');
  const it=item(id);if(it)for(const r of it.rooms)if(!r.doors.length)o.push(id+': room '+r.id+' has no door');
  return o;}
 const API={PIECES,ids:Object.keys(PIECES),item,check,DOOR_H,DOOR_W};
 if(typeof module!=='undefined'&&module.exports)module.exports=API;
 return API;
})();
