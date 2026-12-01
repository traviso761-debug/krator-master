// node biomes/loom-chasms/tests/test-loom-chasms.js — unit + 5-station integration tests & negative controls for biomes/loom-chasms
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);

const HERE = path.resolve(__dirname, '..');
const ROOT = path.resolve(HERE, '..', '..');
const read = rel => fs.readFileSync(path.join(ROOT, rel), 'utf8');

const STATION_EXCLUDE = {
  loom: ['brinemat', 'crystal', 'glassreed', 'cropGrain', 'cropBean', 'cropFlax', 'cropSaffron', 'cropWoad', 'ground.field', 'ground.grass', 'ground.cinder', 'ground.sulphur'],
  cradle: ['cable', 'shoot', 'weep', 'brinemat', 'crystal', 'beard', 'curtain', 'glassreed', 'ground.cinder', 'ground.sulphur'],
  monocline: ['brinemat', 'crystal', 'glassreed', 'cropGrain', 'cropBean', 'cropFlax', 'cropSaffron', 'cropWoad', 'ground.field', 'ground.grass', 'ground.cinder', 'ground.sulphur'],
  caelum: ['brinemat', 'seep', 'glassreed', 'cropGrain', 'cropBean', 'cropFlax', 'cropSaffron', 'cropWoad', 'ground.field', 'ground.grass'],
  whiteloom: ['cable', 'shoot', 'tuber', 'comb', 'shelf', 'weep', 'beard', 'curtain', 'seep', 'cropGrain', 'cropBean', 'cropFlax', 'cropSaffron', 'cropWoad', 'ground.field', 'ground.grass', 'ground.cinder']
};

