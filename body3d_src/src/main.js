import * as THREE from 'three';
import {
  buildAnatomicalBody,
  SUB_MUSCLE_TO_GROUP,
  SUB_MUSCLE_VIEW_YAW,
} from './anatomy.js';

// ---------------- BRIDGE CHANNEL HELPER ----------------
function postToFlutter(payload) {
  try {
    const json = JSON.stringify(payload);
    if (window.MuscleChannel && typeof window.MuscleChannel.postMessage === 'function') {
      window.MuscleChannel.postMessage(json);
    }
  } catch (_) {
    // Ignore outside WebView
  }
}

// ---------------- SEMANTIC HEATMAP PALETTE ----------------
const COLOR_ZERO = new THREE.Color('#232A3A');
const COLOR_GAP_PULSE = new THREE.Color('#F59E0B');
const COLOR_LOW = new THREE.Color('#F59E0B');
const COLOR_OPTIMAL = new THREE.Color('#18E096');
const COLOR_HIGH = new THREE.Color('#FF5A5F');
const COLOR_FRESH = new THREE.Color('#38BDF8');

const COLOR_VOLUME_RING = new THREE.Color('#18E096');
const COLOR_RECOVERY_RING = new THREE.Color('#38BDF8');
const COLOR_SELECTED_BOOST = new THREE.Color('#FFFFFF');
const COLOR_ISOLATED_DIM = new THREE.Color('#121722');

function computeTargetStyle(
  entry,
  data,
  mode,
  highlightGaps,
  isSelected,
  isDimmedByIsolation
) {
  const baseColor = entry.targetColor;
  const emissive = entry.targetEmissive;

  const status = data?.status ?? 'zero';
  const recovery = typeof data?.recoveryPercent === 'number'
    ? Math.max(0, Math.min(100, data.recoveryPercent))
    : 100;

  let emIntensity = 0.05;
  let roughness = 0.44;
  let targetOpacity = 1.0;

  if (mode === 'recovery') {
    if (recovery <= 35) {
      const t = recovery / 35;
      baseColor.copy(COLOR_HIGH).lerp(COLOR_LOW, t * 0.45);
      emissive.copy(baseColor);
      emIntensity = 0.34 - t * 0.08;
    } else if (recovery <= 75) {
      const t = (recovery - 35) / 40;
      baseColor.copy(COLOR_LOW).lerp(COLOR_OPTIMAL, t);
      emissive.copy(baseColor);
      emIntensity = 0.24;
    } else {
      const t = (recovery - 75) / 25;
      baseColor.copy(COLOR_OPTIMAL).lerp(COLOR_FRESH, t);
      emissive.copy(baseColor);
      emIntensity = 0.22 + t * 0.14;
    }
    roughness = 0.38;
  } else {
    // Volume mode
    if (data?.color && status !== 'zero') {
      baseColor.set(data.color);
    } else if (status === 'low') {
      baseColor.copy(COLOR_LOW);
    } else if (status === 'optimal') {
      baseColor.copy(COLOR_OPTIMAL);
    } else if (status === 'high') {
      baseColor.copy(COLOR_HIGH);
    } else {
      baseColor.copy(COLOR_ZERO);
    }

    if (status === 'zero') {
      emissive.copy(highlightGaps ? COLOR_GAP_PULSE : COLOR_ZERO);
      emIntensity = highlightGaps ? 0.24 : 0.02;
      roughness = 0.56;
    } else if (status === 'low') {
      emissive.copy(COLOR_LOW);
      emIntensity = 0.28;
      roughness = 0.40;
    } else if (status === 'optimal') {
      emissive.copy(COLOR_OPTIMAL);
      emIntensity = 0.32;
      roughness = 0.36;
    } else {
      emissive.copy(COLOR_HIGH);
      emIntensity = 0.42;
      roughness = 0.34;
    }
  }

  if (isDimmedByIsolation) {
    baseColor.copy(COLOR_ISOLATED_DIM);
    emissive.copy(COLOR_ISOLATED_DIM);
    emIntensity = 0.01;
    roughness = 0.78;
    targetOpacity = 0.22;
  } else if (isSelected) {
    baseColor.lerp(COLOR_SELECTED_BOOST, 0.18);
    if (status === 'zero' && mode === 'volume') {
      emissive.copy(COLOR_FRESH);
    }
    emIntensity = Math.max(emIntensity + 0.38, 0.62);
    roughness = 0.26;
  }

  entry.status = status;
  entry.recoveryPercent = recovery;
  entry.targetEmissiveIntensity = emIntensity;
  entry.targetRoughness = roughness;
  entry.targetOpacity = targetOpacity;
  entry.isDimmed = isDimmedByIsolation;
}

