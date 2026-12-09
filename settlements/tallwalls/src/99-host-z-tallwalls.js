/* ================================================================= TALLWALLS HOST CAMERA, SHADOW & INSPECTOR EXTENSIONS
   [G data] Tracks 3D directional sun shadows across Tallwalls' 536 m vertical relief, enriches click-to-inspect for
   surface & Undergate lots, and displays Greater Tallwalls population + biogel/saltpeter economy telemetry in the HUD. */

(function () {
  if (typeof sun !== 'undefined' && sun.shadow && sun.shadow.camera) {
    const c = sun.shadow.camera;
    c.left = -185;
    c.right = 185;
    c.top = 185;
    c.bottom = -185;
    c.near = 20;
    c.far = 1400;
    c.updateProjectionMatrix();
  }

  if (typeof KHOST !== 'undefined') {
    if (KHOST.cam && KHOST.cam.ctl) {
      KHOST.cam.ctl.maxR = 9500;
    }
    KHOST.on(function tallwallsShadowFrame() {
      const C = KHOST.cam;
      if (!C || !C.ctl || typeof sun === 'undefined') return;
      const tg = C.ctl.walk ? camera.position : C.ctl.target;
      const ty = isFinite(tg.y) ? tg.y : tallwallsH(tg.x, tg.z);
      sun.target.position.set(tg.x, ty, tg.z);
      sun.position.set(tg.x + LIGHTDIR.x * 520, ty + LIGHTDIR.y * 520, tg.z + LIGHTDIR.z * 520);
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
        if (o.isInstancedMesh && o.userData && o.userData.recs && h.instanceId != null) {
          const rec = o.userData.recs[h.instanceId];
          if (rec) {
            const p = h.point;
            const d = DEFS[rec.key];
            const title = (d ? d.name : rec.key) + (rec.why ? ' — ' + rec.why : '');
            return title + '\n' + rec.district + ' · ' + rec.scaleClass + ' · ' + rec.key +
              (rec.people ? ' · pop ' + rec.people : '') + '\n' + p.x.toFixed(1) + ', ' + p.y.toFixed(1) + ', ' + p.z.toFixed(1);
          }
        }
        if (o.userData && o.userData.isCavern) {
          const p = h.point;
          return 'Da-Holwey Undergate Lava Tube (' + Math.round(p.y + TW.DATUM) + ' m ASL)\n' +
            p.x.toFixed(1) + ', ' + p.y.toFixed(1) + ', ' + p.z.toFixed(1);
        }
        if (o.userData && o.userData.isGround) {
          const p = h.point;
          const tier = TW.tierAt(p.x, p.z);
          return 'Tallwalls Greenstep Terrain (' + tier + ', ' + Math.round(p.y + TW.DATUM) + ' m ASL)\n' +
            p.x.toFixed(1) + ', ' + p.y.toFixed(1) + ', ' + p.z.toFixed(1);
        }
      }
      return baseDescribe ? baseDescribe(first, hits) : '(nothing)';
    };

    SV_TAKE.stats = function () {
      const T = window._tallwalls;
      if (!T) return 'records ' + REG.length;
      const s = T.sim;
      return 'Greater Tallwalls ' + T.census.total.toLocaleString() + ' (7,750 polity)  ·  buildings ' +
        T.totalBuildings + ' (' + T.heroCount + ' hero, ' + T.instancedCount + ' inst, ' + T.undergateBuildings + ' Undergate)' +
        (s ? '\nsim day ' + s.day + ' (' + s.seasons.join(', ') + ')  ·  biogel sanctuaries ' + T.biogelSanctuaries : '') +
        (SVIX && SVIX.on ? '  ·  interiors ' + SVIX.pieces : '') +
        (NIGHT.on ? '  ·  night' : '');
    };
  }

  if (typeof window._api === 'object' && window._api && typeof EXPORT !== 'undefined') {
    window._api.exportParts = function () {
      return ['terrain', 'city', 'buckets', 'materials', 'water', 'registry', 'atmos'];
    };
    window._api.export = function (part) {
      if (!part) return EXPORT.world({ build: 'tallwalls' });
      return EXPORT.world({ build: 'tallwalls', sections: [part] })[part];
    };
  }
})();
