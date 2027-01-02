{ lib
, stdenv
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libx11
, libxrandr
, libnotify
, p7zip
, util-linux
, xdotool
, xwayland
, zenity
, fluidsynth
, soundfont-generaluser-gs
  # Where the game is kept, e.g. "$HOME/Games/LegacyOfFlan".
  # null: ~/.local/share/legacy-of-flan
, gameFolder ? null
}:

let
  wrapperArgs = [
    "--set" "LEGACYOFFLAN_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool xwayland zenity fluidsynth
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export LEGACYOFFLAN_DIR="''${LEGACYOFFLAN_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "legacy-of-flan";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./legacy-of-flan ./icon.png ./frame.c ./cover.c ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -shared -fPIC -o frame.so frame.c -ldl
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "legacy-of-flan";
      desktopName = "Legacy of Flan";
      comment = "In the beginning, there was flan";
      exec = "legacy-of-flan choose";
      icon = "legacy-of-flan";
      categories = [ "Game" ];
      startupWMClass = "legacy of flan.exe";
      actions.full = { name = "Play in Full Screen"; exec = "legacy-of-flan play"; };
      actions.window = { name = "Play in a Small Window"; exec = "legacy-of-flan window"; };
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 legacy-of-flan $out/bin/legacy-of-flan
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/legacy-of-flan.png
    install -Dm755 frame.so $out/libexec/legacy-of-flan/frame.so
    install -Dm755 cover $out/libexec/legacy-of-flan/cover
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/legacy-of-flan ${lib.escapeShellArgs wrapperArgs} --set LEGACYOFFLAN_FRAME $out/libexec/legacy-of-flan/frame.so --set LEGACYOFFLAN_COVER $out/libexec/legacy-of-flan/cover --set LEGACYOFFLAN_SOUNDFONT ${soundfont-generaluser-gs}/share/soundfonts/GeneralUser-GS.sf2
  '';

  meta = {
    description = "Setup and launcher for Legacy of Flan (2003) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/legacy-of-flan";
    license = lib.licenses.mit;
    mainProgram = "legacy-of-flan";
    platforms = [ "x86_64-linux" ];
  };
}
