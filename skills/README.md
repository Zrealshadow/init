# Skills

Personal Claude Code skills, usable in any project. `build.cc.sh` symlinks each
directory into `$CLAUDE_CONFIG_DIR/skills/`; to install by hand, symlink or copy
a directory into `~/.claude/skills/`.

| Skill | Use |
| --- | --- |
| `design-first` | Propose before editing; design alignment over minimal change; ownership questions for every change |
| `code-minimalism` | Comments state constraints, not history; minimal tests with no comments; delete dead code and config |
| `concise-analysis` | Causal chain plus one-line fix first, detail on request; diagrams over prose in documents |
| `design-doc-style` | Design documents for readers without context: background section, diagrams first, current design not changes |
| `drafting-merge-requests` | MR titles, descriptions and commit messages a reviewer can judge in one minute |

Each `SKILL.md` is the version Claude loads. `references/` in each directory
holds the same content in the other language.
