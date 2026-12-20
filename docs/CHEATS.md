# Cheats

13 cheats are built into the app, all off at first. Open the in-game menu › **Cheats** and turn on what you want.

| Nanosuit and health | |
| --- | --- |
| Infinite Health | You lose no health. Enemies still do |
| Infinite Suit Energy | The suit stays charged |
| No Fall Damage | |
| Melee Damage x10 | |
| Infinite Night Vision | Its battery doesn't run down |

| Weapons | |
| --- | --- |
| Infinite Ammo, No Reload | Has an **on** and an **off** entry |
| 999 Rounds in the Weapon | |
| Grenades and Spare Ammo Stay at 10 | |
| Carry Any Number of Weapons | Has an **on** and an **off** entry |

| Movement | |
| --- | --- |
| Double Speed | |
| Super Jump | Higher jumps in strength mode |
| Moon Jump | While you hold **B** |

| Progress | |
| --- | --- |
| Unlock All Missions | Has an **on** and an **off** entry |

**On and off entries.** These three set an option of the game itself, which stays as it is when you turn the cheat off in the menu. To undo one, turn its **on** entry off and its **off** entry on. Never leave both on.

## Why they work on an iPhone

A cheat file normally overwrites the game's instructions, which iOS forbids. Here the choice is already in the game's code, and the cheat only flips a switch that it reads. [How it's done](FIXES.md#5-cheats-in-signed-code).

They are for version **1.8.0** only. To build without the list, put `NO_CHEATS=1` in front of `tools/build.sh`. The switches then stay off and the game runs its own instructions.
