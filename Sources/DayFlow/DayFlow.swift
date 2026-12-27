import SwiftUI

struct Activity: Codable, Identifiable {
    var id = UUID()
    var title: String
    var start: Date
    var minutes: Int
    var done = false
}

@main
struct DayFlowApp: App {
    var body: some Scene {
        WindowGroup { PlannerView() }
    }
}

struct PlannerView: View {
    @AppStorage("dayflow.activities.v1") private var stored = Data()
    @State private var activities: [Activity] = []
    @State private var day = Date()
    @State private var name = ""
    @State private var time = Date()
    @State private var minutes = 30

    private var visible: [Activity] {
        activities.filter { Calendar.current.isDate($0.start, inSameDayAs: day) }
            .sorted { $0.start < $1.start }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "snowflake").foregroundStyle(.cyan)
                Text("DayFlow").font(.largeTitle.bold())
                Spacer()
                Button("Today") { day = Date() }
            }
            DatePicker("Plan for", selection: $day, displayedComponents: .date)
            ProgressView(value: Double(visible.filter { $0.done }.count),
                         total: Double(max(1, visible.count)))
            Text("\(visible.filter { $0.done }.count) of \(visible.count) completed")
                .font(.caption).foregroundStyle(.secondary)
            HStack {
                TextField("Activity", text: $name)
                DatePicker("Start", selection: $time, displayedComponents: .hourAndMinute)
                Stepper("\(minutes) min", value: $minutes, in: 5...480, step: 5)
                Button("Add", action: add)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            List {
                ForEach(visible) { activity in
                    HStack {
                        Button {
                            if let i = activities.firstIndex(where: { $0.id == activity.id }) {
                                activities[i].done.toggle()
                                save()
                            }
                        } label: {
                            Image(systemName: activity.done ? "checkmark.circle.fill" : "circle")
                        }.buttonStyle(.plain)
                        .accessibilityLabel(activity.done ? "Mark incomplete" : "Mark complete")
                        Text(activity.start, style: .time).monospacedDigit()
                        Text(activity.title).strikethrough(activity.done)
                            .foregroundStyle(activity.done ? Color.secondary : Color.primary)
                        Spacer()
                        Text("\(activity.minutes) min").foregroundStyle(.secondary)
                        Button {
                            activities.removeAll { $0.id == activity.id }
                            save()
                        } label: { Image(systemName: "trash") }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Delete activity")
                    }
                }
            }
        }
        .padding(24)
        .frame(minWidth: 650, minHeight: 450)
        .background(LinearGradient(colors: [.cyan.opacity(0.13), .clear],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
        .onAppear {
            activities = (try? JSONDecoder().decode([Activity].self, from: stored)) ?? []
        }
    }

    private func add() {
        let calendar = Calendar.current
        let parts = calendar.dateComponents([.hour, .minute], from: time)
        guard let start = calendar.date(bySettingHour: parts.hour ?? 9,
                                        minute: parts.minute ?? 0, second: 0, of: day) else { return }
        let title = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }
        activities.append(Activity(title: title, start: start, minutes: minutes))
        name = ""
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(activities) { stored = data }
    }
}
