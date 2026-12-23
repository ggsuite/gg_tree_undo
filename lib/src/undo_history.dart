// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'undo_step.dart';

// #############################################################################
/// The changes made at one place, independent of all other places
class UndoHistory {
  final List<UndoStep> _done = [];
  final List<UndoStep> _undone = [];
  Object? _gesture;

  /// Is there something to be taken back?
  bool get canUndo => _done.isNotEmpty;

  /// Is there something to be made again?
  bool get canRedo => _undone.isNotEmpty;

  // ...........................................................................
  /// Adds a step. What was taken back before cannot be made again anymore.
  /// - [gesture] Steps made in a row with the same gesture become one, e.g.
  ///   while the user drags a slider or types a text
  void add(UndoStep step, {Object? gesture}) {
    if (step.isEmpty) {
      return;
    }

    final isContinued = gesture != null && gesture == _gesture && canUndo;
    _done.add(isContinued ? UndoStep.merge([_done.removeLast(), step]) : step);
    _undone.clear();
    _gesture = gesture;
  }

  // ...........................................................................
  /// Takes the last step back
  void undo() {
    if (canUndo) {
      // The step changes its list only after it has succeeded
      final step = _done.last..undo();
      _done.removeLast();
      _undone.add(step);
      _gesture = null;
    }
  }

  // ...........................................................................
  /// Makes the last step again that was taken back
  void redo() {
    if (canRedo) {
      final step = _undone.last..redo();
      _undone.removeLast();
      _done.add(step);
    }
  }

  // ...........................................................................
  /// Takes everything back
  void undoAll() {
    while (canUndo) {
      undo();
    }
  }

  // ...........................................................................
  /// Empties the history and returns what is done as a single step
  UndoStep takeAll() {
    final result = UndoStep.merge(_done);
    _done.clear();
    _undone.clear();
    return result;
  }
}
