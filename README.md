# Offline-First Task Manager App

A Flutter mobile application that allows users to manage tasks with full offline support, structured clean architecture, and a polished, premium user experience.

---

## 🚀 Key Features

* **Task Management**: Create, view, edit, and delete tasks.
* **Offline-First Persistence**: Tasks and settings persist across app launches utilizing **Hive** local storage.
* **Visual Priority Indicators**: Low (Green), Medium (Amber), and High (Red) priority visual tags.
* **Completion State & Animations**: Tap to mark tasks as completed. Includes a bouncy scale checkbox animation and a smooth fading title strike-through.
* **Interactive Filtering**: Filter tasks seamlessly between **All**, **Pending**, and **Completed** lists with real-time counters.
* **Search Functionality**: Instantly search tasks by title or description.
* **Sorting Capabilities**: Sort tasks by **Due Date** or **Priority (High to Low)**.
* **Swipe to Delete with Undo**: Swipe left on any task card to delete it, with a floating SnackBar to undo the action instantly.
* **Persistent Dark Mode**: Toggle light/dark themes with preference persisted locally.

---

## 🛠️ Architecture & Folder Structure

This project is built following **Clean Architecture** principles to ensure clear separation of concerns, testability, and maintainability.

```text
lib/
├── data/
│   ├── datasources/        # Local data storage operations (Hive interaction)
│   ├── models/             # Hive storage schemas and entity mapping logic
│   └── repositories/       # Implementation of domain repository interface
│
├── domain/
│   ├── entities/           # Pure business objects (TaskEntity, TaskPriority)
│   ├── repositories/       # Abstract repository interfaces
│   └── usecases/           # Individual business workflows (Get, Add, Edit, Delete)
│
├── presentation/
│   ├── cubit/              # State management components (TaskCubit, ThemeCubit)
│   ├── screens/            # Application views (TaskListScreen, TaskFormScreen)
│   └── theme/              # Styling guidelines & HSL-tailored Light/Dark themes
│
└── main.dart               # App entrypoint (initialization and dependency injection)
```

### Architectural Decisions & State Management

1. **Clean Architecture separation**:
   * The **Domain Layer** contains pure Dart code and defines our core rules without depending on outside packages or UI.
   * The **Data Layer** handles persistence, mapping external databases to domain entities.
   * The **Presentation Layer** listens to changes and handles UI layouts.
2. **State Management**: **Cubit (Flutter BLoC)** is used because it provides a predictable state loop, separates business logic from views, and integrates cleanly with Clean Architecture.
3. **Database Choice**: **Hive** was chosen for offline persistence because it is a fast, lightweight NoSQL database written in pure Dart. It has zero native C/C++ compilation overhead, making it highly cross-platform, robust, and clean to run on Windows, macOS, Linux, and Mobile.

---

## ⚡ Setup & Installation Instructions

### Prerequisites
* Flutter SDK (3.10.x or higher) installed and configured on your machine.
* Dart SDK (3.x) matching the SDK constraints.

### Step-by-Step Run Guide

1. **Clone or Navigate** to the project directory:
   ```bash
   cd d:/FlutterProjects/todo_app
   ```

2. **Retrieve Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Generate Code** (Hive adapters):
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the App**:
   * To run on connected mobile emulator/devices:
     ```bash
     flutter run
     ```
   * Or run in release mode for production testing:
     ```bash
     flutter run --release
     ```

5. **Run the Automated Tests**:
   To execute unit tests verifying state transitions, filtering logic, and CRUD operations:
   ```bash
   flutter test
   ```

---

## 🧩 Assumptions & Trade-offs

* **Index-Based Enum Mapping**: We store task priorities in Hive using their integer indices (`TaskPriority.index`). This keeps database models clean and fast. The trade-off is that changing the order of the enum items could cause database corruption. We mitigated this by writing safe lookup wrappers (`TaskPriority.values[priorityIndex]`) with fallback defaults.
* **Synchronous UI Updates**: When a task is added, updated, or deleted, the UI updates its state local list copy instantly while executing the Hive operation asynchronously in the background. This results in a fast, responsive user interface with no loading indicator lag for simple local edits.
* **Cubit State Sync**: Instead of loading the entire list from the database on every filter or sort tap, the `TaskCubit` keeps a copy of `allTasks` and computes the `filteredTasks` list synchronously on the fly. This keeps UI rendering immediate and reduces database read overhead.
