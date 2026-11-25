import SwiftUI
import AVFoundation

private struct HomeConversationMetadata: Codable {
    let id: UUID
    let startedAt: Date
    var endedAt: Date?
    var duration: TimeInterval?
    var audioPath: String?
    var texts: [String] = []
    var mediaPaths: [String] = []
}

@MainActor
private final class HomeConversationRecorder: NSObject, ObservableObject, AVAudioRecorderDelegate {
    @Published var level: CGFloat = 0
    @Published var errorMessage: String?
    @Published private(set) var isRecording = false
    private var recorder: AVAudioRecorder?
    private var meterTask: Task<Void, Never>?
    private var session: HomeConversationMetadata?
    private var folder: URL?
    private var requesting = false
    private var generation = UUID()

    func start() {
        guard !requesting, session == nil else { return }
        requesting = true
        let token = UUID()
        generation = token
        Task {
            let allowed = await withCheckedContinuation { continuation in
                AVAudioApplication.requestRecordPermission { continuation.resume(returning: $0) }
            }
            guard generation == token else { return }
            requesting = false
            guard allowed else {
                errorMessage = "마이크 사용이 허용되지 않았어요. 설정에서 허용해 주세요."
                return
            }
            do {
                let id = UUID()
                let root = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                       appropriateFor: nil, create: true)
                let directory = root.appendingPathComponent("Conversations", isDirectory: true)
                    .appendingPathComponent(id.uuidString, isDirectory: true)
                try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
                folder = directory
                let audioSession = AVAudioSession.sharedInstance()
                try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
                try audioSession.setActive(true)
                let url = directory.appendingPathComponent("conversation.m4a")
                let recorder = try AVAudioRecorder(url: url, settings: [
                    AVFormatIDKey: kAudioFormatMPEG4AAC,
                    AVSampleRateKey: 44100,
                    AVNumberOfChannelsKey: 1,
                    AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
                ])
                recorder.delegate = self
                recorder.isMeteringEnabled = true
                guard recorder.record() else { throw CocoaError(.fileWriteUnknown) }
                self.recorder = recorder
                session = HomeConversationMetadata(id: id, startedAt: Date(), audioPath: "conversation.m4a")
                try persist()
                isRecording = true
                meterTask = Task { [weak self] in
                    while !Task.isCancelled {
                        guard let self, let recorder = self.recorder, recorder.isRecording else { return }
                        recorder.updateMeters()
                        let normalized = max(0, min(1, (recorder.averagePower(forChannel: 0) + 55) / 55))
                        self.level = self.level * 0.8 + CGFloat(normalized) * 0.2
                        try? await Task.sleep(for: .milliseconds(100))
                    }
                }
            } catch {
                recorder?.stop()
                recorder = nil
                if let folder { try? FileManager.default.removeItem(at: folder) }
                folder = nil
                session = nil
                try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
                errorMessage = "음성 기록을 시작하지 못했어요. 다시 시도해 주세요."
            }
        }
    }

    var mediaDirectory: URL? { folder }

    func addMedia(_ url: URL) -> Bool {
        guard session != nil, url.deletingLastPathComponent() == folder else { return false }
        session?.mediaPaths.append(url.lastPathComponent)
        do { try persist(); return true }
        catch {
            session?.mediaPaths.removeLast()
            errorMessage = "촬영 기록 정보를 저장하지 못했어요."
            return false
        }
    }

    func addText(_ text: String) -> Bool {
        guard session != nil else {
            errorMessage = "기록을 시작한 뒤 입력해 주세요."
            return false
        }
        session?.texts.append(text)
        do { try persist(); return true }
        catch {
            session?.texts.removeLast()
            errorMessage = "입력한 내용을 저장하지 못했어요. 다시 시도해 주세요."
            return false
        }
    }

    func finish() -> Bool {
        guard var current = session, let directory = folder else {
            errorMessage = "저장할 음성 기록이 없어요."
            return false
        }
        meterTask?.cancel()
        meterTask = nil
        recorder?.stop()
        recorder = nil
        isRecording = false
        level = 0
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        let audioURL = directory.appendingPathComponent("conversation.m4a")
        guard FileManager.default.fileExists(atPath: audioURL.path) else {
            errorMessage = "음성 파일을 저장하지 못했어요."
            return false
        }
        current.endedAt = Date()
        current.duration = current.endedAt?.timeIntervalSince(current.startedAt)
        session = current
        do {
            try persist()
            session = nil
            folder = nil
            return true
        } catch {
            errorMessage = "기록 정보를 저장하지 못했어요. 다시 시도해 주세요."
            return false
        }
    }

    func interrupt() {
        guard isRecording else { return }
        if finish() {
            errorMessage = "음성 기록이 중단되어 지금까지의 내용을 기기에 저장했어요."
        }
    }

    func cancelPending() {
        generation = UUID()
        requesting = false
    }

    private func persist() throws {
        guard let session, let folder else { return }
        try JSONEncoder().encode(session).write(to: folder.appendingPathComponent("session.json"), options: .atomic)
    }

    nonisolated func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        Task { @MainActor [weak self] in
            self?.interrupt()
        }
    }
}


