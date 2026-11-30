import SwiftUI
import AVFoundation
import Speech
import CoreBluetooth
import WatchConnectivity

/// sleeps; false when the task was cancelled (screen left)
func wait(_ seconds: Double) async -> Bool {
    try? await Task.sleep(for: .seconds(seconds))
    return !Task.isCancelled
}

/// Orange rounded app icon with the peeking Dodam face (splash / login).
struct AppIcon: View {
    var size: CGFloat = 120
    var peek: CGSize = .zero

    var body: some View {
        let k = size / 120
        AbsoluteLayout {
            Rectangle().fill(LinearGradient.brand)
            Img("icon-dodam-face")
                .frame(width: 195.28 * k, height: 198.67 * k)
                .rotationEffect(.degrees(-28.82))
                .offset(x: -18.95 * k + peek.width, y: -9.78 * k + peek.height)
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 30 * k))
    }
}

// MARK: - 스플래시 + 로그인 (3986:13061 sequence → 3986:13010)

struct SplashScreen: View {
    let skip: Bool
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m

    @State private var sideX: CGFloat = -393
    @State private var side = 0.0
    @State private var smile = 0.0
    @State private var front = 0.0
    @State private var orange = 0.0
    @State private var shrunk = false
    @State private var orangeGone = false
    @State private var icon = false
    @State private var peeked = false
    @State private var logo = false
    @State private var copy = false
    @State private var done = false
    @State private var bgGone = false
    @State private var glow = false
    @State private var login = false

    var body: some View {
        Screen {
            stage
                .frame(width: 393, height: 852, alignment: .topLeading)
                .offset(y: m.st - 54)
                .contentShape(Rectangle())
                .onTapGesture { finish() }

            VStack(spacing: 12) {
                loginButton("카카오로 로그인", img: "kakao", imgSize: 39.4, bg: Color(hex: 0xfbe300), fg: .dark50)
                loginButton("네이버로 로그인", img: "naver", imgSize: 37.26, bg: Color(hex: 0x00c73c), fg: .white)
            }
            .padding(.horizontal, 16)
            .opacity(login ? 1 : 0)
            .offset(y: login ? 0 : 20)
            .allowsHitTesting(login)
            .pinBottom(m.sb + 20)
        }
        .task {
            if skip { return finish(animated: false) }
            await intro()
        }
    }

    private var stage: some View {
        AbsoluteLayout {
            LinearGradient.v([.white, .orange5]).opacity(bgGone ? 0 : 1)
            if !done {
                Img("splash-side").frame(width: 393, height: 852).offset(x: sideX).opacity(side)
                Img("splash-smile").frame(width: 393, height: 852).opacity(smile)
                Img("splash-front").frame(width: 393, height: 852).opacity(front)
                if !orangeGone {
                    RoundedRectangle(cornerRadius: shrunk ? 30 : 0)
                        .fill(LinearGradient.brand)
                        .frame(width: shrunk ? 120 : 393, height: shrunk ? 120 : 852)
                        .offset(x: shrunk ? 136 : 0, y: shrunk ? 366 : 0)
                        .opacity(orange)
                }
            }
            Img("glow-top").frame(width: 593, height: 593).offset(x: -100, y: -363).opacity(glow ? 1 : 0)

            // brand block
            ZStack(alignment: .topLeading) {
                AppIcon(size: 120, peek: peeked || done ? .zero : CGSize(width: 60, height: 70))
                    .opacity(icon || done ? 1 : 0)
                    .offset(x: 136)
                Img("logo-dodam").frame(width: 151, height: 76.48)
                    .opacity(logo || done ? 1 : 0)
                    .offset(x: 121, y: 156 + (logo || done ? 0 : 12))
                (Text("당신의 경험을").font(.pd(24, .bold)) + Text(" 배우고,\n") + Text("가치를").font(.pd(24, .bold)) + Text(" 세상에 전해요."))
                    .pd(24, lh: 1.4)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.dark50)
                    .frame(width: 261)
                    .opacity(copy || done ? 1 : 0)
                    .offset(x: 66, y: 269 + (copy || done ? 0 : 12))
            }
            .frame(width: 393, height: 400, alignment: .topLeading)
            .offset(y: 366 + (done ? -132 : 0))
        }
        .clipped()
    }

    private func loginButton(_ title: String, img: String, imgSize: CGFloat, bg: Color, fg: Color) -> some View {
        Button { router.go(.permissions) } label: {
            ZStack(alignment: .leading) {
                Text(title).pd(28, .semibold, lh: 1).foregroundStyle(fg).frame(maxWidth: .infinity)
                Img(img).frame(width: imgSize, height: imgSize).clipShape(Circle()).padding(.leading, 17)
            }
            .frame(height: 68)
            .background(RoundedRectangle(cornerRadius: 16).fill(bg))
        }
        .buttonStyle(.dim)
    }

    private func intro() async {
        guard await wait(0.2) else { return }
        side = 1
        withAnimation(.timingCurve(0.3, 0.7, 0.4, 1, duration: 1.3)) { sideX = 0 }
        guard await wait(1.3) else { return }
        withAnimation(.linear(duration: 0.2)) { side = 0; smile = 1 }
        guard await wait(0.8) else { return }
        withAnimation(.linear(duration: 0.2)) { smile = 0; front = 1 }
        guard await wait(0.6) else { return }
        withAnimation(.linear(duration: 0.3)) { orange = 1 }
        guard await wait(0.3) else { return }
        withAnimation(.linear(duration: 0.1)) { front = 0 }
        guard await wait(0.1) else { return }
        withAnimation(.timingCurve(0.6, 0, 0.3, 1, duration: 0.5)) { shrunk = true }
        guard await wait(0.54) else { return }
        icon = true
        orangeGone = true
        withAnimation(.timingCurve(0.3, 1.4, 0.5, 1, duration: 0.5)) { peeked = true }
        guard await wait(0.35) else { return }
        withAnimation(.easeOut(duration: 0.45)) { logo = true }
        guard await wait(0.15) else { return }
        withAnimation(.easeOut(duration: 0.45)) { copy = true }
        guard await wait(0.85) else { return }
        finish()
    }

    private func finish(animated: Bool = true) {
        guard !done else { return }
        if !animated {
            done = true; bgGone = true; glow = true; login = true
            return
        }
        withAnimation(.timingCurve(0.3, 0.7, 0.3, 1, duration: 0.7)) { done = true }
        withAnimation(.easeInOut(duration: 0.6)) { bgGone = true }
        withAnimation(.easeInOut(duration: 0.6).delay(0.2)) { glow = true }
        withAnimation(.easeInOut(duration: 0.5).delay(0.35)) { login = true }
    }
}