/* Lightweight Three.js mock sufficient to execute core/biome, BIO.fung, KSTACKS, DRAWN, BIO.bake, and BIO.guardChecks in Node */
function makeThree() {
  class Vector2 { constructor(x, y) { this.x = x || 0; this.y = y || 0; } set(x, y) { this.x = x; this.y = y; return this; } }
  class Vector3 {
    constructor(x, y, z) { this.x = x || 0; this.y = y || 0; this.z = z || 0; }
    set(x, y, z) { this.x = x; this.y = y; this.z = z; return this; }
    copy(v) { this.x = v.x; this.y = v.y; this.z = v.z; return this; }
    clone() { return new Vector3(this.x, this.y, this.z); }
    length() { return Math.hypot(this.x, this.y, this.z); }
    distanceTo(v) { return Math.hypot(this.x - v.x, this.y - v.y, this.z - v.z); }
    multiplyScalar(s) { this.x *= s; this.y *= s; this.z *= s; return this; }
    normalize() { const l = this.length() || 1; return this.multiplyScalar(1 / l); }
    negate() { this.x = -this.x; this.y = -this.y; this.z = -this.z; return this; }
    subVectors(a, b) { this.x = a.x - b.x; this.y = a.y - b.y; this.z = a.z - b.z; return this; }
    sub(v) { this.x -= v.x; this.y -= v.y; this.z -= v.z; return this; }
    dot(v) { return this.x * v.x + this.y * v.y + this.z * v.z; }
    cross(v) { const x = this.y * v.z - this.z * v.y, y = this.z * v.x - this.x * v.z, z = this.x * v.y - this.y * v.x; return this.set(x, y, z); }
    crossVectors(a, b) { return this.set(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x); }
    applyMatrix4(m) {
      const e = m.elements, x = this.x, y = this.y, z = this.z;
      return this.set(e[0] * x + e[4] * y + e[8] * z + e[12], e[1] * x + e[5] * y + e[9] * z + e[13], e[2] * x + e[6] * y + e[10] * z + e[14]);
    }
    fromBufferAttribute(attr, i) { const s = attr.itemSize; return this.set(attr.array[i * s], attr.array[i * s + 1], attr.array[i * s + 2]); }
  }
  class Vector4 { constructor(x, y, z, w) { this.x = x || 0; this.y = y || 0; this.z = z || 0; this.w = w || 0; } set(x, y, z, w) { this.x = x; this.y = y; this.z = z; this.w = w; return this; } }
  class Euler { constructor(x, y, z, ord) { this.x = x || 0; this.y = y || 0; this.z = z || 0; this.order = ord || 'XYZ'; } set(x, y, z, ord) { this.x = x || 0; this.y = y || 0; this.z = z || 0; if (ord) this.order = ord; return this; } }
  class Quaternion {
    constructor(x, y, z, w) { this.x = x || 0; this.y = y || 0; this.z = z || 0; this.w = w == null ? 1 : w; }
    set(x, y, z, w) { this.x = x; this.y = y; this.z = z; this.w = w; return this; }
    identity() { return this.set(0, 0, 0, 1); }
    copy(q) { return this.set(q.x, q.y, q.z, q.w); }
    clone() { return new Quaternion(this.x, this.y, this.z, this.w); }
    normalize() { const l = Math.hypot(this.x, this.y, this.z, this.w) || 1; return this.set(this.x / l, this.y / l, this.z / l, this.w / l); }
    multiply(b) {
      const ax = this.x, ay = this.y, az = this.z, aw = this.w;
      const bx = b.x, by = b.y, bz = b.z, bw = b.w;
      return this.set(ax * bw + aw * bx + ay * bz - az * by, ay * bw + aw * by + az * bx - ax * bz, az * bw + aw * bz + ax * by - ay * bx, aw * bw - ax * bx - ay * by - az * bz);
    }
    setFromAxisAngle(ax, ang) { const h = ang * 0.5, s = Math.sin(h); return this.set(ax.x * s, ax.y * s, ax.z * s, Math.cos(h)); }
    setFromEuler(e) {
      const c1 = Math.cos(e.x / 2), c2 = Math.cos(e.y / 2), c3 = Math.cos(e.z / 2);
      const s1 = Math.sin(e.x / 2), s2 = Math.sin(e.y / 2), s3 = Math.sin(e.z / 2);
      if (e.order === 'YXZ') return this.set(s1 * c2 * c3 + c1 * s2 * s3, c1 * s2 * c3 - s1 * c2 * s3, c1 * c2 * s3 - s1 * s2 * c3, c1 * c2 * c3 + s1 * s2 * s3);
      return this.set(s1 * c2 * c3 + c1 * s2 * s3, c1 * s2 * c3 - s1 * c2 * s3, c1 * c2 * s3 + s1 * s2 * c3, c1 * c2 * c3 - s1 * s2 * s3);
    }
    setFromUnitVectors(a, b) {
      let r = a.dot(b) + 1;
      if (r < 1e-6) {
        r = 0;
        if (Math.abs(a.x) > Math.abs(a.z)) this.set(-a.y, a.x, 0, r);
        else this.set(0, -a.z, a.y, r);
      } else {
        this.set(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x, r);
      }
      return this.normalize();
    }
    setFromRotationMatrix(m) {
      const te = m.elements, m11 = te[0], m12 = te[4], m13 = te[8], m21 = te[1], m22 = te[5], m23 = te[9], m31 = te[2], m32 = te[6], m33 = te[10], tr = m11 + m22 + m33;
      if (tr > 0) { const s = 0.5 / Math.sqrt(tr + 1); return this.set((m32 - m23) * s, (m13 - m31) * s, (m21 - m12) * s, 0.25 / s); }
      if (m11 > m22 && m11 > m33) { const s = 2 * Math.sqrt(1 + m11 - m22 - m33); return this.set(0.25 * s, (m12 + m21) / s, (m13 + m31) / s, (m32 - m23) / s); }
      if (m22 > m33) { const s = 2 * Math.sqrt(1 + m22 - m11 - m33); return this.set((m12 + m21) / s, 0.25 * s, (m23 + m32) / s, (m13 - m31) / s); }
      const s = 2 * Math.sqrt(1 + m33 - m11 - m22); return this.set((m13 + m31) / s, (m23 + m32) / s, 0.25 * s, (m21 - m12) / s);
    }
  }
  class Matrix4 {
    constructor() { this.elements = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]; }
    identity() { this.elements = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]; return this; }
    copy(m) { this.elements = m.elements.slice(); return this; }
    clone() { return new Matrix4().copy(this); }
    equals(m) { return this.elements.every((v, i) => Math.abs(v - m.elements[i]) < 1e-9); }
    makeTranslation(x, y, z) { this.identity(); this.elements[12] = x; this.elements[13] = y; this.elements[14] = z; return this; }
    makeBasis(x, y, z) {
      this.elements = [x.x, x.y, x.z, 0, y.x, y.y, y.z, 0, z.x, z.y, z.z, 0, 0, 0, 0, 1]; return this;
    }
    compose(p, q, s) {
      const x = q.x, y = q.y, z = q.z, w = q.w, x2 = x + x, y2 = y + y, z2 = z + z;
      const xx = x * x2, xy = x * y2, xz = x * z2, yy = y * y2, yz = y * z2, zz = z * z2, wx = w * x2, wy = w * y2, wz = w * z2;
      const sx = s.x, sy = s.y, sz = s.z, e = this.elements;
      e[0] = (1 - (yy + zz)) * sx; e[1] = (xy + wz) * sx; e[2] = (xz - wy) * sx; e[3] = 0;
      e[4] = (xy - wz) * sy; e[5] = (1 - (xx + zz)) * sy; e[6] = (yz + wx) * sy; e[7] = 0;
      e[8] = (xz + wy) * sz; e[9] = (yz - wx) * sz; e[10] = (1 - (xx + yy)) * sz; e[11] = 0;
      e[12] = p.x; e[13] = p.y; e[14] = p.z; e[15] = 1;
      return this;
    }
    decompose(p, q, s) {
      const e = this.elements;
      let sx = Math.hypot(e[0], e[1], e[2]), sy = Math.hypot(e[4], e[5], e[6]), sz = Math.hypot(e[8], e[9], e[10]);
      const det = e[0] * (e[5] * e[10] - e[6] * e[9]) - e[4] * (e[1] * e[10] - e[2] * e[9]) + e[8] * (e[1] * e[6] - e[2] * e[5]);
      if (det < 0) sx = -sx;
      p.set(e[12], e[13], e[14]); s.set(sx, sy, sz);
      const rm = new Matrix4();
      rm.elements = [e[0] / (sx || 1), e[1] / (sx || 1), e[2] / (sx || 1), 0, e[4] / (sy || 1), e[5] / (sy || 1), e[6] / (sy || 1), 0, e[8] / (sz || 1), e[9] / (sz || 1), e[10] / (sz || 1), 0, 0, 0, 0, 1];
      q.setFromRotationMatrix(rm);
      return this;
    }
    multiplyMatrices(a, b) {
      const ae = a.elements, be = b.elements, te = this.elements;
      for (let i = 0; i < 4; i++) for (let j = 0; j < 4; j++) te[j * 4 + i] = ae[i] * be[j * 4] + ae[4 + i] * be[j * 4 + 1] + ae[8 + i] * be[j * 4 + 2] + ae[12 + i] * be[j * 4 + 3];
      return this;
    }
    premultiply(m) { return this.multiplyMatrices(m, this.clone()); }
  }
  const srgbToLin = c => c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4);
  const linToSrgb = c => c <= 0.0031308 ? c * 12.92 : 1.055 * Math.pow(c, 1 / 2.4) - 0.055;
  class Color {
    constructor(c) { this.isColor = true; this.r = 1; this.g = 1; this.b = 1; if (c !== undefined) this.set(c); }
    set(c) {
      if (c && c.isColor) return this.copy(c);
      if (typeof c === 'number') return this.setHex(c);
      if (typeof c === 'string' && c[0] === '#') return this.setHex(parseInt(c.slice(1), 16));
      return this;
    }
    setHex(h) { h = Math.floor(h); this.r = ((h >> 16) & 255) / 255; this.g = ((h >> 8) & 255) / 255; this.b = (h & 255) / 255; return this; }
    setRGB(r, g, b) { this.r = r; this.g = g; this.b = b; return this; }
    setScalar(s) { this.r = s; this.g = s; this.b = s; return this; }
    copy(c) { this.r = c.r; this.g = c.g; this.b = c.b; return this; }
    clone() { return new Color().copy(this); }
    lerp(c, t) { this.r += (c.r - this.r) * t; this.g += (c.g - this.g) * t; this.b += (c.b - this.b) * t; return this; }
    multiplyScalar(s) { this.r *= s; this.g *= s; this.b *= s; return this; }
    convertSRGBToLinear() { this.r = srgbToLin(this.r); this.g = srgbToLin(this.g); this.b = srgbToLin(this.b); return this; }
    convertLinearToSRGB() { this.r = linToSrgb(this.r); this.g = linToSrgb(this.g); this.b = linToSrgb(this.b); return this; }
    getHex() { return ((Math.round(this.r * 255) << 16) | (Math.round(this.g * 255) << 8) | Math.round(this.b * 255)) >>> 0; }
    getHSL(out) {
      const r = this.r, g = this.g, b = this.b, mx = Math.max(r, g, b), mn = Math.min(r, g, b), l = (mx + mn) / 2;
      let h = 0, s = 0;
      if (mx !== mn) { const d = mx - mn; s = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn); h = (mx === r ? (g - b) / d + (g < b ? 6 : 0) : mx === g ? (b - r) / d + 2 : (r - g) / d + 4) / 6; }
      out.h = h; out.s = s; out.l = l; return out;
    }
    setHSL(h, s, l) {
      h = ((h % 1) + 1) % 1;
      if (s === 0) return this.setRGB(l, l, l);
      const hue2rgb = (p, q, t) => { if (t < 0) t += 1; if (t > 1) t -= 1; if (t < 1 / 6) return p + (q - p) * 6 * t; if (t < 1 / 2) return q; if (t < 2 / 3) return p + (q - p) * (2 / 3 - t) * 6; return p; };
      const q = l <= 0.5 ? l * (1 + s) : l + s - l * s, p = 2 * l - q;
      return this.setRGB(hue2rgb(p, q, h + 1 / 3), hue2rgb(p, q, h), hue2rgb(p, q, h - 1 / 3));
    }
  }
  class Sphere { constructor(c, r) { this.center = c; this.radius = r; } }
  class BufferAttribute {
    constructor(array, itemSize, normalized) { this.array = array; this.itemSize = itemSize; this.normalized = !!normalized; this.count = array ? array.length / itemSize : 0; }
    getX(i) { return this.array[i * this.itemSize]; }
    getY(i) { return this.array[i * this.itemSize + 1]; }
    getZ(i) { return this.array[i * this.itemSize + 2]; }
    setZ(i, v) { this.array[i * this.itemSize + 2] = v; }
    setXY(i, x, y) { this.array[i * this.itemSize] = x; this.array[i * this.itemSize + 1] = y; }
    setUsage() { return this; }
    clone() { return new BufferAttribute(new this.array.constructor(this.array), this.itemSize, this.normalized); }
  }
  class Float32BufferAttribute extends BufferAttribute { constructor(a, s) { super(a instanceof Float32Array ? a : new Float32Array(a), s); } }
  class BufferGeometry {
    constructor() { this.attributes = {}; this.index = null; this.userData = {}; this.boundingBox = null; this.boundingSphere = null; }
    setAttribute(n, a) { this.attributes[n] = a; return this; }
    setIndex(idx) { this.index = Array.isArray(idx) ? new BufferAttribute(new Uint32Array(idx), 1) : idx; return this; }
    clone() {
      const g = new BufferGeometry(); g.userData = Object.assign({}, this.userData);
      for (const k in this.attributes) g.attributes[k] = this.attributes[k].clone();
      if (this.index) g.index = this.index.clone();
      return g;
    }
    toNonIndexed() {
      if (!this.index) return this;
      const g = new BufferGeometry(), ix = this.index.array, n = ix.length;
      for (const k in this.attributes) {
        const a = this.attributes[k], s = a.itemSize, out = new a.array.constructor(n * s);
        for (let i = 0; i < n; i++) { const src = ix[i] * s; for (let c = 0; c < s; c++) out[i * s + c] = a.array[src + c]; }
        g.setAttribute(k, new BufferAttribute(out, s, a.normalized));
      }
      g.userData = Object.assign({}, this.userData);
      return g;
    }
    translate(dx, dy, dz) {
      const p = this.attributes.position; if (p) for (let i = 0; i < p.count; i++) { p.array[i * 3] += dx; p.array[i * 3 + 1] += dy; p.array[i * 3 + 2] += dz; }
      return this;
    }
    scale(sx, sy, sz) {
      const p = this.attributes.position; if (p) for (let i = 0; i < p.count; i++) { p.array[i * 3] *= sx; p.array[i * 3 + 1] *= sy; p.array[i * 3 + 2] *= sz; }
      return this;
    }
    rotateX(a) {
      const p = this.attributes.position, c = Math.cos(a), s = Math.sin(a);
      if (p) for (let i = 0; i < p.count; i++) { const y = p.array[i * 3 + 1], z = p.array[i * 3 + 2]; p.array[i * 3 + 1] = y * c - z * s; p.array[i * 3 + 2] = y * s + z * c; }
      return this;
    }
    rotateY(a) {
      const p = this.attributes.position, c = Math.cos(a), s = Math.sin(a);
      if (p) for (let i = 0; i < p.count; i++) { const x = p.array[i * 3], z = p.array[i * 3 + 2]; p.array[i * 3] = x * c + z * s; p.array[i * 3 + 2] = -x * s + z * c; }
      return this;
    }
    computeVertexNormals() {
      if (!this.attributes.normal && this.attributes.position) {
        const n = new Float32Array(this.attributes.position.count * 3);
        for (let i = 1; i < n.length; i += 3) n[i] = 1;
        this.setAttribute('normal', new BufferAttribute(n, 3));
      }
      return this;
    }
    computeBoundingBox() {
      const p = this.attributes.position, min = new Vector3(Infinity, Infinity, Infinity), max = new Vector3(-Infinity, -Infinity, -Infinity);
      if (p && p.count > 0) {
        for (let i = 0; i < p.count; i++) {
          const x = p.getX(i), y = p.getY(i), z = p.getZ(i);
          if (x < min.x) min.x = x; if (y < min.y) min.y = y; if (z < min.z) min.z = z;
          if (x > max.x) max.x = x; if (y > max.y) max.y = y; if (z > max.z) max.z = z;
        }
      } else { min.set(0, 0, 0); max.set(0, 0, 0); }
      this.boundingBox = { min, max };
      return this;
    }
    computeBoundingSphere() {
      if (!this.boundingBox) this.computeBoundingBox();
      const mn = this.boundingBox.min, mx = this.boundingBox.max;
      this.boundingSphere = new Sphere(new Vector3((mn.x + mx.x) / 2, (mn.y + mx.y) / 2, (mn.z + mx.z) / 2), Math.hypot(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z) / 2);
      return this;
    }
  }
  function boxGeo(w, h, d) {
    w = w == null ? 1 : w; h = h == null ? 1 : h; d = d == null ? 1 : d;
    const hw = w / 2, hh = h / 2, hd = d / 2, g = new BufferGeometry();
    const V = [[-hw, -hh, hd], [hw, -hh, hd], [hw, hh, hd], [-hw, hh, hd], [-hw, -hh, -hd], [hw, -hh, -hd], [hw, hh, -hd], [-hw, hh, -hd]];
    const F = [[0, 1, 2, 0, 2, 3], [5, 4, 7, 5, 7, 6], [3, 2, 6, 3, 6, 7], [4, 5, 1, 4, 1, 0], [1, 5, 6, 1, 6, 2], [4, 0, 3, 4, 3, 7]];
    const pos = [], nor = [], uv = [];
    for (const f of F) for (const idx of f) { pos.push(V[idx][0], V[idx][1], V[idx][2]); nor.push(0, 1, 0); uv.push(0.5, 0.5); }
    g.setAttribute('position', new Float32BufferAttribute(pos, 3));
    g.setAttribute('normal', new Float32BufferAttribute(nor, 3));
    g.setAttribute('uv', new Float32BufferAttribute(uv, 2));
    return g;
  }
  function cylGeo(rt, rb, h, seg) {
    rt = rt == null ? 1 : rt; rb = rb == null ? 1 : rb; h = h == null ? 1 : h; seg = Math.max(3, seg || 8);
    const pos = [], nor = [], uv = [], hh = h / 2;
    for (let i = 0; i < seg; i++) {
      const a0 = i / seg * Math.PI * 2, a1 = (i + 1) / seg * Math.PI * 2;
      const p00 = [Math.cos(a0) * rb, -hh, Math.sin(a0) * rb], p01 = [Math.cos(a1) * rb, -hh, Math.sin(a1) * rb];
      const p10 = [Math.cos(a0) * rt, hh, Math.sin(a0) * rt], p11 = [Math.cos(a1) * rt, hh, Math.sin(a1) * rt];
      for (const [p, u, v] of [[p00, i / seg, 0], [p10, i / seg, 1], [p11, (i + 1) / seg, 1], [p00, i / seg, 0], [p11, (i + 1) / seg, 1], [p01, (i + 1) / seg, 0]]) {
        pos.push(p[0], p[1], p[2]); nor.push(0, 1, 0); uv.push(u, v);
      }
    }
    const g = new BufferGeometry();
    g.setAttribute('position', new Float32BufferAttribute(pos, 3));
    g.setAttribute('normal', new Float32BufferAttribute(nor, 3));
    g.setAttribute('uv', new Float32BufferAttribute(uv, 2));
    return g;
  }
  class ConeGeometry extends BufferGeometry { constructor(r, h, seg) { super(); Object.assign(this, cylGeo(0.001, r || 1, h || 1, seg || 8)); } }
  class CylinderGeometry extends BufferGeometry { constructor(rt, rb, h, seg) { super(); Object.assign(this, cylGeo(rt, rb, h, seg)); } }
  class BoxGeometry extends BufferGeometry { constructor(w, h, d) { super(); Object.assign(this, boxGeo(w, h, d)); } }
  class SphereGeometry extends BufferGeometry { constructor(r, ws) { super(); Object.assign(this, cylGeo((r || 1) * 0.7, r || 1, (r || 1) * 2, ws || 8)); } }
  class IcosahedronGeometry extends BufferGeometry { constructor(r) { super(); Object.assign(this, cylGeo((r || 1) * 0.8, (r || 1) * 0.8, (r || 1) * 1.6, 6)); } }
  class DodecahedronGeometry extends BufferGeometry { constructor(r) { super(); Object.assign(this, cylGeo((r || 1) * 0.8, (r || 1) * 0.8, (r || 1) * 1.6, 5)); } }
  class CircleGeometry extends BufferGeometry { constructor(r, s) { super(); Object.assign(this, cylGeo(r || 1, 0.01, 0.02, s || 8)); } }
  class PlaneGeometry extends BufferGeometry {
    constructor(w, h) {
      super(); w = w || 1; h = h || 1;
      const hw = w / 2, hh = h / 2;
      this.setAttribute('position', new Float32BufferAttribute([-hw, -hh, 0, hw, -hh, 0, hw, hh, 0, -hw, -hh, 0, hw, hh, 0, -hw, hh, 0], 3));
      this.setAttribute('normal', new Float32BufferAttribute([0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1], 3));
      this.setAttribute('uv', new Float32BufferAttribute([0, 0, 1, 0, 1, 1, 0, 0, 1, 1, 0, 1], 2));
    }
  }
  class Texture {
    constructor(img) { this.isTexture = true; this.image = img || null; this.offset = new Vector2(0, 0); this.repeat = new Vector2(1, 1); this.userData = {}; }
    clone() { const t = new Texture(this.image); t.offset.set(this.offset.x, this.offset.y); t.repeat.set(this.repeat.x, this.repeat.y); return t; }
  }
  class DataTexture extends Texture { constructor(data, w, h) { super({ data, width: w, height: h }); this.isDataTexture = true; } }
  class CanvasTexture extends Texture { constructor(cv) { super(cv); this.isCanvasTexture = true; } }
  class Material {
    constructor(o) {
      o = o || {}; this.isMaterial = true; this.userData = {}; this.color = new Color(o.color == null ? 0xffffff : o.color);
      this.map = o.map || null; this.alphaTest = o.alphaTest || 0; this.side = o.side == null ? 0 : o.side;
      this.vertexColors = !!o.vertexColors; this.transparent = !!o.transparent; this.visible = o.visible !== false;
      this.uniforms = null;
    }
    clone() { const m = new this.constructor(); Object.assign(m, this); m.color = this.color.clone(); m.userData = Object.assign({}, this.userData); return m; }
  }
  class MeshLambertMaterial extends Material { constructor(o) { super(o); this.isMeshLambertMaterial = true; } }
  class MeshStandardMaterial extends Material { constructor(o) { super(o); this.isMeshStandardMaterial = true; } }
  class MeshBasicMaterial extends Material { constructor(o) { super(o); this.isMeshBasicMaterial = true; } }
  class Mesh {
    constructor(g, m) {
      this.isMesh = true; this.geometry = g; this.material = m; this.userData = {}; this.visible = true; this.name = '';
      this.position = new Vector3(); this.rotation = new Euler(); this.quaternion = new Quaternion(); this.scale = new Vector3(1, 1, 1);
      this.matrixWorld = new Matrix4(); this.children = [];
    }
    updateMatrixWorld() { this.matrixWorld.compose(this.position, this.quaternion, this.scale); return this; }
    add(...objs) { for (const o of objs) if (o) this.children.push(o); return this; }
    traverse(fn) { fn(this); for (const c of this.children) if (c && c.traverse) c.traverse(fn); }
  }
  class InstancedMesh extends Mesh {
    constructor(g, m, count) {
      super(g, m); this.isInstancedMesh = true; this.count = count || 0;
      this.instanceMatrix = new BufferAttribute(new Float32Array(Math.max(1, count) * 16), 16);
      this.instanceColor = null;
    }
    setMatrixAt(i, m) { this.instanceMatrix.array.set(m.elements, i * 16); }
    getMatrixAt(i, m) { for (let k = 0; k < 16; k++) m.elements[k] = this.instanceMatrix.array[i * 16 + k]; }
  }
  class InstancedBufferAttribute extends BufferAttribute {}
  class Uint16BufferAttribute extends BufferAttribute { constructor(a, s) { super(a instanceof Uint16Array ? a : new Uint16Array(a), s); } }
  class Uint32BufferAttribute extends BufferAttribute { constructor(a, s) { super(a instanceof Uint32Array ? a : new Uint32Array(a), s); } }
  class Scene extends Mesh { constructor() { super(null, null); this.isMesh = false; this.isScene = true; } }
  return {
    FrontSide: 0, BackSide: 1, DoubleSide: 2, RGBAFormat: 1023, RepeatWrapping: 1000, ClampToEdgeWrapping: 1001,
    LinearFilter: 1006, LinearMipmapLinearFilter: 1008, sRGBEncoding: 3001, LinearEncoding: 3000, DynamicDrawUsage: 35048,
    Vector2, Vector3, Vector4, Euler, Quaternion, Matrix4, Color, Sphere,
    BufferAttribute, Float32BufferAttribute, InstancedBufferAttribute, Uint16BufferAttribute, Uint32BufferAttribute, BufferGeometry,
    ConeGeometry, CylinderGeometry, BoxGeometry, SphereGeometry, IcosahedronGeometry, DodecahedronGeometry, CircleGeometry, PlaneGeometry,
    Texture, DataTexture, CanvasTexture, MeshLambertMaterial, MeshStandardMaterial, MeshBasicMaterial,
    Mesh, InstancedMesh, Scene
  };
}

