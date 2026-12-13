# Split a change that touches two files, using the built-in interactive diff editor.
# record.sh encodes these frames into docs/public/demos/split.mp4.
Output frames/split/
# VHS only keeps the frames when it also encodes a video.
Output frames/split.vhs.mp4
Require nvim
Require jj
Source tapes/_settings.tape

Hide
Type "JJ_EDITOR=true bash start.sh src/weather/cli.py" Enter
Sleep 3s
Show

Sleep 500ms
Type ":J log" Sleep 300ms Enter
Sleep 1.2s
Screenshot screenshots/split-1-log.png

# Move to "feat(cli): add a --units flag" (changes cli.py and api.py).
Type "gj" Sleep 300ms
Type "gj" Sleep 700ms

# Split it in the floating terminal.
Ctrl+S Sleep 1.5s
Screenshot screenshots/split-2-editor.png

# Select the first file and confirm.
Type " " Sleep 1s
Screenshot screenshots/split-3-selected.png
Type "c" Sleep 2s
Screenshot screenshots/split-4-done.png
Sleep 2.5s