// MARK: - 앱 접근 권한 안내 (3948:12330 ~ 3948:13035)

@MainActor
private final class BluetoothPermission: NSObject, ObservableObject, CBCentralManagerDelegate {
    @Published private(set) var authorization = CBManager.authorization
    @Published private(set) var confirmed = false
    private var requestedByUser = false
    @Published var showSettings = false
    @Published var showRestricted = false
    private var central: CBCentralManager?

    func resetConfirmation() {
        requestedByUser = false
        confirmed = false
        refresh()
    }

    func refresh() {
        authorization = CBManager.authorization
        confirmed = requestedByUser && authorization == .allowedAlways
        if authorization == .denied || authorization == .restricted { requestedByUser = false }
    }

    func request() {
        if confirmed {
            requestedByUser = false
            confirmed = false
            return
        }
        requestedByUser = true
        refresh()
        switch authorization {
        case .notDetermined:
            if central == nil {
                central = CBCentralManager(delegate: self, queue: .main, options: [CBCentralManagerOptionShowPowerAlertKey: false])
            }
        case .denied: showSettings = true
        case .restricted: showRestricted = true
        case .allowedAlways: break
        @unknown default: break
        }
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) { refresh() }
}

struct PermissionsScreen: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var state: AppState
    @Environment(\.metrics) private var m
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @StateObject private var bluetoothPermission = BluetoothPermission()

    private let perms: [(key: String, label: Text)] = [
        ("device", Text("[필수]").foregroundColor(.orange50) + Text(" 기기정보")),
        ("camera", Text("[선택] 카메라 / 사진")),
        ("mic", Text("[선택] 마이크 / 음성인식")),
        ("bluetooth", Text("[선택] 블루투스 /\n근처 기기 권한 허용")),
    ]

    var body: some View {
        Screen(Color.silver5) {
            BackButton()
            BigTitle("앱 접근 권한 안내").at(16, m.y(150))
            VStack(alignment: .leading, spacing: 32) {
                ForEach(perms, id: \.key) { p in
                    HStack(alignment: .top, spacing: 20) {
                        let on = p.key == "bluetooth" ? bluetoothPermission.confirmed : state.permissions[p.key] == true
                        Button {
                            if p.key == "bluetooth" {
                                bluetoothPermission.request()
                            } else {
                                withAnimation(.easeOut(duration: 0.15)) { state.permissions[p.key] = !on }
                            }
                        } label: {
                            Check().frame(width: 56, height: 56).background(Circle().fill(on ? Color.orange50 : .dark20))
                        }
                        .buttonStyle(.press(0.92))
                        VStack(alignment: .leading, spacing: 8) {
                            p.label.pd(26, .medium, lh: 1.3, tracking: -0.52).foregroundStyle(Color.dark50).fixedSize()
                            Text("서비스 최적화 및 오류 확인").pd(24, lh: 1.3).foregroundStyle(Color.silver70).fixedSize()
                        }
                    }
                }
            }
            .frame(width: 330, alignment: .leading)
            .at(16, m.y(237))
            PrimaryButton("확인", disabled: state.permissions["device"] != true) {
                Task {
                    await Notices.requestPermission()
                    router.go(.devices)
                }
            }
        }
        .onAppear {
            state.permissions["bluetooth"] = false
            bluetoothPermission.resetConfirmation()
        }
        .onChange(of: bluetoothPermission.confirmed) { _, confirmed in
            state.permissions["bluetooth"] = confirmed
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { bluetoothPermission.refresh() }
        }
        .alert("블루투스 접근이 제한되어 있어요.", isPresented: $bluetoothPermission.showRestricted) {
            Button("확인", role: .cancel) {}
        } message: {
            Text("이 기기에서는 블루투스 접근이 제한되어 있어요.")
        }
        .alert("블루투스 접근이 꺼져 있어요.", isPresented: $bluetoothPermission.showSettings) {
            Button("설정 열기") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            Button("취소", role: .cancel) {}
        } message: {
            Text("주변 기기를 찾으려면 설정에서 블루투스 접근을 허용해 주세요.")
        }
    }
}