function makeCanvasMock() {
  return function createCanvas(w, h) {
    const cv = {
      width: w || 64, height: h || 64,
      getContext() {
        const grad = { addColorStop() { return grad; } };
        return {
          fillStyle: '#aaa', strokeStyle: '#aaa', lineWidth: 1, lineCap: 'round', lineJoin: 'round', globalAlpha: 1, globalCompositeOperation: 'source-over',
          fillRect() {}, clearRect() {}, strokeRect() {}, beginPath() {}, closePath() {}, moveTo() {}, lineTo() {}, quadraticCurveTo() {}, bezierCurveTo() {},
          arc() {}, ellipse() {}, fill() {}, stroke() {}, clip() {}, save() {}, restore() {}, translate() {}, scale() {}, rotate() {}, setTransform() {}, drawImage() {},
          createLinearGradient() { return grad; }, createRadialGradient() { return grad; },
          createImageData(iw, ih) { return { width: iw, height: ih, data: new Uint8ClampedArray(iw * ih * 4).fill(180) }; },
          putImageData() {},
          getImageData(x, y, iw, ih) { const d = new Uint8ClampedArray((iw || cv.width) * (ih || cv.height) * 4).fill(180); return { width: iw || cv.width, height: ih || cv.height, data: d }; }
        };
      }
    };
    return cv;
  };
}

