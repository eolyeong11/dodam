import SwiftUI

struct Device {
    let name: String
    let img: String
}

let DEVICES: [String: Device] = [
    "watch": Device(name: "Apple Watch Ultra 4", img: "watch"),
    "robot": Device(name: "반려로봇 도담", img: "robot"),
]
let DEVICE_ORDER = ["watch", "robot"]

/// In-memory prototype state shared across screens.
@MainActor
final class AppState: ObservableObject {
    static let shared = AppState()

    @Published var devices: [String] = []
    @Published var permissions: [String: Bool] = ["device": false, "camera": false, "mic": false, "bluetooth": false]

    @Published var profileName = "최성혜"
    @Published var profileAge = 72

    @Published var bank = "우리은행"
    @Published var accountNumber = "1002-000-123456"
    @Published var accountHolder = "최성혜"

    // The book Dodam assembled from the senior's recordings.
    @Published var bookTitle = "해외 1인 가구를 위한 명절 부엌"
    /// 시금치 양: 음성 수정 전 100g → 수정 후 30g (6074:18454 → 6074:18529)
    @Published var spinach = "100g"
    @Published var fixedSubtitle = false

    @Published var selectedRecipeId = "japchae"
    @Published var selectedBookId = "kitchen"
    @Published var selectedScarfStep = 0
}
