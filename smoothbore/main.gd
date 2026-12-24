extends Node
# Switches optimizations ("parts") on during a battle and puts everything back afterwards.
# Each file in `parts` is one optimization with its own switch in the F9 menu. A part looks like this:
#
#   extends RefCounted
#   const LABEL := "Short name"
#   const ABOUT := "What it does and what it gained."
#   const ON := true        # on unless the player turns it off
#   const ONLINE := false   # true once it's shown that it changes nothing for the other players in an online battle
#   const CHOICES := ["Off", "On"]   # optional: a list and not a switch. The first is the default, "Off" is off
#   const NEEDS := {"res://scripts/a.gd": ["some_value", "some_function/2"]}   # 2 arguments
#   const NEXT_BATTLE := true   # optional: runs from the menu on, and never changes during a battle
#   const GIVES_WAY := ["some_value"]   # words that tell that another optimization mod changes the same, see beside.gd
#   const LAYERS := {"res://scripts/a.gd": "layers/a.gd"}   # optional: our script on top of the game's, for new nodes
#                                               (parts that want the same script share one file)
#   func start(tools) -> String:   # "" or why it can't run; change the game only through tools.put
#   func stop(tools) -> void:      # optional, for what tools.put doesn't cover
#
# A layer wraps single functions of the game's script and has to be the plain game until its part starts. A node gets
# it as it enters the scene, if its script is exactly the game's, so a mod that changes the same script goes first.
#
# A layer has no variables except static ones, and carries the path of the game's script, so that saved battles stay as
# they would be without the mod. No part uses a layer yet.
#
# A part whose NEEDS aren't all there stays off, so a game update can't break a battle.
# A part also stops when another mod changes one of the switches it has set. The other mod's value stays.

const LOOK_EVERY := 0.5

var api
var parts := {}   # id -> {part, tools, on, state, broken}
const SOLO := "res://scripts/core/solo_split.gd"
const HOST := "res://scripts/core/mp_split.gd"
var prove := false   # the lab: check everything
var ahead := []      # the lab: parts that get their layers although they're still off
var _layers := {}    # the game's script -> ours on top of it
var _twin: GDScript
var _wait := 0.0
var _again := true   # parts for the next battle have to decide again
var _online_on := true   # the player's switch for online battles
var _beside              # beside.gd: the other optimization mod that goes first
var _first := true       # the player's switch for that
var _logged := ""        # what the log says about it. DefiladeSE can report the same change twice
var _to_tell := ""       # a message that waits until DefiladeSE can show it
var _window := DisplayServer.get_name() != "headless"


func _mod_init(the_api) -> void:
	api = the_api
	process_mode = Node.PROCESS_MODE_ALWAYS
	var tools_script: GDScript = api.load_script("tools.gd")
	_twin = api.load_script("twin.gd")
	var beside_script: GDScript = api.load_script("beside.gd")
	if tools_script == null or _twin == null or beside_script == null:
		return
	_beside = beside_script.new()
	_online_on = bool(api.register_setting("online", {
		"type": "bool", "label": "Also in online battles", "default": true,
		"description": "Works whether you host or join, and the other players don't need the mod. If you host, your own picture should get smoother, but the battle runs at the same speed. Turn it off to play online without it.",
		"callback": _switch_online,
	}))
	_first = bool(api.register_setting("beside", {
		"type": "bool", "label": "Let Defilade FPS Optimizer go first", "default": true,
		"description": "If you use that mod too and both change the same thing, Smoothbore leaves it to that mod. Everything else of Smoothbore stays on. Changes nothing if you don't have it.",
		"callback": _switch_first,
	}))
	var files := DirAccess.get_files_at(api.mod_dir.path_join("parts"))
	files.sort()
	for file in files:
		if file.get_extension() == "gd":
			_add(file.get_basename(), api.load_script("parts/" + file), tools_script)
	api.on("match_started", func(_game): look())
	api.on("match_ended", func(_game): look())
	api.get_se().mods_changed.connect(_mods_changed)
	# Asked for every node the game adds, so only if a part has something to do there.
	if parts.values().any(func(it): return "LAYERS" in it["part"]):
		get_tree().node_added.connect(_layer)
	_mods_changed.call_deferred()