private final class CameraPreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var previewLayer: AVCaptureVideoPreviewLayer? { layer as? AVCaptureVideoPreviewLayer }
}

private struct HomeCameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    func makeUIView(context: Context) -> CameraPreviewView {
        let view = CameraPreviewView()
        view.previewLayer?.videoGravity = .resizeAspectFill
        view.previewLayer?.session = session
        return view
    }
    func updateUIView(_ view: CameraPreviewView, context: Context) {
        view.previewLayer?.session = session
    }
}

@MainActor
private final class HomeCamera: NSObject, ObservableObject, AVCaptureFileOutputRecordingDelegate, AVCapturePhotoCaptureDelegate {
    static let shared = HomeCamera()
    let session = AVCaptureSession()
    private let movie = AVCaptureMovieFileOutput()
    private let photos = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "dodam.home.camera")
    private var input: AVCaptureDeviceInput?
    private var directory: URL?
    private var onMedia: ((URL) -> Bool)?
    private var pendingCompletion: (() -> Void)?
    private var pendingPhoto = false
    private var configured = false
    private var generation = UUID()
    @Published var active = false
    @Published var recording = false
    @Published var paused = false
    @Published var busy = false
    @Published var errorMessage: String?

    func open(directory: URL, onMedia: @escaping (URL) -> Bool, completion: @escaping (Bool) -> Void) {
        guard !busy else { return }
        busy = true
        let token = UUID()
        generation = token
        Task {
            let allowed = await AVCaptureDevice.requestAccess(for: .video)
            guard generation == token else { return }
            guard allowed else {
                busy = false
                errorMessage = "카메라 사용이 허용되지 않았어요. 설정에서 허용해 주세요."
                completion(false)
                return
            }
            do {
                if !configured {
                    guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
                        throw CocoaError(.featureUnsupported)
                    }
                    let videoInput = try AVCaptureDeviceInput(device: device)
                    session.beginConfiguration()
                    session.automaticallyConfiguresApplicationAudioSession = false
                    guard session.canAddInput(videoInput), session.canAddOutput(movie), session.canAddOutput(photos) else {
                        session.commitConfiguration()
                        throw CocoaError(.featureUnsupported)
                    }
                    session.addInput(videoInput)
                    session.addOutput(movie)
                    session.addOutput(photos)
                    session.commitConfiguration()
                    input = videoInput
                    configured = true
                }
                self.directory = directory
                self.onMedia = onMedia
                let captureSession = session
                queue.async { if !captureSession.isRunning { captureSession.startRunning() } }
                active = true
                busy = false
                completion(true)
            } catch {
                busy = false
                errorMessage = "카메라를 시작하지 못했어요."
                completion(false)
            }
        }
    }

    func startVideo() {
        guard active, !busy, !recording, !pendingPhoto, let directory else { return }
        let url = directory.appendingPathComponent("video-\(UUID().uuidString).mov")
        busy = true
        movie.startRecording(to: url, recordingDelegate: self)
    }

    func stopVideo(completion: (() -> Void)? = nil) {
        if paused && !movie.isRecording {
            paused = false
            recording = false
            completion?()
            return
        }
        if busy && !pendingPhoto && !recording && !movie.isRecording {
            pendingCompletion = completion
            return
        }
        guard recording || movie.isRecording else { completion?(); return }
        guard pendingCompletion == nil else { return }
        pendingCompletion = completion
        paused = false
        busy = true
        movie.stopRecording()
    }

    func togglePause() {
        guard recording, !busy else { return }
        if #available(iOS 18.0, *) {
            if paused { movie.resumeRecording() } else { movie.pauseRecording() }
            paused.toggle()
        } else if paused {
            paused = false
            recording = false
            startVideo()
        } else {
            stopVideo { [weak self] in
                self?.recording = true
                self?.paused = true
            }
        }
    }

    func takePhoto() {
        guard active, !busy, !recording, !pendingPhoto else { return }
        pendingPhoto = true
        busy = true
        photos.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
    }

    func switchCamera() {
        guard active, !busy, let input else { return }
        if recording {
            let wasPaused = paused
            stopVideo { [weak self] in
                guard let self else { return }
                self.switchCamera()
                if !wasPaused { self.startVideo() }
            }
            return
        }
        let position: AVCaptureDevice.Position = input.device.position == .back ? .front : .back
        do {
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position) else {
                throw CocoaError(.featureUnsupported)
            }
            let replacement = try AVCaptureDeviceInput(device: device)
            session.beginConfiguration()
            session.removeInput(input)
            if session.canAddInput(replacement) {
                session.addInput(replacement)
                self.input = replacement
            } else {
                session.addInput(input)
                session.commitConfiguration()
                throw CocoaError(.featureUnsupported)
            }
            session.commitConfiguration()
        } catch { errorMessage = "카메라를 전환하지 못했어요." }
    }

    func close(completion: @escaping () -> Void) {
        generation = UUID()
        let finish = { [weak self] in
            guard let self else { completion(); return }
            let captureSession = self.session
            self.queue.async { if captureSession.isRunning { captureSession.stopRunning() } }
            self.active = false
            self.directory = nil
            self.onMedia = nil
            self.busy = false
            completion()
        }
        if movie.isRecording || recording || (busy && !pendingPhoto) { stopVideo(completion: finish) }
        else if !pendingPhoto { finish() }
        else { pendingCompletion = finish }
    }

    nonisolated func fileOutput(_ output: AVCaptureFileOutput, didStartRecordingTo fileURL: URL, from connections: [AVCaptureConnection]) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.recording = true
            if self.pendingCompletion != nil {
                self.movie.stopRecording()
            } else {
                self.busy = false
            }
        }
    }

    nonisolated func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo outputFileURL: URL, from connections: [AVCaptureConnection], error: Error?) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            let success = error == nil || ((error as NSError?)?.userInfo[AVErrorRecordingSuccessfullyFinishedKey] as? Bool == true)
            if success {
                if self.onMedia?(outputFileURL) != true { self.errorMessage = "영상은 저장했지만 대화 기록에 연결하지 못했어요." }
            } else {
                self.errorMessage = "영상을 저장하지 못했어요."
            }
            self.recording = false
            self.paused = false
            self.busy = false
            let completion = self.pendingCompletion
            self.pendingCompletion = nil
            completion?()
        }
    }

    nonisolated func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        let data = photo.fileDataRepresentation()
        Task { @MainActor [weak self] in
            guard let self else { return }
            defer {
                self.pendingPhoto = false
                self.busy = false
                let completion = self.pendingCompletion
                self.pendingCompletion = nil
                completion?()
            }
            guard error == nil, let data, let directory = self.directory else {
                self.errorMessage = "사진을 저장하지 못했어요."
                return
            }
            let url = directory.appendingPathComponent("photo-\(UUID().uuidString).jpg")
            do {
                try data.write(to: url, options: .atomic)
                if self.onMedia?(url) != true { self.errorMessage = "사진은 저장했지만 대화 기록에 연결하지 못했어요." }
            } catch { self.errorMessage = "사진을 저장하지 못했어요." }
        }
    }
}

