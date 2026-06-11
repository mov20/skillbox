#!/bin/zsh
# macOS convenience wrapper: double-click this in Finder to run the collector.
# It just calls collect.sh in the same folder.
DIR="$(cd "$(dirname "$0")" && pwd)"
/usr/bin/env bash "$DIR/collect.sh"
echo ""
echo "(You can close this window.)"
