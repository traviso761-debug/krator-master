// The guarded ruins' presets: [camera x, y, z, target x, y, z, (1: by night)]. Each site's origin is (0, 0, ROWS[k].z); its way
// in is +x (the record's frame), so the hero shots stand out on the approach looking back in.
Object.assign(BUDGET.type,{gunprow:'medium',sighstack:'small',kennels:'medium',bowl:'small',nowt:'small'});
const GRV=(k,x,y,z,tx,ty,tz,n)=>{const Z=ROWS[k].z;return [x,y,Z+z,tx,ty,Z+tz].concat(n?[1]:[]);};
const VIEWS={
 'The Gun Prow':            GRV('gunprow',190,60,-120,20,0,0),
 'The minefield':           GRV('gunprow',260,6,-30,150,0,0),
 'The bunker roof':         GRV('gunprow',85,14,22,30,4,0),
 'The gun pits':            GRV('gunprow',-10,20,60,-50,2,0),
 'The hangar':              GRV('gunprow',-52,7,14,-30,2,0),
 'The Sighing Stack':       GRV('sighstack',70,30,-55,-6,8,0),
 'The fan hall':            GRV('sighstack',-24,24,22,-30,6,0),
 'The shaft head':          GRV('sighstack',30,14,-22,14,3,-10),
 'The Kennels':             GRV('kennels',140,45,-80,-5,0,0),
 'The charging cradles':    GRV('kennels',22,8,-42,-12,3,-20),
 'The listening spikes':    GRV('kennels',175,4,-26,110,1.5,10),
 'The Begging Bowl':        GRV('bowl',70,40,95,0,14,0),
 'The tear':                GRV('bowl',22,36,18,0,34,0),
 'The cordon':              GRV('bowl',6,4,120,0,2,50),
 'The Begging Bowl by night': GRV('bowl',70,40,95,0,14,0,1),
 'Nowt':                    GRV('nowt',70,18,-40,0,8,0),
 'The adit':                GRV('nowt',34,3,2,8,2,0),
 'Nowt cut away':          GRV('nowt',-20,60,-55,-40,0,10),
 'The beam hall':           GRV('nowt',-6,9,6,-22,1,0),
 'All five from above':    [300,1400,700,0,0,700],
};