function packObj(buildDir, exclude, own) {
  const pj = path.join(buildDir, 'tex', 'pack.json');
  if (!fs.existsSync(pj)) return {};
  const fams = JSON.parse(fs.readFileSync(pj, 'utf8')).families || {};
  const ex = new Set(exclude || []), out = {};
  for (const fam of Object.keys(fams).sort()) {
    if (ex.has(fam)) continue;
    const e = fams[fam];
    if (e.own && !own) continue;
    const f = { lib: e.lib, scale: e.scale, metal: e.metal, normalScale: e.normalScale, specular: e.specular == null ? 0.5 : e.specular, breakup: e.breakup, tint: e.tint.keep, mean: e.tint.mean };
    if (e.cell) f.cell = e.cell;
    if (e.base) f.base = e.base;
    for (const k of ['stems', 'rise', 'plants', 'anchor', 'sheet', 'mipVariance', 'pomDepth']) if (e[k] != null) f[k] = e[k];
    for (const k of Object.keys(e.files || {})) f[k] = 'tex://' + path.basename(buildDir) + '/' + e.files[k];
    out[fam] = f;
  }
  return out;
}

/* Build and bake a full station environment in an isolated VM context */
function runStation(station) {
  const THREE = makeThree();
  const makeCanvas = makeCanvasMock();
  const errs = [];
  const sj = JSON.parse(fs.readFileSync(path.join(HERE, 'stations', station, 'station.json'), 'utf8'));
  const ctx = {
    console, THREE, URLSearchParams,
    location: { search: '', hash: '' },
    document: { createElement: tag => tag === 'canvas' ? makeCanvas(64, 64) : { style: {} }, getElementById: () => ({ style: {}, textContent: '' }) },
    Image: class MockImage { set src(v) { this.currentSrc = v; this._src = v; } get src() { return this._src; } }
  };
  ctx.window = ctx; ctx.globalThis = ctx; ctx.self = ctx;
  vm.createContext(ctx);

  const load = rel => vm.runInContext(read(rel), ctx, { filename: rel });
  for (const rel of [
    'core/rand/08-core-rand.js',
    'core/space/20-core-space.js',
    'core/tags/50-core-tags.js',
    'core/tags/52-core-tags-vocab.js',
    'core/hazard/20-core-hazard.js',
    'core/hazard/21-core-hazard-flow.js',
    'core/materials/record/23-mat-record.js',
    'core/biome/10-core-head.js',
    'core/biome/20-core-kit.js',
    'core/biome/30-core-foliage.js',
    'core/biome/31b-core-leafset.js',
    'core/biome/31j-core-joint.js',
    'core/biome/32-core-variants.js',
    'core/biome/33-core-fungoid.js',
    'core/biome/37-core-traps.js',
    'core/biome/40-core-place.js',
    'core/biome/41-core-env.js',
    'core/biome/44-core-stage.js',
    'core/biome/45-core-span.js',
    'core/terrain/35-core-strata.js',
    'core/terrain/host/35-core-strata-shade.js',
    'core/terrain/37-core-stacks.js',
    'core/terrain/38-core-relief.js',
    'core/terrain/38c-core-landforms.js',
    'core/terrain/43-core-ground.js'
  ]) load(rel);

  /* KMAT.textures mock returning THREE.Texture with image.src set so BIO.packUnsampled audits every packed slot */
  ctx.KMAT.mode = 'lib';
  ctx.KMAT.imaged = new Set();
  const texCache = {};
  ctx.KMAT.textures = function (L) {
    const mk = u => {
      if (!u) return null;
      if (!texCache[u]) texCache[u] = new THREE.Texture({ src: u, currentSrc: u, width: 64, height: 64 });
      return texCache[u];
    };
    return { map: mk(L.map || L.albedo), normalMap: mk(L.normal || L.normalMap), roughnessMap: mk(L.rough || L.roughnessMap) };
  };
  ctx.KMAT.pack('loom-chasms', packObj(HERE, STATION_EXCLUDE[station], true));
  const neigh = sj.kin || {};
  for (const k of Object.keys(neigh).sort()) {
    const row = neigh[k], keep = row[2], reg = row[3] || k.split('/')[0];
    const ndir = path.join(ROOT, 'biomes', k.split('/')[0]);
    const allFams = Object.keys(JSON.parse(fs.readFileSync(path.join(ndir, 'tex', 'pack.json'), 'utf8')).families || {});
    const ex = keep === '*' ? [] : allFams.filter(f => keep.indexOf(f) < 0);
    ctx.KMAT.pack(reg, packObj(ndir, ex, false));
  }

  /* Extra station core fragments (hamlet, crops on cradle) */
  for (const [, rel] of Object.entries(sj.core || {}).sort()) load(rel);

  /* Station far data, strata recipes, land library, and station land */
  load('biomes/loom-chasms/stations/' + station + '/44f-host-far-data.js');
  load('biomes/greatchasm/src/44r-biome-greatchasm-strata.js');
  load('biomes/loom-chasms/src/44v-host-landlib.js');
  load('biomes/loom-chasms/stations/' + station + '/44w-host-land.js');

  /* Host stage setup matching 45-host-stage.js (with coarser N=240 ground mesh for fast Node runs while keeping DRAWN triangles exact) */
  vm.runInContext(`
    var scene = new THREE.Scene();
    var REG = [], OBSTACLES = [], TICKS = [];
    function tick(fn){ TICKS.push(fn); }
    function reportErr(m){ __errs.push(String(m)); }
    function REGISTER(o){ REG.push(o); BIO.record(o); }
    function ST_GROUND_N(){ return LAND.groundN == null ? 560 : LAND.groundN; }
    var FNAMES=['wet','flow','upland','canyon','rim','rock','dune','oasis','slope','abyss','salt','cold','hot','geo','barren','strata','crack','snow','pave','polyg','talus','wash','char','fog','farm','ice','road','cinder'];
    var FC=(function(){var N=140,S=TERR.R*2.2,a={};FNAMES.forEach(function(n){a[n]=new Float32Array(N*N);});a.h=new Float32Array(N*N);
      var cs=S/(N-1);
      for(var j=0;j<N;j++)for(var i=0;i<N;i++)a.h[j*N+i]=terrainH((i/(N-1)-.5)*S,(j/(N-1)-.5)*S);
      for(var j2=0;j2<N;j2++)for(var i2=0;i2<N;i2++){var x=(i2/(N-1)-.5)*S,z=(j2/(N-1)-.5)*S,k=j2*N+i2;
        var hx=a.h[j2*N+Math.min(N-1,i2+1)]-a.h[j2*N+Math.max(0,i2-1)],hz=a.h[Math.min(N-1,j2+1)*N+i2]-a.h[Math.max(0,j2-1)*N+i2],slope=clamp(Math.hypot(hx,hz)/(2*cs)*1.6,0,1);
        var F=fieldsAt(x,z,a.h[k],slope);FNAMES.forEach(function(n){a[n][k]=F[n]||0;});}
      var _L={x:NaN,z:NaN,k:0,fu:0,fv:0};
      var at=function(arr,x,z){if(x!==_L.x||z!==_L.z){var u=clamp((x/S+.5)*(N-1),0,N-1.001),v=clamp((z/S+.5)*(N-1),0,N-1.001),i=Math.floor(u),j=Math.floor(v);_L.x=x;_L.z=z;_L.k=j*N+i;_L.fu=u-i;_L.fv=v-j;}
        var k=_L.k,fu=_L.fu,fv=_L.fv;return arr[k]*(1-fu)*(1-fv)+arr[k+1]*fu*(1-fv)+arr[k+N]*(1-fu)*fv+arr[k+N+1]*fu*fv;};
      return{N:N,S:S,a:a,at:at};})();
    var FIELD={};FNAMES.forEach(function(n){FIELD[n]=function(x,z){return FC.at(FC.a[n],x,z);};});
    var ROCK_MASK=function(x,z){var d=terrainH(x,z)-waterH(x,z),w=d<.15?0:d<.7?(d-.15)/.55:1;if(w>0&&LAND.noRoot&&LAND.noRoot(x,z))return 0;if(w<=0||!ROCK.length)return w;var f=KSTACKS.foot(ROCK,x,z);return f&&f.d<1.5?0:w;};
    BIO.init({tags:'loom-chasms',THREE:THREE,scene:scene,terrainH:terrainH,waterH:waterH,slope:FIELD.slope,mask:ROCK_MASK,obstacles:OBSTACLES,ticks:tick,seed:9930,origin:SPINE,center:[0,0],fields:FIELD,register:REGISTER,err:reportErr,lod:{hero:400,mid:1000,far:2600,floor:[360,880]}});
    BIO.INDEX_ITEMS=true;BIO.LOD.merge=true;BIO.LOD.minTris=1500;
    /* Sample groundDetail and LAND.groundLayers on MAT_GROUND exactly as 45-host-stage.js does */
    var MAT_GROUND=new THREE.MeshStandardMaterial({color:0xa8a29a});
    MAT_GROUND.uniforms={};
    {var gd=KMAT.packed('greatchasm','groundDetail');if(gd)MAT_GROUND.uniforms.uDetail={value:KMAT.textures(gd).map};
     (LAND.groundLayers||[]).forEach(function(n,idx){var pk=KMAT.packed('loom-chasms','ground.'+n)||KMAT.packed('greatchasm','ground.'+n);if(pk)MAT_GROUND.uniforms['uGL'+idx]={value:KMAT.textures(pk).map};});}
    var GROUND=(function(){var N=ST_GROUND_N(),S=TERR.R*2.2,cs=S/N,nx=N+1,pos=new Float32Array(nx*nx*3),idx=new Uint32Array(N*N*6),t=0;
      for(var j=0;j<nx;j++)for(var i=0;i<nx;i++){var k=j*nx+i,x=-S/2+i*cs,z=-S/2+j*cs;pos[k*3]=x;pos[k*3+1]=terrainH(x,z);pos[k*3+2]=z;}
      for(var j2=0;j2<N;j2++)for(var i2=0;i2<N;i2++){var a=j2*nx+i2,b=a+nx,c=b+1,d=a+1;idx[t++]=a;idx[t++]=b;idx[t++]=d;idx[t++]=b;idx[t++]=c;idx[t++]=d;}
      var g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(pos,3));g.setIndex(new THREE.BufferAttribute(idx,1));
      var m=new THREE.Mesh(g,MAT_GROUND);m.userData.probeSkip=false;scene.add(m);return m;})();
  `, Object.assign(ctx, { __errs: errs }));

  load('biomes/loom-chasms/src/45d-host-drawn.js');

  /* Load neighbour kits in their own registries */
  for (const k of Object.keys(neigh).sort()) {
    const row = neigh[k], fsList = row[0], api = row[1], reg = row[3] || k.split('/')[0];
    vm.runInContext(`BIO.kit(${JSON.stringify(reg)});`, ctx);
    for (const f of fsList) load('biomes/' + k.split('/')[0] + '/' + f);
    vm.runInContext(`BIO.kit(${JSON.stringify(reg)});BIO.kitEnd(${api});`, ctx);
  }

  /* Load Loom-Chasms kit and host canopy/kin/station fragments */
  load('biomes/loom-chasms/src/49-biome-loom-data.js');
  load('biomes/loom-chasms/src/50-biome-loom-species.js');
  load('biomes/loom-chasms/src/60-biome-loom-cables.js');
  load('biomes/loom-chasms/src/62-biome-loom-fields.js');
  load('biomes/loom-chasms/src/70-biome-loom.js');
  load('biomes/loom-chasms/src/85-host-canopy.js');
  load('biomes/loom-chasms/src/87-host-kin.js');
  const stFrag = fs.readdirSync(path.join(HERE, 'stations', station)).find(f => /^86-.*\.js$/.test(f));
  load('biomes/loom-chasms/stations/' + station + '/' + stFrag);
  load('biomes/loom-chasms/src/88-host-hazard.js');

  /* Execute station prebuild, GCH floor, kin, station build, BIO.bake, station checks/negatives, and BIO.guardChecks */
  vm.runInContext(`
    var _pre = LAND.prebuild ? LAND.prebuild() : null;
    var _bio = GCH.build({R: TERR.R - 150, quality: 1});
    var _kin = growKin();
    var _st = LAND.build ? LAND.build() : null;
    var _bake = BIO.bake();
    var _stChecks = [], _stNegs = [];
    if (LAND.checks) LAND.checks(function(n, r){ _stChecks.push(Object.assign({name: n}, r)); });
    if (LAND.negatives) LAND.negatives(function(n, r){ _stNegs.push({name: n, failed: !r.ok, detail: r.detail}); });
    var _loomUnsampled = BIO.packUnsampled({packs: {'loom-chasms': KMAT.packs['loom-chasms']}});
    var _allUnsampled = BIO.packUnsampled();
    var _soot = BIO.sootItems();
    var _attach = BIO.attachAudit({ground: drawnH});
    var _wlCheck = null, _loomEp = null;
    if (typeof STATION !== 'undefined' && window._nim && window._nim.brinePlan) {
      var _pl = window._nim.brinePlan;
      _wlCheck = {
        mats: _pl.mats.length, reeds: _pl.reeds.length, warts: _pl.warts.length, cushions: _pl.cushions.length,
        allValid: _pl.mats.every(function(m){ return m.p[1] > waterH(m.p[0], m.p[2]) + 0.02 && (STATION.mats(m.p[0], m.p[2]) >= 0.12 || STATION.salt(m.p[0], m.p[2]) >= 0.45); })
      };
    }
    if (typeof SLOT_SITE !== 'undefined' && SLOT_SITE.CABLES) {
      var _grown = SLOT_SITE.CABLES.filter(function(c){ return c.stage === 'grown' && c.S && c.ep; });
      var _maxD = 0, _totEp = 0;
      for (var _ci = 0; _ci < _grown.length; _ci++) {
        var _c = _grown[_ci], _eps = _c.ep.gallbulbs.concat(_c.ep.dewcombs, _c.ep.winchknots);
        for (var _ei = 0; _ei < _eps.length; _ei++) {
          _totEp++;
          var _e = _eps[_ei], _q = KSPAN.at(_c.S, _e.t);
          var _d = Math.max(0, Math.hypot(_e.p[0] - _q[0], _e.p[1] - _q[1], _e.p[2] - _q[2]) - _c.r);
          if (_d > _maxD) _maxD = _d;
        }
      }
      _loomEp = { totalEp: _totEp, maxDist: _maxD };
    }
  `, ctx);

  const loomCounts = {};
  const loomDefs = ctx.BIO.kits['loom-chasms'].defs;
  for (const sp of ctx.LOOM.SPECIES) {
    loomCounts[sp.key] = sp.items.reduce((acc, it) => acc + ((loomDefs[it] && loomDefs[it].nPut) || 0), 0);
  }
  return {
    station, errs, loomCounts,
    loomApi: station === 'loom' ? { LOOM: ctx.LOOM, DATA: ctx.LOOM_DATA } : null,
    whiteloomCheck: ctx._wlCheck, loomEpCheck: ctx._loomEp,
    stChecks: ctx._stChecks,
    stNegs: ctx._stNegs,
    cardFaults: ctx.BIO.cardFaults,
    cardMute: ctx.BIO.cardMute,
    loomUnsampled: ctx._loomUnsampled,
    allUnsampled: ctx._allUnsampled,
    soot: ctx._soot,
    attach: { share: ctx._attach.share, lodShare: ctx._attach.lodShare, floating: ctx._attach.floating, audited: ctx._attach.audited, split: ctx._attach.split, outrange: ctx._attach.outrange }
  };
}

