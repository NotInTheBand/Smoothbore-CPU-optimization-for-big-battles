# Smoothbore

**CPU optimization for big battles in Defilade.** A mod that uses more of your processor's cores. Its gain was measured in solo battles, before Defilade's update of 25 December 2026.

> **Defilade now does this by itself.** Since the update of 25 December 2026 (seen in 0.1.275 and 0.1.277), the game has the same switches on without any mod. Smoothbore notices that, changes nothing and says so in DefiladeSE's log. So with an up-to-date game it currently brings you nothing. Everything measured below is from Defilade 0.1.261.
>
> **Still being tested.** There is no download yet. It hasn't been tried in a match between two players over the internet. Saving and loading worked with 22 and with 300 men, but only one try each, so keep a copy of a saved war you care about.

## What it does

Defilade 0.1.261 animated most men on all processor cores. Smoothbore turns on the game's own switches that do the same for men in trenches, behind cover or carrying crates.

- Every animation stays.
- Battles are meant to play out exactly as without it. The game compared 17,150 poses with the ones made on a single core, and none differed because of the other cores.
- It doesn't touch graphics settings.
- It is made for online battles too, whether you host or join. The other players don't need it. Tried in two matches between two copies of the game on one PC, once with the mod only at the host and once only at the joining player. Both matches ran to the end without trouble. A match between two players over the internet hasn't been tried yet. To play online without it, press F9 and turn off "Also in online battles".

## What to expect

Nothing, with Defilade 0.1.275 or 0.1.277: the game does it by itself. These are the numbers from 0.1.261.

Measured on one PC in solo battles of 400 men (200 a side), with the mod switched on and off within the same battle. Window and battle ran in one program, as they do with DefiladeSE up to 1.2.1:

| Solo battle | Time for each step of the game |
|---|---|
| Trench battle | about 13% less (7 battles, likely between 8 and 17%) |
| Open ground | no clear gain (6 battles) |

A step is one drawn frame and the battle moments that belong to it. Your numbers will differ, and small battles gain little.

**If you host, your own picture should get smoother. The battle itself runs at the same speed, so orders don't arrive sooner.** Defilade usually runs a hosted battle in a second program. We measured a battle in a second program in two trench battles with about 400 men and 10 vehicles, without a second player:

- Your window needed about 16% less time for each picture (likely between 6 and 26%).
- The battle's speed didn't change by more than about 4% either way, which is as closely as we could measure.

The same goes for a solo battle that runs in a second program.

[All CPU fixes](CPU-FIXES.md) lists everything we built, tested or turned down, with what it saves and why.

## What it needs

- Defilade on Steam. Made for version 0.1.261. With 0.1.275 and 0.1.277 it has nothing to do. That was seen in the real game with 0.1.277: in three solo trench battles of 400 men with the mod, the game had the switches on by itself and Smoothbore changed nothing.
- [Defilade Script Extender (DefiladeSE)](https://www.nexusmods.com/defilade/mods/3), which loads mods. Smoothbore has run in the real game with 1.2.1 and 1.3.0.

**DefiladeSE 1.3.0 can run a solo battle in a second program,** which makes the window smoother. On its automatic setting it does that only if every mod you use says that it works that way, and Smoothbore does.

The mod is the folder [`smoothbore`](smoothbore), which goes into the game's `mods` folder. Under F9 you can switch it off and on. A change during a battle takes full effect with the next one, because the battle may run in a second program. If a game update removes something it needs, it stays off and says so in DefiladeSE's log.

## Together with Defilade FPS Optimizer

You can have [Defilade FPS Optimizer](https://www.nexusmods.com/defilade/mods/106) by P3LAY installed too. If both mods would change the same thing, Smoothbore leaves it to that one, and the rest of Smoothbore stays on. F9 has a switch for this.

- Compared with its versions 1.1.2 and 1.1.3: they change nothing that Smoothbore changes, so both run completely.
- Smoothbore looks into the version you really have each time. With one we haven't compared, it tells you once whether anything had to step back. It never refuses to run.
- Tried together with 1.1.3 in the real game, in a few short solo tries: no script errors. How much the two save together isn't measured.

If any other mod changes one of the same switches during a battle, Smoothbore stops using that part until the next battle.

## Ideas and questions

Open an [issue](https://github.com/NotInTheBand/Smoothbore-CPU-optimization-for-big-battles/issues). Your processor, the number of men and the kind of battle help most.

## Licence

Copyright (C) 2026 NotInTheBand. This mod is free software under the [GNU General Public License, version 3 only](LICENSE), like our [mod manager](https://github.com/NotInTheBand/Defilade-Mod-Manager) and [The Scenario Box](https://github.com/NotInTheBand/The-Scenario-Box). You can use, change and share it, as long as versions you share stay under the same licence and come with their source. It comes without any warranty.
