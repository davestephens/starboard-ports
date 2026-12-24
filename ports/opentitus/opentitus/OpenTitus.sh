#!/bin/bash

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR=/$directory/ports/opentitus
BINARY=opentitus.${DEVICE_ARCH}

cd $GAMEDIR

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

$ESUDO chmod +x "$GAMEDIR/$BINARY"

# The game opens its files by their upper case DOS names
for file in TITUS/* MOKTAR/*; do
  upper="${file^^}"
  if [ -f "$file" ] && [[ "$upper" == *.SQZ ]] && [ "$file" != "$upper" ]; then
    mv -f "$file" "$upper"
  fi
done

export LD_LIBRARY_PATH="$GAMEDIR/libs.${DEVICE_ARCH}:$LD_LIBRARY_PATH"
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

# The bundled SDL3 has one video driver, sdl2, and hands the device's own choice on to SDL2
if [ -n "$SDL_VIDEODRIVER" ]; then
  export SDL3SHIM_SDL2_VIDEODRIVER="$SDL_VIDEODRIVER"
fi

$GPTOKEYB "$BINARY" &

pm_platform_helper "$GAMEDIR/$BINARY"

SDL_VIDEO_DRIVER=sdl2 ./$BINARY

pm_finish
