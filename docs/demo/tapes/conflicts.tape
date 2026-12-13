# Find a conflicted change in the log and resolve it with gr.
# The demo setup resolves with jj's builtin merge tool, so no external program is needed.
# record.sh encodes these frames into docs/public/demos/conflicts.mp4.
Output frames/conflicts/
# VHS only keeps the frames when it also encodes a video.
Output frames/conflicts.vhs.mp4
Require nvim
Require jj
Source tapes/_settings.tape

Hide
Type "JJ_DEMO_SCENARIO=conflict JJ_DEMO_SETUP=conflict bash start.sh src/weather/cli.py" Enter
Sleep 3s
Show

Sleep 500ms
Type ":J log" Sleep 300ms Enter
Sleep 1.5s
Screenshot screenshots/conflicts-1-log.png

# Move to the conflicted change (marked with a red x) and resolve it.
Type "gj" Sleep 1s
Type "gr" Sleep 1.5s
Screenshot screenshots/conflicts-2-tool.png

# Unfold the file, pick the section and confirm in the builtin merge tool.
Type "f" Sleep 900ms
Type "j" Sleep 500ms
Type " " Sleep 900ms
Screenshot screenshots/conflicts-3-picked.png
Type "c" Sleep 1.5s
Screenshot screenshots/conflicts-4-resolved.png
Sleep 2.5s
