<div align="center">

<img src="assets/banner.svg" alt="CrysisRemasterediOS: Crysis Remastered, native on iPhone" width="100%">

<br>

[![Discord](https://img.shields.io/badge/Discord-join%20us-5865F2?logo=discord&logoColor=white)](https://discord.gg/Y5zKSrMETU)
![Platform](https://img.shields.io/badge/platform-iOS%2027.2-black?logo=apple)
![CPU](https://img.shields.io/badge/CPU-native%20ARM64-blue)
![Graphics](https://img.shields.io/badge/graphics-Metal%204-orange)
![iPhone Duo](https://img.shields.io/badge/iPhone%20Duo%2C%20hot-30%20FPS-brightgreen)
![Mac](https://img.shields.io/badge/Mac-60%20FPS-brightgreen)
![Version](https://img.shields.io/badge/game-1.8.0-2fb894)

**The Nintendo Switch version of Crysis Remastered, as a native iPhone app.**<br>
The whole nanosuit, 13 built-in cheats, and no emulated CPU.

[Build it](docs/BUILDING.md) · [How every bug was fixed](docs/FIXES.md) · [Cheats](docs/CHEATS.md) · [Discord](https://discord.gg/Y5zKSrMETU) · [Crysis 2](https://github.com/ibuhs/cry2iOS) · [Crysis 3](https://github.com/ibuhs/CryiOS) · [More native iOS ports](https://github.com/ibuhs/NativeiOSPorts)

</div>

---

The Switch and the iPhone both run ARM64. [NX 18](https://github.com/kencalx/NX18) uses that: it rewrites the few instructions iOS refuses, stands in for the console's system, and draws the game with Metal. This repository adds Crysis Remastered to it. **Start Game** now starts the game, the 30 FPS limits are lifted, and the cheats work in a signed app.

> [!IMPORTANT]
> **Bring your own copy of the game.** There is no game code, art, sound or key in this repository. You build the app on your Mac from the game and update you dumped from your own console. Don't share the app you build: it contains your copy of the game.

## At a glance

| | |
| --- | --- |
| 🌴 **Frame rate** | A steady 30 FPS on an iPhone Duo that was already hot, 60 on a Mac. The Switch is limited to 30 |
| 🧪 **Cheats** | [13 of them](docs/CHEATS.md), in the in-game menu, all off at first |
| ✨ **Shaders** | All 11,822 are translated on your Mac, not on the phone |
| 🕹️ **Controls** | Game controllers, and NX 18's touch controls |
| 💾 **Memory** | 3.3 GB at most in the session below |
| 📦 **App size** | 6 GB |

## Performance

One sitting of 11 minutes on an iPhone Duo with a controller. All 13 cheats were on, and the phone was hot from the first second to the last:

| Stretch | Average | Dropped frames |
| --- | --- | --- |
| 8 minutes without a break | **30.0 FPS** | 28 of 14,389 |
| 2 more minutes, after a pause in another app | **29.8 FPS** | 5 of 3,600 |

On a Mac with an M5 Max, the menu and the first mission from the island to the first swim ran at **60 FPS**.

> [!TIP]
> **Start the game on a cool phone.** If the phone is hot when the game starts, the engine settles on 30 FPS and stays there, even after it has cooled down. Close the game, let the phone cool, and start it again. [Why this happens](docs/FIXES.md#known-issue-a-hot-start-stays-at-30-fps).

## What was fixed

Each problem is written up with its symptom, cause and test in **[docs/FIXES.md](docs/FIXES.md)**.

| | Problem | Cause | Patch |
| --- | --- | --- | --- |
| 1 | Start Game went straight back to the menu | The game talks to itself over the network, and the engine refuses all networking | [0002](patches/0002-local-sockets.patch) |
| 2 | 30 FPS | Two separate limits inside the game | [0005](patches/0005-crysis-profile.patch) |
| 3 | Almost no shaders found | CryEngine packs them in archives of its own kind | [0001](patches/0001-crysis-shader-caches.patch) |
| 4 | A freeze at Start Game | Two threads waiting for each other | [0005](patches/0005-crysis-profile.patch) |
| 5 | Cheats don't work on iPhone | Signed code can't be changed while it runs | [0003](patches/0003-built-in-cheats.patch) |
| 6 | A level change stayed on the loading screen | Threads that read files were never woken again | [0006](patches/0006-level-changes-and-locks.patch) |
| 7 | The game could close in the middle of play | The engine's locks were given back too early for the iPhone's processor | [0006](patches/0006-level-changes-and-locks.patch) |

### Start Game, in short

Choosing **Start Game** opened the first level's file, and a quarter of a second later the main menu was back. Nothing had crashed.

Crysis runs its single-player campaign as a server and a player in one program. They find each other through the network, at the address every computer uses for itself. NX 18 refuses every network call, so the player never reached its own server.

The fix is a tiny network that exists only **inside the app**. The server and the player can reach each other, and nothing can reach the outside.

## Inside Xenith

The game can also be built as a part of [Xenith](https://github.com/ibuhs/Xenith), with its library, drawn controllers and backups instead of an app of its own: [how to](https://github.com/ibuhs/Xenith/blob/main/switch/nx18/README.md).

## Getting started

**You need**

- an Apple silicon Mac on macOS 27.2 or later, with Xcode 27.2 or 27.3, [Homebrew](https://brew.sh) and Python 3.12 or later
- an iPhone 18 or later or an iPhone Duo, on iOS 27.2 or later (played on the Duo)
- your own dump of the game, its **1.8.0** update, and your console's `prod.keys`
- about 40 GB free on the Mac besides the game files, and 10 GB on the phone

```sh
brew install xcodegen zstd
git clone https://github.com/ibuhs/CrysisRemasterediOS.git
cd CrysisRemasterediOS

# get NX 18 and apply the patches
tools/setup.sh

# build local/CrysisRemastered.ipa
tools/build.sh ~/Games/Crysis ~/Games/prod.keys
```

Then sign and install it with your own Apple account. **[The build guide](docs/BUILDING.md)** has every step, the two entitlements the app needs, and what to do when something goes wrong.

## How it works

```mermaid
flowchart LR
  subgraph Mac["On your Mac"]
    A["Your game + 1.8.0 update"] --> B["Rewriter<br/>replaces what iOS refuses"]
    A --> C["Shader translator<br/>11,822 shaders to Metal"]
    B --> D["Signed app"]
    C --> D
  end
  subgraph Phone["On your iPhone"]
    D --> E["The game's own ARM64 code"]
    E --> F["System stand-in<br/>files, users, sound, input"]
    E --> G["NVN graphics on Metal 4"]
  end
```

| Part | Approach |
| --- | --- |
| **CPU** | The game's own machine code, run directly. Nothing is emulated and no JIT is needed |
| **GPU** | The Switch's NVN graphics calls are carried out with Metal; shaders are translated ahead of time |
| **System** | Reimplemented by NX 18: files, accounts, sound, input, fonts |
| **Network** | Only between the game's own threads, inside the app |
| **Cheats** | Small switches built into the game's code before signing, flipped from the in-game menu |

## In this repository

| Path | What it is |
| --- | --- |
| [patches/](patches) | Five patches for NX 18, one per topic, applied in order |
| [tools/](tools) | `setup.sh`, `build.sh`, `sign.sh` and `test.sh` |
| [mods/](mods) | The cheat list the app is built with |
| [docs/BUILDING.md](docs/BUILDING.md) | From a new Mac to the beach |
| [docs/FIXES.md](docs/FIXES.md) | Every problem, its cause, its fix and how it was checked |
| [docs/CHEATS.md](docs/CHEATS.md) | What each cheat does |
| `nx18/`, `local/` | The engine and your private builds. Ignored by git |

## Community

Questions, builds and other ports: **[join the Discord](https://discord.gg/Y5zKSrMETU)**. Found a bug? Open an issue with your device, what you did, and the log from the in-game menu › **Share log**.

## Credits

- **[NX 18](https://github.com/kencalx/NX18)** by kencalx and contributors: the engine this port runs on.
- **[NXNative](https://github.com/seedds/nxnative)** by seedds and contributors: the project NX 18 is built on, and the source of the first Crysis Remastered profile and of the reader for CryEngine's shader archives.
- The author of the public Switch cheat list for 1.7.0 that the built-in cheats started from.

## License

The patches change NX 18, which is under the MIT License. They are offered under the same terms, and its [notice](third-party/NX18-LICENSE) is included.

Crysis Remastered belongs to Crytek and its licensors. This is an unofficial fan project. It is not affiliated with or endorsed by Crytek, Saber Interactive, Nintendo or Apple.
