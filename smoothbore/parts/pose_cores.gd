extends RefCounted
# Turns on three of the game's own switches, so that men in trenches, behind cover or carrying crates are posed on all
# cores like the others. Every man still gets the same pose, only on another core.
# Works online too: it changes only which core animates a man, on this computer.
const LABEL := "Pose more men on all cores"
const ABOUT := "Men in trenches, behind cover or carrying crates are animated on all cores too, like the others. Every animation stays. Helps most in trench battles."
const ON := true
const ONLINE := true
const CREW := "res://scripts/units/pose_crew.gd"
const SOLDIER := "res://scripts/units/soldier.gd"
const NEEDS := {CREW: ["on", "sets_on"], SOLDIER: ["crate_crew_on", "ktake_crew_on"]}
const GIVES_WAY := ["sets_on", "crate_crew_on", "ktake_crew_on", "pose_crew.gd", "PoseCrew"]


func start(tools) -> String:
	if not load(CREW).get("on"):
		return "The game doesn't pose men on several cores on this computer."
	tools.put(load(CREW), "sets_on", true)
	tools.put(load(SOLDIER), "crate_crew_on", true)
	tools.put(load(SOLDIER), "ktake_crew_on", true)
	return ""
