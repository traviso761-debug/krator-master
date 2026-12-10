// TARGET: chapter — the Order's chapterhouse at Verge (build.py --chapter: dist/verge-chapter.html; core/hall
// PLAN-CHAPTERHOUSES.md, HM-09), laid out by kits/iziz-vernacular/src/90-vsheet-scene.js, front (+z) toward the camera: the
// chapter as it stands on its lower terrace under the scarp, then cut at the ground (the rooms, the drum's seats) and at the
// upper storey. The whisper cell under the Sankore spire stays shut in every cut. Verge's own page (dist/verge.html) does not
// draw it yet: placing the chapter in Lower Verge is core/city's step C5. [G data]: plain records.
VERN.interiors=false;
const VGCH_TERRACE=3;   /* the lower terrace, metres above the street */
const SHEET={title:'Verge — the Order\'s Chapterhouse',build:'verge-chapter',ground:'dirt',groundRepeat:150,haze:.00055,gap:10,
 owns:k=>/^vg_hall_chapter$/.test(k),
 panes:['vWinClear','vWinLit'],
 budget:{showcase:{tris:3000000,calls:500}},
 rows:[{family:'The Order of Historians',keys:[{key:'vg_hall_chapter',o:{v:0,y:VGCH_TERRACE,terrace:VGCH_TERRACE},label:'Order chapterhouse'},
  {key:'vg_hall_chapter',o:{v:0,y:VGCH_TERRACE,terrace:VGCH_TERRACE,cut:'ground'},label:'Order chapterhouse ground cut'},
  {key:'vg_hall_chapter',o:{v:0,y:VGCH_TERRACE,terrace:VGCH_TERRACE,cut:'upper'},label:'Order chapterhouse upper cut'}]}]};
