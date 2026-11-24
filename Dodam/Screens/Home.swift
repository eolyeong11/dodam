import SwiftUI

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
                    MotionView("wave", width: 118).centerX(m.y(502))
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

            inputBar
                .at(16, mode == .typing ? min(m.y(730), m.height - m.keyboard - 68 - 12) : m.y(646))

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
        }
        .onDisappear { timer?.cancel() }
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
            Text(status).pd(24, kind == .saved ? .semibold : .medium, lh: 1)
                .foregroundStyle(kind == .saved ? Color.orange50 : .coolgray50)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 18)
        .background(RoundedRectangle(cornerRadius: 20).fill(kind == .saved ? Color.orange10 : Color(hex: 0xf1f3f5)))
        .fixedSize()
    }

    private var camCard: some View {
        ZStack(alignment: .topLeading) {
            Img("cooking").scaledToFill().frame(width: 362, height: 482).clipped().offset(x: -2, y: -1)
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
        guard !text.isEmpty else { return }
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
        timer?.cancel()
        router.back()
        router.showToast("오늘의 기록을 저장했어요.")
        Notices.scheduleBookNotices() // Dodam turns the session into a book and notifies the senior
    }
}

// MARK: - 촬영 상세 (6004:13985, 6026:14270, 6034:12241)

struct CameraScreen: View {
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m
    @State private var photo = false
    @State private var paused = false
    @State private var sec = 0
    @State private var flipped = false
    @State private var flash = 0.0

    private let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        Screen(Color.black) {
            Img("cooking").scaledToFill().frame(width: 393, height: 524).clipped()
                .scaleEffect(x: flipped ? -1 : 1)
                .at(0, m.y(122))
            Button { router.back() } label: { Img("ic-chevron-left-white").frame(width: 48, height: 48) }
                .at(20, m.y(74))
            if !photo {
                HStack(spacing: 8) {
                    if paused {
                        Circle().fill(.white).frame(width: 8, height: 8)
                    } else {
                        Circle().fill(.white).frame(width: 8, height: 8).blink(1)
                    }
                    Text(String(format: "%02d:%02d", sec / 60, sec % 60)).pd(20, .semibold, lh: 1).foregroundStyle(.white).monospacedDigit()
                }
                .padding(.vertical, 6).padding(.horizontal, 12)
                .background(RoundedRectangle(cornerRadius: 10).fill(paused ? Color.white.opacity(0.2) : .orange50))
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
                    Button { paused.toggle() } label: {
                        Img("ic-pause").frame(width: 18, height: 23.8)
                            .frame(width: 67, height: 67)
                            .background(Circle().fill(paused ? Color.orange50 : .white.opacity(0.2)))
                    }
                    .at(26, 27)
                    Button { withAnimation(.easeInOut(duration: 0.4)) { flipped.toggle() } } label: {
                        Img("ic-rotate").frame(width: 67, height: 67)
                    }
                    .at(393 - 26 - 67, 27)
                }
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
        .onReceive(tick) { _ in
            if !photo && !paused { sec += 1 }
        }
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
        withAnimation(.easeOut(duration: 0.3)) { photo = p }
    }

    private func shoot() {
        if photo {
            flash = 0.9
            withAnimation(.easeOut(duration: 0.35)) { flash = 0 }
            router.showToast("사진을 도담이에게 보냈어요.", seconds: 1.4)
        } else {
            router.back()
            router.showToast("영상을 도담이에게 보냈어요.", seconds: 1.6)
        }
    }
}
