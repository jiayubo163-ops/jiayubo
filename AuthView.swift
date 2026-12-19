import SwiftUI

struct AuthView: View {
    @EnvironmentObject private var session: SessionStore
    @State private var email = ""
    @State private var password = ""
    @State private var isRegister = false
    @State private var isWorking = false
    @State private var localError: String?

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                Spacer()
                VStack(alignment: .leading, spacing: 8) {
                    Text("DAYLOG")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .tracking(3)
                        .foregroundStyle(.secondary)
                    Text(isRegister ? "创建你的账号。" : "欢迎回来。")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                    Text("把每一次努力，变成看得见的记录。")
                        .foregroundStyle(.secondary)
                }
                VStack(spacing: 14) {
                    TextField("邮箱地址", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(16)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
                    SecureField("密码（至少 6 位）", text: $password)
                        .textContentType(isRegister ? .newPassword : .password)
                        .padding(16)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
                }
                if let localError {
                    Text(localError).font(.footnote).foregroundStyle(.red)
                }
                Button {
                    Task { await submit() }
                } label: {
                    HStack {
                        if isWorking { ProgressView().tint(.white) }
                        Text(isRegister ? "注册账号" : "登录")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(17)
                    .foregroundStyle(.white)
                    .background(Color(red: 0.12, green: 0.38, blue: 0.31), in: RoundedRectangle(cornerRadius: 15))
                }
                .disabled(isWorking || email.isEmpty || password.count < 6)
                Button(isRegister ? "已有账号？返回登录" : "没有账号？立即注册") {
                    isRegister.toggle()
                    localError = nil
                }
                .frame(maxWidth: .infinity)
                .font(.subheadline)
                Spacer()
                Text("登录即表示你同意妥善保管自己的账号信息。")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity)
            }
            .padding(24)
        }
    }

    private func submit() async {
        isWorking = true
        localError = nil
        defer { isWorking = false }
        do {
            if isRegister {
                try await session.signUp(email: email.trimmingCharacters(in: .whitespaces), password: password)
            } else {
                try await session.signIn(email: email.trimmingCharacters(in: .whitespaces), password: password)
            }
        } catch {
            localError = error.localizedDescription
        }
    }
}
