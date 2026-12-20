# Base command history and memento disposition

Reference: Base main `8ac97beb1ffd88886f2afb9b337d7cfd2685ac96`.
Framework candidate #37 already owns named JSON routing using Foundation
Command and Registry. This change only addresses portable local reversible
operations.

| Base code | Replacement / disposition |
| --- | --- |
| `oop/patterns/commands/command.d` — UndoableCommand, CommandHistory | `ReversibleAction` and bounded `CommandHistory`. No second generic Command, Queue, Invoker or remote control hierarchy. Redo is explicit forward invocation; no implicit success on unavailable actions. |
| same — TextEditor, light, macro, remote control | Examples only; snapshot action supports local editable state. Queue or explicit use case provides sequencing, not atomic rollback. |
| `oop/patterns/commands/undoable.d` | Empty source, no port. |
| `oop/patterns/commands/interfaces.d` — IUndoableCommand/ICommandHistory | Replace class-based API with explicit paired callbacks, execute or independently confirmed recordApplied, undo/redo counts and descriptions. |
| `oop/patterns/mementos/memento.d` — GenericMemento, EditorHistory, MultiLevelUndoManager | Use caller-defined typed snapshot and snapshotAction with the SAME CommandHistory. No second stack/cursor manager. |
| Memento, VersionedMemento, Caretaker, GameSaveManager | Typed structs plus existing Registry or arrays when needed. Timestamp/version/metadata belong to the caller's snapshot type; no automatic clock, serialization or shared mutable object casts. |
| Memento TextEditor, Configuration, GameCharacter | Illustrative local receivers only; no copy of demo domain classes or unsafe const casts. Callers must copy mutable containers on capture AND restore as needed. |
| `commands/command.d` — stored lastOptions, execute/undo, composite result | Framework named JSON Command remains non-undoable by default; local operations may explicitly use Foundation history. Do not retain stale implicit state or bypass guards. |
| ITransactionalCommand and business undo | Separate persistence transaction port or explicit domain compensation workflow. A local inverse callback is not an ACID transaction, durable workflow or audit event. |

## Safety contract

- Fixed positive capacity chosen by caller; instance-owned, synchronous,
  not thread-safe. Counts/description are retained metadata, not proof of
  receiver state. The history does not itself mutate data except by invoking
  callbacks. Empty boundaries return false.
- Forward and reverse callbacks MUST throw if completion is unacknowledged;
  callers with Result-returning operations must handle failures explicitly.
  The paired operations must be safe to repeat in the specific intended
  sequence, without relying on unrelated changes to captured state.
- Execute allocates the next branch before invoking the callback. Cursor and
  entries change only after successful return. Neither failed undo, redo nor
  new execute loses the previous history. If a callback throws, partial side
  effects are unknown; block all further actions (including recording) until
  external reconciliation and explicit discard. Reentrant mutation rejected.
- `recordApplied` is an explicit caller assertion of already completed local
  work; it does not rerun or verify the change. Recording a new action
  discards redo and drops old entries at capacity.
- `snapshotAction` captures the provided values, not an arbitrary deep copy.
  Use immutable snapshots, value-only state or independent copies. A generic
  snapshot cannot automatically restore external side effects.
- Discard releases history metadata only; it is not undo or repair.
- Foundation remains free of JSON, databases, HTTP, frameworks and external
  packages. Framework should pin the independently validated Foundation
  merge before adapting its legacy examples/tests and any consumers.

Tests cover capacity, LIFO, redo branching, known-applied recording, snapshots,
metadata, invalid actions, failure before acknowledgement, no lost entries,
no replay after partial failure, reentrancy, and discard without undo.

Base source compatibility is not promised. Keep source history; archive
only when cross-repo consumer/build/release gates succeed. Domain compensation
and storage transactions remain separately scoped.
