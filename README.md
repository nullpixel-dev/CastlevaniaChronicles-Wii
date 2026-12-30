# Castlevania Chronicles on the Wii

Konami's 2001 PlayStation game, the remake of the 1993 X68000 Castlevania, as a native Wii program. It is not an emulator: the game's own PlayStation code is translated into C++ from your disc and compiled for the Wii, and the Wii's graphics chip draws the picture.

* **Original Mode and Arrange Mode**, all eight stages, with the movies and music from your disc
* **Fills the whole screen**, in 240p, 480i or 480p, with no bars at the sides
* **No frame is ever skipped**
* **Saves** to an ordinary PlayStation memory card file, so saves can be moved to and from emulators
* Wii Remote, Nunchuk, Classic Controller and GameCube pad

**There is no game data here.** You need your own disc, the US release (SLUS-01384). Nothing made from the disc is here either: no translated code, no pictures, no sounds.

## Where it stands

It builds for the Wii, and is waiting for its first play on a real one. So far it has been tested on a computer:

| | |
|---|---|
| Original Mode | all eight stages start and play; not yet played from start to end |
| Arrange Mode | stages 1, 2, 5, 6 and 8 start and play; 3, 4 and 7 not tried yet |
| Opening movie, map, credits, pause, game over and continue | work |
| Saving | works |
| Loading a save, the bosses, the interview movie | not tried yet |
| Speed on a Wii | not measured yet |

If something goes wrong, open an issue and attach `cps2/cvchron.log` from your card or stick.

## Build it

You need:

* devkitPPC with libogc and libfat (devkitPro's `wii-dev` group)
* Python 3
* the disc as a `.bin` with 2352 bytes a sector (the usual `.bin` and `.cue`), 528,313,296 bytes, MD5 `242a8ba6c3231089b59e9504a58b645f`

```sh
sh setup.sh "/path/to/Castlevania Chronicles (USA).bin"
make
```

`setup.sh` checks the disc's program and writes the translated code into `work/gen`. `make` gives you `build/boot.dol`.

## Run

1. Copy the disc's `.bin` to your SD card or USB stick, into the folder `cps2/cvchron/`. The folder is called `cps2` because this port shares it with our other games.
2. Copy `build/boot.dol` to the same card or stick as `apps/cvchron/boot.dol`.
3. Start it from the Homebrew Channel.

Games are saved to `cps2/cvchron.mcr`, a memory card file as emulators keep one. It writes `cps2/cvchron.log`, with timing every 300 frames.

The picture is 240p unless `cps2/cps2.cfg` has a line `video=480i` or `video=480p` (component cable only).

### Controls

| | Classic Controller, GameCube | Wii Remote held sideways | With a Nunchuk |
|---|---|---|---|
| Jump | B | 2 | A |
| Whip | Y or A | 1 or B | B or Z |
| Other weapon | UP + whip | UP + whip | UP + whip |
| Pause | START / PLUS | PLUS | PLUS |
| Leave | HOME (GameCube: L + R + START) | HOME | HOME |

## How it works

| File | What it does |
|---|---|
| `tools/setup.py` | Takes the program and its eleven later pieces of code off the disc |
| `tools/recomp_mips.py`, `find_mips.py` | Find the code and turn it into C++ |
| `runtime/` | What the translated code runs on |
| `machine/psx.cpp` | The PlayStation around it: BIOS calls, disc, timers, controllers, memory card |
| `machine/psx_gpu.cpp`, `psx_spu.cpp`, `psx_mdec.cpp` | Its picture, sound and movie chips |
| `machine/psx_scene.cpp` | Turns what the game draws into runs of quads for the Wii's chip |
| `wii/gx_psx.cpp` | Draws those with GX |
| `wii/main_psx.cpp` | Start-up, disc reading, controls, sound, log |
| `port/` | The game with no window, for a computer, with an interpreter to check the translation against |

The files in `machine/` have no Wii code in them, so they are the ones to read for other ports.

`sh tools/build_host.sh OUT` builds the test program. With `--scene` it draws every frame twice, as the PlayStation does and as the Wii will, and counts the pixels that differ. In the runs made so far no frame differs by more than 39 pixels, out of 61,440. The translated code and the interpreter gave the same memory and the same picture for 9,000 frames.

## Things worth knowing

* **All eleven pieces of code load at the same address**, 0x80100000. Each starts with its own number, so what is in memory can always be told.
* **Music is streamed into the sound chip**, half a buffer at a time, each time the chip reaches a marked address. Without that interrupt the game waits for ever on a black screen once a mode is chosen.
* **The background tiles are drawn exactly.** The game gives a tile 32 pixels wide only 31 texels, which on a PlayStation doubles one column of each and loses another. Here each texel is drawn once (`Psx::whole`).
* **The screen changes size**: 512 x 480 for the first logo, 320 x 240 for the menus and movies, 256 x 240 in play. All fill the TV's width.
* **A PlayStation leaves out very large triangles**, and stage 3 relies on it.

## Known limits

* Only the US disc works. The Japanese and European ones do not.

## Credits

* **Martin Korth**, [PSX specifications](https://problemkaputt.de/psx-spx.htm): how the console works.
* **Spicywonda**, [castlevania-chronicles-recomp](https://github.com/Spicywonda/castlevania-chronicles-recomp): that PC project's notes told where the game's pieces of code are and what trips it up. None of its code is here.
* **devkitPro**: devkitPPC, libogc and libfat.

The code is GPL-3.0-only, see `LICENSE`. Put together with AI help.

Castlevania belongs to Konami. This project is not connected with or endorsed by Konami or Sony.
