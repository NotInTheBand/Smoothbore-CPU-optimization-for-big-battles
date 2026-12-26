extends RefCounted
# Turns on three of the game's own switches, so that men in trenches, behind cover or carrying crates are posed on all
# cores like the others. Every man still gets the same pose, only on another core.
# Defilade has them on by itself since its update of 25 December 2026 (0.1.275). Then this part has nothing to do, says
# so in the log and changes nothing.
# Works online too: it changes only which core animates a man, on this computer.
const LABEL := "Pose more men on all cores"
const ABOUT := "Men in trenches, behind cover or carrying crates are animated on all cores too, like the others. Every animation stays. Newer versions of Defilade (seen in 0.1.275) do this by themselves. Then this switch does nothing."
const ON := true
const ONLINE := true
const CREW := "res://scripts/units/pose_crew.gd"
const SOLDIER := "res://scripts/units/soldier.gd"
const NEEDS := {CREW: ["on", "sets_on"], SOLDIER: ["crate_crew_on", "ktake_crew_on"]}
const GIVES_WAY := ["sets_on", "crate_crew_on", "ktake_crew_on", "pose_crew.gd", "PoseCrew"]


func start(tools) -> String:
	if not load(CREW).get("on"):
		return "The game doesn't pose men on several cores on this computer."
	var switches := [[load(CREW), "sets_on"], [load(SOLDIER), "crate_crew_on"], [load(SOLDIER), "ktake_crew_on"]]
	if switches.all(func(it): return it[0].get(it[1]) == true):
		return "This version of Defilade already does it by itself."
	for it in switches:
		tools.put(it[0], it[1], true)
	return ""
