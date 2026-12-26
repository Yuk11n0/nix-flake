# Modeled after nellokudo/lazer-tweaks
# stores the appimage in ~/.local/share/lazertweaks and allows in-game updater replacing itself.
# Nix only provides this launcher and its desktop entry, so
# `nix flake update` doesn't touch osu!. Needs programs.appimage (gaming.nix).
{
  coreutils,
  curl,
  fetchurl,
  makeDesktopItem,
  symlinkJoin,
  writeShellScriptBin,
}:
let
  launcher = writeShellScriptBin "osu-lazer" ''
    dir="''${XDG_DATA_HOME:-$HOME/.local/share}/lazertweaks"
    appimage="$dir/osu.AppImage"
    unpacked="''${XDG_CACHE_HOME:-$HOME/.cache}/appimage-run"

    # First run: fetch the Tachyon build. After that the game updates itself.
    if [ ! -e "$appimage" ]; then
      mkdir -p "$dir"
      ${curl}/bin/curl -fL -o "$appimage.part" \
        https://github.com/ppy/osu/releases/download/2026.1223.0-tachyon/osu.AppImage || exit 1
      mv "$appimage.part" "$appimage"
      chmod +x "$appimage"
    fi

    # appimage-run unpacks each version into $unpacked/<sha256>. After an
    # update, delete the copy of the previous version.
    hash=$(${coreutils}/bin/sha256sum "$appimage" | ${coreutils}/bin/cut -d' ' -f1)
    old=$(cat "$dir/unpacked-hash" 2>/dev/null)
    case "$old" in
      "" | "$hash" | *[!0-9a-f]*) ;;
      *) rm -rf "$unpacked/$old" ;;
    esac
    echo "$hash" > "$dir/unpacked-hash"

    # lazer-tweaks settings. Anything already set in the environment wins.
    [ -n "$PIPEWIRE_ALSA" ] || export PIPEWIRE_ALSA='{ alsa.period-bytes=1024 alsa.periods=3 }'
    [ -n "$WAYLAND_DISPLAY" ] && export SDL_VIDEODRIVER="''${SDL_VIDEODRIVER:-wayland}"
    export SDL_VIDEO_DOUBLE_BUFFER="''${SDL_VIDEO_DOUBLE_BUFFER:-1}"

    # Runs through appimage-run (programs.appimage.binfmt in gaming.nix).
    exec "$appimage" "$@"
  '';

  desktopItem = makeDesktopItem {
    name = "osu-lazer";
    desktopName = "osu!";
    exec = "osu-lazer %u";
    icon = fetchurl {
      url = "https://raw.githubusercontent.com/ppy/osu/26da75ecfbb6a928b057c1286d04b54179a11dc7/assets/lazer.png";
      hash = "sha256-MM9N8/12AGsIoLy2oyX7L9z2pDcfdwAdo8OMvOhxvVE=";
    };
    categories = [ "Game" ];
    mimeTypes = [
      "application/x-osu-beatmap-archive"
      "application/x-osu-skin-archive"
      "application/x-osu-beatmap"
      "application/x-osu-replay"
      "x-scheme-handler/osu"
    ];
  };
in
symlinkJoin {
  name = "osu-lazer";
  paths = [
    launcher
    desktopItem
  ];
}
