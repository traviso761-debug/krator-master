// ================================================================= HOST — station 7: the eye's floor in the vault (godstep's rille, stations/rille/98z-host-floor.js)
// The archive vault lies under the sheet: the host's camera guard must let the eye stand on its floor and the breakdown cone (STATION_FLOOR,
// 89zt-host-tiguantin.js). src/99-host-take.js does not pass one, so the take is wrapped here to add it, and the host's camera check (HCHK.camerasOut,
// read when verify.py runs the checks, after the take) measures a preset camera against that floor (KNOWN_ISSUES.md: the shared change owed is 99
// passing STATION_FLOOR when a station defines it).
{const take0=KHOST.take;KHOST.take=o=>{const r=take0(Object.assign({floor:typeof STATION_FLOOR==='function'?STATION_FLOOR:undefined},o));
 if(typeof HCHK!=='undefined'&&typeof STATION_FLOOR==='function')HCHK.camerasOut=C=>{const bad=C.filter(c=>c.y<STATION_FLOOR(c.x,c.z)+.3);
  return{ok:!bad.length,detail:bad.length?'under the ground: '+bad.map(c=>c.view).join(', '):C.length+' cameras above the ground (or the vault\'s floor)'};};
 return r;};}
