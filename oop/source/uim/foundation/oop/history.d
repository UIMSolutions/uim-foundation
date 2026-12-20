// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.foundation.oop.history;

import std.exception : enforce;
import uim.foundation.oop.command : CommandQueue;

/// Explicit pair of local forward/reverse operations. Both must either finish
/// successfully or throw. The caller owns captured state and reversibility.
struct ReversibleAction {
    alias Action = CommandQueue.Action;
    private Action forward;
    private Action reverse;
    private string label;

    this(Action apply, Action revert, string description = "") {
        enforce(apply !is null && revert !is null, "Both actions required");
        forward = apply;
        reverse = revert;
        label = description;
    }

    bool isAssigned() const { return forward !is null && reverse !is null; }
    string description() const { return label; }
}

/// Adapt stable before/after snapshots to the same history mechanism.
/// No generic deep copy: mutable references in snapshots remain shared.
/// The caller must provide independent snapshots and a correct restore function.
ReversibleAction snapshotAction(T)(T before, T after, void delegate(T) restore,
    string description = "") {
    enforce(restore !is null, "Restore handler required");
    return ReversibleAction(() { restore(after); }, () { restore(before); }, description);
}

/// Bounded, instance-owned history for explicitly reversible LOCAL operations.
/// No transaction, audit log, synchronization, implicit retries or permission.
/// Entries/cursor move only after acknowledged success. After a callback throws,
/// effects are uncertain; all history mutations are blocked until reconciliation
/// and explicit discard. Discard never changes the receiver.
final class CommandHistory {
    private ReversibleAction[] entries;
    private size_t cursor;
    private size_t limit;
    private bool busy;
    private bool blocked;

    this(size_t capacity) {
        enforce(capacity > 0, "Positive history capacity required");
        limit = capacity;
    }

    size_t capacity() const { return limit; }
    size_t undoCount() const { return cursor; }
    size_t redoCount() const { return entries.length - cursor; }
    bool needsReconciliation() const { return blocked; }
    bool canUndo() const { return !busy && !blocked && cursor > 0; }
    bool canRedo() const { return !busy && !blocked && cursor < entries.length; }

    /// Descriptions remain inspectable even when reconciliation is required.
    /// Return false at the corresponding boundary, leaving output unchanged.
    bool peekUndo(ref string description) const {
        if (cursor == 0) return false;
        description = entries[cursor - 1].description;
        return true;
    }

    bool peekRedo(ref string description) const {
        if (cursor == entries.length) return false;
        description = entries[cursor].description;
        return true;
    }

    private void requireAvailable() {
        enforce(!busy, "History executing");
        enforce(!blocked, "History requires reconciliation and discard");
    }

    /// Prepare a new branch bounded to capacity BEFORE invoking user code.
    /// No history metadata is changed until the operation is acknowledged.
    private ReversibleAction[] nextBranch(ReversibleAction action) {
        enforce(action.isAssigned, "Reversible action required");
        size_t first = cursor >= limit ? cursor - limit + 1 : 0;
        return entries[first .. cursor] ~ action;
    }

    private void invoke(ReversibleAction.Action action) {
        busy = true;
        scope(exit) busy = false;
        scope(failure) blocked = true;
        action();
    }

    /// Apply and record. A successful new action discards the old redo branch.
    void execute(ReversibleAction action) {
        requireAvailable();
        auto next = nextBranch(action);
        invoke(action.forward);
        entries = next;
        cursor = entries.length;
    }

    /// Record a previously applied and independently confirmed local change.
    /// The caller attests that the receiver is already at its post-action state.
    /// This deliberately does NOT invoke the forward operation.
    void recordApplied(ReversibleAction action) {
        requireAvailable();
        entries = nextBranch(action);
        cursor = entries.length;
    }

    bool undo() {
        requireAvailable();
        if (cursor == 0) return false;
        invoke(entries[cursor - 1].reverse);
        --cursor;
        return true;
    }

    bool redo() {
        requireAvailable();
        if (cursor == entries.length) return false;
        invoke(entries[cursor].forward);
        ++cursor;
        return true;
    }

    /// Forget entries and release a blocked history AFTER the caller has
    /// reconciled the receiver. This is not undo, rollback or recovery.
    void discard() {
        enforce(!busy, "History executing");
        entries = null;
        cursor = 0;
        blocked = false;
    }
}

