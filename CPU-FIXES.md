# All CPU fixes in Smoothbore

Everything we built, tested or turned down to make big Defilade battles lighter on the processor. Last updated 29 December 2026, for Defilade 0.1.277.

**Defilade's update of 25 December 2026 (0.1.275) changed a lot here.** The developer says that battles with 500 to 1,000 soldiers run 1.5 to 4 times as fast. We haven't measured that. The game now does by itself what the fix in the mod did. Times below are from 0.1.261, before that update, unless a line names 0.1.277, so they no longer say what a fix would save today.

## How to read this

The rule for every fix: the battle has to play out exactly as it would without it, and no animation you can see may go. A fix that can't show both stays out, however fast it is.

- **Measured** means timed in the real game, on one PC (400 men, 200 a side), with the fix switched on and off within the same battle.
- **Tested outside the game** means that it ran in a small test program. Times from there only show the direction.
- **Estimated** means worked out from other measurements. Don't count on it.
- A **step** is one round of the game's work: one drawn frame and the battle moments that belong to it. In a battle of 400 men on our PC it took about 76 to 100 thousandths of a second (ms). Shorter steps mean more frames and less slow motion.
- "No clear gain" means that the difference was no larger than what chance alone gives.

The fix in the mod is made to work in online battles too, whether you host or join, and the other players don't need it. Tried in two matches between two copies of the game on one PC, once with the mod only at the host and once only at the joining player, switched off and on on the way. Host and joining player saw the same number of men, at most 5 and 1 apart, and all orders of the joining player were taken. No gain was measured there. A match between two players over the internet hasn't been tried yet. A switch turns it off for online battles only.

**Working online doesn't mean a faster battle online.** Unless it says otherwise, all times here come from solo battles in one program, which is how they run with DefiladeSE up to 1.2.1. When you host a match, Defilade usually runs the battle in a second program. The fix in the mod should make your own picture smoother then, but the battle itself runs at the same speed, so orders don't arrive sooner. The same goes for a solo battle in a second program, which DefiladeSE 1.3.0 makes possible.

## In the mod

### Animate men in trenches and behind cover on all cores
- **What it does:** Defilade already animates most men on all processor cores. This turns on the game's own switches that do the same for men in trenches, behind cover or carrying crates.
- **Saves:** solo trench battle, 13% of each step (measured, 7 battles, likely between 8 and 17%). Solo battle on open ground, no clear gain (6 battles, +0.7%). With the battle in a second program, as in a hosted match, but without a second player: about 16% less time for each picture in the host's window (measured, 2 trench battles with about 400 men and 10 vehicles, likely between 6 and 26%), and no difference in the battle's speed beyond about 4% either way.
- **Same battle?** Yes, as far as checked. The game compared 17,150 poses with the ones made on a single core: none differed because of the other cores. Every animation stays.
- **State:** Defilade does it by itself since 0.1.275, so there is nothing left to save here. The mod notices that and changes nothing, also seen in the real game with 0.1.277 (three solo trench battles). With 0.1.261 it was on by default. Saving and loading worked with 22 and with 300 men, and the save also loads and runs without the mod (one try each).

## Built and tried in the real game, but not in the mod

### Men who wait their turn ask only once
- **What it does:** men take turns to look around and to think. This leaves out repeated requests from those who already wait.
- **Saves:** no clear gain on open ground (measured, 6 battles, +3.6%).
- **Same battle?** Yes: 98,651 comparisons in three real battles, no difference.
- **State:** left out until it shows a gain of its own.

### Look at the likeliest enemy first before a rescue
- **What it does:** before a squad fetches a wounded man, it matters which enemies could see him. This begins with the ones who saw him last time.
- **Saves:** no gain (measured, 5 battles, -1.3%). It could answer only about one question in nine.
- **Same battle?** Yes: 4,533 comparisons in three real battles, no difference.
- **State:** dropped. "Shorter rescue check" below replaces it.

### Skip a count that nothing uses
- **What it does:** this leaves out a small, regular count for men in cover that doesn't affect the battle.
- **Saves:** no gain (measured, 5 battles, -0.6%).
- **Same battle?** Yes: 7,276 comparisons in a real battle with 361 men, no difference. An alarm in our first check was a fault of the check.
- **State:** left out, because it saves nothing we can measure.

