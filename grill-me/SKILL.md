---
name: grill-me
description: Interview the user one question at a time before an analysis, memo or customer answer starts, until the question, units, filters and output are pinned down; ends with a short brief to agree on. Only when the user types /grill-me.
disable-model-invocation: true
argument-hint: "[what you are about to work on]"
---

# /grill-me: pin the question down before any work

The user typed `/grill-me`. Before any query, code or draft, interview them until the work is defined well enough that two
people would build the same thing. Ideas from github.com/mattpocock/skills (`grill-me`, `grilling`), rewritten for data work.

## The tag
Start every chat reply made under this skill with **`[grill-me]`** on its own line. Only in chat: never in a file, notebook,
query, doc or anything other people read. The skill ends when the user agrees the brief or says "stop"; then drop the tag.

## How to ask
- **One question per message.** End the message with the question. Wait for the answer.
- **Give your recommended answer** with each question, and one line on why: "My suggestion: count by practice, because a
  contract is per practice." The user decides; you suggest.
- **Look facts up yourself, don't ask them.** If the answer is in the code, a table, the project's `STATUS.md`,
  `docs/issues.md` or memory, check it (read-only) and state it: "The run uses the March extract (config.py:12)." Ask only
  about choices.
- Plain English. Define any term the first time.
- Go from big to small. Skip a topic that is already clear. Most briefs need 5-10 questions, not 20.

## What to cover (in this order, skip what's settled)
1. **The decision.** Who will use the answer, and what will they do differently with it?
2. **The unit.** One row = what? (a claim line, a clinic, a clinic x month)
3. **The population and filters.** Which groups, categories, places, time window; what is out, and why.
4. **The measure.** Exactly what number: median, mean, share; weighted by what; counted by clinician or by practice.
5. **The reference point.** What will the number be compared with (market median, Medicare, last year, the customer)?
6. **The output.** Table, figure, memo, notebook; who sees it; is it for people outside the team (then: what must stay out).
7. **Done and wrong.** What result would surprise you? What would make you change the plan? What check proves it's right?

## The brief (the last message)
When the questions are answered, write the brief in chat (not a file, unless the user asks):
- **Question** (one sentence) · **Unit** · **Filters** · **Measure** · **Reference point** · **Output and audience** ·
  **Checks** · **Open decisions** (anything the user said "not sure" to).
Then ask: "Agree, or change something?" Work starts only after a yes.

## Feedback log
Add a dated line when the user says what helped or annoyed them.