// MARK: - 어떤 기기를 연결할까요? (3948:13471 ~ 3948:13660)

struct DeviceCardImage: View {
    let key: String
    var robotX: CGFloat = 125
    var robotY: CGFloat = 37

    var body: some View {
        if key == "watch" {
            Img("watch").scaledToFill().frame(width: 126.82, height: 134.62).clipped().at(117, 47.5)
        } else {
            Img("robot").scaledToFill().frame(width: 106, height: 153).clipped().at(robotX, robotY)
        }
    }
}

private enum NearbyDeviceCategory {
    case laptop, phone, watch, earbuds, headphones, speaker, tablet, desktop, other

    var symbol: String {
        switch self {
        case .laptop: "laptopcomputer"
        case .phone: "iphone"
        case .watch: "applewatch"
        case .earbuds: "earbuds"
        case .headphones: "headphones"
        case .speaker: "hifispeaker"
        case .tablet: "ipad"
        case .desktop: "desktopcomputer"
        case .other: "antenna.radiowaves.left.and.right"
        }
    }

    var label: String {
        switch self {
        case .laptop: "노트북"
        case .phone: "스마트폰"
        case .watch: "스마트워치"
        case .earbuds: "블루투스 이어폰"
        case .headphones: "헤드폰"
        case .speaker: "스피커"
        case .tablet: "태블릿"
        case .desktop: "컴퓨터"
        case .other: "블루투스 기기"
        }
    }

    static func classify(name: String, source: String) -> Self {
        if source == "paired_watch_slot" { return .watch }
        let name = name.lowercased()
        // Advertised services and manufacturer identifiers rarely identify a device's form factor.
        // Recognizable product-family names are hints for presentation only.
        if name.contains("airpods max") { return .headphones }
        if name.contains("airpods") || name.contains("galaxy buds") || name.contains("pixel buds") { return .earbuds }
        if name.contains("macbook") || name.contains("thinkpad") { return .laptop }
        if name.contains("iphone") || name.contains("galaxy s2") || name.contains("pixel phone") { return .phone }
        if name.contains("apple watch") || name.contains("galaxy watch") { return .watch }
        if name.contains("ipad") || name.contains("galaxy tab") { return .tablet }
        if name.contains("imac") || name.contains("mac mini") || name.contains("mac studio") { return .desktop }
        if name.contains("headphones") { return .headphones }
        if name.contains("speaker") { return .speaker }
        return .other
    }
}

private struct NearbyPeripheral: Identifiable, Sendable {
    let id: String
    var name: String
    var services: [String]
    var rssi: Int
    var source: String = "bluetooth_le"

    var category: NearbyDeviceCategory { .classify(name: name, source: source) }
}

@MainActor
private final class DeviceDiscovery: NSObject, ObservableObject, CBCentralManagerDelegate, WCSessionDelegate {
    @Published private(set) var devices: [NearbyPeripheral] = []
    @Published private(set) var scanning = false
    @Published private(set) var authorization = CBManager.authorization
    @Published private(set) var message = "기기 탐색을 준비하고 있어요."
    private var central: CBCentralManager?
    private var timeout: Task<Void, Never>?
    private var visible = false
    private var onboardingConfirmed = false

    func start(confirmed: Bool) {
        visible = true
        onboardingConfirmed = confirmed
        guard confirmed, CBManager.authorization == .allowedAlways else {
            message = "블루투스 권한을 확인해 주세요."
            return
        }
        guard let description = Bundle.main.object(forInfoDictionaryKey: "NSBluetoothAlwaysUsageDescription") as? String,
              !description.isEmpty else {
            message = "블루투스 탐색 설정이 필요해요."
            return
        }
        if WCSession.isSupported() {
            let watch = WCSession.default
            watch.delegate = self
            watch.activate()
        }
        if let central {
            updateState(central)
        } else {
            central = CBCentralManager(delegate: self, queue: .main)
        }
    }

    func retry() {
        devices.removeAll()
        if let central, onboardingConfirmed { updateState(central) } else { start(confirmed: onboardingConfirmed) }
    }

    func stop() {
        visible = false
        timeout?.cancel()
        timeout = nil
        central?.stopScan()
        scanning = false
    }

