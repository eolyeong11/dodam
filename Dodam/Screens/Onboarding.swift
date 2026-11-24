import SwiftUI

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

struct IntroScreen: View {
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m
    @State private var step = -1
    @State private var line = "스승님의 이야기를\n들려주세요."
    @State private var hint = "눌러서 대화 시작하기"
    @State private var timer: Task<Void, Never>?

    private var current: Line? { step >= 0 ? SCRIPT[step] : nil }

    var body: some View {
        let listening = current?.listen == true
        Screen(Color.coolgray5) {
            if listening {
                Img("voice-glow").frame(width: 693, height: 693).at(-151, m.y(504)).transition(.opacity).allowsHitTesting(false)
            }
            BackButton()
            if step >= 0 { RecPill().centerX(m.st + 72) }
            MotionView("idle", width: 185).at(103, m.y(218))
            if listening {
                MotionView("wave", width: 118).centerX(m.y(484))
            } else {
                Text(line).gradHeadline().rise(on: line).centerX(m.y(469))
            }
            Text(hint).pd(24, .medium, lh: 1).foregroundStyle(step < 0 ? Color.silver70 : .silver60).fixedSize().centerX(m.y(654))
            RoundButton(stop: step >= 0) { tap() }
        }
        .onDisappear { timer?.cancel() }
    }

    private func show(_ i: Int) {
        step = i
        let s = SCRIPT[i]
        if let say = s.say { line = say }
        hint = s.listen ? "도담이가 듣고 있어요." : "도담이가 말하고 있어요."
        timer?.cancel()
        timer = Task {
            if s.last {
                guard await wait(1.6) else { return }
                hint = "눌러서 대화 종료하기"
            } else {
                // auto-continue; the senior may stay silent while Dodam listens
                guard await wait(s.listen ? 6 : 2.2) else { return }
                withAnimation(.easeOut(duration: 0.3)) { show(i + 1) }
            }
        }
    }

    private func tap() {
        if step < 0 { return withAnimation(.easeOut(duration: 0.3)) { show(0) } }
        if SCRIPT[step].last {
            timer?.cancel()
            return router.go(.welcome, anim: .fade)
        }
        withAnimation(.easeOut(duration: 0.3)) { show(step + 1) } // tapping while Dodam talks skips ahead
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
