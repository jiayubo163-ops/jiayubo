import SwiftUI
import PhotosUI

struct HomeView: View {
    @EnvironmentObject private var session: SessionStore
    @State private var showingAdd = false
    @State private var selectedTask: DayTask?
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var proofImage: UIImage?
    @State private var showingProof = false

    private var completedCount: Int { session.tasks.filter { $0.isCompleted() }.count }
    private var progress: Double {
        session.tasks.isEmpty ? 0 : Double(completedCount) / Double(session.tasks.count)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(Date.now.formatted(.dateTime.year().month().day().weekday(.wide)))
                            .font(.subheadline).foregroundStyle(.secondary)
                        Text("今天也要有所收获。")
                            .font(.system(size: 29, weight: .bold, design: .rounded))
                        Text("\(completedCount) / \(session.tasks.count) 项任务已完成")
                            .font(.subheadline).foregroundStyle(.secondary)
                        ProgressView(value: progress)
                            .tint(Color(red: 0.12, green: 0.38, blue: 0.31))
                            .padding(.top, 4)
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 22))

                    HStack {
                        Text("今日任务").font(.title3.bold())
                        Spacer()
                        Button { showingAdd = true } label: {
                            Label("添加", systemImage: "plus")
                                .font(.subheadline.weight(.semibold))
                        }
                    }

                    if session.tasks.isEmpty {
                        ContentUnavailableView("还没有任务", systemImage: "checklist", description: Text("添加第一项任务，开始记录每一天。"))
                            .padding(.top, 24)
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(session.tasks) { task in
                                TaskRow(task: task) {
                                    selectedTask = task
                                    proofImage = nil
                                    showingProof = true
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Color(.systemBackground))
            .navigationBarHidden(true)
            .sheet(isPresented: $showingAdd) { AddTaskView() }
            .sheet(isPresented: $showingProof) {
                if let selectedTask {
                    ProofSheet(task: selectedTask)
                }
            }
        }
    }
}

struct TaskRow: View {
    let task: DayTask
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                Image(systemName: task.isCompleted() ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(task.isCompleted() ? Color.green : Color.secondary)
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title).font(.body.weight(.semibold)).foregroundStyle(.primary)
                    if !task.note.isEmpty {
                        Text(task.note).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    } else {
                        Text(task.isCompleted() ? "今日已完成" : "点击打卡并上传照片")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
            }
            .padding(16)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 17))
        }
        .buttonStyle(.plain)
    }
}

struct AddTaskView: View {
    @EnvironmentObject private var session: SessionStore
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var note = ""
    @State private var saving = false
    @State private var error: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("任务信息") {
                    TextField("例如：英语听力 30 分钟", text: $title)
                    TextField("备注（选填）", text: $note, axis: .vertical)
                }
                if let error { Text(error).foregroundStyle(.red) }
            }
            .navigationTitle("新建任务")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { Task { await save() } }.disabled(title.trimmingCharacters(in: .whitespaces).isEmpty || saving)
                }
            }
        }
    }

    private func save() async {
        saving = true
        defer { saving = false }
        do {
            try await session.addTask(title: title.trimmingCharacters(in: .whitespaces), note: note)
            dismiss()
        } catch { error = error.localizedDescription }
    }
}

struct ProofSheet: View {
    @EnvironmentObject private var session: SessionStore
    @Environment(\.dismiss) private var dismiss
    let task: DayTask
    @State private var photoItem: PhotosPickerItem?
    @State private var image: UIImage?
    @State private var saving = false
    @State private var error: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(task.title).font(.title2.bold())
                    Text(task.note.isEmpty ? "完成任务后，可以添加照片作为凭证。" : task.note)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if let image {
                    Image(uiImage: image)
                        .resizable().scaledToFit()
                        .frame(maxHeight: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                } else {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        VStack(spacing: 12) {
                            Image(systemName: "photo.badge.plus").font(.system(size: 38))
                            Text("选择打卡照片")
                        }
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity).frame(height: 180)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18))
                    }
                }
                if let error { Text(error).font(.footnote).foregroundStyle(.red) }
                Button {
                    Task { await markDone() }
                } label: {
                    HStack {
                        if saving { ProgressView().tint(.white) }
                        Text(task.isCompleted() ? "更新今日打卡" : "确认完成打卡")
                    }
                    .fontWeight(.semibold).frame(maxWidth: .infinity).padding(16)
                    .foregroundStyle(.white)
                    .background(Color(red: 0.12, green: 0.38, blue: 0.31), in: RoundedRectangle(cornerRadius: 14))
                }
                .disabled(saving)
                if task.isCompleted() {
                    Button("取消今日打卡", role: .destructive) {
                        Task {
                            do { try await session.undoCompletion(task); dismiss() }
                            catch { self.error = error.localizedDescription }
                        }
                    }
                }
                Spacer()
            }
            .padding(22)
            .navigationTitle("任务打卡")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("关闭") { dismiss() } } }
            .onChange(of: photoItem) { _, item in
                Task {
                    guard let data = try? await item?.loadTransferable(type: Data.self),
                          let uiImage = UIImage(data: data) else { return }
                    image = uiImage
                }
            }
        }
    }

    private func markDone() async {
        saving = true
        defer { saving = false }
        do {
            try await session.completeTask(task, image: image)
            dismiss()
        } catch { error = error.localizedDescription }
    }
}
