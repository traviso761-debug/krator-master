// TARGET: bandits - the Black Ninth's camp kit (build.py --bandits: dist/xanadu-bandits.html; kits/xanadu/PLAN-BANDITS.md), laid out by
// kits/iziz-vernacular/src/90-vsheet-scene.js, front (+z) toward the camera. A row a standing as its menu draws it, then each frame,
// then the stage axis (foothold, established, surge, shattered) on the same seeds, then the Tower of the Ninth Spoke (the HQ's centre:
// the modular temples' tower plan, a kit-local ninth Order; extra/88zgt).
// the interiors ON (XB4, 2026-12-14): every standing house drawn hollow round its record's rooms (88zg), furnished (94b); ?interiors=0 draws them solid
VERN.interiors=typeof KratorInteriors!=='undefined'&&typeof vnBody==='function'&&!/[?&]interiors=0/.test(location.search);
const XB_KEYS=(key,lbl,o,n,v0)=>{const out=[];for(let i=0;i<n;i++){const v=(v0||0)+i;out.push({key,o:Object.assign({v},o||{}),label:lbl+' '+v});}return out;};
const XB_STAGE=(key,lbl,o,v)=>['foothold','established','surge','shattered'].map(st=>({key,o:Object.assign({v,stage:st},o||{}),label:lbl+' '+st}));
const SHEET={title:'Xanadu - the Black Ninth camp kit',build:'xanadu-bandits',ground:'xMeadow',groundRepeat:400,haze:.00042,exposure:1.05,gap:3,
 owns:k=>/^xa_xb_(raider|sworn|ninth|tower|hq|monastery|dojo|range|stores|forge|kitchen|stables)$/.test(k)||/^xb_/.test(k),
 panes:['vWinClear','vWinLit','xStainedB','xFrostedB','xGlass'],
 budget:{showcase:{tris:3000000,calls:600}},
 rows:[{family:'Raider houses',keys:XB_KEYS('xa_xb_raider','Raider',null,6)},
  {family:'Raider frames',keys:XB_KEYS('xa_xb_raider','Raider tent',{frame:'windbreak'},2).concat(XB_KEYS('xa_xb_raider','Raider hut',{frame:'hut'},2),XB_KEYS('xa_xb_raider','Raider caves',{frame:'caves'},2))},
  {family:'Sworn houses',keys:XB_KEYS('xa_xb_sworn','Sworn',null,6)},
  {family:'Sworn frames',keys:XB_KEYS('xa_xb_sworn','Sworn house',{frame:'house'},2).concat(XB_KEYS('xa_xb_sworn','Sworn hut',{frame:'hut'},1),XB_KEYS('xa_xb_sworn','Sworn caves',{frame:'caves'},2),XB_KEYS('xa_xb_sworn','Sworn tent',{frame:'windbreak'},1))},
  {family:'The keeps',keys:XB_KEYS('xa_xb_ninth','Keep',null,4)},
  {family:'Stages of a raider tent',keys:XB_STAGE('xa_xb_raider','Tent',{frame:'windbreak'},1)},
  {family:'Stages of a sworn house',keys:XB_STAGE('xa_xb_sworn','House',{frame:'house'},0)},
  {family:'Stages of the keep',keys:XB_STAGE('xa_xb_ninth','Keep',null,0)},
  {family:'The Tower of the Ninth Spoke',keys:XB_KEYS('xa_xb_tower','Tower',null,3)},
  {family:'The camp pieces',keys:['xb_gate','xb_mgate','xb_wheelhouse','xb_cages','xb_forge','xb_corral','xb_lhato','xb_bazaar'].map(k=>({key:k,o:{v:0},label:k.slice(3)}))},
  {family:'The ronin and ninja pieces',keys:['xb_cistern','xb_tally','xb_court','xb_ropes','xb_hidden','xb_smoke'].map(k=>({key:k,o:{v:0},label:k.slice(3)}))},
  {family:'The dojo and the ronin\'s range',keys:[{key:'xa_xb_dojo',o:{v:0},label:'The dojo'},{key:'xa_xb_range',o:{v:0,n:8},label:'The range'}]},
  {family:'The monastery\'s works',keys:[{key:'xa_xb_stores',o:{v:0},label:'The storehouses'},{key:'xa_xb_forge',o:{v:0},label:'The forge'},
   {key:'xa_xb_kitchen',o:{v:0},label:'The kitchen'},{key:'xa_xb_stables',o:{v:0},label:'The stables'}]},
  {family:'The monastery of the Ninth Spoke',keys:[{key:'xa_xb_monastery',o:{v:0},label:'The monastery'}]},
  {family:'The Hold in the Dry Hollow',keys:[{key:'xa_xb_hq',o:{v:1},label:'The Hold'}]}]};
