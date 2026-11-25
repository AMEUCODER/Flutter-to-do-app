# Flutter To-Do App

My first Flutter app: a simple to-do list.

> **Status:** work in progress. `lib/main.dart` sets up the app (Material 3, teal theme) and opens a `TodoPage`, but `lib/task.dart` and `lib/todo_page.dart` are still empty, so the app does not run yet.

## Planned features

- Add a task
- Mark a task as done
- Delete a task
- Keep tasks after the app closes

## Run it

```bash
flutter pub get
flutter run
```

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install).

## Project structure

```
lib/
├── main.dart        # app entry point and theme
├── task.dart        # Task model (empty)
└── todo_page.dart   # to-do screen (empty)
test/
└── widget_test.dart # default counter test from the Flutter template
```

## To do

- [ ] Write the `Task` model in `lib/task.dart`
- [ ] Build `TodoPage` in `lib/todo_page.dart` (list, add, complete, delete)
- [ ] Save tasks locally, for example with `shared_preferences`
- [ ] Replace the default counter test in `test/widget_test.dart` with tests for the to-do list
- [ ] Check the dependencies in `pubspec.yaml` (the test imports `material_ui`, the app imports `flutter/material.dart`)
- [ ] Update the `description` in `pubspec.yaml`
- [ ] Add a screenshot to this README once the app runs
