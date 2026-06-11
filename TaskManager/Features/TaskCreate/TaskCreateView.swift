import SwiftUI

/// A modal form for creating a task with a title (required), optional notes, and
/// a priority. Presented as a sheet from the task list.
struct TaskCreateView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: TaskCreateViewModel

    /// Built by the coordinator and injected lazily so the `@StateObject` is
    /// created exactly once.
    init(viewModel: @autoclosure @escaping () -> TaskCreateViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        NavigationStack {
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
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        Task {
                            if await viewModel.create() { dismiss() }
                        }
                    }
                    .disabled(!viewModel.isValid || viewModel.isSaving)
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
