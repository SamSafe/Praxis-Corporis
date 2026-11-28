"""Pull parts that show through a body's skin back just under it (display correction).

Some parts poke through the skin: CT-traced supplements, the HRA v1.3 breast models on
the female body, and a few BodyParts3D muscles, cartilages and veins. This tool bends
the space just under the skin where something pokes out, so every such vertex ends at
least MARGIN inside the skin. Under each poke, depth below the skin is compressed
smoothly and monotonically (deeper points move less, nothing below the band moves, and
layers keep their order), and the bend fades out sideways. The same bend applies to
every part except the skin and parts meant to be on the surface (hair, outer ears,
eyes, lips), so parts that touched before stay touching rather than crossing.

The GLB is rewritten in place: only POSITION values (with their accessor bounds) and
the NORMAL/TANGENT of moved vertices change, so node indices, catalogue IDs and buffer
layout stay the same. A JSON report lists every moved part with its largest shift.

Requires numpy, scipy and trimesh (the tracing venv: build/parotid-work/venv).
usage: skin_conform.py BODY.glb --skin NODE --report OUT.json [--exclude REGEX]
"""

from __future__ import annotations

import argparse
import hashlib
import json
import pathlib
import re
import struct

import numpy as np
import trimesh
from scipy import ndimage
from scipy.spatial import cKDTree

MARGIN = 0.001          # vertices end at least this far inside the skin (m)
POKE = 0.00005          # a vertex counts as poking out beyond this (m)
SIDE_RADIUS = 0.015     # sideways fade of the bend around a poke, plus SIDE_GROWTH x its size
SIDE_GROWTH = 3.0
DEPTH_MIN = 0.003       # the compressed band reaches max(DEPTH_MIN, DEPTH_GROWTH x poke) deep
DEPTH_GROWTH = 2.0
ROUNDS = 6
VOXEL = 0.002          # grid for the inside test away from a closed skin (m)
COMPONENTS = {5126: ("<f4", 4), 5125: ("<u4", 4), 5123: ("<u2", 2), 5121: ("u1", 1)}
WIDTH = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}


class Glb:
    def __init__(self, path: pathlib.Path):
        data = path.read_bytes()
        magic, version, length = struct.unpack_from("<4sII", data)
        if magic != b"glTF" or version != 2 or length != len(data):
            raise ValueError(f"{path}: not a GLB 2.0 file")
        size, kind = struct.unpack_from("<II", data, 12)
        if kind != 0x4E4F534A:
            raise ValueError(f"{path}: JSON must be the first chunk")
        self.doc = json.loads(data[20:20 + size])
        offset = 20 + size
        bin_size, bin_kind = struct.unpack_from("<II", data, offset)
        if bin_kind != 0x004E4942 or len(self.doc.get("buffers", [])) != 1 or "uri" in self.doc["buffers"][0]:
            raise ValueError(f"{path}: expected one embedded binary buffer")
        self.bin = bytearray(data[offset + 8:offset + 8 + bin_size])

    def array(self, index: int) -> np.ndarray:
        """A view of an accessor's values; writing to it changes the binary chunk."""
        accessor = self.doc["accessors"][index]
        if "sparse" in accessor or accessor.get("normalized"):
            raise ValueError("Sparse or normalized accessors are unsupported")
        dtype, size = COMPONENTS[accessor["componentType"]]
        width = WIDTH[accessor["type"]]
        view = self.doc["bufferViews"][accessor["bufferView"]]
        stride = view.get("byteStride", size * width)
        start = view.get("byteOffset", 0) + accessor.get("byteOffset", 0)
        return np.ndarray((accessor["count"], width), dtype=dtype, buffer=self.bin, offset=start,
                          strides=(stride, size))

    def write(self, path: pathlib.Path) -> bytes:
        payload = json.dumps(self.doc, separators=(",", ":")).encode()
        payload += b" " * (-len(payload) % 4)
        binary = bytes(self.bin) + b"\0" * (-len(self.bin) % 4)
        glb = (struct.pack("<4sII", b"glTF", 2, 28 + len(payload) + len(binary))
               + struct.pack("<II", len(payload), 0x4E4F534A) + payload
               + struct.pack("<II", len(binary), 0x004E4942) + binary)
        path.write_bytes(glb)
        return glb


