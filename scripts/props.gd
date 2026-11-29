extends Node3D
## Lightweight city furniture. Lamps are batched into MultiMeshes to keep
## draw calls and physics bodies low on mobile GPUs.

const BLOCK_SIZE := 46.0
const ROAD_WIDTH := 14.0
const GRID := 7
const SIDEWALK_HEIGHT := 0.16

var _pole_mat: StandardMaterial3D
var _head_mat: StandardMaterial3D

func _ready() -> void:
	_pole_mat = StandardMaterial3D.new()
	_pole_mat.albedo_color = Color(0.16, 0.17, 0.19)
	_pole_mat.metallic = 0.4
	_pole_mat.roughness = 0.6

	_head_mat = StandardMaterial3D.new()
	_head_mat.albedo_color = Color(1.0, 0.9, 0.7)
	_head_mat.emission_enabled = true
	_head_mat.emission = Color(1.0, 0.85, 0.55)
	_head_mat.emission_energy_multiplier = 1.6

	_build_lamps()
	_build_ramps()

func _build_lamps() -> void:
	var extent := GRID * BLOCK_SIZE
	var inner := BLOCK_SIZE - ROAD_WIDTH
	var offset := inner * 0.5 - 0.35
	var pole_transforms: Array[Transform3D] = []
	var head_transforms: Array[Transform3D] = []

	for gx in GRID:
		for gz in GRID:
			var centre := Vector3(
				-extent * 0.5 + gx * BLOCK_SIZE + BLOCK_SIZE * 0.5,
				SIDEWALK_HEIGHT,
				-extent * 0.5 + gz * BLOCK_SIZE + BLOCK_SIZE * 0.5)
			for corner: Vector3 in [
					Vector3(-offset, 0, -offset), Vector3(offset, 0, -offset),
					Vector3(offset, 0, offset), Vector3(-offset, 0, offset)]:
				var base: Vector3 = centre + corner
				pole_transforms.append(Transform3D(Basis.IDENTITY, base + Vector3(0, 2.2, 0)))
				head_transforms.append(Transform3D(Basis.IDENTITY, base + Vector3(0, 4.5, 0)))

	var pole_mesh := BoxMesh.new()
	pole_mesh.size = Vector3(0.14, 4.4, 0.14)
	_add_multimesh(pole_mesh, _pole_mat, pole_transforms)

	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.22
	head_mesh.height = 0.44
	head_mesh.radial_segments = 10
	head_mesh.rings = 5
	_add_multimesh(head_mesh, _head_mat, head_transforms)

func _add_multimesh(mesh: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = transforms.size()
	for i in transforms.size():
		batch.set_instance_transform(i, transforms[i])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = batch
	instance.material_override = material
	add_child(instance)

## Stunt ramps. Two on the quiet east-edge strip (no traffic - it's a natural
## drag strip), one on the spawn road for chaos.
func _build_ramps() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.45, 0.10)
	mat.roughness = 0.6

	for spec: Array in [
			[Vector3(157.5, 0.0, 30.0), 0.0],
			[Vector3(157.5, 0.0, -30.0), PI],
			[Vector3(23.0, 0.0, -100.0), 0.0]]:
		var body := StaticBody3D.new()
		body.add_to_group("ramp")
		body.position = spec[0] + Vector3(0.0, 0.85, 0.0)
		body.rotation = Vector3(0.2, spec[1], 0.0)

		var mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(7.0, 0.4, 11.0)
		mesh.mesh = box
		mesh.material_override = mat
		body.add_child(mesh)

		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(7.0, 0.4, 11.0)
		col.shape = shape
		body.add_child(col)
		add_child(body)
