extends Node
# Does twin.gd cope with things the game has deleted? Only a release build shows it: an editor reports an error where the
# released game ends the function without a word, or crashes. run.sh exports this with twin.gd beside it and runs it.
var wrong := 0


func _ready() -> void:
	check("the same work", func(_man): pass, 0)
	check("a list emptied", func(man): man.seen.clear(), 1)
	check("another man behind a deleted one", func(man): man.seen[1] = man, 1)
	check("another man in a mixed list", func(man): man.heard[2][1] = man, 1)
	check("another deleted one", func(man): man.last = man.heard[3], 1)
	check("null instead of a deleted one", func(man): man.last = null, 1)
	check("a value under a deleted key", func(man): man.known[man.last] = 2, 1)
	check("a deleted one forgotten", func(man): man.known.erase("dead"), 1)
	check("a note about a deleted one", func(man): man.set_meta("by", man), 1)
	var twin = load("res://twin.gd").new()
	twin.prove = true
	var gone := deleted()
	twin.same([gone, 1], [gone, 1], "answers")
	var fair: bool = twin.different == 0
	twin.same([gone, 1], [gone, 2], "answers")
	say("an answer behind a deleted one counts", fair and twin.different == 1)
	print("done")
	get_tree().quit(wrong)


func deleted() -> Man:
	var man := Man.new()
	man.free()
	return man


# `mistake` is what our way does wrong. The game's way only costs a man some strength.
func check(what: String, mistake: Callable, found: int) -> void:
	var twin = load("res://twin.gd").new()
	twin.prove = true
	var man := Man.new()
	var mate := Man.new()
	var dead := Man.new()
	var other := Man.new()
	man.foe = dead
	man.last = dead
	man.seen = [dead, mate, null] as Array[Man]
	man.heard = [dead, 5, [dead, mate, PackedInt32Array([1])], other]
	man.known = {dead: 1, "dead": dead, "list": [dead, mate]}
	man.set_meta("by", dead)
	var seen := man.seen
	dead.free()
	other.free()
	var before := about(man)
	var hurt := func(_i): man.hp -= 1.0; return dead
	twin.batch(1, func():
		var said = hurt.call(0)
		mistake.call(man)
		return [said], hurt, [man])
	say("%s: %s" % [what, "found" if found else "nothing to find"], (twin.different > 0) == (found > 0))
	say("  and the lists are as they were", about(man) == before and man.hp == 99.0 and is_same(seen, man.seen))
	man.free()
	mate.free()


func about(man: Man) -> String:
	return str([man.last, man.seen, man.heard, man.known, man.get_meta("by", 0), is_same(man.last, man.heard[0]),
		is_same(man.last, man.seen[0]) if man.seen.size() == 3 else false, typeof(man.last), man.foe == null])


func say(what: String, good: bool) -> void:
	print("ok   " if good else "FAIL ", what)
	wrong += int(not good)
