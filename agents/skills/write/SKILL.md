---
name: write
description: >
  Draft or revise a written deliverable such as documentation, a PR description, an issue, a message, or agent instructions.
  Use for explicit prose editing and /write. Routine status updates use the standing writing rules.
global_category: Writing
---

# Write

Write for an intelligent reader who has not seen the investigation or conversation behind the text. Preserve the user's meaning and level of certainty.

## Clarity

<!-- @> Lead with the answer -->
Lead with the answer or needed action, then the context that makes it understandable. Name code by its role before giving the identifier, such as "the retry limit (`maxAttempts`)". Define unfamiliar terms and use the project's own terms consistently.

Give each paragraph one main point. Explain a cause before its fix. Leave out details that don't change what the reader understands or does.

Preserve necessary qualifications. Replacing "some requests fail" with "requests fail" changes the claim. Say which parts are evidence and which are inference.

## Voice

The user's own voice comes from what they type to agents, so match that:

- They describe what someone sees or does ("if you tap outside the drawer it should close"), and rarely describe the code on its own.
- They give the reason in the same sentence, joined with "so", "because", "since", or "so that". Sentences run about 16 words, with a long one now and then.
- They use contractions, say "we" and "our" for the team, and put examples inline with "like" or "e.g."
- They say how sure they are, in ordinary words: "I think", "probably", "maybe we could".
- They pick the most ordinary word that fits: "contain", not "hold".

Fix the spelling, punctuation, and capitals that typing quickly leaves out. Don't quote the user or repeat their exact phrasing.

<!-- @> Write full sentences with a person or program doing something; omit em dashes, semicolons, negate-then-reframe, numbered openers ("Three things changed:"), filler, and promotion -->
Leave out em dashes, semicolons, "it's not X, it's Y", "it does this, never that", openers that announce a count ("Three things changed:"), labels such as "Short version:", trailing "-ing" clauses that add no fact, praise, and generic conclusions. Use sentence case in headings and straight quotation marks. Use lists and headings where they help the reader find information. Bold labels in front of bullets are fine in PRs, tickets, and other writing about code, but not in anything for outside readers, such as a blog post, an essay, or a message to a customer.

A pull request:

> We're three major versions behind on the date picker, and customers keep telling us that they can't use it with a keyboard. v6 fixes that, so this PR upgrades us.
>
> v6 also changed how you pass in a date range. We only use ranges on the two report pages, so that's where most of the diff is. We can delete our own code for closing the picker when you tab out, since v6 does that for us.

An explanation:

> If a customer changes their address during checkout, we recalculate the shipping but forget to recalculate the tax, so they see the tax for their old address until they reload the page.

A message to someone outside the team:

> Hi Dana, we added the new size chart to your staging site if you'd like to take a look. Do you want shoppers to see half sizes that are sold out, or should we hide them? Right now we show them as sold out.

## Backwards English

Agents often write sentences that a reader has to decode. These are the usual causes:

| Cause | Backwards | Plain |
| --- | --- | --- |
| A thing or an idea does what only a person can do | The draft knows its owner and refuses edits from anyone else. | Only the person who created a draft can edit it. |
| A process is the subject | Reordering triggers a save. | We save the list when you drag an item to a new place. |
| Small words are missing | Files the importer skips get a retry. | We try again to import the files that were skipped. |
| Nouns are stacked | checkout address validation error state | the error that customers see when we can't validate their address |
| "The" introduces something new | The fallback handles the rest. | If a store doesn't have its own logo, we show ours. |
| A word could be a noun or a verb | The check flags block the run. | The build stops when a check fails. |
| Fragments are joined with commas or ", and" | Two retries, no alert, and the job goes green. | The job retries twice. If both fail, it still reports success and doesn't alert us. |
| A denial stands in for a fact | Nothing is lost when nobody saves. | We save the draft every few seconds, so people don't have to. |

Start such a sentence again from what it means. Reordering it, chopping it up, or swapping in synonyms leaves the problem in place.

## Words to avoid

These are fine as real names in the code or when they are literally true ("Maria owns the export job"). Anywhere else, use the plain word:

| Avoid | Write |
| --- | --- |
| has the, has no, with no | the ordinary verb: "the other photos are in the archive", "we don't have a test for this" |
| gate, gated | "only runs if", "is behind the `x` flag", "waits for" |
| hold, carry | contain, include |
| keep, stay | "is still", "doesn't change" |
| land, ship | merge, release, appear |
| sit, live | "is in", "is at the top of" |
| read (for a label or a value) | say, show |
| cover | include, apply to, test |
| settle, pin | decide, fix, set |
| own, name (as verbs for a thing) | "is responsible for", "is called", list |
| surface (verb), surface (noun) | show, report, page, screen |
| seam, shape | "where the two meet", format, fields, structure |
| earn, buy, win, want, see, know, reach, speak, touch, hug (for a thing) | say what happens |
| load-bearing, footgun, plumbing, golden, provenance, runbook, hydration (outside its framework meaning) | important, easy to misuse, setup, expected, source, instructions, loading |
| preflight, smoke, triage, mint, weld, wire, flight, inflight, sugar, artifact, contract, bring up | check, quick test, sort, create, connect, running, shorthand, file, agreement, start |
| honest, genuine, fair, pushback, precisely | leave it out |
| today, tomorrow | now, or the date |

## Deliverables

### PR descriptions and commit messages

Describe the problem before the solution, from a single authorial point of view, at the final scope. Follow `/pr-guidelines` when preparing PR prose or GitHub comments.

### Messages to people

Write casual paragraphs in the user's voice. Stay within what that person asked about or has already seen, and leave out internal names, internal reasoning, and self-justification. Phrase requests as questions or offers.

### Documentation

Match the surrounding documentation's scope. Explain public behavior and durable concepts, and describe what happens to the data and what does it. Document internal details only where the surrounding material calls for them. Verify technical claims against the implementation.

Use relative file links in repository documents. Keep absolute machine paths in local artifacts only.

### Agent instructions

Write down what the agent can't infer: preferences, constraints, permissions, and facts about the environment. Give the condition and the reason, since current models apply "never" and "always" literally. Teach a preference with a representative example from a fresh case, distinct from the incident that prompted it. When revising, look first for a rule to rewrite or remove.

For prompts in a product:

- Describe the intended output. "An empty room" works better than "no people in the room".
- Give the model reference data it needs only occasionally, such as a route map or a schema, through a tool it calls on demand.
- Cache a prompt prefix only when later calls reuse it exactly, and check the provider's caching rules first.

Read the finished text once for missing context, unsupported claims, and words from the list above.

Sources: [Mariven's writing guide](https://gist.githubusercontent.com/Mariven/17c2223a1293559a0b6868fbb136fedd/raw/cc1530c05f7b93abbb3896dd716a8f4072e870b0/code-style-section-3.md) and ["Why is AI-generated language so hard to understand?"](https://arxiv.org/abs/2610.29162)
