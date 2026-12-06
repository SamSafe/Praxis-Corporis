extends Resource
## Offline triangle picking shapes for a small group of pinned source meshes.

@export var source_sha256 := ""
@export var engine := ""
@export var mesh_nodes := PackedInt32Array()
@export var shapes: Array[Shape3D] = []
## For each entry, how many pieces its mesh is split into across all groups (1 when whole).
@export var piece_counts := PackedInt32Array()
@export var coordinate_scale := 1.0
