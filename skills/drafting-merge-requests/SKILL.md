---
name: drafting-merge-requests
description: Use when writing or revising a merge request or pull request title or description, writing commit messages, publishing MR content handed over by a teammate, or when an MR description needs updating after the branch changes 写或改 MR/PR 标题与描述、写 commit message、发布队友交来的 MR 内容、分支变化后更新 MR 描述时使用。
---

# Drafting Merge Requests

## Overview

An MR description lets a reviewer make a judgment within one minute: what this diff changes, why, and whether it is correct. Everything in it is a claim about the diff, stated in identifiers the reviewer can grep.

**Top priority: never add reading friction.** When any rule below conflicts with readability, readability wins. Every sentence must help the reviewer judge; anything the diff already shows (file lists, per-file counts, line-level edits) stays out.

**Language follows the target repository.** Write the MR in the language its existing MRs and README use. The section labels below are given in English and Chinese; pick the set that matches.

## The Title

One line naming what this MR is, at the altitude of the work item it belongs to. When an umbrella MR or issue already defines the task, name the task and let the description point there — the title carries the summary, not the inventory.

## The Description

Open with the judgment material, before any section:
- **What** / **做了什么** — one sentence, the change itself
- **Benefit** / **收益** — what is fixed / faster / now holds, with the number
- **Risk** / **风险** — what could break, and how to roll back

Then short sections by change, not by file: **Symptom → Root cause → Fix** / **现象 → 根因 → 怎么修**, annotated with the commit hash that carries it. Deep root-cause detail lives in the commit log; the description states enough for a reviewer to decide where to look.

**Hashes are read, never written ahead.** Cite only commits that already exist, and copy the hash from `git log`. If the commit has not been made yet, leave a placeholder and fill it in afterwards.

**No file inventories.** Describe a change at the level of its pattern ("every script's interpreter line now calls `python3` instead of the venv path"), not as a list of touched files with counts. Name a file only when the reviewer needs that specific file to judge the change.

**Every reference is a real identifier:**
- Full repo-relative paths — `services/api/router.py`, not `router.py`
- Actual names for functions, config keys, statuses, classes — `handle_retry`, `max_retries`, `Status.timed_out`
- Standard terminology. Coined shorthand is fine in conversation; in an MR it becomes a term the reviewer cannot look up. "request timeout check", not "the guard".

**Scope matches the MR's purpose.** A correctness or validation MR describes what was broken and what now holds. Cleanup and refactoring that rode along stay out of the description unless they are the point of the MR.

**Only tracked files appear.** A reviewer sees the diff and the repo — nothing else. Content worth stating goes in the description itself; content from an untracked note gets restated, not linked.

**Describe the delta.** What changed from what, not what the tree currently contains. A design document is the opposite: it describes the current design and never the change. Keep the two apart; design docs follow design-doc-style.

## Commit Messages

One title line, then two to four lines of what changed and why. No narrative, no investigation log, no list of attempts. The MR description and the commit log share one voice: claims about the diff, in real identifiers.

## Before Handing It Over

Check every path in the draft against the tree: a path in neither the source nor the target branch is a broken reference; a path only in the target branch is a deletion, correct to mention as such. Check every commit hash resolves with `git log -1 <hash>`.

## Content From a Teammate

Handed-over text is a fact source, not a finished description. Trace the commits yourself before publishing: placeholder names (`handle_xxx`) need resolving, and files central to a causal chain are often missing from the summary. Report what you added or corrected when you hand it back.

## Common Mistakes

| Mistake | Why it misleads |
|---------|-----------------|
| "X merged into group Y" | Hides that X was split across two files. Name source key → destination file. |
| "the whole `retry` family" | A key removed from six files reads as a whole config group being retired. |
| Referencing an untracked design note | The reviewer cannot open it. |
| Coined shorthand from a commit message | Not a term anyone can search. |
| "3 files" / "six configs" / "×4" | Counts rot and help no judgment. Describe the pattern instead; don't swap them for a file list either. |
| Per-file bullet lists | The diff already shows them; they bury the conclusion. |

These distort in one direction: they make the change sound smaller and tidier than it is, so a reviewer under-weights the risk.
