class_name ShaderWarmup
extends RefCounted
## Front-loads shader compiles behind the loading screen by drawing the whole level for a few
## frames. The original particle emitter is left alone (WheelDrive.update_dust owns `emitting`).
## What it covers and what it doesn't: docs/systems.md § Shell, touch controls & garage.

## GeometryInstance3D.extra_cull_margin's range maximum: metres, wider than any level.
const CULL_MARGIN := 16384.0

var _margins: Array = []  ## [GeometryInstance3D, float] pairs, the margins to restore
var _hidden: Array[GeometryInstance3D] = []  ## instances shown for the warmup, to re-hide
var _twins: Array[GeometryInstance3D] = []
var _dark_spots: Array[SpotLight3D] = []


## Grow every instance under `root` and start a twin per particle emitter. `root` must be in
## the tree (twins take their original's global transform).
static func begin(root: Node) -> ShaderWarmup:
	var warmup := ShaderWarmup.new()
	for node in root.find_children("*", "GeometryInstance3D", true, false):
		if node is GPUParticles3D or node is CPUParticles3D:
			warmup._twin(root, node)
			continue
		var gi := node as GeometryInstance3D
		warmup._margins.append([gi, gi.extra_cull_margin])
		gi.extra_cull_margin = CULL_MARGIN
		if not gi.visible:
			warmup._hidden.append(gi)
			gi.visible = true
	return warmup


## At normal bounds some meshes fall outside the headlight volumes. A body swap can
## also leave the ground without a spotlight. Draw that pass while the overlay is up.
func warm_normal_view(root: Node) -> void:
	_restore_geometry()
	for node in root.find_children("*", "SpotLight3D", true, false):
		var spot := node as SpotLight3D
		if spot.visible and spot.light_energy == 0.0:
			_dark_spots.append(spot)
			spot.hide()


func _restore_geometry() -> void:
	for entry: Array in _margins:
		if is_instance_valid(entry[0]):
			(entry[0] as GeometryInstance3D).extra_cull_margin = entry[1]
	_margins.clear()
	for gi in _hidden:
		if is_instance_valid(gi):
			gi.visible = false
	_hidden.clear()


## Restore the scene, including when a load is interrupted before the last warmup frame.
func end() -> void:
	_restore_geometry()
	for spot in _dark_spots:
		if is_instance_valid(spot):
			spot.show()
	_dark_spots.clear()
	for twin in _twins:
		if is_instance_valid(twin):
			twin.queue_free()
	_twins.clear()


func _twin(root: Node, source: GeometryInstance3D) -> void:
	var twin := source.duplicate() as GeometryInstance3D
	twin.name = "WarmupTwin"
	root.add_child(twin)
	twin.global_transform = source.global_transform
	if twin is GPUParticles3D:
		twin.visibility_aabb = AABB(-Vector3.ONE * CULL_MARGIN, Vector3.ONE * CULL_MARGIN * 2.0)
		twin.amount_ratio = 1.0
		twin.emitting = true
	elif twin is CPUParticles3D:
		twin.extra_cull_margin = CULL_MARGIN
		twin.show()
		twin.emitting = true
	_twins.append(twin)
