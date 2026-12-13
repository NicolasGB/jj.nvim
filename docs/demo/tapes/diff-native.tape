# Show the diff of a revision from the log buffer with the native backend.
# record.sh encodes these frames into docs/public/demos/diff-native.mp4.
Output frames/diff-native/
# VHS only keeps the frames when it also encodes a video.
Output frames/diff-native.vhs.mp4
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

# Move to "docs: document the --units flag" and open its diff.
Type "gj" Sleep 800ms
Type "D" Sleep 2s
Screenshot screenshots/diff-native-1.png
Sleep 2.5s
