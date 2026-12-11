#!/usr/bin/env bash
# Create an isolated project and print its path after a clean headless import.
set -eu -o pipefail
repo=$(git rev-parse --show-toplevel)
source_sha=6ef0c35a4c9162f7c82ea8c8f9d13186e7028c98
release_sha=04fdd198a815e1cca261edefd8cbf5c29fbaeef7
root=$(mktemp -d)
git -C "$repo" archive "$source_sha" godot-prototype | tar -x -C "$root"
project="$root/godot-prototype"
git -C "$repo" archive "$release_sha" loot balance assets | tar -x --skip-old-files -C "$project"
export XDG_CONFIG_HOME="$root/config" XDG_DATA_HOME="$root/data" XDG_CACHE_HOME="$root/cache"
mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" "$XDG_CACHE_HOME"
godot --path "$project" --headless --editor --import > "$root/import.log" 2>&1
printf '%s\n' "$project"
