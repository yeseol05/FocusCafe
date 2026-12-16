import SwiftUI
import Combine
import UserNotifications
import AudioToolbox

final class TimerModel: ObservableObject {
    @Published var focusMin = 25 { didSet { reset() } }
    @Published var restMin = 5 { didSet { reset() } }
    @Published var isFocus = true
    @Published var running = false
    @Published var left: Double = 25 * 60
    @Published var study = UserDefaults.standard.dictionary(forKey: "study") as? [String: Double] ?? [:]
    @Published var leaves = UserDefaults.standard.integer(forKey: "leaves")
    private var last = Date()

    var total: Double { Double(isFocus ? focusMin : restMin) * 60 }
    var today: Double { study[Self.key(Date())] ?? 0 }
    static func key(_ d: Date) -> String { d.formatted(.iso8601.year().month().day()) }

    func toggle() {
        running ? tick() : ()
        running.toggle()
        last = Date()
        UIApplication.shared.isIdleTimerDisabled = running  // 화면 자동 잠금 방지
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }
    func reset() { running = false; isFocus = true; left = total }

    func tick() {
        guard running else { return }
        let now = Date()
        let d = min(now.timeIntervalSince(last), left)
        last = now
        left -= d
        if isFocus {
            study[Self.key(now), default: 0] += d
            UserDefaults.standard.set(study, forKey: "study")
        }
        if left <= 0 {
            AudioServicesPlaySystemSound(1005)
            isFocus.toggle()
            left = total
        }
    }

    // 집중 중 앱을 벗어나면: 타이머 정지 + 이탈 기록 + 알림
    func leftApp() {
        guard running, isFocus else { return }
        toggle()
        leaves += 1
        UserDefaults.standard.set(leaves, forKey: "leaves")
        let c = UNMutableNotificationContent()
        c.title = "FocusCafe"
        c.body = "커피가 식고 있어요. 돌아와서 다시 집중해요!"
        c.sound = .default
        let t = UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false)
        UNUserNotificationCenter.current().add(.init(identifier: "leave", content: c, trigger: t))
    }
}