// MARK: - 홈화면 (6004:14014)

struct HomeScreen: View {
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m

    var body: some View {
        Screen {
            GlassButton(icon: "ic-menu") { router.go(.menu(active: .home), anim: .fade) }
            GlassButton(icon: "ic-bell", side: .right) { router.go(.alarms) }
            Text("스승님, 안녕하세요!").gradHeadline().centerX(m.y(218))
            Img("char-home").frame(width: 332.56, height: 358.71).bob().at(31, m.y(246))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    chip("기록 시작하자") { router.go(.record()) }
                    chip("오늘 어떤 지식 모았어?") { router.go(.record(ask: true)) }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
            }
            .frame(width: designWidth)
            .at(0, m.y(658) - 6)
            PrimaryButton(bold: true, action: { router.go(.record()) }) {
                Img("ic-mic-white").frame(width: 28, height: 28)
                Text("대화하기")
            }
        }
    }

    private func chip(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .pd(24, .medium, lh: 1.4)
                .foregroundStyle(Color.coolgray60)
                .fixedSize()
                .padding(.vertical, 10)
                .padding(.horizontal, 24)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(LinearGradient.v([.orange10, .white]))
                        .shadow(color: .orange10, radius: 2.5)
                )
                .bordered(.orange10, radius: 20)
        }
        .buttonStyle(.dim)
    }
}

