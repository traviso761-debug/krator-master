// TARGET: north-shore — North Shore, a fishing village of Grēt-Āil (settlements/azure-dream/PLAN.md section 8): the north-east coast, facing the open lake toward Old Thalaba and Phēr. The page
// is Xanadu's, as the isle's is: window.CITY skips the kit sheet's showcase; no sheet rows; the village places itself through
// core/hamlet (src/89zac-ad-village.js). TITLE is read by build.py for the page <title>.
window.CITY=true;window.CITY_BUILD='azure-dream-village-north-shore';   /* the page's name in core/host and core/tags */
const TITLE='Grēt-Āil — Nōr-Shōr (North Shore)';
XA.families=()=>[];
const XA_EXTRA=[];
const SITES=[];
// the site (src/89zaa-ad-ground.js): the page's origin the village point, scale-model px 851.48, 1499.2 (probed on the 1:1
// shore of the current model's isle, 2026-12-01: dry and gentle 120 m round, +19 m, the water 130 m north-north-east; 849.7,
// 1501.3 on the 11-16 cut); the near ground 1.6 km square; the village's people (PLAN.md section 3)
const AD_SITE={id:'north-shore',PX:[851.48,1499.2],BOX:[-800,-800,800,800],bio:{origin:[[0,0],[200,0],[-200,0],[0,200],[0,-200]],center:[0,0],R:1135},
 village:{id:'lk.great-isle-north',name:'Nōr-Shōr',pop:200}};