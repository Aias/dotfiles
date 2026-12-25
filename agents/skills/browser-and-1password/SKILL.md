---
name: browser-and-1password
description: >
  Choose a browser for web tasks and read credentials from 1Password with `op`.
  Use before browser automation, a login in an isolated browser session, or any `op` call.
metadata:
  targets: claude,codex,cursor,antigravity
---

# Browsers and 1Password

## Choose an isolated browser

Prefer headless testing. Keep the same browser open for repeated checks and use fresh contexts when tests need clean state. If a visible window is necessary, keep it in the background without taking focus unless the user asks to see it.

Use a session isolated from the user's own browser whenever it can do the job: the globally installed `agent-browser` CLI (`agent-browser skills get core` prints its version-matched guide), the harness's built-in browser, or a plain fetch when text is enough. These need no permission, including for pages behind a login. When an isolated session needs credentials, read them from 1Password with `op read` and pipe the password to `agent-browser auth save <name> --url <login page> --username <user> --password-stdin` so it never appears in a command argument.

In T3 Code (your tools include `preview_*`), use its built-in browser first for all browser work: research, testing, checking your own changes, and capturing pages. This is the user's standing request for browser work there, so it needs no separate ask. It gets through where `agent-browser` and claude-in-chrome are often blocked. The user sees the page beside the chat and can take over. It remembers sign-ins across threads, so when a page there needs a login, ask the user to sign in once. The `preview_*` tools exist only in T3 Code, so use `agent-browser` in every other harness, and when a `preview_*` call keeps failing.

When a site blocks one browser, try another isolated one before asking for Dia or reporting the page as unreachable.

Dia is the user's primary browser and may be in active use. Ask before opening or navigating a Dia tab or resizing its window, whatever tool drives it.

<!-- harness: claude -->
Google Chrome is usually closed, so check which browser claude-in-chrome is connected to before acting, and don't launch Chrome to get a connection.
<!-- /harness -->

## Read each 1Password value once

Every `op` call, including a search, asks the user for approval, so keep it to one call per credential per session. When a task needs the same value more than once, write it with a single `op read` into a temporary secrets or env file with owner-only permissions (`umask 077`) in the session's scratch directory, and have later commands and scripts load it from that file.

When the user has named the service but not the item, one `op item list` search is worth its approval. Ask when it leaves several plausible items, or when the service itself is unknown. When delegating, do the read yourself and pass subagents the file path. Never print or read the file's contents yourself. Delete the file when the task is done.