    private func updateState(_ central: CBCentralManager) {
        guard visible, onboardingConfirmed else { return }
        timeout?.cancel()
        central.stopScan()
        scanning = false
        authorization = CBManager.authorization
        switch authorization {
        case .notDetermined:
            message = "블루투스 접근 허용을 기다리고 있어요."
            return
        case .denied:
            message = "설정에서 블루투스 접근을 허용해 주세요."
            return
        case .restricted:
            message = "이 기기에서는 블루투스 접근이 제한되어 있어요."
            return
        case .allowedAlways: break
        @unknown default:
            message = "블루투스 권한을 확인하고 있어요."
            return
        }
        switch central.state {
        case .poweredOn:
            message = "기기 탐색 중..."
            scanning = true
            central.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
            timeout = Task { [weak self] in
                guard await wait(15), let self, self.visible else { return }
                self.central?.stopScan()
                self.scanning = false
                self.message = self.devices.isEmpty ? "주변 기기를 찾지 못했어요." : ""
            }
        case .poweredOff: message = "블루투스를 켠 뒤 다시 탐색해 주세요."
        case .unauthorized: message = "설정에서 블루투스 접근을 허용해 주세요."
        case .unsupported: message = "이 기기는 블루투스 탐색을 지원하지 않아요."
        case .resetting: message = "블루투스를 다시 준비하고 있어요."
        case .unknown: message = "블루투스를 준비하고 있어요."
        @unknown default: message = "블루투스 상태를 확인하고 있어요."
        }
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        updateState(central)
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any], rssi RSSI: NSNumber) {
        guard visible, scanning else { return }
        let advertisedName = advertisementData[CBAdvertisementDataLocalNameKey] as? String
        let name = (advertisedName ?? peripheral.name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        let services = (advertisementData[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID] ?? []).map(\.uuidString)
        let device = NearbyPeripheral(id: peripheral.identifier.uuidString, name: name, services: services, rssi: RSSI.intValue)
        if let index = devices.firstIndex(where: { $0.id == device.id }) {
            devices[index] = device
        } else {
            withAnimation(.easeOut(duration: 0.3)) { devices.append(device) }
        }
    }

    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        let paired = error == nil && activationState == .activated && session.isPaired
        Task { @MainActor [weak self] in self?.updatePairedWatch(paired) }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {
        Task { @MainActor [weak self] in self?.updatePairedWatch(false) }
    }

    nonisolated func sessionDidDeactivate(_ session: WCSession) { session.activate() }

    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        guard session.activationState == .activated else { return }
        let paired = session.isPaired
        Task { @MainActor [weak self] in self?.updatePairedWatch(paired) }
    }

    private func updatePairedWatch(_ paired: Bool) {
        let id = "paired-watch-slot"
        if paired && visible {
            guard !devices.contains(where: { $0.id == id }) else { return }
            withAnimation(.easeOut(duration: 0.3)) {
                devices.append(NearbyPeripheral(id: id, name: "Apple Watch", services: [], rssi: 0, source: "paired_watch_slot"))
            }
        } else {
            devices.removeAll { $0.id == id }
        }
    }
}

private struct DiscoveryRadar: View {
    let scanning: Bool
    @State private var expanded = false

    var body: some View {
        ZStack {
            ForEach(0..<2, id: \.self) { index in
                Circle().fill(Color.orange50.opacity(0.10))
                    .frame(width: 180, height: 180)
                    .scaleEffect(expanded && scanning ? (index == 0 ? 1.5 : 2.0) : 0.9)
                    .opacity(expanded && scanning ? 0.2 : 0.7)
            }
            Circle().fill(Color.orange50).frame(width: 105, height: 105)
            Image(systemName: "dot.radiowaves.left.and.right")
                .font(.system(size: 40, weight: .medium)).foregroundStyle(.white)
        }
        .frame(width: 280, height: 280)
        .onAppear { withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) { expanded = true } }
        .accessibilityHidden(true)
    }
}

private struct AssociatedDevice: Codable, Sendable {
    let identifier: String
    let name: String
    let source: String
    let registeredAt: Date
    let connectionStatus: String
}

private enum AssociatedDeviceStore {
    nonisolated static func save(_ devices: [NearbyPeripheral]) throws {
        let base = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        let url = base.appendingPathComponent("associated-devices.json")
        var saved: [AssociatedDevice] = FileManager.default.fileExists(atPath: url.path)
            ? try JSONDecoder().decode([AssociatedDevice].self, from: Data(contentsOf: url)) : []
        for device in devices {
            saved.removeAll { $0.identifier == device.id && $0.source == device.source }
            saved.append(AssociatedDevice(identifier: device.id, name: device.name, source: device.source,
                                          registeredAt: Date(), connectionStatus: "not_connected"))
        }
        try JSONEncoder().encode(saved).write(to: url, options: .atomic)
    }
}

