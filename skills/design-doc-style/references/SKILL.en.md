# Design Document Style

English version of `../SKILL.md`. The Chinese file is the one Claude loads.

## Positioning and naming

- A design document is **the design and execution semantics of one system or subsystem**, readable on its own by a developer who lacks context. It is not an MR record and not a change log.
- Title style: `{project}-{subsystem} design`; documents of the same project form a family of names.
- Sibling documents link to each other: upstream and downstream subsystems reference each other in the background section.

## Content discipline

- **Describe, do not record changes**: nowhere in the document does "this refactor / compared with the old version / X was retired" appear. Present the correct current design directly ("the correct form is…"). The motivation for a change belongs in the MR description and the changelog.
- **For readers without context**: the document opens with a background section — system positioning (what it connects to upstream and downstream), key terms (with the English term attached, e.g. 幂等 idempotent), and a reading route (what section N covers).
- The background gives the **general form of the business motivation** (e.g. "supports free orchestration per business scenario") with one or two real examples. Do not explain only the mechanism.
- What the application side can customize is written as customizable; never present one consumer's specific choice as framework behavior.
- Progress layer by layer: the static layer and the runtime are separate chapters. Introduce the building blocks (data structures, state definitions) first and the main loop or scheduler last; never open with the main loop. Readers need the vocabulary of the building blocks before they can follow the main loop; mixed together, every step of the loop has to stop and define a term.
- Every chapter is divided into subsections. The core chapter (execution semantics / state machine) gets the most space: state definitions → transition rules → **a moment-by-moment worked example** (the diagram marks the state of every element at every moment, with a legend inside the diagram, never explained only in the prose).
- Close with a **quick-reference table** of common shapes and configuration combinations, plus an **extension guide** (to add a new X, what to touch and what not to touch).

## Diagrams first

- Use diagrams generously and prose sparingly; structure, layering, state transitions and data flow are always drawn.
- **Keep text inside diagrams sparse**. Too much text turns a diagram back into a wall of words; details go in the prose beside it.
- Layout: hierarchies and flowcharts **stack vertically** (horizontal layouts break on narrow screens and most renderers).
- Key terms are labelled on the diagram where they live, not only defined in the prose.
- Tooling: mermaid covers class, flow and state diagrams. When the layout needs precision or the target platform's renderer fails (e.g. subgraph direction ignored), hand-draw an SVG instead. After writing, preview to confirm the rendering.
- List-shaped content (lists of roles, lists of responsibilities) uses bullet points, not long paragraphs.

## Division of labor with other skills

- Platform document mechanics go through the matching tool skill (Feishu → lark-doc); this skill only governs content organization and style.
- Chinese prose conventions (punctuation, term typography) are covered by tech-doc-style-chinese.
- MR descriptions run in the opposite direction: an MR describes the change (delta), a design document describes the present. Keep them apart; MR rules are in drafting-merge-requests.
