# Flutter To-Do App

A simple, beginner-friendly Flutter to-do list app built with Material 3 and local persistence.

> See [HOW_IT_WORKS.md](HOW_IT_WORKS.md) for a step-by-step walkthrough of the code and the Flutter theory behind it.

## Features

- Add a task (via the **Add** button or keyboard submit)
- Mark a task as done (checkbox or tap anywhere on the row)
- Filter tasks by **All**, **Active**, or **Done**
- Live remaining task counter (`X left`)
- **Clear done** button to remove all completed tasks at once
- Delete individual tasks
- Persist tasks locally with `shared_preferences`

## Run it

```bash
flutter pub get
flutter run
```

To run the automated widget tests:

```bash
flutter analyze
flutter test
```

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install).

## Project structure

```text
lib/
├── main.dart        # app entry point and Material 3 theme
├── task.dart        # Task model and JSON serialization
└── todo_page.dart   # to-do screen (add, filter, toggle, delete, persistence)
test/
└── widget_test.dart # widget tests for CRUD, filtering, and clearing done tasks
HOW_IT_WORKS.md      # beginner-friendly code + Flutter theory walkthrough
```

## To do

- [x] Write the `Task` model in `lib/task.dart`
- [x] Build `TodoPage` in `lib/todo_page.dart` (list, add, complete, delete)
- [x] Save tasks locally with `shared_preferences`
- [x] Add task filters (`All` / `Active` / `Done`), remaining counter, and `Clear done`
- [x] Replace the default counter test in `test/widget_test.dart` with tests for the to-do list
- [x] Check the dependencies in `pubspec.yaml` (`material_ui` + `shared_preferences`)
- [x] Update the `description` in `pubspec.yaml`
- [ ] Add a screenshot to this README once the app runs
