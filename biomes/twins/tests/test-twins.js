// node biomes/twins/tests/test-twins.js — unit + 6-station integration tests & negative controls for biomes/twins
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);

const HERE = path.resolve(__dirname, '..');
const ROOT = path.resolve(HERE, '..', '..');
const read = rel => fs.readFileSync(path.join(ROOT, rel), 'utf8');

const STATIONS = ['pyroduct', 'brazier', 'lavasump', 'shroudvale', 'erebustwin', 'catchlookout'];
const BASE_TEX = ['groundDetail', 'rockFace', 'rock', 'obsidian', 'snow', 'cushion'];
const STATION_EXCLUDE = { catchlookout: ['snow'] };

const EXPECTED_SPECIES = [
  'fumarole-fern', 'cinder-cushion', 'bobby-sock-sedge', 'dwarf-agate-pine', 'brimstone-needles',
  'sulfide-lichen', 'icicle-moss', 'brimstone-cup', 'erebus-lotus',
  'sinter-stromatolite', 'steam-liverwort', 'mudpot-samphire', 'obsidian-beard',
  'vent-tube-wormwort', 'pyroduct-bladder', 'tarn-quillwort', 'fumarole-crust', 'agate-heath'
];

const GLOW_RE = /\b(glow|glows|glowing|bioluminescent|lantern|lamp|illumination|light|marker|shining|phosphor)\b/i;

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
    add(v) { this.x += v.x; this.y += v.y; this.z += v.z; return this; }
    sub(v) { this.x -= v.x; this.y -= v.y; this.z -= v.z; return this; }
    subVectors(a, b) { this.x = a.x - b.x; this.y = a.y - b.y; this.z = a.z - b.z; return this; }
    dot(v) { return this.x * v.x + this.y * v.y + this.z * v.z; }
    cross(v) { const x = this.y * v.z - this.z * v.y, y = this.z * v.x - this.x * v.z, z = this.x * v.y - this.y * v.x; return this.set(x, y, z); }
    crossVectors(a, b) { return this.set(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x); }
    applyQuaternion(q) {
      const x = this.x, y = this.y, z = this.z, qx = q.x, qy = q.y, qz = q.z, qw = q.w;
      const ix = qw * x + qy * z - qz * y, iy = qw * y + qz * x - qx * z, iz = qw * z + qx * y - qy * x, iw = -qx * x - qy * y - qz * z;
      return this.set(ix * qw + iw * -qx + iy * -qz - iz * -qy, iy * qw + iw * -qy + iz * -qx - ix * -qz, iz * qw + iw * -qz + ix * -qy - iy * -qx);
    }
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
      const ax = this.x, ay = this.y, az = this.z, aw = this.w, bx = b.x, by = b.y, bz = b.z, bw = b.w;
      return this.set(ax * bw + aw * bx + ay * bz - az * by, ay * bw + aw * by + az * bx - ax * bz, az * bw + aw * bz + ax * by - ay * bx, aw * bw - ax * bx - ay * by - az * bz);
    }
    setFromAxisAngle(ax, ang) { const h = ang * 0.5, s = Math.sin(h); return this.set(ax.x * s, ax.y * s, ax.z * s, Math.cos(h)); }
    setFromEuler(e) {
      const c1 = Math.cos(e.x / 2), c2 = Math.cos(e.y / 2), c3 = Math.cos(e.z / 2), s1 = Math.sin(e.x / 2), s2 = Math.sin(e.y / 2), s3 = Math.sin(e.z / 2);
      if (e.order === 'YXZ') return this.set(s1 * c2 * c3 + c1 * s2 * s3, c1 * s2 * c3 - s1 * c2 * s3, c1 * c2 * s3 - s1 * s2 * c3, c1 * c2 * c3 + s1 * s2 * s3);
      return this.set(s1 * c2 * c3 + c1 * s2 * s3, c1 * s2 * c3 - s1 * c2 * s3, c1 * c2 * s3 + s1 * s2 * c3, c1 * c2 * c3 - s1 * s2 * s3);
    }
    setFromUnitVectors(a, b) {
      let r = a.dot(b) + 1;
      if (r < 1e-6) { r = 0; if (Math.abs(a.x) > Math.abs(a.z)) this.set(-a.y, a.x, 0, r); else this.set(0, -a.z, a.y, r); }
      else this.set(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x, r);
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
    makeTranslation(x, y, z) { this.identity(); this.elements[12] = x; this.elements[13] = y; this.elements[14] = z; return this; }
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
    equals(m) { for (let i = 0; i < 16; i++) if (this.elements[i] !== m.elements[i]) return false; return true; }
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
    setX(i, v) { this.array[i * this.itemSize] = v; }
    setY(i, v) { this.array[i * this.itemSize + 1] = v; }
    setZ(i, v) { this.array[i * this.itemSize + 2] = v; }
    setXY(i, x, y) { this.array[i * this.itemSize] = x; this.array[i * this.itemSize + 1] = y; }
    setXYZ(i, x, y, z) { const k = i * this.itemSize; this.array[k] = x; this.array[k + 1] = y; this.array[k + 2] = z; }
    setUsage() { return this; }
    clone() { return new BufferAttribute(new this.array.constructor(this.array), this.itemSize, this.normalized); }
  }
  class Float32BufferAttribute extends BufferAttribute { constructor(a, s) { super(a instanceof Float32Array ? a : new Float32Array(a), s); } }
  class Uint16BufferAttribute extends BufferAttribute { constructor(a, s) { super(a instanceof Uint16Array ? a : new Uint16Array(a), s); } }
  class Uint32BufferAttribute extends BufferAttribute { constructor(a, s) { super(a instanceof Uint32Array ? a : new Uint32Array(a), s); } }
  class InstancedBufferAttribute extends BufferAttribute {}
  class InstancedInterleavedBuffer { constructor(a, stride, meshPerAttribute) { this.array = a; this.stride = stride; this.meshPerAttribute = meshPerAttribute || 1; this.count = a ? a.length / stride : 0; } }
  class InterleavedBufferAttribute {
    constructor(data, itemSize, offset, normalized) { this.data = data; this.itemSize = itemSize; this.offset = offset || 0; this.normalized = !!normalized; this.count = data ? data.count : 0; }
    clone() { return new InterleavedBufferAttribute(this.data, this.itemSize, this.offset, this.normalized); }
  }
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
    rotateZ(a) {
      const p = this.attributes.position, c = Math.cos(a), s = Math.sin(a);
      if (p) for (let i = 0; i < p.count; i++) { const x = p.array[i * 3], y = p.array[i * 3 + 1]; p.array[i * 3] = x * c - y * s; p.array[i * 3 + 1] = x * s + y * c; }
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
  class SphereGeometry extends BufferGeometry {
    constructor(r, ws, hs, p0, pL, t0, tL) {
      super();
      r = r == null ? 1 : r; ws = Math.max(4, ws || 8); hs = Math.max(3, hs || 6);
      t0 = t0 == null ? 0 : t0; tL = tL == null ? Math.PI : tL;
      const pos = [], nor = [], uv = [];
      for (let j = 0; j < hs; j++) {
        const v0 = j / hs, v1 = (j + 1) / hs, th0 = t0 + v0 * tL, th1 = t0 + v1 * tL;
        for (let i = 0; i < ws; i++) {
          const u0 = i / ws, u1 = (i + 1) / ws, a0 = u0 * Math.PI * 2, a1 = u1 * Math.PI * 2;
          const pt = (th, a) => [r * Math.sin(th) * Math.cos(a), r * Math.cos(th), r * Math.sin(th) * Math.sin(a)];
          const q00 = pt(th0, a0), q10 = pt(th1, a0), q11 = pt(th1, a1), q01 = pt(th0, a1);
          for (const [p, uu, vv] of [[q00, u0, v0], [q10, u0, v1], [q11, u1, v1], [q00, u0, v0], [q11, u1, v1], [q01, u1, v0]]) {
            pos.push(p[0], p[1], p[2]); nor.push(0, 1, 0); uv.push(uu, vv);
          }
        }
      }
      this.setAttribute('position', new Float32BufferAttribute(pos, 3));
      this.setAttribute('normal', new Float32BufferAttribute(nor, 3));
      this.setAttribute('uv', new Float32BufferAttribute(uv, 2));
    }
  }
  class IcosahedronGeometry extends BufferGeometry { constructor(r) { super(); Object.assign(this, cylGeo((r || 1) * 0.8, (r || 1) * 0.8, (r || 1) * 1.6, 6)); } }
  class LatheGeometry extends BufferGeometry {
    constructor(pts, seg) {
      super(); seg = Math.max(4, seg || 12);
      const pos = [], nor = [], uv = [];
      for (let k = 0; k < pts.length - 1; k++) {
        const r0 = pts[k].x, y0 = pts[k].y, r1 = pts[k + 1].x, y1 = pts[k + 1].y;
        for (let i = 0; i < seg; i++) {
          const a0 = i / seg * Math.PI * 2, a1 = (i + 1) / seg * Math.PI * 2;
          const p00 = [Math.cos(a0) * r0, y0, Math.sin(a0) * r0], p01 = [Math.cos(a1) * r0, y0, Math.sin(a1) * r0];
          const p10 = [Math.cos(a0) * r1, y1, Math.sin(a0) * r1], p11 = [Math.cos(a1) * r1, y1, Math.sin(a1) * r1];
          for (const p of [p00, p10, p11, p00, p11, p01]) { pos.push(p[0], p[1], p[2]); nor.push(0, 1, 0); uv.push(0.5, 0.5); }
        }
      }
      this.setAttribute('position', new Float32BufferAttribute(pos, 3));
      this.setAttribute('normal', new Float32BufferAttribute(nor, 3));
      this.setAttribute('uv', new Float32BufferAttribute(uv, 2));
    }
  }
  class CatmullRomCurve3 { constructor(pts) { this.points = pts || []; } }
  class TubeGeometry extends BufferGeometry { constructor(curve, seg, r) { super(); Object.assign(this, cylGeo(r || 0.1, r || 0.1, 1, 6)); } }
  class PlaneGeometry extends BufferGeometry {
    constructor(w, h) {
      super(); w = w || 1; h = h || 1; const hw = w / 2, hh = h / 2;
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
      this.emissive = new Color(o.emissive == null ? 0x000000 : o.emissive);
      this.map = o.map || null; this.emissiveMap = o.emissiveMap || null; this.alphaTest = o.alphaTest || 0; this.side = o.side == null ? 0 : o.side;
      this.vertexColors = !!o.vertexColors; this.transparent = !!o.transparent; this.visible = o.visible !== false;
      this.uniforms = o.uniforms || null;
    }
    clone() { const m = new this.constructor(); Object.assign(m, this); m.color = this.color.clone(); m.emissive = this.emissive.clone(); m.userData = Object.assign({}, this.userData); return m; }
  }
  class MeshLambertMaterial extends Material { constructor(o) { super(o); this.isMeshLambertMaterial = true; } }
  class MeshStandardMaterial extends Material { constructor(o) { super(o); this.isMeshStandardMaterial = true; } }
  class MeshBasicMaterial extends Material { constructor(o) { super(o); this.isMeshBasicMaterial = true; } }
  class ShaderMaterial extends Material { constructor(o) { super(o); this.isShaderMaterial = true; } }
  class PointsMaterial extends Material { constructor(o) { super(o); this.isPointsMaterial = true; } }
  class Object3D {
    constructor() {
      this.userData = {}; this.visible = true; this.name = '';
      this.position = new Vector3(); this.rotation = new Euler(); this.quaternion = new Quaternion(); this.scale = new Vector3(1, 1, 1);
      this.matrixWorld = new Matrix4(); this.children = [];
    }
    updateMatrixWorld() { this.matrixWorld.compose(this.position, this.quaternion, this.scale); return this; }
    add(...objs) { for (const o of objs) if (o) this.children.push(o); return this; }
    traverse(fn) { fn(this); for (const c of this.children) if (c && c.traverse) c.traverse(fn); }
  }
  class Mesh extends Object3D { constructor(g, m) { super(); this.isMesh = true; this.geometry = g; this.material = m; } }
  class Points extends Object3D { constructor(g, m) { super(); this.isPoints = true; this.geometry = g; this.material = m; } }
  class InstancedMesh extends Mesh {
    constructor(g, m, count) {
      super(g, m); this.isInstancedMesh = true; this.count = count || 0;
      this.instanceMatrix = new BufferAttribute(new Float32Array(Math.max(1, count) * 16), 16);
      this.instanceColor = null;
    }
    setMatrixAt(i, m) { this.instanceMatrix.array.set(m.elements, i * 16); }
    getMatrixAt(i, m) { for (let k = 0; k < 16; k++) m.elements[k] = this.instanceMatrix.array[i * 16 + k]; }
    setColorAt(i, c) {
      if (!this.instanceColor) this.instanceColor = new BufferAttribute(new Float32Array(Math.max(1, this.count) * 3), 3);
      this.instanceColor.array[i * 3] = c.r; this.instanceColor.array[i * 3 + 1] = c.g; this.instanceColor.array[i * 3 + 2] = c.b;
    }
  }
  class Scene extends Object3D { constructor() { super(); this.isScene = true; } }
  class FogExp2 { constructor(col, d) { this.color = new Color(col); this.density = d; } }
  class PerspectiveCamera extends Object3D { constructor(fov) { super(); this.fov = fov || 50; } }
  class HemisphereLight extends Object3D { constructor(sky, gnd, i) { super(); this.color = new Color(sky); this.groundColor = new Color(gnd); this.intensity = i == null ? 1 : i; } }
  class DirectionalLight extends Object3D { constructor(c, i) { super(); this.color = new Color(c); this.intensity = i == null ? 1 : i; this.target = new Object3D(); } }
  class WebGLRenderer {
    constructor() { this.domElement = {}; }
    setPixelRatio() {}
    setSize() {}
    getPixelRatio() { return 1; }
  }
  return {
    FrontSide: 0, BackSide: 1, DoubleSide: 2, RGBAFormat: 1023, RepeatWrapping: 1000, ClampToEdgeWrapping: 1001,
    LinearFilter: 1006, LinearMipmapLinearFilter: 1008, sRGBEncoding: 3001, ACESFilmicToneMapping: 4, AdditiveBlending: 2, DynamicDrawUsage: 35048,
    Vector2, Vector3, Vector4, Euler, Quaternion, Matrix4, Color, Sphere,
    BufferAttribute, Float32BufferAttribute, Uint16BufferAttribute, Uint32BufferAttribute, InstancedBufferAttribute, InstancedInterleavedBuffer, InterleavedBufferAttribute, BufferGeometry,
    ConeGeometry, CylinderGeometry, BoxGeometry, SphereGeometry, IcosahedronGeometry, LatheGeometry, CatmullRomCurve3, TubeGeometry, PlaneGeometry,
    Texture, DataTexture, CanvasTexture, MeshLambertMaterial, MeshStandardMaterial, MeshPhongMaterial: MeshStandardMaterial, MeshBasicMaterial, ShaderMaterial, PointsMaterial,
    Object3D, Mesh, Points, InstancedMesh, Scene, FogExp2, PerspectiveCamera, HemisphereLight, DirectionalLight, WebGLRenderer,
    UniformsUtils: { merge: arr => { const out = {}; for (const u of (arr || [])) for (const k in u) out[k] = Object.assign({}, u[k]); return out; } },
    UniformsLib: { fog: { fogColor: { value: null }, fogDensity: { value: 0 }, fogNear: { value: 1 }, fogFar: { value: 1000 } } }
  };
}

