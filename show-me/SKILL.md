---
name: show-me
description: Explain code, a pipeline, a table or a method big picture first - a diagram of how the parts connect, a map of what each part does - then zoom into the one piece the user picks, and end with one check-your-understanding question. Only when the user types /show-me.
disable-model-invocation: true
argument-hint: "[file, folder, table, pipeline step or idea]"
---

# /show-me: the big picture first, then one piece at a time

The user typed `/show-me <thing>`. Give structure before detail.
Read the real files and tables first (read-only); never explain from memory or guess.

## The tag
Start every chat reply made under this skill with **`[show-me]`** on its own line. Only in chat: never in a file,
notebook, diagram file or anything other people read. The skill ends when the user says so or moves on; then drop the tag.

## Step 1: the big picture (one message)
- **One sentence:** what the thing is for, and where it sits (what feeds it, what reads its output).
- **A diagram** of how the parts connect: inputs → steps → outputs, with table or file names on the boxes and one
  verb on each arrow. In this app, draw it inline with the diagram tool (`mcp__visualize__show_widget`; call its
  `read_me` first). If that tool isn't available, use a Mermaid block in chat. 5-12 boxes; group the rest.
- **A map:** a short table, one row per part: name, what it does in plain words, the key file:line or table.
- End with: "Which part do you want to zoom into?" and wait.

## Step 2: zoom in (one part per message)
- What the part takes in, what it does, what comes out. One concrete example (one clinic, one claim line, one row) traced
  through it, with real values from the data or a toy example marked as toy.
- Point to the code by file:line; quote at most ~15 lines, the ones that matter. Explain any function a beginner
  wouldn't know (window functions, `explode`, `QUALIFY`, lambdas).
- Say why it is built this way, if the code, docs or run notes say so. If not, say "not documented".
- Offer: zoom further, go to the next part, or stop.

## Step 3: check (when the user stops or after 2-3 zooms)
Ask **one** question about how the parts connect or why a step exists (not a number puzzle), then wait. Mark the answer
briefly (what's right, the one fix). Offer one more or stop. One question per message.

## Saving
Only if the user asks: save the diagram as a Mermaid block in a Markdown file in the project folder (`docs/`), with no tag
and no mention of the skill.

## Feedback log
Add a dated line when the user says what helped or annoyed them.
