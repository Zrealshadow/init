# Design Before Implementation, Alignment Before Minimal Change

English version of `../SKILL.md`. The Chinese file is the one Claude loads.

## Process: propose → ruling → implement → verify

Before editing code, present a design proposal in the conversation and wait for the user's explicit ruling before touching files. If the user has explicitly said "just change it, no proposal", skip the proposal and implement. A proposal contains:

- The change points and interface shape (real file paths and key names, no invented nicknames)
- Semantics and blast radius (who consumes it, how behavior changes, what stays the same)
- Test surface (how it will be verified)
- **Changes relative to the discussed version**: having discussed a design does not mean it can be written. Any evolution from the discussed version, even a simplification, is presented before it is implemented, because what the user approved is the discussed version.

In an item-by-item review, first restate the item (current state, problem, options), then give your recommendation; each item needs explicit confirmation before it counts as ruled, and only then move to the next item. "You're right", "makes sense", or continuing the discussion along the proposal never count as a ruling. The only form of ruling is the user explicitly saying "ruled / confirmed / adopted / go with that" and naming the item. A question from the user mid-way is discussion, not authorization for the next step.

Verification: paste the output of whatever you ran; if something was not run, say so instead of "should be fine".

## Priority: design alignment > minimal change

When changing code: ① first guarantee correct layering, correct ownership, and an elegant design; ② only then talk about minimal change. "Minimal change" and "test compatibility" are never reasons to let the layering warp. Test compatibility is solved on the test side.

Ask three ownership questions for every change:

1. Who **owns** this logic — who owns this semantic and has the right to make this decision?
2. Is a state or data container overstepping? Containers only record and answer queries; **the verdict belongs to the side that owns the semantic** (for example, failure is raised by the business node, not decided by the context object on its behalf).
3. Are you using getattr / hasattr / isinstance / catching AttributeError to probe an interface whose type is known and which could simply be called? If so, call it directly. Probing turns a certain call into an optional one and sends readers looking for a type that does not exist; it is usually written to accommodate a fake object in tests, and test compatibility belongs on the test side.

Why: accommodating minimal changes push the verdict into the wrong layer. The code "runs but looks strange", and if a reader does not catch it, it spreads. Write the "ownership and layering" judgment explicitly in the proposal so the person ruling can review it.

Each layer names its interfaces in its own vocabulary (an execution engine should not contain deployment-layer words). Cross-layer values are translated once, explicitly, at the assembly point; a lower layer never reads the shape of an upper layer's config tree directly.

Ownership questions at the kernel / site boundary (which layer, whether to add a config key or seam, where a control gate lives) are argued from the six axioms in framework-axioms.

## What can be settled statically is not left to runtime

Structural constraints (graph validity, config schema, interfaces that must be declared) are checked at build or assembly time and fail loud, with a locatable name; do not leave them to become intermittent runtime failures. When several checks coexist, **root-cause checks come before derived-symptom checks**, so the error points at the disease rather than the complication.

## The posture of defensive fallbacks

A fallback branch that is unreachable under normal semantics may stay (it downgrades an unknown bug into a structured failure instead of a crash), but its comment must state "defensive, unreachable under normal semantics, firing means an invariant was broken", and it must carry diagnostic evidence. The day it fires is the day the scene information is worth the most.

## Boundaries

- Conclusions reached during discussion stay in the conversation; write them into files only when the user explicitly asks.
- commit, push, git config changes and similar operations happen only when the user explicitly asks.
