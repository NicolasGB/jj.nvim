#!/usr/bin/env bash
# Adds a conflicted change: a style fix branched off main that edits the same
# line as "feat(cli): add a --units flag", then rebased onto the feature stack.
# Runs inside the demo repository, after fixture.sh.
set -euo pipefail

export JJ_OP_HOSTNAME=demo
export JJ_OP_USERNAME=demo
export JJ_TIMESTAMP="2026-12-11T15:30:00+01:00"
export JJ_OP_TIMESTAMP="$JJ_TIMESTAMP"

# Distinct seeds so the change IDs are stable across runs.
seed=200
jj() {
  seed=$((seed + 1))
  JJ_RANDOMNESS_SEED=$seed command jj "$@"
}

# Branch off main, edit the line that the --units change also edits.
jj new --quiet main -m "style(cli): print the city name in upper case"
python3 - <<'EOF'
from pathlib import Path

cli = Path("src/weather/cli.py")
text = cli.read_text()
text = text.replace("{args.city.title()}", "{args.city.upper()}")
text = text.replace("°C", "°C!")
cli.write_text(text)
EOF
jj status >/dev/null

# Rebase it onto the feature stack: both sides changed the same print line.
jj rebase --quiet -r @ -d feat/units

# Go back to the dirty working copy from the fixture.
jj edit --quiet quyylypw
