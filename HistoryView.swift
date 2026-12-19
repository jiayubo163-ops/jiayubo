import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var session: SessionStore
    @State private var selectedDate = Date()

    private var dayTasks: [DayTask] { session.tasks.filter { $0.isCompleted(on: selectedDate) } }

    var body: some View {
        NavigationStack {
            List {
                DatePicker("选择日期", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                Section("\(selectedDate.formatted(date: .long, time: .omitted)) · 完成记录") {
                    if dayTasks.isEmpty {
                        ContentUnavailableView("这一天暂无打卡", systemImage: "calendar")
                    } else {
                        ForEach(dayTasks) { task in
                            VStack(alignment: .leading, spacing: 8) {
                                Label(task.title, systemImage: "checkmark.circle.fill")
                                    .foregroundStyle(.primary)
                                if let url = task.photoURLs[DateKey.string(from: selectedDate)], let imageURL = URL(string: url) {
                                    AsyncImage(url: imageURL) { image in
                                        image.resizable().scaledToFill()
                                    } placeholder: {
                                        RoundedRectangle(cornerRadius: 12).fill(Color(.tertiarySystemFill))
                                    }
                                    .frame(height: 150).clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                            .padding(.vertical, 5)
                        }
                    }
                }
            }
            .navigationTitle("打卡记录")
        }
    }
}