// ---------------- SCENE SETUP ----------------
function init() {
  const canvas = document.getElementById('viewer-canvas');
  const errorEl = document.getElementById('webgl-error');

  let renderer;
  try {
    renderer = new THREE.WebGLRenderer({
      canvas,
      antialias: true,
      alpha: true,
      powerPreference: 'high-performance',
    });
  } catch (err) {
    if (errorEl) errorEl.style.display = 'flex';
    postToFlutter({ type: 'error', message: String(err?.message || err) });
    return;
  }

  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
  renderer.setSize(window.innerWidth, window.innerHeight, false);
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.16;
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFShadowMap;
  renderer.setClearColor(0x000000, 0);

  const scene = new THREE.Scene();

  const camera = new THREE.PerspectiveCamera(
    33,
    window.innerWidth / Math.max(1, window.innerHeight),
    0.1,
    40
  );

  // Studio 3-point cinematic lighting tuned for dark obsidian sculptural muscles
  const hemiLight = new THREE.HemisphereLight(0xcfe4ff, 0x0b1019, 0.72);
  scene.add(hemiLight);

  // Warm-white key light from upper front-right
  const keyLight = new THREE.DirectionalLight(0xfff4e6, 2.35);
  keyLight.position.set(2.4, 3.6, 3.2);
  keyLight.castShadow = true;
  keyLight.shadow.mapSize.set(1024, 1024);
  keyLight.shadow.camera.near = 0.5;
  keyLight.shadow.camera.far = 12;
  keyLight.shadow.camera.left = -1.2;
  keyLight.shadow.camera.right = 1.2;
  keyLight.shadow.camera.top = 2.4;
  keyLight.shadow.camera.bottom = -0.5;
  keyLight.shadow.bias = -0.0005;
  keyLight.shadow.normalBias = 0.02;
  scene.add(keyLight);

  // Cool cyan-slate rim light from behind-left to trace muscular silhouettes
  const rimLight = new THREE.DirectionalLight(0x6fd8ff, 1.95);
  rimLight.position.set(-2.6, 2.4, -2.8);
  scene.add(rimLight);

  // Subtle emerald-slate secondary rim from behind-right
  const backRightRim = new THREE.DirectionalLight(0x9fb8d8, 1.05);
  backRightRim.position.set(2.2, 1.9, -2.4);
  scene.add(backRightRim);

  // Soft neutral front-left fill light
  const fillLight = new THREE.DirectionalLight(0xbdd3f2, 0.75);
  fillLight.position.set(-2.4, 1.2, 2.0);
  scene.add(fillLight);

  // Subtle overhead halo spot for sculptural cranium/shoulder pop
  const topLight = new THREE.DirectionalLight(0xeef5ff, 0.65);
  topLight.position.set(0, 4.0, 0.4);
  scene.add(topLight);

  // ---------------- BUILD 3D ANATOMICAL FIGURE ----------------
  const anatomy = buildAnatomicalBody();
  scene.add(anatomy.root);

  // ---------------- STATE ----------------
  const state = {
    mode: 'volume',
    highlightGaps: false,
    selectedId: null,
    physiquePreset: 'male',
    isolatedGroupId: null,
    showBlindSpotMarkers: true,
    muscles: {},
  };

  let currentMorph = 0.0;
  let targetMorph = 0.0;

  function refreshAllTargets() {
    for (const [id, entry] of Object.entries(anatomy.muscleMap)) {
      const data = state.muscles[id];
      const isDimmed =
        state.isolatedGroupId !== null &&
        entry.muscleGroupId !== state.isolatedGroupId;
      computeTargetStyle(
        entry,
        data,
        state.mode,
        state.highlightGaps,
        state.selectedId === id,
        isDimmed
      );
      if (state.isolatedGroupId !== null && !isDimmed) {
        entry.targetEmissiveIntensity = Math.max(
          entry.targetEmissiveIntensity + 0.12,
          0.32
        );
      }
      if (entry.currentOpacity === undefined) {
        entry.currentOpacity = 1.0;
      }
    }
    const ringColor = state.mode === 'recovery' ? COLOR_RECOVERY_RING : COLOR_VOLUME_RING;
    anatomy.pedestalGlowRing.material.color.lerp(ringColor, 0.4);
  }
  refreshAllTargets();

  // ---------------- SMOOTH DAMPED ORBIT + PINCH ZOOM ----------------
  const orbitTarget = new THREE.Vector3(0, 0.92, 0);
  const DEFAULT_YAW = 0.24; // Subtle heroic 3/4 showcase on first open
  const DEFAULT_PITCH = 0.11;
  const DEFAULT_DIST = 3.12;
  const MIN_DIST = 1.65;
  const MAX_DIST = 4.65;
  const MIN_PITCH = -0.32;
  const MAX_PITCH = 0.72;

  const cam = {
    yaw: DEFAULT_YAW,
    pitch: DEFAULT_PITCH,
    dist: DEFAULT_DIST,
    targetYaw: DEFAULT_YAW,
    targetPitch: DEFAULT_PITCH,
    targetDist: DEFAULT_DIST,
    velYaw: 0,
    velPitch: 0,
    isPresetAnimating: false,
  };

  function normalizeAngleDelta(from, to) {
    let d = (to - from) % (Math.PI * 2);
    if (d > Math.PI) d -= Math.PI * 2;
    if (d < -Math.PI) d += Math.PI * 2;
    return d;
  }

  function applyCamera() {
    const cosP = Math.cos(cam.pitch);
    const x = orbitTarget.x + cam.dist * cosP * Math.sin(cam.yaw);
    const y = orbitTarget.y + cam.dist * Math.sin(cam.pitch);
    const z = orbitTarget.z + cam.dist * cosP * Math.cos(cam.yaw);
    camera.position.set(x, y, z);
    camera.lookAt(orbitTarget);
  }
  applyCamera();

  // Pointer & touch gesture tracking
  const activePointers = new Map();
  let lastPinchDist = null;
  let pointerDownPos = null;
  let pointerMoved = 0;

  function onPointerDown(e) {
    canvas.setPointerCapture?.(e.pointerId);
    activePointers.set(e.pointerId, { x: e.clientX, y: e.clientY });
    cam.isPresetAnimating = false;

    if (activePointers.size === 1) {
      pointerDownPos = { x: e.clientX, y: e.clientY };
      pointerMoved = 0;
      cam.velYaw = 0;
      cam.velPitch = 0;
    } else if (activePointers.size === 2) {
      const pts = Array.from(activePointers.values());
      lastPinchDist = Math.hypot(pts[1].x - pts[0].x, pts[1].y - pts[0].y);
    }
  }

  function onPointerMove(e) {
    if (!activePointers.has(e.pointerId)) return;
    const prev = activePointers.get(e.pointerId);
    const dx = e.clientX - prev.x;
    const dy = e.clientY - prev.y;
    activePointers.set(e.pointerId, { x: e.clientX, y: e.clientY });

    if (activePointers.size === 1) {
      pointerMoved += Math.hypot(dx, dy);
      const sensitivity = 0.0082;
      const dYaw = -dx * sensitivity;
      const dPitch = dy * sensitivity * 0.72;
      cam.targetYaw += dYaw;
      cam.targetPitch = Math.max(MIN_PITCH, Math.min(MAX_PITCH, cam.targetPitch + dPitch));
      cam.velYaw = dYaw;
      cam.velPitch = dPitch;
    } else if (activePointers.size === 2) {
      pointerMoved = 999; // Never trigger tap during pinch
      const pts = Array.from(activePointers.values());
      const dist = Math.hypot(pts[1].x - pts[0].x, pts[1].y - pts[0].y);
      if (lastPinchDist !== null && lastPinchDist > 4) {
        const ratio = lastPinchDist / Math.max(4, dist);
        cam.targetDist = Math.max(MIN_DIST, Math.min(MAX_DIST, cam.targetDist * ratio));
      }
      lastPinchDist = dist;
    }
  }

  const raycaster = new THREE.Raycaster();
  const pointerNdc = new THREE.Vector2();

  function handleTap(clientX, clientY) {
    const rect = canvas.getBoundingClientRect();
    pointerNdc.x = ((clientX - rect.left) / rect.width) * 2 - 1;
    pointerNdc.y = -((clientY - rect.top) / rect.height) * 2 + 1;

    raycaster.setFromCamera(pointerNdc, camera);
    const pickTargets = state.isolatedGroupId
      ? anatomy.interactiveMeshes.filter(
          (m) => m.userData?.muscleGroupId === state.isolatedGroupId
        )
      : anatomy.interactiveMeshes;
    const hits = raycaster.intersectObjects(pickTargets, false);

    if (hits.length > 0) {
      const subMuscleId = hits[0].object.userData?.subMuscleId;
      if (subMuscleId) {
        state.selectedId = subMuscleId;
        refreshAllTargets();
        postToFlutter({
          type: 'selectMuscle',
          subMuscleId,
          muscleGroupId: SUB_MUSCLE_TO_GROUP[subMuscleId] ?? null,
        });
      }
    } else {
      state.selectedId = null;
      refreshAllTargets();
      postToFlutter({ type: 'clearSelection' });
    }
  }

  function onPointerUp(e) {
    const wasSingle = activePointers.size === 1;
    activePointers.delete(e.pointerId);
    if (activePointers.size < 2) {
      lastPinchDist = null;
    }
    if (wasSingle && pointerDownPos && pointerMoved < 8) {
      handleTap(e.clientX, e.clientY);
    }
    pointerDownPos = null;
  }

  function onWheel(e) {
    e.preventDefault();
    cam.isPresetAnimating = false;
    const zoomFactor = 1 + e.deltaY * 0.0011;
    cam.targetDist = Math.max(MIN_DIST, Math.min(MAX_DIST, cam.targetDist * zoomFactor));
  }

  canvas.addEventListener('pointerdown', onPointerDown);
  canvas.addEventListener('pointermove', onPointerMove);
  canvas.addEventListener('pointerup', onPointerUp);
  canvas.addEventListener('pointercancel', onPointerUp);
  canvas.addEventListener('wheel', onWheel, { passive: false });

  // ---------------- JS BRIDGE API (EXACT CONTRACT) ----------------
  function setPresetInternal(preset) {
    let nextYaw = DEFAULT_YAW;
    let nextPitch = DEFAULT_PITCH;
    let nextDist = DEFAULT_DIST;

    switch (String(preset || 'reset').toLowerCase()) {
      case 'front':
        nextYaw = 0;
        nextPitch = 0.08;
        nextDist = 3.05;
        break;
      case 'back':
        nextYaw = Math.PI;
        nextPitch = 0.09;
        nextDist = 3.05;
        break;
      case 'left':
        nextYaw = Math.PI / 2;
        nextPitch = 0.09;
        nextDist = 3.1;
        break;
      case 'right':
        nextYaw = -Math.PI / 2;
        nextPitch = 0.09;
        nextDist = 3.1;
        break;
      case 'threequarter':
        nextYaw = 0.42;
        nextPitch = 0.14;
        nextDist = 3.12;
        break;
      case 'reset':
      default:
        nextYaw = DEFAULT_YAW;
        nextPitch = DEFAULT_PITCH;
        nextDist = DEFAULT_DIST;
        break;
    }

    cam.targetYaw = cam.yaw + normalizeAngleDelta(cam.yaw, nextYaw);
    cam.targetPitch = nextPitch;
    cam.targetDist = nextDist;
    cam.velYaw = 0;
    cam.velPitch = 0;
    cam.isPresetAnimating = true;
  }

  window.updateHeatmap = function (jsonOrObj) {
    try {
      const payload = typeof jsonOrObj === 'string' ? JSON.parse(jsonOrObj) : jsonOrObj;
      if (!payload || typeof payload !== 'object') return;

      if (payload.mode === 'volume' || payload.mode === 'recovery') {
        state.mode = payload.mode;
      }
      if (typeof payload.highlightGaps === 'boolean') {
        state.highlightGaps = payload.highlightGaps;
      }
      if (Object.prototype.hasOwnProperty.call(payload, 'selectedId')) {
        state.selectedId = payload.selectedId || null;
      }
      if (payload.physiquePreset === 'male' || payload.physiquePreset === 'female') {
        state.physiquePreset = payload.physiquePreset;
        targetMorph = payload.physiquePreset === 'female' ? 1.0 : 0.0;
      }
      if (Object.prototype.hasOwnProperty.call(payload, 'isolatedGroupId')) {
        state.isolatedGroupId = payload.isolatedGroupId || null;
      }
      if (typeof payload.showBlindSpotMarkers === 'boolean') {
        state.showBlindSpotMarkers = payload.showBlindSpotMarkers;
      }
      if (payload.muscles && typeof payload.muscles === 'object') {
        state.muscles = payload.muscles;
      }
      refreshAllTargets();
    } catch (err) {
      postToFlutter({ type: 'error', message: 'updateHeatmap failed: ' + String(err) });
    }
  };

  window.setViewMode = function (mode) {
    if (mode === 'volume' || mode === 'recovery') {
      state.mode = mode;
      refreshAllTargets();
    }
  };

  window.setCameraPreset = function (preset) {
    setPresetInternal(preset);
  };

  window.setPhysiquePreset = function (preset) {
    if (preset === 'male' || preset === 'female') {
      state.physiquePreset = preset;
      targetMorph = preset === 'female' ? 1.0 : 0.0;
    }
  };

  window.setIsolatedGroup = function (muscleGroupIdOrNull) {
    state.isolatedGroupId =
      typeof muscleGroupIdOrNull === 'string' && muscleGroupIdOrNull.length > 0
        ? muscleGroupIdOrNull
        : null;
    refreshAllTargets();
  };

  window.setShowBlindSpotMarkers = function (show) {
    state.showBlindSpotMarkers = Boolean(show);
  };

  window.selectMuscle = function (subMuscleIdOrNull, autoRotate = true) {
    state.selectedId = subMuscleIdOrNull || null;
    refreshAllTargets();

    if (autoRotate && state.selectedId && SUB_MUSCLE_VIEW_YAW[state.selectedId] !== undefined) {
      const targetYaw = SUB_MUSCLE_VIEW_YAW[state.selectedId];
      // Only ease camera if the target muscle is substantially away from current facing
      const delta = Math.abs(normalizeAngleDelta(cam.yaw, targetYaw));
      if (delta > 0.72) {
        cam.targetYaw = cam.yaw + normalizeAngleDelta(cam.yaw, targetYaw);
        cam.isPresetAnimating = true;
      }
    }
  };

  // ---------------- RESIZE & CONTEXT LOSS ----------------
  function onResize() {
    const w = window.innerWidth;
    const h = Math.max(1, window.innerHeight);
    camera.aspect = w / h;
    camera.updateProjectionMatrix();
    renderer.setSize(w, h, false);
  }
  window.addEventListener('resize', onResize);

  canvas.addEventListener('webglcontextlost', (e) => {
    e.preventDefault();
    postToFlutter({ type: 'error', message: 'WebGL context lost' });
  });

  // ---------------- ANIMATION LOOP ----------------
  let lastTime = performance.now();
  let elapsed = 0;

  function renderFrame(now) {
    const dt = Math.min(0.05, Math.max(0.001, (now - lastTime) / 1000));
    lastTime = now;
    elapsed += dt;

    // Gentle inertia when finger lifted
    if (activePointers.size === 0 && !cam.isPresetAnimating) {
      const damping = Math.exp(-6.5 * dt);
      cam.velYaw *= damping;
      cam.velPitch *= damping;
      cam.targetYaw += cam.velYaw;
      cam.targetPitch = Math.max(MIN_PITCH, Math.min(MAX_PITCH, cam.targetPitch + cam.velPitch));
    }

    // Smooth camera lerp
    const camLerp = 1 - Math.exp(-(cam.isPresetAnimating ? 6.5 : 13.0) * dt);
    cam.yaw += (cam.targetYaw - cam.yaw) * camLerp;
    cam.pitch += (cam.targetPitch - cam.pitch) * camLerp;
    cam.dist += (cam.targetDist - cam.dist) * camLerp;

    if (
      cam.isPresetAnimating &&
      Math.abs(cam.targetYaw - cam.yaw) < 0.002 &&
      Math.abs(cam.targetPitch - cam.pitch) < 0.002 &&
      Math.abs(cam.targetDist - cam.dist) < 0.002
    ) {
      cam.isPresetAnimating = false;
    }

    applyCamera();

    // Smooth athletic silhouette morphing (male <-> female)
    if (Math.abs(targetMorph - currentMorph) > 0.001) {
      const morphLerp = 1 - Math.exp(-9.0 * dt);
      currentMorph += (targetMorph - currentMorph) * morphLerp;
      if (Math.abs(targetMorph - currentMorph) <= 0.001) {
        currentMorph = targetMorph;
      }
      anatomy.applyPhysiqueMorph(currentMorph);
    }

    // Smooth animated material color + emissive pulse + isolation dimming
    const matLerp = 1 - Math.exp(-7.5 * dt);
    const selectPulse = 0.5 + 0.5 * Math.sin(elapsed * 3.8);
    const gapPulse = 0.5 + 0.5 * Math.sin(elapsed * 2.9);

    for (const [id, entry] of Object.entries(anatomy.muscleMap)) {
      entry.currentColor.lerp(entry.targetColor, matLerp);
      entry.currentEmissive.lerp(entry.targetEmissive, matLerp);

      let targetIntensity = entry.targetEmissiveIntensity;
      if (!entry.isDimmed) {
        if (state.selectedId === id) {
          targetIntensity += selectPulse * 0.24;
        } else if (
          state.mode === 'volume' &&
          state.highlightGaps &&
          entry.status === 'zero'
        ) {
          targetIntensity = 0.08 + gapPulse * 0.28;
        }
      }

      entry.currentEmissiveIntensity +=
        (targetIntensity - entry.currentEmissiveIntensity) * matLerp;
      entry.currentRoughness += (entry.targetRoughness - entry.currentRoughness) * matLerp;
      const targetOp = entry.targetOpacity ?? 1.0;
      entry.currentOpacity =
        (entry.currentOpacity ?? 1.0) +
        (targetOp - (entry.currentOpacity ?? 1.0)) * matLerp;

      entry.material.color.copy(entry.currentColor);
      entry.material.emissive.copy(entry.currentEmissive);
      entry.material.emissiveIntensity = entry.currentEmissiveIntensity;
      entry.material.roughness = entry.currentRoughness;

      const isTrans = entry.currentOpacity < 0.99;
      if (entry.material.transparent !== isTrans) {
        entry.material.transparent = isTrans;
        entry.material.needsUpdate = true;
      }
      entry.material.opacity = entry.currentOpacity;
      entry.material.depthWrite = entry.currentOpacity > 0.5;
    }

    // Animate 3D floating blind-spot beacons over zero-set sub-muscles
    const beaconPhase = (elapsed * 1.15) % 1.0;
    const beaconRingScale = 0.8 + beaconPhase * 1.55;
    const beaconRingOpacity = (1.0 - beaconPhase) * 0.78;
    const beaconCoreOpacity = 0.7 + 0.3 * Math.sin(elapsed * 4.2);

    for (let i = 0; i < anatomy.allBeacons.length; i++) {
      const beacon = anatomy.allBeacons[i];
      const entry = anatomy.muscleMap[beacon.subMuscleId];
      const matchesIso =
        state.isolatedGroupId === null ||
        beacon.muscleGroupId === state.isolatedGroupId;
      const visible =
        state.showBlindSpotMarkers &&
        state.mode === 'volume' &&
        entry?.status === 'zero' &&
        matchesIso;

      beacon.node.visible = visible;
      if (visible) {
        beacon.ring.quaternion.copy(camera.quaternion);
        beacon.ring.scale.setScalar(beaconRingScale);
        beacon.ringMat.opacity = beaconRingOpacity;
        beacon.coreMat.opacity = beaconCoreOpacity;
      }
    }

    // Subtle pedestal glow ring pulse
    const targetRing = state.mode === 'recovery' ? COLOR_RECOVERY_RING : COLOR_VOLUME_RING;
    anatomy.pedestalGlowRing.material.color.lerp(targetRing, matLerp);
    anatomy.pedestalGlowRing.material.opacity = 0.20 + Math.sin(elapsed * 1.4) * 0.06;

    renderer.render(scene, camera);
  }

  renderer.setAnimationLoop(renderFrame);

  // Signal Flutter host that the 3D WebGL scene is live and ready for data
  postToFlutter({ type: 'ready' });
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', init);
} else {
  init();
}