func _add(id: String, script: GDScript, tools_script: GDScript) -> void:
	if script == null:
		return
	var part = script.new()
	var tools = tools_script.new()
	tools.api = api
	tools.mod = self
	tools.layers = _layers
	var spec := {
		"type": "bool", "label": part.LABEL, "description": part.ABOUT, "default": part.ON,
		"callback": func(value): switch(id, value),
	}
	if "CHOICES" in part:
		spec.merge({"type": "choice", "options": part.CHOICES, "default": part.CHOICES[0]}, true)
	parts[id] = {"part": part, "tools": tools, "on": false, "state": "off", "broken": false}
	_set_on(id, api.register_setting(id, spec))


# `value` is true, false or one of the part's CHOICES.
func _set_on(id: String, value: Variant) -> void:
	if value is String:
		parts[id]["tools"].choice = value
	parts[id]["on"] = value != "Off" if value is String else bool(value)


func _mods_changed() -> void:
	if api == null:
		return
	_beside.look(api.get_se())
	_tell()
	_decide_again()


# With a version of the other mod that nobody compared, or where we step back: once for each version.
func _tell() -> void:
	_to_tell = ""
	if _beside.version == "":
		_logged = ""
		return
	var back := PackedStringArray()
	for id in parts:
		var why: String = _beside.clash(parts[id]["part"])
		if why != "" and parts[id]["on"]:
			back.append("%s (%s)" % [parts[id]["part"].LABEL, why])
	var text := "%s %s is on too. " % [_beside.NAME, _beside.version]
	if not _beside.known():
		text += "Smoothbore hasn't been compared with this version, only with %s. " % ", ".join(_beside.COMPARED)
	if back.is_empty():
		text += "Nothing in it touches what Smoothbore changes, so both run."
	elif _first:
		text += "It goes first, so this part of Smoothbore stays off: %s. You can change that under F9." % ", ".join(back)
	else:
		text += "You chose to keep Smoothbore's part on: %s." % ", ".join(back)
	if text != _logged:
		api.log_info(text)
		_logged = text
	# Only in the window: the battle's own process has older settings, and saving would bring those back.
	if _window and not (_beside.known() and back.is_empty()) and str(api.get_setting("beside_told", "")) != text:
		_to_tell = text


# DefiladeSE loads the mods before the menu that draws messages, and drops a message that comes too early.
func _show() -> void:
	var se = api.get_se()
	if not api.has_method("notify") or api.get_game() == null \
			or (se.has_signal("toast_requested") and se.get_signal_connection_list("toast_requested").is_empty()):
		return
	api.notify(_to_tell, "info", 12.0)
	api.set_setting("beside_told", _to_tell)
	_to_tell = ""


func _switch_first(value: Variant) -> void:
	_first = bool(value)
	_decide_again()


# Whether the other mod goes first with what this part changes.
func _gives_way(it: Dictionary) -> bool:
	return _first and _beside.clash(it["part"]) != ""


func _decide_again() -> void:
	_again = true
	look()


func switch(id: String, value: Variant) -> void:
	if parts.has(id):
		_set_on(id, value)
		_decide_again()


func _switch_online(value: Variant) -> void:
	_online_on = bool(value)
	look()


# The node's own _ready hasn't run yet, but the game has already set some of its values.
func _layer(node: Node) -> void:
	var script: Script = node.get_script()
	if script == null or node.is_node_ready() or script in _layers.values():
		return
	for id in parts:
		var it: Dictionary = parts[id]
		var file: String = it["part"].LAYERS.get(script.resource_path, "") if "LAYERS" in it["part"] else ""
		if file == "" or it["broken"] or not (it["on"] or id in ahead) or (_online() and not _fits_online(it)) or _gives_way(it):
			continue
		if not _layers.has(script.resource_path):
			# A part that lacks something isn't worth a changed script.
			if it["tools"].missing(it["part"].NEEDS) != "":
				continue
			var layer = api.load_script(file)
			if layer == null:
				it["broken"] = true
				continue
			layer.set_path_cache(script.resource_path)
			if layer.resource_path != script.resource_path:
				api.log_error("%s: units with it would be missing from saved battles, so it's off." % id)
				it["broken"] = true
				continue
			_layers[script.resource_path] = layer
		var values := {}
		for property in script.get_script_property_list():
			if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
				values[property["name"]] = node.get(property["name"])
		node.set_script(_layers[script.resource_path])
		for key in values:
			node.set(key, values[key])
		return