// MARK: - 메뉴 (6004:13664, 6034:11811, 6034:11887, 6074:14342, ...)

enum MenuKey: String, Hashable, CaseIterable {
    case home, library, reviews, dodam, me

    var label: String {
        switch self {
        case .home: "홈"
        case .library: "발행한 노하우"
        case .reviews: "후기 확인"
        case .dodam: "도담이 관리하기"
        case .me: "나의 정보"
        }
    }

    var icon: String {
        switch self {
        case .home: "menu-home-off"
        case .library: "menu-play"
        case .reviews: "menu-review"
        case .dodam: "menu-dodam"
        case .me: "menu-profile"
        }
    }

    /// orange variant shown on the selected row
    var activeIcon: String {
        switch self {
        case .home: "menu-home"
        default: icon + "-on"
        }
    }

    var route: Route {
        switch self {
        case .home: .home
        case .library: .library()
        case .reviews: .reviews
        case .dodam: .dodamCare()
        case .me: .myInfo
        }
    }
}

struct MenuScreen: View {
    let active: MenuKey
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m

    var body: some View {
        Screen(Color.silver5) {
            Text("메뉴").pd(36, .semibold, lh: 1).foregroundStyle(Color.dark50).at(16, m.y(84))
            GlassButton(icon: "ic-close", side: .right) { router.back() }
            VStack(spacing: 14) {
                ForEach(MenuKey.allCases, id: \.self) { key in
                    let on = key == active
                    Button {
                        on ? router.back() : router.reset(key.route)
                    } label: {
                        HStack(spacing: 18) {
                            let big = key == .library || key == .me
                            Img(on ? key.activeIcon : key.icon).frame(width: big ? 46 : 40, height: big ? 46 : 40)
                                .frame(width: 40, height: 40)
                            Text(key.label).pd(28, .medium, lh: 1).foregroundStyle(on ? Color.orange50 : .dark50)
                            Spacer()
                        }
                        .padding(.leading, 30)
                        .frame(height: 94)
                        .background(
                            RoundedRectangle(cornerRadius: 20).fill(on ? Color.orange5 : .white)
                                .shadow(color: .black.opacity(0.05), radius: 5)
                        )
                        .bordered(on ? .orange30 : .clear, radius: 20)
                    }
                    .buttonStyle(.dim)
                }
            }
            .frame(width: 361)
            .at(16, m.y(154))
        }
    }
}

// MARK: - 알림 (6004:13680)

struct AlarmsScreen: View {
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m

    private let alarms: [(date: String, title: String, sub: String, to: Route)] = [
        ("10/10/2026", "스승님의 노하우를\n모두 배웠어요!", "해외 1인 가구를 위한 명절 부엌", .bookNotice),
        ("10/07/2026", "후기를 확인해보세요!", "좋은 사과 고르는 방법", .moneyNotice),
        ("09/25/2026", "스승님의 노하우를\n모두 배웠어요!", "좋은 사과 고르는 방법", .library()),
    ]