**All four together**, in solo battles, saved 14.5% of each step in a trench (measured, 10 battles) and 4.8% on open ground (6 battles, not clear). In the trench, nearly all of that comes from the animation fix, and we can't show that the others add anything.

## Being worked on

None of these is in the mod. Unless it says otherwise, none has run in a real battle yet.

### Finish animating wounded men and medics on all cores
- **What it does:** this does the last step of animating wounded men, medics and men who drag others on all cores.
- **Saves:** 3.5 to 4 ms of each step on open ground, about 2 ms in a trench (estimated).
- **Same battle?** No difference in 97,000 poses, tested outside the game. Every animation stays.
- **State:** waits. Since 0.1.275 the game itself does more for wounded men on all cores, so less is left to save. It probably doesn't speed up a hosted battle either.

### Prepare men in trenches on all cores
- **What it does:** this works out how a man in a trench should stand on the other cores too, for the men where the order can't matter.
- **Saves:** little. In four solo trench battles of 400 men with 0.1.277, the scripts that run for each picture took 0.25 ms less (likely between 0.15 and 0.34), of about 10 ms for a whole picture. The whole picture got about 4.6% shorter on average, but between 1 and 8% from battle to battle, so that isn't clear. Battle steps took the same time. Nothing is expected on open ground.
- **Same battle?** No difference in 600,000 comparisons, tested outside the game, and none in another 600,000 with the version for 0.1.275. In the real game with 0.1.277, no difference in 500,715 poses, in one battle.
- **State:** set aside. It works with 0.1.277, but the gain is too small for a fix that has to change the game's own scripts at the start.

### Faster target search for vehicles
- **What it does:** when a tank or a machine gun on a vehicle looks for a target, this compares only men who are close together, and finds the same groups.
- **Saves:** about 13 ms of a battle step of about 60, in two very heavy solo battles with 0.1.277 (250 men and 60 vehicles a side, battle in a second program, measuring tool running, which makes every step longer). That battle ran slower than normal, and with the fix it got through about 15.5 steps a second instead of 13. Two battles are too few to be sure of the size. A usual skirmish will gain less, and with few vehicles probably nothing.
- **Same battle?** The same target in all 2,144 searches, tested outside the game. In the game, no difference in 18,203 searches of tank guns and machine guns, in one battle with vehicles of many kinds. An earlier try had one difference in 2,562, which pointed to a fault in the check. That fault is corrected. With 0.1.275 and 0.1.277, no difference in 2,144 searches outside the game.
- **State:** the game still searches the same way in 0.1.277. This fix is worth going on with, but it isn't in the mod: it has to change the game's own scripts at the start, and the mod can't do that yet. This is work that the battle itself does, so unlike the animation fixes it could also help a match you host. That hasn't been tried.

### Work out each man's height above the ground on all cores
- **What it does:** this moves working out where a man's feet touch the ground to the core that animates him.
- **Saves:** 0.5 to 1 ms of each step (estimated).
- **Same battle?** No difference in 360,000 poses, tested outside the game.
- **State:** dropped. Since 0.1.275 the game does this itself for most men.

### Less work for wounded men who lie still
- **What it does:** this ends three checks for a wounded man early when they can't matter.
- **Saves:** next to nothing. In the real game with 0.1.277 the three checks took about 0.12 microseconds for each wounded man, so about 0.005 ms of a step with 40 of them (one battle). Our estimate for 0.1.261 was 0.6 to 0.9 ms.
- **Same battle?** No difference in 12 random runs, tested outside the game.
- **State:** dropped after that measurement.

### Shorter rescue check
- **What it does:** a squad only needs to know whether anyone sees the wounded man, and whether one of them is calm enough to be a danger. This answers only those two questions.
- **Saves:** at most about 0.4 ms in each battle moment (estimated).
- **Same battle?** Same decisions in made-up battles, tested outside the game with 0.1.261.
- **State:** dropped after 0.1.275. The gain was too small to be worth fitting it to the new version.

### Choose cover without asking twice
- **What it does:** this leaves out repeated questions while a man chooses his cover.
- **Saves:** a third to more than half of one choice (tested outside the game). But choosing cover is a small part of a battle, so at most about 0.8% of each step (estimated). Towns and trenches would gain most.
- **Same battle?** The same place was chosen in all 6,480 choices, tested outside the game.
- **State:** dropped after 0.1.275. The gain was too small to be worth fitting it to the new version.

