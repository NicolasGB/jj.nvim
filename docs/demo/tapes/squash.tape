# Squash the docs change into the --units feature change from the log buffer.
# record.sh encodes these frames into docs/public/demos/squash.mp4.
Output frames/squash/
# VHS only keeps the frames when it also encodes a video.
Output frames/squash.vhs.mp4
Require nvim
Require jj
Source tapes/_settings.tape

Hide
Type "bash start.sh src/weather/cli.py" Enter
Sleep 3s
Show

Sleep 500ms
Type ":J log" Sleep 300ms Enter
Sleep 1.2s
Screenshot screenshots/squash-1-log.png

# Move to "docs: document the --units flag".
Type "gj" Sleep 700ms

# Enter squash mode, then move the cursor to the destination.
Type "s" Sleep 800ms
Type "j" Sleep 300ms
Type "j" Sleep 700ms
Screenshot screenshots/squash-2-mode.png
Sleep 300ms

# Squash into "feat(cli): add a --units flag".
Enter
Sleep 1s
Screenshot screenshots/squash-3-done.png
Sleep 2.5s
