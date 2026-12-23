extends SceneTree
# godot --headless --script dev/tests/twin.gd     Planted mistakes that twin.gd has to find.
class Man extends RefCounted:
	var hp := 100.0
	var seen := {}
	var list := [[1, 2], [3]]
	var mate: Man
	var dice := RandomNumberGenerator.new()
	var took := 0
	static var total := 0
	var note := PackedInt32Array([1])

var men := []   # and Man itself, for its static variable
var wrong := 0
var shared := 0

func _init() -> void:
	for i in 64:
		men.append(Man.new())
		men[i].mate = men[i - 1]
		men[i].hp = 50.0 + i * 0.1
	men.append(Man)
	var on_threads := func(job: Callable) -> Array:
		var out := []
		out.resize(64)
		WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(func(i): out[i] = job.call(i), 64, 4))
		return out
	var old := func(i): return _old(i)
	expect("the same work on threads", 0, on_threads.bind(old), old)
	expect("a sum that rounds differently", 1, on_threads.bind(func(i):
		men[i].hp = men[i].hp * 0.1 * 9.0
		_rest(i)
		return men[i].hp), old)
	expect("only a value left behind differs", 1, on_threads.bind(func(i):
		var said = _old(i)
		if i == 7: men[i].list[0][1] = 9
		return said), old)
	expect("another order in a dictionary", 1, on_threads.bind(func(i):
		var said = _old(i)
		if i == 7:
			men[i].seen.erase("a")
			men[i].seen["a"] = 1
		return said), old)
	expect("one more draw from a man's own dice", 1, on_threads.bind(func(i):
		var said = _old(i)
		if i == 7: men[i].dice.randi()
		return said), old)
	expect("one more draw from the shared dice", 1, on_threads.bind(func(i):
		if i == 7: randi()
		return _old(i)), old)
	expect("metadata left behind", 1, on_threads.bind(func(i):
		if i == 7: men[i].set_meta("b", 2)
		return _old(i)), old)
	expect("a static variable left behind", 1, on_threads.bind(func(i):
		if i == 7: Man.total += 1
		return _old(i)), old)
	expect("a time, which is never the same", 0, on_threads.bind(func(i):
		men[i].took = Time.get_ticks_usec()
		return _old(i)), old)
	# Each man uses what the one before him has just left. One after the other that works; at once it can't.
	var chain := func(i):
		men[i].hp += men[i].mate.hp * 0.5
		return men[i].hp
	expect("men who need each other's answer", 1, func():
		var hps := men.slice(0, 64).map(func(man): return man.hp)
		var out := []
		for i in 64:
			men[i].hp = hps[i] + hps[i - 1] * 0.5
			out.append(men[i].hp)
		return out, chain)

	# For players: the first difference ends it, and the game's own way goes on.
	var twin = load_twin()
	var a = twin.batch(64, func():
		var out := []
		for i in 64: out.append(-1.0)
		return out, func(i): return float(i), men)
	var b = twin.batch(64, func(): return [], func(i): return float(i), men)
	say("the first difference switches a part off", twin.broken and a[5] == 5.0 and b[5] == 5.0)
	twin = load_twin()
	var found = twin.changes(func(): men[3].hp = 1.0; randi(), men)
	say("changes are listed", found == PackedStringArray(["shared random numbers", "3.hp"]))
	quit(wrong)

func _old(i: int) -> float:
	men[i].hp = men[i].hp * 0.9
	_rest(i)
	return men[i].hp

func _rest(i: int) -> void:
	men[i].seen["a"] = 1
	men[i].seen["b"] = 2
	men[i].list[0].append(men[i].dice.randi() % 5)
	men[i].note.append(i)

func load_twin() -> RefCounted:
	return load(get_script().resource_path.get_base_dir().path_join("../../smoothbore/twin.gd").simplify_path()).new()

func expect(what: String, at_least: int, ours: Callable, old: Callable) -> void:
	var twin = load_twin()
	twin.clocks = ["took"]
	twin.prove = true
	# Compared with a run of only the game's own way, to see that a check changes nothing.
	var start: Array = twin._keep_all(men)
	for round in 5:
		for i in 64: old.call(i)
	var alone: Dictionary = twin._states(men)
	twin._put_back_all(start)
	for round in 5:
		twin.batch(64, ours, old, men)
	say("%s: %d of %d answers or values differ" % [what, twin.different, twin.checked],
		(twin.different == 0) == (at_least == 0) and twin.checked == 64 * 5 * 3)
	say("  and the battle went on as without a check", twin._states(men) == alone)
	twin._put_back_all(start)

func say(what: String, good: bool) -> void:
	print("ok   " if good else "FAIL ", what)
	wrong += int(not good)
