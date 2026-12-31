extends Node
## Author the rough-ground dev level: an unregistered island carrying two lanes of rising
## unevenness, asphalt and mud, for measuring traction off flat ground
## (`tools/measure_rough.tscn`), and a flat ice pad beside them with its own spawn. Every
## position lives in `rough_ground_layout.gd`, shared with that tool. Writes the heightmap, both
## splats, the LevelInfo and the level .tscn text, overwriting all of them; chain recorded in
## src/levels/dev/rough_ground/rough_ground_gen.json (tools/CLAUDE.md). No roads, props or
## scatter, so there is nothing to bake.
##
##   godot --headless --path . res://tools/gen_rough_ground.tscn
##   godot --headless --path . --import

const Layout := preload("res://tools/rough_ground_layout.gd")
const GenIO := preload("res://tools/level_gen_io.gd")

const DIR := "res://src/levels/dev/rough_ground"
const HEIGHT_PNG := DIR + "/rough_ground_height.png"
const SPLAT_PNG := DIR + "/rough_ground_splat.png"
const SPLAT2_PNG := DIR + "/rough_ground_splat2.png"
const INFO_PATH := DIR + "/rough_ground_info.tres"
const TITLE := "Rough Ground (dev)"
const LOG_TAG := "rough-ground"

## Channel table: level 1's with Ice in Field's slot, so the lanes are the same `Surface` asphalt
## and mud a shipped island paints and `measure_grade.gd` names.
const CHANNEL_SURFACE: Array[int] = [
	Surface.GRASS, Surface.DIRT, Surface.SAND, Surface.ROCK,
	Surface.ICE, Surface.MUD, Surface.ASPHALT, Surface.GRAVEL,
]
const CH_ICE := 4
const CH_GRASS := 0
const CH_SAND := 2
## Land below this is beach.
const SAND_BELOW := Layout.SEA_Y + 0.6
## Lane paint runs this far past the spawn and past the last patch.
const LANE_MARGIN := 12.0
const SPAWN_CLEARANCE := 0.6


func _ready() -> void:
	get_tree().quit(_scaffold())


func _scaffold() -> int:
	DirAccess.make_dir_recursive_absolute(DIR)
	var cells := int(Layout.SIZE) + 1
	# Raw L8 bytes rather than set_pixel: a Color round-trip can land a step one below its value.
	var height_bytes := PackedByteArray()
	height_bytes.resize(cells * cells)
	var splat := Image.create(cells, cells, false, Image.FORMAT_RGBA8)
	var splat2 := Image.create(cells, cells, false, Image.FORMAT_RGBA8)
	splat2.fill(Color(0, 0, 0, 0))
	var lane_north := Layout.patch_end_z(Layout.PATCHES.size() - 1) - LANE_MARGIN
	var lane_south := Layout.patch_start_z(0) + Layout.RUN_UP + LANE_MARGIN
	for lane: Dictionary in Layout.LANES:
		if absf(Layout.ICE_PAD_X - float(lane["x"])) < Layout.ICE_PAD_HALF + Layout.LANE_WIDTH * 0.5:
			printerr("[rough-ground] the ice pad overlaps the %s lane" % lane["name"])
			return 1
	for z: float in [Layout.ICE_PAD_FROM_Z, Layout.ICE_PAD_TO_Z]:
		if Vector2(Layout.ICE_PAD_X, z).length() + Layout.ICE_PAD_HALF > Layout.PLATEAU_R:
			printerr("[rough-ground] the ice pad leaves the plateau")
			return 1
	var lowest := INF
	var highest := -INF
	for pz in cells:
		var z := _world(pz)
		for px in cells:
			var x := _world(px)
			var y := _island_y(x, z)
			for lane: Dictionary in Layout.LANES:
				for i in Layout.PATCHES.size():
					y += Layout.relief(i, x - float(lane["x"]), z)
			var step := clampi(roundi(y / Layout.HEIGHT * 255.0), 0, 255)
			height_bytes[pz * cells + px] = step
			var stored := float(step) / 255.0 * Layout.HEIGHT
			if Vector2(x, z).length() <= Layout.PLATEAU_R:
				lowest = minf(lowest, stored)
				highest = maxf(highest, stored)
			var base := Color(0, 0, 0, 0)
			base[CH_SAND if stored < SAND_BELOW else CH_GRASS] = 1.0
			splat.set_pixel(px, pz, base)
			if _on_ice_pad(x, z):
				splat.set_pixel(px, pz, Color(0, 0, 0, 0))
				var ice := Color(0, 0, 0, 0)
				ice[CH_ICE - 4] = 1.0
				splat2.set_pixel(px, pz, ice)
				continue
			if z < lane_north or z > lane_south:
				continue
			for lane: Dictionary in Layout.LANES:
				if absf(x - float(lane["x"])) <= Layout.LANE_WIDTH * 0.5:
					# A lane pixel is ONLY its lane's channel: a leftover grass weight would blend
					# grip at the edge, and the measurement drives the lane's centre anyway.
					splat.set_pixel(px, pz, Color(0, 0, 0, 0))
					var paint := Color(0, 0, 0, 0)
					paint[int(lane["channel"]) - 4] = 1.0
					splat2.set_pixel(px, pz, paint)
	if lowest <= Layout.SEA_Y:
		printerr("[rough-ground] a patch reaches the sea (lowest %.3f m)" % lowest)
		return 1
	print("[rough-ground] plateau spans %.3f .. %.3f m" % [lowest, highest])
	for i in Layout.PATCHES.size():
		print("[rough-ground]   %-9s z %7.1f .. %7.1f" % [Layout.PATCHES[i]["name"],
				Layout.patch_start_z(i), Layout.patch_end_z(i)])
	var heights := Image.create_from_data(cells, cells, false, Image.FORMAT_L8, height_bytes)
	if not GenIO.write_png(heights, HEIGHT_PNG, LOG_TAG):
		return 1
	if not GenIO.write_png(splat, SPLAT_PNG, LOG_TAG):
		return 1
	if not GenIO.write_png(splat2, SPLAT2_PNG, LOG_TAG):
		return 1
	if not GenIO.write_text(INFO_PATH, GenIO.info_text(TITLE, ["car", "truck", "tractor"], "car"),
			LOG_TAG):
		return 1
	if not GenIO.write_text(Layout.LEVEL_PATH, _scene_text(), LOG_TAG):
		return 1
	print("[rough-ground] done. Run --import.")
	return 0


