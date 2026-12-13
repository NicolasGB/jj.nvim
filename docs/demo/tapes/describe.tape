# Describe a revision from the log buffer.
# record.sh encodes these frames into docs/public/demos/describe.mp4.
Output frames/describe/
# VHS only keeps the frames when it also encodes a video.
Output frames/describe.vhs.mp4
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

# Move to "docs: document the --units flag" and describe it.
Type "gj" Sleep 700ms
Type "d" Sleep 1s
Screenshot screenshots/describe-1-editor.png

# Append to the first line of the description.
Type "A" Sleep 300ms
Type " and its default" Sleep 500ms
Escape Sleep 500ms
Screenshot screenshots/describe-2-typed.png

# Save: the description is set. Close the editor and the log shows the result.
Type ":w" Sleep 300ms Enter
Sleep 1s
Type "q" Sleep 1.2s
Screenshot screenshots/describe-3-done.png
Sleep 2.5s
