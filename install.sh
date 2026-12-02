#!/bin/sh
# Installs the US Czech keyboard layout for the current user.
set -eu

src="$(cd "$(dirname "$0")" && pwd)/US-Czech.keylayout"
dest="$HOME/Library/Keyboard Layouts"

mkdir -p "$dest"
cp "$src" "$dest/"

cat <<EOF
Installed: $dest/US-Czech.keylayout

First install:
  1. Open System Settings > Keyboard > Text Input > Edit... > "+".
  2. Pick "US Czech" (listed under "Others", or use the search field) and add it.
  3. Select it from the input menu in the menu bar.
  If "US Czech" is not listed, log out and back in, then try again.

Updating an installed layout: log out and back in so every app picks up the change.
EOF
