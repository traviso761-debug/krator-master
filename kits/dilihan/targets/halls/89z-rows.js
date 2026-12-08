// TARGET: halls — the Order's chapterhouse at Dilihan (build.py --halls: dist/dilihan-halls.html; core/hall
// PLAN-CHAPTERHOUSES.md, HM-13b), laid out by kits/iziz-vernacular/src/90-vsheet-scene.js, front (+z) toward the camera:
// the chapter as it stands, then cut at the ground (the rooms, the drum's seats) and at the upper storey. The whisper cell
// under the malqaf stays shut in every cut. [G data]: plain records.
VERN.interiors=false;
const SHEET={title:'Dilihan — the Order\'s Chapterhouse',build:'dilihan-halls',ground:'dirt',groundRepeat:150,haze:.00055,gap:8,
 owns:k=>/^dil_hall_chapter$/.test(k),
 panes:['vWinClear','vWinLit'],
 budget:{showcase:{tris:3000000,calls:500}},
 rows:[{family:'The Order of Historians',keys:[{key:'dil_hall_chapter',o:{v:0},label:'Order chapterhouse'},{key:'dil_hall_chapter',o:{v:0,cut:'ground'},label:'Order chapterhouse ground cut'},
  {key:'dil_hall_chapter',o:{v:0,cut:'upper'},label:'Order chapterhouse upper cut'}]}]};