class Part:
    """One mesh node: its triangle primitives, positions as float64, and the views to write."""

    def __init__(self, glb: Glb, node_index: int):
        node = glb.doc["nodes"][node_index]
        self.node = node_index
        self.name = node.get("name", "")
        self.label = node.get("extras", {}).get("label", "")
        self.primitives = []
        for primitive in glb.doc["meshes"][node["mesh"]]["primitives"]:
            if primitive.get("mode", 4) != 4:
                raise ValueError(f"{self.name}: only triangle meshes are supported")
            positions = glb.array(primitive["attributes"]["POSITION"])
            if "indices" in primitive:
                faces = glb.array(primitive["indices"]).reshape(-1, 3).astype(np.int64)
            else:
                faces = np.arange(len(positions)).reshape(-1, 3)
            extra = {name: glb.array(primitive["attributes"][name])
                     for name in ("NORMAL", "TANGENT") if name in primitive["attributes"]}
            self.primitives.append((primitive["attributes"]["POSITION"], positions, faces, extra))
        self.vertices = np.concatenate([p[1] for p in self.primitives]).astype(np.float64)
        self.original = self.vertices.copy()


def skin_surface(glb: Glb, node_index: int):
    """The skin's outer surface, whether it is closed, and its full surface (for ray checks)."""
    part = Part(glb, node_index)
    offset, faces = 0, []
    for _, positions, primitive_faces, _ in part.primitives:
        faces.append(primitive_faces + offset)
        offset += len(positions)
    full = trimesh.Trimesh(part.vertices, np.concatenate(faces), process=False)
    if full.is_watertight:
        return full, True, full
    # An open shell (BodyParts3D): its outer surface is the piece enclosing the most volume.
    outer = max(full.split(only_watertight=False), key=lambda piece: abs(piece.volume))
    return outer, False, full


