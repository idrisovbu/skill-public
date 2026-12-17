---
name: verify-numbers
description: Trace every number in a draft, slide, memo, notebook or answer back to the table, filters and query that produce it, re-run what needs re-running, and mark each number verified, mismatched or not checked. Only when the user types /verify-numbers.
disable-model-invocation: true
argument-hint: "[file path, or 'last answer']"
---

# /verify-numbers: every number has a source

The user typed `/verify-numbers <target>`. The target is a file (memo, deck text, notebook, workbook notes), a pasted
text, or "last answer" (your previous chat reply). Goal: no number reaches a reader unless it was checked against data
in this session. Idea from github.com/obra/superpowers (`verification-before-completion`): evidence before claims.

## The tag
Start every chat reply made under this skill with **`[verify-numbers]`** on its own line. Only in chat: never in the
checked file or any output others read. The skill ends when the table is delivered and any fixes are agreed.

## Steps
1. **List the numbers.** Every count, rate, share, dollar amount, date and ratio in the target, with where it appears
   (slide 6, memo section 3, line 42). Skip numbers that are labels (a billing code, a rule number, a year in a title).
2. **Find each source.** For each number: the table or file it should come from, the filters (time point, group,
   category), and the run (its date or version). Use the project's exports, run notes and code.
   If the source is unclear, say so; don't pick one silently.
3. **Check it.**
   - From a local export (CSV, xlsx): read it and compute.
   - From a database: re-run a read-only query (ask before querying a very large table).
   - Derived numbers (shares, differences, "9 in 10"): recompute from the parts.
   - Never mark a number verified from memory, from an earlier chat message, or from another doc that quotes it.
4. **Report** as a table in chat:

   | # | Number as written | Where | Source (table / file, filters) | Found | Status |
   |---|---|---|---|---|---|

   Status: **verified** (matches, after rounding as written), **mismatch** (give the right value), **stale** (right
   for an older run), **not checked** (say why: no access, source unknown, too costly - ask before a large query).
5. **Summary line:** "N verified, N mismatches, N not checked." Then propose fixes for mismatches; edit the file only
   after the user says yes (and never a copy that was already sent).

## Also check
- Rounding and units match the source (dollars to 2 decimals, shares as % of what base).
- The same number is the same everywhere in the target (slide 3 and slide 7).
- Text for people outside the team: no confidential values or names.

## Feedback log
Add a dated line when the user says what helped or annoyed them.
