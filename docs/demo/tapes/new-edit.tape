# Create a change, edit another one and undo, all from the log buffer.
# record.sh encodes these frames into docs/public/demos/new-edit.mp4.
Output frames/new-edit/
# VHS only keeps the frames when it also encodes a video.
Output frames/new-edit.vhs.mp4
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

# Create a new change on top of "fix(api): handle an empty API response".
Type "gj" Sleep 300ms
Type "gj" Sleep 300ms
Type "gj" Sleep 700ms
Type "n" Sleep 1.5s
Screenshot screenshots/new-edit-1-new.png

# Edit "feat(cli): add a --units flag": the working copy moves to it.
Type "gj" Sleep 700ms
Enter Sleep 1.5s
Screenshot screenshots/new-edit-2-edit.png

# Undo the edit.
Type "U" Sleep 1.5s
Screenshot screenshots/new-edit-3-undo.png
Sleep 2s
