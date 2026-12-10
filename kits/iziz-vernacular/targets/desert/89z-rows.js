// TARGET: desert — the Iziz Vernacular's desert tier (dist/iziz-vernacular-desert.html; PLAN-DESERT.md step D2).
// [G data]: plain records; no three.js, no DOM, no || numeric defaults.
VERN.interiors=typeof KratorInteriors!=='undefined';
function izdRow(key,tag,list){
 return list.map(function(o,i){const q=Object.assign({v:i,id:key+'#'+tag+'-'+i},o);
  return{key,o:q,label:tag+': '+[o.kind,o.site,o.occupant].filter(Boolean).join(', ')+(o.abandoned?' (abandoned)':'')};});
}
const SHEET={
 title:'Iziz Vernacular — Desert Tier (the Bowl and the eastern desert)',
 build:'iziz-vernacular-desert',
 ground:'sand',
 groundRepeat:150,
 haze:.00055,
 owns:function(k){return /^vern_dz_(poor|middle|rich)$/.test(k)||k==='vern_desert_post'||k==='vern_well_house';},   /* the by-site keys (88u) are the same houses */
 panes:['vWinClear','vWinLit'],
 budget:{showcase:{tris:4500000,calls:600}},
 rows:[
  {family:'Poor — frames on their sites',keys:izdRow('vern_dz_poor','Poor',[
   {kind:'arish',site:'oasis',occupant:'tapper'},{kind:'vaultrow',site:'oasis',occupant:'gardener'},
   {kind:'domecell',site:'salt',occupant:'salt'},{kind:'domecell',site:'redrock',occupant:'keeper'},
   {kind:'ledge',site:'redrock',occupant:'caravan'},{kind:'vaultrow',site:'salt',occupant:'warden'}])},
  {family:'Middle — frames on their sites',keys:izdRow('vern_dz_middle','Middle',[
   {kind:'vaultrow',site:'oasis',occupant:'hunter'},{kind:'court',site:'oasis',occupant:'merchant'},
   {kind:'ledge',site:'redrock',occupant:'warden'},{kind:'court',site:'redrock',occupant:'mercenary'},
   {kind:'vaultrow',site:'salt',occupant:'keeper'},{kind:'court',site:'oasis',occupant:'merchant',weighyard:true}])},
  {family:'Rich — the merchant houses',keys:izdRow('vern_dz_rich','Rich',[
   {kind:'court',site:'oasis',occupant:'merchant',place:'mantis'},{kind:'tower',site:'oasis',occupant:'merchant',place:'mantis'},
   {kind:'court',site:'redrock',occupant:'mercenary'},{kind:'tower',site:'oasis',occupant:'merchant'}])},
  {family:'Fixed pieces — road post, well house; Mantis\'s tower and shrines',keys:['vern_desert_post','vern_well_house','vern_merchant_tower','vern_shrine','vern_shrine_small']},
  {family:'Abandoned and failing',keys:izdRow('vern_dz_poor','Abandoned',[
   {kind:'vaultrow',site:'salt',abandoned:true},{kind:'domecell',site:'salt',abandoned:true},{kind:'ledge',site:'redrock',abandoned:true}])}
 ]
};
