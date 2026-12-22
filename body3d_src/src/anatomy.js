import * as THREE from 'three';

/**
 * Canonical mapping from all 28 sub-muscle IDs to their parent muscle group ID.
 * Mirrors lib/core/domain/anatomy_ids.dart exactly.
 */
export const SUB_MUSCLE_TO_GROUP = {
  front_delt: 'shoulders',
  side_delt: 'shoulders',
  rear_delt: 'shoulders',
  upper_chest: 'chest',
  mid_chest: 'chest',
  lower_chest: 'chest',
  lats: 'back',
  upper_traps: 'back',
  mid_back: 'back',
  lower_back: 'back',
  biceps_long: 'biceps',
  biceps_short: 'biceps',
  brachialis: 'biceps',
  triceps_long: 'triceps',
  triceps_lat_med: 'triceps',
  forearm_flexors: 'forearms',
  forearm_extensors: 'forearms',
  rectus_abdominis: 'abs',
  obliques: 'abs',
  glute_max: 'glutes',
  glute_med: 'glutes',
  rectus_femoris: 'quads',
  vastus_lateralis: 'quads',
  vastus_medialis: 'quads',
  hamstrings_outer: 'hamstrings',
  hamstrings_inner: 'hamstrings',
  gastrocnemius: 'calves',
  soleus: 'calves',
};

/**
 * Preferred camera yaw (in radians) when focusing a sub-muscle programmatically.
 * 0 = Front (+Z), PI = Back (-Z), +PI/2 = Left (+X), -PI/2 = Right (-X).
 */
export const SUB_MUSCLE_VIEW_YAW = {
  front_delt: 0.28,
  side_delt: Math.PI * 0.44,
  rear_delt: Math.PI - 0.35,
  upper_chest: 0.14,
  mid_chest: 0.14,
  lower_chest: 0.18,
  lats: Math.PI - 0.35,
  upper_traps: Math.PI,
  mid_back: Math.PI,
  lower_back: Math.PI,
  biceps_long: 0.38,
  biceps_short: 0.18,
  brachialis: 0.65,
  triceps_long: Math.PI - 0.32,
  triceps_lat_med: Math.PI - 0.58,
  forearm_flexors: 0.3,
  forearm_extensors: Math.PI - 0.48,
  rectus_abdominis: 0.08,
  obliques: 0.58,
  glute_max: Math.PI,
  glute_med: Math.PI - 0.62,
  rectus_femoris: 0.1,
  vastus_lateralis: 0.58,
  vastus_medialis: -0.22,
  hamstrings_outer: Math.PI - 0.34,
  hamstrings_inner: Math.PI - 0.1,
  gastrocnemius: Math.PI,
  soleus: Math.PI - 0.45,
};

function clamp01(v) {
  return Math.max(0, Math.min(1, v));
}

function lerp(a, b, t) {
  return a + (b - a) * t;
}

function smoothstep(edge0, edge1, x) {
  const t = clamp01((x - edge0) / (edge1 - edge0));
  return t * t * (3 - 2 * t);
}

/**
 * Piece-wise smooth cubic spline interpolation for 1D tables `[ [x, y], ... ]`.
 */
function sampleTable(table, x) {
  if (x <= table[0][0]) return table[0][1];
  const last = table.length - 1;
  if (x >= table[last][0]) return table[last][1];
  for (let i = 0; i < last; i++) {
    const [x0, y0] = table[i];
    const [x1, y1] = table[i + 1];
    if (x >= x0 && x <= x1) {
      const t = (x - x0) / (x1 - x0);
      // Catmull-Rom tangent approximation for C1 continuity
      const p0 = i > 0 ? table[i - 1][1] : y0 - (y1 - y0);
      const p3 = i + 2 <= last ? table[i + 2][1] : y1 + (y1 - y0);
      const t2 = t * t;
      const t3 = t2 * t;
      return (
        0.5 *
        (2 * y0 +
          (-p0 + y1) * t +
          (2 * p0 - 5 * y0 + 4 * y1 - p3) * t2 +
          (-p0 + 3 * y0 - 3 * y1 + p3) * t3)
      );
    }
  }
  return table[last][1];
}

/**
 * Generates procedural muscle-fiber striation bump & micro-roughness textures
 * using an offscreen HTML canvas — 100% offline, zero asset downloads.
 */
export function createProceduralMuscleTextures() {
  const size = 256;

  // Bump map: subtle parallel organic muscle striations
  const bumpCanvas = document.createElement('canvas');
  bumpCanvas.width = size;
  bumpCanvas.height = size;
  const bCtx = bumpCanvas.getContext('2d');
  bCtx.fillStyle = '#808080';
  bCtx.fillRect(0, 0, size, size);

  for (let x = 0; x < size; x++) {
    const wave1 = Math.sin((x / size) * Math.PI * 2 * 26) * 0.5;
    const wave2 = Math.sin((x / size) * Math.PI * 2 * 64 + 1.1) * 0.25;
    const wave3 = Math.cos((x / size) * Math.PI * 2 * 11 + 0.4) * 0.25;
    const base = 128 + (wave1 + wave2 + wave3) * 26;
    bCtx.fillStyle = `rgb(${base | 0},${base | 0},${base | 0})`;
    bCtx.fillRect(x, 0, 1, size);
  }

  // Organic longitudinal variation so striations don't look synthetic
  for (let i = 0; i < 420; i++) {
    const x = Math.random() * size;
    const y = Math.random() * size;
    const h = 24 + Math.random() * 80;
    const alpha = 0.04 + Math.random() * 0.09;
    const bright = Math.random() > 0.45 ? 235 : 30;
    bCtx.fillStyle = `rgba(${bright},${bright},${bright},${alpha})`;
    bCtx.fillRect(x, y, 1.5, h);
  }

  const bumpMap = new THREE.CanvasTexture(bumpCanvas);
  bumpMap.wrapS = THREE.RepeatWrapping;
  bumpMap.wrapT = THREE.RepeatWrapping;
  bumpMap.repeat.set(1.2, 1.2);

  // Subtle roughness map for obsidian chassis
  const roughCanvas = document.createElement('canvas');
  roughCanvas.width = 128;
  roughCanvas.height = 128;
  const rCtx = roughCanvas.getContext('2d');
  rCtx.fillStyle = '#9c9c9c';
  rCtx.fillRect(0, 0, 128, 128);
  for (let i = 0; i < 500; i++) {
    const v = 138 + Math.floor(Math.random() * 38);
    rCtx.fillStyle = `rgba(${v},${v},${v},0.18)`;
    rCtx.fillRect(Math.random() * 128, Math.random() * 128, 3, 18);
  }
  const roughnessMap = new THREE.CanvasTexture(roughCanvas);
  roughnessMap.wrapS = THREE.RepeatWrapping;
  roughnessMap.wrapT = THREE.RepeatWrapping;

  return { bumpMap, roughnessMap };
}

/**
 * Parametric Torso Profile (Y = 0.855 pelvic floor .. 1.515 neck base).
 * angle = 0 at +Z (front midline), +PI/2 at +X (left), PI at -Z (back midline).
 */
const TORSO_RX = [
  [0.855, 0.072],
  [0.89, 0.125],
  [0.94, 0.145],
  [0.99, 0.144],
  [1.06, 0.132],
  [1.125, 0.131],
  [1.205, 0.150],
  [1.29, 0.174],
  [1.365, 0.186],
  [1.425, 0.184],
  [1.47, 0.142],
  [1.505, 0.074],
  [1.525, 0.062],
];

const TORSO_RZF = [
  [0.855, 0.066],
  [0.89, 0.088],
  [0.94, 0.095],
  [0.99, 0.095],
  [1.06, 0.090],
  [1.125, 0.091],
  [1.205, 0.099],
  [1.29, 0.111],
  [1.365, 0.115],
  [1.425, 0.104],
  [1.47, 0.078],
  [1.505, 0.058],
  [1.525, 0.054],
];

const TORSO_RZB = [
  [0.855, 0.072],
  [0.89, 0.108],
  [0.94, 0.104],
  [0.99, 0.093],
  [1.06, 0.080],
  [1.125, 0.078],
  [1.205, 0.091],
  [1.29, 0.105],
  [1.365, 0.109],
  [1.425, 0.102],
  [1.47, 0.082],
  [1.505, 0.063],
  [1.525, 0.057],
];