    var body: some View {
        Screen(Color.silver5) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("알림").pd(36, .semibold, lh: 1.3).foregroundStyle(Color.dark50)
                        .padding(.top, m.y(150))
                        .padding(.bottom, 16.2)
                    VStack(spacing: 14) {
                        ForEach(alarms.indices, id: \.self) { i in
                            let a = alarms[i]
                            Button { router.go(a.to) } label: {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text(a.date).pd(22, lh: 1, tracking: -0.44).foregroundStyle(Color.orange40)
                                    Text(a.title).pd(26, .semibold, lh: 1.3).foregroundStyle(Color.dark50).multilineTextAlignment(.leading)
                                    Text(a.sub).pd(24, lh: 1).foregroundStyle(Color.silver70)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical, 24)
                                .padding(.horizontal, 22)
                                .background(RoundedRectangle(cornerRadius: 20).fill(.white))
                            }
                            .buttonStyle(.dim)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, m.sb + 20)
            }
            .frame(width: designWidth, height: m.height)
            BackButton()
        }
    }
}

// MARK: - 기록 세션 (6004:13706 ~ 6074:13581)

struct RecordScreen: View {
    let ask: Bool

    enum Mode { case voice, camera, typing }
    enum StatusKind { case rec, switching, plain, saved }

    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m

    @StateObject private var conversationRecorder = HomeConversationRecorder()
    @ObservedObject private var camera = HomeCamera.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var mode = Mode.voice
    @State private var status = "음성 기록 중"
    @State private var kind = StatusKind.rec
    @State private var voiceShown = true
    @State private var camShown = false
    @State private var listening = false
    @State private var line = ""
    @State private var typed = ""
    @State private var input = ""
    @State private var modal = false
    @State private var timer: Task<Void, Never>?
    @FocusState private var focus: Field?

    enum Field { case input, area }

