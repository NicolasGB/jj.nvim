# View an older version of a file in a jj:// buffer and compare it with the working copy.
Output frames/files/
# VHS only keeps the frames when it also encodes a video.
Output frames/files.vhs.mp4
Require nvim
Require jj
Source tapes/_settings.tape

Hide
Type "bash start.sh src/weather/cli.py" Enter
Sleep 3s
Show

Sleep 500ms
Type ":Jedit main:src/weather/cli.py" Sleep 800ms Enter
Sleep 1.2s
Screenshot screenshots/files-1-main.png
Sleep 800ms
Type ":Jvsplit @--:%" Sleep 800ms Enter
Sleep 1.2s
Screenshot screenshots/files-2-split.png
Sleep 2.5s