const TORSO_ZC = [
  [0.855, -0.008],
  [0.92, -0.006],
  [1.0, 0.0],
  [1.125, 0.006],
  [1.25, 0.004],
  [1.38, -0.002],
  [1.47, -0.008],
  [1.525, -0.006],
];

function evalTorsoPoint(y, angle, offset = 0, out = new THREE.Vector3()) {
  const rx = Math.max(0.02, sampleTable(TORSO_RX, y));
  const rzF = Math.max(0.02, sampleTable(TORSO_RZF, y));
  const rzB = Math.max(0.02, sampleTable(TORSO_RZB, y));
  const zc = sampleTable(TORSO_ZC, y);

  const s = Math.sin(angle);
  const c = Math.cos(angle);
  const rz = c >= 0 ? rzF : rzB;

  // Superellipse factor: athletic squared chest & back, softer waist
  const chestBand = smoothstep(1.20, 1.38, y) * (1 - smoothstep(1.42, 1.50, y));
  const exp = lerp(0.92, 0.80, chestBand);
  const sx = Math.sign(s) * Math.pow(Math.abs(s), exp);
  const cz = Math.sign(c) * Math.pow(Math.abs(c), exp);

  // Subtle median anatomical furrows (sternum, linea alba, spinal groove)
  const frontMid = Math.exp(-Math.pow(angle / 0.11, 2)) * (1 - smoothstep(1.45, 1.51, y));
  const spineDist = Math.abs(Math.abs(angle) - Math.PI);
  const backMid = Math.exp(-Math.pow(spineDist / 0.16, 2)) * (1 - smoothstep(1.44, 1.51, y));
  const groove = frontMid * 0.0085 + backMid * 0.0115;

  let x = sx * (rx + offset - groove * 0.3);
  let z = zc + cz * (rz + offset - groove);

  // Taper glute cleft subtly near y=0.88..0.95
  if (y < 0.96 && c < -0.5) {
    const cleft = smoothstep(0.96, 0.88, y) * Math.exp(-Math.pow(spineDist / 0.22, 2));
    z += cleft * 0.018;
  }

  return out.set(x, y, z);
}

/**
 * Parametric Arm Centerline & Cross-Section (natural ~14 deg A-pose).
 */
function buildArmCurve(side) {
  return new THREE.CatmullRomCurve3([
    new THREE.Vector3(side * 0.205, 1.432, -0.008), // shoulder joint
    new THREE.Vector3(side * 0.246, 1.298, -0.012), // mid upper arm
    new THREE.Vector3(side * 0.285, 1.152, -0.018), // elbow
    new THREE.Vector3(side * 0.322, 1.022, 0.002), // upper forearm
    new THREE.Vector3(side * 0.352, 0.896, 0.024), // wrist
  ]);
}

const ARM_CURVES = {
  1: buildArmCurve(1),
  [-1]: buildArmCurve(-1),
};

const ARM_RX = [
  [0.0, 0.056],
  [0.14, 0.055],
  [0.32, 0.048],
  [0.5, 0.040], // elbow
  [0.64, 0.044], // forearm peak
  [0.84, 0.033],
  [1.0, 0.024], // wrist
];

const ARM_RZ = [
  [0.0, 0.058],
  [0.14, 0.057],
  [0.32, 0.050],
  [0.5, 0.041],
  [0.64, 0.045],
  [0.84, 0.034],
  [1.0, 0.020],
];

function getCurveFrame(curve, t) {
  const ct = clamp01(t);
  const center = curve.getPoint(ct);
  const tangent = curve.getTangent(ct).normalize(); // points downward along limb
  // Stable front-facing reference vector (+Z)
  const worldFront = new THREE.Vector3(0, 0, 1);
  // Lateral (+X for left arm/leg, -X for right)
  const right = new THREE.Vector3().crossVectors(worldFront, tangent).normalize();
  // Wait: if tangent ≈ (0,-1,0), cross((0,0,1),(0,-1,0)) = (1,0,0) = +X!
  const front = new THREE.Vector3().crossVectors(tangent, right).normalize();
  return { center, tangent, right, front };
}

/**
 * Evaluates a point on the arm chassis.
 * localAngle = 0 -> front (+Z), +PI/2 -> outer/lateral (+X*side), PI -> back (-Z).
 */
function evalArmPoint(side, t, localAngle, offset = 0, out = new THREE.Vector3()) {
  const { center, right, front } = getCurveFrame(ARM_CURVES[side], t);
  const rx = sampleTable(ARM_RX, clamp01(t)) + offset;
  const rz = sampleTable(ARM_RZ, clamp01(t)) + offset;
  const s = Math.sin(localAngle) * side; // +PI/2 is always OUTER side of either arm
  const c = Math.cos(localAngle);
  return out
    .copy(center)
    .addScaledVector(right, s * rx)
    .addScaledVector(front, c * rz);
}

/**
 * Parametric Leg Centerline & Cross-Section (athletic stance).
 */
function buildLegCurve(side) {
  return new THREE.CatmullRomCurve3([
    new THREE.Vector3(side * 0.095, 0.895, -0.002), // hip socket
    new THREE.Vector3(side * 0.104, 0.705, 0.006), // mid thigh
    new THREE.Vector3(side * 0.108, 0.486, 0.015), // knee
    new THREE.Vector3(side * 0.112, 0.34, -0.002), // upper calf
    new THREE.Vector3(side * 0.116, 0.185, -0.01), // lower shin
    new THREE.Vector3(side * 0.118, 0.072, -0.008), // ankle
  ]);
}

const LEG_CURVES = {
  1: buildLegCurve(1),
  [-1]: buildLegCurve(-1),
};

const LEG_RX = [
  [0.0, 0.080],
  [0.18, 0.076],
  [0.36, 0.064],
  [0.50, 0.052], // knee
  [0.64, 0.055], // calf peak
  [0.82, 0.039],
  [1.0, 0.031], // ankle
];

const LEG_RZF = [
  [0.0, 0.082],
  [0.18, 0.080],
  [0.36, 0.068],
  [0.50, 0.054], // patella
  [0.64, 0.051], // shin crest
  [0.82, 0.041],
  [1.0, 0.037],
];

const LEG_RZB = [
  [0.0, 0.084],
  [0.18, 0.078],
  [0.36, 0.062],
  [0.50, 0.049], // back of knee
  [0.64, 0.063], // calf swell
  [0.82, 0.043],
  [1.0, 0.037],
];

function evalLegPoint(side, t, localAngle, offset = 0, out = new THREE.Vector3()) {
  const ct = clamp01(t);
  const { center, right, front } = getCurveFrame(LEG_CURVES[side], ct);
  const rx = sampleTable(LEG_RX, ct) + offset;
  const c = Math.cos(localAngle);
  const rz = (c >= 0 ? sampleTable(LEG_RZF, ct) : sampleTable(LEG_RZB, ct)) + offset;
  const s = Math.sin(localAngle) * side; // +PI/2 is always OUTER/LATERAL leg
  return out
    .copy(center)
    .addScaledVector(right, s * rx)
    .addScaledVector(front, c * rz);
}

/**
 * Evaluates a point on the rounded deltoid shoulder cap around the glenohumeral joint.
 * u = 0..1 across front→side→back; v = 0..1 from acromion top down to deltoid tuberosity.
 */
function evalShoulderCap(side, phi, v, offset = 0, out = new THREE.Vector3()) {
  const center = new THREE.Vector3(side * 0.194, 1.425, -0.008);
  // Tilt slightly downward along upper arm with heroic acromion fullness
  const drop = lerp(0.068, -0.148, v);
  const radiusAtV = Math.sin(lerp(0.36, Math.PI * 0.88, v)) * 0.082 + 0.012;
  const outShift = lerp(-0.002, 0.048, v);
  const x = center.x + side * (outShift + Math.sin(phi) * (radiusAtV + offset));
  const y = center.y + drop;
  const z = center.z + Math.cos(phi) * (radiusAtV * 0.96 + offset);
  return out.set(x, y, z);
}

/**
 * Builds a closed, smooth lofted BufferGeometry from a parametric surface function:
 * `ringFn(v, uAngle, out)` where v ∈ [0,1], uAngle ∈ [0, 2π].
 */
