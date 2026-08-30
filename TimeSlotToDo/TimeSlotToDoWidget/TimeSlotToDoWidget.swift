import WidgetKit
import SwiftUI

struct TimeSlotToDoWidget: Widget {
    let kind: String = "TimeSlotToDoWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            TimeSlotToDoWidgetEntryView(entry: entry)
                .containerBackground(Theme.background, for: .widget)
        }
        .configurationDisplayName("時間帯のToDo")
        .description("現在の時間帯に該当するToDoリストを表示します。")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct TimeSlotToDoWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: TimeSlotEntry

    private var visibleTodos: [TimeSlotEntry.TodoSnapshot] {
        let limit = family == .systemSmall ? 3 : (family == .systemMedium ? 4 : 8)
        return Array(entry.todos.prefix(limit))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title = entry.timeSlotTitle {
                Text(title)
                    .font(.headline)
                    .lineLimit(1)

                if entry.todos.isEmpty {
                    Text("タスクはありません")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(visibleTodos) { todo in
                            HStack(spacing: 6) {
                                Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(todo.isCompleted ? Theme.accent : Color.secondary)
                                Text(todo.title)
                                    .strikethrough(todo.isCompleted)
                                    .lineLimit(1)
                            }
                            .font(.caption)
                        }
                        if entry.todos.count > visibleTodos.count {
                            Text("他 \(entry.todos.count - visibleTodos.count) 件")
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .cardStyle(padding: 10)
                }
            } else {
                Text("該当する時間帯はありません")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview(as: .systemSmall) {
    TimeSlotToDoWidget()
} timeline: {
    TimeSlotEntry.placeholder
}
