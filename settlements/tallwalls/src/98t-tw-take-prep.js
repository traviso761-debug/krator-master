/* ================================================================= TALLWALLS UNDERGATE CAMERA CLAMP PREP
   [G data] Installs cavern-aware `o.clampCam` on `KHOST.take` before `99-host-take.js` runs so Undergate Lava Tube
   camera presets (`y = +456 m`) orbit freely inside the subterranean vault instead of clamping to the +525 m surface. */

(function () {
  if (typeof KHOST === 'undefined' || typeof KHOST.take !== 'function') return;
  const origTake = KHOST.take;
  KHOST.take = function (o) {
    if (o && !o.clampCam) {
      o.clampCam = function (pos, tgt) {
        const cav = typeof TW_CAVERN !== 'undefined' ? TW_CAVERN.get() : null;
        const g = tallwallsH(pos.x, pos.z);
        const inTubeFootprint = pos.z > -445 && pos.z < 215 && Math.abs(pos.x) < 185;
        if (cav && inTubeFootprint && (tgt.y < g - 6.0 || (cav.sdc && cav.sdc.voidSD(pos.x, pos.y, pos.z) < 1.5))) {
          const cf = cav.floorY + 1.4;
          if (pos.y < cf) pos.y = cf;
          return;
        }
        if (pos.y < g + 0.6) pos.y = g + 0.6;
      };
    }
    return origTake.call(KHOST, o);
  };
})();
