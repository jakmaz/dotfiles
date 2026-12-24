---
name: notify
description:
  "Send push notifications to Jakub's phone via `notify.nu` (`ntfy`). Use when the user asks to be notified on completion, failure, or monitoring alerts, or when configuring notification workflows."
---

# Push Notifications via `notify.nu`

Use `notify.nu` (backed by `ntfy`, reading the user's topic and optional token from `~/.config/notify/config.toml` or `NTFY_*` env vars). Never hardcode, guess, or print the topic name or token.

## Usage

- Invoke `notify.nu` directly rather than the `notify` shell alias (non-interactive shells do not load `nushell/config.nu`).

```bash
notify.nu "Build finished on main"
notify.nu -T "Tests Failed" -p high -t warning,ci "2 specs failed in auth suite"
printf '%s\n' "Staging deploy ready" | notify.nu -T "Deploy" -u https://jakmaz.com
```

Flags: `-T/--title`, `-p/--priority` (`min` | `low` | `default` | `high` | `urgent`), `-t/--tags` (comma-separated shortcodes, e.g. `white_check_mark`, `warning`, `rotating_light`), `-u/--url` (click URL), `-m/--markdown`, `-n/--dry-run`.

## Safety & Signal Discipline

1. **No secrets or sensitive payloads:** Notifications may travel through `ntfy.sh` without end-to-end encryption. Never include `.env` contents, tokens, API keys, credentials, private URLs with tokens, or raw large stack traces/logs.
2. **Concise high-signal copy:** Keep `-T` under ~60 chars and the body to 1–3 clear sentences stating what happened, where (project, branch, or host), and status.
3. **Only when requested or critical:** Only send a notification when the user asked to be notified (completion, threshold, or failure alert), or during a scheduled monitoring check where an abnormal condition triggers.
4. **Priority hygiene:** Reserve `high` / `urgent` for actionable failures or alerts; use `default` or `low` for routine completions.
