// ================================================================= THE SHEET: the kit's rows (front +z toward the camera)
// The pieces standing, then the shattered camp, then the two HQs laid by the outlaw HQ programme on their canyons.
const TITLE=KIT.title;
const FAMILIES=[
 {name:'Where they sleep and keep, wickiup, black tent, ramada, shelter, captives lodge, trade jacal',
  keys:['ddv-wickiup','ddv-blacktent','ddv-ramada','ddv-shelter','ddv-lodge','ddv-trade'].map(key=>({key,o:{}}))},
 {name:'The camp works, breastwork, tinaja, roasting pit, forge, hand rock, sweat lodge',
  keys:['ddv-breastwork','ddv-tinaja','ddv-roastpit','ddv-forge','ddv-handrock','ddv-sweat'].map(key=>({key,o:{}}))},
 {name:'The remuda and the dance ground',keys:['ddv-remuda','ddv-dance'].map(key=>({key,o:{}}))},
 {name:'The shattered camp, abandoned after a punitive column',
  keys:['ddv-wickiup','ddv-blacktent','ddv-ramada','ddv-lodge','ddv-trade','ddv-breastwork'].map((key,v)=>({key,o:{v,state:'shattered'}}))},
 {name:'The summer HQ at the Crows Table, established',keys:[{key:'ddv-hq-summer',o:{stage:'established'}}]},
 {name:'The winter HQ at the Thorn, foothold',keys:[{key:'ddv-hq-winter',o:{stage:'foothold'}}]}
];