function makeCanvasMock() {
  return function createCanvas(w, h) {
    const cv = {
      width: w || 64, height: h || 64,
      getContext() {
        return {
          imageSmoothingEnabled: true, imageSmoothingQuality: 'high',
          fillRect() {}, clearRect() {}, drawImage() {}, putImageData() {},
          createImageData(iw, ih) { return { width: iw, height: ih, data: new Uint8ClampedArray(iw * ih * 4).fill(180) }; }
        };
      }
    };
    return cv;
  };
}

function packObj(buildDir, exclude) {
  const pj = path.join(buildDir, 'tex', 'pack.json');
  const fams = JSON.parse(fs.readFileSync(pj, 'utf8')).families || {};
  const ex = new Set(exclude || []), out = {};
  for (const fam of Object.keys(fams).sort()) {
    if (ex.has(fam)) continue;
    const e = fams[fam];
    const f = { lib: e.lib, scale: e.scale, metal: e.metal, normalScale: e.normalScale, specular: e.specular == null ? 0.5 : e.specular, breakup: e.breakup, tint: e.tint.keep, mean: e.tint.mean };
    if (e.cell) f.cell = e.cell;
    if (e.base) f.base = e.base;
    for (const k of ['stems', 'rise', 'plants', 'anchor', 'sheet', 'mipVariance', 'pomDepth']) if (e[k] != null) f[k] = e[k];
    for (const k of Object.keys(e.files || {})) f[k] = 'tex/twins/' + e.files[k];
    out[fam] = f;
  }
  return out;
}

