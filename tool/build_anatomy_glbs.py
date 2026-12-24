#!/usr/bin/env python3
"""
Converts human-muscle-rig.lite.glb (male & female) into clean static GLBs with
29 named child mesh nodes: the 28 canonical STRIVE AnatomyIds sub-muscles plus
'base_anatomy' (head, hands, feet, bones, tendons, non-tracked areas).

Each sub-muscle has its own PhysicallyBasedMaterial referencing a shared 1x8
grayscale baked-AO gradient texture (from human-muscle-rig's vertical V shading
channel) so runtime baseColorFactor tinting preserves all anatomical creases!
"""
import json, struct, math, zlib, os, sys

SCRATCH = "/home/anish/.t3/userdata/providers/antigravity/ac0a3dfd6dddb20962cecff6ee5fe65e19d3923be20e52c5ab52ff877f7e4c32/antigravity-acp/brain/95c93977-706f-438e-89ee-3179cfd5461d/scratch"

ALL_28_SUBMUSCLES = [
    "front_delt", "side_delt", "rear_delt",
    "upper_chest", "mid_chest", "lower_chest",
    "lats", "upper_traps", "mid_back", "lower_back",
    "biceps_long", "biceps_short", "brachialis",
    "triceps_long", "triceps_lat_med",
    "forearm_flexors", "forearm_extensors",
    "rectus_abdominis", "obliques",
    "glute_max", "glute_med",
    "rectus_femoris", "vastus_lateralis", "vastus_medialis",
    "hamstrings_outer", "hamstrings_inner",
    "gastrocnemius", "soleus",
]

BASE_TO_SUBMUSCLE = {
    "deltoid_anterior": "front_delt",
    "deltoid_lateral": "side_delt",
    "deltoid_posterior": "rear_delt",
    "infraspinatus": "rear_delt",
    "teres_minor": "rear_delt",

    "pectoralis_major_clavicular": "upper_chest",
    "pectoralis_major_sternocostal": "mid_chest",
    "pectoralis_major_abdominal": "lower_chest",
    "pectoralis_minor": "mid_chest",

    "latissimus_dorsi": "lats",
    "teres_major": "lats",
    "trapezius_upper": "upper_traps",
    "levator_scapulae": "upper_traps",
    "trapezius_middle": "mid_back",
    "trapezius_lower": "mid_back",
    "rhomboids": "mid_back",
    "erector_spinae": "lower_back",
    "deep_spinal_muscles": "lower_back",
    "serratus_posterior_inferior": "lower_back",
    "thoracolumbar_fascia": "lower_back",

    "biceps_brachii_long": "biceps_long",
    "biceps_brachii_short": "biceps_short",
    "coracobrachialis": "biceps_short",
    "brachialis": "brachialis",

    "triceps_long": "triceps_long",
    "triceps_lateral": "triceps_lat_med",
    "triceps_medial": "triceps_lat_med",
    "anconeus": "triceps_lat_med",

    "rectus_abdominis": "rectus_abdominis",
    "linea_alba": "rectus_abdominis",
    "external_oblique": "obliques",
    "internal_oblique": "obliques",
    "serratus_anterior": "obliques",

    "gluteus_maximus": "glute_max",
    "gluteus_medius": "glute_med",
    "gluteus_minimus": "glute_med",
    "tensor_fasciae_latae": "glute_med",

    "rectus_femoris": "rectus_femoris",
    "vastus_lateralis": "vastus_lateralis",
    "vastus_medialis": "vastus_medialis",
    "vastus_intermedius": "rectus_femoris",

    "biceps_femoris_long": "hamstrings_outer",
    "biceps_femoris_short": "hamstrings_outer",
    "semitendinosus": "hamstrings_inner",
    "semimembranosus": "hamstrings_inner",

    "gastrocnemius_medial": "gastrocnemius",
    "gastrocnemius_lateral": "gastrocnemius",
    "soleus": "soleus",
    "popliteus": "soleus",
    "flexor_digitorum_longus": "soleus",
    "flexor_hallucis_longus": "soleus",
}

GROUP_TO_SUBMUSCLE = {
    "forearm_flexors": "forearm_flexors",
    "forearm_extensors": "forearm_extensors",
}

def strip_side(sid):
    return sid[:-2] if sid.endswith(("_r", "_l")) else sid

def make_ao_png(rows=8, shade_min=0.45):
    raw = bytearray()
    for y in range(rows):
        t = y / (rows - 1)
        val = int(round((shade_min + (1.0 - shade_min) * t) * 255))
        raw.append(0)
        raw.extend([val, val, val, 255])
    def chunk(ctype, data):
        c = ctype + data
        return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c) & 0xffffffff)
    ihdr = struct.pack(">IIBBBBB", 1, rows, 8, 6, 0, 0, 0)
    idat = zlib.compress(bytes(raw), 9)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", idat) + chunk(b"IEND", b"")

def read_accessor(gltf, bin_data, acc_idx):
    acc = gltf["accessors"][acc_idx]
    bv = gltf["bufferViews"][acc["bufferView"]]
    off = bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
    ct = acc["componentType"]
    fmt = {5121: "B", 5123: "H", 5125: "I", 5126: "f"}[ct]
    ncomp = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[acc["type"]]
    return struct.unpack_from(f"<{acc['count']*ncomp}{fmt}", bin_data, off)