func _process(delta: float) -> void:
	_wait += delta
	if _wait >= LOOK_EVERY:
		look()


# Asks DefiladeSE and the game, and one "online" is enough.
func _online() -> bool:
	if api.is_online_mp():
		return true
	if not ResourceLoader.has_cached(SOLO):
		return false
	if load(SOLO).get("is_child"):
		return ResourceLoader.has_cached(HOST) and load(HOST).get("child") == true
	return load(SOLO).call("single_player") != true


func _fits_online(it: Dictionary) -> bool:
	return _online_on and it["part"].ONLINE


# Makes what runs match what should run now.
func look() -> void:
	_wait = 0.0
	if api == null:
		return
	if _to_tell != "":
		_show()
	var battle: bool = api.is_in_match()
	var online: bool = battle and _online()
	var again := _again and not battle
	if again:
		_again = false
	for id in parts:
		var it: Dictionary = parts[id]
		if it["state"] == "running" and it["tools"].twin.broken:
			# Off for as long as the game runs. The game's own way took over at the first difference.
			it["broken"] = true
			api.log_error("%s: gave another answer than the game, so it's off. %s" % [id, it["tools"].twin.notes])
		var lost: String = it["tools"].lost() if it["state"] == "running" else ""
		if lost != "":
			# Two mods taking turns with one switch would help nobody. Tried again in the next battle.
			_undo(it)
			it["state"] = "refused"
			api.log_warn("%s: off for this battle, because another mod or the game has changed %s." % [id, lost])
		var early: bool = "NEXT_BATTLE" in it["part"]
		if early and battle:
			continue
		if early and again:
			# Also puts right what a crash left behind.
			_undo(it)
			it["state"] = "off"
		var want: bool = (battle or early) and it["on"] and not it["broken"] and (not online or _fits_online(it)) \
				and not _gives_way(it)
		if want and it["state"] == "off":
			_start(id, it)
		elif not want and it["state"] != "off":
			_stop(id, it)


func _start(id: String, it: Dictionary) -> void:
	var why: String = it["tools"].missing(it["part"].NEEDS)
	if why == "":
		it["tools"].game = api.get_game()
		it["tools"].twin = _twin.new()
		it["tools"].twin.prove = prove
		why = it["part"].start(it["tools"])
	if why == "":
		it["state"] = "running"
		api.log_info("%s: running" % id)
	else:
		# "refused" lasts until the battle ends or the switch is used, so it's logged and tried once.
		_undo(it)
		it["state"] = "refused"
		api.log_warn("%s: not used. %s" % [id, why])


func _stop(id: String, it: Dictionary) -> void:
	if it["state"] == "running":
		_undo(it)
		api.log_info("%s: stopped" % id)
	it["state"] = "off"


func _undo(it: Dictionary) -> void:
	if it["part"].has_method("stop"):
		it["part"].stop(it["tools"])
	it["tools"].put_back()
	it["tools"].game = null


func stop_all() -> void:
	for id in parts:
		_stop(id, parts[id])


func _mod_unload() -> void:
	stop_all()
	if api != null and api.get_se().mods_changed.is_connected(_mods_changed):
		api.get_se().mods_changed.disconnect(_mods_changed)
		if get_tree().node_added.is_connected(_layer):
			get_tree().node_added.disconnect(_layer)
	for id in parts:
		parts[id]["tools"].api = null
	parts.clear()
	api = null


func _notification(what: int) -> void:
	# Also when the game closes.
	if what == NOTIFICATION_EXIT_TREE:
		_mod_unload()
