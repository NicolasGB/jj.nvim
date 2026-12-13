#!/usr/bin/env bash
# Creates a fresh demo repository in a temporary directory and opens Neovim in
# it with the demo config. Every argument is forwarded to nvim.
#
# Run it by hand to rehearse a demo: bash docs/demo/start.sh src/weather/cli.py
#
# Optional environment variables:
#   JJ_DEMO_SCENARIO=<name>  run scenarios/<name>.sh in the repository after the fixture
#   JJ_DEMO_SETUP=<name>     load setups/<name>.lua in init.lua (extra plugins and jj.nvim options)
set -euo pipefail

DEMO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/jj-nvim-demo.XXXXXX")"

# Isolate Neovim, jj and git from the host configuration.
export XDG_CONFIG_HOME="$WORK/xdg/config"
export XDG_DATA_HOME="$WORK/xdg/data"
export XDG_STATE_HOME="$WORK/xdg/state"
export XDG_CACHE_HOME="$WORK/xdg/cache"
export JJ_CONFIG="$DEMO_DIR/jj-config.toml"
export GIT_CONFIG_GLOBAL=/dev/null
export GIT_CONFIG_NOSYSTEM=1

"$DEMO_DIR/fixture.sh" "$WORK/repo"

# Optional extra state for a specific demo, e.g. JJ_DEMO_SCENARIO=conflict runs
# scenarios/conflict.sh inside the repository after the base fixture.
if [ -n "${JJ_DEMO_SCENARIO:-}" ]; then
  (cd "$WORK/repo" && bash "$DEMO_DIR/scenarios/$JJ_DEMO_SCENARIO.sh")
fi

# Operations run during the recording get a fixed timestamp. The randomness
# seed is left alone: a fixed one would give every new change the same ID.
export JJ_TIMESTAMP="2026-12-13T10:00:00+01:00"
export JJ_OP_TIMESTAMP="$JJ_TIMESTAMP"
export JJ_OP_HOSTNAME=demo
export JJ_OP_USERNAME=demo

cd "$WORK/repo"
clear
exec nvim -u "$DEMO_DIR/init.lua" "$@"
