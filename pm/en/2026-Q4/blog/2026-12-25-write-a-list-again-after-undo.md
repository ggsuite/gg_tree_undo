<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Write a list again after undo

## Motivation

- A step keeps copies of the values it has changed. Undo and redo write such a
  copy back into the tree
- The copy of a list was a `List<Object?>`. No list written in code and no
  decoded list has this type, so the next write of an app to the same value
  threw
- The app had done nothing wrong: before the undo the same write worked

## Strategy

- Show the problem first: tests that write a value once more after undo and
  after redo
- Copy a list the way documents are copied elsewhere, instead of with a rule of
  its own
- Record everything that was recorded before, also lists with values JSON does
  not know

## A list that comes back

```dart
final step = UndoStep.record(
  tree,
  () => tree.set<Object>('./#days', [3]),
);
step.undo();
tree.set<Object>('./#days', [4]); // Threw before
```

- A list that comes back is a `List<dynamic>`, the type decoding gives. The maps
  and lists in it are copied as well
- The exact type of a nested list is not kept. Dart offers no way to copy it
  without knowing it

## What is tested

- A list from a literal and a decoded one, each replacing the other
- A list within a map, and maps within a list
- A list with a date in it is recorded, and comes back

## Dependency updates

- `gg_json` 4.4.0 compares the kind of a value when it is replaced, not its
  type. So any list replaces a list, also one that came back
- `deepCopyList` of `gg_json` makes the copy

## Open Points

- An app that reads `List<int>` has to convert what comes back, just as it has
  to after loading a document
- A map literal with a narrow static type, such as `{'days': [1, 2]}`, takes no
  `List<dynamic>`. Undo throws there, as it did before. Declare such a map as
  `Map<String, dynamic>`