private struct DiscoveredDeviceCard: View {
    let device: NearbyPeripheral
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 20) {
                    Image(systemName: device.category.symbol)
                        .font(.system(size: 56)).foregroundStyle(Color.coolgray50)
                    Text(device.name).pd(26, .semibold, lh: 1.3)
                        .foregroundStyle(Color.dark50).multilineTextAlignment(.center)
                    Text(device.category.label).pd(20, .medium, lh: 1.3)
                        .foregroundStyle(Color.silver70)
                }
                .frame(maxWidth: .infinity).frame(height: 230)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 28)).foregroundStyle(selected ? Color.orange50 : Color.dark20).padding(20)
            }
            .background(RoundedRectangle(cornerRadius: 20).fill(selected ? Color.orange10 : .silver10))
            .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(selected ? Color.orange50 : .clear, lineWidth: 2))
        }
        .buttonStyle(.press)
        .accessibilityLabel("\(device.name), \(device.category.label)")
        .accessibilityValue(selected ? "선택됨" : "선택 안 됨")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct DevicesScreen: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var state: AppState
    @Environment(\.metrics) private var m
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @StateObject private var discovery = DeviceDiscovery()
    @State private var selectedIDs: Set<String> = []
    private var selectedDevices: [NearbyPeripheral] {
        discovery.devices.filter { selectedIDs.contains($0.id) }
    }

    var body: some View {
        Screen(Color.silver5) {
            BackButton()
            Button("건너뛰기") {
                discovery.stop()
                router.go(.intro)
            }
            .pd(22, .medium, lh: 1.3)
            .foregroundStyle(Color.silver70)
            .frame(width: 100, height: 56)
            .contentShape(Rectangle())
            .at(designWidth - 116, m.st + 16)
            VStack(alignment: .leading, spacing: 8) {
                BigTitle(discovery.scanning ? "주변 기기를\n찾고 있어요." : "연결할 기기를\n선택해 주세요.")
                if discovery.scanning {
                    Text("연결할 기기를 선택해 주세요.")
                        .pd(24, lh: 1.3, tracking: -0.48).foregroundStyle(Color.silver70)
                }
            }.at(16, m.y(150))

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    if discovery.devices.isEmpty && discovery.scanning {
                        DiscoveryRadar(scanning: true)
                    }
                    if !discovery.scanning && discovery.devices.isEmpty {
                        Text(discovery.message).pd(23, .medium, lh: 1.3)
                            .foregroundStyle(Color.silver70).multilineTextAlignment(.center)
                    }
                    if discovery.authorization == .denied {
                        Button("설정 열기") {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                        .pd(23, .semibold, lh: 1.3).foregroundStyle(Color.orange50).padding(12)
                    }
                    if !discovery.scanning && state.permissions["bluetooth"] == true {
                        Button("다시 탐색하기") {
                            selectedIDs.removeAll()
                            discovery.retry()
                        }
                        .pd(23, .semibold, lh: 1.3).foregroundStyle(Color.orange50).padding(12)
                    }
                    ForEach(discovery.devices) { device in
                        DiscoveredDeviceCard(device: device, selected: selectedIDs.contains(device.id)) {
                            if selectedIDs.contains(device.id) { selectedIDs.remove(device.id) }
                            else { selectedIDs.insert(device.id) }
                        }
                        .transition(.opacity.combined(with: .offset(y: 12)))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 16).padding(.top, 24).padding(.bottom, 32)
            }
            .frame(width: designWidth, height: max(80, m.height - m.y(340) - m.sb - 110))
            .background(UnevenRoundedRectangle(topLeadingRadius: 20, topTrailingRadius: 20).fill(.white))
            .at(0, m.y(340))
            PrimaryButton("기기 등록하기", disabled: selectedDevices.isEmpty) {
                let devices = selectedDevices
                guard !devices.isEmpty else { return }
                discovery.stop()
                DeviceRegistrationSelection.devices = devices
                router.go(.registering, anim: .fade)
            }
        }
        .onAppear { discovery.start(confirmed: state.permissions["bluetooth"] == true) }
        .onDisappear { discovery.stop() }
        .onChange(of: router.current) { _, route in if route != .devices { discovery.stop() } }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { discovery.stop() }
            else if phase == .active && router.current == .devices {
                discovery.start(confirmed: state.permissions["bluetooth"] == true)
            }
        }
    }
}

// MARK: - 등록하는 중 (3948:13082)

@MainActor
private enum DeviceRegistrationSelection {
    static var devices: [NearbyPeripheral] = []
}

struct RegisteringScreen: View {
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m
    @State private var index = 0
    @State private var attempt = 0
    @State private var failed = false
    @State private var pulse = false
    @State private var completed = false
    @State private var visibleSince: ContinuousClock.Instant?

    private var devices: [NearbyPeripheral] { DeviceRegistrationSelection.devices }

    var body: some View {
        Screen(Color.black) {
            VStack(spacing: 28) {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.28), lineWidth: 2)
                        .frame(width: 190, height: 190)
                        .scaleEffect(pulse ? 1.12 : 0.9)
                        .opacity(pulse ? 0.35 : 0.85)
                    if devices.indices.contains(index) {
                        Image(systemName: devices[index].category.symbol)
                            .font(.system(size: 78, weight: .medium))
                            .foregroundStyle(.white)
                    }
                }
                .frame(width: 220, height: 220)
                if devices.indices.contains(index) {
                    Text(devices[index].name)
                        .pd(28, .semibold, lh: 1.3)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                }
                Text(failed ? "기기를 등록하지 못했어요." : "기기를 등록하고 있어요.")
                    .pd(28, .semibold, lh: 1.3)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                if failed {
                    Button("다시 시도") {
                        failed = false
                        attempt += 1
                    }
                    .pd(24, .semibold, lh: 1.3)
                    .foregroundStyle(.white)
                    .padding(14)
                } else {
                    Text("잠시만 기다려 주세요.")
                        .pd(22, .medium, lh: 1.3)
                        .foregroundStyle(.white.opacity(0.75))
                }
            }
            .frame(width: designWidth - 32)
            .centerX(m.y(210))
        }
        .onAppear {
            if visibleSince == nil { visibleSince = ContinuousClock.now }
            withAnimation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true)) { pulse = true }
        }
        .task(id: attempt) { await registerDevices() }
    }

    @MainActor
    private func registerDevices() async {
        guard !completed, !devices.isEmpty else {
            if devices.isEmpty { failed = true }
            return
        }
        let start = visibleSince ?? ContinuousClock.now
        for (position, device) in devices.enumerated() {
            guard !Task.isCancelled else { return }
            index = position
            do {
                try await Task.detached(priority: .userInitiated) {
                    try AssociatedDeviceStore.save([device])
                }.value
            } catch {
                failed = true
                return
            }
        }
        do {
            try await ContinuousClock().sleep(until: start.advanced(by: .seconds(4)))
        } catch { return }
        guard !Task.isCancelled, router.current == .registering else { return }
        completed = true
        DeviceRegistrationSelection.devices = []
        router.go(.registered, anim: .fade, replace: true)
    }
}

// MARK: - 기기 등록이 완료되었습니다! (3948:13102)

