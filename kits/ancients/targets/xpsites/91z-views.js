// The extraplanar sites' presets: [camera x, y, z, target x, y, z, (1: by night)]. Each site's origin is (0, 0, ROWS[k].z); its way
// in is +x (the record's frame), so the hero shots stand on the approach looking back in.
Object.assign(BUDGET.type,{tether:'medium',longminute:'small'});
const XPV=(k,x,y,z,tx,ty,tz,n)=>{const Z=ROWS[k].z;return [x,y,Z+z,tx,ty,Z+tz].concat(n?[1]:[]);};
const VIEWS={
 'The Tethered Storm':          XPV('tether',260,70,-170,0,90,0),
 'The Tethered Storm by night': XPV('tether',260,70,-170,0,90,0,1),
 'The crown':                   XPV('tether',26,128,-22,0,121,0),
 'The gallery':                 XPV('tether',16,63,14,0,60,0),
 'The fulgurite saddle':        XPV('tether',120,4,-24,60,2,-6),
 'The seeding hall':            XPV('tether',62,14,-46,40,2,-22),
 'The Long Minute':             XPV('longminute',95,26,-60,0,4,0),
 'The bench gate':              XPV('longminute',88,4,10,40,3,0),
 'The Dawdler':                 XPV('longminute',8,7,8,-5,2,0),
 'The Dawdler by night':        XPV('longminute',8,7,8,-5,2,0,1),
 'The Long Minute from above':  XPV('longminute',10,90,40,0,0,0),
 'Both sites from above':       [500,1500,350,0,0,350],
};
