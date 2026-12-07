/* ================================================================= BLAKHED HOST CAMERA, INSPECTOR & HUD EXTENSIONS
   [G data] Extends KHOST camera reach (45 km across town, river steadings, and 24 km Stairhead), tracks directional
   sun shadows on the active target, binds tri-culture cutaway units, enriches click-to-inspect, and wires EXPORT. */

(function () {
  if (typeof sun !== 'undefined' && sun.shadow && sun.shadow.camera) {
    const c = sun.shadow.camera;
    c.left = -220;
    c.right = 220;
    c.top = 220;
    c.bottom = -220;
    c.near = 15;
    c.far = 1600;
    c.updateProjectionMatrix();
  }

  if (typeof KHOST !== 'undefined') {
    if (KHOST.cam && KHOST.cam.ctl) {
      KHOST.cam.ctl.maxR = 45000;
    }
    KHOST.on(function blakhedShadowFrame() {
      const C = KHOST.cam;
      if (!C || !C.ctl || typeof sun === 'undefined') return;
      const tg = C.ctl.walk ? camera.position : C.ctl.target;
      const ty = isFinite(tg.y) ? tg.y : terrainH(tg.x, tg.z);
      sun.target.position.set(tg.x, ty, tg.z);
      sun.position.set(tg.x + LIGHTDIR.x * 580, ty + LIGHTDIR.y * 580, tg.z + LIGHTDIR.z * 580);
      sun.target.updateMatrixWorld();
    }, 'view');
  }

  if (typeof SV_TAKE !== 'undefined') {
    const baseDescribe = SV_TAKE.inspect;
    SV_TAKE.inspect = function (first, hits) {
      for (let i = 0; i < hits.length; i++) {
        const h = hits[i];
        const o = h.object;
        if (!o) continue;
        const p = h.point;
        for (let cur = o; cur; cur = cur.parent) {
          if (cur.userData && cur.userData.inspectLabel) {
            const hz = (typeof KHAZ !== 'undefined' && KHAZ.at) ? KHAZ.at(p.x, p.z, 0, p.y, SVTAGS) : [];
            const hzTxt = hz.length ? '  ·  hazard: ' + hz[0].kind + ' (' + hz[0].danger + ')' : '';
            return cur.userData.inspectLabel + hzTxt + '\n' + p.x.toFixed(1) + ', ' + p.y.toFixed(1) + ', ' + p.z.toFixed(1);
          }
        }
        if (o.userData && o.userData.isGround) {
          const f = typeof bkFieldAt === 'function' ? bkFieldAt(p.x, p.z) : null;
          const hz = (typeof KHAZ !== 'undefined' && KHAZ.at) ? KHAZ.at(p.x, p.z, 0, p.y, SVTAGS) : [];
          const sub = f ? ('in-field: ' + f.crop + ' (' + f.kind + ')') : 'Fellgang bench (' + Math.round(p.y) + ' m ASL)';
          const hzTxt = hz.length ? '  ·  hazard: ' + hz[0].kind : '';
          return 'Blakhed Ground — ' + sub + hzTxt + '\n' + p.x.toFixed(1) + ', ' + p.y.toFixed(1) + ', ' + p.z.toFixed(1);
        }
      }
      return baseDescribe ? baseDescribe(first, hits) : '(nothing)';
    };

    SV_TAKE.stats = function () {
      const Q = window._blakhed;
      if (!Q || !Q.people) return 'records ' + REG.length;
      const pp = Q.people, IX = window._bkInteriors || {}, S = window._bkSim || {};
      return 'Blakhed core ' + pp.core.toLocaleString() + ' (16,740 Fellgangs)  ·  Dalab ' + (pp.dalab + pp.toll) + '  ·  Golden Tears ' + pp.tears + '  ·  Travellers ' + pp.travellers +
        '\ntown lots ' + Q.records + '  ·  18 villages  ·  citizens ' + bkD(S.actors, 0) +
        (IX.on ? '  ·  interiors (FG ' + IX.fgFurn + ', XA ' + bkD(IX.xa && IX.xa.pieces, 0) + ', DA ' + bkD(IX.da && IX.da.pieces, 0) + ')' : '') +
        (NIGHT.on ? '  ·  night' : '');
    };
  }

  if (typeof window._api === 'object' && window._api && typeof EXPORT !== 'undefined') {
    window._api.exportParts = function () {
      return ['terrain', 'city', 'buckets', 'materials', 'water', 'registry', 'atmos', 'hazards'];
    };
    window._api.export = function (part) {
      if (!part) return EXPORT.world({ build: 'blakhed' });
      return EXPORT.world({ build: 'blakhed', sections: [part] })[part];
    };
  }
})();