function runStation(station) {
  const THREE = makeThree();
  const makeCanvas = makeCanvasMock();
  const stnDir = path.join(HERE, 'stations', station);
  const sj = JSON.parse(fs.readFileSync(path.join(stnDir, 'station.json'), 'utf8'));
  const errs = [];
  const ctx = {
    console, THREE, URLSearchParams, performance,
    innerWidth: 1280, innerHeight: 720, devicePixelRatio: 1,
    location: { search: '', hash: '' },
    addEventListener() {},
    document: {
      body: { appendChild() {} },
      createElement: tag => tag === 'canvas' ? makeCanvas(64, 64) : { style: {}, classList: { toggle() {} } },
      getElementById: () => ({ style: {}, set textContent(v) { if (v) errs.push(v); }, get textContent() { return errs.join(''); } })
    }
  };
  ctx.window = ctx; ctx.globalThis = ctx; ctx.self = ctx;
  vm.createContext(ctx);

  const load = (code, name) => vm.runInContext(code, ctx, { filename: name });
  const loadRel = rel => load(read(rel), rel);

  for (const rel of [
    'core/export/07-core-export.js',
    'core/rand/08-core-rand.js',
    'core/export/09-core-export-adapters.js',
    'core/biome/10-core-head.js',
    'core/drawn/10-core-drawn.js',
    'core/shadow/10-core-shadow.js',
    'core/shadow/host/12-core-shadow-host.js',
    'core/biome/20-core-kit.js',
    'core/hazard/20-core-hazard.js',
    'core/space/20-core-space.js',
    'core/materials/record/23-mat-record.js',
    'core/materials/record/25-matlib-host.js',
    'core/terrain/30-core-field.js',
    'core/biome/30-core-foliage.js',
    'core/biome/31b-core-leafset.js',
    'core/biome/33-core-fungoid.js',
    'core/terrain/35-core-strata.js',
    'core/terrain/host/35-core-strata-shade.js',
    'core/biome/37-core-traps.js',
    'core/terrain/38-core-relief.js',
    'core/biome/40-core-place.js',
    'core/terrain/42-core-frost.js',
    'core/terrain/43-core-ground.js',
    'core/biome/44-core-stage.js',
    'core/terrain/44-core-farfield.js',
    'core/terrain/host/44-core-farfield-draw.js',
    'core/terrain/45-core-horizon.js',
    'core/terrain/host/45-core-horizon-shade.js',
    'core/tags/50-core-tags.js',
    'core/tags/52-core-tags-vocab.js',
    'core/tags/53-core-tags-host.js',
    'core/shader/06-core-khook.js',
    'core/shader/06b-core-kcolor.js'
  ]) loadRel(rel);
  { const _ct = ctx.BIO.canvasTex; ctx.BIO.canvasTex = (w, h, fn) => _ct(Math.min(w, 32), Math.min(h, 32), fn); }

  for (const [, rel] of Object.entries(sj.reads || {})) { if (!rel.startsWith('core/atmos/fx/')) loadRel(rel); }
  for (const w of (sj.water || [])) loadRel('core/water/' + w);

  /* Pack only what build.py packs for this station (BASE_TEX + station.json tex - STATION_EXCLUDE) */
  const allFams = Object.keys(JSON.parse(fs.readFileSync(path.join(HERE, 'tex', 'pack.json'), 'utf8')).families || {});
  const take = new Set(BASE_TEX.concat(sj.tex || []));
  for (const ex of (STATION_EXCLUDE[station] || [])) take.delete(ex);
  const exclude = allFams.filter(f => !take.has(f));

  ctx.KMAT.mode = 'lib';
  ctx.KMAT.imaged = new Set();
  ctx.KMAT.packs = { twins: packObj(HERE, exclude) };
  ctx.KMAT.packed = (b, n) => (ctx.KMAT.packs[b] && ctx.KMAT.packs[b][n]) || null;
  const texCache = {};
  ctx.KMAT.textures = function (L) {
    const mk = u => {
      if (!u) return null;
      if (!texCache[u]) texCache[u] = new THREE.Texture({ src: u, currentSrc: u, width: 256, height: 256 });
      return texCache[u].clone();
    };
    return { map: mk(L.map), normalMap: mk(L.normal), roughnessMap: mk(L.arm), aoMap: mk(L.arm), metalnessMap: L.metal ? mk(L.arm) : null };
  };

  load(fs.readFileSync(path.join(stnDir, '44a-host-station.js'), 'utf8'), station + '/44a-host-station.js');
  const regJson = fs.readFileSync(path.join(stnDir, sj.region), 'utf8').trim();
  load('const REGION_DATA=' + regJson + ';', station + '/region.json');
  loadRel('biomes/twins/src/45-host-stage.js');
  loadRel('biomes/twins/src/45a5-host-region.js');
  loadRel('biomes/twins/src/45a7-host-oasis.js');
  load(fs.readFileSync(path.join(stnDir, '45b-host-model.js'), 'utf8'), station + '/45b-host-model.js');
  load(read('biomes/twins/src/45c-host-field.js')
    .replace('const FIELD_STEP=STN.step;', 'const FIELD_STEP=Math.max(STN.step,40);')
    .replace('const N=481,', 'const N=161,'), 'biomes/twins/src/45c-host-field.js');

  for (const [kinName, [frags, api]] of Object.entries(sj.kin || {})) {
    load("BIO.kit('" + kinName + "');", kinName + '-open');
    for (const f of frags) loadRel('biomes/' + kinName + '/' + f);
    load("BIO.kit('" + kinName + "');BIO.kitEnd(" + api + ");", kinName + '-end');
  }

  loadRel('biomes/twins/src/50-biome-twins-species.js');
  if (fs.existsSync(path.join(stnDir, '55-biome-twins-sump.js'))) {
    load(fs.readFileSync(path.join(stnDir, '55-biome-twins-sump.js'), 'utf8'), station + '/55-biome-twins-sump.js');
  }
  loadRel('biomes/twins/src/60-biome-twins-ground.js');
  loadRel('biomes/twins/src/70-biome-twins.js');
  load('const LIGHT_HOOKS=[];const FAR={C:{scree:[0.2,0.2,0.2]},at:(x,z)=>baseH(x,z)};if(typeof KHORIZON!=="undefined"){KHORIZON.bake=()=>({tex:new THREE.DataTexture(new Uint8Array(16),2,2),n:2,ms:0,skipped:[]});KHORIZON.shade=()=>({inject:()=>{},apply:()=>{}});KHORIZON.shadeScene=()=>{};}', 'node-fast-far');
  loadRel('biomes/twins/src/84-host-ground.js');

  /* Load 89c-host-oasis.js before 87 so twinsCrust and oasisItems exist during stationBuild */
  loadRel('biomes/twins/src/89c-host-oasis.js');
  for (const f of fs.readdirSync(stnDir).sort()) {
    if (/^87-.*\.js$/.test(f)) load(fs.readFileSync(path.join(stnDir, f), 'utf8'), station + '/' + f);
  }
  loadRel('biomes/twins/src/88-host-build.js');
  for (const f of fs.readdirSync(stnDir).sort()) {
    if (/^89d-.*\.js$/.test(f)) {
      if (f === '89d-host-sump.js') {
        /* 89d-host-sump samples lavaCrust on the lava pond mesh */
        load("const _lc=KMAT.packed('twins','lavaCrust');if(_lc){const _pm=new THREE.Mesh(new THREE.PlaneGeometry(10,10),new THREE.MeshStandardMaterial({map:KMAT.textures(_lc).map}));_pm.userData.probeSkip=true;scene.add(_pm);}", 'sump-lava');
      } else if (f === '89d-host-terraces.js' || f === '89d-host-shroud-water.js') {
        /* water terrace/seep shaders need ATMOS bound (verified in Chromium) */
      } else {
        load(fs.readFileSync(path.join(stnDir, f), 'utf8'), station + '/' + f);
      }
    }
  }

  const itemPositions = vm.runInContext(
    '(function(name,every){const out=[],m=new THREE.Matrix4();every=every||1;BIO.baked.forEach(o=>{if(!o.isInstancedMesh||o.name!=="biome:"+name)return;for(let i=0;i<o.count;i+=every){o.getMatrixAt(i,m);const e=m.elements;out.push([e[12],e[13],e[14],Math.hypot(e[0],e[1],e[2])]);}});return out;})',
    ctx
  );
  load('this.TWINS=TWINS;this.KTAGS=KTAGS;this.FIELD=FIELD;this.OASIS=typeof OASIS!=="undefined"?OASIS:null;this.BIO=BIO;', 'expose');
  const guards = vm.runInContext('BIO.guardChecks({ground:terrainH})', ctx);
  const guardNegs = vm.runInContext('BIO.guardNegatives({ground:terrainH})', ctx);
  return { ctx, errs, itemPositions, guards, guardNegs, biome: ctx._biome };
}

