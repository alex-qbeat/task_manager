import SwiftUI

/// The detail/edit screen: lets the user edit every field of a task and save.
struct TaskDetailView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    @StateObject private var viewModel: TaskDetailViewModel

    /// The view model is built by the coordinator and injected lazily so the
    /// `@StateObject` is created exactly once.
    init(viewModel: @autoclosure @escaping () -> TaskDetailViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        Group {
            if viewModel.isLoading {
                LoadingView()
            } else {
                form
            }
        }
        .navigationTitle("Edit Task")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    Task {
                        if await viewModel.save() {
                            coordinator.pop()
                        }
                    }
                }
                .disabled(viewModel.isLoading || !viewModel.isValid || !viewModel.isDirty || viewModel.isSaving)
            }
        }
        .overlay { savingOverlay }
        .alert(
            "Couldn't save",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .task { await viewModel.start() }
    }

    private var form: some View {
        Form {
            Section("Title") {
                TextField("Task title", text: $viewModel.title)
            }
            Section("Notes") {
                TextField("Add notes", text: $viewModel.notes, axis: .vertical)
                    .lineLimit(3...6)
            }
            Section("Priority") {
                Picker("Priority", selection: $viewModel.priority) {
                    ForEach(TaskPriority.allCases) { priority in
                        Text(priority.title).tag(priority)
                    }
                }
                .pickerStyle(.segmented)
            }
            Section {
                Toggle("Completed", isOn: $viewModel.done)
            }
        }
    }

    @ViewBuilder
    private var savingOverlay: some View {
        if viewModel.isSaving {
            ZStack {
                Color.black.opacity(0.1).ignoresSafeArea()
                ProgressView("Saving...")
                    .padding(20)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}
