#!/bin/bash
# Full Wappi suite on a many-core PC (Git Bash). Usage: tools/suite-win.sh <repo or worktree> [run.lua flags]
# No queue: the PC has 16 cores. Lua 5.1 is lua5.1 on the PATH (or $LUA) unless WAPPI_LUA says otherwise.
dir="$1"; shift
LUA="${WAPPI_LUA:-${LUA:-lua5.1}}"
export WAPPI_LAB_DIR="${WAPPI_LAB_DIR:-$(cd "$(dirname "$0")/.." && pwd)/lab/WappiLab}"
cd "$dir" && timeout 2400 "$LUA" tests/run.lua "$@"
