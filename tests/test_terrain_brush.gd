extends GdUnitTestSuite
## Exercise scene save and retry without EditorFileSystem or writes to authored levels.

class MemoryBrush extends "res://addons/carlito_kit/terrain_brush.gd":
	var blocked := ""
	var writes: Array[String] = []

	func _flush_image(terrain: HeightmapTerrain, kind: String, img: Image) -> void:
		writes.append(kind)
		if kind == blocked:
			return
		var tex := image_texture(img)
		if kind == "splat":
			terrain.splatmap = tex
		else:
			terrain.splatmap2 = tex

	# Model imported sources so the saved material can distinguish them from previews.
	func image_texture(img: Image) -> ImageTexture:
		var tex := ImageTexture.create_from_image(img)
		tex.resource_path = "user://brush_%d.png" % tex.get_instance_id()
		return tex


func _paint(brush: MemoryBrush) -> HeightmapTerrain:
	var terrain: HeightmapTerrain = auto_free(HeightmapTerrain.new())
	terrain.material = ShaderMaterial.new()
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.RED)
	terrain.splatmap = brush.image_texture(image)
	image.fill(Color(0, 0, 0, 0))
	brush._apply_region(terrain, "splat", image, Vector2i.ZERO)
	image.fill(Color(0, 1, 0, 0))
	brush._apply_region(terrain, "splat2", image, Vector2i.ZERO)
	return terrain


func test_first_save_attaches_second_texture_before_pack_only_in_saved_scene() -> void:
	var brush := MemoryBrush.new(null)
	var terrain := _paint(brush)
	var other := _paint(brush)
	assert_that(terrain.splatmap2).is_null()
	terrain.notification(Node.NOTIFICATION_EDITOR_PRE_SAVE)
	assert_that(terrain.splatmap2).is_not_null()
	assert_that(other.splatmap2).is_null()
	brush.flush_all()
	assert_that(other.splatmap2).is_not_null()
	brush.teardown()


func test_partial_save_retries_only_failed_layer_without_another_stroke() -> void:
	var brush := MemoryBrush.new(null)
	var terrain := _paint(brush)
	brush.blocked = "splat2"
	terrain.notification(Node.NOTIFICATION_EDITOR_PRE_SAVE)
	var session: Dictionary = brush._sessions[terrain.get_instance_id()]
	assert_that(session.preview_mat).is_not_null()
	assert_that(terrain.splatmap2).is_null()
	brush.blocked = ""
	brush.writes.clear()
	terrain.notification(Node.NOTIFICATION_EDITOR_PRE_SAVE)
	assert_array(brush.writes).contains_exactly(["splat2"])
	assert_that(session.preview_mat).is_null()
	assert_that(terrain.splatmap2).is_not_null()
	if terrain.splatmap2 != null:
		assert_that(terrain.splatmap2.get_image().get_pixel(0, 0)).is_equal(Color(0, 1, 0, 0))
	brush.teardown()
