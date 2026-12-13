# Create, move and delete bookmarks from the log buffer.
# record.sh encodes these frames into docs/public/demos/bookmarks.mp4.
Output frames/bookmarks/
# VHS only keeps the frames when it also encodes a video.
Output frames/bookmarks.vhs.mp4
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

# Go to "feat(cli): add a --units flag" and create a bookmark on it.
Type "gj" Sleep 300ms
Type "gj" Sleep 700ms
Type "b" Sleep 800ms
Screenshot screenshots/bookmarks-0-select.png
Type "Create" Sleep 600ms Enter Sleep 800ms
Screenshot screenshots/bookmarks-0-name.png
Type "feat/days" Sleep 700ms
Enter
Sleep 1.5s
Screenshot screenshots/bookmarks-1-created.png

# Move feat/units to the working copy: b on @, then pick the bookmark.
# The bookmark lands on the revision under the cursor.
Type "gk" Sleep 300ms
Type "gk" Sleep 700ms
Type "b" Sleep 800ms
Screenshot screenshots/bookmarks-1-move.png
Type "feat/units" Sleep 700ms Enter
Sleep 1.5s
Screenshot screenshots/bookmarks-2-moved.png

# Delete feat/days with B.
Type "gj" Sleep 300ms
Type "gj" Sleep 700ms
Type "B" Sleep 800ms
Screenshot screenshots/bookmarks-3-delete.png
Sleep 500ms Enter
Sleep 1.5s
Screenshot screenshots/bookmarks-4-deleted.png
Sleep 2.5s