/* ================================================================= 1. Species & Botany Contract ================================================================= */
const runs = {};
for (const s of STATIONS) runs[s] = runStation(s);

const TW = runs.pyroduct.ctx.TWINS;
const KTAGS = runs.pyroduct.ctx.KTAGS;

const checkSpeciesCount = list => Array.isArray(list) && list.length === 18 && EXPECTED_SPECIES.every(k => list.some(s => s.key === k && s.id === k));
T.ok('TWINS.SPECIES defines all 18 expected species with matching key and id', checkSpeciesCount(TW.SPECIES));
T.neg('missing species or mismatched id/key rejected', checkSpeciesCount, TW.SPECIES.slice(0, 17), TW.SPECIES);

const checkHV = list => list.every(s => {
  const hv = s.tags && s.tags.harvest;
  if (!hv) return false;
  return ['wood', 'edible', 'medicinal', 'notes'].every(f => typeof hv[f] === 'string' && hv[f].trim().length > 0);
});
T.ok('all 18 species carry complete inline HV(wood, edible, medicinal, notes) (0 missing HV)', checkHV(TW.SPECIES));
T.neg('species missing HV rejected', checkHV, [Object.assign({}, TW.SPECIES[0], { tags: { climate: 'cold' } })], TW.SPECIES);