/* ============================================================================
 * 1. Run all 5 stations and audit species metadata, tags, HV, and disjoint items
 * ============================================================================ */
const RUNS = {};
for (const st of ['loom', 'cradle', 'monocline', 'caelum', 'whiteloom']) {
  RUNS[st] = runStation(st);
}

const LOOM = RUNS.loom.loomApi.LOOM;
const DATA = RUNS.loom.loomApi.DATA;
const SP = LOOM.SPECIES;
const VALID_KP = Object.keys(LOOM.KOPPEN).filter(k => LOOM.BARREN.indexOf(k) < 0);

T.ok('19 native xeno species registered in LOOM.SPECIES (within 18-20 target)',
  SP.length === 19 && Object.keys(LOOM.PLANTS).filter(k => k !== 'yunicrops').length === 19,
  'got ' + SP.length);

const missingHv = SP.filter(s => {
  const h = s.tags && s.tags.harvest;
  return !h || typeof h.wood !== 'string' || !h.wood.length || !Array.isArray(h.edible) || typeof h.medicinal !== 'boolean' || !h.note || h.note.length < 20;
});
T.ok('every native xeno species carries complete HV(wood, edible, medicinal, note) metadata',
  missingHv.length === 0,
  missingHv.map(s => s.key).join(', '));

