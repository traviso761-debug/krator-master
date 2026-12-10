// TARGET: halls — the guild halls and mercenary halls' sheet (build.py --halls: dist/xanadu-halls.html; steps H1 and H2 of
// core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md), laid out by kits/iziz-vernacular/src/90-vsheet-scene.js, front (+z) toward
// the camera. A row a guild of Xanadu's six on record: its lodge, its town hall and its great hall as they stand, then the
// town hall cut at the ground and at the upper storey and the great hall cut at the ground, each room holding what its
// programme counts (core/hall, KHALL). Then the mercenaries who pitch at the Two Horns muster courts (the rifle-banners, the
// Watch) and that bourse. The bodies are solid; a cut shows the rooms.
const XH_ROW=(trade,label)=>({family:label,keys:[{key:'xa_hall_lodge',o:{kind:'guild',trade,rank:'lodge',v:1},label:label+' lodge'},
 {key:'xa_hall_town',o:{kind:'guild',trade,rank:'hall',v:1},label:label+' hall'},{key:'xa_hall_great',o:{kind:'guild',trade,rank:'great',v:1},label:label+' great hall'},
 {key:'xa_hall_town',o:{kind:'guild',trade,rank:'hall',v:1,cut:'ground'},label:label+' hall ground cut'},{key:'xa_hall_town',o:{kind:'guild',trade,rank:'hall',v:1,cut:'upper'},label:label+' hall upper cut'},
 {key:'xa_hall_great',o:{kind:'guild',trade,rank:'great',v:1,cut:'ground'},label:label+' great hall ground cut'}]});
const SHEET={title:'Xanadu — Guild and Mercenary Halls',build:'xanadu-halls',ground:'xMeadow',groundRepeat:400,haze:.00042,exposure:1.05,gap:6,
 owns:k=>/^xa_hall_(lodge|town|great|company|bourse)$/.test(k),
 panes:['vWinClear','vWinLit','xStainedB','xFrostedB','xGlass'],
 budget:{showcase:{tris:3000000,calls:500}},
 rows:[XH_ROW('goldsmiths','Goldsmiths'),XH_ROW('alchemists','Alchemists'),XH_ROW('masons','Masons'),XH_ROW('farmers','Farmers'),XH_ROW('miners','Miners'),XH_ROW('spicers','Spicers'),
  {family:'Mercenaries of the Two Horns',keys:[{key:'xa_hall_company',o:{kind:'company',tradition:'MC-03',rank:'lodge',v:1},label:'Rifle-banner lodge'},
   {key:'xa_hall_company',o:{kind:'company',tradition:'MC-03',rank:'hall',v:1},label:'Rifle-banner company hall'},{key:'xa_hall_company',o:{kind:'company',tradition:'MC-02',rank:'hall',v:1},label:'Watch company hall'},
   {key:'xa_hall_company',o:{kind:'company',tradition:'MC-03',rank:'hall',v:1,cut:'ground'},label:'Rifle-banner company hall ground cut'},
   {key:'xa_hall_company',o:{kind:'company',tradition:'MC-03',rank:'hall',v:1,cut:'upper'},label:'Rifle-banner company hall upper cut'},
   {key:'xa_hall_company',o:{kind:'company',tradition:'MC-02',rank:'hall',v:1,cut:'ground'},label:'Watch company hall ground cut'}]},
  {family:'The Two Horns muster court',keys:[{key:'xa_hall_bourse',o:{kind:'bourse',bourse:'two-horns-courts'},label:'Two Horns bourse'},
   {key:'xa_hall_bourse',o:{kind:'bourse',bourse:'two-horns-courts',cut:'ground'},label:'Two Horns bourse ground cut'},{key:'xa_hall_bourse',o:{kind:'bourse',bourse:'two-horns-courts',cut:'upper'},label:'Two Horns bourse upper cut'}]}]};
