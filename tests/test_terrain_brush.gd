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
	assert_bool(terrain._has_pending_brush_edits()).is_true()
	assert_that(terrain.splatmap2).is_null()
	terrain.notification(Node.NOTIFICATION_EDITOR_PRE_SAVE)
	assert_that(terrain.splatmap2).is_not_null()
	assert_bool(terrain._has_pending_brush_edits()).is_false()
	assert_bool(other._has_pending_brush_edits()).is_true()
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
	assert_bool(terrain._has_pending_brush_edits()).is_true()
	brush.blocked = ""
	brush.writes.clear()
	terrain.notification(Node.NOTIFICATION_EDITOR_PRE_SAVE)
	assert_bool(terrain._has_pending_brush_edits()).is_false()
	assert_array(brush.writes).contains_exactly(["splat2"])
	assert_that(session.preview_mat).is_null()
	assert_that(terrain.splatmap2).is_not_null()
	if terrain.splatmap2 != null:
		assert_that(terrain.splatmap2.get_image().get_pixel(0, 0)).is_equal(Color(0, 1, 0, 0))
	brush.teardown()


# Capture the target at release. Real editor history is unavailable in game mode.
class DragBrush extends MemoryBrush:
	var finished: Array[HeightmapTerrain] = []

	func _target_valid() -> bool:
		return is_instance_valid(_terrain)

	func _project(_camera: Camera3D, mouse: Vector2) -> Variant:
		return Vector3(mouse.x, 0, mouse.y)

	func _record_stroke(terrain: HeightmapTerrain, _action: String, _kinds: Array,
			_pos: Vector2i, _before: Array[Image], _after: Array[Image]) -> void:
		finished.append(terrain)


func test_switch_ends_live_paint_once_on_original_terrain() -> void:
	var brush := DragBrush.new(null)
	var first := _paint(brush)
	var other := _paint(brush)
	add_child(first)
	add_child(other)
	brush.set_target(first)
	brush.set_mode(DragBrush.PAINT)
	brush.channel = 2
	brush.strength = 1.0
	brush.radius = 32.0
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	assert_bool(brush.handle_input(null, click)).is_true()
	brush.set_target(first)
	assert_array(brush.finished).is_empty()
	brush.set_target(other)
	var motion := InputEventMouseMotion.new()
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	motion.position = Vector2(32, 32)
	brush.handle_input(null, motion)
	click.pressed = false
	brush.handle_input(null, click)
	assert_array(brush.finished).contains_exactly([first])
	assert_that(brush._work_for(other, "splat2").get_pixel(1, 1)).is_equal(Color(0, 1, 0, 0))
	brush.teardown()


func test_detached_terrain_records_once_when_its_scene_returns() -> void:
	var brush := DragBrush.new(null)
	var first := _paint(brush)
	var other := _paint(brush)
	add_child(first)
	add_child(other)
	brush.set_mode(DragBrush.PAINT)
	brush.set_target(first)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	brush.handle_input(null, click)
	remove_child(first)
	brush.set_target(null)
	assert_array(brush.finished).is_empty()
	brush.set_target(other)
	brush.handle_input(null, click)
	click.pressed = false
	brush.handle_input(null, click)
	assert_array(brush.finished).contains_exactly([other])
	add_child(first)
	remove_child(first)
	add_child(first)
	assert_array(brush.finished).contains_exactly([other, first])
	brush.teardown()


func test_height_edits_alone_block_auto_splat_until_source_replacement() -> void:
	var brush := MemoryBrush.new(null)
	var terrain: HeightmapTerrain = auto_free(HeightmapTerrain.new())
	terrain.heightmap = brush.image_texture(Image.create(4, 4, false, Image.FORMAT_L8))
	brush._work_for(terrain, "height")
	assert_bool(terrain._has_pending_brush_edits()).is_false()
	brush._mark_dirty(terrain, "height")
	assert_bool(terrain._has_pending_brush_edits()).is_true()
	terrain.heightmap = null
	assert_bool(terrain._has_pending_brush_edits()).is_false()
	brush.teardown()
	assert_bool(terrain._brush_pending.is_valid()).is_false()
