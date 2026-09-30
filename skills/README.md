# Skills

Personal Claude Code skills, usable in any project. `build.cc.sh` symlinks each
directory into `$CLAUDE_CONFIG_DIR/skills/` and `CLAUDE.md` (the routing table
below) to `$CLAUDE_CONFIG_DIR/CLAUDE.md`; to install by hand, symlink or copy
them into `~/.claude/`.

| Skill | Use |
| --- | --- |
| `design-first` | Propose before editing; design alignment over minimal change; ownership questions for every change |
| `code-minimalism` | Comments state constraints, not history; minimal tests with no comments; delete dead code and config; interface count never exceeds real use cases |
| `framework-axioms` | Kernel / site framework design: which layer owns what, single site seam plus registry, one source per number, control gates at the consumer, real-run verification of cross-layer wiring |
| `concise-analysis` | Causal chain plus one-line fix first, detail on request; diagrams over prose in documents |
| `design-doc-style` | Design documents for readers without context: background section, diagrams first, current design not changes |
| `drafting-merge-requests` | MR titles, descriptions and commit messages a reviewer can judge in one minute |

`CLAUDE.md` is the global routing table: one line per skill saying when it
applies, loaded into every session. Skill descriptions already trigger on their
own; the table raises the hit rate and fixes the order when several apply.

Each `SKILL.md` is the version Claude loads. `references/` in each directory
holds the same content in the other language.
