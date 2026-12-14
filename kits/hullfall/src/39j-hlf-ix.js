// ================================================================= INTERIORS: Hullfall's furniture chain (after the interiors bundle, 39i)
// The catalog has no Hullfall culture file: a planned room takes the Dasri's pieces (the smith families are Bowl Dasri), the scrap
// trades' (the post-Cataclysm salvage set) and the generic, in that order (kits/interiors 45-placer.js reads IX.CULTURE_FAMILY[room.culture]).
if(typeof KratorInteriors!=='undefined'&&KratorInteriors.CULTURE_FAMILY&&!KratorInteriors.CULTURE_FAMILY.hullfall)
 KratorInteriors.CULTURE_FAMILY.hullfall=['dasri','scrap','generic'];