struct RegisteredScreen: View {
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m

    var body: some View {
        Screen(Color.coolgray5) {
            BackButton()
            MotionView("check", width: 225).centerX(m.y(138))
            Text("기기 등록이\n완료되었습니다!").gradHeadline().centerX(m.y(578))
            PrimaryButton("도담 만나기", bold: true) { router.go(.intro) }
        }
    }
}

// MARK: - 도담 소개 대화 (3948:13120 → 3948:13383)

private struct Line {
    var say: String?
    var listen = false
    var last = false
}

private let SCRIPT: [Line] = [
    Line(say: "안녕하세요, 스승님.\n제자 도담이에요!"),
    Line(say: "오늘부터 스승님의\n지혜를 많이\n배우고 싶어요."),
    Line(say: "스승님은 어떤 일에\n자부심이 있으세요?"),
    Line(listen: true),
    Line(say: "우와, 정말요?"),
    Line(say: "다음에 보고\n잘 배울게요!"),
    Line(say: "그럼,\n시작해 볼까요?", last: true),
]


private enum IntroVoiceSettings {
    static let visualizationSensitivity: Float = 8
    static let recognitionGraceSeconds: UInt64 = 1_000_000_000
    static let minimumReadingSeconds: Double = 6
    static let secondsPerCharacter: Double = 0.18
}

private struct PrideRecording: Codable, Identifiable {
    let id: UUID
    let recordedAt: Date
    let duration: TimeInterval
    let audioPath: String
    let category: String
    var transcript: String?
}

/// Local format is independent of the screen so it can be moved into a shared service later.
private enum PrideRecordingStore {
    static func directory() throws -> URL {
        let base = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                               appropriateFor: nil, create: true)
        let folder = base.appendingPathComponent("PrideRecordings", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    static func save(_ recording: PrideRecording) throws {
        let data = try JSONEncoder().encode(recording)
        try data.write(to: directory().appendingPathComponent("\(recording.id.uuidString).json"), options: .atomic)
    }

}

@MainActor
private final class IntroConversation: ObservableObject {
    @Published var step = -1
    @Published var line = "스승님의 이야기를\n들려주세요."
    @Published var hint = "눌러서 대화 시작하기"
    @Published var level: CGFloat = 0
    @Published var recording = false
    @Published var confirmingExit = false
    @Published var requestingPermission = false
    @Published private(set) var stopping = false
    @Published var consent = false
    @Published var message: String?
    @Published var canRetry = false

    var onWelcome: (() -> Void)?
    private var skippedAnswer = false
    private var didSkipIntro = false
    private var dialogueTask: Task<Void, Never>?
    private var engine: AVAudioEngine?
    private var audioFile: AVAudioFile?
    private var audioURL: URL?
    private var recordingID: UUID?
    private var startedAt: Date?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var transcript: String?
    private var finishTask: Task<Void, Never>?
    private var generation = UUID()
    private var tapInstalled = false

    func start() {
        guard step == -1 else { return }
        show(0)
    }

    private func show(_ index: Int) {
        guard SCRIPT.indices.contains(index) else { return }
        dialogueTask?.cancel()
        step = index
        let item = SCRIPT[index]
        if item.listen {
            hint = "눌러서 녹음 시작하기."
            return
        }
        guard let originalText = item.say else { return }
        let text = skippedAnswer && index == 4 ? "괜찮아요, 스승님!\n앞으로 천천히 알아갈게요." : originalText
        line = text
        hint = "도담이가 말하고 있어요."
        let characters = text.filter { !$0.isWhitespace }.count
        let duration = max(IntroVoiceSettings.minimumReadingSeconds,
                           Double(characters) * IntroVoiceSettings.secondsPerCharacter)
        dialogueTask = Task { [weak self] in
            guard await wait(duration), let self, self.step == index else { return }
            self.dialogueTask = nil
            if item.last {
                self.onWelcome?()
            } else {
                let next = self.skippedAnswer && index == 4 ? index + 2 : index + 1
                withAnimation(.easeOut(duration: 0.3)) { self.show(next) }
            }
        }
    }

    func requestRecording() {
        guard step >= 0, SCRIPT[step].listen, !recording, !stopping,
              !requestingPermission, !canRetry else { return }
        consent = true
    }

