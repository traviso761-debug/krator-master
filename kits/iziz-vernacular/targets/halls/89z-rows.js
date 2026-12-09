// TARGET: halls — the Iziz Vernacular's guild halls and mercenary halls (build.py --halls: dist/iziz-vernacular-halls.html;
// step H3 of core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md), laid out by src/90-vsheet-scene.js, front (+z) toward the
// camera. A row a guild of Iziz's on record: its lodge, its hall and its great hall as they stand, then the hall cut at the
// ground and at the upper storey, each room holding what its programme counts (core/hall, KHALL). Then the mercenaries who
// muster at Iziz, and the two halls in Ancient shells: the Watch (the hiring bourse, and the Watch's own company hall, in the
// police station) and the Reliquary (the Salvagers' hall in the laboratory), each solid and cut a floor at a time. The bodies
// are solid; a cut shows the rooms. [G data]: plain records.
VERN.interiors=false;
const IZH_ROW=(trade,label)=>({family:label,keys:[{key:'vern_hall_lodge',o:{kind:'guild',trade,rank:'lodge',v:1},label:label+' lodge'},
 {key:'vern_hall_town',o:{kind:'guild',trade,rank:'hall',v:1},label:label+' hall'},{key:'vern_hall_great',o:{kind:'guild',trade,rank:'great',v:1},label:label+' great hall'},
 {key:'vern_hall_town',o:{kind:'guild',trade,rank:'hall',v:1,cut:'ground'},label:label+' hall ground cut'},{key:'vern_hall_town',o:{kind:'guild',trade,rank:'hall',v:1,cut:'upper'},label:label+' hall upper cut'}]});
const SHEET={title:'Iziz Vernacular — Guild and Mercenary Halls, and the Order\'s Chapterhouse',build:'iziz-vernacular-halls',ground:'dirt',groundRepeat:150,haze:.00045,gap:6,
 owns:k=>/^vern_hall_/.test(k),
 panes:['vWinClear','vWinLit'],
 budget:{showcase:{tris:3000000,calls:500}},
 rows:[IZH_ROW('farmers','Farmers'),IZH_ROW('forgemasters','Forgemasters'),IZH_ROW('beasthunters','Beast Hunters'),
  {family:'Mercenaries of Iziz',keys:[{key:'vern_hall_company',o:{kind:'company',tradition:'MC-07',rank:'lodge',v:1},label:'Sky-lance lodge'},
   {key:'vern_hall_company',o:{kind:'company',tradition:'MC-07',rank:'hall',v:1},label:'Sky-lance company hall'},{key:'vern_hall_company',o:{kind:'company',tradition:'MC-04',rank:'hall',v:1},label:'Gaesatai company hall'},
   {key:'vern_hall_company',o:{kind:'company',tradition:'MC-07',rank:'hall',v:1,cut:'ground'},label:'Sky-lance company hall ground cut'},
   {key:'vern_hall_company',o:{kind:'company',tradition:'MC-07',rank:'hall',v:1,cut:'upper'},label:'Sky-lance company hall upper cut'}]},
  {family:'The Watch',keys:[{key:'vern_hall_watch',o:{kind:'bourse'},label:'Watch bourse'},{key:'vern_hall_watch',o:{kind:'bourse',cut:'ground'},label:'Watch bourse ground cut'},
   {key:'vern_hall_watch',o:{kind:'bourse',cut:'upper'},label:'Watch bourse upper cut'},{key:'vern_hall_watch',o:{kind:'company',v:1},label:'Watch company hall'},
   {key:'vern_hall_watch',o:{kind:'company',v:1,cut:'ground'},label:'Watch company hall ground cut'},{key:'vern_hall_watch',o:{kind:'company',v:1,cut:'upper'},label:'Watch company hall upper cut'}]},
  {family:'The Order of Historians',keys:[{key:'vern_hall_chapter',o:{v:0},label:'Order chapterhouse'},{key:'vern_hall_chapter',o:{v:0,cut:'ground'},label:'Order chapterhouse ground cut'},
   {key:'vern_hall_chapter',o:{v:0,cut:'upper'},label:'Order chapterhouse upper cut'}]},
  {family:'The Reliquary',keys:[{key:'vern_hall_reliquary',o:{v:1},label:'Reliquary'},{key:'vern_hall_reliquary',o:{v:1,cut:'ground'},label:'Reliquary ground cut'},
   {key:'vern_hall_reliquary',o:{v:1,cut:'upper'},label:'Reliquary first floor cut'},{key:'vern_hall_reliquary',o:{v:1,cut:'top'},label:'Reliquary second floor cut'}]}]};
