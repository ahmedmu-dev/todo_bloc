# 📱 Todo App – Requirements Document

## 1. Goal
Build a **simple, clean, and reliable Todo application** using Flutter that helps users:
- Plan tasks for **tomorrow**
- Complete tasks **today**
- Stay consistent using **daily reminders**

The app should be lightweight, fast, and distraction-free.

---

## 2. Core Features

### 2.1 Task Management
Users can:
- Add tasks for **tomorrow**
- View tasks for **today**
- Mark tasks as **done**

Each task contains:
- `id`
- `title` (required)
- `isCompleted`
- `date` (today / tomorrow)
- `createdAt`
- `completedAt` (nullable)

---

### 2.2 Daily Flow Logic
- Tasks added for **tomorrow** automatically move to **today** at midnight.
- Completed tasks remain visible (dimmed) until the day ends.
- At the end of the day:
  - Undone tasks remain marked as incomplete
  - (Optional future feature) Move undone tasks to tomorrow

---

## 3. Notifications

### 3.1 Reminder to Plan Tomorrow
- User receives a **daily notification** at a user-selected time reminding them to:
  > “Set your tasks for tomorrow”

### 3.2 Reminder for Undone Tasks
- If there are **unfinished tasks for today**, the app sends a reminder:
  > “You still have unfinished tasks for today”

### 3.3 Notification Settings
- User can:
  - Enable / disable notifications
  - Choose reminder time
- Notifications must work on:
  - Android
  - iOS

---

## 4. User Experience (UI/UX)

### 4.1 Design Guidelines
- UI inspired by **Microsoft Todo**
  - Minimal
  - Clean typography
  - Soft colors
  - Clear task separation
- Support:
  - Light mode
  - Dark mode

### 4.2 Interaction Feedback
- When a task is marked as completed:
  - Play a **short happy sound**
  - Add a subtle animation (checkmark / fade)

---

## 5. Architecture & Technical Requirements

### 5.1 Architecture
The app **must strictly follow Clean Architecture**, with clear separation of layers:

#### Layers
- `presentation`
- `domain`
- `data`

#### Rules
- Presentation depends on domain
- Domain depends on nothing
- Data depends on domain
- No layer violations allowed

---

### 5.2 State Management
- Use **BLoC (flutter_bloc)**
- Events and states must be:
  - Explicit
  - Immutable
  - Well named
- No business logic inside UI widgets

---

### 5.3 Data Storage
- Use **local persistence only**
- Suggested options:
  - Hive
  - SQLite
- Repository pattern must be applied

---

## 6. Testing Requirements

### 6.1 Unit Testing (Mandatory)
Unit tests must be written for:
- Use cases
- BLoCs
- Repositories (mocked)

Testing tools:
- `flutter_test`
- `bloc_test`
- `mocktail` (or equivalent)

---

### 6.2 Test Coverage
- Core business logic must be covered
- Happy paths and failure cases included

---

## 7. Error Handling
- Graceful handling of:
  - Empty task input
  - Notification permission denied
  - Storage failures
- User-friendly messages only (no technical errors shown)

---

## 8. Performance & Code Quality
- App must:
  - Start fast
  - Avoid unnecessary rebuilds
- Follow:
  - SOLID principles
  - Meaningful naming
  - Small, focused files

---

## 9. Project Structure (Suggested)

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