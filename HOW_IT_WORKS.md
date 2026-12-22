# How This Flutter To-Do App Works

If you already know Flutter theory (widgets, state, trees) and want to see how it all connects in a real working app, this guide walks through every file in this project step by step.

---

## 1. Project Structure

```text
lib/
├── main.dart        # App entry point, Material 3 theme, and home screen
├── task.dart        # Data model for a single to-do item (+ JSON conversion)
└── todo_page.dart   # The screen UI, state management, and local storage
test/
└── widget_test.dart # Automated widget test (add, complete, delete)
```

Think of the app in three layers:
1. **Entry point (`main.dart`)** — starts Flutter and sets the app theme.
2. **Data (`task.dart`)** — defines what a "Task" looks like in memory.
3. **Screen & Logic (`todo_page.dart`)** — draws the UI, reacts to taps, and saves tasks to disk.

---

## 2. `lib/main.dart` — Starting the App

```dart
void main() => runApp(const MyApp());
```

- `main()` is where Dart starts executing. `runApp(...)` attaches your root widget (`MyApp`) to the screen.
- `MyApp` is a **`StatelessWidget`** because the app's title and theme do not change while the app is running.
- `MaterialApp` provides navigation, Material 3 styling (`useMaterial3: true`, `colorSchemeSeed: Colors.teal`), and sets `home: const TodoPage()`.

---

## 3. `lib/task.dart` — The Data Model

Instead of storing tasks as plain `String`s, we create a `Task` class so each item can hold multiple pieces of information:

- `id` (`final String`): a unique identifier (we use a timestamp) so we can reliably delete the exact task even if two tasks have the same title.
- `title` (`final String`): the text shown on screen.
- `isDone` (`bool`): whether the task is checked off (defaults to `false`).

### Why `toJson()` and `fromJson()`?

Local storage (`shared_preferences`) only stores simple types like `String`, `int`, and `bool` — it cannot store a custom `Task` object directly.

- **`toJson()`** converts a `Task` into a `Map<String, dynamic>` (`{'id': ..., 'title': ..., 'isDone': ...}`), which `jsonEncode` can turn into a `String`.
- **`Task.fromJson(...)`** is a `factory` constructor that rebuilds a `Task` object from that map when the app starts back up.

---

## 4. `lib/todo_page.dart` — UI, State, and Storage

### Why `StatefulWidget`?

The to-do list changes while the user interacts with it (adding, checking, deleting). In Flutter, any widget whose data changes over time uses a `StatefulWidget` paired with a `State` class (`_TodoPageState`).

### Key State Variables

```dart
final List<Task> _tasks = [];
final TextEditingController _controller = TextEditingController();
bool _isLoading = true;
```

- `_tasks`: the in-memory list of tasks currently displayed.
- `_controller`: attached to the `TextField` so we can read what the user typed (`_controller.text`) and clear the box (`_controller.clear()`) after adding a task.
- `_isLoading`: shows a loading spinner (`CircularProgressIndicator`) for the brief moment while saved tasks are read from storage.

### Widget Lifecycle: `initState()` and `dispose()`

- **`initState()`** runs **once** when `TodoPage` is first created. We call `_loadTasks()` here to load any previously saved tasks.
- **`dispose()`** runs when `TodoPage` is removed from the widget tree. We call `_controller.dispose()` to free the text controller's resources and avoid memory leaks.

### How `setState()` Works

Whenever `_tasks` changes, we wrap the change in `setState(() { ... })`:

```dart
void _toggleTask(Task task) {
  setState(() {
    task.isDone = !task.isDone;
  });
  _saveTasks();
}
```

Calling `setState` tells Flutter: *"The data inside this widget changed — please re-run `build()` and update the screen."* Without `setState`, the variable would change in memory, but the UI would not redraw.

### Why `if (!mounted) return;`?

`_loadTasks()` uses `await` because reading from disk is asynchronous. If the user closes the screen before the `await` finishes, calling `setState()` would throw an error. Checking `if (!mounted) return;` ensures the widget is still on screen before updating state.

### Building the Layout (`build`)

- **`Scaffold`**: gives the standard page structure (`appBar` at the top, `body` below).
- **`Column`**: stacks the input bar on top of the task list.
- **`Row` + `Expanded`**: puts the `TextField` and the `Add` button side by side. `Expanded` tells the `TextField` to take all remaining horizontal width so it doesn't overflow.
- **`ListView.builder`**: builds only the list items currently visible on screen (much more efficient than putting everything in a `Column` when a list grows).
- **`Card` + `ListTile`**:
  - `leading`: `Checkbox` to toggle `task.isDone`.
  - `title`: `Text` with `TextDecoration.lineThrough` and grey color when `task.isDone` is `true`.
  - `trailing`: `IconButton` with a trash icon to delete the task.
  - `onTap`: tapping anywhere on the row also toggles completion.

---

## 5. Local Persistence (`shared_preferences`)

When tasks are added, toggled, or deleted, `_saveTasks()` runs:
1. Converts each `Task` to a map (`task.toJson()`).
2. Encodes the whole list into one JSON string using `jsonEncode(...)`.
3. Saves that string under the key `'tasks'` with `prefs.setString('tasks', encoded)`.

When the app reopens, `_loadTasks()` reads `'tasks'`, runs `jsonDecode(...)`, and converts each map back into a `Task` with `Task.fromJson(...)`.

---

## 6. `test/widget_test.dart` — Automated Testing

Flutter lets you test UI interactions without launching an emulator:

- `SharedPreferences.setMockInitialValues({})` provides an empty in-memory store for the test.
- `tester.pumpWidget(const MyApp())` renders the app in a test environment.
- `tester.enterText(...)` and `tester.tap(...)` simulate typing and tapping buttons.
- `tester.pumpAndSettle()` advances frames until animations/async work finish.
- `expect(find.text('Buy milk'), findsOneWidget)` verifies what is on screen.

---

## 7. Useful Commands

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
