extends SceneTree
# godot --headless --script dev/tests/pose_cores.gd     The part in the mod, with made-up scripts in the game's place.
const CREW := "res://scripts/units/pose_crew.gd"
const SOLDIER := "res://scripts/units/soldier.gd"
var wrong := 0
var crew: GDScript
var soldier: GDScript


func _init() -> void:
	var tools_script := _script(FileAccess.get_file_as_string("res://smoothbore/tools.gd"))
	var part = _script(FileAccess.get_file_as_string("res://smoothbore/parts/pose_cores.gd")).new()

	_game(true, false, false, false)
	var tools = tools_script.new()
	expect("an older game has all the names", tools.missing(part.NEEDS) == "")
	expect("and the part starts", part.start(tools) == "")
	expect("with all three switches on", _now() == [true, true, true])
	expect("and none of them lost", tools.lost() == "")
	tools.put_back()
	expect("afterwards they are as before", _now() == [false, false, false])

	_game(true, true, true, true)
	tools = tools_script.new()
	expect("a game that does it by itself: the part says so", "by itself" in part.start(tools))
	tools.put_back()
	expect("and leaves the switches on", _now() == [true, true, true])

	_game(true, true, false, true)
	tools = tools_script.new()
	expect("a game that does only some of it: the part starts", part.start(tools) == "" and _now() == [true, true, true])
	tools.put_back()
	expect("and puts back only what it changed", _now() == [true, false, true])

	_game(false, false, false, false)
	tools = tools_script.new()
	expect("without several cores: the part stays off", part.start(tools) != "" and _now() == [false, false, false])

	print("all fine" if wrong == 0 else "%d wrong" % wrong)
	quit(0 if wrong == 0 else 1)


func _script(text: String) -> GDScript:
	var script := GDScript.new()
	script.source_code = text
	script.reload()
	return script


func _game(on: bool, sets: bool, crate: bool, take: bool) -> void:
	crew = _script("extends RefCounted\nstatic var on := %s\nstatic var sets_on := %s" % [on, sets])
	crew.take_over_path(CREW)
	soldier = _script("extends RefCounted\nstatic var crate_crew_on := %s\nstatic var ktake_crew_on := %s" % [crate, take])
	soldier.take_over_path(SOLDIER)


func _now() -> Array:
	return [crew.get("sets_on"), soldier.get("crate_crew_on"), soldier.get("ktake_crew_on")]


func expect(what: String, good: bool) -> void:
	print("%s %s" % ["ok  " if good else "FAIL", what])
	if not good:
		wrong += 1