unittest {
    import std.exception : assertThrown;
    assertThrown(new CommandHistory(0));
    auto history = new CommandHistory(2);
    assert(history.capacity == 2 && !history.canUndo && !history.canRedo);
    string description = "unchanged";
    assert(!history.peekUndo(description) && description == "unchanged");
    assert(!history.undo() && !history.redo());
    assertThrown(history.execute(ReversibleAction.init));
    assert(!history.needsReconciliation);

    int value;
    auto restore = (int saved) { value = saved; };
    history.execute(snapshotAction(0, 10, restore, "first"));
    history.execute(snapshotAction(10, 20, restore, "second"));
    assert(value == 20 && history.undoCount == 2);
    assert(history.peekUndo(description) && description == "second");
    assert(history.undo() && value == 10);
    assert(history.peekRedo(description) && description == "second");
    assert(history.redo() && value == 20);
    history.execute(snapshotAction(20, 30, restore, "third"));
    assert(history.undoCount == 2); // oldest entry dropped
    assert(history.undo() && value == 20);
    assert(history.undo() && value == 10);
    assert(!history.undo() && history.redoCount == 2);
    history.execute(snapshotAction(10, 99, restore, "new branch"));
    assert(value == 99 && !history.canRedo && history.undoCount == 1);

    // Explicit record of an already-completed change; no second application.
    int forwardCalls;
    value = 100;
    history.recordApplied(ReversibleAction(
        () { ++forwardCalls; value = 100; }, () { value = 99; }, "recorded"));
    assert(value == 100 && forwardCalls == 0);
    assert(history.undo() && value == 99);
    assert(history.redo() && value == 100 && forwardCalls == 1);
    history.discard();
    assert(value == 100 && history.undoCount == 0 && history.redoCount == 0);
}

unittest {
    import std.exception : assertThrown;
    auto history = new CommandHistory(4);
    int value;
    bool failUndo = true;
    history.execute(ReversibleAction(() { value = 2; }, () {
        value = 1; // deliberately ambiguous partial effect
        if (failUndo) throw new Exception("undo failed");
        value = 0;
    }, "uncertain undo"));
    assertThrown(history.undo());
    assert(value == 1 && history.needsReconciliation);
    assert(history.undoCount == 1 && history.redoCount == 0);
    assert(!history.canUndo && !history.canRedo);
    string label;
    assert(history.peekUndo(label) && label == "uncertain undo");
    failUndo = false;
    assertThrown(history.undo()); // no accidental retry
    assertThrown(history.redo());
    assertThrown(history.execute(ReversibleAction(() {}, () {})));
    assertThrown(history.recordApplied(ReversibleAction(() {}, () {})));
    assert(value == 1);
    value = 0; // external reconciliation, not a history method
    history.discard();
    assert(!history.needsReconciliation && history.undoCount == 0);

    bool failRedo = false;
    auto action = ReversibleAction(() {
        value = 10;
        if (failRedo) throw new Exception("redo failed");
        value = 20;
    }, () { value = 0; }, "uncertain redo");
    history.execute(action);
    assert(history.undo() && value == 0);
    failRedo = true;
    assertThrown(history.redo());
    assert(value == 10 && history.needsReconciliation);
    assert(history.undoCount == 0 && history.redoCount == 1);
    value = 0;
    history.discard();
}

unittest {
    import std.exception : assertThrown;
    auto history = new CommandHistory(2);
    int value;
    history.execute(ReversibleAction(() { value = 1; }, () { value = 0; }));
    history.undo();
    assertThrown(history.execute(ReversibleAction(() {
        value = 4;
        throw new Exception("apply failed");
    }, () { value = 0; })));
    assert(value == 4 && history.needsReconciliation);
    assert(history.undoCount == 0 && history.redoCount == 1);
    // Previous redo entry is retained, but not executable until reconciliation.
    history.discard();
    assertThrown(history.execute(ReversibleAction(() { history.discard(); }, () {})));
    assert(history.needsReconciliation && history.undoCount == 0);
    history.discard();
    assertThrown(history.execute(ReversibleAction(() { history.redo(); }, () {})));
    assert(history.needsReconciliation);
}

unittest {
    auto history = new CommandHistory(3);
    struct EditorState { string text; size_t cursor; }
    EditorState editor;
    auto restore = (EditorState state) { editor = state; };
    history.execute(snapshotAction(EditorState("", 0), EditorState("Hello", 5),
        restore, "insert"));
    history.execute(snapshotAction(editor, EditorState("Hello", 2),
        restore, "move cursor"));
    assert(editor.text == "Hello" && editor.cursor == 2);
    assert(history.undo() && editor.cursor == 5);
    assert(history.undo() && editor.text == "" && editor.cursor == 0);
    assert(history.redo() && editor.text == "Hello" && editor.cursor == 5);
}
