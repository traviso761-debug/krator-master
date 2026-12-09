// TARGET: atitlan - the lake towns' stone houses (build.py --atitlan: dist/xanadu-atitlan.html; kits/xanadu/ATITLAN.md), laid out by
// kits/iziz-vernacular/src/90-vsheet-scene.js, front (+z) toward the camera. A row a wealth as the seed menu draws it, then the
// same wealth in each frame (row houses, end houses, stepped, free), then the slope: two rows of lots wall to wall up a hillside.
// the interiors ON (2026-12-09): hollow storeys round the record's planned rooms, furnished (94a); ?interiors=0 draws the solid houses
VERN.interiors=typeof KratorInteriors!=='undefined'&&typeof vnBody==='function'&&!/[?&]interiors=0/.test(location.search);
const XAT_KEYS=(key,lbl,o,n,v0)=>{const out=[];for(let i=0;i<n;i++){const v=(v0||0)+i;out.push({key,o:Object.assign({v},o||{}),label:lbl+' '+v});}return out;};
const SHEET={title:'Xanadu - Atitlan stone houses',build:'xanadu-atitlan',ground:'xMeadow',groundRepeat:400,haze:.00042,exposure:1.05,gap:3,
 owns:k=>/^xa_atl_(poor|middle|rich|street|hill|wall)$/.test(k),
 panes:['vWinClear','vWinLit','xStainedB','xFrostedB','xGlass'],
 budget:{showcase:{tris:3000000,calls:500}},
 rows:[{family:'Atitlan poor',keys:XAT_KEYS('xa_atl_poor','Poor',null,8)},
  {family:'Atitlan poor in a row',keys:XAT_KEYS('xa_atl_poor','Poor row',{frame:'row'},5).concat(XAT_KEYS('xa_atl_poor','Poor end',{frame:'end'},2))},
  {family:'Atitlan middle',keys:XAT_KEYS('xa_atl_middle','Middle',null,8)},
  {family:'Atitlan middle frames',keys:XAT_KEYS('xa_atl_middle','Middle row',{frame:'row'},3).concat(XAT_KEYS('xa_atl_middle','Middle step',{frame:'step'},3),XAT_KEYS('xa_atl_middle','Middle free',{frame:'free'},2))},
  {family:'Atitlan rich',keys:XAT_KEYS('xa_atl_rich','Rich',null,6)},
  /* the painted panels beside the door (the kit's bird and deer): the menu's seeds that draw them */
  {family:'Atitlan panels',keys:XAT_KEYS('xa_atl_middle','Middle',null,1,12).concat(XAT_KEYS('xa_atl_middle','Middle',null,1,20),XAT_KEYS('xa_atl_rich','Rich',null,1,10),XAT_KEYS('xa_atl_rich','Rich',null,1,18))},
  /* the painted walls of the owner's second round (Palopo's harlequin and hexes, Santa Marta's rays, Raquira's beads, Guatape's zocalo)
     and Santa Catarina Palopo's huipil walls: the menu's seeds that draw them */
  {family:'Atitlan murals',keys:[11,15,23,64,89,102,110,155,189].map(v=>({key:'xa_atl_middle',o:{v},label:'Middle '+v}))},
  /* the hillside (sphere 02's brief): the slope forms stood on a 35 degree slope, and the retaining walls */
  {family:'Atitlan hillside',keys:[{key:'xa_atl_hill',o:{v:0},label:'Hill 0'},{key:'xa_atl_hill',o:{v:1},label:'Hill 1'}]},
  {family:'Atitlan retaining walls',keys:['rubble','render'].map(fin=>[[4,1],[4,2],[8,3],[4,4]].map(([len,hgt])=>({key:'xa_atl_wall',o:{len,hgt,fin},label:fin+' '+len+' x '+hgt}))).flat()},
  {family:'Atitlan rich frames',keys:XAT_KEYS('xa_atl_rich','Rich step',{frame:'step'},3).concat(XAT_KEYS('xa_atl_rich','Rich end',{frame:'end'},3))},
  {family:'Atitlan slope',keys:[{key:'xa_atl_street',o:{v:0},label:'Slope 0'},{key:'xa_atl_street',o:{v:1},label:'Slope 1'}]}]};
