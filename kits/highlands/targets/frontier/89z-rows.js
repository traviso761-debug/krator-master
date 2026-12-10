// TARGET: frontier — the highlander frontier homesteads of the north basin (kits/highlands/build.py --frontier; PLAN-FRONTIER.md
// step HF1). [G data]. HLFR_MOD houses (88p) laid out by HLFRPLAN (88q) and drawn by 88r as solid masses with their yards: the
// burdei and soddies of the steppe, the khatas, the log izbas of the lush south shore, the dvor courts and the guarded koshki
// towers, with their rooms furnished (HF2); and the four civic buildings (HF3, 88s).

const SHEET = {
  title: 'Highlander Frontier Homesteads (north basin)',
  build: 'highlands-frontier',
  ground: 'meadow',
  groundRepeat: 400,
  haze: 0.0005,
  gap: 5,
  owns: function (k) { return /^hl_fr_/.test(k); },
  panes: [],
  budget: { showcase: { tris: 1500000, calls: 400 } },
  rows: []
};
(function () {
  const six = [0, 1, 2, 3, 4, 5];
  const row = (family, key, o, label) => SHEET.rows.push({ family: family, keys: six.map(function (v) { return { key: key, o: Object.assign({ v: v }, o), label: label + ' #' + v }; }) });
  row('Poor - burdei dugouts', 'hl_fr_poor', { kind: 'burdei' }, 'Burdei');
  row('Poor - soddies on the steppe', 'hl_fr_poor', { kind: 'soddy', wet: 0.2 }, 'Soddy');
  row('Poor and middle - khatas', 'hl_fr_middle', { kind: 'khata' }, 'Khata');
  row('Middle - log izbas on the south shore', 'hl_fr_middle', { kind: 'izba', wet: 0.85, ground: 'upland' }, 'Izba');
  row('Middle - dvor courts', 'hl_fr_middle', { kind: 'dvor' }, 'Dvor');
  row('Rich - dvor courts and koshki towers', 'hl_fr_rich', { kind: 'dvor' }, 'Rich dvor');
  row('Guarded - koshki towers', 'hl_fr_rich', { kind: 'koshki' }, 'Koshki');
  row('Near the beds - salvagers', 'hl_fr_middle', { occupant: 'salvager', beds: true }, 'Salvager');
  row('Outlaws - the Broken-Kin', 'hl_fr_poor', { occupant: 'outlaw' }, 'Outlaw');
  SHEET.rows.push({ family: 'Civic - waystation, muster house, shrine grove, post mill',
    keys: ['waystation', 'muster', 'shrine', 'mill'].map(function (k, v) { return { key: 'hl_fr_civic', o: { v: v, kind: k }, label: k }; }) });
})();
