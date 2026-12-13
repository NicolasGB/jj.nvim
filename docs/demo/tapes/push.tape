# Push the bookmark under the cursor to the origin remote.
# record.sh encodes these frames into docs/public/demos/push.mp4.
Output frames/push/
# VHS only keeps the frames when it also encodes a video.
Output frames/push.vhs.mp4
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
Screenshot screenshots/push-1-log.png

# Go to "docs: document the --units flag" (feat/units) and push it.
Type "gj" Sleep 700ms
Type "p" Sleep 400ms
Screenshot screenshots/push-2-pushing.png
Sleep 1.5s
Screenshot screenshots/push-3-pushed.png
Sleep 1s

# Show the revisions that origin now has a bookmark on.
Type ":J log -r remote_bookmarks()" Sleep 400ms Enter
Sleep 1.5s
Screenshot screenshots/push-4-list.png
Sleep 2.5s
