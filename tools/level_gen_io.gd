## File output shared by the level generators (`gen_*.gd`): PNG and text writers and the
## LevelInfo resource text. `write_*` log under the generator's `tag` and report failure, for the
## Node-mode tools that exit with a code; `save_*` assert, for the SceneTree one-shots.


## Saves `img` as a lossless terrain PNG and writes its import settings; false (and a printed
## error) when the save fails.
##
## `expected_dir` is for a `path` read off a loaded texture's `resource_path`: the write is
## refused unless the path resolves inside it. Load-bearing: a copy of the png left anywhere in
## the project brings a `.import` sidecar claiming the same uid://, so Godot's import scan
## resolves the level's texture to the copy and the tool edits the backup while the real level
## stays untouched, silently. Fail loudly here instead.
static func write_png(img: Image, path: String, tag: String, expected_dir := "") -> bool:
	if path.is_empty():
		printerr("[%s] a texture has no source png" % tag)
		return false
	if not expected_dir.is_empty() and path.get_base_dir() != expected_dir:
		printerr("[%s] '%s' resolves to %s, outside %s — a duplicate uid:// is hijacking it"
				% [tag, path.get_file(), path, expected_dir])
		return false
	if img.save_png(path) != OK:
		printerr("[%s] failed to write %s" % [tag, path])
		return false
	TerrainGen.ensure_import_settings(path)
	print("[%s] wrote %s" % [tag, path])
	return true


static func write_text(path: String, text: String, tag: String) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		printerr("[%s] cannot write %s: %s" % [tag, path, error_string(FileAccess.get_open_error())])
		return false
	var bytes := text.to_utf8_buffer()
	var stored := f.store_buffer(bytes)
	f.close()
	# A buffered write can fail on close. Check the generated text before continuing.
	if not stored or FileAccess.get_file_as_bytes(path) != bytes:
		printerr("[%s] failed to write %s" % [tag, path])
		return false
	print("[%s] wrote %s" % [tag, path])
	return true


static func save_png(img: Image, path: String) -> void:
	var err := img.save_png(path)
	assert(err == OK, "save_png failed for %s" % path)
	TerrainGen.ensure_import_settings(path)


static func save_text(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	assert(f != null, "cannot write %s" % path)
	f.store_string(text)


## `HeightmapTerrain.channel_surface`'s value as `.tscn` text: `Surface` ids, comma-joined.
static func surface_list(surfaces: Array[int]) -> String:
	return ", ".join(PackedStringArray(surfaces.map(func(s: int) -> String: return str(s))))


## The level's LevelInfo `.tres`. `load_steps` stamps the header's (ignored, but committed)
## `load_steps=2`.
static func info_text(title: String, allowed: PackedStringArray, default_vehicle: String,
		load_steps := false) -> String:
	return """[gd_resource type="Resource" script_class="LevelInfo"%s format=3]

[ext_resource type="Script" path="res://src/levels/base/level_info.gd" id="1_info"]

[resource]
script = ExtResource("1_info")
display_name = "%s"
allowed_vehicles = PackedStringArray("%s")
default_vehicle = "%s"
""" % [" load_steps=2" if load_steps else "", title, '", "'.join(allowed), default_vehicle]