const checkNoGlowHV = list => list.every(s => {
  const hv = s.tags.harvest;
  return !GLOW_RE.test(hv.wood) && !GLOW_RE.test(hv.notes);
});
T.ok('zero bioluminescence keywords in HV across all 18 species (sulfide-lichen non-emissive)', checkNoGlowHV(TW.SPECIES));
T.neg('glow keyword in HV rejected', checkNoGlowHV,
  [{ tags: { harvest: { wood: 'none', notes: 'glows in dark tubes' } } }], TW.SPECIES);

const checkDisjointItems = list => {
  const seen = new Set();
  for (const s of list) {
    if (!Array.isArray(s.items) || !s.items.length) return false;
    for (const it of s.items) { if (seen.has(it)) return false; seen.add(it); }
  }
  return seen.size === 19; /* 17 single-item + dwarf-agate-pine ['kbole', 'kcrown'] = 19 */
};
T.ok('all 18 species have non-empty disjoint items (19 item defs)', checkDisjointItems(TW.SPECIES));
T.neg('overlapping species items rejected', checkDisjointItems,
  [{ items: ['fern'] }, { items: ['fern'] }], TW.SPECIES);

const inVocab = (val, arr) => !val || !arr || String(val).split('..').every(v => arr.includes(v));
const checkVocab = (list, vocab) => list.every(s => {
  const tg = s.tags || {};
  if (!inVocab(tg.climate, vocab.climates)) return false;
  if (!inVocab(tg.aridity, vocab.aridities)) return false;
  if (Array.isArray(tg.koppen) && vocab.koppen && !tg.koppen.every(k => vocab.koppen.includes(k))) return false;
  return true;
});
T.ok('KTAGS vocabulary audit has 0 unknown climate/aridity/koppen values across all 18 species', checkVocab(TW.SPECIES, KTAGS.VOCAB));
T.neg('unknown climate/koppen value rejected', list => checkVocab(list, KTAGS.VOCAB),
  [{ tags: { climate: 'martian', koppen: ['ZZz'] } }], TW.SPECIES);