function createClosedLoft(ringFn, vSegs, uSegs, capBottom = true, capTop = true) {
  const positions = [];
  const uvs = [];
  const indices = [];
  const tmp = new THREE.Vector3();

  for (let iv = 0; iv <= vSegs; iv++) {
    const v = iv / vSegs;
    for (let iu = 0; iu <= uSegs; iu++) {
      const u = iu / uSegs;
      const angle = u * Math.PI * 2;
      ringFn(v, angle, tmp);
      positions.push(tmp.x, tmp.y, tmp.z);
      uvs.push(u, v);
    }
  }

  const stride = uSegs + 1;
  for (let iv = 0; iv < vSegs; iv++) {
    for (let iu = 0; iu < uSegs; iu++) {
      const a = iv * stride + iu;
      const b = a + 1;
      const c = a + stride;
      const d = c + 1;
      indices.push(a, c, b, b, c, d);
    }
  }

  if (capBottom) {
    const center = new THREE.Vector3();
    for (let iu = 0; iu < uSegs; iu++) {
      ringFn(0, (iu / uSegs) * Math.PI * 2, tmp);
      center.add(tmp);
    }
    center.divideScalar(uSegs);
    const cIdx = positions.length / 3;
    positions.push(center.x, center.y, center.z);
    uvs.push(0.5, 0);
    for (let iu = 0; iu < uSegs; iu++) {
      indices.push(cIdx, iu, iu + 1);
    }
  }

  if (capTop) {
    const center = new THREE.Vector3();
    const topStart = vSegs * stride;
    for (let iu = 0; iu < uSegs; iu++) {
      ringFn(1, (iu / uSegs) * Math.PI * 2, tmp);
      center.add(tmp);
    }
    center.divideScalar(uSegs);
    const cIdx = positions.length / 3;
    positions.push(center.x, center.y, center.z);
    uvs.push(0.5, 1);
    for (let iu = 0; iu < uSegs; iu++) {
      indices.push(cIdx, topStart + iu + 1, topStart + iu);
    }
  }

  const geom = new THREE.BufferGeometry();
  geom.setAttribute('position', new THREE.Float32BufferAttribute(positions, 3));
  geom.setAttribute('uv', new THREE.Float32BufferAttribute(uvs, 2));
  geom.setIndex(indices);
  geom.computeVertexNormals();

  // Guarantee outward winding via signed volume test on closed lofts
  if (capBottom && capTop) {
    let signedVol = 0;
    const a = new THREE.Vector3();
    const b = new THREE.Vector3();
    const c = new THREE.Vector3();
    const cross = new THREE.Vector3();
    const pos = geom.attributes.position;
    for (let i = 0; i < indices.length; i += 3) {
      a.fromBufferAttribute(pos, indices[i]);
      b.fromBufferAttribute(pos, indices[i + 1]);
      c.fromBufferAttribute(pos, indices[i + 2]);
      cross.crossVectors(b, c);
      signedVol += a.dot(cross);
    }
    if (signedVol < 0) {
      const idxArr = geom.index.array;
      for (let i = 0; i < idxArr.length; i += 3) {
        const tmpIdx = idxArr[i + 1];
        idxArr[i + 1] = idxArr[i + 2];
        idxArr[i + 2] = tmpIdx;
      }
      geom.index.needsUpdate = true;
      geom.computeVertexNormals();
    }
  }
  return geom;
}

/**
 * Builds a solid sculpted muscle belly shell hugging any parametric surface!
 * Evaluates a top sculpted surface AND tucks the outer perimeter tightly inside
 * the chassis (`baseOffset = -0.0025`) so there are zero floating edges or z-fighting.
 *
 * @param {Function} evalSurface (u01, v01, offset, outVec) -> Vector3
 * @param {Object} opts { uSegs, vSegs, thickness, uPow, vPow, fiberFreq, fiberAmp, taperFn, flipWinding }
 */
function createMusclePatch(evalSurface, opts = {}) {
  const {
    uSegs = 14,
    vSegs = 18,
    thickness = 0.015,
    baseOffset = -0.003,
    proudOffset = 0.0025,
    uPow = 0.62,
    vPow = 0.58,
    fiberFreq = 0,
    fiberAmp = 0,
    flipWinding = false,
  } = opts;

  const positions = [];
  const uvs = [];
  const indices = [];
  const tmp = new THREE.Vector3();

  for (let iv = 0; iv <= vSegs; iv++) {
    const v = iv / vSegs;
    const vBell = Math.sin(v * Math.PI);
    const vEnv = Math.pow(Math.max(0, vBell), vPow);

    for (let iu = 0; iu <= uSegs; iu++) {
      const u = iu / uSegs;
      const uBell = Math.sin(u * Math.PI);
      const uEnv = Math.pow(Math.max(0, uBell), uPow);

      const env = uEnv * vEnv;
      // Tuck exact perimeter gently inside chassis to seal edges cleanly
      let off = env < 0.001 ? baseOffset : proudOffset + thickness * env;
      if (fiberFreq > 0 && env > 0.08) {
        off += Math.sin(u * Math.PI * fiberFreq) * fiberAmp * env;
      }

      evalSurface(u, v, off, tmp);
      positions.push(tmp.x, tmp.y, tmp.z);
      uvs.push(u, v);
    }
  }

  const stride = uSegs + 1;
  for (let iv = 0; iv < vSegs; iv++) {
    for (let iu = 0; iu < uSegs; iu++) {
      const a = iv * stride + iu;
      const b = a + 1;
      const c = a + stride;
      const d = c + 1;
      if (flipWinding) {
        indices.push(a, c, b, b, c, d);
      } else {
        indices.push(a, b, c, b, d, c);
      }
    }
  }

  const geom = new THREE.BufferGeometry();
  geom.setAttribute('position', new THREE.Float32BufferAttribute(positions, 3));
  geom.setAttribute('uv', new THREE.Float32BufferAttribute(uvs, 2));
  geom.setIndex(indices);
  geom.computeVertexNormals();
  return geom;
}

/**
 * Helper to create a tapered-width muscle patch on a parametric surface.
 */
function createTorsoMuscle(side, spec) {
  const {
    y0,
    y1,
    aStart,
    aEnd,
    wStart = 0.25,
    wEnd = 0.25,
    wMid,
    thickness = 0.015,
    proudOffset = 0.003,
    uPow = 0.62,
    vPow = 0.58,
    fiberFreq = 0,
    fiberAmp = 0,
    curveA = 0,
    uSegs = 14,
    vSegs = 18,
  } = spec;

  return createMusclePatch(
    (u, v, off, out) => {
      const y = lerp(y0, y1, v);
      const midA = lerp(aStart, aEnd, v) + Math.sin(v * Math.PI) * curveA;
      const baseW = lerp(wStart, wEnd, v);
      const w = wMid !== undefined ? lerp(baseW, wMid, Math.sin(v * Math.PI)) : baseW;
      const halfW = w * 0.5;
      // u = 0..1 goes from medial edge to lateral edge (mirrored by side)
      const angle = side * (midA + lerp(-halfW, halfW, u));
      return evalTorsoPoint(y, angle, off, out);
    },
    {
      uSegs,
      vSegs,
      thickness,
      proudOffset,
      uPow,
      vPow,
      fiberFreq,
      fiberAmp,
      // When y goes up and angle goes +side, check outward normal winding:
      flipWinding: side > 0,
    }
  );
}

/**
 * Ensures outward normals on any muscle patch by checking against reference direction.
 */
function ensureOutwardNormals(geom, expectedOutwardFn) {
  const pos = geom.attributes.position;
  const nrm = geom.attributes.normal;
  const idx = geom.index;
  const sample = new THREE.Vector3();
  const normSum = new THREE.Vector3();
  const count = pos.count;
  const p = new THREE.Vector3();
  const n = new THREE.Vector3();

  let dotSum = 0;
  for (let i = 0; i < count; i += 4) {
    p.fromBufferAttribute(pos, i);
    n.fromBufferAttribute(nrm, i);
    expectedOutwardFn(p, sample);
    dotSum += n.dot(sample);
    normSum.add(n);
  }
  if (dotSum < 0 && idx) {
    const arr = idx.array;
    for (let i = 0; i < arr.length; i += 3) {
      const tmp = arr[i + 1];
      arr[i + 1] = arr[i + 2];
      arr[i + 2] = tmp;
    }
    idx.needsUpdate = true;
    geom.computeVertexNormals();
  }
  return geom;
}

/**
 * Creates a sculpted athletic head (cranium, brow, cheekbones, jaw, chin, neck ridges).
 */
