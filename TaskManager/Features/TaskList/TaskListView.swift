import SwiftUI

/// The task list screen: shows tasks with a priority indicator and a completion
/// toggle, supports pull-to-refresh and swipe-to-delete, and creates new tasks via
/// a modal create form.
struct TaskListView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var viewModel: TaskListViewModel

    @State private var isPresentingCreate = false

    /// The view model is built by the coordinator and injected lazily so the
    /// `@StateObject` is created exactly once.
    init(viewModel: @autoclosure @escaping () -> TaskListViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        content
            .alert(
                "Something went wrong",
                isPresented: Binding(
                    get: { viewModel.actionError != nil },
                    set: { if !$0 { viewModel.actionError = nil } }
                )
            ) {
                Button("OK", role: .cancel) { viewModel.actionError = nil }
            } message: {
                Text(viewModel.actionError ?? "")
            }
            .navigationTitle("Tasks")
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button {
                        isPresentingCreate = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add task")
                }
            }
            .sheet(isPresented: $isPresentingCreate) {
                TaskCreateView(viewModel: coordinator.makeCreateViewModel())
            }
            .task { await viewModel.start() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loading:
            LoadingView(message: "Loading tasks...")
        case .error(let message):
            ErrorStateView(message: message) {
                Task { await viewModel.load() }
            }
        case .loaded:
            if viewModel.tasks.isEmpty {
                emptyState
            } else {
                taskList
            }
        }
    }

    private var taskList: some View {
        List {
            ForEach(viewModel.tasks) { task in
                HStack(spacing: 12) {
                    Button {
                        Task { await viewModel.toggleDone(task) }
                    } label: {
                        Image(systemName: task.done ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(task.done ? Color.accentColor : Color.secondary)
                    }
                    .buttonStyle(.borderless)
                    .accessibilityLabel(task.done ? "Mark \(task.title) as not done" : "Mark \(task.title) as done")

                    NavigationLink(value: Route.detail(taskID: task.id)) {
                        TaskRowView(task: task)
                    }
                }
            }
            .onDelete { offsets in
                Task { await viewModel.delete(at: offsets) }
            }
        }
        .refreshable { await viewModel.refresh() }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "checklist")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text("No tasks yet")
                .font(.headline)
            Text("Tap + to add your first task.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
