// TARGET: east-end — East End, a fishing village of Grēt-Āil (settlements/azure-dream/PLAN.md section 8): the isle's east tip, as the plan has it (on the 11-16 cut the east end was steep and East End stood on the south shore 5.4 km east of the cove; on the current model's isle the tip has a gentle apron). The page
// is Xanadu's, as the isle's is: window.CITY skips the kit sheet's showcase; no sheet rows; the village places itself through
// core/hamlet (src/89zac-ad-village.js). TITLE is read by build.py for the page <title>.
window.CITY=true;window.CITY_BUILD='azure-dream-village-east-end';   /* the page's name in core/host and core/tags */
const TITLE='Grēt-Āil — Īst-Ēn (East End)';
XA.families=()=>[];
const XA_EXTRA=[];
const SITES=[];
// the site (src/89zaa-ad-ground.js): the page's origin the village point, scale-model px 856.16, 1501.75 (probed on the 1:1
// shore of the current model's isle, 2026-12-01: dry and gentle 120 m round, +45 m, the water 300 m north-east; 851.5, 1508.8 on
// the 11-16 cut); the near ground 1.6 km square; the village's people (PLAN.md section 3)
const AD_SITE={id:'east-end',PX:[856.16,1501.75],BOX:[-800,-800,800,800],bio:{origin:[[0,0],[200,0],[-200,0],[0,200],[0,-200]],center:[0,0],R:1135},
 village:{id:'lk.great-isle-east',name:'Īst-Ēn',pop:150,herds:true}};   /* herds: the Order's meadows (PLAN.md section 8) */
