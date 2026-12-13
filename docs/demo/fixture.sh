#!/usr/bin/env bash
# Builds the demo repository: a tiny Python weather CLI with a pushed main,
# a two-change feature stack, an independent fix and a dirty working copy.
#
# Change IDs are deterministic thanks to JJ_RANDOMNESS_SEED and the fixed
# timestamps below, so every recording shows the same graph.
set -euo pipefail

REPO="$1"
REMOTE="$(dirname "$REPO")/remote.git"

export JJ_OP_HOSTNAME=demo
export JJ_OP_USERNAME=demo

# A fixed seed gives every run the same change IDs. It must differ between
# jj invocations, otherwise each new change would get the same ID.
seed=42
jj() {
  seed=$((seed + 1))
  JJ_RANDOMNESS_SEED=$seed command jj "$@"
}

# Every commit gets its own timestamp so the log reads like real history.
at() {
  export JJ_TIMESTAMP="$1"
  export JJ_OP_TIMESTAMP="$1"
}

git init --quiet --bare "$REMOTE"
mkdir -p "$REPO"
cd "$REPO"

at "2026-12-01T09:00:00+01:00"
jj git init --quiet
jj git remote add origin "$REMOTE"

mkdir -p src/weather
cat > README.md <<'EOF'
# weather

A tiny command line tool that prints today's forecast.

    weather paris
EOF
cat > pyproject.toml <<'EOF'
[project]
name = "weather"
version = "0.1.0"
requires-python = ">=3.11"
dependencies = ["httpx"]

[project.scripts]
weather = "weather.cli:main"
EOF
cat > src/weather/__init__.py <<'EOF'
"""Print today's forecast from the command line."""
EOF
jj describe --quiet -m "chore: initial project skeleton"

at "2026-12-02T10:30:00+01:00"
jj new --quiet -m "feat(api): fetch the forecast from open-meteo"
cat > src/weather/api.py <<'EOF'
import httpx

API_URL = "https://api.open-meteo.com/v1/forecast"


def fetch_forecast(latitude: float, longitude: float) -> dict:
    response = httpx.get(
        API_URL,
        params={
            "latitude": latitude,
            "longitude": longitude,
            "current": "temperature_2m,weather_code",
        },
    )
    response.raise_for_status()
    return response.json()["current"]
EOF

at "2026-12-03T14:15:00+01:00"
jj new --quiet -m "feat(cli): print today's forecast"
cat > src/weather/cli.py <<'EOF'
import argparse

from weather.api import fetch_forecast

CITIES = {
    "paris": (48.85, 2.35),
    "london": (51.51, -0.13),
    "tokyo": (35.68, 139.69),
}


def main() -> None:
    parser = argparse.ArgumentParser(description="Print today's forecast.")
    parser.add_argument("city", choices=CITIES)
    args = parser.parse_args()

    forecast = fetch_forecast(*CITIES[args.city])
    print(f"{args.city.title()}: {forecast['temperature_2m']}°C")
EOF
jj bookmark create --quiet main -r @
jj new --quiet
jj git push --quiet --bookmark main

# A feature stack on top of main.
at "2026-12-05T11:00:00+01:00"
jj new --quiet main -m "feat(cli): add a --units flag"
python3 - <<'EOF'
from pathlib import Path

cli = Path("src/weather/cli.py")
text = cli.read_text()
text = text.replace(
    '    parser.add_argument("city", choices=CITIES)\n',
    '    parser.add_argument("city", choices=CITIES)\n'
    '    parser.add_argument("--units", choices=["celsius", "fahrenheit"], default="celsius")\n',
)
text = text.replace(
    "fetch_forecast(*CITIES[args.city])",
    "fetch_forecast(*CITIES[args.city], units=args.units)",
)
text = text.replace("°C", "°{'F' if args.units == 'fahrenheit' else 'C'}")
cli.write_text(text)

api = Path("src/weather/api.py")
text = api.read_text()
text = text.replace(
    "def fetch_forecast(latitude: float, longitude: float) -> dict:",
    'def fetch_forecast(latitude: float, longitude: float, units: str = "celsius") -> dict:',
)
text = text.replace(
    '            "current": "temperature_2m,weather_code",\n',
    '            "current": "temperature_2m,weather_code",\n'
    '            "temperature_unit": units,\n',
)
api.write_text(text)
EOF
jj bookmark create --quiet feat/units -r @

at "2026-12-05T16:40:00+01:00"
jj new --quiet -m "docs: document the --units flag"
cat >> README.md <<'EOF'

Use `--units fahrenheit` to switch units:

    weather tokyo --units fahrenheit
EOF
jj bookmark move --quiet feat/units --to @

# An independent fix, branching off main.
at "2026-12-08T09:20:00+01:00"
jj new --quiet main -m "fix(api): handle an empty API response"
python3 - <<'EOF'
from pathlib import Path

api = Path("src/weather/api.py")
text = api.read_text()
text = text.replace(
    '    return response.json()["current"]\n',
    '    current = response.json().get("current")\n'
    '    if not current:\n'
    '        raise RuntimeError("the API returned no forecast")\n'
    '    return current\n',
)
api.write_text(text)
EOF
jj bookmark create --quiet fix/empty-response -r @

# The working copy: unfinished work on top of the feature stack.
at "2026-12-12T17:05:00+01:00"
jj new --quiet feat/units
cat >> src/weather/cli.py <<'EOF'


if __name__ == "__main__":
    main()
EOF
jj status >/dev/null # snapshot the working copy