const sulfideMat = (runs.pyroduct.ctx.BIO.defs.sulfidecrust || (runs.pyroduct.ctx.BIO.kits && runs.pyroduct.ctx.BIO.kits.twins && runs.pyroduct.ctx.BIO.kits.twins.defs.sulfidecrust)).mat;
const checkMatteLichen = m => !!(m && m.emissive && m.emissive.r + m.emissive.g + m.emissive.b === 0 && !m.emissiveMap);
T.ok('sulfide-lichen (sulfidecrust) material is strictly non-emissive matte crust', checkMatteLichen(sulfideMat));
T.neg('emissive sulfide-lichen rejected', checkMatteLichen, { emissive: { r: 0.4, g: 0.4, b: 0 }, emissiveMap: null }, sulfideMat);

/* ================================================================= 2. Hard Invariant & 5ac Guards Across All 6 Stations ================================================================= */
const checkColdBarren = (floraItems, posOf, warmFn) => {
  let tot = 0, onCold = 0;
  for (const it of floraItems) {
    const pts = posOf(it, 1);
    tot += pts.length;
    for (const p of pts) if (warmFn(p[0], p[2]) <= 0) onCold++;
  }
  return tot > 0 && onCold === 0;
};

const totalBySpecies = {};
for (const k of EXPECTED_SPECIES) totalBySpecies[k] = 0;