function buildSculptedHead(material) {
  const group = new THREE.Group();

  // Head profile centered at y=1.59..1.825
  const HEAD_RX = [
    [0.0, 0.038], // chin tip
    [0.14, 0.056], // jaw
    [0.32, 0.068], // cheekbone
    [0.52, 0.074], // temple
    [0.74, 0.077], // upper cranium
    [0.92, 0.058], // crown approach
    [1.0, 0.018], // crown cap
  ];
  const HEAD_RZF = [
    [0.0, 0.055], // chin
    [0.16, 0.080], // jaw/mouth
    [0.35, 0.088], // nose/cheek level
    [0.54, 0.092], // brow ridge
    [0.76, 0.086], // forehead
    [0.92, 0.060],
    [1.0, 0.018],
  ];
  const HEAD_RZB = [
    [0.0, 0.025],
    [0.2, 0.056],
    [0.45, 0.088], // occiput
    [0.72, 0.096], // back skull
    [0.92, 0.065],
    [1.0, 0.018],
  ];

  const headGeom = createClosedLoft(
    (v, angle, out) => {
      const y = lerp(1.578, 1.822, v);
      const s = Math.sin(angle);
      const c = Math.cos(angle);
      const rx = sampleTable(HEAD_RX, v);
      const rz = c >= 0 ? sampleTable(HEAD_RZF, v) : sampleTable(HEAD_RZB, v);

      // Sculpt subtle brow ridge, jaw edge, recessed eye planes, slight nose bridge
      let zBump = 0;
      let xBump = 0;
      if (c > 0.2) {
        // Subtle nose ridge
        const noseV = Math.exp(-Math.pow((v - 0.36) / 0.11, 2));
        const noseA = Math.exp(-Math.pow(s / 0.15, 2));
        zBump += noseV * noseA * 0.016;

        // Brow ridge
        const browV = Math.exp(-Math.pow((v - 0.56) / 0.055, 2));
        const browA = Math.exp(-Math.pow(Math.abs(s) - 0.28, 2) / 0.09);
        zBump += browV * browA * 0.008;

        // Subtle eye-socket recess
        const eyeV = Math.exp(-Math.pow((v - 0.48) / 0.045, 2));
        const eyeA = Math.exp(-Math.pow((Math.abs(s) - 0.34) / 0.13, 2));
        zBump -= eyeV * eyeA * 0.01;

        // Jawline angularity
        const jawV = Math.exp(-Math.pow((v - 0.19) / 0.08, 2));
        xBump += jawV * Math.pow(Math.abs(s), 1.4) * 0.005;
      }

      const zShift = lerp(0.015, -0.014, v);
      return out.set(s * (rx + xBump), y, zShift + c * (rz + zBump));
    },
    24,
    28,
    true,
    true
  );

  const headMesh = new THREE.Mesh(headGeom, material);
  headMesh.castShadow = true;
  headMesh.receiveShadow = true;
  group.add(headMesh);

  // Subtle sculpted ears (separate geometries so left/right morph independently)
  for (const side of [-1, 1]) {
    const earGeom = new THREE.SphereGeometry(0.018, 12, 10);
    earGeom.scale(0.45, 1.45, 0.72);
    const ear = new THREE.Mesh(earGeom, material);
    ear.position.set(side * 0.074, 1.69, -0.004);
    ear.rotation.y = side * -0.2;
    ear.rotation.z = side * -0.08;
    group.add(ear);
  }

  // Neck lofted column (y = 1.495 .. 1.615)
  const neckGeom = createClosedLoft(
    (v, angle, out) => {
      const y = lerp(1.49, 1.612, v);
      const s = Math.sin(angle);
      const c = Math.cos(angle);
      const rx = lerp(0.068, 0.056, v) + Math.sin(v * Math.PI) * -0.003;
      const rz = lerp(0.064, 0.056, v);
      // Slight sternocleidomastoid ridges on anterior sides
      const scm =
        c > 0.15
          ? Math.exp(-Math.pow((Math.abs(s) - lerp(0.32, 0.65, v)) / 0.16, 2)) * 0.0055
          : 0;
      const zShift = lerp(-0.008, 0.002, v);
      return out.set(s * (rx + scm), y, zShift + c * (rz + scm));
    },
    12,
    20,
    false,
    true
  );
  const neckMesh = new THREE.Mesh(neckGeom, material);
  neckMesh.castShadow = true;
  neckMesh.receiveShadow = true;
  group.add(neckMesh);

  // Subtle clavicle ridge bones for realistic sculptural framing
  for (const side of [-1, 1]) {
    const clavCurve = new THREE.CatmullRomCurve3([
      new THREE.Vector3(side * 0.018, 1.468, 0.070),
      new THREE.Vector3(side * 0.095, 1.472, 0.062),
      new THREE.Vector3(side * 0.175, 1.462, 0.012),
    ]);
    const clavGeom = new THREE.TubeGeometry(clavCurve, 12, 0.0105, 8, false);
    const clavMesh = new THREE.Mesh(clavGeom, material);
    group.add(clavMesh);
  }

  return group;
}

/**
 * Builds a sculpted hand (palm wedge, thumb, gently curved grouped fingers).
 */
function buildSculptedHand(side, material) {
  const hand = new THREE.Group();
  const wrist = ARM_CURVES[side].getPoint(1.0);
  hand.position.copy(wrist);
  hand.rotation.z = side * 0.17;
  hand.rotation.x = 0.06;
  hand.rotation.y = side * -0.14;

  // Palm loft
  const palmGeom = createClosedLoft(
    (v, angle, out) => {
      const y = lerp(0.004, -0.088, v);
      const s = Math.sin(angle);
      const c = Math.cos(angle);
      const rx = lerp(0.025, 0.036, Math.sin(v * Math.PI * 0.65));
      const rz = lerp(0.016, 0.012, v);
      return out.set(s * rx, y, c * rz + v * 0.006);
    },
    8,
    14,
    true,
    true
  );
  const palm = new THREE.Mesh(palmGeom, material);
  palm.castShadow = true;
  hand.add(palm);

  // Relaxed finger block (4 sculpted digits slightly separated)
  const fingerSpecs = [
    { x: -side * 0.024, len: 0.074, r: 0.0078 }, // index
    { x: -side * 0.008, len: 0.082, r: 0.0082 }, // middle
    { x: side * 0.009, len: 0.076, r: 0.0076 }, // ring
    { x: side * 0.024, len: 0.061, r: 0.0066 }, // pinky
  ];
  for (const f of fingerSpecs) {
    const fCurve = new THREE.CatmullRomCurve3([
      new THREE.Vector3(f.x, -0.082, 0.006),
      new THREE.Vector3(f.x * 1.04, -0.082 - f.len * 0.55, 0.012),
      new THREE.Vector3(f.x * 1.02 - side * 0.004, -0.082 - f.len, 0.022),
    ]);
    const fGeom = new THREE.TubeGeometry(fCurve, 8, f.r, 8, false);
    const fMesh = new THREE.Mesh(fGeom, material);
    fMesh.castShadow = true;
    hand.add(fMesh);
  }

  // Thumb
  const thumbCurve = new THREE.CatmullRomCurve3([
    new THREE.Vector3(-side * 0.026, -0.032, 0.008),
    new THREE.Vector3(-side * 0.044, -0.062, 0.024),
    new THREE.Vector3(-side * 0.046, -0.095, 0.034),
  ]);
  const thumbGeom = new THREE.TubeGeometry(thumbCurve, 8, 0.0092, 8, false);
  const thumb = new THREE.Mesh(thumbGeom, material);
  thumb.castShadow = true;
  hand.add(thumb);

  return hand;
}

/**
 * Builds an athletic sculpted foot planted flush on Y = 0.
 */
function buildSculptedFoot(side, material) {
  const footGroup = new THREE.Group();
  footGroup.position.set(side * 0.118, 0, -0.008);
  footGroup.rotation.y = side * 0.12; // Natural slight outward toe flare

  // Loft from heel (-Z) to toe box (+Z) along Z axis
  const footGeom = createClosedLoft(
    (v, angle, out) => {
      const z = lerp(-0.056, 0.168, v);
      const s = Math.sin(angle);
      const c = Math.cos(angle);
      const halfWidth = sampleTable(
        [
          [0.0, 0.028],
          [0.2, 0.034],
          [0.52, 0.039],
          [0.78, 0.046], // ball of foot
          [0.95, 0.036],
          [1.0, 0.018],
        ],
        v
      );
      const topHeight = sampleTable(
        [
          [0.0, 0.048],
          [0.22, 0.072], // ankle join
          [0.48, 0.054], // instep
          [0.78, 0.028],
          [0.96, 0.019],
          [1.0, 0.01],
        ],
        v
      );
      // Flatten sole flush to y = 0
      const y = c >= 0 ? c * topHeight + 0.004 : Math.max(0.001, (1 + c * 0.85) * 0.005);
      // Slight lateral shift toward outer toe edge
      const xShift = side * lerp(0.0, 0.005, smoothstep(0.3, 0.85, v));
      return out.set(xShift + s * halfWidth, y, z);
    },
    18,
    18,
    true,
    true
  );

  const footMesh = new THREE.Mesh(footGeom, material);
  footMesh.castShadow = true;
  footMesh.receiveShadow = true;
  footGroup.add(footMesh);

  return footGroup;
}

