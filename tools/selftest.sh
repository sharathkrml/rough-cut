#!/bin/zsh
# Runs the in-app self-test against a fresh store in /tmp. Exit code 0 when every check passed.
set -u
rm -rf ~/Library/Saved\ Application\ State/com.sharath.roughcut.savedState
store=/tmp/RoughCut-self.store
rm -f $store $store-shm $store-wal
APP_STORE=$store ~/Applications/RoughCut.app/Contents/MacOS/RoughCut --selftest
