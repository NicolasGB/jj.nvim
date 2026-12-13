# Rebase the fix branch on top of the feature stack from the log buffer.
# record.sh encodes these frames into docs/public/demos/rebase.mp4.
Output frames/rebase/
# VHS only keeps the frames when it also encodes a video.
Output frames/rebase.vhs.mp4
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
Screenshot screenshots/rebase-1-log.png

# Move to "fix(api): handle an empty API response".
Type "gj" Sleep 300ms
Type "gj" Sleep 300ms
Type "gj" Sleep 700ms

# Enter rebase mode, then preview destinations by moving the cursor.
# gj/gk are not mapped in rebase mode, so move line by line.
Type "r" Sleep 800ms
Type "k" Sleep 300ms
Type "k" Sleep 300ms
Type "k" Sleep 300ms
Type "k" Sleep 700ms
Screenshot screenshots/rebase-2-mode.png
Sleep 300ms

# Rebase onto "docs: document the --units flag".
Enter
Sleep 1s
Screenshot screenshots/rebase-3-done.png
Sleep 2.5s
