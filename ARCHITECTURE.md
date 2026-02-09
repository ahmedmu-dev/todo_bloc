## Todo App – Architecture Overview

This document describes the technical architecture of the Todo app, aligned with the product requirements in `to_do_requirements.md`.

---

### 1. Clean Architecture Layers

- **Domain**
  - Pure Dart (no Flutter, no plugins, no IO).
  - Contains **entities**, **repository interfaces**, and **use cases**.
  - Knows nothing about storage, notifications plugins, or UI frameworks.

- **Data**
  - Implements the **repository interfaces** defined in the domain layer.
  - Uses **Hive** for local persistence and platform services (e.g. notifications).
  - Contains **models**, **datasources**, and **repository implementations**.

- **Presentation**
  - Flutter UI and state management with **BLoC** (`flutter_bloc`).
  - Widgets are “dumb”: they dispatch **events** and render based on **immutable states**.
  - Contains **pages**, **widgets**, and **BLoCs**.

**Allowed dependencies**

- Domain → depends on **nothing**.
- Data → depends on **Domain**.
- Presentation → depends on **Domain** (and Flutter / flutter_bloc), but **not** on Data directly (repositories are injected via DI).

---

### 2. Storage Choice

The app uses **Hive** for local, offline-first persistence.

- The data model is simple and document-like (tasks, notification settings) and does not require complex queries or joins.
- Hive is fast, lightweight, and widely used in Flutter apps.
- Serialization is handled via type adapters, keeping files small and focused.
- The repository abstraction keeps the door open to switch to SQLite or another store later without impacting the domain or presentation layers.

---

### 3. Folder Structure

The project follows a feature-first structure, with Clean Architecture inside each feature.

```text
lib/
 ├── core/
 │   ├── errors/
 │   ├── usecases/
 │   └── utils/
 ├── features/
 │   └── todo/
 │       ├── data/
 │       │   ├── datasources/
 │       │   ├── models/
 │       │   └── repositories/
 │       ├── domain/
 │       │   ├── entities/
 │       │   ├── repositories/
 │       │   └── usecases/
 │       └── presentation/
 │           ├── bloc/
 │           ├── pages/
 │           └── widgets/
 └── main.dart
```

Corresponding tests will mirror this layout under `test/`, e.g.:

```text
test/
 └── features/
     └── todo/
         └── domain/
             └── usecases/
```

---

### 4. Domain Layer Design

#### 4.1 Entities

- **Task**
  - Represents a single task scheduled either for **today** or **tomorrow**.
  - Fields:
    - `id` – unique identifier (string, e.g. UUID; generated in data layer).
    - `title` – required task title.
    - `isCompleted` – whether the task is completed.
    - `day` – `TaskDay.today` or `TaskDay.tomorrow` (business concept, not a raw date).
    - `createdAt` – creation timestamp (UTC).
    - `completedAt` – completion timestamp (UTC, nullable).

- **NotificationSettings**
  - Represents the user’s notification preferences.
  - Fields:
    - `notificationsEnabled` – master toggle.
    - `reminderTime` – time of day to remind the user.

- **ReminderTime**
  - Pure value object representing a time of day.
  - Fields:
    - `hour` – 0–23.
    - `minute` – 0–59.
  - The domain layer does **not** use Flutter’s `TimeOfDay` to remain framework-agnostic.

**Assumptions**

- All `DateTime` values are stored as UTC; conversion to/from local time is handled in upper layers if needed.
- `TaskDay` captures the product-level concept of “today vs tomorrow” instead of storing arbitrary calendar dates in the domain.

---

#### 4.2 Repository Interfaces

Domain defines the contracts; data layer provides the implementations.

- **TaskRepository**
  - `Future<List<Task>> getTasksForDay(TaskDay day);`
  - `Future<List<Task>> getTodayTasks();`
  - `Future<List<Task>> getTomorrowTasks();`
  - `Future<Task> addTaskForTomorrow(String title);`
  - `Future<Task> completeTask(String taskId, DateTime completedAt);`
  - `Future<List<Task>> getIncompleteTodayTasks();`
  - `Future<void> promoteTomorrowTasksToToday(DateTime now);`

