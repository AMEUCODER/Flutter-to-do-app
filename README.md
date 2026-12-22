# Flutter To-Do App

My first Flutter app: a simple to-do list.

> See [HOW_IT_WORKS.md](HOW_IT_WORKS.md) for a step-by-step walkthrough of how the code works.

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
├── task.dart        # Task model and JSON serialization
└── todo_page.dart   # to-do screen (list, add, complete, delete, persistence)
test/
└── widget_test.dart # widget tests for adding, completing, and deleting tasks
HOW_IT_WORKS.md      # beginner-friendly code walkthrough
```

## To do

- [x] Write the `Task` model in `lib/task.dart`
- [x] Build `TodoPage` in `lib/todo_page.dart` (list, add, complete, delete)
- [x] Save tasks locally, for example with `shared_preferences`
- [x] Replace the default counter test in `test/widget_test.dart` with tests for the to-do list
- [x] Check the dependencies in `pubspec.yaml` (`material_ui` + `shared_preferences`)
- [x] Update the `description` in `pubspec.yaml`
- [ ] Add a screenshot to this README once the app runs
