# How Crysis Remastered was brought to the iPhone

What each problem looked like, why it happened, what fixed it, and how that was checked. The fixes are in [patches/](../patches), made against [NX 18](https://github.com/kencalx/NX18) commit `dacdcda0` (its `x3-preview` branch).

| | |
| --- | --- |
| Game | Crysis Remastered, `0100E66010ADE000`, update 1.8.0 (`v524288`) |
| Engine | Saber Interactive's Switch version of CryEngine, with NVN graphics |
| Starting point | This branch of NX 18 had no profile for the game. The first one, and the shader reader, come from [NXNative](https://github.com/seedds/nxnative) |

**Contents:** [1 Start Game](#1-start-game-went-back-to-the-menu) · [2 60 FPS](#2-from-30-to-60-fps) · [3 Shaders](#3-almost-no-shaders-were-found) · [4 The freeze](#4-a-freeze-at-start-game) · [5 Cheats](#5-cheats-in-signed-code) · [6 The Mac version](#6-the-mac-version) · [7 Shared fixes](#7-fixes-shared-with-other-games) · [8 The loading screen](#8-a-level-change-that-never-ended) · [9 Ending threads](#9-two-threads-that-could-block-each-other-at-a-level-change) · [10 Locks](#10-a-crash-in-play-locks-given-back-too-early) · [Known issue](#known-issue-a-hot-start-stays-at-30-fps)

## 1. Start Game went back to the menu

- **Symptom:** Start Game opens the first level's `level.pak`, reads none of the level, and is back in the main menu a quarter of a second later. No crash and no error.
- **Cause:** CryEngine runs a single-player game as a server and a client in one program. Its network thread also wakes itself through two UDP sockets at 127.0.0.1. NX 18 fails every socket call, as on a console without a network. The engine was left without a network manager, and the client never reached its server.
- **Fix:** UDP sockets that exist only inside the app (`dm/host/net_local.inc`). A message sent to 127.0.0.1 goes into a queue in memory. No socket of iOS is opened, and any other address still fails. It is a profile setting, `local_sockets on`, so other games are not affected.
- **Checked by:** `t_net_local`, and `t_net_local_off` for games without the setting.
- **Patch:** [0002](../patches/0002-local-sockets.patch)

## 2. From 30 to 60 FPS

Two limits sit on top of each other, so lifting only one looks like a failure:

| Menu on a Mac | |
| --- | --- |
| As shipped | 30.0 FPS |
| Frame limiter lifted | 45.4 FPS |
| Render thread's pause shortened too | **60.0 FPS** |

- **Frame limiter:** it reads `sys_maxfps`, which the game's `console_nx.cfg` sets to 30. The limiter now uses 60 wherever that setting asks for a limit. The file stays as it is.
- **Render thread:** it waits until 22 ms have passed since the previous frame. That is now 16.5 ms.
- **Game speed:** unchanged. NXNative timed two stretches of the opening: 51.96 and 113.89 seconds at 30 FPS, 51.97 and 113.66 at 60.
- **Patch:** [0005](../patches/0005-crysis-profile.patch)

## 3. Almost no shaders were found

- **Symptom:** the build reports that nearly every `.pak` file can't be read.
- **Cause:** there are two. The archives spell their file names with `/` in one place and `\` in another, which a strict zip reader refuses. And the shaders inside are packed again, in a format of CryEngine's own.
- **Fix:** the shader splitter accepts the two spellings and unpacks CryEngine's format. It finds 11,822 shaders.
- **Worth knowing:** eight terrain tiles in the game's archives have a wrong checksum. The game's files match Nintendo's own hashes, so the tiles were shipped like that. They hold no shaders, and the build skips them.
- **Checked by:** `test_split_cpck`.
- **Patch:** [0001](../patches/0001-crysis-shader-caches.patch)

## 4. A freeze at Start Game

- **Symptom:** the picture stops for good when you choose Start Game. It was seen once, on a Mac, with the menu still at 30 FPS.
- **Cause:** the menu is a Flash movie with a lock. The main thread held the lock, ran the button's script, and waited there for the render thread. The render thread was waiting for the same lock.
- **Fix:** the render thread now gives up after 100 ms and leaves out that one drawing of the menu.
- **Checked by:** running the new code in an emulator, with the lock free at once, after 1, 37 and 99 tries, and never. Four fresh starts in a row then reached the level on a Mac. The freeze itself could not be brought back on purpose.
- **Patch:** [0005](../patches/0005-crysis-profile.patch)

## 5. Cheats in signed code

- **Problem:** most cheats replace instructions of the game. iOS doesn't let a signed app change its own code while it runs.
- **Fix:** the change is made before signing. Each of the 11 places jumps to a small piece of code that looks at a switch: off, it does exactly what the game did; on, what the cheat wants. The in-game menu sets the switches.
- **Only for you:** the public health and energy cheats reach every character in the game. Here both ask first whether the character is the player.
- **Checked by:** running every place in an emulator, off and on, for the player and for someone else. `t_cheats` covers the switches.
- **Patches:** [0003](../patches/0003-built-in-cheats.patch) for the engine, [0005](../patches/0005-crysis-profile.patch) for the 11 places

What each one does: [CHEATS.md](CHEATS.md).

## 6. The Mac version

- **A crash at startup, on the Mac only:** CryEngine hides a counter in the upper bits of its memory addresses, which works only if the addresses are small. The profile setting `mem_39bit on` keeps the game's memory low enough.
- **The build stopped in the menu's SwiftUI code,** because a compiler plug-in couldn't be found. The Makefile now names the plug-in folder of the selected Xcode.
- **Patches:** [0004](../patches/0004-shared-engine-fixes.patch) and [0005](../patches/0005-crysis-profile.patch)

## 7. Fixes shared with other games

Patches 0003 and 0004 also carry the engine fixes from [HogwartsiOS](https://github.com/ibuhs/HogwartsiOS): clear Opus voices, and no white flashes from pixels outside a lowered view or from leftover data in new textures. Crysis did not need them, but the app was built and played with them.

## 8. A level change that never ended

- **Symptom:** the loading screen stayed for good on the way into Recovery, with its hints still changing. Seen on an iPhone, and in 4 of 6 tries on a Mac.
- **Cause:** the threads that read files stop while more than 10 MB waits to be unpacked, and only a *new* request wakes them again. The main thread was waiting for a file already on their list and sent no new one, so nobody moved.
- **Fix:** while requests are waiting, those threads look again every 5 ms.
- **Checked by:** nine level changes into Recovery on a Mac, all finished, four of them with the limit lowered to 1 MB.
- **Patch:** [0006](../patches/0006-level-changes-and-locks.patch)

## 9. Two threads that could block each other at a level change

- **Symptom:** a level change stays black for good. Seen in [Crysis 2 Remastered](https://github.com/ibuhs/Crysis2RemasterediOS); this game has the same code, but never did it in normal play.
- **Cause:** two threads end at the same time. One waits for the other while holding the list of ended threads, which the other still needs, because a thread that deletes itself runs the ending function twice.
- **Fix:** the second run, which has nothing left to do, is left out.
- **Checked by:** holding one of the threads back for 3 seconds on a Mac. Without the fix the first level change never ended; with it, three in a row did.
- **Patch:** [0006](../patches/0006-level-changes-and-locks.patch)

## 10. A crash in play: locks given back too early

- **Symptom:** the game closed in the middle of play on an iPhone.
- **Cause:** CryEngine takes a lock properly but gives it back with an ordinary write. On the iPhone's processor another core may see that write *before* the data the lock protects; the Switch's processor did not show it. The engine's memory allocator could then hand the same block to two threads, and one overwrote the other.
- **Fix:** every such write now waits behind a memory barrier: 774 places in 228 functions, found by [`lock_release.py`](../patches/0006-level-changes-and-locks.patch). The build stops if it finds a different number.
- **Checked by:** running the game's own allocator on a Mac from 2 to 6 threads. Without the barriers a block went to two owners within seconds in every run, with them never, in runs of 10 seconds.
- **Patch:** [0006](../patches/0006-level-changes-and-locks.patch)

These fixes were made for the game [inside Xenith](https://github.com/ibuhs/Xenith/blob/main/switch/nx18/README.md) on an iPhone Duo. The patch here gives the same game code, byte for byte; the separate app has not been played with it yet.

## Known issue: a hot start stays at 30 FPS

- **Symptom:** the game runs at exactly 30.0 FPS for a whole session, although the graphics chip has time to spare in the menus.
- **When:** the phone is already hot when the game starts.
- **Cause:** found in a phone's log and in the code. On a hot phone NX 18 first lowers the screen to 40 pictures a second. The game then arrives at an even 30, and NX 18 takes it for a game that wants 30 (`self-paced 30 fps cadence detected`). It sets the screen to 30 as well. To go back up, it would have to see more than 30 pictures a second, which a screen at 30 can't show.
- **What to do:** close the game, let the phone cool down, and start it again.
