// TARGET: halls — the Order's chapterhouse at Porta Marr (kits/marr/build.py --target=halls: dist/marr-halls.html; core/hall
// PLAN-CHAPTERHOUSES.md, HM-11b): the chapter as it stands, then the same chapter behind it with the ground storey opened (the
// rooms, the drum's seats), then with the upper storey opened. Front (+z) toward the camera. The whisper cell under the
// torre-mirador stays shut in every cut. [G data]: plain records.
const TITLE='Porta Marr — the Order\'s Chapterhouse';
window.MARR_WALK=false;
VERN.interiors=false;
const MRH_ROWS=[['The chapterhouse',null],['The chapterhouse, the ground storey opened','ground'],['The chapterhouse, the upper storey opened','upper']];
const ROWZ=[],ROWNAME=[],SITES=[];
{const D=VERN.defs.mar_hall_chapter;let z0=0;
 for(const [name,cut] of MRH_ROWS){ROWZ.push(z0);ROWNAME.push(name);
  SITES.push({key:'mar_hall_chapter',x:0,z:z0,ry:0,o:cut?{v:0,cut}:{v:0},row:name,cut,label:'Order chapterhouse'+(cut?' '+cut+' cut':'')});
  z0-=D.d+22;}}
const GROUND_C=ROWZ[ROWZ.length-1]/2;
