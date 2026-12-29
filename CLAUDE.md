# Smoothbore

A mod for the Steam game Defilade that lowers the processor load of big battles. Subtitle: "CPU optimization for big battles". The user chose the name.

**State (December 2026): being tested, not published. Since Defilade's update of 25 December 2026 (0.1.275, and still in 0.1.277) the game does by itself what the one part does.** The part notices that and changes nothing (seen in the real game with 0.1.277 on 28 December 2026: three solo trench battles of 400 men with the mod, one of them in two programs, and two without). The measurements of the part are from 0.1.261: never use them as a promise for a newer version. Don't publish the mod before it has a part that saves something in the current game. The one part in it was measured in the real game under the mod's older name. Version 0.1.0 with this code and name has run there too, in a solo trench battle of 400 men, without script errors. Saving and loading worked with 22 and 300 men. The host's side was measured with two programs and no second player. Two matches between two copies on one PC passed, with the mod only at the host and only at the joining player. All of that was with DefiladeSE 1.2.1. With 1.3.0 a five-minute solo battle of 300 men in two programs passed. A match between two players over the internet hasn't been tried.

GitHub (`NotInTheBand/Smoothbore-CPU-optimization-for-big-battles`, branch `main`) is the source of truth for what players get. Work on a branch and open a pull request.

## This repository is public

Never commit any of these, or put them in an issue or pull request:

- Anything from inside the game's files: code, data, or descriptions of how it works inside. The only names from the game allowed here are those the mod itself has to call.
- The tools and tests that are kept private: the measuring mod, the made-up game for tests, and unfinished parts.
- Faults of the game, DefiladeSE or other people's mods. Tell the user, who decides whom to tell.
- The user's private email address. Commit with a GitHub noreply address. Merging on GitHub writes the account's address into the commit unless "Keep my email addresses private" is on, so check that first.

A release, a tag, a download, or a page anywhere else needs the user's yes each time.

## Layout

- `smoothbore/`: the mod, exactly as players copy it into `mods`. The folder's name has to match the `id` in `mod.json`, and DefiladeSE keeps the player's settings under that id, so don't change it after publishing.
  - `main.gd`: switches the parts on in a battle and puts everything back afterwards. Its top says how to write a part.
  - `parts/`: one file for each optimization, with its own switch under F9.
  - `tools.gd`: what a part changes the game with, so that it can be put back.
  - `twin.gd`: compares our way of working something out with the game's own, bit for bit.
  - `beside.gd`: lets another optimization mod go first, Defilade FPS Optimizer (Nexus Mods 106). See "Beside other mods".
- `CPU-FIXES.md`: every fix, with its numbers and state, for players. Update it with every new result.
- `README-players.txt`: becomes `README.txt` in the zip.
- `CHANGELOG.md`: what players notice, newest first, for the Nexus page and the release.
- `pack.py`: makes the zip in `build/`, which isn't committed.
- `dev/tests/twin.gd`: plants mistakes that `twin.gd` has to find. It needs nothing from the game:

```
godot --headless --script dev/tests/twin.gd
```

- `dev/tests/beside.gd`: Smoothbore beside a made-up other mod. Run it the same way.

- `dev/tests/pose_cores.gd`: the part in the mod with made-up switches, on and off by default. Run it the same way.

- `dev/tests/deleted/`: `twin.gd` with things that were deleted, in a release build. It needs the Linux release template of Godot 4.7.1:

```
bash dev/tests/deleted/run.sh <Godot editor> <release template>
```

Run the first three with Godot 4.7 before pushing, and the last after a change to `twin.gd`. 22 lines of the first, 24 of the second, 10 of the third and 19 of the last have to say `ok`.

## Beside other mods

The user wants people to be able to use Defilade FPS Optimizer together with ours. Where both change the same thing, that mod goes first (December 2026).

- Every part needs `GIVES_WAY`: the words in the other mod's scripts that would mean it touches the same thing. Use names of switches and scripts that are rare enough not to turn up by chance.
- `beside.gd` looks for them in the installed version, whatever its number. `COMPARED` only decides whether the player hears that nobody compared this version. Never refuse to run, only step back and say so.
- When a new version of that mod comes out: read what changed, run Smoothbore with it, then add its number to `COMPARED` and to `README.md` and `README-players.txt`. Never commit its code, and tell the user, not the public, about faults in it.
- DefiladeSE loads mods before the menu that draws messages. So a message waits in `_to_tell` until something can show it, and only then counts as told.
- For all mods: a part stops for the rest of the battle once somebody else changes a switch it has set (`lost` in `tools.gd`). Don't set it again, or two mods would take turns.

## DefiladeSE 1.3.0

- It runs a solo battle in a second program if every mod in use has `"battle_process": "works"` in its `mod.json`. Without the line everything works, but the player stays in one program and gets a message that names us.
- Smoothbore has the line since its try in the real game with 1.3.0 passed. It is a promise: after a change to the mod, try both ways again.
- F9 during a battle in a second program: with 1.3.0, switching the whole mod off stops it only in the window (seen in the real game). The battle's program goes on with it until the battle ends, and no harm came of it. So the texts say that a change during a battle takes full effect with the next one. Don't build a way around DefiladeSE for it.
- The 13% is for one program. In a second program, solo or hosted, the 16% per picture counts.

## Rules for the mod

From the user:

- The battle plays out exactly as without the mod, and no animation that a player can see goes. No graphics or VRAM work.
- Spread the load over more cores where possible.
- It works in online battles too, for host and guests, without the other players needing it (December 2026). F9 has a switch for online battles alone. It was tried between two copies on one PC, not between two players over the internet, so the texts say that until such a match was played.
- Aim for averages that are higher every time, not a single good number.

Following from those:

- A part ships only with a measured gain of its own in several real battles, and without a single difference from the game.
- A part that works something out itself goes through `twin.gd`. A part that only turns on a switch of the game runs the game's own code.
- After an update of the game, look first whether it now does the same by itself. Then the part has to say so and change nothing.
- Change the game only through `tools.put`. List every name a part needs in `NEEDS`, so that it stays off if an update removed one.
- A part runs in online battles only if it changes nothing for the other players, also those who don't have the mod (`ONLINE` in the part). `pose_cores` does, by reading the game's code and a try outside the game.
- Never draw from the game's shared random numbers in a part.
- No `class_name` and no `preload`: DefiladeSE loads the scripts from text.
- A value read from the game can be an object that was deleted. In a release build, `v is Node` on it silently ends the function, and any call on it crashes. So ask `is_instance_valid(v)` first, or `typeof(v) == TYPE_OBJECT`. Only a release template shows this.
- `twin.gd` copes with deleted objects since December 2026. After a change to it, run `dev/tests/deleted/run.sh`, because only a release build shows this.
- The 13% is from solo battles in one program, so always say "solo" with it. For hosts, say that their own picture should get smoother and that the battle runs at the same speed. Never promise a faster battle or orders that arrive sooner. Measured in two trench battles with two programs and no second player: about 16% less time per picture (±10), battle speed +0.3% (±3.4).
- Say only what was measured, on what and how often. Mark estimates as estimates. The numbers in `README.md`, `README-players.txt` and `CPU-FIXES.md` have to agree.

## Version

It stays 0.1.0 until it's published. After that, take the smallest step each time (0.1.1, then 0.1.2). The middle and first number go up only when the user says so.

## Licence

GPL 3.0 only (the user's choice, December 2026). `smoothbore/LICENSE` is a copy of `LICENSE`, because players get only that folder. Don't add code from others unless its licence allows it here, and name it in the README.
