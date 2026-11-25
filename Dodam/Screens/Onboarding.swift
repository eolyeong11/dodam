import SwiftUI
import AVFoundation
import Speech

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

struct PermissionsScreen: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var state: AppState
    @Environment(\.metrics) private var m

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
                        let on = state.permissions[p.key] == true
                        Button {
                            withAnimation(.easeOut(duration: 0.15)) { state.permissions[p.key] = !on }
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

struct DevicesScreen: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var state: AppState
    @Environment(\.metrics) private var m
    @State private var open = false

    var body: some View {
        Screen(Color.silver5) {
            BackButton()
            VStack(alignment: .leading, spacing: 8) {
                BigTitle("어떤 기기를\n연결할까요?")
                Text("연동시킬 기기를 가까이 가져오세요").pd(24, lh: 1.3, tracking: -0.48).foregroundStyle(Color.silver70).fixedSize()
            }
            .at(16, m.y(150))

            sheet
                .offset(y: m.st + (open ? 35 : 259))

            PrimaryButton("기기 등록 하기", disabled: state.devices.isEmpty) {
                router.go(.registering, anim: .fade)
            }
        }
    }

    private var sheet: some View {
        ZStack(alignment: .top) {
            UnevenRoundedRectangle(topLeadingRadius: 20, topTrailingRadius: 20)
                .fill(.white)
                .shadow(color: .black.opacity(0.1), radius: 10, y: -5)
            Rectangle().fill(Color.dark10).frame(width: 71, height: 4).padding(.top, 15)
                .frame(width: 151, height: 46, alignment: .top)
                .contentShape(Rectangle())
                .onTapGesture { setOpen(!open) }
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    ForEach(DEVICE_ORDER, id: \.self) { key in deviceCard(key) }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, m.sb + 110)
            }
            .padding(.top, 43)
        }
        .frame(width: designWidth, height: m.height - m.st - 35)
        .simultaneousGesture(
            DragGesture(minimumDistance: 20).onEnded { g in
                if g.translation.height < -30 { setOpen(true) } else if g.translation.height > 30 { setOpen(false) }
            }
        )
    }

    private func setOpen(_ v: Bool) {
        withAnimation(.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.35)) { open = v }
    }

    private func deviceCard(_ key: String) -> some View {
        let on = state.devices.contains(key)
        return Button {
            withAnimation(.easeOut(duration: 0.15)) {
                if let i = state.devices.firstIndex(of: key) { state.devices.remove(at: i) } else { state.devices.append(key) }
            }
        } label: {
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 20).fill(on ? Color.orange10 : .silver10)
                RoundedRectangle(cornerRadius: 20).strokeBorder(on ? Color.orange50 : .clear, lineWidth: 2)
                DeviceCardImage(key: key)
                Text(DEVICES[key]!.name).pd(28, .semibold, lh: 1.3, tracking: -0.56).foregroundStyle(Color.dark50)
                    .frame(width: 361).position(x: 180.5, y: 217)
            }
            .frame(width: 361, height: 283)
        }
        .buttonStyle(.press)
    }
}

// MARK: - 등록하는 중 (3948:13082)

struct RegisteringScreen: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var state: AppState
    @Environment(\.metrics) private var m
    @State private var shown = false

    var body: some View {
        let list = state.devices.isEmpty ? DEVICE_ORDER : DEVICE_ORDER.filter { state.devices.contains($0) }
        let both = list.count > 1
        Screen(Color.silver90) {
            Img("device-glow").frame(width: 693, height: 693).at(-150, m.y(137))
            VStack(spacing: 14) {
                ForEach(list, id: \.self) { k in
                    Text(DEVICES[k]!.name).pd(30, .bold, lh: 1).foregroundStyle(.white)
                }
                Text("등록하는 중").pd(24, .medium, lh: 1).foregroundStyle(Color.silver60).blink()
            }
            .frame(width: 283)
            .at(55, m.y(185))
            if list.contains("watch") {
                Img("watch").scaledToFill().frame(width: 216, height: 229.3).clipped()
                    .opacity(shown ? 1 : 0)
                    .at(both ? 36.3 : 88.5, m.y(368))
            }
            if list.contains("robot") {
                Img("robot").scaledToFill().frame(width: 165.1, height: 237.8).clipped()
                    .opacity(shown ? 1 : 0)
                    .animation(.easeOut(duration: 0.6).delay(0.15), value: shown)
                    .at(both ? 191.6 : 114, m.y(364))
            }
        }
        .task {
            withAnimation(.easeOut(duration: 0.6)) { shown = true }
            guard await wait(2.6) else { return }
            router.go(.registered, anim: .fade, replace: true)
        }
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
    Line(say: "오늘부터 스승님의\n지혜를 많이 배우고 싶어요."),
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

    static func deleteAll() throws {
        let folder = try directory()
        for url in try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil) {
            try FileManager.default.removeItem(at: url)
        }
    }

    static func hasRecordings() -> Bool {
        guard let folder = try? directory(),
              let urls = try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil) else { return false }
        return urls.contains { $0.pathExtension == "json" }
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
    @Published var hasSaved = PrideRecordingStore.hasRecordings()

    var onWelcome: (() -> Void)?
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
        guard let text = item.say else { return }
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
                withAnimation(.easeOut(duration: 0.3)) { self.show(index + 1) }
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
                self.hasSaved = true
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
        if step >= 0, SCRIPT[step].listen { hint = "눌러서 녹음 시작하기." }
        else if step >= 0 { show(step) }
    }

    func continueWithoutRecording() {
        discardRecording()
        message = nil
        canRetry = false
        guard step >= 0, SCRIPT[step].listen else { return }
        withAnimation(.easeOut(duration: 0.3)) { show(step + 1) }
    }

    func deleteSaved() {
        do {
            try PrideRecordingStore.deleteAll()
            hasSaved = false
            message = "저장된 녹음을 삭제했어요."
        } catch {
            message = "녹음을 삭제하지 못했어요. 다시 시도해 주세요."
        }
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
    @State private var confirmDelete = false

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
            } else {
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
                    Button("녹음 없이 계속하기") { conversation.continueWithoutRecording() }
                }
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.dark50)
                .centerX(m.y(700))
            }
            if conversation.hasSaved && conversation.step < 0 {
                Button("저장된 녹음 삭제") { confirmDelete = true }
                    .font(.system(size: 17))
                    .foregroundStyle(Color.dark50)
                    .centerX(m.y(790))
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
            Text("스승님의 목소리를 녹음해 이 기기에 저장해요. 가능하면 기기에서 말씀을 글로 바꿔 함께 저장하며, 녹음은 삭제할 수 있어요.")
        }
        .alert("안내", isPresented: Binding(get: { conversation.message != nil }, set: { if !$0 { conversation.message = nil } })) {
            if conversation.canRetry { Button("다시 시도") { conversation.retry() } }
            if listening { Button("녹음 없이 계속하기") { conversation.continueWithoutRecording() } }
            Button("확인", role: .cancel) { conversation.message = nil }
        } message: { Text(conversation.message ?? "") }
        .alert("저장된 녹음을 삭제할까요?", isPresented: $confirmDelete) {
            Button("삭제", role: .destructive) { conversation.deleteSaved() }
            Button("취소", role: .cancel) {}
        } message: { Text("저장된 온보딩 녹음과 관련 기록이 모두 삭제돼요.") }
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
