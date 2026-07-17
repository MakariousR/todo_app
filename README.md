# To Do App — redesigned

A full rewrite of the original single-file app into a clean, maintainable
Flutter project with a professional look, light/dark theming, task groups,
and JSON export/import.

## What changed

1. **Professional visual design** — a Material 3 indigo/slate color scheme
   (`lib/theme/app_theme.dart`), consistent rounded cards, subtle borders
   instead of heavy shadows, and a proper empty state.
2. **Light & dark theme** — toggle via the AppBar menu (Light / Dark /
   System). The choice is persisted and restored on next launch.
3. **Export / import** — the AppBar menu lets you export all groups and
   tasks to a `.json` file (via the system file picker/save dialog) and
   import a previously exported file back in, overwriting local data.
4. **Task groups** — unchanged core concept from the original app, cleaned
   up: create a group inline while adding a task, rename or delete a group,
   and drill into a group to see just its tasks with a completion progress
   bar on the group card.
5. **Full task CRUD** — add, edit (title + status), delete, and cycle a
   task's status (not started → in progress → completed) with a tap on its
   status dot.

## Project structure

```
lib/
  main.dart                       # App state, wiring, persistence
  models/task_models.dart         # TaskItem, TaskGroup, AppData (+ JSON)
  services/storage_service.dart   # SharedPreferences load/save, legacy migration
  services/export_import_service.dart  # File-based JSON export/import
  theme/app_theme.dart            # Light/dark ThemeData + status colors
  widgets/dialogs.dart            # Create/edit task dialog, rename/delete prompts
  widgets/group_card.dart         # Group row on the home page
  widgets/task_tile.dart          # Task row on the group detail page
  pages/home_page.dart            # List of groups
  pages/group_detail_page.dart    # Tasks within a group
```

## Running it

```bash
flutter pub get
flutter run
```

## Notes

- Data from the previous version of the app (plain `SharedPreferences`
  string lists) is automatically migrated into the new JSON format the
  first time the app runs.
- Export/import uses the `file_picker` package so it works the same way
  on Android, iOS, macOS, Windows, and Linux.
