import SwiftUI

struct AccountView: View {
    @EnvironmentObject private var session: SessionStore

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 14) {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 46)).foregroundStyle(.secondary)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("DAYLOG 用户").font(.headline)
                            Text(session.user?.email ?? "").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }
                Section {
                    LabeledContent("账号类型", value: "邮箱账号")
                    LabeledContent("云端同步", value: "已启用")
                }
                Section {
                    Button(role: .destructive) { session.signOut() } label: {
                        Label("退出登录", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
                Section {
                    Text("DAYLOG · 记录每一次认真")
                        .font(.caption).foregroundStyle(.tertiary)
                }
            }
            .navigationTitle("我的")
        }
    }
}
