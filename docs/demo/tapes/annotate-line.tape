# Show who last changed the line under the cursor, in a floating tooltip.
# record.sh encodes these frames into docs/public/demos/annotate-line.mp4.
Output frames/annotate-line/
# VHS only keeps the frames when it also encodes a video.
Output frames/annotate-line.vhs.mp4
Require nvim
Require jj
Source tapes/_settings.tape

Hide
Type "JJ_DEMO_SETUP=annotate-line bash start.sh src/weather/cli.py" Enter
Sleep 3s
Show

# Move to the line that adds the --units flag.
Sleep 500ms
Type "14j" Sleep 900ms

# <leader>bl shows the change that last touched this line.
Type " bl" Sleep 1.5s
Screenshot screenshots/annotate-line-1-tooltip.png
Sleep 3s
