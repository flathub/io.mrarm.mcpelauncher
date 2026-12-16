#!/usr/bin/bash
set -e

PROTON_NAME="GE-Proton-11-19-5-g775c5f2d-x-api-devel"
PROTON_SRC="/app/share/mcpelauncher/$PROTON_NAME"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
PROTON_DEST="$DATA_DIR/$PROTON_NAME"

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

if [ -d "$WINEPREFIX/drive_c/windows/system32" ]; then
    cp -f /app/share/mcpelauncher/lib/xgameruntime/xgameruntime.dll "$WINEPREFIX/drive_c/windows/system32/xgameruntime.dll"
    cp -f /app/share/mcpelauncher/lib/xgameruntime/xgameruntime.gdk.dll "$WINEPREFIX/drive_c/windows/system32/xgameruntime.gdk.dll"
fi

export WINE_EXE_FILE_MAP="${WINE_EXE_FILE_MAP}"
export UMU_EXECUTABLE="/app/share/mcpelauncher/umu/umu-run"
export PROTON_USE_WOW64="1"
export PROTONPATH="$PROTON_DEST"
export UMU_RUNTIME_UPDATE="0"
export RUNTIMEPATH="/app/share/mcpelauncher/dummy-rt"

exec /app/share/mcpelauncher/start-umu.py "${@}"
