# Annotate a file, then open the diff of the change behind a line.
Output frames/annotate/
# VHS only keeps the frames when it also encodes a video.
Output frames/annotate.vhs.mp4
Require nvim
Require jj
Source tapes/_settings.tape

Hide
Type "bash start.sh src/weather/cli.py" Enter
Sleep 3s
Show

Sleep 500ms
Type ":J annotate" Sleep 800ms Enter
Sleep 1.2s
Screenshot screenshots/annotate-1-blame.png
Sleep 800ms
Type "14j" Sleep 700ms
Enter
Sleep 1.2s
Screenshot screenshots/annotate-2-diff.png
Sleep 2.5s
