# The core loop: open the log, peek at a change, describe it, create a new change.
# record.sh encodes these frames into docs/public/demos/quick-start.mp4.
Output frames/quick-start/
# VHS only keeps the frames when it also encodes a video.
Output frames/quick-start.vhs.mp4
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

# Move to the previous change and peek at the files it touches.
Type "gj" Sleep 700ms
Type "K" Sleep 1.5s
Screenshot screenshots/quick-start-1-summary.png
Type "q" Sleep 500ms
Type "gk" Sleep 700ms

# Describe the working copy: type a message and save with :w, then close the editor.
Type "d" Sleep 1s
Type "i" Sleep 200ms
Type "feat(cli): validate the city name" Sleep 600ms
Escape Sleep 300ms
Screenshot screenshots/quick-start-2-editor.png
Type ":w" Sleep 300ms Enter
Sleep 800ms
Type ":q" Sleep 300ms Enter
Sleep 1.2s
Screenshot screenshots/quick-start-3-described.png

# Start a new change on top of it: the log refreshes.
Type "n" Sleep 1.5s
Screenshot screenshots/quick-start-4-new.png
Sleep 2s
