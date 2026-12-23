#!/usr/bin/env dart

// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

// ignore_for_file: avoid_print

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