class Skin:
    def __init__(self, glb: Glb, node_index: int):
        self.mesh, self.closed, self.full = skin_surface(glb, node_index)
        self.query = trimesh.proximity.ProximityQuery(self.mesh)
        # Orient: a point far outside the body must read as outside.
        far = self.mesh.bounds[1] + (self.mesh.bounds[1] - self.mesh.bounds[0])
        c, _, tri = self.query.on_surface([far])
        self.sign = 1.0 if np.dot(far - c[0], self.mesh.face_normals[tri[0]]) > 0 else -1.0
        self.vertex_normals = self.mesh.vertex_normals * self.sign
        # Angle-weighted pseudonormals of faces, edges and vertices: the side of the nearest
        # feature's pseudonormal is the exact inside/outside test for a closed surface.
        normals = self.mesh.face_normals * self.sign
        self.face_pseudo = normals
        self.edge_pseudo = np.zeros((len(self.mesh.edges_unique), 3))
        self.vertex_pseudo = np.zeros((len(self.mesh.vertices), 3))
        for k in range(3):
            np.add.at(self.edge_pseudo, self.mesh.faces_unique_edges[:, k], normals)
            np.add.at(self.vertex_pseudo, self.mesh.faces[:, k], normals * self.mesh.face_angles[:, k:k + 1])
        if self.closed:
            self.voxelize()
        else:
            # Edges with one face rim the openings (eyes, nose, mouth, ear canals).
            rim = np.bincount(self.mesh.faces_unique_edges.ravel(), minlength=len(self.mesh.edges_unique)) == 1
            self.rim_edge = rim
            self.rim_vertex = np.zeros(len(self.mesh.vertices), dtype=bool)
            self.rim_vertex[self.mesh.edges_unique[rim].ravel()] = True
        samples, faces = trimesh.sample.sample_surface(self.mesh, max(200000, int(self.mesh.area / 4e-6)), seed=0)
        self.samples = np.concatenate([samples, self.mesh.vertices])
        self.sample_normals = np.concatenate([self.mesh.face_normals[faces] * self.sign, self.vertex_normals])
        self.tree = cKDTree(self.samples)

    def voxelize(self) -> None:
        """Inside/outside on a VOXEL grid by flood fill from the grid border, for points away
        from the skin, where a crossing fold (as at the lips) can fool the nearest-point test."""
        pitch = VOXEL
        self.origin = self.mesh.bounds[0] - 3 * pitch
        shape = np.ceil((self.mesh.bounds[1] + 3 * pitch - self.origin) / pitch).astype(int) + 1
        wall = np.zeros(shape, dtype=bool)
        triangles = self.mesh.triangles
        edges = np.linalg.norm(triangles - np.roll(triangles, 1, axis=1), axis=2).max(1)
        steps = np.maximum(1, np.ceil(edges / (pitch / 2))).astype(int)
        for n in np.unique(steps):
            i, j = np.meshgrid(np.arange(n + 1), np.arange(n + 1), indexing="ij")
            keep = i + j <= n
            weights = np.stack([i[keep], j[keep], n - i[keep] - j[keep]], 1) / n
            for chunk in np.array_split(np.nonzero(steps == n)[0], max(1, len(weights) * int((steps == n).sum()) // 2000000)):
                points = np.einsum("kc,tcd->tkd", weights, triangles[chunk]).reshape(-1, 3)
                cells = np.floor((points - self.origin) / pitch).astype(int)
                wall[cells[:, 0], cells[:, 1], cells[:, 2]] = True
        wall = ndimage.binary_dilation(wall)
        labels, _ = ndimage.label(~wall)
        border = np.unique(np.concatenate([labels[0].ravel(), labels[-1].ravel(), labels[:, 0].ravel(),
                                           labels[:, -1].ravel(), labels[:, :, 0].ravel(), labels[:, :, -1].ravel()]))
        self.outside_cells = np.isin(labels, border[border > 0])

    def far_outside(self, points: np.ndarray) -> np.ndarray:
        cells = np.floor((points - self.origin) / VOXEL).astype(int)
        cells = np.clip(cells, 0, np.array(self.outside_cells.shape) - 1)
        return self.outside_cells[cells[:, 0], cells[:, 1], cells[:, 2]]

    def rough(self, points: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        """Distance to the nearest surface sample, and its side (positive outside)."""
        d, i = self.tree.query(points, workers=-1)
        return d, np.einsum("ij,ij->i", points - self.samples[i], self.sample_normals[i])

    def exact(self, points: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        """Signed distance (positive outside) and outward skin direction at the nearest point."""
        signed = np.empty(len(points))
        normals = np.empty((len(points), 3))
        for start in range(0, len(points), 2000):
            p = points[start:start + 2000]
            c, d, tri = self.query.on_surface(p)
            bary = trimesh.triangles.points_to_barycentric(self.mesh.triangles[tri], c)
            zero = bary < 1e-7
            pseudo = self.face_pseudo[tri].copy()
            edge = zero.sum(1) == 1          # nearest point on an edge: the one opposite the zero corner
            local = (np.argmax(zero[edge], 1) + 1) % 3
            pseudo[edge] = self.edge_pseudo[self.mesh.faces_unique_edges[tri[edge], local]]
            corner = zero.sum(1) == 2        # nearest point at a vertex
            pseudo[corner] = self.vertex_pseudo[self.mesh.faces[tri[corner], np.argmin(zero[corner], 1)]]
            side = np.einsum("ij,ij->i", p - c, pseudo)
            s = np.where(side > 0, d, -d)
            if self.closed:
                far = d > 3 * VOXEL
                s[far] = np.where(self.far_outside(p[far]), d[far], -d[far])
            n = np.einsum("ij,ijk->ik", bary, self.vertex_normals[self.mesh.faces[tri]])
            n /= np.maximum(np.linalg.norm(n, axis=1), 1e-12)[:, None]
            if not self.closed:
                # A point whose nearest skin is an opening's rim lies in the opening (the eye
                # behind the lids, say): it counts as inside and is never bent.
                opening = np.zeros(len(p), dtype=bool)
                opening[np.nonzero(edge)[0]] = self.rim_edge[self.mesh.faces_unique_edges[tri[edge], local]]
                opening[np.nonzero(corner)[0]] = self.rim_vertex[self.mesh.faces[tri[corner], np.argmin(zero[corner], 1)]]
                s[opening] = -d[opening]
                n[opening] = 0.0
            outside = np.nonzero(s > 0)[0]
            if len(outside) and not self.closed:
                # Elsewhere, cast a ray away from the nearest skin point. If it first meets the
                # outer surface leaving the body, the point was inside (as where the skin folds
                # in the armpit); entering another body part (the other leg) or meeting nothing,
                # it was outside. If it meets no outer surface but crosses the shell, it left
                # through an opening from inside.
                rays = p[outside] - c[outside]
                rays /= np.maximum(np.linalg.norm(rays, axis=1), 1e-12)[:, None]
                origin = p[outside] + rays * 0.0005
                hit_tri, hit_ray = self.mesh.ray.intersects_id(origin, rays, multiple_hits=False)
                leaving = np.zeros(len(outside), dtype=bool)
                met = np.zeros(len(outside), dtype=bool)
                met[hit_ray] = True
                leaving[hit_ray] = np.einsum("ij,ij->i", rays[hit_ray], self.face_pseudo[hit_tri]) > 0
                through_opening = ~met & self.full.ray.intersects_any(origin, rays)
                s[outside[leaving | through_opening]] *= -1
            normals[start:start + 2000] = n
            signed[start:start + 2000] = s
        return signed, normals


def poking(skin: Skin, points: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Indices of points outside the skin by more than POKE, and by how much."""
    d, side = skin.rough(points)
    # Exact check wherever the rough test could be wrong: near the skin or on its outer side.
    near = np.nonzero((side > -0.01) | (d < 0.01))[0]
    if not len(near):
        return near, np.empty(0)
    signed, _ = skin.exact(points[near])
    hit = signed > POKE
    return near[hit], signed[hit]


def bend(skin: Skin, points: np.ndarray, source_index: np.ndarray, overshoot: np.ndarray, margin: float) -> np.ndarray:
    """Displacements that bring every poking point at least `margin` inside, fading out around them."""
    sources = points[source_index]
    need = overshoot + margin
    reach = np.zeros(len(points))
    # How far each point must give way: the largest need of any poke around it, fading
    # smoothly to zero at that poke's sideways radius. Pokes are grouped by size (doubling
    # classes) and thinned to the largest one per grid cell, the cell a tenth of the class's
    # radius, which keeps the field's shape while bounding the work.
    size_class = np.floor(np.log2(need / MARGIN)).astype(int)
    for level in np.unique(size_class):
        members = np.nonzero(size_class == level)[0]
        limit = SIDE_RADIUS + SIDE_GROWTH * need[members].max()
        cells = np.floor(sources[members] / (limit / 10)).astype(np.int64)
        order = np.lexsort((-need[members], *cells.T[::-1]))
        _, first = np.unique(cells[order], axis=0, return_index=True)
        keep = members[order[first]]
        tree = cKDTree(sources[keep])
        index = np.nonzero(tree.query(points, distance_upper_bound=limit, workers=-1)[0] < np.inf)[0]
        if not len(index):
            continue
        pairs = cKDTree(points[index]).sparse_distance_matrix(tree, limit, output_type="coo_matrix")
        weight = np.zeros(len(index))
        t = np.clip(pairs.data / (SIDE_RADIUS + SIDE_GROWTH * need[keep][pairs.col]), 0, 1)
        np.maximum.at(weight, pairs.row, need[keep][pairs.col] * (1 - t * t * (3 - 2 * t)))
        # A point exactly on a kept poke is its own neighbour at distance 0, which the sparse matrix omits.
        own = tree.query(points[index], workers=-1)
        at = own[0] == 0
        weight[at] = np.maximum(weight[at], need[keep][own[1][at]])
        reach[index] = np.maximum(reach[index], weight)
    # Every poke must reach at least its own need, including the thinned ones.
    reach[source_index] = np.maximum(reach[source_index], need)
    move = np.zeros_like(points)
    index = np.nonzero(reach > 0)[0]
    reach = reach[index]
    signed, normals = skin.exact(points[index])
    depth = signed + margin          # how far a point is from where it must end (positive: must move)
    band = np.maximum(DEPTH_MIN, DEPTH_GROWTH * reach)
    inside_band = depth > -band
    # Map depth in [-band, reach] onto [-band, 0]: monotone, so layers keep their order.
    shift = np.where(inside_band, (depth + band) * reach / (band + reach), 0.0)
    move[index] = -shift[:, None] * normals
    return move


def rotate(vectors: np.ndarray, before: np.ndarray, after: np.ndarray) -> np.ndarray:
    """Rotate each vector by the rotation taking `before` onto `after` (unit vectors)."""
    axis = np.cross(before, after)
    sin = np.linalg.norm(axis, axis=1)
    cos = np.einsum("ij,ij->i", before, after)
    k = axis / np.maximum(sin, 1e-12)[:, None]
    v = vectors
    turned = (v * cos[:, None] + np.cross(k, v) * sin[:, None]
              + k * np.einsum("ij,ij->i", k, v)[:, None] * (1 - cos)[:, None])
    return np.where((sin > 1e-9)[:, None], turned, v)


def vertex_normals(vertices: np.ndarray, faces: np.ndarray) -> np.ndarray:
    tri = vertices[faces]
    face = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
    normals = np.zeros_like(vertices)
    for corner in range(3):
        np.add.at(normals, faces[:, corner], face)
    return normals / np.maximum(np.linalg.norm(normals, axis=1), 1e-20)[:, None]


def store(glb: Glb, part: Part) -> None:
    offset = 0
    for accessor_index, positions, faces, extra in part.primitives:
        new = part.vertices[offset:offset + len(positions)]
        old = part.original[offset:offset + len(positions)]
        offset += len(positions)
        moved = np.linalg.norm(new - old, axis=1) > 0
        if not moved.any():
            continue
        positions[:] = new.astype(np.float32)
        accessor = glb.doc["accessors"][accessor_index]
        values = positions.astype(np.float64)
        accessor["min"] = [float(x) for x in values.min(0).astype(np.float32)]
        accessor["max"] = [float(x) for x in values.max(0).astype(np.float32)]
        before, after = vertex_normals(old, faces)[moved], vertex_normals(new, faces)[moved]
        for name, values in extra.items():
            data = values[moved].astype(np.float64)
            data[:, :3] = rotate(data[:, :3], before, after)
            values[moved] = data.astype(values.dtype)


def conform(path: pathlib.Path, skin_name: str, report_path: pathlib.Path, exclude: str | None) -> None:
    glb = Glb(path)
    if "skin_conform" in glb.doc.get("extras", {}):
        raise ValueError(f"{path}: already conformed to its skin")
    if any(key in node for node in glb.doc["nodes"] for key in ("matrix", "translation", "rotation", "scale")):
        raise ValueError("Node transforms are unsupported: every node must sit in world coordinates")
    skin_index = next(i for i, node in enumerate(glb.doc["nodes"]) if node.get("name") == skin_name)
    skin = Skin(glb, skin_index)
    pattern = re.compile(exclude, re.I) if exclude else None
    parts, excluded = [], []
    for i, node in enumerate(glb.doc["nodes"]):
        if "mesh" not in node or i == skin_index:
            continue
        part = Part(glb, i)
        (excluded if pattern and (pattern.search(part.label) or pattern.search(part.name)) else parts).append(part)
    points = np.concatenate([part.vertices for part in parts])
    owner = np.concatenate([np.full(len(part.vertices), k) for k, part in enumerate(parts)])
    start = np.cumsum([0] + [len(part.vertices) for part in parts])
    print(f"skin {skin_name}: {'closed' if skin.closed else 'open shell, outer surface'}; "
          f"{len(parts)} parts, {len(points):,} vertices; {len(excluded)} surface parts left as they are", flush=True)

    before = {}
    # The skin never moves, so after the first round only vertices that moved can poke out.
    check = np.arange(len(points))
    for rounds in range(1, ROUNDS + 1):
        found, overshoot = poking(skin, points[check])
        sources = check[found]
        if rounds == 1:
            for k in np.unique(owner[sources]):
                before[k] = float(overshoot[owner[sources] == k].max())
        print(f"round {rounds}: {len(sources):,} vertices outside the skin in {len(np.unique(owner[sources]))} parts"
              + (f", up to {overshoot.max() * 1000:.1f} mm" if len(sources) else ""), flush=True)
        if not len(sources):
            break
        # Where the skin curves, a bend can leave a sliver out: each later round aims deeper.
        move = bend(skin, points, sources, overshoot, MARGIN * rounds)
        points += move
        check = np.nonzero(move.any(axis=1))[0]
    else:
        found, overshoot = poking(skin, points[check])
        sources = check[found]
        if len(sources):
            raise RuntimeError(f"{len(sources)} vertices still outside the skin after {ROUNDS} rounds")

    rows = []
    for k, part in enumerate(parts):
        part.vertices = points[start[k]:start[k + 1]].astype(np.float32).astype(np.float64)
        shift = np.linalg.norm(part.vertices - part.original, axis=1)
        if not shift.any():
            continue
        store(glb, part)
        rows.append({"node": part.node, "name": part.name, "label": part.label,
                     "outside_before_mm": round(before.get(k, 0.0) * 1000, 2),
                     "max_shift_mm": round(float(shift.max()) * 1000, 2),
                     "vertices_moved": int((shift > 0).sum()), "vertices": len(shift)})
    rows.sort(key=lambda row: -row["max_shift_mm"])
    settings = {"margin_mm": MARGIN * 1000, "side_radius_mm": SIDE_RADIUS * 1000, "side_growth": SIDE_GROWTH,
                "depth_min_mm": DEPTH_MIN * 1000, "depth_growth": DEPTH_GROWTH}
    glb.doc.setdefault("extras", {})["skin_conform"] = {
        "tool": "tools/skin_conform.py", "skin": skin_name, **settings,
        "parts_moved": len(rows), "largest_shift_mm": rows[0]["max_shift_mm"] if rows else 0.0}
    payload = glb.write(path)
    report = {"body": path.name, "sha256": hashlib.sha256(payload).hexdigest(), "bytes": len(payload),
              "skin": skin_name, "skin_surface": "closed" if skin.closed else "open shell, outer surface",
              **settings, "surface_parts_left": sorted(f"{p.name} ({p.label})" if p.label else p.name for p in excluded),
              "parts_outside_before": len(before), "parts_moved": len(rows), "parts": rows}
    report_path.write_text(json.dumps(report, indent=1) + "\n", encoding="utf-8", newline="\n")
    print(f"{path.name}: {len(rows)} parts moved, largest shift {report['parts'][0]['max_shift_mm'] if rows else 0} mm; "
          f"sha256 {report['sha256']}, {len(payload):,} bytes")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("body", type=pathlib.Path)
    parser.add_argument("--skin", required=True, help="name of the skin node")
    parser.add_argument("--report", type=pathlib.Path, required=True)
    parser.add_argument("--exclude", help="regex on node names or labels for parts meant to be on the surface")
    args = parser.parse_args()
    conform(args.body, args.skin, args.report, args.exclude)
