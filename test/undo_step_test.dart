// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:gg_tree/gg_tree.dart';
import 'package:gg_tree_undo/gg_tree_undo.dart';
import 'package:test/test.dart';

void main() {
  late Tree<Json> tree;
  late Tree<Json> a;
  late Tree<Json> b;
  late UndoHistory history;

  setUp(() {
    a = Tree<Json>(key: 'a', data: {'x': 1});
    b = Tree<Json>(key: 'b', data: {});
    tree = Tree<Json>(key: 'root', data: {}, children: [a, b]);
    history = UndoHistory();
  });

  void edit(void Function() change, {Object? gesture}) =>
      history.add(UndoStep.record(tree, change), gesture: gesture);

  test('records only what is of interest', () {
    final step = UndoStep.record(
      tree,
      () => a.set('./#route/active', 'x', extend: true),
      isRecorded: (path) => !path.startsWith('route'),
    );
    expect(step.isEmpty, isTrue);
    history.add(step);
    expect(history.canUndo, isFalse);
  });

  test('takes back what an edit has changed before it failed', () {
    expect(
      () => UndoStep.record(tree, () {
        a.set('./#x', 2);
        b.parent = null;
        throw StateError('failed');
      }),
      throwsStateError,
    );
    expect(a.data['x'], 1);
    expect(tree.children, [a, b]);

    // And it does not go on recording
    edit(() {});
    a.set('./#x', 9);
    expect(history.canUndo, isFalse);
  });

  test('undo() and redo() know every kind of change', () {
    final before = tree.toJson();
    final step = UndoStep.record(tree, () {
      a.set('./#x', 2);
      b.key = 'c';
      final d = Tree<Json>(key: 'd', data: {});
      tree
        ..addChildren([d])
        ..insertChild(0, d);
      a.parent = null;
    });
    final after = tree.toJson();
    step.undo();
    expect(tree.toJson(), before);
    step.redo();
    expect(tree.toJson(), after);
  });

  test('merge(steps) makes one step out of several ones', () {
    final step = UndoStep.merge([
      UndoStep.record(tree, () => a.set('./#x', 2)),
      UndoStep.record(tree, () => a.set('./#x', 3)),
    ])..undo();
    expect(a.data['x'], 1);
    step.redo();
    expect(a.data['x'], 3);
  });

  test('place is where the first change was made', () {
    expect(UndoStep.record(tree, () {}).place, isNull);
    expect(UndoStep.record(tree, () => a.set('./#x', 2)).place, same(a));
    expect(UndoStep.record(tree, () => b.parent = null).place, same(tree));
  });
}