## Ideas that wait

### Find trench places faster after a cave-in
- **What it does:** when a trench caves in, this looks for a man's new place only near him.
- **Saves:** a hitch, not a steady cost. 200 men and 1,000 places took 46 ms, and 1.8 ms with the fix (tested outside the game).
- **Same battle?** No difference in 600 random battles, tested outside the game.
- **State:** our first version sat in the wrong place and never ran in a real cave-in. It needs a new version, and only if cave-ins turn out to cost much.

### Give the battle a program of its own
- **What it does:** Defilade can run a single-player battle in a second program, so that the window stays smooth. With mods, it ran as one until DefiladeSE 1.3.0.
- **Saves:** a much smoother window. Measured with 500 men and 120 vehicles, two battles each: 21 and 29 pictures a second, against 4 to 5 in one program. The battle's speed was not clearly different. This is the game's own doing, not Smoothbore's.
- **Same battle?** The same rules, but not number for number.
- **State:** not needed in Smoothbore any more. DefiladeSE 1.3.0 does it by itself if every mod in use says that it works that way. Smoothbore does.

### Animate men who change from one movement to another on all cores
- **Saves:** hardly anything. Only 171 of 4,396 poses left on the main core were of this kind on open ground, and 76 in a trench (counted in the game).
- **State:** written, not used.

### Faster aim for vehicle gunners (first version)
- **What it does:** this counts and measures less for the same choice of target.
- **Saves:** 23 to 44% of one machine gunner's search (tested outside the game). It would matter only in battles full of vehicles.
- **Same battle?** The same target in all 4,560 choices, tested outside the game.
- **State:** replaced by "Faster target search for vehicles" above.

### Work out a sound once for everybody who hears it
- **Saves:** about 0.5 ms in each battle moment under heavy fire (estimated).
- **Same battle?** No difference in 10 random runs, tested outside the game.
- **State:** on hold. It would repeat too much of the game's own code in the mod.

## Dropped, although the battle would stay the same

- **Moving the last 35 to 50 men to other cores.** Each reacts to what the one before him just did. Only 0.4 to 0.8 ms of each step could move safely.
- **A bigger shortcut for wounded men.** It would save more than the version above, but it would mean repeating a large piece of the game's code.
- **Asking on another core whether a man may be animated there.** At most 0.3 ms would be left.
- **Remembering which lines of sight are blocked.** Looking it up took longer than asking again, and walls and vehicles change.
- **Sharing one gunner's lines of sight between cores.** Slower: each piece of work is too small.
- **Clearing out old enemies faster.** Our version was slower than the game's.
- **Sorting men into map squares faster.** The same result, but only 0.2 ms of each step.
- **Handing back results from other cores more cheaply.** About 0.5 ms, for a lot of risk.
- **One table of vehicles for men to walk around.** Making the table costs what it saves.
- **Sounds that skip a search for special sound areas.** Less than 0.1 ms.
- **Mark where men are on the screen, on another core.** It costs 0.4 to 0.7 ms a frame in the game (measured, two battles). Moving it would save about 0.3 to 0.4 ms (estimated), too little to show.
- **Pausing hidden panels and the minimap.** They already cost little.
- **Taking dead men out of the physics or the animation.** They already cost next to nothing there.
- **Our own compiled program code.** It would mean changing the running program, which we don't do.
- **Effects, smoke, tracers, radar, generals and economy.** We looked through them. They are already built carefully, and we found nothing worth a fix.

## Turned down, because they would change the battle or what you see

- Fewer battle moments a second, or slow motion instead of catching up.
- Men who look, think or search for a path less often, or see less far.
- Simpler collisions, fewer wall checks for moving men, or another physics engine.
- Fewer or simpler animations, also for men far away.
- Fewer falling bodies, or no flying debris: debris can hit, and where a man falls matters for his rescue.
- Letting fewer men hear a shot.
- Looking around on several cores at once: men would miss each other's reports of the same moment.
- Preparing animations a frame early: they would show where a man was, not where he is.
- A short pause for vehicle gunners who see nobody: their guns would open fire up to 0.3 seconds later.
