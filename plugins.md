# Plugins

User-scope plugins installed on the source machine (Windows PC, 2026-12-09,
Claude Code 2.1.340).

| Plugin | Marketplace | Marketplace source | Version on the source machine |
| --- | --- | --- | --- |
| `context7` | `claude-plugins-official` | GitHub `anthropics/claude-plugins-official` | `97d48671a0c2` (git commit) |
| `pstack` | `cursor-plugins` | GitHub `cursor/plugins` | `0.15.51` |

The install commands below take the latest version, which may be newer than
the one listed here.

## Reinstall from the shell (recommended on a new machine)

Run these **before** `./install.sh`: installing a plugin writes
`enabledPlugins` into `~/.claude/settings.json`, and doing it before the file
becomes a symlink avoids writing through the link.

```bash
claude plugin marketplace add anthropics/claude-plugins-official
claude plugin marketplace add cursor/plugins
claude plugin install context7@claude-plugins-official
claude plugin install pstack@cursor-plugins
```

`claude plugin install` uses the `user` scope by default. Start a new session
(or run `/reload-plugins` in an open one) to load the plugins.

## Or from inside a Claude Code session

```text
/plugin marketplace add anthropics/claude-plugins-official
/plugin marketplace add cursor/plugins
/plugin install context7@claude-plugins-official
/plugin install pstack@cursor-plugins
```

## Notes

- The `/feature` skill in `skills/feature` needs `pstack`: it finds the
  plugin through its `installPath` in `~/.claude/plugins/installed_plugins.json`,
  a file Claude Code writes when the plugin is installed.
- `settings.json` in this repo already lists both plugins under
  `enabledPlugins` and `cursor-plugins` under `extraKnownMarketplaces`.
  Listing a plugin there enables it but does not download it: run the
  commands above.
- Not carried over: the `taste-skill` marketplace (GitHub
  `Leonxlnx/taste-skill`) is still registered on the source machine, but no
  plugin from it is installed. It was replaced by the `impeccable` skill,
  which lives in `skills/impeccable` in this repo.
