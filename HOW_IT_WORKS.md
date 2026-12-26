# How This Flutter To-Do App Works (Code + Theory)

If you already know Flutter theory (widgets, state, trees) and want to see how it all connects in a real working app, this guide walks through every file in this project **and** explains the core Flutter concepts behind each design choice.

---

## 1. Project Structure

```text
lib/
├── main.dart        # App entry point, Material 3 theme, and home screen
├── task.dart        # Data model for a single to-do item (+ JSON conversion)
└── todo_page.dart   # The screen UI, state management, filtering, and local storage
test/
└── widget_test.dart # Automated widget tests (CRUD, filters, clear done)
```

Think of the app in three layers:
1. **Entry point (`main.dart`)** — starts Flutter and sets the app theme.
2. **Data (`task.dart`)** — defines what a "Task" looks like in memory.
3. **Screen & Logic (`todo_page.dart`)** — draws the UI, reacts to taps, and saves tasks to disk.

---

## 2. Core Flutter Theory (How It Applies Here)

### A. Everything is a Widget — and Widgets are Immutable
In Flutter, a `Widget` is **not** the actual pixel box on screen. It is a lightweight, **immutable blueprint** (configuration) describing what the UI should look like right now.

- Because widgets are immutable (`final` fields, `const` constructors), you never mutate a `Text` or `Card` directly.
- Instead, when data changes, you call `setState(...)`, Flutter runs `build()` again to create a fresh tree of lightweight widget blueprints, and compares it with the previous one.
- Using `const` (like `const Text('Add')` or `const Icon(Icons.add)`) tells Flutter: *"This widget never changes — reuse the exact same instance across rebuilds."*

### B. The Three Trees: Widget, Element, RenderObject
Under the hood, Flutter manages **three** trees:
1. **Widget Tree** — your `build()` output. Cheap, immutable, recreated often.
2. **Element Tree** — the live glue between widgets and rendering. It holds the `State` object of a `StatefulWidget` and decides what actually changed.
3. **RenderObject Tree** — does the heavy work: layout (sizes/positions) and painting pixels to the screen.

Because the Element tree reuses existing `RenderObject`s whenever possible, calling `build()` frequently is fast.

### C. Why `ValueKey(task.id)` Matters in Lists
In `todo_page.dart`, each task card has:
```dart
Card(
  key: ValueKey(task.id),
  ...
)
```
When you filter (`All` → `Active` → `Done`) or delete an item from the middle of a list, Flutter's Element tree needs to know **which** item stayed and **which** one was removed.
- Without a `Key`, Flutter matches list children by position (index `0`, `1`, `2`...).
- With `ValueKey(task.id)`, Flutter matches each `Card` by its unique `task.id`, keeping animations, focus, and state aligned with the right task.

### D. `StatelessWidget` vs `StatefulWidget`
- **`MyApp` (`StatelessWidget`)**: Its configuration (title, teal Material 3 theme, `home: TodoPage()`) never changes during runtime.
- **`TodoPage` (`StatefulWidget`)**: Its data (`_tasks`, `_filter`, `_isLoading`) changes as the user interacts with the app. Flutter splits this into two classes:
  - `TodoPage` (the immutable widget configuration)
  - `_TodoPageState` (the long-lived `State` object attached to the Element tree that survives rebuilds)

### E. `BuildContext` — What `context` Actually Is
You see `BuildContext context` passed into `build(BuildContext context)`.
- A `BuildContext` is simply a **handle to this widget's location in the Element tree**.
- That's how `Theme.of(context)` works: it walks *up* the Element tree from `TodoPage` until it finds the nearest `Theme` (provided by `MaterialApp` in `main.dart`) and reads `textTheme.bodySmall`.

### F. Derived State vs Stored State
In `_TodoPageState`, we only store **one** list (`_tasks`) and **one** enum (`_filter`).
We do **not** store separate lists like `_activeTasks` or `_doneTasks`, or separate integer variables for `_remainingCount`. Instead, we compute them on the fly with Dart getters:

