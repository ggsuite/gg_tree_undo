<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# gg_tree_undo

[![pub package](https://img.shields.io/pub/v/gg_tree_undo.svg)](https://pub.dev/packages/gg_tree_undo)

Undo and redo for gg_tree: record the changes of a tree as steps, take them
back, make them again, and keep one history per place.

## Motivation

Undo by commands needs a command for every change, and a way back for each of
them. Undo by snapshots copies a whole tree for one changed value. A
`gg_tree` reports every change with its old and its new value, so neither is
needed: run any code, and what it has changed is one step that can be taken
back.

- A step holds changed values, added, removed and moved nodes alike
- The changes of one gesture, e.g. of dragging a slider, are joined
- What a failed edit has changed can be taken back as a whole

## Installation

```bash
dart pub add gg_tree_undo
```

## Usage

Record what a function changes, and add it to a history:

```dart
// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';
import 'package:gg_tree_undo/gg_tree_undo.dart';

void main() {
  final rose = Tree<Json>(key: 'rose', data: {'height': 40});
  final garden = Tree<Json>(key: 'garden', data: {}, children: [rose]);
  final history = UndoHistory();

  // Whatever changes in the tree while the function runs is one step
  history.add(
    UndoStep.record(garden, () {
      rose.set('./#height', 60);
      garden.addChildren([Tree<Json>(key: 'tulip', data: {})]);
    }),
  );
  print('${rose.data['height']} cm, ${garden.children.length} plants');

  history.undo();
  print('${rose.data['height']} cm, ${garden.children.length} plants');

  history.redo();
  print('${rose.data['height']} cm, ${garden.children.length} plants');
}
```

It prints:

```text
60 cm, 2 plants
40 cm, 1 plants
60 cm, 2 plants
```

## Limitations

- Only changes of the tree are recorded. What else a function does stays
- A list or map changed in place is not reported by the tree. Set a new one
- A list that comes back is a `List<dynamic>`, as after decoding. It can be
  written again, but reading it as `List<int>` throws. A map literal with a
  narrow type such as `Map<String, List<int>>` cannot take it: declare it as
  `Map<String, dynamic>`
- When the place a node was at is gone, the node comes back as near to it as
  possible

## Documentation

- [API reference](https://pub.dev/documentation/gg_tree_undo/latest/)
- [Changelog](CHANGELOG.md)

## Status

New. The API is used by few apps so far. Breaking changes come with a new
major version.

## License

MIT — see [LICENSE](LICENSE).
