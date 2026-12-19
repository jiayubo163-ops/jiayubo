import SwiftUI

struct StatisticsView: View {
    @EnvironmentObject private var session: SessionStore
    private var total: Int { session.tasks.reduce(0) { $0 + $1.completedDates.count } }
    private var today: Int { session.tasks.filter { $0.isCompleted() }.count }
    private var rate: Int {
        guard !session.tasks.isEmpty else { return 0 }
        return Int(Double(today) / Double(session.tasks.count) * 100)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    metric("今日完成", value: "\(today)", suffix: "项", symbol: "checkmark.circle")
                    metric("累计打卡", value: "\(total)", suffix: "次", symbol: "calendar")
                    metric("今日完成率", value: "\(rate)", suffix: "%", symbol: "chart.pie")
                    VStack(alignment: .leading, spacing: 12) {
                        Text("任务概览").font(.headline)
                        ForEach(session.tasks) { task in
                            HStack {
                                Text(task.title)
                                Spacer()
                                Text("\(task.completedDates.count) 次")
                                    .foregroundStyle(.secondary).monospacedDigit()
                            }
                            .font(.subheadline)
                            if task.id != session.tasks.last?.id { Divider() }
                        }
                        if session.tasks.isEmpty {
                            Text("创建任务后，这里会显示你的打卡统计。")
                                .font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18))
                }
                .padding(20)
            }
            .navigationTitle("数据统计")
        }
    }

    private func metric(_ title: String, value: String, suffix: String, symbol: String) -> some View {
        HStack {
            Image(systemName: symbol).font(.title2).foregroundStyle(.green).frame(width: 44)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.subheadline).foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(value).font(.system(size: 30, weight: .bold, design: .rounded))
                    Text(suffix).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .padding(18)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18))
    }
}
