// ================================================================= INTERIORS: the Dust-Devils' furniture chain (after the interiors bundle, 39i)
// The catalog has no Dust-Devil culture file: a planned room takes the nomads' pieces (the Free Dasri's own), the Dasri's (the Bowl's,
// taken in raids) and the generic, in that order (kits/interiors 45-placer.js reads IX.CULTURE_FAMILY[room.culture]).
if(typeof KratorInteriors!=='undefined'&&KratorInteriors.CULTURE_FAMILY&&!KratorInteriors.CULTURE_FAMILY.dustdevil)
 KratorInteriors.CULTURE_FAMILY.dustdevil=['nomad','dasri','generic'];