```dart
int get _remainingCount => _tasks.where((task) => !task.isDone).length;
List<Task> get _filteredTasks { ... }
```

**Why?** Keeping a single source of truth (`_tasks`) prevents bugs where two stored variables accidentally get out of sync.

### G. Asynchronous Dart (`Future`, `async`, `await`, `mounted`)
Reading from disk (`SharedPreferences.getInstance()`) takes time. Dart is single-threaded with an **event loop**:
- Marking `_loadTasks()` as `async` and using `await` pauses that function *without* freezing the UI thread, so animations and taps stay smooth.
- Because time passes during `await`, the user might navigate away before `_loadTasks()` finishes. Checking `if (!mounted) return;` verifies that `_TodoPageState` is still attached to the Element tree before calling `setState(...)`.

---

## 3. File-by-File Walkthrough

### `lib/main.dart` — Starting the App
```dart
void main() => runApp(const MyApp());
```
- `main()` is the Dart entry point; `runApp(...)` mounts `MyApp` as the root of the widget tree.
- `MaterialApp` sets up Material 3 (`useMaterial3: true`, `colorSchemeSeed: Colors.teal`) and opens `TodoPage`.

### `lib/task.dart` — The Data Model
Each to-do item is a `Task` with:
- `id` (`final String`): a unique timestamp ID so we can safely delete or key each item even if two tasks have the same title.
- `title` (`final String`): the task text.
- `isDone` (`bool`): whether it is completed (defaults to `false`).

`shared_preferences` only stores primitive types (`String`, `int`, `bool`, `List<String>`), not custom Dart classes:
- `toJson()` converts a `Task` into a `Map<String, dynamic>`.
- `Task.fromJson(...)` is a `factory` constructor that rebuilds a `Task` from that map.

### `lib/todo_page.dart` — UI, State, and Storage
- **Lifecycle**:
  - `initState()` runs once when the widget is inserted into the tree; it calls `_loadTasks()`.
  - `dispose()` runs when the widget is removed; it calls `_controller.dispose()` to release the `TextEditingController`.
- **State updates (`setState`)**:
  - `_addTask()`, `_toggleTask()`, `_deleteTask()`, and `_clearCompleted()` all mutate `_tasks` inside `setState(() { ... })` and then call `_saveTasks()`.
- **Layout**:
  - `Scaffold` → `AppBar` + `Column`
  - Input row: `Row` with `Expanded(child: TextField(...))` + `FilledButton.icon`
  - Filter bar (`_buildFilterBar`): `ChoiceChip`s (`All`, `Active`, `Done`), `Spacer`, `'$_remainingCount left'`, and a conditional `Clear done` `TextButton`
  - Task list (`_buildTaskList`): `ListView.builder` (only builds visible rows) rendering `Card` + `ListTile` with a `Checkbox`, strikethrough text when done, and delete `IconButton`.

---

## 4. `test/widget_test.dart` — Automated Testing

Flutter's `flutter_test` package runs widget tests headlessly (no emulator needed):
- `SharedPreferences.setMockInitialValues({})` provides a clean in-memory store before each test.
- `tester.pumpWidget(const MyApp())` renders the widget tree.
- `tester.enterText(...)` and `tester.tap(...)` simulate user input.
- `tester.pumpAndSettle()` advances frames until async work and animations settle.
- `expect(..., findsOneWidget)` / `findsNothing` verifies what is on screen.

---

## 5. Useful Commands

```bash
# Download packages listed in pubspec.yaml
flutter pub get

# Check for code issues or lint warnings
flutter analyze

# Run automated tests
flutter test

# Run the app on a connected device, emulator, or desktop
flutter run
```

> **Windows note:** Because `shared_preferences` is a Flutter plugin, building a Windows desktop app requires **Developer Mode** to be enabled in Windows Settings (`start ms-settings:developers`) so Flutter can create plugin symlinks. `flutter test` works without it.
