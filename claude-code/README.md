# Claude Code status line

`statusline.sh`: one-line status line for Claude Code. Shows model, effort, context tokens with percent and a bar, session cost, and 5-hour and 7-day usage bars (8 cells each).

Based on the community template "Cockpit" by RX (https://statusline.sh/community/cockpit-4shq). Edited to fit on one line and to use shorter bars. The installer for that template was read before it was run; it only writes `statusline.sh` and sets `statusLine` in `settings.json`.

## Use

Copy the script and point Claude Code at it:

```sh
cp claude-code/statusline.sh ~/.claude/statusline.sh
chmod +x ~/.claude/statusline.sh
```

Add this to `~/.claude/settings.json` (merge it; keep the other keys):

```json
"statusLine": { "type": "command", "command": "/Users/<you>/.claude/statusline.sh" }
```

Restart Claude Code. Needs `bash` and `jq` (or `python3`).

## Notes

- `settings.json` itself is not tracked here: it holds machine-specific permissions and settings.
- The 5-hour and 7-day parts only show for Claude.ai subscribers, after the first response.
- Claude Code draws the status line below the prompt box; it cannot be moved above it.
- On Windows the script needs a bash (Git Bash or WSL).
