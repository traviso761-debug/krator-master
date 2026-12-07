// ================================================================= 95j. DILIHAN MODULAR HOLLOW DOOR COUNT
// [web]. Records unlocked hollow modular & interior doors on window._hollowDoors for sheet_verify.py after 95i-iziz-interiors.js.
if (typeof KDOOR !== 'undefined' && KDOOR.list) {
  window._hollowDoors = KDOOR.list.filter(function (d) { return !d.locked; }).length;
}
