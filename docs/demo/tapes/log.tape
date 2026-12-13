# Open the log, move between revisions, peek at a summary and change the revset.
# record.sh encodes these frames into docs/public/demos/log.mp4.
Output frames/log/
# VHS only keeps the frames when it also encodes a video.
Output frames/log.vhs.mp4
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
Screenshot screenshots/log-1-open.png

# Jump from revision to revision.
Type "gj" Sleep 300ms
Type "gj" Sleep 300ms
Type "gj" Sleep 300ms
Type "gk" Sleep 700ms

# Peek at the files changed by "docs: document the --units flag".
Type "gk" Sleep 700ms
Type "K" Sleep 1.8s
Screenshot screenshots/log-2-summary.png
Type "q" Sleep 700ms

# Change the revset: only what sits between main and the working copy.
Type "gg" Sleep 300ms
Ctrl+r
Sleep 700ms
Type "main::@" Sleep 500ms
Screenshot screenshots/log-3-revset.png
Enter
Sleep 1.2s
Screenshot screenshots/log-4-done.png
Sleep 2.5s
