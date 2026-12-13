# Show the diff of a revision from the log buffer with the diffview backend.
# record.sh encodes these frames into docs/public/demos/diff-diffview.mp4.
Output frames/diff-diffview/
# VHS only keeps the frames when it also encodes a video.
Output frames/diff-diffview.vhs.mp4
Require nvim
Require jj
Source tapes/_settings.tape

Hide
Type "JJ_DEMO_SETUP=diffview bash start.sh src/weather/cli.py" Enter
Sleep 3s
Show

Sleep 500ms
Type ":J log" Sleep 300ms Enter
Sleep 1.2s

# Move to "docs: document the --units flag" and open its diff.
Type "gj" Sleep 800ms
Type "D" Sleep 3s
Screenshot screenshots/diff-diffview-1.png
Sleep 2.5s
