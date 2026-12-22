#!/usr/bin/bash
set -e

PROTON_NAME="GE-Proton-11-19-5-g775c5f2d-x-api-devel"
PROTON_SRC="/app/share/mcpelauncher/gdk/$PROTON_NAME"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
PROTON_DEST="$DATA_DIR/$PROTON_NAME"

# copy proton to .var since /app is not possible to be used
# since proton needs to be mounted by pressure vessel
if [ ! -d "$PROTON_DEST" ]; then
    mkdir -p "$DATA_DIR"

    # Clean up any older GE-Proton versions
    for old in "$DATA_DIR"/GE-Proton*; do
        if [ -d "$old" ]; then
            chmod -R u+w "$old"
            rm -rf "$old"
        fi
    done

    # Atomic copy so an interrupted launch never leaves a broken folder
    rm -rf "$PROTON_DEST.tmp"
    cp -a "$PROTON_SRC" "$PROTON_DEST.tmp"
    mv "$PROTON_DEST.tmp" "$PROTON_DEST"
    chmod -R a-w "$PROTON_DEST"
fi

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
    cp -f /app/share/mcpelauncher/gdk/lib/xgameruntime/xgameruntime.dll "$WINEPREFIX/drive_c/windows/system32/xgameruntime.dll"
    cp -f /app/share/mcpelauncher/gdk/lib/xgameruntime/xgameruntime.gdk.dll "$WINEPREFIX/drive_c/windows/system32/xgameruntime.gdk.dll"
    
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