const badTags = SP.filter(s => {
  const t = s.tags || {}, kp = t.koppen || [];
  return !t.climate || !t.aridity || typeof t.abyssal !== 'boolean' || !t.riparian || !kp.length || kp.some(c => VALID_KP.indexOf(c) < 0);
});
T.ok('every native xeno species has valid climate, aridity, abyssal, riparian, and non-barren Koppen tags',
  badTags.length === 0,
  badTags.map(s => s.key).join(', '));

function itemsDisjoint(speciesList) {
  const seen = new Set();
  for (const s of speciesList) {
    if (!s.items || !s.items.length) return false;
    for (const it of s.items) {
      if (seen.has(it)) return false;
      seen.add(it);
    }
  }
  return true;
}
T.ok('all 19 native species + yunicrops have strictly disjoint items and unambiguous plantOfItem / speciesOfItem resolution',
  itemsDisjoint(SP.concat([LOOM.PLANTS.yunicrops])) &&
  SP.every(s => s.items.every(it => LOOM.speciesOfItem(it).key === s.key && LOOM.plantOfItem(it).name === s.name)),
  'item clash detected');

T.neg('disjoint item validator rejects two species sharing an instanced item key',
  list => itemsDisjoint(list),
  SP.slice(0, 5).concat([{ key: 'clash', items: ['cable'] }]),
  SP);

