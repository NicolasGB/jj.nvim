# Open the status buffer, open a changed file from it and restore it.
# record.sh encodes these frames into docs/public/demos/status.mp4.
Output frames/status/
# VHS only keeps the frames when it also encodes a video.
Output frames/status.vhs.mp4
Require nvim
Require jj
Source tapes/_settings.tape

Hide
Type "bash start.sh README.md" Enter
Sleep 3s
Show

# The status buffer opens below. Move to the changed file.
Sleep 500ms
Type ":J status" Sleep 600ms Enter
Sleep 2s
Type "j" Sleep 800ms
Screenshot screenshots/status-1-buffer.png

# <CR> opens the file in the window above.
Enter
Sleep 2s
Screenshot screenshots/status-2-opened.png

# Back to the status window, then restore the file.
Ctrl+W
Type "j" Sleep 1.2s
Screenshot screenshots/status-2b-back.png
Type "X" Sleep 1.2s
Screenshot screenshots/status-3-confirm.png
Enter
Sleep 2.5s
Screenshot screenshots/status-4-restored.png
Sleep 2s
