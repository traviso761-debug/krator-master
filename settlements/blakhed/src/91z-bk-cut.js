/* ================================================================= BLAKHED TRI-CULTURE CUTAWAY & INTERIORS BRIDGE
   [G data] Bridges Fellgang (`TG.fg.draw` + `FGMOD`), Dalab (`BK_VERN` + `DMOD`), and Golden Tears (`BK_VERN` + `XMOD`)
   storey cutaway units and interior telemetry onto `core/engine`'s `SVIX` / `svixUnits` before `99-host-take.js` runs. */

if (typeof svixUnits === 'function') {
  svixUnits = function () {
    if (SVIX && window._bkInteriors) {
      const IX = window._bkInteriors;
      const xa = IX.xa || {}, da = IX.da || {};
      SVIX.buildings = bkD(xa.buildings, 0) + bkD(da.buildings, 0) + Object.keys(BK_TOWN_RECS).length;
      SVIX.rooms = bkD(xa.rooms, 0) + bkD(da.rooms, 0) + Object.keys(BK_TOWN_RECS).length;
      SVIX.pieces = bkD(IX.fgFurn, 0) + bkD(xa.pieces, 0) + bkD(da.pieces, 0);
    }
    return BK_CUT_UNITS.slice();
  };
}
