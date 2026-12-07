#!/bin/bash

# install.sh — Installs tfetch in Termux

set -e

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$SCRIPT_DIR/tfetch.sh"
PREFIX="${PREFIX:=/data/data/com.termux/files/usr}"
TARGET="$PREFIX/bin/tfetch"
FONT_SOURCE="$SCRIPT_DIR/font.ttf"
FONT_DIR="$HOME/.termux"
FONT_TARGET="$FONT_DIR/font.ttf"

# Verify source file exists
if [ ! -f "$SOURCE" ]; then
  echo "Error: $SOURCE not found" >&2
  exit 1
fi

# Ensure bin directory exists
mkdir -p "$PREFIX/bin" || { echo "Error: Failed to create $PREFIX/bin" >&2; exit 1; }

# Copy and rename tfetch.sh -> tfetch in $PREFIX/bin
echo "Installing tfetch from $SOURCE to $TARGET..."
cp "$SOURCE" "$TARGET" || { echo "Error: Failed to copy file" >&2; exit 1; }
chmod +x "$TARGET" || { echo "Error: Failed to make $TARGET executable" >&2; exit 1; }

echo "Successfully installed tfetch to $TARGET"

# Install the Nerd Font that tfetch --icon needs, a missing font file is not fatal
if [ -f "$FONT_SOURCE" ]; then
  mkdir -p "$FONT_DIR" || { echo "Error: Failed to create $FONT_DIR" >&2; exit 1; }

  # Keep the font that was already there, but never replace an earlier backup
  if [ -f "$FONT_TARGET" ] && ! cmp -s "$FONT_SOURCE" "$FONT_TARGET" && [ ! -e "$FONT_TARGET.bak" ]; then
    cp "$FONT_TARGET" "$FONT_TARGET.bak" || { echo "Error: Failed to back up $FONT_TARGET" >&2; exit 1; }
    echo "Backed up your current font to $FONT_TARGET.bak"
  fi

  echo "Installing the font from $FONT_SOURCE to $FONT_TARGET..."
  cp "$FONT_SOURCE" "$FONT_TARGET" || { echo "Error: Failed to copy the font" >&2; exit 1; }
  echo "Successfully installed the font to $FONT_TARGET"

  # Apply the new font to the open Termux session
  if command -v termux-reload-settings >/dev/null 2>&1; then
    termux-reload-settings
  fi
else
  echo "Warning: $FONT_SOURCE not found, skipping the font (only needed for tfetch --icon)" >&2
fi

echo "You can now run it with: tfetch"
