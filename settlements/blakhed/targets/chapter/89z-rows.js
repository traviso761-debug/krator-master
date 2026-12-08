// TARGET: chapter — the Order's chapterhouse at Blakhed (build.py --chapter: dist/blakhed-chapter.html; core/hall
// PLAN-CHAPTERHOUSES.md, HM-18), laid out by kits/iziz-vernacular/src/90-vsheet-scene.js, front (+z) toward the camera: the
// rim priory as it stands, then cut at the ground (the rooms, the drum's seats) and at the upper storey. The whisper cell under
// the battered tower stays shut in every cut. Blakhed's own page (dist/blakhed.html) does not draw it yet: placing the chapter
// on the rim is core/city's step C5. [G data]: plain records.
VERN.interiors=false;
const SHEET={title:'Blakhed — the Order\'s Chapterhouse',build:'blakhed-chapter',ground:'dirt',groundRepeat:150,haze:.0007,gap:10,
 owns:k=>/^bk_hall_chapter$/.test(k),
 panes:['vWinClear','vWinLit'],
 budget:{showcase:{tris:3000000,calls:500}},
 rows:[{family:'The Order of Historians',keys:[{key:'bk_hall_chapter',o:{v:0},label:'Order chapterhouse'},{key:'bk_hall_chapter',o:{v:0,cut:'ground'},label:'Order chapterhouse ground cut'},
  {key:'bk_hall_chapter',o:{v:0,cut:'upper'},label:'Order chapterhouse upper cut'}]}]};
