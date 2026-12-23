extends RefCounted
# Lets another optimization mod go first: Defilade FPS Optimizer by P3LAY, https://www.nexusmods.com/defilade/mods/106
#
# A part lists in GIVES_WAY the words that would mean that the other mod touches the same thing. This looks for them in
# the scripts of the version that is really installed, so an update of that mod can't quietly get in our way.
# COMPARED are the versions somebody has read against ours. With any other one the player is told once, and what we
# can't look into, or what works in a new way (WAYS), counts as touching the same thing.
#
# It only reads. A value that any mod changes while a part runs is noticed by tools.lost.

const ID := "defilade_fps_optimizer"
const NAME := "Defilade FPS Optimizer"
const COMPARED := ["1.1.2", "1.1.3"]
# None of the compared versions does this: put its own scripts in place of the game's, or load packed files.
const WAYS := ["set_script", "take_over_path", "set_path_cache", "source_code", "load_resource_pack", "mount_pack"]
const CLOSED := ["gdc", "pck", "zip", "dll", "so", "dylib", "gdextension"]
const LARGEST := 4 << 20   # letters of script. More than that isn't read

var version := ""      # "" while that mod isn't in use
var _text := ""
var _closed := ""      # why its scripts can't be told, or ""
var _found := {}       # part -> what clash said. It's asked twice a second, and searching takes time


# Again whenever a mod is switched on, off or loaded anew.
func look(se: Object) -> void:
	version = ""
	_text = ""
	_closed = ""
	_found.clear()
	var mods = se.get("mods")
	var it = mods.get(ID) if mods is Dictionary else null
	if not it is Dictionary or it.get("status") != "loaded":
		return
	var about = it.get("manifest")
	version = str(about.get("version", "?")) if about is Dictionary else "?"
	var left := _read(str(it.get("dir", "")), LARGEST, 0)
	if _text == "" or left < 0:
		_closed = "its scripts can't be read"
	if not known() and _closed == "":
		for way in WAYS:
			if _has(way):
				_closed = "it works in a new way (%s)" % way
				return


func known() -> bool:
	return version in COMPARED


# "" if `part` may run beside that mod, otherwise why it steps back.
func clash(part: Object) -> String:
	if version == "":
		return ""
	if not _found.has(part):
		_found[part] = _search(part)
	return _found[part]


func _search(part: Object) -> String:
	if not "GIVES_WAY" in part:
		return ""
	if _closed != "":
		return _closed
	for word in part.GIVES_WAY:
		if _has(word):
			return "both change %s" % word
	return ""


# How much may still be read, or less than 0 if there was too much or something that isn't readable.
func _read(folder: String, left: int, depth: int) -> int:
	if depth > 4 or not DirAccess.dir_exists_absolute(folder):
		return -1
	for file in DirAccess.get_files_at(folder):
		if file.get_extension().to_lower() in CLOSED:
			return -1
		if file.get_extension().to_lower() != "gd":
			continue
		var text := FileAccess.get_file_as_string(folder.path_join(file))
		left -= text.length()
		if left < 0:
			return -1
		_text += text + "\n"
	for inner in DirAccess.get_directories_at(folder):
		left = _read(folder.path_join(inner), left, depth + 1)
		if left < 0:
			return -1
	return left


# Whole words only: "sets_on" isn't in "assets_on".
func _has(word: String) -> bool:
	var at := _text.find(word)
	while at >= 0:
		var after := at + word.length()
		if not (at > 0 and _part_of_name(_text[at - 1])) and not (after < _text.length() and _part_of_name(_text[after])):
			return true
		at = _text.find(word, at + 1)
	return false


func _part_of_name(letter: String) -> bool:
	return letter == "_" or letter.is_valid_int() or letter.to_lower() != letter.to_upper()
