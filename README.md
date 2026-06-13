# cc-statusline-slim

[![shellcheck](https://github.com/eriklee1895/cc-statusline-slim/actions/workflows/shellcheck.yml/badge.svg?branch=main)](https://github.com/eriklee1895/cc-statusline-slim/actions/workflows/shellcheck.yml)
[![release](https://img.shields.io/github/v/release/eriklee1895/cc-statusline-slim)](https://github.com/eriklee1895/cc-statusline-slim/releases/latest)
[![license: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A slim, zero-dependency two-line status line for [Claude Code](https://docs.anthropic.com/en/docs/claude-code) — just the high-frequency essentials: model, context usage, tokens, git branch, worktree, and more, at a glance.

Install in one line:

```bash
curl -fsSL https://raw.githubusercontent.com/eriklee1895/cc-statusline-slim/main/statusline.sh -o ~/.claude/statusline.sh && chmod +x ~/.claude/statusline.sh
```

![cc-statusline-slim in action](demo/screenshot.png)

```
Opus 4.8 ⚡max | 🏷️ ask about today | 📁 my-project | 🌿 main
███████░░░░░ 117.9k/200.0k (59%) | ⏱️ 2m 16s
```

- **Line 1** — model · reasoning effort · agent · session name · project · added dirs · git branch · worktree
- **Line 2** — context-usage bar (color-coded) · used/max tokens · percentage · session duration

Every badge auto-hides when its field is absent, so the line stays clean in a plain session and gets richer as you use effort modes, worktrees, subagents, `/rename`, or `/add-dir`.

## Install

1. Copy the script into your Claude Code config dir and make it executable:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/eriklee1895/cc-statusline-slim/main/statusline.sh \
     -o ~/.claude/statusline.sh
   chmod +x ~/.claude/statusline.sh
   ```

2. Point Claude Code at it in `~/.claude/settings.json`:

   ```json
   {
     "statusLine": {
       "type": "command",
       "command": "~/.claude/statusline.sh"
     }
   }
   ```

3. Start (or restart) Claude Code — the status line appears at the bottom.

## Requirements

- `bash`
- [`jq`](https://jqlang.github.io/jq/) — JSON parsing (`brew install jq` / `apt install jq`)
- `git` — only needed for the branch/worktree badges
- A terminal with 256-color + emoji support (any modern terminal)

## What each badge means

| Badge | Meaning | Source field |
|-------|---------|--------------|
| (cyan model) | Model display name | `model.display_name` |
| ⚡ | Reasoning effort level | `effort.level` |
| 🤖 | Active agent name | `agent.name` |
| 🏷️ | Session name (set via `/rename`) | `session_name` |
| 📁 | Project name | `workspace.project_dir` |
| 📂 | Extra dirs added via `/add-dir` | `workspace.added_dirs` |
| 🌿 | Current git branch | (from `git`) |
| 🪵 | Linked worktree name | `workspace.git_worktree` |
| bar | Context-window usage | `context_window.used_percentage` |
| ⏱️ | Session duration | `cost.total_duration_ms` |

The context bar changes color with usage: **green** &lt;70%, **yellow** 70–89%, **red** ≥90%.

## Try it without Claude Code

The script just reads a JSON object on stdin and prints two lines, so you can preview it anywhere:

```bash
./demo/preview.sh            # uses demo/sample-input.json
# …or pipe your own JSON:
cat demo/sample-input.json | ./statusline.sh
```

Tweak the values in [demo/sample-input.json](demo/sample-input.json) (e.g. set `used_percentage` to `92` to see the bar turn red, or add `"git_worktree": "my-feature"` to show the 🪵 badge).

## Customizing

It's a single readable bash file — open [statusline.sh](statusline.sh) and adjust:

- **Colors** — the ANSI color block near the top.
- **Bar width** — `BAR_WIDTH=12`.
- **Bar thresholds** — the `-ge 90` / `-ge 70` checks.
- **Badges / order** — the two `printf` lines at the bottom.

## Reference

- [Claude Code — Status line](https://code.claude.com/docs/en/statusline) — official docs on the status-line JSON schema and configuration.

## License

MIT — see [LICENSE](LICENSE).