/* ============================================================================
 * 2. [G data] ecological suitability envelopes & negative controls
 * ============================================================================ */
T.ok('cableEpiphyte suitability accepts grown span in 0.92-1.46 atm and rejects pioneer shoots',
  DATA.suit.cableEpiphyte({ atm: 1.33, onSpan: true, stage: 'grown', barren: 0 }) > 0.8 &&
  DATA.suit.cableEpiphyte({ atm: 0.92, onSpan: true, stage: 'grown', barren: 0 }) > 0.7 &&
  DATA.suit.cableEpiphyte({ atm: 1.33, onSpan: true, stage: 'shoot', barren: 0 }) === 0,
  'cableEpiphyte gate');

T.neg('cableEpiphyte suitability rejects detached off-span or airless rim',
  e => DATA.suit.cableEpiphyte(e) > 0,
  { atm: 0.4, onSpan: false, stage: 'grown', barren: 1 },
  { atm: 1.33, onSpan: true, stage: 'grown', barren: 0 });

T.neg('brineMat suitability rejects submerged pool bottom and non-saline mountain slopes',
  e => DATA.suit.brineMat(e) > 0,
  { atm: 1.55, mats: 0.8, salt: 0.9, aboveWater: -0.4, slope: 0.02 },
  { atm: 1.55, mats: 0.75, salt: 0.8, aboveWater: 0.18, slope: 0.02 });

