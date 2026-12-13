# Status picker with a live diff preview, then the history of the current file.
Output frames/pickers/
# VHS only keeps the frames when it also encodes a video.
Output frames/pickers.vhs.mp4
Require nvim
Require jj
Source tapes/_settings.tape

Hide
Type "JJ_DEMO_SCENARIO=pickers JJ_DEMO_SETUP=snacks-picker bash start.sh src/weather/cli.py" Enter
Sleep 3s
Show

Sleep 500ms
Type " gj" Sleep 1.2s
Screenshot screenshots/pickers-1-status.png
Ctrl+n Sleep 700ms
Ctrl+n Sleep 700ms
Screenshot screenshots/pickers-2-preview.png
Escape Sleep 600ms
Escape Sleep 1.5s
Type " gh" Sleep 400ms
Sleep 1.6s
Ctrl+n Sleep 700ms
Screenshot screenshots/pickers-3-history.png
Sleep 2.5s
