"""Lift chest- and abdominal-wall muscles just clear of the ribs showing through them (display correction).

The ribs, costal cartilages and chest-wall muscles traced from the Visible Human CT do not
always layer correctly: where a muscle was traced a few millimetres too deep, the rib under
it shows through as pale patches once the skin is hidden. This tool finds every bone vertex
lying in front of a listed muscle (an inward ray from it, along the body's outward
direction at the nearest skin point, meets the muscle within REACH) and lifts the muscle
outward there until its outer surface is at least MARGIN in front of the bone. The lift is
a local translation along the outward direction that fades out sideways, so the muscle keeps
its shape; bones and every other part stay where they are.

Run it on a supplemented body before tools/skin_conform.py, which then pulls anything
lifted past the skin back under it. Only POSITION values (with their accessor bounds) and
the NORMAL/TANGENT of moved vertices change, so node indices and catalogue IDs stay the same.

Requires numpy, scipy and trimesh (the tracing venv: build/parotid-work/venv).
usage: muscle_over_bone.py BODY.glb --skin NODE --muscles REGEX --bones REGEX --report OUT.json
"""

from __future__ import annotations

import argparse
import hashlib
import json
import pathlib
import re
import sys

import numpy as np
import trimesh
from scipy.spatial import cKDTree

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))  # run with python -I, which drops it
from skin_conform import Glb, Part, Skin, store  # noqa: E402

MARGIN = 0.001        # the bone ends at least this far behind the muscle's outer surface (m)
REACH = 0.04          # how far inward from a bone point a muscle in front of it is looked for (m)
SIDE_RADIUS = 0.015   # sideways fade of a lift, plus SIDE_GROWTH x its size (m)
SIDE_GROWTH = 3.0
ROUNDS = 6


def mesh_of(part: Part) -> trimesh.Trimesh:
    offset, faces = 0, []
    for _, positions, primitive_faces, _ in part.primitives:
        faces.append(primitive_faces + offset)
        offset += len(positions)
    return trimesh.Trimesh(part.vertices, np.concatenate(faces), process=False)


def showing(skin: Skin, muscle: trimesh.Trimesh, points: np.ndarray, margin: float) -> tuple[np.ndarray, np.ndarray]:
    """Bone points in front of the muscle, and how far the muscle must rise to cover each."""
    lo, hi = muscle.bounds
    near = np.nonzero(np.all(points >= lo - REACH, 1) & np.all(points <= hi + REACH, 1))[0]
    if not len(near):
        return near, np.empty(0)
    near = near[~muscle.contains(points[near])]
    if not len(near):
        return near, np.empty(0)
    _, outward = skin.exact(points[near])
    usable = np.linalg.norm(outward, axis=1) > 0.5
    near, outward = near[usable], outward[usable]
    origin = points[near]
    location, ray, _ = muscle.ray.intersects_location(origin, -outward, multiple_hits=False)
    distance = np.full(len(near), np.inf)
    distance[ray] = np.linalg.norm(location - origin[ray], axis=1)
    front = distance < REACH
    return near[front], distance[front] + margin


def lift_field(points: np.ndarray, sources: np.ndarray, need: np.ndarray) -> np.ndarray:
    """The largest need of any source around each point, fading smoothly to zero at its radius."""
    radius = SIDE_RADIUS + SIDE_GROWTH * need
    tree = cKDTree(sources)
    pairs = cKDTree(points).sparse_distance_matrix(tree, radius.max(), output_type="coo_matrix")
    lift = np.zeros(len(points))
    t = np.clip(pairs.data / radius[pairs.col], 0, 1)
    np.maximum.at(lift, pairs.row, need[pairs.col] * (1 - t * t * (3 - 2 * t)))
    own = tree.query(points, workers=-1)
    at = own[0] == 0
    lift[at] = np.maximum(lift[at], need[own[1][at]])
    return lift


