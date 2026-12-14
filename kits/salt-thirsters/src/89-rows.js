// ================================================================= THE SHEET: the kit's rows (front +z toward the camera)
// One row a site: the culvert's bays and the shacks by its mouths, the highway camps', Solta's debtors'; then the failing (a
// shattered HQ, a struck camp); then the HQ's fixed pieces (88q, 88s).
const TITLE=KIT.title;
const sthV=(key,n,o)=>Array.from({length:n},(_,v)=>({key,o:Object.assign({v},o||{})}));
const FAMILIES=[
 {name:'The culvert - bays partitioned in the barrels (shown as a section), raider to the court of Dry-Tongue',
  keys:[].concat(sthV('sth-culvert-raider',3,{frame:'bay',wear:'sound'}),sthV('sth-culvert-sworn',2,{frame:'bay',wear:'patched'}),sthV('sth-culvert-court',2,{frame:'bay'}))},
 {name:'By the culvert mouths - lean-tos on the wing walls, cart shacks, the tents of the sworn men',
  keys:[].concat(sthV('sth-culvert-raider',2,{v:10,frame:'leanto'}).map((k,i)=>({key:k.key,o:Object.assign({},k.o,{v:10+i})})),
   sthV('sth-culvert-sworn',2,{frame:'cartshack'}).map((k,i)=>({key:k.key,o:Object.assign({},k.o,{v:20+i})})),
   sthV('sth-culvert-sworn',2,{frame:'tentshack'}).map((k,i)=>({key:k.key,o:Object.assign({},k.o,{v:30+i})})))},
 {name:'A highway camp (Talia-Mantis-Verge) - lean-tos, cart shacks under wagon boxes, patched caravan tents',
  keys:[].concat(sthV('sth-highway-raider',3),sthV('sth-highway-sworn',3))},
 {name:'The Solta debtors - salt-mud and salt-sack huts under fronds, lean-tos',
  keys:[].concat(sthV('sth-solta-raider',3,{frame:'sackhut'}),sthV('sth-solta-raider',1,{frame:'leanto'}).map(k=>({key:k.key,o:Object.assign({},k.o,{v:5})})),sthV('sth-solta-sworn',2,{frame:'sackhut'}))},
 {name:'Failing - a bay of a shattered HQ, the shacks of a struck camp (watched by core/ruins)',
  keys:[{key:'sth-culvert-raider',o:{v:40,frame:'bay',wear:'failing'}},{key:'sth-highway-raider',o:{v:41,frame:'leanto',wear:'failing'}},
   {key:'sth-highway-sworn',o:{v:42,frame:'cartshack',wear:'failing'}},{key:'sth-highway-sworn',o:{v:43,frame:'tentshack',wear:'failing'}},
   {key:'sth-solta-raider',o:{v:44,frame:'sackhut',wear:'failing'}}]}
].concat(typeof STHF_DEFS!=='undefined'&&STHF_DEFS.length?[{name:'The fixed pieces of the HQ - the culvert, the court, the cages, the forge, the stores and the cistern, the dry market, the pen, the gate, the hide and the drop cairn',
  keys:STHF_DEFS.map(key=>({key,o:{}}))}]:[]);