/**
 * Builds the dark reflective obsidian disc pedestal with faint concentric rings.
 */
function buildPedestal() {
  const group = new THREE.Group();

  // Main beveled obsidian disc
  const discGeom = new THREE.CylinderGeometry(0.62, 0.66, 0.028, 72);
  const discMat = new THREE.MeshStandardMaterial({
    color: 0x0b0f17,
    roughness: 0.28,
    metalness: 0.55,
  });
  const disc = new THREE.Mesh(discGeom, discMat);
  disc.position.y = -0.014;
  disc.receiveShadow = true;
  group.add(disc);

  // Inner raised trim ring
  const ringRadii = [0.28, 0.42, 0.56, 0.618];
  const ringMeshes = [];
  ringRadii.forEach((r, idx) => {
    const t = new THREE.RingGeometry(r - 0.0022, r + 0.0022, 96);
    const mat = new THREE.MeshBasicMaterial({
      color: idx === 3 ? 0x26354d : 0x1a2436,
      transparent: true,
      opacity: idx === 3 ? 0.55 : idx === 1 ? 0.32 : 0.22,
      side: THREE.DoubleSide,
      depthWrite: false,
    });
    const m = new THREE.Mesh(t, mat);
    m.rotation.x = -Math.PI / 2;
    m.position.y = 0.0012;
    group.add(m);
    ringMeshes.push(m);
  });

  // Subtle ambient mode ring (tinted emerald in volume mode, cyan in recovery mode)
  const glowRingGeom = new THREE.RingGeometry(0.455, 0.464, 96);
  const glowRingMat = new THREE.MeshBasicMaterial({
    color: 0x18e096,
    transparent: true,
    opacity: 0.28,
    side: THREE.DoubleSide,
    depthWrite: false,
  });
  const glowRing = new THREE.Mesh(glowRingGeom, glowRingMat);
  glowRing.rotation.x = -Math.PI / 2;
  glowRing.position.y = 0.0015;
  group.add(glowRing);

  return { group, glowRing };
}

/**
 * Constructs the complete heroic athletic dark-obsidian ecorché human anatomy.
 * Returns `{ root, muscleMap, interactiveMeshes, pedestalGlowRing, dispose }`.
 */
