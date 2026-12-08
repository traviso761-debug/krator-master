/* ================================================================= XANADU: the modular houses on a town's lots (PLAN-MODULAR-CITIES.md section 3, MC0)
   [G data]. What every Xanadu town shares between its lots and the modular houses (88p-88r); the town's own code keeps its lot
   seeds (the owner, 2026-12-07: core/city is not changed), this file only turns a lot into a house to draw.
     XMODCITY.lotSeed(world, lotId)          the lot's seed: KRAND.hash(world, the lot id's hash, 'mod'), the same build after build
     XMODCITY.lotPick(lot, o)                {modular, key, v, seed, opts, lot} for a house lot, or null for a lot that takes no house
       lot: {id, cls}  cls 'poor' | 'middle' | 'rich' (a house lot); any other class (civic, works, landmark, market) gets null
       o:   world, fixedShare (0.25: the owner, 2026-12-07), fixed ({key: factor} over the distinct weights), avail (the keys the
            page has: VERN.defs or a list), menu (N: the lot takes menu entry v in 0..N-1, the def's own seed for v, so the page
            and Godot draw one house; none: the lot's own seed), mix (a district's {frame, part} factors), trade, small, frame
       the fixed share draws a fixed house def (weighted to the ones least like a modular house: DISTINCT), the rest the
       wealth's modular def with opts for VERN.place (v, seed, id, world, mix, trade, small, frame)
     XMODCITY.dims(key, o)                   the lot box a modular key takes ({w, d, h}; the small poor lot 10 x 10)
     XMODCITY.houseId(simId, lotId)          '<town sim_id>/<lot id>' (room ids are '<house id>/<room id>': the sim keys on them)
     XMODCITY.house(pick)                    the record a modular pick draws (XMOD.house), for the sim and the tests
     XMODCITY.check(lot, pick)               what is wrong with a pick on a lot (a modular key on a lot that takes no house, a yard
                                             with no trade, a key the page lacks): [] when nothing is
     XMODCITY.DISTINCT                       the fixed defs by wealth with their weights
   The distinct weights are a hand table (section 3, item 3): high (3) for the defs no modular frame imitates (the Andean
   houses and their cholet paint, the Turkish timber houses, the Palopo twins, the haveli and the hand-composed rich houses),
   plain (1) for the plain blocks, low (0.5) for what a modular frame does imitate (xa_mid_d's roof court and rabsel, the
   wind-catcher twins: the modular houses take the badgir top). */
