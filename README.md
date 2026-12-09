# dotfiles-claude

Portable user-level config for Claude Code, shared between machines through
this private repo. On Linux and macOS, `install.sh` symlinks each item into
`~/.claude/`, so a `git pull` here updates the config in place.

## What is in the repo

| Path | What it is |
| --- | --- |
| `CLAUDE.md` | Global instructions loaded in every session |
| `settings.json` | User settings: model, effort, theme, env, enabled plugins |
| `rules/` | Always-applied rules (pstack model configuration) |
| `agents/` | User subagents (`implementer`, `code-reviewer`, `doc-writer`, `impeccable-*`) |
| `skills/` | User skills: `feature`, `impeccable`, `web-design-guidelines` |
| `plugins.md` | Plugins and marketplaces, with the commands to reinstall them |
| `mcp.sh` | Recreates user-scope MCP servers (none at the moment) |
| `install.sh` | Links the items above into `~/.claude/` |

Not in the repo, on purpose: credentials, `~/.claude.json`, sessions,
history, `projects/` (including memories), caches, logs, plugin downloads,
and the skills Claude Code syncs from the claude.ai account
(`~/.claude/skills/synced`).

`settings.json` here leaves out what only works on the Windows PC: the
PowerShell notification hooks and the `autoMode.environment` text. The PC
keeps them in its own `~/.claude/settings.json`.

## Set up a new machine (Linux or macOS)

1. Install Claude Code and log in once (`claude`, then quit).
2. Clone the repo. It is private, so the machine needs access to GitHub
   first: either run `gh auth login` and use the HTTPS address, or use the SSH
   address if the machine has an SSH key added to GitHub.

   ```bash
   # HTTPS (after gh auth login)
   git clone https://github.com/PaoloL997/claude-config.git ~/dotfiles-claude
   # or SSH
   git clone git@github.com:PaoloL997/claude-config.git ~/dotfiles-claude

   cd ~/dotfiles-claude
   ```

3. Install the plugins with the shell commands in [plugins.md](plugins.md).
   Do it before step 4.
4. Preview, then link the config:

   ```bash
   ./install.sh --dry-run
   ./install.sh
   ```

   Anything already in `~/.claude` at a target path is moved to
   `~/.claude/backups-dotfiles/<timestamp>/` first. Running it again is safe:
   items already linked are left alone.
5. Recreate the MCP servers, if `mcp.sh` lists any (export the env vars it
   asks for first):

   ```bash
   ./mcp.sh
   ```

6. Start `claude` and check `/plugin`, `/agents` and that `/feature` runs.

## Day-to-day

- **Update a machine:** `cd ~/dotfiles-claude && git pull`. Symlinked items
  change at once. Run `./install.sh` again only when a new skill folder was
  added.
- **Change the config:** edit the files in `~/dotfiles-claude`, then commit
  and push. Claude's own Edit and Write tools refuse to write through a
  symlink, so when you ask Claude to change `CLAUDE.md` or a skill, point it
  at the file in this repo.
- **If `~/.claude/settings.json` stops being a symlink** (Claude Code may
  replace it with a regular file when it saves a setting): run
  `./install.sh`. It backs the file up, tells you if it differed from the
  repo, and links it again. Copy any change you want to keep from the backup
  into `settings.json` here.

## Windows

`install.sh` refuses to run on Windows: in Git Bash `ln -s` copies files
instead of linking them. On the Windows PC this repo is a separate copy of
`~/.claude`, so changes made in one place have to be copied to the other by
hand.
