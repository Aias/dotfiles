---
name: pr-guidelines
description: >
  Use when opening, updating, or commenting on a GitHub PR through any tool (`gh pr create`/`gh pr edit`,
  `pull_request_*`, a harness's built-in PR tools, or a GitHub MCP): drafting title/body, choosing base
  branch, refreshing the description after pushes, or signing a comment. Triggers on
  "create PR", "PR description", "update the PR", and PR comments.
global_category: Workflow
---

# PR guidelines

## Base, commits, and branch

An existing PR records its base (`gh pr view --json baseRefName`). For a new one, use the repo's development branch if it has one, the default branch if it doesn't, or the feature branch this work builds on. Fetch the base and diff against `origin/<base>`, since a local copy may be stale. When the session spans several repos, pass `-R <owner>/<repo>` to every `gh pr` command, because `gh` otherwise picks the repo from the working directory.

The PR contains the branch's commits. Commit the task's own changes first, leave unrelated working-tree changes out, and mention them.

Name the branch for its ticket when there is one (`<handle>/proj-1234`), so the tracker links the PR. Otherwise name it for the change (`<handle>/checkout-retry-backoff`), without inventing a ticket number.

## Publishing

Opening a PR needs the user's go-ahead. Open it as a draft with an explicit base, and pass the body with `--body-file` so its formatting survives the shell. A request for a draft description ends with the text.

After each push, compare the title and description with the full diff and rewrite them around the final scope. Publish the update on a PR you opened or were asked to work on. For anyone else's PR, hand over the text.

<!-- harness: devin -->
Devin opens and edits PRs with its built-in git tools (`git_create_pr`, `git_update_pr`, `git_view_pr`) rather than `gh`, and every convention here applies unchanged. Use `git_view_pr` where this skill reads PR state with `gh pr view`, and pass multiline bodies to the PR tools as a `file://` URI.
<!-- /harness -->

## Title

Say what changed in plain sentence case, short and specific, without a commit-style prefix (`feat:`, `fix:`) or the ticket number.

## Description

Open with a paragraph on why the PR exists: what is broken, missing, or needed. Follow with bullets for what changes and why. After three or four bullets, start a new group with a sentence of prose, so a reader can skim the paragraphs for the gist and the bullets for detail. Use this flat structure at every size, without headers or checkboxes, even when a PR tool suggests a `## Summary` template.

A small PR needs one or two sentences, plus a screenshot or video if the change is visual.

<!-- harness: codex -->
For complex PRs, lean toward a little more detail. Three or four substantive sentences or short bullets often give enough room to explain the problem, resulting behavior, and key implications or tradeoffs.
<!-- /harness -->

- Write in the present tense ("Adds validation for empty inputs") and drop subject pronouns. Use "we" for team decisions and "I" only for first-person observations.
- Make clear which behavior is already on the base branch and which the PR introduces. Leave out individual commits and problems that existed only partway through the branch.
- For a secondary change, state the change, the new behavior, and why it is better. Group small related changes at the end with "Also:".
- Mention edge cases in passing, and link tickets, Slack threads, Figma files, and related PRs where they come up. Put `Fixes <ticket>` or `Closes <ticket>` on its own line near the top or at the bottom.
- Mention a rejected alternative briefly when someone reading only the diff would ask "why not X?" and the approach was tried or ruled out during the work.
- Explain how to test only when it isn't obvious: which page to visit, what data has to exist, and what to look for.

Leave out what GitHub already shows or the reviewer assumes: file-by-file listings, counts and diff stats, mechanical edits restated from the diff, and check results ("all tests pass"). Also leave out the story of how you decided, step-by-step behavior flows (unless a race condition or ordering bug needs one), and the phrase "smoke test".
<!-- harness: cursor -->

Cursor appends `Made with [Cursor](https://cursor.com)` to the `gh pr create` command it runs. Remove it with `gh pr edit` right after creating the PR.
<!-- /harness -->

### Screenshots and video

Capture visual changes with the available browser tools. GitHub's CLI and MCP can't upload media, so attach it in the PR editor when a signed-in browser is available and you may edit the PR. Otherwise hand the user the files now, without placeholder text in the body. A private prototype repo needs none unless the user asks.

### Dependent and cross-repo PRs

A change spanning two repos gets one PR in each, on branches named for the shared ticket. Link them to each other with full URLs, and say what each side provides and needs from the other, including causes a reviewer can't see in the diff.

When ship order matters, keep the downstream PR in draft and open its description with `DO NOT MERGE UNTIL <linked PR> IS DEPLOYED TO PRODUCTION`. After the deploy, remove the note and tell the user the PR can be marked ready.

## PR comments

<!-- @> Prefix every GitHub PR comment or review reply with `*<model>:* ` in the same paragraph -->
Comments go out through the user's own GitHub account, so open every comment you post, including inline replies and review summaries, with the running model's name in italics, without its effort level:

*<model>:* <comment body>

Leave the prefix off a draft the user will post themselves. Titles and descriptions are in the user's voice, without AI attribution.