const XMODCITY=(function(){
 'use strict';
 const K=()=>typeof KRAND!=='undefined'?KRAND:globalThis.KRAND;
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('../../../core/modhouse/10-core-modhouse.js');
 const XM=()=>typeof XMOD!=='undefined'?XMOD:require('./88p-xa-mod-record.js');
 const WEALTHS=['poor','middle','rich'],HI=3,PLAIN=1,LO=.5;
 const DIMS={xa_mod_poor:{w:12,d:12,h:9},xa_mod_middle:{w:16,d:16,h:13},xa_mod_rich:{w:22,d:22,h:17}},SMALL={w:10,d:10,h:9};
 /* the seed base of each def's menu (88r xmodBuild: KMODHOUSE.seedFor(35201, wealth index, v)) */
 const MENU_BASE=35201;
 const pal=(L,w)=>L.map(k=>[k+'_palopo',w]),bad=L=>L.map(k=>[k+'_badgir',LO]);
 const DISTINCT={
  poor:[['xa_andean_poor',HI],['xa_poor_a',PLAIN],['xa_poor_b',PLAIN],['xa_poor_c',PLAIN],['xa_poor_d',PLAIN]]
   .concat(pal(['xa_poor_a','xa_poor_b','xa_poor_c'],HI),bad(['xa_poor_b'])),
  middle:[['xa_andean_mid',HI],['xa_house_turk_a',HI],['xa_mid_a',PLAIN],['xa_mid_b',PLAIN],['xa_mid_c',PLAIN],['xa_mid_d',LO]]
   .concat(pal(['xa_mid_a','xa_mid_b','xa_mid_c','xa_house_turk_a'],HI),bad(['xa_mid_a','xa_mid_b','xa_house_turk_a'])),
  rich:[['xa_andean_rich',HI],['xa_house_turk_b',HI],['xa_rich_a',HI],['xa_rich_b',HI],['xa_rich_c',HI],['xa_rich_d',HI]]
   .concat(pal(['xa_rich_a','xa_rich_b','xa_rich_c','xa_house_turk_b'],HI),bad(['xa_rich_a','xa_rich_c','xa_house_turk_b']))};
 /* a string id's hash (FNV-1a over its UTF-16 units: core/rand's child does the same with a seed) */
 function idHash(id){if(typeof id==='number')return id>>>0;let h=0x811C9DC5;const s=String(id);for(let i=0;i<s.length;i++){h^=s.charCodeAt(i);h=Math.imul(h,0x01000193);}return h>>>0;}
 function lotSeed(world,lotId){return K().hash(world|0,idHash(lotId),0x6D6F64)>>>0;}
 const has=(avail,k)=>!avail?true:Array.isArray(avail)?avail.indexOf(k)>=0:!!avail[k];
 function fixedMenu(wealth,o){const f=o.fixed||{};
  return DISTINCT[wealth].filter(e=>has(o.avail,e[0])).map(e=>[e[0],e[1]*(f[e[0]]!=null?f[e[0]]:1)]).filter(e=>e[1]>0);}
 function lotPick(lot,o){o=o||{};const wealth=lot.cls;if(WEALTHS.indexOf(wealth)<0)return null;
  const world=o.world|0,seed=lotSeed(world,lot.id),share=o.fixedShare==null?.25:o.fixedShare;
  if(KMH.u(seed,'fixed',0)<share){const L=fixedMenu(wealth,o);
   if(L.length){const key=KMH.pickW(seed,'fixedKey',L);return{modular:false,key,v:Math.floor(KMH.u(seed,'fixedV',0)*8),seed,opts:null,lot};}}
  const key='xa_mod_'+wealth,wi=WEALTHS.indexOf(wealth);let v=null,s=seed;
  if(o.menu){v=Math.floor(KMH.u(seed,'menu',0)*o.menu);s=KMH.seedFor(MENU_BASE,wi,v);}
  const opts={v:v==null?0:v,id:o.simId!=null?houseId(o.simId,lot.id):String(lot.id),world};
  if(v==null)opts.seed=s;
  for(const k of['mix','trade','frame'])if(o[k]!=null)opts[k]=o[k];
  if(o.small&&wealth==='poor')opts.small=true;
  return{modular:true,key,v,seed:s,opts,lot};}
 function dims(key,o){const D=DIMS[key];if(!D)return null;return o&&o.small&&key==='xa_mod_poor'?Object.assign({},SMALL):Object.assign({},D);}
 function houseId(simId,lotId){return String(simId)+'/'+String(lotId);}
 function house(p){if(!p||!p.modular)return null;const O=p.opts;
  return XM().house({wealth:p.key.slice(7),seed:p.seed,id:O.id,world:O.world,mix:O.mix,trade:O.trade,small:O.small,frame:O.frame});}
 function check(lot,p,avail){const bad=[];if(!p)return bad;
  if(WEALTHS.indexOf(lot.cls)<0)bad.push(lot.id+': a '+lot.cls+' lot takes no house ('+p.key+')');
  if(p.modular&&!DIMS[p.key])bad.push(lot.id+': no modular def '+p.key);
  if(!has(avail,p.key))bad.push(lot.id+': the page has no '+p.key);
  if(p.modular){const H=house(p);if(H){for(const s of Object.keys(H.slots))if(s.startsWith('yard.')&&!H.frame.trade){bad.push(lot.id+': a yard with no trade');break;}
   for(const v of XM().validate(H))bad.push(lot.id+': '+v);}}
  return bad;}
 return{lotSeed,lotPick,dims,houseId,house,check,fixedMenu,DISTINCT,DIMS,SMALL,MENU_BASE,idHash};
})();
if(typeof module!=='undefined')module.exports=XMODCITY;
