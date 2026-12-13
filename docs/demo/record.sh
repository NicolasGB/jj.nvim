#!/usr/bin/env bash
# Records the demo videos into docs/public/demos.
#
#   docs/demo/record.sh           record every tape
#   docs/demo/record.sh rebase    record tapes/rebase.tape only
#
# Each tape writes raw frames to frames/<name>/ and this script encodes them.
# VHS captures at the tape's framerate but always encodes videos at 25 fps,
# which makes cursor moves and typing look choppy.
set -euo pipefail

DEMO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DEMO_DIR"
mkdir -p ../public/demos screenshots

# Must match tapes/_settings.tape.
FRAMERATE=60
PADDING=16
BACKGROUND="#121A23"

# Clone the demo plugins up front so recordings never wait on the network.
nvim --headless -u init.lua +qa >/dev/null 2>&1

if [ "$#" -gt 0 ]; then
  names=("$@")
else
  names=()
  for tape in tapes/[!_]*.tape; do
    name="$(basename "$tape" .tape)"
    names+=("$name")
  done
fi

for name in "${names[@]}"; do
  echo "Recording $name"
  rm -rf "frames/$name"
  vhs "tapes/$name.tape"

  # Each frame is a text layer plus a cursor layer: overlay them, add the padding back.
  ffmpeg -loglevel error -y \
    -framerate "$FRAMERATE" -i "frames/$name/frame-text-%05d.png" \
    -framerate "$FRAMERATE" -i "frames/$name/frame-cursor-%05d.png" \
    -filter_complex "[0][1]overlay,pad=iw+2*$PADDING:ih+2*$PADDING:$PADDING:$PADDING:color=$BACKGROUND" \
    -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p -movflags +faststart \
    "../public/demos/$name.mp4"
  rm -rf "frames/$name" "frames/$name.vhs.mp4"
  echo "Wrote docs/public/demos/$name.mp4"
done
