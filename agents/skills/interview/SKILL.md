---
name: interview
description: >
  Interview the user to stress-test a plan or clarify requirements before implementation, then record the decisions. Use when the user requests an interview or design-questioning session.
---

Using the available context from our conversation – a formal spec in a plan document, or a less formal set of messages from the current chat – interview me in detail about anything that matters: technical implementation, UI & UX, concerns, tradeoffs, edge cases, scope. Surface what isn't obvious; skip what is. Obvious means answerable from the spec, the codebase, or an established convention; anything resting on my intent, a tradeoff, or unstated scope is not obvious, however likely the answer feels.

Rules:

- **Work the design tree in frontier rounds.** Sketch the dependency order before the first question — which decisions gate which. The frontier is every question whose prerequisites are settled; ask the whole frontier each round, and hold back any question that depends on another still open this round. Use the harness's question tool (AskUserQuestion in Claude Code, `request_user_input` in Codex), within the active tool's question limit, prioritizing the decisions that unblock the work; fall back to numbered prose questions in one message. After each round, recompute the frontier — answers prune branches and unblock new ones.
- **Resolve facts yourself, off the user's turn.** If a question can be answered by reading source, git history, tests, or types, do that instead of asking — only ask what the code cannot tell you. Dispatch lookups as background subagents and ask the rest of the frontier meanwhile: a running lookup is an unsettled prerequisite, so only its downstream questions wait for it.
- **Recommend an answer for every question.** State your pick and why in one line, then ask. In the question tool, put your recommendation first and append "(Recommended)" to the label. Freeform questions: lead with "I'd suggest X because Y — does that hold, or are you thinking differently?"
- **Ask about what the user would observe.** Phrase each question as a concrete scenario ("the upload finishes after the user has left the page"), not design shorthand.
- **Recommend the simplest correct answer.** Skip a parameter when the unbounded behavior is correct, and prefer an existing good-enough mechanism over new schema or plumbing when its failure case is rare and tolerable.
- **Keep freeform answers cheap.** A sentence or two max. If the answer would be longer, restructure as multiple choice.
- **Redraw the structure when answers drift.** When answers start contradicting the opening framing, pause the rounds and re-present the whole design as a diagram for confirmation.

The interview is done when the material decisions are settled and the remaining assumptions are explicit. Then write the findings into the existing plan or spec document; if none exists, create one.
