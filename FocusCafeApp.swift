import SwiftUI

@main
struct FocusCafeApp: App {
    @StateObject private var model = TimerModel()
    var body: some Scene {
        WindowGroup {
            TabView {
                TimerView().tabItem { Label("타이머", systemImage: "cup.and.saucer") }
                QuizView().tabItem { Label("AI 퀴즈", systemImage: "questionmark.bubble") }
                StatsView().tabItem { Label("통계", systemImage: "chart.bar") }
            }
            .environmentObject(model)
        }
    }
}