    var body: some View {
        Screen {
            if listening && voiceShown {
                Img("voice-glow").frame(width: 693, height: 693).at(-150, m.y(505)).transition(.opacity).allowsHitTesting(false)
            }
            if mode != .typing {
                GlassButton(icon: mode == .camera ? "ic-mic" : "ic-camera", size: mode == .camera ? 34 : 32, side: .right) {
                    mode == .camera ? toVoice(fromCamera: true) : toCamera()
                }
            } else {
                BackButton { focus = nil; toVoice() }
            }
            statusPill.centerX(m.y(126)).zIndex(1)

            if voiceShown {
                MotionView("idle", width: 165).at(114, m.y(247))
                if listening {
                    MotionView("wave", width: 118)
                        .scaleEffect(0.9 + conversationRecorder.level * 0.3)
                        .animation(.easeOut(duration: 0.15), value: conversationRecorder.level)
                        .centerX(m.y(502))
                } else {
                    Text(line).gradHeadline().rise(on: line).centerX(m.y(490))
                }
            }

            if camShown {
                Button { router.go(.camera) } label: { camCard }
                    .buttonStyle(.plain)
                    .transition(.opacity)
                    .at(16, m.y(213))
            }

            if mode == .typing {
                typeBox.at(16, m.y(198))
            }

            if !camShown {
                inputBar
                    .at(16, mode == .typing ? min(m.y(730), m.height - m.keyboard - 68 - 12) : m.y(646))
            }

            if mode != .typing {
                PrimaryButton(bold: true, bg: .gray48, action: { withAnimation(.easeOut(duration: 0.2)) { modal = true } }) {
                    RoundedRectangle(cornerRadius: 6).fill(.white).frame(width: 24, height: 24).padding(2)
                    Text("대화 마치기")
                }
            }

            if modal { endModal }
        }
        .onAppear {
            line = ask ? "오늘 어떤 지식을\n모으셨나요?" : "실시간 기록을\n시작할게요."
            toVoice()
            conversationRecorder.start()
        }
        .onDisappear {
            timer?.cancel()
            conversationRecorder.cancelPending()
            camera.close {
                if conversationRecorder.isRecording { _ = conversationRecorder.finish() }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { camera.close { conversationRecorder.interrupt() } }
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { notification in
            if let type = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
               type == AVAudioSession.InterruptionType.began.rawValue { camera.close { conversationRecorder.interrupt() } }
        }
        .alert("기록 안내", isPresented: Binding(get: { conversationRecorder.errorMessage != nil }, set: { if !$0 { conversationRecorder.errorMessage = nil } })) {
            Button("확인", role: .cancel) { conversationRecorder.errorMessage = nil }
            if !conversationRecorder.isRecording { Button("녹음 다시 시작") { conversationRecorder.start() } }
        } message: { Text(conversationRecorder.errorMessage ?? "") }
        .alert("카메라 안내", isPresented: Binding(get: { camera.errorMessage != nil }, set: { if !$0 { camera.errorMessage = nil } })) {
            Button("확인", role: .cancel) { camera.errorMessage = nil }
        } message: { Text(camera.errorMessage ?? "") }
        .onChange(of: focus) { _, f in
            if f == .input && mode != .typing { toTyping() }
        }
    }

    // MARK: pieces

    private var statusPill: some View {
        HStack(spacing: 10) {
            switch kind {
            case .rec: RecDot()
            case .switching: Img("rec-dot").frame(width: 14, height: 14).grayscale(1).opacity(0.6)
            case .saved: Img("ic-check-orange").frame(width: 19, height: 14.5)
            case .plain: EmptyView()
            }
            Text(status == "음성 기록 중" && !conversationRecorder.isRecording ? "음성 기록 대기 중" : status).pd(24, kind == .saved ? .semibold : .medium, lh: 1)
                .foregroundStyle(kind == .saved ? Color.orange50 : .coolgray50)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 18)
        .background(RoundedRectangle(cornerRadius: 20).fill(kind == .saved ? Color.orange10 : Color(hex: 0xf1f3f5)))
        .fixedSize()
    }

    private var camCard: some View {
        ZStack(alignment: .topLeading) {
            HomeCameraPreview(session: camera.session).frame(width: 361, height: 481).clipped().allowsHitTesting(false)
            Text("촬영 화면").pd(28, .medium, lh: 1, tracking: -0.56).foregroundStyle(.white)
                .padding(.vertical, 14).padding(.horizontal, 20)
                .background(RoundedRectangle(cornerRadius: 16).fill(.black.opacity(0.6)))
                .at(19, 19)
            Img("btn-rec-stop").frame(width: 93, height: 93).at(134, 371)
        }
        .frame(width: 361, height: 481, alignment: .topLeading)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .bordered(Color(hex: 0x9aa3af), radius: 20)
        .background(RoundedRectangle(cornerRadius: 20).fill(.white).shadow(color: .black.opacity(0.1), radius: 5))
    }

    private var typeBox: some View {
        ZStack(alignment: .topLeading) {
            if typed.isEmpty {
                Text("자유롭게 작성해주세요.").pd(26, lh: 1.4).foregroundStyle(Color.dark20).padding(.vertical, 19).padding(.horizontal, 23)
            }
            TextField("", text: $typed, axis: .vertical)
                .focused($focus, equals: .area)
                .pd(26, lh: 1.4)
                .foregroundStyle(Color.dark50)
                .tint(.orange50)
                .padding(.vertical, 19)
                .padding(.horizontal, 23)
        }
        .frame(width: 361, height: 512, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color(hex: 0xf5f5f5)))
        .bordered(.dark10, radius: 20)
        .contentShape(Rectangle())
        .onTapGesture { focus = .area }
    }

    private var inputBar: some View {
        ZStack(alignment: .leading) {
            TextField("", text: $input, prompt: Text("직접 입력하기").foregroundStyle(Color.dark20))
                .focused($focus, equals: .input)
                .submitLabel(.send)
                .onSubmit(save)
                .font(.pd(24, .medium))
                .foregroundStyle(Color.dark50)
                .tint(.orange50)
                .padding(.leading, 21)
                .padding(.trailing, 80)
            Button(action: save) {
                Img("btn-send").frame(width: 72.47, height: 72.47).frame(width: 56, height: 56)
            }
            .buttonStyle(.press(0.94))
            .offset(x: 297)
        }
        .frame(width: 361, height: 68)
        .background(RoundedRectangle(cornerRadius: 20).fill(.white).shadow(color: .black.opacity(0.05), radius: 5))
        .bordered(.line, radius: 20)
    }

    private var endModal: some View {
        ZStack {
            Color.black.opacity(0.4)
            ZStack(alignment: .topLeading) {
                Button { modal = false } label: { Img("btn-modal-close").frame(width: 56, height: 56) }.at(16, 16)
                Text("도담이와 대화를\n마칠까요?").pd(30, .medium, lh: 1.4).multilineTextAlignment(.center)
                    .foregroundStyle(Color.dark50).frame(width: 361).at(0, 100)
                ModalButtons(cancel: "계속하기", ok: "마치기", onCancel: { modal = false }, onOK: finish)
                    .frame(width: 329).at(16, 218)
            }
            .frame(width: 361, height: 302, alignment: .topLeading)
            .background(RoundedRectangle(cornerRadius: 20).fill(.white).shadow(color: .black.opacity(0.15), radius: 10))
        }
        .frame(width: designWidth, height: m.height)
        .transition(.opacity)
        .zIndex(20)
    }

    // MARK: state machine (voice ↔ camera ↔ typing)

    private func later(_ s: Double, _ fn: @escaping () -> Void) {
        timer?.cancel()
        timer = Task {
            guard await wait(s) else { return }
            withAnimation(.easeOut(duration: 0.35)) { fn() }
        }
    }

    private func setStatus(_ text: String, _ k: StatusKind = .rec) {
        status = text
        kind = k
    }

    private func showVoice(listening l: Bool) {
        voiceShown = true
        camShown = false
        listening = l
    }

    private func toVoice(fromCamera: Bool = false) {
        if fromCamera && camera.active {
            camera.close { toVoice(fromCamera: true) }
            return
        }
        timer?.cancel()
        withAnimation(.easeOut(duration: 0.3)) {
            mode = .voice
            if fromCamera {
                setStatus("음성 녹음 전환 중", .switching)
            } else {
                setStatus("음성 기록 중")
                showVoice(listening: false)
            }
        }
        if fromCamera {
            later(1.2) { setStatus("음성 기록 중"); showVoice(listening: true) }
        } else {
            later(1.8) { showVoice(listening: true) } // "실시간 기록을 시작할게요." → listening
        }
    }

    private func toCamera() {
        guard conversationRecorder.isRecording, let directory = conversationRecorder.mediaDirectory else {
            conversationRecorder.errorMessage = "음성 기록을 먼저 시작해 주세요."
            return
        }
        camera.open(directory: directory, onMedia: { [weak conversationRecorder] url in
            conversationRecorder?.addMedia(url) ?? false
        }) { success in
            guard success else { return }
            timer?.cancel()
            withAnimation(.easeOut(duration: 0.3)) {
                mode = .camera
                setStatus("카메라 전환 중", .switching)
                showVoice(listening: false)
                line = "기록 방식을\n카메라로 전환할게요."
            }
            later(1.5) {
                setStatus("카메라 기록 중")
                voiceShown = false
                camShown = true
            }
        }
    }

    private func toTyping() {
        timer?.cancel()
        withAnimation(.easeOut(duration: 0.25)) {
            mode = .typing
            setStatus("직접 입력 중", .plain)
            voiceShown = false
            camShown = false
            listening = false
            typed = input
            input = ""
        }
        DispatchQueue.main.async { focus = .area }
    }

    private func save() {
        let text = (mode == .typing ? typed : input).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, conversationRecorder.addText(text) else { return }
        if mode != .typing { toTyping(); typed = text }
        focus = nil
        setStatus("저장 완료", .saved)
        later(1.6) {
            typed = ""
            toVoice()
        }
    }

    private func finish() {
        modal = false
        camera.close {
            guard conversationRecorder.finish() else { return }
            timer?.cancel()
            router.back()
            router.showToast("오늘의 기록을 저장했어요.")
            Notices.scheduleBookNotices()
        }
    }
}

// MARK: - 촬영 상세 (6004:13985, 6026:14270, 6034:12241)

struct CameraScreen: View {
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m
    @ObservedObject private var camera = HomeCamera.shared
    @State private var photo = false
    @State private var sec = 0
    @State private var flash = 0.0


