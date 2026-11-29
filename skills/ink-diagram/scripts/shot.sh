#!/bin/sh
# usage: shot.sh file.svg width height
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu --hide-scrollbars --window-size=$2,$3 --screenshot="$PWD/${1%.svg}.png" "file://$PWD/$1" >/dev/null 2>&1
