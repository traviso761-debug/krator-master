/* ================================================================= XANADU: the eight grand chapels of Qiblai, as records (kits/qiblai/PLAN-GRAND-CHAPELS.md)
   [G data]: plain records; no three.js, no DOM. A grand chapel is the temple record's great tier (88w, XTEMPLE), fixed: one a
   great Order, in the holy city, drawn in its grammar (site 'qiblai': no domes, Tibetan detail, the Order's wash).
     XGRAND[order]            {plan, seed, levels, edits: [[slot, part] | ['style', key, value], ...]}: what fixes it
     XTEMPLE.grand(order, o)  the record: XTEMPLE.temple({tier 'great', site 'qiblai', order, plan, seed, id 'qb_grand_<order>'}),
                              then each edit as a delta by slot id; o.world as the temples'. It keeps every rule (tests/test-temple.js).
     XTEMPLE.grands()         the eight, in spoke order
   The seed is fixed, so a chapel does not change when a menu's weights do: a change to a menu the record still reads (its frame's
   ranges, a slot left to the draw) moves it, and tests/test-temple.js holds each one's plan, crown, showpiece and height.
   The owner, 2026-12-07: the clergy ring, each beside its monastery, its door on the kora; open to pilgrims; "all good" of the
   eight showpieces and their counts. The names (XORDER.grand) are proposed. Each seed was chosen for its proportions: a nave
   that holds what its showpiece counts, a crown under 34 m. */
const XGRAND={
 /* the watchtower: the sanctum under a shaft of five storeys, a lookout gallery under the crown; the keyhole door */
 crimson:{plan:'tower',seed:301,levels:5,edits:[['crown','lantern'],['front','keyhole'],['sh.back','mural'],['nv.walls','wheels'],['sh.light','lampwheel']]},
 /* the Library of the Open Record (the owner, 2026-12-07): the Order's Longsong touches (the parabolic gate, the toron spire, two
    drum halls at the nave's corners); inside a library: shelves down every wall, reading desks, the Record lying open */
 saffron:{plan:'axial',seed:302,edits:[['crown','toron'],['front','pargate'],['flank.L','drum'],['flank.R','drum'],['sh.back','mural'],['sh.light','chandelier'],['nv.walls','hangings']]},
 /* a tower with a lamp room for its crown */
 gold:{plan:'tower',seed:303,levels:4,edits:[['crown','beacon'],['front','portico'],['sh.back','aedicule'],['sh.light','chandelier']]},
 /* low and wide round a court of tea terraces; a light well over the Mother Bush */
 green:{plan:'court',seed:304,edits:[['crown','lantern'],['front','arcade'],['sh.back','mural'],['sh.ceil','lanternwell'],['sh.light','daylight'],['nv.walls','hangings']]},
 /* the Light Wall: the nave's side a wall of coloured glass */
 turquoise:{plan:'axial',seed:305,edits:[['crown','gyaphib2'],['front','portico'],['flank.L',null],['flank.R',null],['sh.back','mural'],['sh.light','rings'],['nv.walls','hangings']]},
 /* long and low behind a lotus tank; cots for seats */
 blue:{plan:'axial',seed:306,edits:[['crown','gyaphib1'],['front','portico'],['sh.back','mural'],['sh.light','lampwheel'],['nv.walls','wheels']]},
 /* a fortress on a lower tier: square bastions, a crenel, the flight up its front */
 violet:{plan:'stacked',seed:307,edits:[['crown','gyaphib2'],['front','keyhole'],['crown.nave','crenel'],['sh.back','hanging'],['sh.light','rings']]},
 /* white round a court with a spring */
 white:{plan:'court',seed:308,edits:[['crown','gyaphib1'],['front','portico'],['sh.back','aedicule'],['sh.light','lampwheel'],['nv.walls','hangings']]}
};
(function(X,XO){
 'use strict';
 X.grand=function(order,o){o=o||{};const G=XGRAND[order],O=XO.get(order);if(!G||!O)throw new Error('XTEMPLE.grand: no grand chapel for '+order);
  let T=X.temple({tier:'great',site:'qiblai',order,plan:G.plan,levels:G.levels,seed:G.seed,id:o.id==null?'qb_grand_'+order:o.id,world:o.world});
  for(const e of G.edits)T=e[0]==='style'?X.edit(T,{style:e[1],value:e[2]}):X.edit(T,{slot:e[0],part:e[1]});
  return T;};
 X.grands=()=>XO.keys.map(k=>X.grand(k));
})(typeof XTEMPLE!=='undefined'?XTEMPLE:require('./88wb-xt-temple-hall.js'),typeof XORDER!=='undefined'?XORDER:require('./88v-xt-orders.js'));
if(typeof module!=='undefined')module.exports=XGRAND;
