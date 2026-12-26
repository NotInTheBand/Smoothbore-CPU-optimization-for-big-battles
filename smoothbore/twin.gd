extends RefCounted
# Shows that our way of working something out gives exactly what the game's own way gives.
#
# A part hands over both: `ours` does a whole batch, on threads as it would for players, and `old` is
# the game's own calculation for job i. When a batch is checked, both start from the same state, and
# every answer and every value they leave behind has to be the same to the last bit. The battle goes
# on with what the game's own calculation left. So a check doesn't change the battle, even if ours is wrong.
# (Proving also sets Godot's shared random numbers, so it's for test battles only.)
#
# Only for work whose effects are all in `touched`: a sound, a new node or a signal can't be taken
# back, and would happen twice. `changes` lists what a call changes. Main thread only.
#
# `touched` can also hold a script: then its static variables count.

const FIRST := 300   # for players: this many batches at the start of a battle, then one in EVERY
const EVERY := 500
const OBJECT_TRIES := 10   # a change of the object count has to come back this often in a row
const AGAIN := 3     # when proving: ours runs this often, because threads take turns differently each time

var prove := false   # check every batch
var broken := false  # one difference is enough to use the game's own way from then on
var batches := 0
var checked := 0     # answers compared
var different := 0
var notes := []
var moved := 0       # see _objects
var moved_idle := 0
var clocks := []     # names of variables that hold real time, such as how long something took: never the same twice
var _names := {}     # script -> names of its variables


# Returns the answers, one for each job. `ours` gets nothing and returns all of them.
func batch(jobs: int, ours: Callable, old: Callable, touched: Array) -> Array:
	if broken:
		return _run_old(jobs, old)
	batches += 1
	if not prove and batches > FIRST and batches % EVERY != 0:
		return ours.call()
	var before := _keep_all(touched)
	var tries := []
	for time in AGAIN if prove else 1:
		# Godot's shared random numbers can't be read or put back, only set. So only when proving.
		if prove:
			seed(batches)
		var said = ours.call()
		tries.append([_flat_all(said), _states(touched), randi() if prove else 0])
		_put_back_all(before)
	if prove:
		seed(batches)
	var right := _run_old(jobs, old)
	var right_said := _flat_all(right)
	var right_states := _states(touched)
	var right_dice := randi() if prove else 0
	for each in tries:
		checked += jobs
		if each[0].size() != jobs:
			_differ("%d answers for %d jobs" % [each[0].size(), jobs])
			continue
		for i in jobs:
			if each[0][i] != right_said[i]:
				_differ("batch %d, job %d: %s, the game says %s" % [batches, i, bytes_to_var(each[0][i]), bytes_to_var(right_said[i])])
		for key in right_states:
			if each[1][key] != right_states[key]:
				_differ("batch %d leaves %s different" % [batches, key])
		if each[2] != right_dice:
			_differ("batch %d draws other random numbers" % batches)
	return right


# The short form, for a single question that changes nothing. First ask whether this one is `due`; then give both answers.
func due() -> bool:
	batches += 1
	return prove or batches <= FIRST or batches % EVERY == 0


func same(ours: Variant, right: Variant, about: Variant) -> Variant:
	checked += 1
	if var_to_bytes(_flat(ours)) != var_to_bytes(_flat(right)):
		_differ("%s: %s, the game says %s" % [about, ours, right])
	return right


# For a part that leaves a question out: asking it must change nothing in the objects watched, make no objects and draw no
# random numbers. It draws one itself, so only when proving.
func leaves_nothing(question: Callable, watched: Array, about: String) -> void:
	var start := randi()
	var before := _states(watched)
	seed(start)
	question.call()
	var dice := randi()
	seed(start)
	same(dice, randi(), about + ": random numbers")
	_objects(question, about)
	var after := _states(watched)
	for key in before:
		if before[key] != after[key]:
			_differ("%s changes %s" % [about, key])


# Godot counts the objects of the whole game, and other threads make and free some at any moment. So a changed count alone
# says nothing. If the question does it, it does it again when asked again. A question that makes an object only now and
# then would slip through that, so `moved` counts every change, and `moved_idle` how often the count changes in the same
# time without the question. The first may not be clearly larger than the second.
func _objects(question: Callable, about: String) -> void:
	var count := func() -> int: return int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var change := 0
	for time in OBJECT_TRIES:
		var from := Time.get_ticks_usec()
		var objects: int = count.call()
		question.call()
		change = count.call() - objects
		if time == 0:
			var took := Time.get_ticks_usec() - from
			moved += int(change != 0)
			from = Time.get_ticks_usec()
			objects = count.call()
			while Time.get_ticks_usec() - from < took:
				pass
			moved_idle += int(count.call() != objects)
		if change == 0:
			break
	same(change, 0, about + ": objects made or freed, each time it was asked")


func report() -> Dictionary:
	return {"batches": batches, "answers": checked, "different": different, "notes": notes, "moved": moved, "moved_idle": moved_idle}


# What a call changes in the objects watched, for finding out what belongs in `touched`.
func changes(call: Callable, watched: Array) -> PackedStringArray:
	var before := _states(watched)
	var objects := Performance.get_monitor(Performance.OBJECT_COUNT)
	seed(1)
	call.call()
	var dice := randi()
	seed(1)
	var list := PackedStringArray()
	if dice != randi():
		list.append("shared random numbers")
	if Performance.get_monitor(Performance.OBJECT_COUNT) != objects:
		list.append("objects made or freed")
	var after := _states(watched)
	for key in before:
		if before[key] != after[key]:
			list.append(key)
	return list


