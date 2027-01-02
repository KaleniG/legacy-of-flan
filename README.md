<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Legacy of Flan</h1>

*Legacy of Flan* (2003) by Scott Cawthon is a role-playing game about small creatures made of
pudding. This runs the Windows version on Linux with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `Legacy of Flan.7z`. It is not in the git repository; the zip version of this
project has it, unpacked, in the folder `Game`.

| File | SHA-256 |
| --- | --- |
| `Legacy of Flan.exe` | `d867cf18887632f5f0a6993c88f7ca7575853b335a653c5ec9641d96003e2afd` |
| `cncs232.dll` | `a8cdc480fe734dab644006031c7d8edc2cbb6db12943d32d3bb2a5db8098d18e` |

Also about 0.4 GB of disk space.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/legacy-of-flan -- install ~/Downloads/"Legacy of Flan.7z"
nix run github:KaleniG/legacy-of-flan
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.legacy-of-flan = {
  url = "github:KaleniG/legacy-of-flan";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.legacy-of-flan.nixosModules.default ];
programs.legacy-of-flan.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.legacy-of-flan.homeManagerModules.default ];
programs.legacy-of-flan.enable = true;
```

Rebuild, then install the game itself once:

```sh
legacy-of-flan install ~/Downloads/"Legacy of Flan.7z"
```

After that, *Legacy of Flan* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.legacy-of-flan = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/LegacyOfFlan"
                      # null: ~/.local/share/legacy-of-flan
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.legacy-of-flan`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 7zip xdotool gcc libx11-dev xwayland libxrandr-dev zenity fluidsynth fluid-soundfont-gm
```

Then, in the folder with this README:

```sh
./legacy-of-flan install    # with the file or a folder behind it, if it is somewhere else
./legacy-of-flan menu       # adds it to your app menu
./legacy-of-flan            # starts it
```

## Fedora

```sh
sudo dnf install wine 7zip xdotool gcc libX11-devel xorg-x11-server-Xwayland libXrandr-devel zenity fluidsynth fluid-soundfont-gm
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine 7zip xdotool gcc libx11 xorg-xwayland libxrandr zenity fluidsynth soundfont-fluid
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `7z` (or `bsdtar`) for the archive,
`xdotool`, `gcc` with the headers of X11, `Xwayland`, `zenity`, `fluidsynth` with a sound font. Then
use the same three commands as for [Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Unpack the file and start `Legacy of Flan.exe`. Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

**Keys.** Arrow keys move, Enter goes on in menus and texts; Shift and Ctrl are the usual keys for
actions in games made with this engine. In many of them, Ctrl + Y opens a window where you can
choose other keys or a gamepad. Escape or Alt + F4 leaves the game.

**Full screen or a small window:** the game asks when it starts. To skip the question, right-click
the game in the app menu, or run `legacy-of-flan play` or `legacy-of-flan window`. The game's
picture has 800x600 points, and the window shows it half as large again; for another size, put it
behind, for example `legacy-of-flan window 1000x750`. The window needs a desktop with Wayland.

All commands:

```
legacy-of-flan                  start the game; asks whether to use full screen or a window
legacy-of-flan play             start it in full screen
legacy-of-flan window [SIZE]    start it in a window, 1200x900 if you don't say how large
legacy-of-flan install [FILE]   set everything up
legacy-of-flan menu             add the game to the app menu (not needed on NixOS)
legacy-of-flan status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/legacy-of-flan`; to keep it somewhere else,
set `LEGACYOFFLAN_DIR` to that folder, or `gameFolder` on [NixOS](#nixos). To remove everything,
delete that folder and, if you used `menu`, also
`~/.local/share/applications/legacy-of-flan.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/legacy-of-flan.png`.

## How it works

The game gets a Wine folder of its own. It is not changed in any way.

**Full screen.** The game switches the screen to a small resolution. With Wine's setting
`EmulateModeset`, Wine enlarges the picture instead, and the real screen stays as it is.

**The small window.** The game itself only knows full screen. For the window, it gets an X server of
its own (`Xwayland`), which is that window: the game fills its screen as always, and that is just
the window. `frame.c` gives the window the name and icon of the game, and keeps its size.

**While it starts,** the game shows a small window and white areas before its picture. `cover.c`, a
small program, keeps the screen black until the picture is there.

**A screen of its own.** Wine draws the enlarged picture of this game at the left edge of the
screen, but the mouse acts as if it was in the middle. So the script starts the game in an X server
of its own (`Xwayland`, in full screen), where it can move the window to the middle. This needs a
desktop with Wayland; elsewhere, the game starts without it.

**The music.** It is MIDI: only notes, no sound. Windows has a synthesizer that plays them, Wine
doesn't. So the script starts [FluidSynth](https://www.fluidsynth.org) together with the game. The
instruments come from a sound font: with Nix, that is [GeneralUser
GS](https://schristiancollins.com/generaluser.php), elsewhere the one of your system, so the music
may sound a bit different there.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/legacy-of-flan/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.
- GeneralUser GS, which only the Nix package uses: © S. Christian Collins, under
  [its own free license](https://github.com/mrbumpy409/GeneralUser-GS/blob/main/documentation/LICENSE.txt).

`./make-zip "Legacy of Flan.7z"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