## The island with no patches: the plateau disc, smoothstepped down to the seabed round its rim.
func _island_y(x: float, z: float) -> float:
	var t := (Vector2(x, z).length() - Layout.PLATEAU_R) / Layout.PLATEAU_BLEND
	var c := clampf(t, 0.0, 1.0)
	return Layout.PLATEAU_Y * (1.0 - c * c * (3.0 - 2.0 * c))


## Within ICE_PAD_HALF of the pad's centre segment: a hard edge and round ends.
func _on_ice_pad(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	var q := Geometry2D.get_closest_point_to_segment(p,
			Vector2(Layout.ICE_PAD_X, Layout.ICE_PAD_FROM_Z),
			Vector2(Layout.ICE_PAD_X, Layout.ICE_PAD_TO_Z))
	return p.distance_to(q) <= Layout.ICE_PAD_HALF


## HeightmapTerrain's own convention at one cell per metre, the terrain at the origin.
func _world(p: int) -> float:
	return float(p) - Layout.SIZE * 0.5


func _scene_text() -> String:
	var spawn := Transform3D(Basis.IDENTITY, Vector3(float(Layout.LANES[0]["x"]),
			Layout.PLATEAU_Y + SPAWN_CLEARANCE, Layout.patch_start_z(0) + Layout.RUN_UP))
	# Facing north (-Z) up the pad from its south end; after `Spawn`, which stays the default.
	var ice_spawn := Transform3D(Basis.IDENTITY, Vector3(Layout.ICE_PAD_X,
			Layout.PLATEAU_Y + SPAWN_CLEARANCE, Layout.ICE_PAD_FROM_Z))
	var extent := Layout.SIZE + 48.0
	return """[gd_scene format=3]

[ext_resource type="Script" path="res://src/levels/base/level.gd" id="1_level"]
[ext_resource type="Resource" path="{info}" id="2_info"]
[ext_resource type="Script" path="res://src/vehicles/base/chase_camera.gd" id="3_cam"]
[ext_resource type="Script" path="res://src/levels/base/vehicle_spawn.gd" id="4_spawn"]
[ext_resource type="Script" path="res://src/levels/base/heightmap_terrain.gd" id="5_terrain"]
[ext_resource type="Texture2D" path="{height_png}" id="6_height"]
[ext_resource type="Texture2D" path="{splat_png}" id="7_splat"]
[ext_resource type="Texture2D" path="{splat2_png}" id="8_splat2"]
[ext_resource type="Shader" path="res://kit/terrain/terrain_splat.gdshader" id="9_shader"]
[ext_resource type="Script" path="res://src/water/water_surface.gd" id="10_water"]
[ext_resource type="Script" path="res://src/levels/base/world_bounds.gd" id="11_bounds"]
[ext_resource type="Environment" path="res://src/levels/base/default_env.tres" id="12_env"]

[sub_resource type="PlaneMesh" id="SeaBedMesh"]
size = Vector2({extent}, {extent})

[sub_resource type="StandardMaterial3D" id="SeaBedMat"]
albedo_color = Color(0.83, 0.76, 0.55, 1)

[sub_resource type="ShaderMaterial" id="SplatMat"]
shader = ExtResource("9_shader")
shader_parameter/grass_color = Color(0.35, 0.55, 0.25, 1)
shader_parameter/dirt_color = Color(0.52, 0.4, 0.26, 1)
shader_parameter/sand_color = Color(0.83, 0.76, 0.55, 1)
shader_parameter/rock_color = Color(0.45, 0.44, 0.42, 1)
shader_parameter/color5 = Color(0.78, 0.86, 0.93, 1)
shader_parameter/color6 = Color(0.3, 0.24, 0.17, 1)
shader_parameter/color7 = Color(0.22, 0.22, 0.24, 1)
shader_parameter/color8 = Color(0.62, 0.6, 0.56, 1)
shader_parameter/splatmap = ExtResource("7_splat")
shader_parameter/splatmap2 = ExtResource("8_splat2")
shader_parameter/blend_sharpness = 8.0
shader_parameter/roughness_value = 1.0

[node name="RoughGround" type="Node3D"]
script = ExtResource("1_level")
info = ExtResource("2_info")

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = ExtResource("12_env")

[node name="Sun" type="DirectionalLight3D" parent="."]
transform = Transform3D(0.866, 0.354, -0.354, 0, 0.707, 0.707, 0.5, -0.612, 0.612, 0, 40, 0)
light_color = Color(1, 0.96, 0.88, 1)
shadow_enabled = true
directional_shadow_mode = 0
directional_shadow_max_distance = 150.0

[node name="ChaseCamera" type="Camera3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 2.5, 6)
script = ExtResource("3_cam")

[node name="Spawn" type="Marker3D" parent="."]
transform = {spawn}
script = ExtResource("4_spawn")

[node name="IcePad" type="Marker3D" parent="."]
transform = {ice_spawn}
script = ExtResource("4_spawn")

[node name="Sea" type="Area3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, {sea_y}, 0)
script = ExtResource("10_water")
size = Vector2({extent}, {extent})
depth = {sea_y}
far_sea_extent = 1900.0

[node name="Bounds" type="StaticBody3D" parent="."]
script = ExtResource("11_bounds")
extent = Vector2({extent}, {extent})

[node name="SeaBed" type="MeshInstance3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.01, 0)
mesh = SubResource("SeaBedMesh")
surface_material_override/0 = SubResource("SeaBedMat")

[node name="Island" type="StaticBody3D" parent="."]
script = ExtResource("5_terrain")
heightmap = ExtResource("6_height")
terrain_size = Vector2({size}, {size})
height = {height}
material = SubResource("SplatMat")
splatmap = ExtResource("7_splat")
splatmap2 = ExtResource("8_splat2")
channel_surface = PackedInt32Array({channel_surface})
sand_height = {sand_height}
""".format({
		"info": INFO_PATH, "height_png": HEIGHT_PNG, "splat_png": SPLAT_PNG,
		"splat2_png": SPLAT2_PNG, "extent": extent, "size": Layout.SIZE,
		"height": Layout.HEIGHT, "sea_y": Layout.SEA_Y, "sand_height": SAND_BELOW,
		"channel_surface": GenIO.surface_list(CHANNEL_SURFACE),
		"spawn": var_to_str(spawn), "ice_spawn": var_to_str(ice_spawn),
	})
