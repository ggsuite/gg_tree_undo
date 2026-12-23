<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Record the changes of a tree and take them back

## Motivation

- Undo is easy to promise and tiresome to build. With commands every change
  needs a second one that takes it back. With snapshots a whole tree is
  copied because one value has changed
- A `gg_tree` reports each change with its old and its new value. That is all
  undo needs

## Strategy

- Do not ask what somebody wants to do. Record what happens in the tree while
  a function runs
- Keep the recorded changes and the history apart: a step can be used without
  a history, e.g. to take back an edit that has failed
- Leave the number of histories to the app. One per document, page or dialog
  is as easy as one for everything

## UndoStep

- `UndoStep.record(tree, change)` runs `change` and holds what it has changed
  below `tree`: values, and nodes that were added, removed or moved
- `undo()` and `redo()` apply the changes backwards and forwards. The nodes
  stay the same objects, so whoever holds one keeps a valid one
- Values are copied while they are recorded. What changes later does not
  change the step
- When the function throws, what it has changed so far is taken back and the
  error goes on

```mermaid
flowchart LR
  F[a function] -- changes --> T[(tree)]
  T -- old and new values --> S[UndoStep]
  S --> H[UndoHistory]
  H -- undo, redo --> T
```

## UndoHistory

- `add(step)` puts a step on the history and forgets what was undone before
- Steps of one gesture are joined. Dragging a slider is one step, two drags
  are two
- A step that cannot be taken back stays in the history instead of being lost
- `takeAll()` makes one step out of all. A dialog with a history of its own
  hands it over that way when it is confirmed

## When the place is gone

- A node is put back where it was. When its neighbors have changed meanwhile,
  it comes back as near to its old place as possible
- An undo that fails half way is worse than one that is a little off

## Open Points

- Only the tree is recorded. A file that was written while the function ran
  stays written
- A list or map that is changed in place is not reported by the tree, and so
  not recorded. Set a new one instead
- The length of a history is not limited