def lift(path: pathlib.Path, skin_name: str, muscles: str, bones: str, report_path: pathlib.Path) -> None:
    glb = Glb(path)
    for record in ("muscle_over_bone", "skin_conform"):
        if record in glb.doc.get("extras", {}):
            raise ValueError(f"{path}: already has {record}; run this tool on a freshly built body, before skin_conform")
    if any(key in node for node in glb.doc["nodes"] for key in ("matrix", "translation", "rotation", "scale")):
        raise ValueError("Node transforms are unsupported: every node must sit in world coordinates")
    skin = Skin(glb, next(i for i, node in enumerate(glb.doc["nodes"]) if node.get("name") == skin_name))
    muscle_pattern, bone_pattern = re.compile(muscles, re.I), re.compile(bones, re.I)
    muscle_parts, bone_parts = [], []
    for i, node in enumerate(glb.doc["nodes"]):
        if "mesh" not in node:
            continue
        label = node.get("extras", {}).get("label", "")
        if muscle_pattern.search(label):
            muscle_parts.append(Part(glb, i))
        elif bone_pattern.search(label):
            bone_parts.append(Part(glb, i))
    bone_points = np.concatenate([part.vertices for part in bone_parts])
    print(f"{len(muscle_parts)} muscles over {len(bone_parts)} bones ({len(bone_points):,} bone vertices)", flush=True)

    rows = []
    for part in muscle_parts:
        before = 0
        for rounds in range(1, ROUNDS + 1):
            mesh = mesh_of(part)
            sources, need = showing(skin, mesh, bone_points, MARGIN * rounds)
            if rounds == 1:
                before = len(sources)
                first = float((need - MARGIN).max()) if len(need) else 0.0
            if not len(sources):
                break
            amount = lift_field(part.vertices, bone_points[sources], need)
            moving = np.nonzero(amount > 0)[0]
            _, outward = skin.exact(part.vertices[moving])
            part.vertices[moving] += amount[moving, None] * outward
        else:
            left, _ = showing(skin, mesh_of(part), bone_points, 0.0)
            if len(left):
                raise RuntimeError(f"{part.label}: {len(left)} bone vertices still in front after {ROUNDS} rounds")
        part.vertices = part.vertices.astype(np.float32).astype(np.float64)
        shift = np.linalg.norm(part.vertices - part.original, axis=1)
        if not shift.any():
            continue
        store(glb, part)
        rows.append({"node": part.node, "name": part.name, "label": part.label,
                     "bone_vertices_in_front_before": before, "bone_in_front_before_mm": round(first * 1000, 2),
                     "max_shift_mm": round(float(shift.max()) * 1000, 2), "rounds": rounds,
                     "vertices_moved": int((shift > 0).sum()), "vertices": len(shift)})
        print(f"{part.label}: {before} bone vertices in front, up to {first * 1000:.1f} mm; "
              f"lifted up to {shift.max() * 1000:.1f} mm", flush=True)
    rows.sort(key=lambda row: -row["max_shift_mm"])
    settings = {"margin_mm": MARGIN * 1000, "reach_mm": REACH * 1000, "side_radius_mm": SIDE_RADIUS * 1000,
                "side_growth": SIDE_GROWTH, "muscles": muscles, "bones": bones}
    glb.doc.setdefault("extras", {})["muscle_over_bone"] = {
        "tool": "tools/muscle_over_bone.py", "skin": skin_name, **settings, "parts_moved": len(rows),
        "largest_shift_mm": rows[0]["max_shift_mm"] if rows else 0.0}
    payload = glb.write(path)
    report = {"body": path.name, "sha256": hashlib.sha256(payload).hexdigest(), "bytes": len(payload),
              "skin": skin_name, **settings, "muscles_checked": len(muscle_parts), "bones": len(bone_parts),
              "parts_moved": len(rows), "parts": rows}
    report_path.write_text(json.dumps(report, indent=1) + "\n", encoding="utf-8", newline="\n")
    print(f"{path.name}: {len(rows)} muscles lifted; sha256 {report['sha256']}, {len(payload):,} bytes")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("body", type=pathlib.Path)
    parser.add_argument("--skin", required=True, help="name of the skin node, for the body's outward direction")
    parser.add_argument("--muscles", required=True, help="regex on labels of the muscles to lift")
    parser.add_argument("--bones", required=True, help="regex on labels of the bones they must cover")
    parser.add_argument("--report", type=pathlib.Path, required=True)
    args = parser.parse_args()
    lift(args.body, args.skin, args.muscles, args.bones, args.report)
