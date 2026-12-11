# TaskFlow: Flutter Task Planner

Task planner built during the Flutter track of my SCA summer training.

![Home screen design](docs/figures/taskflow_home_mockup.png)

## Features

- Dashboard with completed-task count and progress bar
- Add-task form with title validation, optional note, category and priority
- Filter by All / Active / Completed; mark tasks done; swipe to delete
- State management with `ChangeNotifier`
- Unit tests for adding, completing, filtering, deleting and validation (5 tests, all passing)

## Run

Flutter 3.19+ (Dart 3.3+):

```bash
flutter create .     # generates platform folders, keeps lib/ test/ pubspec.yaml
flutter pub get
flutter run          # or: flutter run -d chrome
flutter test
```

## Structure

```
lib/main.dart              UI: screens, task cards, filters, add-task sheet
lib/data/task_store.dart   app state and task actions
lib/models/task_item.dart  task model, filters, priority
test/task_store_test.dart  state and validation tests
docs/figures/              UI design and architecture diagram
```

Tasks are kept in memory (no database), so they reset when the app restarts.
