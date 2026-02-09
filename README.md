# Todo App – BLoC & Clean Architecture Reference

A Flutter Todo app built **to demonstrate correct implementation of BLoC (Business Logic Component) and Clean Architecture**. Use it as a reference for layer separation, dependency rules, and testable design in Flutter.

---

## Purpose of This Project

This app is **not** just a todo list—it is structured to **teach**:

- **Clean Architecture** with clear boundaries: Domain → Data → Presentation
- **BLoC** as the single state-management approach: explicit events, immutable states, no logic in widgets
- **Repository pattern** and use cases so business rules live in one place and stay testable
- **Offline-first** persistence with Hive and a clean data layer

The product is simple (today’s tasks, tomorrow’s tasks, notifications) so the focus stays on **how** the code is organized and how data flows between layers.

---

## What the App Does

- **Today**: Add, complete, uncomplete, edit, and delete tasks for today.
- **Tomorrow**: Add, edit, and delete tasks for tomorrow (they can be promoted to today at midnight).
- **Settings**: Enable/disable daily reminders and set reminder time (foundation for notifications).
- **Persistence**: All data is stored locally with Hive (offline-first).
- **Theme**: Light and dark mode following system preference.

---

## How the App Is Structured

The project follows **Clean Architecture** with three layers. Dependency rule: **inner layers do not depend on outer layers**.

### 1. Domain layer (`lib/features/todo/domain/`)

- **No Flutter, no plugins.** Pure Dart.
- **Entities**: `Task`, `TaskDay`, `NotificationSettings`, `ReminderTime` — the core business concepts.
- **Repository interfaces (abstract classes)**: `TaskRepository`, `NotificationSettingsRepository` — contracts only, no implementation.
- **Use cases**: One class per action (e.g. `GetTodayTasks`, `AddTaskForToday`, `CompleteTask`, `UncompleteTask`, `UpdateTaskTitle`, `DeleteTask`). Each use case takes a repository (injected) and calls one or more of its methods.

The domain layer does **not** know about Hive, BLoC, or the UI. It only defines *what* the app can do, not *how*.

### 2. Data layer (`lib/features/todo/data/`)

- **Implements** the repository interfaces defined in the domain.
- **Models**: e.g. `TaskModel`, `NotificationSettingsModel` — map to/from entities and to Hive (type adapters).
- **Data sources**: e.g. `TaskLocalDataSource`, `NotificationSettingsLocalDataSource` — wrap Hive boxes (CRUD).
- **Repository implementations**: e.g. `TaskRepositoryImpl`, `NotificationSettingsRepositoryImpl` — use data sources and map models to domain entities.

The data layer **depends only on the domain**. All storage details (Hive, serialization) stay here.

### 3. Presentation layer (`lib/features/todo/presentation/`)

- **BLoCs**: One BLoC per feature or screen (e.g. `TodayTasksBloc`, `TomorrowTasksBloc`, `NotificationSettingsBloc`). Each BLoC:
  - Receives **events** from the UI.
  - Calls **use cases** (injected), not repositories directly.
  - Emits **immutable states** (e.g. loading, success with list, failure with message).
- **Pages**: Full screens (Today, Tomorrow, Settings, Home with bottom nav). They only:
  - Dispatch events to the BLoC.
  - Build UI from BLoC state (`BlocBuilder` / `BlocConsumer`).
  - Show snackbars or dialogs for errors/success.
- **Widgets**: Reusable, dumb components (e.g. `TaskTile`, `AddTaskField`) that receive callbacks and data; they do **not** contain business logic.

The presentation layer **depends on the domain** (entities, use cases). It does **not** import the data layer; repositories are created in `main.dart` and injected into use cases, then BLoCs receive use cases.

### Core (`lib/core/`)

- **Theme**: `AppTheme` (light/dark).
- **Use case base**: `UseCase<T, Params>` and `NoParams` for a consistent use-case API.

### Folder layout (simplified)

```text
lib/
├── core/
│   ├── theme/
│   └── usecases/
├── features/
│   └── todo/
│       ├── data/           # models, datasources, repository implementations
│       ├── domain/         # entities, repository interfaces, use cases
│       └── presentation/   # bloc (events, states, bloc class), pages, widgets
└── main.dart               # DI: create repos → use cases → BLoCs → MaterialApp
```

Tests mirror this under `test/` (e.g. `test/features/todo/domain/usecases/`, `test/features/todo/presentation/bloc/`).

---

## How It Works (Data Flow)

1. **User action** (e.g. “Add task for today”, “Mark complete”):  
   The widget dispatches an **event** to the BLoC (e.g. `TodayTaskAdded(title)`, `TodayTaskCompleted(taskId)`).

2. **BLoC**:  
   The BLoC handles the event, calls the **use case** with the right parameters (e.g. `AddTaskForToday`, `CompleteTask`), and then:
   - Emits **loading** (optional).
   - On success: (optionally) calls a “load list” use case and emits **success** with new data.
   - On failure: emits **failure** with a user-friendly message.

3. **Use case**:  
   The use case calls the **repository** (e.g. `taskRepository.addTaskForToday(title)`). It contains no UI or storage logic—only orchestration of repository calls.

4. **Repository (implementation)**:  
   In the data layer, the repository implementation uses a **data source** (e.g. Hive) to read/write **models**, then maps them to **domain entities** and returns them (or throws).

5. **UI update**:  
   The page/screen is listening to the BLoC. When the BLoC emits a new **state**, `BlocBuilder`/`BlocConsumer` rebuilds the UI (e.g. updated task list, error snackbar).

So the flow is: **UI → Event → BLoC → Use case → Repository (interface) → Repository impl → Data source → Hive**.  
The UI never talks to the repository or data layer directly; it only talks to the BLoC via events and state.

---

## Key Conventions (What This Project Teaches)

- **Domain has no dependencies** on Flutter or data. It only defines entities and repository contracts.
- **One use case per action** (e.g. add task, complete task, delete task). Easy to unit test by mocking the repository.
- **BLoCs only use use cases**, not repositories. All dependency injection is done in `main.dart` (repos → use cases → BLoCs).
- **Immutable states** with `Equatable`; **explicit events** for every user or system action.
- **Widgets are dumb**: they dispatch events and display state; they do not call use cases or repositories.
- **Offline-first**: Hive is used for local storage; the repository abstraction allows swapping the implementation later without touching domain or presentation.

---

## Running the App

```bash
flutter pub get
flutter run
```

## Running Tests

```bash
flutter test
```

Unit tests cover **use cases** (with mocked repositories) and **BLoCs** (with mocked use cases) using `bloc_test` and `mocktail`.

---

## Further Detail

For a more detailed breakdown of entities, repository methods, use cases, and BLoC events/states, see **[ARCHITECTURE.md](ARCHITECTURE.md)**.
