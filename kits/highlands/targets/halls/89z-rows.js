// TARGET: halls — the Iron Republic's guild halls and mercenary halls (build.py --halls: dist/highlands-halls.html; step H3
// of core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md), laid out by kits/iziz-vernacular/src/90-vsheet-scene.js, front (+z)
// toward the camera. A row a guild of the Republic's on record: its lodge, its hall and its great hall as they stand, then
// the hall cut at the ground and at the upper storey, each room holding what its programme counts (core/hall, KHALL). Then
// the Frikompanier and the free giants who lodge at Roketstad, and the kontor's hiring bourse. The bodies are solid; a cut
// shows the rooms. [G data]: plain records.
VERN.interiors=false;
const RPH_ROW=(trade,label)=>({family:label,keys:[{key:'hl_rep_hall_lodge',o:{kind:'guild',trade,rank:'lodge',v:1},label:label+' lodge'},
 {key:'hl_rep_hall_town',o:{kind:'guild',trade,rank:'hall',v:1},label:label+' hall'},{key:'hl_rep_hall_great',o:{kind:'guild',trade,rank:'great',v:1},label:label+' great hall'},
 {key:'hl_rep_hall_town',o:{kind:'guild',trade,rank:'hall',v:1,cut:'ground'},label:label+' hall ground cut'},{key:'hl_rep_hall_town',o:{kind:'guild',trade,rank:'hall',v:1,cut:'upper'},label:label+' hall upper cut'}]});
const SHEET={title:'The Iron Republic — Guild and Mercenary Halls',build:'highlands-halls',ground:'meadow',groundRepeat:400,haze:.00045,gap:6,
 owns:k=>/^hl_rep_hall_(lodge|town|great|company|bourse|chapter)$/.test(k),branches:{republican:'Republican'},
 panes:['vWinClear','vWinLit','hStainedB','hFrostedB','hKeelGlass','hArchGlass'],
 budget:{showcase:{tris:3000000,calls:500}},
 rows:[RPH_ROW('smiths','Smiths'),RPH_ROW('alchemists','Alchemists'),RPH_ROW('mechanics','Mechanics'),RPH_ROW('astronomers','Astronomers'),RPH_ROW('rocketeers','Rocketeers'),RPH_ROW('farmers','Farmers'),
  {family:'Frikompanier of Roketstad',keys:[{key:'hl_rep_hall_company',o:{kind:'company',tradition:'MC-01',rank:'lodge',v:1},label:'Frikompani lodge'},
   {key:'hl_rep_hall_company',o:{kind:'company',tradition:'MC-01',rank:'hall',v:1},label:'Frikompani hall'},{key:'hl_rep_hall_company',o:{kind:'company',tradition:'MC-05',rank:'hall',v:1},label:'Free giants oath-band hall'},
   {key:'hl_rep_hall_company',o:{kind:'company',tradition:'MC-01',rank:'hall',v:1,cut:'ground'},label:'Frikompani hall ground cut'},
   {key:'hl_rep_hall_company',o:{kind:'company',tradition:'MC-01',rank:'hall',v:1,cut:'upper'},label:'Frikompani hall upper cut'}]},
  {family:'The Order of Historians',keys:[{key:'hl_rep_hall_chapter',o:{v:0},label:'Order chapterhouse'},{key:'hl_rep_hall_chapter',o:{v:0,cut:'ground'},label:'Order chapterhouse ground cut'},
   {key:'hl_rep_hall_chapter',o:{v:0,cut:'upper'},label:'Order chapterhouse upper cut'}]},
  {family:'The Roketstad kontor',keys:[{key:'hl_rep_hall_bourse',o:{kind:'bourse'},label:'Roketstad bourse'},
   {key:'hl_rep_hall_bourse',o:{kind:'bourse',cut:'ground'},label:'Roketstad bourse ground cut'},{key:'hl_rep_hall_bourse',o:{kind:'bourse',cut:'upper'},label:'Roketstad bourse upper cut'}]}]};
