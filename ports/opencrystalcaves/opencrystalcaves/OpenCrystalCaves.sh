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

GAMEDIR=/$directory/ports/opencrystalcaves
BINARY=opencrystalcaves.${DEVICE_ARCH}

cd $GAMEDIR

> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

mkdir -p "$GAMEDIR/conf"
$ESUDO chmod +x "$GAMEDIR/$BINARY"

export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
# The game saves to $XDG_CONFIG_HOME/OpenCrystalCaves.conf.
export XDG_CONFIG_HOME="$GAMEDIR/conf"

$GPTOKEYB2 "$BINARY" -c "./opencrystalcaves.ini" &

pm_platform_helper "$GAMEDIR/$BINARY"

./$BINARY

pm_finish