func _run_old(jobs: int, old: Callable) -> Array:
	var said := []
	for i in jobs:
		said.append(old.call(i))
	return said


func _differ(what: String) -> void:
	different += 1
	broken = not prove   # proving goes on, to count them all
	if notes.size() < 20:
		notes.append(what)


# --- Values of an object ---

func _names_of(object: Object) -> Array:
	var script: Script = object if object is Script else object.get_script()
	var key := [script, object is Script]
	if not _names.has(key):
		var names := []
		var list := []
		if script != null:
			list = script.get_property_list() if object is Script else script.get_script_property_list()
		for property in list:
			if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and not property["name"] in clocks:
				names.append(property["name"])
		_names[key] = names
	var all: Array = _names[key].duplicate()
	if object is Node3D:
		all.append("transform")
	if object is CharacterBody3D:
		all.append("velocity")
	return all


# Notes left on an object as metadata count too.
func _metas(object: Object) -> Dictionary:
	var out := {}
	for key in object.get_meta_list():
		if not str(key) in clocks:
			out[key] = object.get_meta(key)
	return out


func _states(touched: Array) -> Dictionary:
	var out := {}
	for i in touched.size():
		var object: Object = touched[i]
		for key in _names_of(object):
			out["%d.%s" % [i, key]] = var_to_bytes(_flat(object.get(key)))
		out["%d.metadata" % i] = var_to_bytes(_flat(_metas(object)))
	return out


# The game keeps names for things it has deleted. In the released game `is Object` or `is Node` on one of those ends the
# function without a word, and a call on it crashes. So this comes before any such question.
func _deleted(value: Variant) -> bool:
	return typeof(value) == TYPE_OBJECT and not is_instance_valid(value)


# Objects become their id: the same object, not one that looks the same. The order of a dictionary
# counts, because the game may walk through it.
func _flat(value: Variant) -> Variant:
	if _deleted(value):
		return ["deleted", hash([value])]   # tells one deleted object from another
	if value is RandomNumberGenerator:
		return ["dice", value.get_instance_id(), value.state]
	if value is Object:
		return ["object", value.get_instance_id()]
	if value is Array:
		return value.map(_flat)
	if value is Dictionary:
		var keys: Array = value.keys()
		var values: Array = value.values()
		return range(keys.size()).map(func(i): return [_flat(keys[i]), _flat(values[i])])
	if value is Callable or value is Signal:
		return str(value)
	return value


func _flat_all(values: Array) -> Array:
	return values.map(func(value): return var_to_bytes(_flat(value)))


func _keep_all(touched: Array) -> Array:
	var kept := []
	for object in touched:
		for key in _names_of(object):
			kept.append([object, key, _keep(object.get(key))])
		kept.append([object, "", _keep(_metas(object))])
	return kept


func _put_back_all(kept: Array) -> void:
	for each in kept:
		if each[1] != "":
			var value = _put_back(each[2])
			each[0].set(each[1], value)
			# A variable with a type doesn't take a deleted object. Null is the closest: the game can't tell them apart by ==.
			if _deleted(value) and not is_same(each[0].get(each[1]), value):
				each[0].set(each[1], null)
			continue
		var metas: Dictionary = _put_back(each[2])
		for key in _metas(each[0]):
			if not metas.has(key):
				each[0].remove_meta(key)
		for key in metas:
			each[0].set_meta(key, metas[key])


# Lists keep their identity, because somebody else may hold the same one.
# Of an object only which one it is counts, except for dice: list the others in `touched` themselves.
# A list with a type crashes the released game if a deleted object is put into it, unless the whole list comes from one
# of the same type. So a copy of the list is kept, and of what is in it only what can change by itself.
# A dictionary with objects as its type has no such way, so don't put one into `touched`.
func _keep(value: Variant) -> Array:
	if _deleted(value):
		return [value]
	if value is RandomNumberGenerator:
		return [value, value.state]
	if value is Array and not value.is_read_only():
		var inside := {}
		for i in value.size():
			var kept := _keep(value[i])
			if kept.size() > 1 or typeof(value[i]) >= TYPE_PACKED_BYTE_ARRAY:
				inside[i] = kept
		return [value, value.duplicate(), inside]
	if value is Dictionary and not value.is_read_only():
		var pairs := []
		var values: Array = value.values()
		for key in value.keys():
			pairs.append([key, _keep(values[pairs.size()])])
		return [value, pairs]
	if typeof(value) >= TYPE_PACKED_BYTE_ARRAY:
		return [value.duplicate()]
	return [value]


func _put_back(kept: Array) -> Variant:
	var value = kept[0]
	if _deleted(value):
		return value
	if value is RandomNumberGenerator:
		value.state = kept[1]
	elif kept.size() == 3:
		value.assign(kept[1])
		for i in kept[2]:
			value[i] = _put_back(kept[2][i])
	elif kept.size() == 2:
		value.clear()
		for pair in kept[1]:
			value[pair[0]] = _put_back(pair[1])
	# A copy again: the object would write into ours.
	return value.duplicate() if typeof(value) >= TYPE_PACKED_BYTE_ARRAY else value
