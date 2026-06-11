import SwiftUI

/// The tappable content of a task row (title + priority). The completion toggle is a
/// sibling control in `TaskListView` so it can capture its own taps independently of
/// the row's navigation link.
struct TaskRowView: View {
    let task: TaskItem

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(task.title)
                .font(.body)
                .strikethrough(task.done, color: .secondary)
                .foregroundStyle(task.done ? .secondary : .primary)
            PriorityBadge(priority: task.priority)
        }
    }
}
