extends SceneTree

const InputTests = preload("res://tests/test_input.gd")
const ToolsTests = preload("res://tests/test_tools.gd")
const SettingsTests = preload("res://tests/test_settings.gd")

var failures: Array[String] = []
var scene_count: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)

func _scan_scenes(directory: String) -> void:
	for file in DirAccess.get_files_at(directory):
		if not file.ends_with(".tscn"):
			continue
		var path := directory.path_join(file)
		var packed := ResourceLoader.load(path) as PackedScene
		_check(packed != null, "Scene failed to load: " + path)
		if packed != null:
			var instance := packed.instantiate()
			_check(instance != null, "Scene failed to instantiate: " + path)
			if instance != null:
				instance.free()
				scene_count += 1
	for child in DirAccess.get_directories_at(directory):
		if child.begins_with(".") or child in ["docs", "build"]:
			continue
		_scan_scenes(directory.path_join(child))

func _run() -> void:
	_check(Engine.get_version_info()["major"] == 4 and Engine.get_version_info()["minor"] == 4 and Engine.get_version_info()["patch"] == 1, "Expected Godot 4.4.1")
	_check(ProjectSettings.get_setting("display/window/size/viewport_width") == 1280, "Viewport width")
	_check(ProjectSettings.get_setting("display/window/size/viewport_height") == 800, "Viewport height")
	_check(ProjectSettings.get_setting("display/window/stretch/mode") == "canvas_items", "Stretch mode")
	_check(ProjectSettings.get_setting("display/window/stretch/aspect") == "expand", "Stretch aspect")
	_check(ProjectSettings.get_setting("rendering/renderer/rendering_method") == "forward_plus", "Default renderer")
	for singleton in ["Game", "Settings", "Audio"]:
		_check(root.has_node(NodePath(singleton)), "Missing autoload: " + singleton)
	InputTests.new().run(_check)
	ToolsTests.new().run(_check)
	preload("res://tests/test_save.gd").new().run(_check)
	await SettingsTests.new().run(_check, root)
	await preload("res://tests/test_controller.gd").new().run(_check, root)
	await preload("res://tests/test_corridor.gd").new().run(_check, root)
	preload("res://tests/test_audio.gd").new().run(_check, root)
	await preload("res://tests/test_light_cover.gd").new().run(_check, root)
	await preload("res://tests/test_hud.gd").new().run(_check, root)
	await preload("res://tests/test_bot.gd").new().run(_check, root)
	_scan_scenes("res://")
	_check(scene_count > 0, "No scenes instantiated")
	if failures.is_empty():
		print("Headless foundation checks passed; instantiated ", scene_count, " scene(s).")
		quit(0)
	else:
		printerr("Headless tests failed: ", failures.size())
		quit(1)
