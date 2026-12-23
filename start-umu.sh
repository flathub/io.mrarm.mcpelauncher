#!/usr/bin/bash
set -e

PROTON_NAME="GE-Proton-11-19-5-g775c5f2d-x-api-devel"
PROTON_SRC="/app/share/mcpelauncher/gdk/$PROTON_NAME"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
# /run/parent is auto mounted for flatpak nested sandbox
PROTON_DEST="/run/parent/$PROTON_SRC"

# PROTON_DEST must not be a symlink itself, then just symlink all host umu demands
mkdir -p "$PROTON_DEST"
ln -s "$PROTON_SRC"/proton "$PROTON_DEST"/proton || :
ln -s "$PROTON_SRC"/compatibilitytool.vdf "$PROTON_DEST"/compatibilitytool.vdf || :
ln -s "$PROTON_SRC"/toolmanifest.vdf "$PROTON_DEST"/toolmanifest.vdf || :

# workaround in very early testing to always have the env var set
export WINE_EXE_FILE_MAP="${WINE_EXE_FILE_MAP}"
# python umu start helper needs this path to run original umu
export UMU_EXECUTABLE="/app/share/mcpelauncher/gdk/umu/umu-run"
# avoid compat i386 and multiarch permission
export PROTON_USE_WOW64="1"
# specify our proton in ~/.var due to /app being reserved by pressure vessel
export PROTONPATH="$PROTON_DEST"
# somehow umu otherwise use ~/.local/ override this to persisted
export UMU_FOLDERS_PATH="$DATA_DIR"
# flatpak without --filesystem=~ or host skips mounting .var folder implicitly
export PRESSURE_VESSEL_FILESYSTEMS_RW="$DATA_DIR"

# Install additional dependencies for GDK
if [ -d "$WINEPREFIX/drive_c/windows/system32" ]; then
    XRT="/app/share/mcpelauncher/gdk/lib/xgameruntime/xgameruntime.dll"
    XRT_DST="$WINEPREFIX/drive_c/windows/system32/xgameruntime.dll"
    XXRT="/app/share/mcpelauncher/gdk/lib/xgameruntime/xgameruntime.gdk.dll"
    XXRT_DST="$WINEPREFIX/drive_c/windows/system32/xgameruntime.gdk.dll"
    if [ ! "$(readlink "$XRT_DST")" = "/run/parent$XRT" ] || [ ! "$(readlink "$XXRT_DST")" = "/run/parent$XXRT" ]; then
        rm -rf "$XRT_DST" || :
        rm -rf "$XXRT_DST" || :
        ln -s "/run/parent$XRT" "$XRT_DST"
        ln -s "/run/parent$XXRT" "$XXRT_DST"
    fi
    
    # GameInputRedist dependency workaround for installer freeze in current used proton
    parent=$(dirname "$1")
    if [ -f "$parent/Installers/GameInputRedist.msi" ] && ! [ -f "$WINEPREFIX/drive_c/windows/system32/GameInputRedist.dll" ]; then
        rm -rf "$WINEPREFIX/drive_c/mcpelauncher-gameinput-installer"
        mkdir "$WINEPREFIX/drive_c/mcpelauncher-gameinput-installer"
        cp "$parent/Installers/GameInputRedist.msi" "$WINEPREFIX/drive_c/mcpelauncher-gameinput-installer/"
        /app/share/mcpelauncher/gdk/start-umu.py cmd /c msiexec /a 'C:\mcpelauncher-gameinput-installer\GameInputRedist.msi' /qn 'TARGETDIR=C:\mcpelauncher-gameinput-installer\install' '&&' dir 'C:\mcpelauncher-gameinput-installer\install\Microsoft GameInput\x64' '&&' copy 'C:\mcpelauncher-gameinput-installer\install\Microsoft GameInput\x64\*' 'C:\windows\system32\'
    fi
fi

exec /app/share/mcpelauncher/gdk/start-umu.py "${@}"