- **NotificationSettingsRepository**
  - `Future<NotificationSettings> getSettings();`
  - `Future<void> saveSettings(NotificationSettings settings);`

**Assumptions**

- Promotion of tasks from **tomorrow** to **today** happens through a scheduled use case (e.g. around local midnight), not automatically inside the entity itself.
- Repositories may throw domain-level failures; presentation/BLoC will map them to user-friendly messages.

---

#### 4.3 Use Cases

A simple base interface is defined in `core/usecases/usecase.dart`:

- `abstract class UseCase<T, Params> { Future<T> call(Params params); }`
- `class NoParams { const NoParams(); }`

**Task-related use cases**

- `GetTodayTasks`
  - Input: `NoParams`
  - Output: `List<Task>`
  - Delegates to `TaskRepository.getTodayTasks()`.

- `GetTomorrowTasks`
  - Input: `NoParams`
  - Output: `List<Task>`
  - Delegates to `TaskRepository.getTomorrowTasks()`.

- `AddTaskForTomorrow`
  - Input: `AddTaskForTomorrowParams { String title }`
  - Output: `Task`
  - Delegates to `TaskRepository.addTaskForTomorrow(title)`.

- `CompleteTask`
  - Input: `CompleteTaskParams { String taskId, DateTime completedAt }`
  - Output: `Task`
  - Delegates to `TaskRepository.completeTask(...)`.

- `GetIncompleteTodayTasks`
  - Input: `NoParams`
  - Output: `List<Task>`
  - Used by reminder logic to check if there are unfinished tasks today.

- `PromoteTomorrowTasksToToday`
  - Input: `PromoteTasksParams { DateTime now }`
  - Output: `void`
  - Moves all tasks scheduled for **tomorrow** into **today** when appropriate (e.g. around midnight).

**Notification-related use cases**

- `GetNotificationSettings`
  - Input: `NoParams`
  - Output: `NotificationSettings`
  - Delegates to `NotificationSettingsRepository.getSettings()`.

- `UpdateNotificationSettings`
  - Input: `UpdateNotificationSettingsParams { bool enabled, ReminderTime reminderTime }`
  - Output: `void`
  - Delegates to `NotificationSettingsRepository.saveSettings(...)`.

---

### 5. BLoC Design (High Level)

Implementation of BLoCs lives in the **presentation** layer and will strictly depend on the use cases above. Only the high-level contracts and responsibilities are described here.

#### 5.1 TodayTasksBloc

- **Events**
  - `TodayTasksStarted` – initial load.
  - `TodayTasksRefreshed` – manual refresh (e.g. pull-to-refresh).
  - `TodayTaskCompleted` – user marks a task as completed.

- **State**
  - `TodayTasksStatus { initial, loading, success, failure }`
  - `TodayTasksState` contains:
    - `status`
    - `tasks` – list of `Task`
    - `errorMessage` – optional description for failure.

#### 5.2 TomorrowTasksBloc

- **Events**
  - `TomorrowTasksStarted`
  - `TomorrowTasksRefreshed`
  - `TomorrowTaskAdded` – create a new task for tomorrow.

- **State**
  - `TomorrowTasksStatus { initial, loading, success, failure }`
  - `TomorrowTasksState` contains:
    - `status`
    - `tasks`
    - `errorMessage`

#### 5.3 NotificationSettingsBloc

- **Events**
  - `NotificationSettingsRequested`
  - `NotificationSettingsToggled`
  - `NotificationReminderTimeChanged`
  - `NotificationPermissionStatusChanged` (mapped from platform-level permission info).

- **State**
  - `NotificationSettingsStatus { initial, loading, success, failure }`
  - `NotificationSettingsState` contains:
    - `status`
    - `settings` – current `NotificationSettings` (nullable during initial load).
    - `permissionDenied` – whether notifications are blocked at OS level.
    - `errorMessage`

---

### 6. Testing Strategy (Domain & BLoCs)

- **Domain**
  - Unit tests for all use cases, mocking repository interfaces with `mocktail`.
  - Cover both success paths and failure paths (e.g. storage failures).

- **BLoCs**
  - Use `bloc_test` to verify event → state transitions.
  - Mock use cases to simulate repository outcomes.

Tests will live under `test/features/todo/...` and will be added alongside each implemented piece.

