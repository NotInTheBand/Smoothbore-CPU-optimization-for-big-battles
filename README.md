# Smoothbore

**CPU optimization for big battles in Defilade.** A mod that uses more of your processor's cores. Its gain was measured in solo battles.

> **Still being tested.** There is no download yet. It hasn't been tried in a real online match. Saving and loading worked with 22 and with 300 men, but only one try each, so keep a copy of a saved war you care about.

## What it does

Defilade already animates most men on all processor cores. Smoothbore turns on the game's own switches that do the same for men in trenches, behind cover or carrying crates.

- Every animation stays.
- Battles are meant to play out exactly as without it. The game compared 17,150 poses with the ones made on a single core, and none differed because of the other cores.
- It doesn't touch graphics settings.
- It is made for online battles too, whether you host or join. The other players don't need it. A real online match hasn't been tried yet. To play online without it, press F9 and turn off "Also in online battles".

## What to expect

Measured on one PC in solo battles of 400 men (200 a side), with the mod switched on and off within the same battle:

| Solo battle | Time for each step of the game |
|---|---|
| Trench battle | about 13% less (7 battles, likely between 8 and 17%) |
| Open ground | no clear gain (6 battles) |

A step is one drawn frame and the battle moments that belong to it. Your numbers will differ, and small battles gain little.

**Hosting a match: don't expect a faster battle.** Defilade usually runs a hosted battle in a second program, which this mod probably doesn't speed up. At best your own picture gets smoother. Because both programs share the processor, it could also slow the battle a little. That hasn't been measured yet.

[All CPU fixes](CPU-FIXES.md) lists everything we built, tested or turned down, with what it saves and why.

## What it needs

- Defilade on Steam. Made for version 0.1.261.
- [Defilade Script Extender (DefiladeSE)](https://www.nexusmods.com/defilade/mods/3), which loads mods.

The mod is the folder [`smoothbore`](smoothbore), which goes into the game's `mods` folder. Under F9 you can switch it off and on. If a game update removes something it needs, it stays off and says so in DefiladeSE's log.

## Ideas and questions

Open an [issue](https://github.com/NotInTheBand/Smoothbore-CPU-optimization-for-big-battles/issues). Your processor, the number of men and the kind of battle help most.

## Licence

Copyright (C) 2026 NotInTheBand. This mod is free software under the [GNU General Public License, version 3 only](LICENSE), like our [mod manager](https://github.com/NotInTheBand/Defilade-Mod-Manager) and [The Scenario Box](https://github.com/NotInTheBand/The-Scenario-Box). You can use, change and share it, as long as versions you share stay under the same licence and come with their source. It comes without any warranty.
