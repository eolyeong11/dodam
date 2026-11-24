import AVFoundation
import SwiftUI
import UserNotifications

/// The two notifications from the Figma "스마트폰 화면" frames.
enum Notices {
    private static let items: [(id: String, body: String, to: String, delay: TimeInterval)] = [
        ("book", "스승님의 노하우를\n모두 배웠어요!", "bookNotice", 6),
        ("money", "“해외 1인 가구를 위한 명절 부엌”\n후기를 확인해보세요!", "moneyNotice", 14),
    ]

    static func route(for key: String?) -> Route? {
        switch key {
        case "bookNotice": .bookNotice
        case "moneyNotice": .moneyNotice
        default: nil
        }
    }

    /// asked from the onboarding permission screen, not at launch
    static func requestPermission() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    }

    /// Called when a recording session ends: Dodam "finishes the book" a few seconds later.
    static func scheduleBookNotices() {
        Task {
            let center = UNUserNotificationCenter.current()
            let settings = await center.notificationSettings()
            guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else {
                // notifications off: show an in-app banner instead
                for n in items {
                    DispatchQueue.main.asyncAfter(deadline: .now() + n.delay) {
                        if let to = route(for: n.to) {
                            withAnimation { Router.shared.banner = Banner(text: n.body, to: to) }
                        }
                    }
                }
                return
            }
            for n in items {
                let content = UNMutableNotificationContent()
                content.title = "도담"
                content.body = n.body
                content.sound = .default
                content.userInfo = ["to": n.to]
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: n.delay, repeats: false)
                try? await center.add(UNNotificationRequest(identifier: n.id, content: content, trigger: trigger))
            }
        }
    }
}

/// Dodam reads reviews aloud.
final class Speaker {
    static let shared = Speaker()
    private let synth = AVSpeechSynthesizer()

    func speak(_ text: String) {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        synth.stopSpeaking(at: .immediate)
        let u = AVSpeechUtterance(string: text)
        u.voice = AVSpeechSynthesisVoice(language: "ko-KR")
        u.rate = AVSpeechUtteranceDefaultSpeechRate * 1.05
        synth.speak(u)
    }

    func stop() {
        synth.stopSpeaking(at: .immediate)
    }
}
