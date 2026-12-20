# Building CrysisRemasterediOS

From your own game files to an app on your iPhone.

## What you need

| | |
| --- | --- |
| **Mac** | Apple silicon, macOS 27.2 or later, about 40 GB free besides the game files |
| **Xcode** | 27.2 or 27.3, with its iOS platform (Xcode › Settings › Components) |
| **Tools** | [Homebrew](https://brew.sh), Python 3.12 or later |
| **iPhone** | iPhone 18 or later or iPhone Duo, iOS 27.2 or later, about 10 GB free, Developer Mode on |
| **Game** | Crysis Remastered for Switch, title ID `0100E66010ADE000`, from your own console |
| **Update** | Version **1.8.0** (`v524288`). The profile and the cheats are for this version |
| **Keys** | `prod.keys` from your own console |

`.xci`, `.nsp` and `.nsz` files all work. Put the game and its update in one folder with nothing else in it.

## 1. Get the tools

```sh
sudo xcode-select -s /Applications/Xcode.app
xcodebuild -downloadComponent MetalToolchain
brew install xcodegen zstd

git clone https://github.com/ibuhs/CrysisRemasterediOS.git
cd CrysisRemasterediOS
tools/setup.sh
```

`setup.sh` downloads NX 18 into `nx18/` at commit `dacdcda0`, applies the five patches, and makes a Python environment inside that folder. If your `python3` is older than 3.12, name a newer one: `PYTHON=/opt/homebrew/bin/python3 tools/setup.sh`.

`tools/test.sh` runs the engine tests for this port's changes. It takes about seven minutes and needs no game files.

## 2. Build

```sh
tools/build.sh ~/Games/Crysis ~/Games/prod.keys
```

The result is `local/CrysisRemastered.ipa`, 6 GB and not signed. The [cheats](CHEATS.md) are in it, all off. Put `NO_CHEATS=1` in front of the command to leave their list out.

For an iPad with an M3 or later, add `ipad` at the end. Only the iPhone build has been played.

## 3. Sign and install

The app needs two entitlements, because the game uses more memory and address space than iOS gives an app by default:

- **Increased Memory Limit**
- **Extended Virtual Addressing**

With a paid Apple Developer account, make an App ID with both, then a development profile for it and your phone:

```sh
IDENTITY="Apple Development: Your Name" \
PROFILE=~/Downloads/crysis.mobileprovision \
BUNDLE_ID=com.example.crysis \
DEVICE=<id from: xcrun devicectl list devices> \
tools/sign.sh
```

Leave `DEVICE` out to sign without installing. Use a cable if you can: it is faster than Wi-Fi. Delete `local/signed` afterwards to get the space back.

With AltStore, SideStore or another sideloading tool, use the IPA as it is and see NX 18's notes on the [Increased Memory Limit](https://github.com/kencalx/NX18#increased-memory-limit).

## 4. Play

Choose a language, press **+** at the autosave notice and again at the title, then **Campaign › New Game**. The opening lasts about four minutes before you can move.

## Testing on a Mac

```sh
tools/build.sh ~/Games/Crysis ~/Games/prod.keys mac
```

It prints the command that starts the game in a window. Don't run the Mac version while an iPhone build of the game is going.

## When something goes wrong

| What you see | What to do |
| --- | --- |
| `setup.sh` stops at a patch | Delete the `nx18` folder and run it again. The patches fit commit `dacdcda0` only |
| The build stops and names the Metal compiler | Select Xcode 27.2 or 27.3 with `xcode-select`, and install the Metal toolchain (step 1) |
| iOS closes the game | An entitlement is missing. Check the profile for both from step 3 |
| It stays at 30 FPS | The phone was hot when the game started. Close it, let the phone cool, start again ([why](FIXES.md#known-issue-a-hot-start-stays-at-30-fps)) |
| Start Game goes back to the menu | Patch 0002 is missing, or the profile lacks `local_sockets on` |
| A cheat does nothing | Check that the game is 1.8.0 |
| `No space left on device` while signing | Unpacking needs about 8 GB beside the IPA. Delete `local/signed` from an earlier try |

Still stuck? **[Ask on Discord](https://discord.gg/Y5zKSrMETU)**.