    var body: some View {
        Screen(Color.black) {
            HomeCameraPreview(session: camera.session).frame(width: 393, height: 524).clipped()
                .at(0, m.y(122))
            Button { camera.stopVideo { router.back() } } label: { Img("ic-chevron-left-white").frame(width: 48, height: 48) }
                .at(20, m.y(74))
            if !photo {
                HStack(spacing: 8) {
                    if camera.paused {
                        Circle().fill(.white).frame(width: 8, height: 8)
                    } else {
                        Circle().fill(.white).frame(width: 8, height: 8).blink(1)
                    }
                    Text(String(format: "%02d:%02d", sec / 60, sec % 60)).pd(20, .semibold, lh: 1).foregroundStyle(.white).monospacedDigit()
                }
                .padding(.vertical, 6).padding(.horizontal, 12)
                .background(RoundedRectangle(cornerRadius: 10).fill(camera.paused ? Color.white.opacity(0.2) : .orange50))
                .fixedSize()
                .centerX(m.y(84))
            }
            // mode switch
            ZStack(alignment: .topLeading) {
                Color.black
                modeButton("동영상", on: !photo, x: photo ? 88.5 : 196.5) { setPhoto(false) }
                modeButton("사진", on: photo, x: photo ? 196 : 304) { setPhoto(true) }
            }
            .frame(width: 393, height: 60)
            .at(0, m.y(646))
            // controls
            ZStack(alignment: .topLeading) {
                Color.black
                if !photo {
                    Button { camera.togglePause() } label: {
                        Img("ic-pause").frame(width: 18, height: 23.8)
                            .frame(width: 67, height: 67)
                            .background(Circle().fill(camera.paused ? Color.orange50 : .white.opacity(0.2)))
                    }
                    .at(26, 27)
                }
                Button { camera.switchCamera() } label: {
                    Img("ic-rotate").frame(width: 67, height: 67)
                }
                .at(393 - 26 - 67, 27)
                Button(action: shoot) {
                    Img(photo ? "btn-shutter" : "btn-rec-stop-lg").frame(width: 93, height: 93)
                }
                .buttonStyle(.press(0.95))
                .at(150, 14)
            }
            .frame(width: 393, height: 120)
            .at(0, m.y(706))

            Color.white.opacity(flash).allowsHitTesting(false)
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                if !photo && camera.recording && !camera.paused { sec += 1 }
            }
        }
        .alert("카메라 안내", isPresented: Binding(get: { camera.errorMessage != nil }, set: { if !$0 { camera.errorMessage = nil } })) {
            Button("확인", role: .cancel) { camera.errorMessage = nil }
        } message: { Text(camera.errorMessage ?? "") }
    }

    private func modeButton(_ title: String, on: Bool, x: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).pd(22, on ? .semibold : .medium, lh: 1, tracking: -0.44)
                .foregroundStyle(on ? .white : Color.gray80)
                .fixedSize()
        }
        .frame(width: 100)
        .position(x: x, y: 19 + 11)
    }

    private func setPhoto(_ p: Bool) {
        guard !camera.busy else { return }
        if camera.recording {
            camera.stopVideo { withAnimation(.easeOut(duration: 0.3)) { photo = p } }
        } else {
            withAnimation(.easeOut(duration: 0.3)) { photo = p }
        }
    }

    private func shoot() {
        guard !camera.busy else { return }
        if photo {
            camera.takePhoto()
            flash = 0.9
            withAnimation(.easeOut(duration: 0.35)) { flash = 0 }
        } else if camera.recording {
            camera.stopVideo()
        } else {
            sec = 0
            camera.startVideo()
        }
    }
}
