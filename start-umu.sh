#!/usr/bin/bash
export WINE_EXE_FILE_MAP="${WINE_EXE_FILE_MAP}"
export UMU_EXECUTABLE="/app/share/mcpelauncher/umu/umu-run"
export PROTON_USE_WOW64="1"
export PROTONPATH="/app/share/mcpelauncher/GE-Proton11-17-x86_64"
export UMU_RUNTIME_UPDATE="0"
export RUNTIMEPATH="/app/share/mcpelauncher/dummy-rt"
/app/share/mcpelauncher/start-umu.py "${@}"