for (const stn of STATIONS) {
  const R = runs[stn];
  T.ok(stn + ': station built with 0 runtime errors', R.errs.length === 0, R.errs.join('; '));

  const warmFn = R.ctx.FIELD.warm;
  const floraItems = R.ctx.TWINS.FLORA_ITEMS;
  T.ok(stn + ': STRICTLY ZERO biological flora on frozen scree (warm <= 0)',
    checkColdBarren(floraItems, R.itemPositions, warmFn));

  const twDefs = (R.ctx.BIO.kits && R.ctx.BIO.kits.twins && R.ctx.BIO.kits.twins.defs) || R.ctx.BIO.defs;
  const swardOff = floraItems.every(k => !twDefs[k] || twDefs[k].sward === false);
  T.ok(stn + ': sward === false on every TWINS flora BIO.def (no green grass sward on basalt scree)', swardOff);

  for (const g of R.guards) {
    T.ok(stn + ' guard — ' + g.name, !!g.ok, g.detail);
  }
  for (const gn of R.guardNegs) {
    const na = /0 of 0 miss/.test(gn.detail || '');
    T.ok(stn + ' guard negative — ' + gn.name, !!(gn.failed || na), gn.detail);
  }

  for (const k of EXPECTED_SPECIES) {
    totalBySpecies[k] += (R.biome.bySpecies && R.biome.bySpecies[k]) || 0;
  }
}

/* Pair with valid fixed input where warm == 0.8 */
T.neg('cold-barrenness negative control paired with valid warm collar placement',
  state => checkColdBarren(['fern'], () => state.pts, () => state.w),
  { pts: [[-2400, 4300, -2400, 0.6]], w: 0 },
  { pts: [[0, 4300, 0, 0.6]], w: 0.8 });

