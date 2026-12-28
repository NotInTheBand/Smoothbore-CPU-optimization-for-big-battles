Smoothbore for Defilade
=======================

CPU optimization for big battles.

Lowers the processor load of big solo battles by using more of your processor's cores.
It doesn't touch graphics settings, and it doesn't change how a battle plays.

DEFILADE NOW DOES THIS BY ITSELF. Since its update of 25 December 2026 (seen in 0.1.275 and 0.1.277), the game
has the same switches on without any mod. Smoothbore notices that, changes nothing and says so in DefiladeSE's
log. So with an up-to-date game it currently brings you nothing. All numbers below are from Defilade 0.1.261.


What it does
------------
Defilade 0.1.261 animated most men on all processor cores. This mod turns on the game's own switches that do
the same for men in trenches, behind cover or carrying crates.
Every animation stays.

ALL-CPU-FIXES.txt lists every fix we built or turned down, with what it saves and why.


What to expect
--------------
Measured on one PC in solo battles of 400 men, with the mod switched on and off within the same battle.
Window and battle ran in one program, as they do with DefiladeSE up to 1.2.1:

- Trench battle: 13% less time for each step of the game (7 battles, likely range 8 to 17%).
- Open ground: no clear difference.

Your numbers will differ. Small battles gain little.

If you host, your own picture should get smoother. The battle itself runs at the same speed, so orders
don't arrive sooner. Defilade usually runs a hosted battle in a second program. Measured that way in two
trench battles with about 400 men and 10 vehicles, but no second player: your window needed about 16% less
time for each picture (likely range 6 to 26%), and the battle's speed didn't change by more than about 4%
either way. The same goes for a solo battle that runs in a second program.


Installing
----------
1. Install DefiladeSE: https://www.nexusmods.com/defilade/mods/3
2. Put the folder "smoothbore" into the game's "mods" folder.
3. It works from the next battle on. Press F9 to turn it off or on.
   A change during a battle takes full effect with the next one.

To remove it, delete the folder.


Good to know
------------
- It is made for online battles too, whether you host or join. The other players don't need it.
  Tried in two matches between two copies of the game on one PC, not yet between two players over
  the internet. To play online without it, press F9 and turn off
  "Also in online battles".
- It writes nothing into saved battles. Saving and loading worked (one try each with 22 and 300 men).
- You can use Defilade FPS Optimizer by P3LAY too. Where both change the same thing, Smoothbore leaves it
  to that mod (there is a switch under F9). Its versions 1.1.2 and 1.1.3 change nothing that Smoothbore
  changes. With another version, Smoothbore looks and tells you once. Tried together with 1.1.3 in the
  real game, in a few short solo tries.
- It has run in the real game with DefiladeSE 1.2.1 and 1.3.0.
- DefiladeSE 1.3.0 can run a solo battle in a second program, which makes the window smoother. On its automatic
  setting it does that only if every mod you use says that it works that way, and Smoothbore does.
- If a game update removes something it needs, it stays off and says so in DefiladeSE's log.
- Made for Defilade 0.1.261. With 0.1.275 and 0.1.277 it has nothing to do (tried outside the game, not in it yet).
- Free software under the GNU GPL, version 3 only. The text is in LICENSE.
