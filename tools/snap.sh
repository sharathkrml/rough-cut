#!/bin/zsh
# A snapshot of the editor with sample data, after a clean launch.
# Usage: tools/snap.sh
#        tools/snap.sh -AppleShowScrollBars Always     see the scroll bars as people with a mouse see them
set -u
app=~/Applications/RoughCut.app/Contents/MacOS/RoughCut
shots=/tmp/RoughCut-shots
# A crashed run leaves saved window state, and the next launch would wait on a "reopen windows?" alert.
rm -rf ~/Library/Saved\ Application\ State/com.sharath.roughcut.savedState
rm -rf $shots
APP_SNAPSHOT=$shots $app "$@"
