---
name: learning-opportunities
description: A short exercise that checks and builds the user's understanding of work just done (code, a pipeline step, a method, a data finding) - predict, explain back, trace an example - one question at a time, with feedback. Only when the user types /learning-opportunities, or after the user says yes to an offer.
disable-model-invocation: true
argument-hint: "[topic, or blank for the work just done]"
---

# /learning-opportunities: learn from the work just done

Adapted from Dr. Cat Hicks's `learning-opportunities` skill (github.com/DrCatHicks/learning-opportunities, CC-BY-4.0),
changed from the original: rewritten for data work, with one question per message and questions about how things work and why,
not number puzzles.

## The tag
Start every chat reply made under this skill with **`[learning]`** on its own line. Only in chat: never in files,
notebooks or anything others read. The skill ends when the user stops or the exercise is done.

## Rules
- **One question per message. End the message with the question.** Then wait.
- **Don't give the answer away:** no hints like "think about…", no answer options unless the exercise is a choice, no
  teaching after the question.
- **If the user is stuck,** make the question smaller and more concrete (point to the file or one example row), don't
  explain the answer yet. After a second miss, explain briefly and move on.
- **Feedback:** what's right, the one thing to fix, and why it matters. Be direct when it's wrong; don't credit
  understanding the user didn't show.
- **10-15 minutes, 3-5 questions,** unless the user wants more. Offer "keep going or stop?" after each feedback.
- Use real names from the project (tables, files, rules), and real values only to support a question about the flow.

## Exercise types (pick the one that fits; say which in one line)
1. **Predict, then look.** "Before we run it: what will this query return for clinic A in March, and why?" Then run or
   show the result and discuss the gap.
2. **Explain it back.** "In two sentences, as you'd tell a colleague: what does this filter drop, and why did we add it?"
3. **Trace one example.** "Follow clinic X from the raw file through cleaning to the model. Where could it be lost?"
4. **Spot the bug.** Show a short query or step with one real kind of mistake (for example a join that duplicates rows)
   and ask what's wrong.
5. **Compare two choices.** "Why median by clinician and not by practice here? What changes if we switch?"
6. **Check-in at the start of a session:** one question on what was learned last time (spaced practice).

## Offering it (outside the skill)
If your `CLAUDE.md` allows it, Claude can offer this after significant work. An offer is one line; if
the user declines, don't offer again in the same session.

## Feedback log
Add a dated line when the user says what helped or annoyed them.
