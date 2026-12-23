extends SceneTree
# godot --headless --script dev/tests/beside.gd     Smoothbore beside another optimization mod.
# Everything here is made up: DefiladeSE, the other mod and the game's switches.
class Se extends Node:
	signal mods_changed
	signal toast_requested(text: String)
	var mods := {}


class Api extends RefCounted:
	var se: Se
	var mod_dir := ProjectSettings.globalize_path("res://smoothbore")
	var battle := false
	var saved := {}
	var lines := []
	func load_script(file: String) -> GDScript:
		var script := GDScript.new()
		script.source_code = FileAccess.get_file_as_string(mod_dir.path_join(file))
		return script if script.reload() == OK else null
	func register_setting(key: String, spec: Dictionary) -> Variant: return saved.get(key, spec["default"])
	func get_setting(key: String, other: Variant = null) -> Variant: return saved.get(key, other)
	func set_setting(key: String, value: Variant) -> void: saved[key] = value
	func on(_event: String, _what: Callable) -> void: pass
	func get_se() -> Se: return se
	func get_game() -> Node: return se
	func is_in_match() -> bool: return battle
	func is_online_mp() -> bool: return false
	func notify(text: String, _kind: String, _seconds: float) -> void: se.toast_requested.emit(text)
	func log_info(text: String) -> void: lines.append(text)
	func log_warn(text: String) -> void: lines.append(text)
	func log_error(text: String) -> void: lines.append(text)


# Stands in for a part and for the switch of the game that it changes.
const PART := "extends RefCounted
const LABEL := \"Trial\"
const ABOUT := \"\"
const ON := true
const ONLINE := true
const NEEDS := {}
const GIVES_WAY := [\"a_switch\"]
var target: Script
func start(tools) -> String:
	tools.put(target, \"a_switch\", true)
	return \"\""
const FOLDER := "user://beside_test"
var switches := GDScript.new()
var wrong := 0
var api: Api
var mod: Node


func _init() -> void:
	switches.source_code = "extends RefCounted\nstatic var a_switch := false"
	switches.reload()
	_run.call_deferred()


func _run() -> void:
	_start({}, "")
	expect("without the other mod the part runs", true)
	_start({}, "1.1.3", "x.set(\"other\", 2)")
	expect("a compared version that touches something else: it runs", true, "so both run")
	_start({}, "1.1.3", "x.set(\"a_switch\", false)")
	expect("the same version number, but it touches the switch: off", false, "Trial (both change a_switch)")
	_start({}, "9.0", "x.set(\"other\", 2)")
	expect("an unknown version that touches something else: it runs and says so", true, "hasn't been compared with this version, only with 1.1.2, 1.1.3")
	_start({}, "9.0", "x.set(\"a_switch\", false)")
	expect("an unknown version that touches the switch: off", false)
	_start({}, "9.0", "x.set(\"not_a_switch_at_all\", 2)")
	expect("a longer name isn't the switch", true)
	_start({}, "9.0", "unit.set_script(mine)")
	expect("an unknown version that works in a new way: off", false, "a new way (set_script)")
	_start({}, "9.0", "pass", "deep/more.gd", "x.a_switch = false")
	expect("also in a file further down", false)
	_start({}, "9.0", "pass", "data.pck", "?")
	expect("packed files can't be told: off", false, "can't be read")
	_start({"beside": false}, "9.0", "x.set(\"a_switch\", false)")
	expect("the player can keep ours on", true)
	mod._switch_first(true)
	expect("and let the other go first in the middle of a battle", false)
	mod._switch_first(false)
	expect("and back", true)

	_start({}, "9.0", "x.set(\"a_switch\", false)", "", "", "disabled")
	expect("a mod that is switched off doesn't count", true)
	api.se.mods["defilade_fps_optimizer"]["status"] = "loaded"
	api.se.mods_changed.emit()
	expect("switched on during a battle: off", false)
	api.se.mods["defilade_fps_optimizer"]["status"] = "disabled"
	api.se.mods_changed.emit()
	expect("switched off again: it runs", true)

	# DefiladeSE drops a message that comes before its menu.
	var shown := []
	_start({}, "9.0", "x.set(\"other\", 2)", "", "", "loaded", true)
	expect("a message waits while nothing can show it, and isn't remembered as told", true, "", not api.saved.has("beside_told"))
	api.se.toast_requested.connect(func(line): shown.append(line))
	mod.look()
	mod.look()
	api.se.mods_changed.emit()
	mod.look()
	expect("then it comes once", true, "", shown.size() == 1 and "with this version" in shown[0])
	var saved := api.saved
	_start(saved, "9.0", "x.set(\"other\", 2)", "", "", "loaded", true)
	api.se.toast_requested.connect(func(line): shown.append(line))
	mod.look()
	expect("and not at the next start", true, "", shown.size() == 1)
	_start(saved, "9.1", "x.set(\"other\", 2)", "", "", "loaded", true)
	api.se.toast_requested.connect(func(line): shown.append(line))
	mod.look()
	expect("but again for another version", true, "", shown.size() == 2)

	_start({}, "")
	switches.set("a_switch", false)
	mod.look()
	expect("any mod takes the switch: ours stops", false, "has changed a_switch")
	mod.look()
	expect("and doesn't take it back in this battle", false)
	api.battle = false
	mod.look()
	api.battle = true
	mod.look()
	expect("the next battle tries again", true)
	api.battle = false
	mod.look()
	expect("after the battle everything is as before", false)
	_start({}, "")
	mod.queue_free()
	await process_frame
	expect("also when the mod goes", false)
	print("all fine" if wrong == 0 else "%d wrong" % wrong)
	quit(0 if wrong == 0 else 1)


# A battle with our mod and the other one: its version ("" for none), its script, and one more file.
func _start(saved: Dictionary, version: String, body := "pass", more := "", text := "", status := "loaded", window := false) -> void:
	if is_instance_valid(mod):
		mod.free()
		api.se.free()
	switches.set("a_switch", false)
	_clean(FOLDER)
	DirAccess.make_dir_recursive_absolute(FOLDER)
	_write("main.gd", "extends Node\nfunc go(x, unit, mine):\n\t%s\n" % body)
	if more != "":
		_write(more, text)
	api = Api.new()
	api.saved = saved
	api.se = Se.new()
	root.add_child(api.se)
	if version != "":
		api.se.mods["defilade_fps_optimizer"] = {"status": status, "dir": FOLDER, "manifest": {"version": version}}
	mod = api.load_script("main.gd").new()
	mod._window = window
	root.add_child(mod)
	mod._mod_init(api)
	mod.parts.clear()   # the real ones need the game
	var part := GDScript.new()
	part.source_code = PART
	part.reload()
	mod._add("trial", part, api.load_script("tools.gd"))
	mod.parts["trial"]["part"].target = switches
	api.battle = true
	mod._mods_changed()


func _write(file: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER.path_join(file).get_base_dir())
	FileAccess.open(FOLDER.path_join(file), FileAccess.WRITE).store_string(text)


func _clean(folder: String) -> void:
	if not DirAccess.dir_exists_absolute(folder):
		return
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	for inner in DirAccess.get_directories_at(folder):
		_clean(folder.path_join(inner))
		DirAccess.remove_absolute(folder.path_join(inner))


func expect(what: String, on: bool, said := "", also := true) -> void:
	var good: bool = switches.get("a_switch") == on and also and (said == "" or api.lines.any(func(line): return said in line))
	print("%s %s" % ["ok  " if good else "FAIL", what])
	if not good:
		wrong += 1
		print(api.lines)