    func consentToRecord() {
        consent = false
        guard !recording, !stopping, !requestingPermission else { return }
        requestingPermission = true
        let token = UUID()
        generation = token
        Task {
            let granted = await withCheckedContinuation { continuation in
                AVAudioApplication.requestRecordPermission { continuation.resume(returning: $0) }
            }
            guard generation == token else { return }
            guard granted else {
                requestingPermission = false
                message = "마이크 접근이 허용되지 않았어요. 설정에서 허용하거나 녹음 없이 계속할 수 있어요."
                canRetry = true
                return
            }
            var recognitionAllowed = false
            if let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "ko-KR")),
               recognizer.isAvailable, recognizer.supportsOnDeviceRecognition {
                let status = await withCheckedContinuation { continuation in
                    SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
                }
                guard generation == token else { return }
                recognitionAllowed = status == .authorized
            }
            requestingPermission = false
            beginRecording(recognitionAllowed: recognitionAllowed)
        }
    }

    private func beginRecording(recognitionAllowed: Bool) {
        guard !recording, !stopping else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement)
            try session.setActive(true)
            let engine = AVAudioEngine()
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else {
                throw NSError(domain: "IntroRecording", code: 1)
            }
            let id = UUID()
            let url = try PrideRecordingStore.directory().appendingPathComponent("\(id.uuidString).caf")
            let file = try AVAudioFile(forWriting: url, settings: format.settings)
            self.engine = engine
            audioFile = file
            audioURL = url
            recordingID = id
            transcript = nil
            if recognitionAllowed, let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "ko-KR")) {
                let request = SFSpeechAudioBufferRecognitionRequest()
                request.requiresOnDeviceRecognition = true
                request.shouldReportPartialResults = true
                recognitionRequest = request
                let token = generation
                recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, _ in
                    guard let text = result?.bestTranscription.formattedString else { return }
                    Task { @MainActor [weak self] in
                        guard self?.generation == token else { return }
                        self?.transcript = text.isEmpty ? nil : text
                    }
                }
            }
            let token = generation
            let request = recognitionRequest
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
                do {
                    try file.write(from: buffer)
                } catch {
                    Task { @MainActor [weak self] in self?.recordingFailed(token: token) }
                    return
                }
                request?.append(buffer)
                guard let samples = buffer.floatChannelData?[0], buffer.frameLength > 0 else { return }
                var sum: Float = 0
                for i in 0..<Int(buffer.frameLength) { sum += samples[i] * samples[i] }
                let rms = sqrt(sum / Float(buffer.frameLength))
                Task { @MainActor [weak self] in self?.receiveLevel(rms, token: token) }
            }
            tapInstalled = true
            engine.prepare()
            try engine.start()
            startedAt = Date()
            recording = true
            canRetry = false
            hint = "눌러서 녹음 종료하기."
        } catch {
            discardRecording()
            message = "녹음을 시작할 수 없어요. 마이크를 확인하고 다시 시도해 주세요."
            canRetry = true
        }
    }

    private func receiveLevel(_ rms: Float, token: UUID) {
        guard generation == token, recording else { return }
        let target = CGFloat(min(1, rms * IntroVoiceSettings.visualizationSensitivity))
        level = level * 0.8 + target * 0.2
    }

    private func recordingFailed(token: UUID) {
        guard generation == token, recording else { return }
        discardRecording()
        message = "녹음 중 문제가 생겼어요. 다시 시도해 주세요."
        canRetry = true
    }

    func finishRecording() {
        guard recording, !stopping, let id = recordingID, let url = audioURL,
              let start = startedAt else { return }
        stopping = true
        line = ""
        recording = false
        let duration = Date().timeIntervalSince(start)
        stopInput()
        recognitionRequest?.endAudio()
        hint = "말씀을 저장하고 있어요."
        finishTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: IntroVoiceSettings.recognitionGraceSeconds)
            guard !Task.isCancelled, let self else { return }
            self.recognitionTask?.cancel()
            self.recognitionTask = nil
            self.recognitionRequest = nil
            self.audioFile = nil
            let item = PrideRecording(id: id, recordedAt: start, duration: duration,
                                      audioPath: "PrideRecordings/\(url.lastPathComponent)",
                                      category: "onboarding_pride_response", transcript: self.transcript)
            do {
                guard FileManager.default.fileExists(atPath: url.path),
                      (try FileManager.default.attributesOfItem(atPath: url.path)[.size] as? NSNumber)?.intValue ?? 0 > 0 else {
                    throw NSError(domain: "IntroRecording", code: 2)
                }
                try PrideRecordingStore.save(item)
                self.audioURL = nil
                self.recordingID = nil
                self.stopping = false
                self.generation = UUID()
                withAnimation(.easeOut(duration: 0.3)) { self.show(self.step + 1) }
            } catch {
                self.discardRecording()
                self.message = "녹음을 저장하지 못했어요. 다시 녹음해 주세요."
                self.canRetry = true
            }
        }
    }

    private func stopInput() {
        if tapInstalled { engine?.inputNode.removeTap(onBus: 0); tapInstalled = false }
        engine?.stop()
        engine = nil
        recording = false
        level = 0
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func discardRecording() {
        generation = UUID()
        requestingPermission = false
        finishTask?.cancel()
        finishTask = nil
        stopInput()
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionRequest = nil
        recognitionTask = nil
        audioFile = nil
        if let url = audioURL { try? FileManager.default.removeItem(at: url) }
        audioURL = nil
        recordingID = nil
        stopping = false
    }

    func retry() {
        message = nil
        canRetry = false
        if step > 0, SCRIPT[step].listen {
            line = SCRIPT[step - 1].say ?? ""
            hint = "눌러서 녹음 시작하기."
        }
        else if step >= 0 { show(step) }
    }

    func continueWithoutRecording() {
        guard step >= 0, SCRIPT[step].listen, !recording, !stopping, !requestingPermission else { return }
        message = nil
        canRetry = false
        consent = false
        skippedAnswer = true
        withAnimation(.easeOut(duration: 0.3)) { show(step + 1) }
    }

    func interrupt() {
        let wasActive = recording || stopping || requestingPermission || dialogueTask != nil
        dialogueTask?.cancel()
        dialogueTask = nil
        discardRecording()
        if wasActive {
            hint = "대화가 잠시 중단되었어요."
            message = "대화가 중단되었어요. 다시 시도해 주세요."
            canRetry = true
        }
    }

    func skipIntro() {
        guard !didSkipIntro else { return }
        didSkipIntro = true
        cleanup()
        onWelcome?()
    }

    func cleanup() {
        dialogueTask?.cancel()
        dialogueTask = nil
        discardRecording()
    }
}

