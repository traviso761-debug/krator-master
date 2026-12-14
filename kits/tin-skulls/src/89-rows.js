// ================================================================= THE SHEET: the kit's rows (front +z toward the camera)
// The shanties by site (the wreck, a Catch rim sub-camp, an SE basin sub-camp), unit to prime, one frame each; the shattered; the
// band's pieces; then the Launch wreck: the HQ segment, a torn terrace, the crumpled top of the body, the engine block, the gouge.
const TITLE=KIT.title;
const tsV=(key,frames,o)=>frames.map((frame,v)=>({key,o:Object.assign({v,frame},o||{})}));
const FAMILIES=[
 {name:'At the wreck, shanties of hull panel, silt block and hide, unit to prime',
  keys:[].concat(tsV('ts-wreck-unit',['lean','ribtent','wingshade']),tsV('ts-wreck-senior',['dugout','panel','lean']),tsV('ts-wreck-prime',['panel','dugout']))},
 {name:'The Catch rim sub-camps, shanties without the wing slabs',
  keys:[].concat(tsV('ts-rim-unit',['ribtent','lean']),tsV('ts-rim-senior',['dugout','panel']),tsV('ts-rim-prime',['panel','dugout']))},
 {name:'The SE basin sub-camp, loess and hide, no hull',
  keys:[].concat(tsV('ts-basin-unit',['ribtent','dugout']),tsV('ts-basin-senior',['panel','dugout']),tsV('ts-basin-prime',['panel','dugout']))},
 {name:'Shattered shanties, cleared by the band',
  keys:[].concat(tsV('ts-wreck-unit',['lean','dugout','ribtent'],{state:'shattered'}),tsV('ts-rim-senior',['panel'],{state:'shattered'}),
   tsV('ts-basin-unit',['dugout'],{state:'shattered'}))},
 {name:'The bands pieces, gate, cistern, plate shop, chapel, mast, cages, post, picket, sand bed',keys:TSF_DEFS.map(key=>({key,o:{}}))},
 {name:'The HQ segment of the Launch wreck',keys:[{key:'tsw-segment',o:{}}]},
 {name:'The wreck trail, a terrace the air tore off, the crumpled top of the body',keys:[{key:'tsw-terrace',o:{}},{key:'tsw-crumple',o:{}}]},
 {name:'A hull panel come down as a vault, households in its shade',keys:[{key:'tsw-overhang',o:{}}]},
 {name:'The gouge and its spring, the nose driven in with the bridge',keys:[{key:'tsw-crater',o:{}}]},
 {name:'The engine block at the far end, the skirt and bells upended',keys:[{key:'tsw-engines',o:{}}]}
];
