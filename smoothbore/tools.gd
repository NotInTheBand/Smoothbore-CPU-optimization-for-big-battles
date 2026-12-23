extends RefCounted
# What a part changes the game with, so that every change can be put back.

var game: Node
var mod: Node        # main.gd, for a part that needs a node of its own
var api
var choice := ""     # what the player picked, for a part with CHOICES
var twin             # twin.gd: every part that works something out itself goes through twin.batch
var layers := {}     # the game's script -> ours on top of it, once a node has it. All parts share these
var _pause: Pause
var _changes := []   # [weak reference to the object, name, value before, our value]


# What a part leaves in the game's objects can go back when the game pauses, before anything is saved.
class Pause extends Node:
	var what: Callable

	func _notification(which: int) -> void:
		if which == NOTIFICATION_PAUSED:
			what.call()


# Calls `what` at every pause until the part stops. The part puts its values in again after the pause.
func on_pause(what: Callable) -> void:
	_pause = Pause.new()
	_pause.what = what
	_pause.process_mode = Node.PROCESS_MODE_PAUSABLE   # the mod itself runs on during a pause
	mod.add_child(_pause)                              # outside the battle, so it isn't saved


# Sets a value on an object, or a static variable on a script.
# Uses Godot's own get and set, which are quick enough for many units.
func put(object: Object, key: StringName, value: Variant) -> void:
	var before = object.get(key)
	object.set(key, value)
	_changes.append([weakref(object), key, before, object.get(key)])


func say(text: String) -> void:
	api.log_info(text)
	if api.has_method("notify"):
		api.notify(text, "info", 10.0)


# Newest first. A value that somebody else has changed since is theirs, so it stays.
func put_back() -> void:
	if is_instance_valid(_pause):
		_pause.queue_free()
	_pause = null
	for i in range(_changes.size() - 1, -1, -1):
		var change: Array = _changes[i]
		var object = change[0].get_ref()
		if object != null and is_same(object.get(change[1]), change[3]):
			object.set(change[1], change[2])
	_changes.clear()


# The first switch of the game that no longer has the value we gave it, or "". Only static ones: a unit's own values
# change all the time.
func lost() -> String:
	var seen := {}
	for i in range(_changes.size() - 1, -1, -1):   # our newest value counts
		var change: Array = _changes[i]
		var object = change[0].get_ref()
		if not object is Script or seen.has([object, change[1]]):
			continue
		seen[[object, change[1]]] = true
		if not is_same(object.get(change[1]), change[3]):
			return change[1]
	return ""


# "" if the game has everything in `needs`, otherwise the first thing it lacks.
func missing(needs: Dictionary) -> String:
	for path in needs:
		# Loading a script the game hasn't loaded would run its static variables.
		if not ResourceLoader.has_cached(path):
			return "The game hasn't loaded %s." % path
		var script: Script = load(path)
		var have := {}
		for method in script.get_script_method_list():
			have["%s/%d" % [method["name"], method["args"].size()]] = true
		for property in script.get_script_property_list() + script.get_property_list():
			have[str(property["name"])] = true
		for need in needs[path]:
			if not have.has(need):
				return "%s has no %s in this version of the game." % [path, need]
	return ""