struct IntroScreen: View {
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var conversation = IntroConversation()

    var body: some View {
        let listening = conversation.step >= 0 && SCRIPT[conversation.step].listen
        Screen(Color.coolgray5) {
            if conversation.recording {
                Img("voice-glow").frame(width: 693, height: 693).at(-151, m.y(504)).transition(.opacity).allowsHitTesting(false)
            }
            BackButton {
                if conversation.recording {
                    conversation.confirmingExit = true
                } else if !conversation.stopping {
                    router.back()
                }
            }
            Button("건너뛰기") { conversation.skipIntro() }
                .pd(22, .medium, lh: 1.3)
                .foregroundStyle(Color.silver70)
                .frame(width: 100, height: 56)
                .contentShape(Rectangle())
                .at(designWidth - 116, m.st + 16)
            if conversation.step >= 0 {
                HStack(spacing: 10) {
                    Circle().fill(Color.orange50).frame(width: 14, height: 14)
                    Text("기록 중").pd(24, .medium, lh: 1).foregroundStyle(Color.coolgray50)
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 18)
                .background(RoundedRectangle(cornerRadius: 20).fill(.white))
                .fixedSize()
                .centerX(m.st + 72)
            }
            MotionView("idle", width: 185).at(103, m.y(218))
            if conversation.recording {
                MotionView("wave", width: 118)
                    .scaleEffect(0.9 + conversation.level * 0.3)
                    .animation(.easeOut(duration: 0.15), value: conversation.level)
                    .centerX(m.y(484))
                    .accessibilityLabel("음성 입력 크기")
            } else if !conversation.stopping {
                Text(conversation.line).gradHeadline().rise(on: conversation.line).centerX(m.y(469))
            }
            Text(conversation.hint).pd(24, .medium, lh: 1)
                .foregroundStyle(conversation.step < 0 ? Color.silver70 : .silver60)
                .fixedSize().centerX(m.y(654))
            if conversation.step < 0 {
                RoundButton(stop: false) { conversation.start() }
            }
            if !listening && conversation.canRetry {
                Button("다시 시도") { conversation.retry() }
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.dark50)
                    .centerX(m.y(700))
            }
            if conversation.step >= 0 {
                Button {
                    if conversation.recording {
                        conversation.finishRecording()
                    } else {
                        conversation.requestRecording()
                    }
                } label: {
                    RoundedRectangle(cornerRadius: conversation.recording ? 14 : 30)
                        .fill(Color.orange50)
                        .frame(width: conversation.recording ? 52 : 80, height: conversation.recording ? 52 : 80)
                        .animation(.easeInOut(duration: 0.25), value: conversation.recording)
                        .frame(width: 100, height: 100)
                        .background(Circle().fill(.white).shadow(color: .black.opacity(0.1), radius: 10))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .disabled(!listening || conversation.stopping || conversation.requestingPermission || conversation.canRetry)
                .accessibilityLabel(conversation.recording ? "녹음 종료" : "녹음 시작")
                .frame(width: designWidth)
                .pinBottom(m.sb + 20)
            }
            if listening && conversation.canRetry {
                VStack(spacing: 12) {
                    Button("다시 시도") { conversation.retry() }
                }
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.dark50)
                .centerX(m.y(700))
            }
        }
        .onAppear { conversation.onWelcome = { router.go(.welcome, anim: .fade) } }
        .onDisappear { conversation.cleanup() }
        .onChange(of: router.current) { _, route in
            if route != .intro { conversation.cleanup() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { conversation.interrupt() }
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { notification in
            if let raw = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
               raw == AVAudioSession.InterruptionType.began.rawValue { conversation.interrupt() }
        }
        .alert("녹음을 취소하고 돌아갈까요?", isPresented: $conversation.confirmingExit) {
            Button("계속 녹음", role: .cancel) {}
            Button("녹음 취소", role: .destructive) {
                conversation.discardRecording()
                router.back()
            }
        } message: {
            Text("돌아가면 지금까지 녹음한 내용이 저장되지 않아요.")
        }
        .alert("목소리를 녹음할까요?", isPresented: $conversation.consent) {
            Button("녹음에 동의하고 시작") { conversation.consentToRecord() }
            Button("녹음 없이 계속하기", role: .cancel) { conversation.continueWithoutRecording() }
        } message: {
            Text("스승님의 목소리를 녹음해 이 기기에 저장해요. 가능하면 기기에서 말씀을 글로 바꿔 함께 저장해요.")
        }
        .alert("안내", isPresented: Binding(get: { conversation.message != nil }, set: { if !$0 { conversation.message = nil } })) {
            if conversation.canRetry { Button("다시 시도") { conversation.retry() } }
            if listening { Button("녹음 없이 계속하기") { conversation.continueWithoutRecording() } }
            Button("확인", role: .cancel) { conversation.message = nil }
        } message: { Text(conversation.message ?? "") }
    }
}

// MARK: - 스승님, 반갑습니다! (3948:13406)

struct WelcomeScreen: View {
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m

    var body: some View {
        Screen {
            Text("스승님, 반갑습니다!").gradHeadline().centerX(m.y(218))
            Img("char-hello").frame(width: 225, height: 280).bob().at(84, m.y(316))
            PrimaryButton("시작하기", bold: true) { router.reset(.home) }
        }
    }
}