def convert_variant(meta_path, src_glb_path, out_glb_path):
    meta = json.load(open(meta_path))
    cell_to_sub = {}
    for s in meta["structures"]:
        base = strip_side(s["id"])
        sub = BASE_TO_SUBMUSCLE.get(base) or GROUP_TO_SUBMUSCLE.get(s["group"])
        cell_to_sub[s["cell"]] = sub or "base_anatomy"
    for p in meta.get("patches", []):
        cov = strip_side(p["covering"])
        sub = BASE_TO_SUBMUSCLE.get(cov)
        if not sub:
            for deep_id in p.get("deep", []):
                sub = BASE_TO_SUBMUSCLE.get(strip_side(deep_id))
                if sub:
                    break
        cell_to_sub[p["cell"]] = sub or "base_anatomy"

    with open(src_glb_path, "rb") as f:
        magic, ver, length = struct.unpack("<4sII", f.read(12))
        jlen, jtype = struct.unpack("<I4s", f.read(8))
        gltf = json.loads(f.read(jlen))
        blen, btype = struct.unpack("<I4s", f.read(8))
        bin_data = f.read(blen)

    prim = gltf["meshes"][0]["primitives"][0]
    pos_flat = read_accessor(gltf, bin_data, prim["attributes"]["POSITION"])
    norm_flat = read_accessor(gltf, bin_data, prim["attributes"]["NORMAL"])
    uv_flat = read_accessor(gltf, bin_data, prim["attributes"]["TEXCOORD_0"])
    indices = read_accessor(gltf, bin_data, prim["indices"])

    # Compute centering offset so figure sits cleanly around (0, 0, 0)
    nverts = len(pos_flat) // 3
    xs = [pos_flat[i*3] for i in range(nverts)]
    ys = [pos_flat[i*3+1] for i in range(nverts)]
    zs = [pos_flat[i*3+2] for i in range(nverts)]
    cx = (min(xs) + max(xs)) * 0.5
    cy = (min(ys) + max(ys)) * 0.5
    cz = (min(zs) + max(zs)) * 0.5

    # Partition triangles into 29 buckets
    buckets = {k: [] for k in ALL_28_SUBMUSCLES + ["base_anatomy"]}
    for t in range(0, len(indices), 3):
        v0, v1, v2 = indices[t], indices[t+1], indices[t+2]
        cell = int(math.floor(uv_flat[v0*2] * 512.0))
        sub = cell_to_sub.get(cell, "base_anatomy")
        buckets[sub].append((v0, v1, v2))

    out_bin = bytearray()
    def append_bytes(b, align=4):
        while len(out_bin) % align != 0:
            out_bin.append(0)
        off = len(out_bin)
        out_bin.extend(b)
        return off, len(b)

    # Embed 1x8 AO texture PNG
    ao_png = make_ao_png(rows=8, shade_min=0.45)
    img_off, img_len = append_bytes(ao_png)

    buffer_views = [
        {"buffer": 0, "byteOffset": img_off, "byteLength": img_len}
    ]
    accessors = []
    materials = []
    meshes = []
    nodes = []
    child_indices = []

    ordered_keys = ALL_28_SUBMUSCLES + ["base_anatomy"]
    for key in ordered_keys:
        tris = buckets[key]
        assert len(tris) > 0, f"Empty bucket: {key}"
        vmap = {}
        new_pos = []
        new_norm = []
        new_uv = []
        new_idx = []
        min_p = [1e9, 1e9, 1e9]
        max_p = [-1e9, -1e9, -1e9]

        for tri in tris:
            for vi in tri:
                ni = vmap.get(vi)
                if ni is None:
                    ni = len(vmap)
                    vmap[vi] = ni
                    px = pos_flat[vi*3] - cx
                    py = pos_flat[vi*3+1] - cy
                    pz = pos_flat[vi*3+2] - cz
                    new_pos.extend((px, py, pz))
                    if px < min_p[0]: min_p[0] = px
                    if py < min_p[1]: min_p[1] = py
                    if pz < min_p[2]: min_p[2] = pz
                    if px > max_p[0]: max_p[0] = px
                    if py > max_p[1]: max_p[1] = py
                    if pz > max_p[2]: max_p[2] = pz
                    new_norm.extend((norm_flat[vi*3], norm_flat[vi*3+1], norm_flat[vi*3+2]))
                    # Remap u -> 0.5, preserve baked vertical AO v!
                    v_ao = max(0.0, min(1.0, uv_flat[vi*2+1]))
                    new_uv.extend((0.5, v_ao))
                new_idx.append(ni)

        vcount = len(vmap)
        use_u32 = vcount > 65535
        idx_fmt = "I" if use_u32 else "H"
        idx_ctype = 5125 if use_u32 else 5123

        pos_bytes = struct.pack(f"<{len(new_pos)}f", *new_pos)
        norm_bytes = struct.pack(f"<{len(new_norm)}f", *new_norm)
        uv_bytes = struct.pack(f"<{len(new_uv)}f", *new_uv)
        idx_bytes = struct.pack(f"<{len(new_idx)}{idx_fmt}", *new_idx)

        p_off, p_len = append_bytes(pos_bytes)
        n_off, n_len = append_bytes(norm_bytes)
        u_off, u_len = append_bytes(uv_bytes)
        i_off, i_len = append_bytes(idx_bytes)

        p_bv = len(buffer_views); buffer_views.append({"buffer": 0, "byteOffset": p_off, "byteLength": p_len, "target": 34962})
        n_bv = len(buffer_views); buffer_views.append({"buffer": 0, "byteOffset": n_off, "byteLength": n_len, "target": 34962})
        u_bv = len(buffer_views); buffer_views.append({"buffer": 0, "byteOffset": u_off, "byteLength": u_len, "target": 34962})
        i_bv = len(buffer_views); buffer_views.append({"buffer": 0, "byteOffset": i_off, "byteLength": i_len, "target": 34963})

        p_acc = len(accessors); accessors.append({"bufferView": p_bv, "componentType": 5126, "count": vcount, "type": "VEC3", "min": min_p, "max": max_p})
        n_acc = len(accessors); accessors.append({"bufferView": n_bv, "componentType": 5126, "count": vcount, "type": "VEC3"})
        u_acc = len(accessors); accessors.append({"bufferView": u_bv, "componentType": 5126, "count": vcount, "type": "VEC2"})
        i_acc = len(accessors); accessors.append({"bufferView": i_bv, "componentType": idx_ctype, "count": len(new_idx), "type": "SCALAR"})

        is_base = (key == "base_anatomy")
        # Linear base colors matching dark studio clay (#2B303A for base, #3A3F4B for neutral muscles)
        base_rgba = [0.024, 0.029, 0.042, 1.0] if is_base else [0.044, 0.050, 0.068, 1.0]
        mat_idx = len(materials)
        materials.append({
            "name": key,
            "pbrMetallicRoughness": {
                "baseColorTexture": {"index": 0},
                "baseColorFactor": base_rgba,
                "metallicFactor": 0.04,
                "roughnessFactor": 0.70 if is_base else 0.62,
            },
            "doubleSided": True,
        })

        mesh_idx = len(meshes)
        meshes.append({
            "name": key,
            "primitives": [{
                "attributes": {"POSITION": p_acc, "NORMAL": n_acc, "TEXCOORD_0": u_acc},
                "indices": i_acc,
                "material": mat_idx,
            }]
        })

        node_idx = len(nodes)
        nodes.append({"name": key, "mesh": mesh_idx})
        child_indices.append(node_idx)

    root_idx = len(nodes)
    nodes.append({"name": "anatomy_root", "children": child_indices})

    while len(out_bin) % 4 != 0:
        out_bin.append(0)

    out_gltf = {
        "asset": {
            "version": "2.0",
            "generator": "STRIVE Anatomy Builder (adapted from human-muscle-rig / BodyParts3D, CC BY 4.0)",
            "copyright": meta.get("attribution", ""),
        },
        "scene": 0,
        "scenes": [{"name": "AnatomyScene", "nodes": [root_idx]}],
        "nodes": nodes,
        "meshes": meshes,
        "materials": materials,
        "textures": [{"sampler": 0, "source": 0}],
        "samplers": [{"magFilter": 9729, "minFilter": 9729, "wrapS": 33071, "wrapT": 33071}],
        "images": [{"name": "ao_gradient", "bufferView": 0, "mimeType": "image/png"}],
        "accessors": accessors,
        "bufferViews": buffer_views,
        "buffers": [{"byteLength": len(out_bin)}],
    }

    json_bytes = json.dumps(out_gltf, separators=(",", ":")).encode("utf-8")
    while len(json_bytes) % 4 != 0:
        json_bytes += b" "

    total_len = 12 + 8 + len(json_bytes) + 8 + len(out_bin)
    with open(out_glb_path, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, total_len))
        f.write(struct.pack("<I4s", len(json_bytes), b"JSON"))
        f.write(json_bytes)
        f.write(struct.pack("<I4s", len(out_bin), b"BIN\x00"))
        f.write(out_bin)

    print(f"Wrote {out_glb_path}: {total_len/1024:.1f} KB ({len(meshes)} meshes, centered by ({cx:.3f}, {cy:.3f}, {cz:.3f}))")

os.makedirs(f"{SCRATCH}/out_glb", exist_ok=True)
convert_variant(
    f"{SCRATCH}/rig/human-muscle-rig-male-1.1.1/human-muscle-rig.json",
    f"{SCRATCH}/rig/human-muscle-rig-male-1.1.1/human-muscle-rig.lite.glb",
    f"{SCRATCH}/out_glb/human_male.glb",
)
convert_variant(
    f"{SCRATCH}/rig/human-muscle-rig-female-1.1.1/human-muscle-rig.female.json",
    f"{SCRATCH}/rig/human-muscle-rig-female-1.1.1/human-muscle-rig.female.lite.glb",
    f"{SCRATCH}/out_glb/human_female.glb",
)
