extends "res://addons/gut/test.gd"

func test_map_scene_blocks_input_when_overlay_present() -> void:
	var map_scene: Node = (load("res://src/features/map/MapScene.tscn") as PackedScene).instantiate()
	add_child_autofree(map_scene)

	var overlay: Control = Control.new()
	map_scene.add_child(overlay)
	map_scene._active_overlay = overlay
	var child_count: int = map_scene.get_child_count()

	var event: InputEventAction = InputEventAction.new()
	event.action = "open_pause_menu"
	event.pressed = true
	map_scene._input(event)

	assert_eq(map_scene._active_overlay, overlay, "open overlay should not be replaced")
	assert_eq(map_scene.get_child_count(), child_count, "no pause menu should open on top")
