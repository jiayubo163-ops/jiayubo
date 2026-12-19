import SwiftUI

struct RootView: View {
    @EnvironmentObject private var session: SessionStore

    var body: some View {
        Group {
            if session.user == nil {
                AuthView()
            } else {
                MainTabView()
            }
        }
        .tint(Color(red: 0.12, green: 0.38, blue: 0.31))
        .alert("提示", isPresented: Binding(
            get: { session.errorMessage != nil },
            set: { if !$0 { session.errorMessage = nil } }
        )) {
            Button("知道了", role: .cancel) { session.errorMessage = nil }
        } message: {
            Text(session.errorMessage ?? "")
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("今日", systemImage: "checkmark.circle") }
            HistoryView()
                .tabItem { Label("记录", systemImage: "calendar") }
            StatisticsView()
                .tabItem { Label("统计", systemImage: "chart.bar") }
            AccountView()
                .tabItem { Label("我的", systemImage: "person.crop.circle") }
        }
    }
}
