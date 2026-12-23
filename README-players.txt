Smoothbore for Defilade
=======================

CPU optimization for big battles.

Lowers the processor load of big solo battles by using more of your processor's cores.
It doesn't touch graphics settings, and it doesn't change how a battle plays.


What it does
------------
Defilade already animates most men on all processor cores. This mod turns on the game's own switches that do
the same for men in trenches, behind cover or carrying crates.
Every animation stays.

ALL-CPU-FIXES.txt lists every fix we built or turned down, with what it saves and why.


What to expect
--------------
Measured on one PC in solo battles of 400 men, with the mod switched on and off within the same battle:

- Trench battle: 13% less time for each step of the game (7 battles, likely range 8 to 17%).
- Open ground: no clear difference.

Your numbers will differ. Small battles gain little.

Hosting a match: don't expect a faster battle. Defilade usually runs a hosted battle in a second program,
which this mod probably doesn't speed up. At best your own picture gets smoother. Because both programs
share the processor, it could also slow the battle a little. That hasn't been measured yet.


Installing
----------
1. Install DefiladeSE: https://www.nexusmods.com/defilade/mods/3
2. Put the folder "smoothbore" into the game's "mods" folder.
3. It works from the next battle on. Press F9 to turn it off or on.

To remove it, delete the folder.


Good to know
------------
- It is made for online battles too, whether you host or join. The other players don't need it.
  A real online match hasn't been tried yet. To play online without it, press F9 and turn off
  "Also in online battles".
- It writes nothing into saved battles. Saving and loading worked (one try each with 22 and 300 men).
- You can use Defilade FPS Optimizer by P3LAY too. Where both change the same thing, Smoothbore leaves it
  to that mod (there is a switch under F9). Its versions 1.1.2 and 1.1.3 change nothing that Smoothbore
  changes. With another version, Smoothbore looks and tells you once. Not tried together in the real game yet.
- If a game update removes something it needs, it stays off and says so in DefiladeSE's log.
- Made for Defilade 0.1.261.
- Free software under the GNU GPL, version 3 only. The text is in LICENSE.
