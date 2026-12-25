// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:convert';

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

  group('a list that comes back', () {
    // Writes again after undo and after redo, the way an app goes on
    void check(Object before, Object after, String path) {
      final tree = Tree<Json>(key: 'root', data: {'v': before});
      final old = jsonEncode(before);
      final step = UndoStep.record(tree, () => tree.set<Object>(path, after));
      final changed = jsonEncode(tree.data['v']);
      final next = tree.get<Object>(path);

      void write() => tree.set<Object>(path, next);

      step.undo();
      expect(jsonEncode(tree.data['v']), old);
      expect(tree.get<Object>(path).runtimeType, List<dynamic>);
      write();

      step.redo();
      expect(jsonEncode(tree.data['v']), changed);
      expect(tree.get<Object>(path).runtimeType, List<dynamic>);
      write();
    }

    test('can be written again when it was a literal', () {
      check([1, 2], [3], './#v');
    });

    test('can be written again when it was decoded', () {
      check(jsonDecode('[1, 2]') as Object, [3], './#v');
      check([1, 2], jsonDecode('[3]') as Object, './#v');
    });

    test('can be written again within a map', () {
      check(
        <String, dynamic>{
          'list': [1, 2],
        },
        [3],
        './#v/list',
      );
    });

    test('can be written again when it holds maps', () {
      check(
        [
          {'x': 1},
        ],
        [
          {'x': 2},
          {'x': 3},
        ],
        './#v',
      );
    });

    test('is a copy, with the maps and lists in it', () {
      final inner = {
        'x': [1],
      };
      final step = UndoStep.record(
        tree,
        () => a.set<Object>('./#list', [inner], extend: true),
      );
      inner['x']!.add(2);
      step
        ..undo()
        ..redo();
      expect(a.data['list'], [
        {
          'x': [1],
        },
      ]);
    });

    test('may hold what JSON does not know', () {
      final date = DateTime(2026);
      final step =
          UndoStep.record(
              tree,
              () => a.set<Object>('./#list', [date], extend: true),
            )
            ..undo()
            ..redo();
      expect(step.isEmpty, isFalse);
      expect(a.data['list'], [date]);
    });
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