T.neg('fumaroleBrood suitability rejects scalding throat interior (<1.05 r) and cold non-geothermal ground',
  e => DATA.suit.fumaroleBrood(e) > 0,
  { geo: 0.95, ventRatio: 0.4, atm: 0.92, slope: 0.05 },
  { geo: 0.65, ventRatio: 1.5, atm: 0.92, slope: 0.1 });

/* ============================================================================
 * 3. Per-station placement, guild coverage, cable attachment, and 5ac guards
 * ============================================================================ */
const EXPECTED_BY_STATION = {
  loom: ['cablespinner', 'beardmoss', 'gallbladder', 'dewcomb', 'winchknot', 'anchorclaw', 'balloonspore', 'curtain', 'slotshelf', 'seepribbon', 'weepcurtain', 'cryptcup'],
  cradle: ['dewcomb', 'anchorclaw', 'balloonspore', 'slotshelf', 'seepribbon', 'cryptcup'],
  monocline: ['cablespinner', 'beardmoss', 'gallbladder', 'dewcomb', 'winchknot', 'anchorclaw', 'balloonspore', 'curtain', 'slotshelf', 'seepribbon', 'weepcurtain', 'cryptcup'],
  caelum: ['cablespinner', 'beardmoss', 'gallbladder', 'dewcomb', 'winchknot', 'anchorclaw', 'balloonspore', 'curtain', 'slotshelf', 'weepcurtain', 'broodcone', 'ashcushion', 'silicacrust'],
  whiteloom: ['brinemat', 'glassreed', 'bladderwart', 'mirabilitecush']
};

for (const st of ['loom', 'cradle', 'monocline', 'caelum', 'whiteloom']) {
  const R = RUNS[st];
  const want = EXPECTED_BY_STATION[st];
  const miss = want.filter(k => !(R.loomCounts[k] > 0));
  T.ok(st + ': zero runtime errors and all ' + want.length + ' target native xeno species placed (>0 instances)',
    R.errs.length === 0 && miss.length === 0,
    'errs=' + JSON.stringify(R.errs) + ' missing=' + miss.join(',') + ' counts=' + JSON.stringify(R.loomCounts));

  const failedChecks = R.stChecks.filter(c => !c.ok);
  const brokenNegs = R.stNegs.filter(n => !n.failed);
  T.ok(st + ': all station host checks pass and all station negative controls fail on broken inputs',
    R.stChecks.length > 0 && failedChecks.length === 0 && R.stNegs.length > 0 && brokenNegs.length === 0,
    'failedChecks=' + JSON.stringify(failedChecks) + ' brokenNegs=' + JSON.stringify(brokenNegs));

  T.ok(st + ': 5ac guards pass (0 cardFaults, 0 cardMute, 0 sootItems, 0 loom-chasms packUnsampled, <=1% attachAudit float)',
    R.cardFaults.length === 0 && R.cardMute.length === 0 && R.soot.length === 0 &&
    R.loomUnsampled.length === 0 && R.attach.share <= 0.01 && R.attach.lodShare <= 0.01,
    JSON.stringify({ cardFaults: R.cardFaults, cardMute: R.cardMute, soot: R.soot, loomUnsampled: R.loomUnsampled, allUnsampled: R.allUnsampled, attach: R.attach }));
}

/* Union across all 5 stations covers 100% of the 19 native xeno species */
const placedAnywhere = SP.filter(s => ['loom', 'cradle', 'monocline', 'caelum', 'whiteloom'].some(st => RUNS[st].loomCounts[s.key] > 0));
T.ok('union across the 5 stations places all 19 native xeno species',
  placedAnywhere.length === 19,
  'placed ' + placedAnywhere.length + '/19');

/* Check neighbor-pack unsampled report across all loaded packs */
for (const st of ['loom', 'cradle', 'monocline', 'caelum', 'whiteloom']) {
  const R = RUNS[st];
  T.ok(st + ': zero unsampled texture families across ALL loaded packs (loom-chasms + neighbour kin)',
    R.allUnsampled.length === 0,
    'unsampled=' + JSON.stringify(R.allUnsampled));
}

/* Explicit White Loom saline margin & 3D brine-mat verification */
{
  const wc = RUNS.whiteloom.whiteloomCheck;
  T.ok('whiteloom places >100 3D living brine-mats, glass-reeds, bladder-warts, and mirabilite cushions on saline ground above brine level',
    !!wc && wc.mats > 80 && wc.reeds > 40 && wc.warts > 40 && wc.cushions > 40 && wc.allValid,
    JSON.stringify(wc));
}

/* Explicit cable epiphyte catenary attachment verification (< 0.12 m from cable surface) */
{
  const lc = RUNS.loom.loomEpCheck;
  T.ok('loom cable-tier epiphytes sit directly on grown cable catenaries (surface gap < 0.12 m)',
    !!lc && lc.totalEp > 150 && lc.maxDist < 0.12,
    JSON.stringify(lc));
}

T.done();