export function buildAnatomicalBody() {
  const root = new THREE.Group();
  const { bumpMap, roughnessMap } = createProceduralMuscleTextures();

  // Matte obsidian-graphite sculptural chassis material
  const chassisMat = new THREE.MeshStandardMaterial({
    color: 0x141a24,
    roughness: 0.62,
    metalness: 0.18,
    roughnessMap,
    bumpMap,
    bumpScale: 0.0014,
  });

  // Slight contrast joint/tendon seam shading for subtle realism
  const seamMat = new THREE.MeshStandardMaterial({
    color: 0x0f141d,
    roughness: 0.72,
    metalness: 0.12,
  });

  // ---------------- BASE BODY CHASSIS ----------------
  const chassisGroup = new THREE.Group();

  // Torso chassis
  const torsoGeom = createClosedLoft(
    (v, angle, out) => {
      const y = lerp(0.855, 1.522, v);
      return evalTorsoPoint(y, angle, -0.002, out);
    },
    34,
    36,
    true,
    true
  );
  const torsoMesh = new THREE.Mesh(torsoGeom, chassisMat);
  torsoMesh.castShadow = true;
  torsoMesh.receiveShadow = true;
  chassisGroup.add(torsoMesh);

  // Head & Neck & Clavicles
  chassisGroup.add(buildSculptedHead(chassisMat));

  // Bilateral Arms, Shoulders, Hands, Legs, Feet
  for (const side of [-1, 1]) {
    // Rounded shoulder joint blend cap
    const shoulderGeom = new THREE.SphereGeometry(0.068, 18, 14);
    shoulderGeom.scale(0.95, 1.05, 0.96);
    const shoulderMesh = new THREE.Mesh(shoulderGeom, chassisMat);
    shoulderMesh.position.set(side * 0.202, 1.428, -0.008);
    shoulderMesh.castShadow = true;
    chassisGroup.add(shoulderMesh);

    // Arm shaft
    const armGeom = createClosedLoft(
      (v, angle, out) => evalArmPoint(side, v, angle, -0.002, out),
      26,
      20,
      true,
      true
    );
    const armMesh = new THREE.Mesh(armGeom, chassisMat);
    armMesh.castShadow = true;
    armMesh.receiveShadow = true;
    chassisGroup.add(armMesh);

    // Hand
    chassisGroup.add(buildSculptedHand(side, chassisMat));

    // Leg shaft
    const legGeom = createClosedLoft(
      (v, angle, out) => evalLegPoint(side, v, angle, -0.002, out),
      30,
      24,
      true,
      true
    );
    const legMesh = new THREE.Mesh(legGeom, chassisMat);
    legMesh.castShadow = true;
    legMesh.receiveShadow = true;
    chassisGroup.add(legMesh);

    // Subtle sculpted kneecap / patella highlight
    const patellaGeom = new THREE.SphereGeometry(0.029, 12, 10);
    patellaGeom.scale(0.92, 1.12, 0.65);
    const patella = new THREE.Mesh(patellaGeom, seamMat);
    const kneePt = LEG_CURVES[side].getPoint(0.5);
    patella.position.set(kneePt.x, kneePt.y + 0.008, kneePt.z + 0.044);
    chassisGroup.add(patella);

    // Athletic foot
    chassisGroup.add(buildSculptedFoot(side, chassisMat));
  }

  root.add(chassisGroup);

  // ---------------- 28 SCULPTED SUB-MUSCLES ----------------
  const muscleMap = {};
  const interactiveMeshes = [];

  // Shared factory creates one physical PBR material per sub-muscle ID
  // so L/R and multi-head meshes transition color & emissive glow cleanly in lockstep!
  function getOrCreateMuscleEntry(subMuscleId) {
    if (!muscleMap[subMuscleId]) {
      const material = new THREE.MeshStandardMaterial({
        color: new THREE.Color(0x232a3a),
        emissive: new THREE.Color(0x000000),
        emissiveIntensity: 0.0,
        roughness: 0.44,
        metalness: 0.16,
        bumpMap,
        bumpScale: 0.0032,
      });

      muscleMap[subMuscleId] = {
        subMuscleId,
        muscleGroupId: SUB_MUSCLE_TO_GROUP[subMuscleId],
        material,
        meshes: [],
        currentColor: new THREE.Color(0x232a3a),
        targetColor: new THREE.Color(0x232a3a),
        currentEmissive: new THREE.Color(0x000000),
        targetEmissive: new THREE.Color(0x000000),
        currentEmissiveIntensity: 0.0,
        targetEmissiveIntensity: 0.0,
        currentRoughness: 0.48,
        targetRoughness: 0.48,
        status: 'zero',
        recoveryPercent: 100,
      };
    }
    return muscleMap[subMuscleId];
  }

  function registerMuscle(subMuscleId, geometry, outwardFn) {
    ensureOutwardNormals(geometry, outwardFn);
    const entry = getOrCreateMuscleEntry(subMuscleId);
    const mesh = new THREE.Mesh(geometry, entry.material);
    mesh.castShadow = true;
    mesh.receiveShadow = true;
    mesh.userData = {
      subMuscleId,
      muscleGroupId: entry.muscleGroupId,
    };
    entry.meshes.push(mesh);
    interactiveMeshes.push(mesh);
    root.add(mesh);
  }

  // Helper outward vector functions for guaranteed correct triangle winding
  const torsoOutward = (p, out) => out.set(p.x, 0, p.z).normalize();
  const shoulderOutward = (side) => (p, out) =>
    out.set(p.x - side * 0.205, p.y - 1.425, p.z + 0.008).normalize();
  const armOutward = (side) => (p, out) => {
    const t = clamp01((1.432 - p.y) / (1.432 - 0.896));
    const c = ARM_CURVES[side].getPoint(t);
    return out.set(p.x - c.x, 0, p.z - c.z).normalize();
  };
  const legOutward = (side) => (p, out) => {
    const t = clamp01((0.895 - p.y) / (0.895 - 0.072));
    const c = LEG_CURVES[side].getPoint(t);
    return out.set(p.x - c.x, 0, p.z - c.z).normalize();
  };

  for (const side of [-1, 1]) {
    // =========================================================================
    // 1–3. SHOULDERS (Front Delt, Side Delt, Rear Delt)
    // =========================================================================
    registerMuscle(
      'front_delt',
      createMusclePatch(
        (u, v, off, out) => {
          const phi = lerp(0.08, 1.02, u) + lerp(-0.08, 0.22, v);
          return evalShoulderCap(side, phi, lerp(0.05, 0.86, v), off, out);
        },
        { uSegs: 12, vSegs: 14, thickness: 0.017, proudOffset: 0.003, fiberFreq: 5, fiberAmp: 0.0014 }
      ),
      shoulderOutward(side)
    );

    registerMuscle(
      'side_delt',
      createMusclePatch(
        (u, v, off, out) => {
          const halfSpan = lerp(0.56, 0.34, Math.pow(v, 1.2));
          const phi = 1.57 + lerp(-halfSpan, halfSpan, u);
          return evalShoulderCap(side, phi, lerp(0.04, 0.94, v), off, out);
        },
        { uSegs: 14, vSegs: 16, thickness: 0.022, proudOffset: 0.004, fiberFreq: 6, fiberAmp: 0.0018 }
      ),
      shoulderOutward(side)
    );

    registerMuscle(
      'rear_delt',
      createMusclePatch(
        (u, v, off, out) => {
          const phi = lerp(2.12, 3.04, u) + lerp(0.12, -0.22, v);
          return evalShoulderCap(side, phi, lerp(0.06, 0.84, v), off, out);
        },
        { uSegs: 12, vSegs: 14, thickness: 0.016, proudOffset: 0.003, fiberFreq: 5, fiberAmp: 0.0013 }
      ),
      shoulderOutward(side)
    );

    // =========================================================================
    // 4–6. CHEST (Upper, Mid, Lower)
    // =========================================================================
    registerMuscle(
      'upper_chest',
      createTorsoMuscle(side, {
        y0: 1.388,
        y1: 1.464,
        aStart: 0.56,
        aEnd: 0.42,
        wStart: 0.86,
        wEnd: 0.62,
        thickness: 0.018,
        proudOffset: 0.003,
        fiberFreq: 5,
        fiberAmp: 0.0012,
      }),
      torsoOutward
    );

    registerMuscle(
      'mid_chest',
      createTorsoMuscle(side, {
        y0: 1.302,
        y1: 1.394,
        aStart: 0.48,
        aEnd: 0.52,
        wStart: 0.80,
        wEnd: 0.88,
        thickness: 0.023,
        proudOffset: 0.0035,
        uPow: 0.52,
        vPow: 0.52,
        fiberFreq: 6,
        fiberAmp: 0.0015,
      }),
      torsoOutward
    );

    registerMuscle(
      'lower_chest',
      createTorsoMuscle(side, {
        y0: 1.248,
        y1: 1.308,
        aStart: 0.46,
        aEnd: 0.50,
        wStart: 0.68,
        wEnd: 0.82,
        thickness: 0.018,
        proudOffset: 0.003,
        uPow: 0.58,
        vPow: 0.56,
        curveA: 0.06,
      }),
      torsoOutward
    );

    // =========================================================================
    // 7–10. BACK (Upper Traps, Mid Back, Lats, Lower Back)
    // =========================================================================
    registerMuscle(
      'upper_traps',
      createTorsoMuscle(side, {
        y0: 1.404,
        y1: 1.524,
        aStart: 2.66,
        aEnd: 1.98,
        wStart: 0.64,
        wEnd: 0.56,
        wMid: 0.90,
        thickness: 0.021,
        proudOffset: 0.0045,
        uPow: 0.56,
        vPow: 0.54,
      }),
      torsoOutward
    );

    registerMuscle(
      'mid_back',
      createTorsoMuscle(side, {
        y0: 1.205,
        y1: 1.408,
        aStart: 2.74,
        aEnd: 2.64,
        wStart: 0.52,
        wEnd: 0.66,
        wMid: 0.72,
        thickness: 0.018,
        proudOffset: 0.0035,
        fiberFreq: 5,
        fiberAmp: 0.0015,
      }),
      torsoOutward
    );

    registerMuscle(
      'lats',
      createTorsoMuscle(side, {
        y0: 1.095,
        y1: 1.368,
        aStart: 2.38,
        aEnd: 1.78,
        wStart: 0.42,
        wEnd: 0.88,
        wMid: 0.84,
        thickness: 0.024,
        proudOffset: 0.004,
        uPow: 0.56,
        vPow: 0.55,
        fiberFreq: 6,
        fiberAmp: 0.0018,
        curveA: -0.08,
      }),
      torsoOutward
    );

    registerMuscle(
      'lower_back',
      createTorsoMuscle(side, {
        y0: 0.992,
        y1: 1.205,
        aStart: 2.78,
        aEnd: 2.82,
        wStart: 0.50,
        wEnd: 0.46,
        wMid: 0.58,
        thickness: 0.018,
        proudOffset: 0.003,
        uPow: 0.58,
        vPow: 0.58,
      }),
      torsoOutward
    );

    // =========================================================================
    // 11–13. BICEPS (Long Head, Short Head, Brachialis)
    // =========================================================================
    registerMuscle(
      'biceps_long',
      createMusclePatch(
        (u, v, off, out) => {
          const t = lerp(0.16, 0.46, v);
          const a = lerp(0.26, 0.92, u);
          return evalArmPoint(side, t, a, off, out);
        },
        { uSegs: 10, vSegs: 14, thickness: 0.014, proudOffset: 0.0025 }
      ),
      armOutward(side)
    );

    registerMuscle(
      'biceps_short',
      createMusclePatch(
        (u, v, off, out) => {
          const t = lerp(0.15, 0.46, v);
          const a = lerp(-0.56, 0.24, u);
          return evalArmPoint(side, t, a, off, out);
        },
        { uSegs: 10, vSegs: 14, thickness: 0.013, proudOffset: 0.0022 }
      ),
      armOutward(side)
    );

    registerMuscle(
      'brachialis',
      createMusclePatch(
        (u, v, off, out) => {
          const t = lerp(0.30, 0.50, v);
          const a = lerp(0.95, 1.72, u);
          return evalArmPoint(side, t, a, off, out);
        },
        { uSegs: 8, vSegs: 10, thickness: 0.011, proudOffset: 0.0025 }
      ),
      armOutward(side)
    );

    // =========================================================================
    // 14–15. TRICEPS (Long Head, Lateral/Medial Head)
    // =========================================================================
    registerMuscle(
      'triceps_long',
      createMusclePatch(
        (u, v, off, out) => {
          const t = lerp(0.13, 0.46, v);
          const a = lerp(-2.95, -1.92, u);
          return evalArmPoint(side, t, a, off, out);
        },
        { uSegs: 10, vSegs: 14, thickness: 0.015, proudOffset: 0.0025 }
      ),
      armOutward(side)
    );

    registerMuscle(
      'triceps_lat_med',
      createMusclePatch(
        (u, v, off, out) => {
          const t = lerp(0.14, 0.46, v);
          const a = lerp(1.76, 2.96, u);
          return evalArmPoint(side, t, a, off, out);
        },
        { uSegs: 12, vSegs: 14, thickness: 0.015, proudOffset: 0.0028 }
      ),
      armOutward(side)
    );

    // =========================================================================
    // 16–17. FOREARMS (Flexors, Extensors)
    // =========================================================================
    registerMuscle(
      'forearm_flexors',
      createMusclePatch(
        (u, v, off, out) => {
          const t = lerp(0.51, 0.90, v);
          const a = lerp(-1.25, 0.55, u);
          return evalArmPoint(side, t, a, off, out);
        },
        { uSegs: 10, vSegs: 14, thickness: 0.011, proudOffset: 0.0022 }
      ),
      armOutward(side)
    );

    registerMuscle(
      'forearm_extensors',
      createMusclePatch(
        (u, v, off, out) => {
          const t = lerp(0.49, 0.88, v);
          const a = lerp(0.62, 2.75, u);
          return evalArmPoint(side, t, a, off, out);
        },
        { uSegs: 12, vSegs: 14, thickness: 0.012, proudOffset: 0.0024 }
      ),
      armOutward(side)
    );

    // =========================================================================
    // 18–19. ABS (Sculpted 6/8-pack Rectus Abdominis + Obliques)
    // =========================================================================
    const abRows = [
      { y0: 0.996, y1: 1.070, w: 0.31, thick: 0.012 }, // lower tapered abs
      { y0: 1.074, y1: 1.124, w: 0.36, thick: 0.013 }, // row 3
      { y0: 1.128, y1: 1.178, w: 0.38, thick: 0.014 }, // row 2
      { y0: 1.182, y1: 1.236, w: 0.38, thick: 0.0145 }, // upper row
    ];
    for (const row of abRows) {
      registerMuscle(
        'rectus_abdominis',
        createTorsoMuscle(side, {
          y0: row.y0,
          y1: row.y1,
          aStart: row.w * 0.54 + 0.03,
          aEnd: row.w * 0.54 + 0.03,
          wStart: row.w,
          wEnd: row.w,
          thickness: row.thick,
          proudOffset: 0.0028,
          uPow: 0.50,
          vPow: 0.50,
          uSegs: 8,
          vSegs: 8,
        }),
        torsoOutward
      );
    }

    registerMuscle(
      'obliques',
      createTorsoMuscle(side, {
        y0: 0.998,
        y1: 1.225,
        aStart: 0.98,
        aEnd: 1.12,
        wStart: 0.62,
        wEnd: 0.72,
        wMid: 0.80,
        thickness: 0.015,
        proudOffset: 0.0028,
        fiberFreq: 4,
        fiberAmp: 0.0012,
      }),
      torsoOutward
    );

    // =========================================================================
    // 20–21. GLUTES (Glute Max, Glute Medius)
    // =========================================================================
    registerMuscle(
      'glute_max',
      createTorsoMuscle(side, {
        y0: 0.865,
        y1: 0.994,
        aStart: 2.52,
        aEnd: 2.48,
        wStart: 0.96,
        wEnd: 0.96,
        wMid: 1.10,
        thickness: 0.028,
        proudOffset: 0.004,
        uPow: 0.52,
        vPow: 0.55,
      }),
      torsoOutward
    );

    registerMuscle(
      'glute_med',
      createTorsoMuscle(side, {
        y0: 0.955,
        y1: 1.032,
        aStart: 1.72,
        aEnd: 1.98,
        wStart: 0.68,
        wEnd: 0.76,
        thickness: 0.017,
        proudOffset: 0.0035,
      }),
      torsoOutward
    );

    // =========================================================================
    // 22–24. QUADS (Rectus Femoris, Vastus Lateralis, Vastus Medialis/VMO)
    // =========================================================================
    registerMuscle(
      'rectus_femoris',
      createMusclePatch(
        (u, v, off, out) => {
          const t = lerp(0.06, 0.44, v);
          const halfW = lerp(0.38, 0.24, Math.pow(v, 1.3));
          const a = 0.04 + lerp(-halfW, halfW, u);
          return evalLegPoint(side, t, a, off, out);
        },
        { uSegs: 10, vSegs: 18, thickness: 0.019, proudOffset: 0.0032 }
      ),
      legOutward(side)
    );

    registerMuscle(
      'vastus_lateralis',
      createMusclePatch(
        (u, v, off, out) => {
          const t = lerp(0.05, 0.46, v);
          const centerA = lerp(0.95, 0.76, v);
          const halfW = lerp(0.54, 0.34, Math.pow(v, 1.15));
          const a = centerA + lerp(-halfW, halfW, u);
          return evalLegPoint(side, t, a, off, out);
        },
        { uSegs: 12, vSegs: 18, thickness: 0.022, proudOffset: 0.0036 }
      ),
      legOutward(side)
    );

    registerMuscle(
      'vastus_medialis',
      createMusclePatch(
        (u, v, off, out) => {
          // Iconic VMO teardrop hugging lower-inner knee
          const t = lerp(0.18, 0.465, v);
          const centerA = lerp(-0.62, -0.52, v);
          const halfW = lerp(0.24, 0.44, Math.sin(v * Math.PI * 0.72));
          const a = centerA + lerp(-halfW, halfW, u);
          return evalLegPoint(side, t, a, off, out);
        },
        { uSegs: 10, vSegs: 14, thickness: 0.017, proudOffset: 0.0032 }
      ),
      legOutward(side)
    );

    // =========================================================================
    // 25–26. HAMSTRINGS (Outer / Biceps Femoris, Inner / Semis)
    // =========================================================================
    registerMuscle(
      'hamstrings_outer',
      createMusclePatch(
        (u, v, off, out) => {
          const t = lerp(0.08, 0.46, v);
          const a = lerp(1.62, 2.52, u);
          return evalLegPoint(side, t, a, off, out);
        },
        { uSegs: 10, vSegs: 16, thickness: 0.018, proudOffset: 0.003 }
      ),
      legOutward(side)
    );

    registerMuscle(
      'hamstrings_inner',
      createMusclePatch(
        (u, v, off, out) => {
          const t = lerp(0.08, 0.46, v);
          const a = lerp(2.58, 3.65, u);
          return evalLegPoint(side, t, a, off, out);
        },
        { uSegs: 10, vSegs: 16, thickness: 0.018, proudOffset: 0.003 }
      ),
      legOutward(side)
    );

    // =========================================================================
    // 27–28. CALVES (Gastrocnemius twin diamond heads + Soleus)
    // =========================================================================
    // Lateral gastrocnemius head
    registerMuscle(
      'gastrocnemius',
      createMusclePatch(
        (u, v, off, out) => {
          const t = lerp(0.535, 0.745, v);
          const halfW = lerp(0.30, 0.42, Math.sin(v * Math.PI));
          const a = 2.48 + lerp(-halfW, halfW, u);
          return evalLegPoint(side, t, a, off, out);
        },
        { uSegs: 10, vSegs: 14, thickness: 0.017, proudOffset: 0.003 }
      ),
      legOutward(side)
    );
    // Medial gastrocnemius head (slightly lower & fuller, anatomically accurate!)
    registerMuscle(
      'gastrocnemius',
      createMusclePatch(
        (u, v, off, out) => {
          const t = lerp(0.535, 0.77, v);
          const halfW = lerp(0.32, 0.46, Math.sin(v * Math.PI));
          const a = 3.46 + lerp(-halfW, halfW, u);
          return evalLegPoint(side, t, a, off, out);
        },
        { uSegs: 10, vSegs: 14, thickness: 0.018, proudOffset: 0.0032 }
      ),
      legOutward(side)
    );

    // Soleus (lower-lateral & posterior deeper sheath leading to Achilles)
    registerMuscle(
      'soleus',
      createMusclePatch(
        (u, v, off, out) => {
          const t = lerp(0.68, 0.90, v);
          const a = lerp(1.96, 4.18, u);
          return evalLegPoint(side, t, a, off, out);
        },
        { uSegs: 14, vSegs: 12, thickness: 0.012, proudOffset: 0.0024 }
      ),
      legOutward(side)
    );
  }

  // Subtle dark obsidian reflective pedestal
  const { group: pedestalGroup, glowRing: pedestalGlowRing } = buildPedestal();
  root.add(pedestalGroup);

  // ---------------- MALE / FEMALE ATHLETIC MORPH DATA ----------------
  // Continuous spatial deformation keeps all 28 muscle shells tightly locked
  // to the underlying chassis with zero floating seams or z-fighting.
  function evalFemaleWarp(x, y, z, out) {
    // 1. Shoulder / clavicle / upper ribcage taper (y: 1.18 .. 1.54)
    const upperEnv =
      smoothstep(1.16, 1.38, y) * (1 - smoothstep(1.48, 1.62, y));
    // 2. Waist cinch (peak at y = 1.10)
    const waistEnv = Math.exp(-Math.pow((y - 1.10) / 0.115, 2));
    // 3. Hip / pelvis / glute curve (peak at y = 0.925)
    const hipEnv = Math.exp(-Math.pow((y - 0.925) / 0.125, 2));
    // 4. Outer thigh graceful taper (y: 0.56 .. 0.88)
    const thighEnv =
      smoothstep(0.50, 0.78, y) * (1 - smoothstep(0.88, 1.02, y));
    // 5. Head/neck subtle refinement (y: 1.50 .. 1.82)
    const neckEnv =
      smoothstep(1.46, 1.55, y) * (1 - smoothstep(1.62, 1.72, y));
    const headEnv = smoothstep(1.56, 1.66, y);

    let sx = 1.0;
    let sz = 1.0;
    let zShift = 0.0;
    let xShift = 0.0;

    // Smooth arm blend factor avoids any step crease near the axilla/deltoid seam
    const armWeight =
      smoothstep(0.18, 0.24, Math.abs(x)) *
      smoothstep(0.70, 0.80, y) *
      (1 - smoothstep(1.42, 1.50, y));
    sx -= upperEnv * lerp(0.115, 0.075, armWeight);
    sx -= waistEnv * lerp(0.155, 0.025, armWeight);
    sx += hipEnv * lerp(0.125, 0.025, armWeight);
    sx += thighEnv * 0.065;
    sx -= neckEnv * 0.11;
    sx -= headEnv * 0.055;

    // Depth sculpting: refined upper back/waist, fuller glutes & athletic chest
    sz -= upperEnv * 0.045;
    sz -= waistEnv * 0.075;
    if (z < -0.015) {
      // Sculpted gluteal posterior projection
      const glutePosterior = hipEnv * smoothstep(-0.015, -0.075, z);
      sz += glutePosterior * 0.22;
      zShift -= glutePosterior * 0.012;
    } else if (z > 0.02 && Math.abs(x) < 0.18) {
      // Subtle athletic pectoral/bust contour
      const bustY = Math.exp(-Math.pow((y - 1.335) / 0.068, 2));
      const bustX = smoothstep(0.01, 0.065, Math.abs(x)) *
        (1 - smoothstep(0.11, 0.165, Math.abs(x)));
      const bustFront = smoothstep(0.02, 0.085, z);
      zShift += bustY * bustX * bustFront * 0.024;
    }

    // Pull shoulder sockets & upper arms inward slightly to follow narrower
    // clavicles, while flaring wrists out slightly to clear fuller hips.
    if (armWeight > 0.001) {
      const shoulderT = smoothstep(1.18, 1.44, y);
      xShift -= Math.sign(x) * shoulderT * 0.014 * armWeight;
      const handClear = Math.exp(-Math.pow((y - 0.92) / 0.16, 2));
      xShift += Math.sign(x) * handClear * 0.018 * armWeight;
    }

    // Subtle overall athletic height ratio while keeping feet anchored at Y=0
    const ny = y;
    out.set(x * sx + xShift, ny, z * sz + zShift);
  }

  const morphEntries = [];
  const tmpWarp = new THREE.Vector3();
  const invMatrix = new THREE.Matrix4();
  root.updateMatrixWorld(true);
  root.traverse((obj) => {
    if (!obj.isMesh || obj.parent === pedestalGroup) return;
    const pos = obj.geometry?.attributes?.position;
    if (!pos) return;
    if (morphEntries.some((m) => m.geometry === obj.geometry)) return;

    const base = new Float32Array(pos.array);
    const female = new Float32Array(base.length);
    const usesWorldOffset =
      obj.position.x !== 0 ||
      obj.position.y !== 0 ||
      obj.position.z !== 0 ||
      (obj.parent !== chassisGroup && obj.parent !== root);
    if (usesWorldOffset) {
      invMatrix.copy(obj.matrixWorld).invert();
    }

    for (let i = 0; i < base.length; i += 3) {
      const lx = base[i];
      const ly = base[i + 1];
      const lz = base[i + 2];
      if (usesWorldOffset) {
        tmpWarp.set(lx, ly, lz).applyMatrix4(obj.matrixWorld);
        evalFemaleWarp(tmpWarp.x, tmpWarp.y, tmpWarp.z, tmpWarp);
        tmpWarp.applyMatrix4(invMatrix);
      } else {
        evalFemaleWarp(lx, ly, lz, tmpWarp);
      }
      female[i] = tmpWarp.x;
      female[i + 1] = tmpWarp.y;
      female[i + 2] = tmpWarp.z;
    }
    morphEntries.push({ geometry: obj.geometry, base, female });
  });

  // ---------------- 3D BLIND-SPOT MARKER BEACONS ----------------
  const beaconGroup = new THREE.Group();
  const beaconCoreGeom = new THREE.SphereGeometry(0.0135, 12, 10);
  const beaconRingGeom = new THREE.RingGeometry(0.020, 0.028, 28);
  const beaconsBySubMuscle = {};
  const allBeacons = [];

  for (const [subMuscleId, entry] of Object.entries(muscleMap)) {
    beaconsBySubMuscle[subMuscleId] = [];
    for (const mesh of entry.meshes) {
      const pos = mesh.geometry.attributes.position;
      const nrm = mesh.geometry.attributes.normal;
      if (!pos || !nrm) continue;

      // Pick the mid-belly vertex (highest centroid alignment) for accurate placement
      const centroid = new THREE.Vector3();
      const avgNormal = new THREE.Vector3();
      const p = new THREE.Vector3();
      const n = new THREE.Vector3();
      for (let i = 0; i < pos.count; i++) {
        p.fromBufferAttribute(pos, i);
        n.fromBufferAttribute(nrm, i);
        centroid.add(p);
        avgNormal.add(n);
      }
      centroid.divideScalar(Math.max(1, pos.count));
      if (avgNormal.lengthSq() < 1e-6) {
        avgNormal.set(centroid.x, 0, centroid.z);
      }
      avgNormal.normalize();

      const maleAnchor = centroid.clone().addScaledVector(avgNormal, 0.028);
      const femaleAnchor = new THREE.Vector3();
      evalFemaleWarp(centroid.x, centroid.y, centroid.z, femaleAnchor);
      femaleAnchor.addScaledVector(avgNormal, 0.028);

      const coreMat = new THREE.MeshBasicMaterial({
        color: 0xf59e0b,
        transparent: true,
        opacity: 0.9,
        depthWrite: false,
      });
      const ringMat = new THREE.MeshBasicMaterial({
        color: 0xf59e0b,
        transparent: true,
        opacity: 0.65,
        side: THREE.DoubleSide,
        depthWrite: false,
      });

      const node = new THREE.Group();
      const core = new THREE.Mesh(beaconCoreGeom, coreMat);
      const ring = new THREE.Mesh(beaconRingGeom, ringMat);
      node.add(core);
      node.add(ring);
      node.position.copy(maleAnchor);
      node.visible = false;
      beaconGroup.add(node);

      const beacon = {
        subMuscleId,
        muscleGroupId: entry.muscleGroupId,
        node,
        core,
        ring,
        coreMat,
        ringMat,
        maleAnchor,
        femaleAnchor,
      };
      beaconsBySubMuscle[subMuscleId].push(beacon);
      allBeacons.push(beacon);
    }
  }
  root.add(beaconGroup);

  function applyPhysiqueMorph(t) {
    const clamped = clamp01(t);
    for (let m = 0; m < morphEntries.length; m++) {
      const entry = morphEntries[m];
      const posAttr = entry.geometry.attributes.position;
      const arr = posAttr.array;
      const base = entry.base;
      const female = entry.female;
      for (let i = 0; i < arr.length; i++) {
        arr[i] = base[i] + (female[i] - base[i]) * clamped;
      }
      posAttr.needsUpdate = true;
      entry.geometry.computeVertexNormals();
    }
    for (let b = 0; b < allBeacons.length; b++) {
      const beacon = allBeacons[b];
      beacon.node.position.lerpVectors(
        beacon.maleAnchor,
        beacon.femaleAnchor,
        clamped
      );
    }
  }

  function dispose() {
    bumpMap.dispose();
    roughnessMap.dispose();
    beaconCoreGeom.dispose();
    beaconRingGeom.dispose();
    root.traverse((obj) => {
      if (obj.isMesh) {
        obj.geometry?.dispose();
        const mats = Array.isArray(obj.material) ? obj.material : [obj.material];
        mats.forEach((m) => m?.dispose());
      }
    });
  }

  return {
    root,
    muscleMap,
    interactiveMeshes,
    pedestalGlowRing,
    beaconsBySubMuscle,
    allBeacons,
    applyPhysiqueMorph,
    dispose,
  };
}
