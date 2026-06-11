# Task Manager

A small iOS task board built with **SwiftUI**, **Swift Concurrency (async/await)**, and an **MVVM+C** architecture. The networking layer is mocked (artificial latency + occasional failures) so the full CRUD + error-handling flow can be exercised without a backend.

**Requirements:** iOS 16+. Open in a recent Xcode (project format is Xcode 16 / `objectVersion = 77`).

## Features
- Task list with title, a priority indicator, and a tap-to-complete control
- Add a task via a modal form: title (required), optional notes, and priority (Low / Medium / High)
- Tap a row to open a detail screen and edit title, notes, priority, and done
- Swipe to delete; pull to refresh
- Auto-sorted list: incomplete first, then by priority (high to low), then by title
- Optimistic complete-toggle that rolls back and surfaces an alert if the save fails
- Loading, empty, and error (with retry) states, driven by the mock layer
- Mocked service: 300-800 ms latency and ~15% failure on load/save
- Live updates: every mutation is broadcast to all screens via an `AsyncStream`

## Architecture (MVVM+C)
- **Models** - `TaskItem`, `TaskPriority` (case-insensitive decoding so `"High"/"Medium"/"Low"` API payloads work)
- **Services** - `TaskServiceProtocol` + `MockTaskService`, backed by an `actor TaskStore` that broadcasts changes through an `AsyncStream<[TaskItem]>`
- **ViewModels** - `TaskListViewModel`, `TaskCreateViewModel`, `TaskDetailViewModel` (`@MainActor`, `ObservableObject`)
- **Coordinator** - `AppCoordinator` owns the `NavigationStack` path and builds view models (the DI seam)
- **Views** - `TaskListView`, `TaskCreateView`, `TaskDetailView`, plus reusable `PriorityBadge` / `LoadingView` / `ErrorStateView`

> The model is named `TaskItem` (not `Task`) to avoid colliding with Swift Concurrency's `Task`.

## Project structure (feature-first)
Files are organized by feature rather than by technical role, so each screen's view and view model live together and a single feature can be reasoned about (or extracted into its own module) in isolation. This scales better across a team: clearer ownership and fewer merge conflicts in shared folders.
```
TaskManager/
  App/                  TaskManagerApp, RootView (composition root)
  Core/
    Models/             TaskItem, TaskPriority
    Services/           TaskServiceProtocol, MockTaskService, TaskStore, TaskServiceError
    Navigation/         AppCoordinator, Route
  Features/
    TaskList/           TaskListView, TaskRowView, TaskListViewModel
    TaskDetail/         TaskDetailView, TaskDetailViewModel
    TaskCreate/         TaskCreateView, TaskCreateViewModel
  SharedUI/             PriorityBadge, LoadingView, ErrorStateView
```

## Running the app
This is a standard Xcode project; no project generator is required. The target uses Xcode's **file-system-synchronized groups**, so any file added under `TaskManager/` is included automatically.

```sh
open TaskManager.xcodeproj
```

Then select an iOS 16+ simulator and run.

## Tooling
- `.gitignore` excludes per-developer Xcode state (`xcuserdata/`) and build artifacts.

## Notes & trade-offs
- **No on-disk persistence**: state lives in-memory in the `TaskStore` actor (the brief allows in-memory).
- **Delete is latency-only** (no induced failure) so cleanup never strands rows; load/save fail ~15% to exercise error paths.
