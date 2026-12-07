/* ================================================================= XANADU: the History Monks' own houses, as records (the owner, 2026-12-07)
   [G data]: plain records; no three.js, no DOM. "Build a new Grand Library building for the order at Longsong and a combination
   temple and field chapterhouse for Singing Gjar." Both are the temple record's great tier (88w, XTEMPLE) in the Order's own
   grammar (site 'order': LORE.md 6.15, Longsong "in the Xanadu style with the chapterhouses' own forms": battered whitewashed
   walls on a granite plinth, the parabolic gate between banded pylons, drum halls, the toron spire, a blue tile cone, the
   Order's blue), fixed as Qiblai's grand chapels are (88wc): a seed and a few edits.
     XHOUSE[key]            {id, name, place, plan, seed, levels, edits, rooms: what each mass is for}
     XTEMPLE.orderHouse(key, o)  the record (XTEMPLE.house is the engine's own); o.id, o.world as the temples'. It keeps every rule (tests/test-temple.js)
     XTEMPLE.orderHouses()  both, the library first
     XTEMPLE.orderRooms(T, key)  the programme as rows {room, use, mass}: what the building is, beyond a temple
   The Grand Library of Longsong (key 'library'): a tower of five storeys of stacks over the room of the Open Record, under a blue
     tile cone; a reading hall for a nave, galleried: shelves down both walls on two levels (style.stacks 2), a walk on brackets
     reached by a flight at each wall, a book of lore at every shelf on both (88wab, XLORE), reading desks for seats, electric
     lamps (the Order has them). It replaces the White Palace's library (the owner, 2026-12-07); settlements/longsong's plan does
     not hold it yet, and where on the grounds it stands is still the owner's to say.
   The Singing Gjár's temple and field chapterhouse (key 'gjar'; openworld/oidong-highrift: the Order's house, 350): the Order
     "keep watch on its singing crystal fissures" (LORE.md 6.15). A court house: the gate hall, a court between two ranges, the
     temple at its head, a lookout lantern over the sanctum. In the nave's east wall eight listening horns, one trained on each
     of the gjár's eight fissures (biomes/highrift/PLAN.md, station 5), a watch desk and its log before each. The ranges are the
     chapterhouse: the chapter room and field archive, the watch's cells and refectory; the gate hall the porter's and the
     field office. The horns, the count of eight and the rooms' uses are proposed. */
const XHOUSE={
 library:{id:'ls_grand_library',name:'the Grand Library of Longsong',place:'Longsong',plan:'tower',seed:427,levels:5,
  edits:[['crown','conical'],['front','pargate'],['flank.L','drum'],['flank.R','drum'],['sanctum.band','kemar'],['nave.band','kemar'],['sh.back','mural'],
   ['sh.light','chandelier'],['nv.light','lampwheel'],['style','stacks',2]],
  rooms:[['the reading hall','the nave: desks, a gallery of shelves on two levels','nave'],['the room of the Open Record','the sanctum: the Record open on its lectern, shelves down both walls','sanctum'],
   ['the stacks','five storeys over the sanctum, by the stair','sanctum'],['the binders\' room','repair and copying','side.b'],['the porter','the gate between its pylons','porch']]},
 gjar:{id:'gj_chapterhouse',name:'the Singing Gjár\'s temple and field chapterhouse',place:'the Singing Gjár',plan:'court',seed:445,
  edits:[['crown','lantern'],['front','pargate'],['flank.L','drum'],['flank.R','drum'],['sanctum.band','kemar'],['sh.back','mural'],['show','horns'],['nv.seats','cushions'],
   ['sh.light','lampwheel'],['nv.light','lamps'],['nv.walls','hangings']],
  rooms:[['the temple','the nave and the sanctum, the Record sealed on its throne','nave'],['the watch','eight listening horns in the nave\'s east wall, a desk and its log at each','nave'],
   ['the lookout','the lantern over the sanctum','sanctum'],['the chapter room and the field archive','the west range','side.b'],['the watch\'s cells and the refectory','the east range','side.a'],
   ['the gate hall','the porter, the stores, the field office','porch']]}
};
(function(X){
 'use strict';
 X.orderHouse=function(key,o){o=o||{};const G=XHOUSE[key];if(!G)throw new Error('XTEMPLE.orderHouse: no house '+key);
  let T=X.temple({tier:'great',site:'order',order:'saffron',plan:G.plan,levels:G.levels,seed:G.seed,id:o.id==null?G.id:o.id,world:o.world});
  for(const e of G.edits)T=e[0]==='style'?X.edit(T,{style:e[1],value:e[2]}):X.edit(T,{slot:e[0],part:e[1]});
  return T;};
 X.orderHouses=()=>Object.keys(XHOUSE).map(k=>X.orderHouse(k));
 X.orderRooms=function(T,key){const G=XHOUSE[key],have={};for(const m of T.frame.masses)have[m.id]=1;
  return G.rooms.map(r=>({room:r[0],use:r[1],mass:r[2],stands:!!have[r[2]]}));};
})(typeof XTEMPLE!=='undefined'?XTEMPLE:require('./88wb-xt-temple-hall.js'));
if(typeof module!=='undefined')module.exports=XHOUSE;
