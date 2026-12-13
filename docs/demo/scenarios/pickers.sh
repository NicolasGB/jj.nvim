# More changed files in the working copy, so the status picker has a list to show.
set -euo pipefail
cat >> README.md <<'EOF'

## Development

    pip install -e .
EOF
cat >> src/weather/api.py <<'EOF'


def describe_code(code: int) -> str:
    return "clear" if code == 0 else "cloudy"
EOF
cat > src/weather/units.py <<'EOF'
def to_fahrenheit(celsius: float) -> float:
    return celsius * 9 / 5 + 32
EOF
jj status --quiet >/dev/null
