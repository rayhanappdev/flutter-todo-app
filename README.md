# KajBD ✅ — Flutter To-Do & Task Manager

A beautiful, full-quality Flutter to-do app for Bangladesh: categories,
priorities, subtasks, tags, due dates, a week calendar, a Pomodoro focus
timer and productivity insights — all stored safely on-device, fully offline.

Built by **Md Rabbi Rayhan** as part of a daily open-source project series.

## ✨ Features

- **Today** — greeting header, due-today / overdue / done-today stat cards,
  today's + overdue tasks
- **Upcoming** — active future tasks grouped by due date
- **All tasks** — live search plus category, priority, status
  (all/active/done/starred/overdue) and tag filters; sort by due date,
  priority, created or title
- **Calendar** — week-strip view with per-day task dots and week navigation
- **Full editor** — title, notes, category (Work, Personal, Study, Health,
  Finance + your own custom categories), priority (low/medium/high/urgent),
  due date + time picker, subtask checklist with progress, tags, star
- **Quick add** — bottom sheet with category/priority/due shortcuts
  (long-press the FAB for the full editor)
- **Swipe & long-press** — swipe right to complete/reopen, swipe left to
  trash with undo; long-press for edit / focus / duplicate / archive / trash
- **Archive & trash** — soft delete, restore, permanent delete, empty trash
- **Focus timer** — real Pomodoro (15/3, 25/5, 50/10 presets, long break
  every 4 sessions, start/pause/reset/skip, session counter), attachable to
  any active task
- **Insights** — completion-rate ring, day streak, last-7-days bar chart,
  per-category and per-priority breakdown bars
- **Export** — all tasks as Markdown or plain text, copy to clipboard
- **Settings** — system/light/dark theme, sort order, default
  category/priority, show-completed toggle, category management
- **On-device storage** — atomic JSON writes (temp file + rename) in the app
  documents directory; labelled sample tasks on first launch; no account,
  no server
- **Material 3 UI** — indigo/coral palette, dark & light themes, animations,
  empty/loading states, bottom navigation

## 📸 Screenshots

| Today | Editor | Insights | Focus |
| --- | --- | --- | --- |
| _Add screenshot_ | _Add screenshot_ | _Add screenshot_ | _Add screenshot_ |

## 🛠 Tech stack

- Flutter (Material 3) + Dart
- `provider` for state management
- `path_provider` for on-device JSON persistence
- `intl` for date formatting

## 📁 Folder structure

```text
lib/
├── main.dart                    # entry point, provider wiring
├── app.dart                     # MaterialApp + theme mode
├── theme/
│   ├── app_colors.dart          # brand, priority & category colours
│   └── app_theme.dart           # Material 3 light/dark themes
├── models/
│   ├── task_item.dart           # TaskItem, Subtask, TaskPriority
│   ├── app_settings.dart        # theme/sort/defaults preferences
│   └── task_stats.dart          # insights aggregates
├── services/
│   ├── storage_service.dart     # atomic JSON persistence
│   ├── seed_data.dart           # labelled first-launch sample tasks
│   └── export_service.dart      # Markdown / plain-text export
├── providers/
│   ├── tasks_provider.dart      # CRUD, filters, archive/trash, stats
│   ├── settings_provider.dart   # persisted preferences
│   └── focus_provider.dart      # Pomodoro timer state machine
├── utils/
│   ├── constants.dart
│   ├── formatters.dart          # due labels, greeting, durations
│   └── task_utils.dart          # pure filter/sort/group/stats logic
├── widgets/
│   ├── task_card.dart           # task row with subtask progress
│   ├── task_list_view.dart      # swipe actions + long-press menu
│   ├── quick_add_sheet.dart     # fast task capture
│   ├── subtask_editor.dart
│   ├── priority_chip.dart       # priority + category chips
│   ├── progress_ring.dart       # CustomPaint ring (focus/insights)
│   ├── search_field.dart
│   ├── section_header.dart
│   ├── stat_card.dart
│   └── empty_state.dart
└── screens/
    ├── home_shell.dart          # bottom navigation + FAB
    ├── today_screen.dart
    ├── upcoming_screen.dart
    ├── all_tasks_screen.dart    # search + filters + sort
    ├── calendar_screen.dart     # week strip
    ├── editor_screen.dart       # full task editor
    ├── focus_screen.dart        # Pomodoro timer
    ├── insights_screen.dart     # charts & streak
    ├── archive_trash_screen.dart
    ├── export_screen.dart
    └── settings_screen.dart
test/                            # model, utils, provider, storage,
                                 # focus-timer and widget tests
```

## ▶️ How to run

```bash
flutter pub get
flutter run
```

Verify the code:

```bash
flutter analyze
flutter test
```

## 📄 License

MIT — see [LICENSE](LICENSE). Copyright (c) 2026 Md Rabbi Rayhan.