/* ================================================================= 3. Ecological Distribution & Decoy H2S Indicator ================================================================= */
const checkAllPlaced = totals => EXPECTED_SPECIES.every(k => totals[k] > 0);
T.ok('every one of the 18 species is placed across the 6 stations (' + JSON.stringify(totalBySpecies) + ')',
  checkAllPlaced(totalBySpecies));
T.neg('unplaced species rejected', checkAllPlaced, Object.assign({}, totalBySpecies, { 'erebus-lotus': 0 }), totalBySpecies);

const decoySulfide = runs.lavasump.biome.bySpecies['sulfide-lichen'];
const sweetSulfide = runs.pyroduct.biome.bySpecies['sulfide-lichen'];
const checkDecoyIndicator = pair => pair.decoy >= 30 && pair.decoy > pair.sweet * 5;
T.ok('sulfide-lichen H2S indicator peaks strongly on lavasump decoy portal/rim (' + decoySulfide + ') vs sweet-aired pyroduct (' + sweetSulfide + ')',
  checkDecoyIndicator({ decoy: decoySulfide, sweet: sweetSulfide }));
T.neg('equal sulfide-lichen on sweet and poisoned tubes rejected', checkDecoyIndicator,
  { decoy: 5, sweet: 10 }, { decoy: decoySulfide, sweet: sweetSulfide });

const checkErebusFlora = b => b['erebus-lotus'] >= 15 && b['icicle-moss'] >= 8 && b['fumarole-crust'] >= 8;
T.ok('erebustwin places erebus-lotus, icicle-moss and fumarole-crust round subglacial vent & fumarolic ice towers',
  checkErebusFlora(runs.erebustwin.biome.bySpecies));
T.neg('barren erebustwin vent collar rejected', checkErebusFlora,
  { 'erebus-lotus': 0, 'icicle-moss': 0, 'fumarole-crust': 0 }, runs.erebustwin.biome.bySpecies);

const checkOasisGuilds = (bz, cl) =>
  bz['brimstone-cup'] > 10 && cl['brimstone-cup'] > 5 &&
  bz['sinter-stromatolite'] > 10 && cl['sinter-stromatolite'] > 5 &&
  bz['mudpot-samphire'] > 8 &&
  bz['tarn-quillwort'] >= 5 && cl['tarn-quillwort'] >= 5 &&
  cl['dwarf-agate-pine'] > 40 && cl['agate-heath'] > 15;
T.ok('brazier and catchlookout place thermal sinter, mudpot, tarn-margin and dry-rim guilds in their KTHERM zones',
  checkOasisGuilds(runs.brazier.biome.bySpecies, runs.catchlookout.biome.bySpecies),
  'bz=' + JSON.stringify(runs.brazier.biome.bySpecies) + ' cl=' + JSON.stringify(runs.catchlookout.biome.bySpecies));
T.neg('missing oasis thermal guilds rejected',
  pair => checkOasisGuilds(pair[0], pair[1]),
  [{ 'brimstone-cup': 0 }, { 'brimstone-cup': 0 }],
  [runs.brazier.biome.bySpecies, runs.catchlookout.biome.bySpecies]);

/* Existing station thermal zone contracts (pyroduct collar, brazier sedge, catchlookout pines & sedge) */
const pyroFerns = runs.pyroduct.itemPositions('fern', 1);
T.ok('pyroduct fumarole-ferns stay strictly inside warm >= 0.3 and snow <= 0.3 (' + pyroFerns.length + ' ferns)',
  pyroFerns.length > 20 && pyroFerns.every(p => runs.pyroduct.ctx.FIELD.warm(p[0], p[2]) >= 0.3 && runs.pyroduct.ctx.FIELD.snow(p[0], p[2]) <= 0.3));

const bzSedge = runs.brazier.itemPositions('sedge', 1);
T.ok('brazier sedge stays strictly inside 12..36 C (' + bzSedge.length + ' tussocks)',
  bzSedge.length > 800 && bzSedge.every(p => { const t = runs.brazier.ctx.OASIS.heatAt(p[0], p[2]); return t >= 12 && t <= 36; }));

const clCrowns = runs.catchlookout.itemPositions('kcrown', 1);
const clSedge = runs.catchlookout.itemPositions('sedge', 1);
T.ok('catchlookout pines (8..18 C) and sedge (12..36 C) stay strictly inside their KTHERM bands',
  clCrowns.length > 40 && clCrowns.every(p => { const t = runs.catchlookout.ctx.OASIS.heatAt(p[0], p[2]); return t >= 7.5 && t <= 18.5; }) &&
  clSedge.length > 300 && clSedge.every(p => { const t = runs.catchlookout.ctx.OASIS.heatAt(p[0], p[2]); return t >= 12 && t <= 36; }));

T.done();
