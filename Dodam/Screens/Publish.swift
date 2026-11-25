import SwiftUI

private let PUBLISH_CONTENTS = [
    ContentItem(img: "c-storage", title: "혼자 살면 꼭 알아야 할\n식재료 보관법", desc: "음식을 오래 보관할 수 있는\n식재료 보관법이 들어있어요."),
    ContentItem(img: "c-japchae", title: "현지 재료로\n잡채 1인분 만들기", desc: "해외 1인 가구를 위한 잡채\n1인분용 레시피가 들어있어요."),
    ContentItem(challenge: "1인분 원팬 잡채\n만들기"),
    ContentItem(img: "c-galbi", title: "배 대신 사과를 활용한\n갈비찜 1인분 만들기", desc: "해외 1인 가구를 위한 갈비찜\n1인분용 레시피가 들어있어요."),
]

private let PUBLISH_STEPS = [
    RecipeStep(img: "step1", time: "00:27", title: recipeData("japchae").steps[0].title, text: recipeData("japchae").steps[0].text),
    recipeData("japchae").steps[1], recipeData("japchae").steps[2], recipeData("japchae").steps[3],
]

private let SAUCE_TEXT = (recipeData("japchae").sauce ?? []).joined(separator: "\n")

private func ingredients(_ spinach: String) -> [(String, String)] {
    [("당면", "100g"), ("얇게 썬 돼지고기/소고기", "60g"), ("양송이버섯", "40g"), ("시금치", spinach), ("양파", "1/2개"), ("당근", "1/4개")]
}

struct SecLabel: View {
    let text: String
    var top: CGFloat = 28
    /// `afterSub`: CSS margins collapse with the 24pt margin under SubOrange
    init(_ text: String, afterSub: Bool = false) {
        self.text = text
        top = afterSub ? 4 : 28
    }
    var body: some View {
        Text(text).pd(24, .medium, lh: 1).foregroundStyle(Color.dark50).padding(.top, top).padding(.bottom, 14)
    }
}

// MARK: - 노하우 알림 (6128:14441 → 6128:14570)

struct BookNoticeScreen: View {
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m

    var body: some View {
        Screen {
            Text("새로운 노하우가\n완성되었어요!").gradHeadline().centerX(m.y(176))
            Img("char-newbook").frame(width: 332.67, height: 359).bob().at(30, m.y(290))
            PrimaryButton("확인하기", bold: true) { router.go(.bookComplete) }
        }
    }
}

// MARK: - 책 완성 확인 안내 1~5 (6074:17206 ~ 6074:17457)

/// Seconds each finished-book card stays before sliding to the next one.
private let COMPLETE_INTERVAL = 2.4

struct BookCompleteScreen: View {
    @EnvironmentObject private var router: Router
    @State private var page: Int? = 0
    @State private var seen = false // reached the last card → show the CTA
    @State private var timer: Task<Void, Never>?

    private let items = PUBLISH_CONTENTS.filter { $0.challenge == nil }
    private var count: Int { items.count + 1 }

    var body: some View {
        Screen(LinearGradient(stops: [.init(color: .orange10, location: -0.07), .init(color: .silver5, location: 0.177)], startPoint: .top, endPoint: .bottom)) {
            Page(bottom: 110) {
                PageTitle("해외 1인 가구를 위한\n명절 부엌", bottom: 12)
                SubOrange("완성한 책 목록입니다.")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 32) {
                        ForEach(0..<count, id: \.self) { i in
                            card(i).frame(width: 361).id(i)
                        }
                    }
                    .scrollTargetLayout()
                }
                .contentMargins(.horizontal, 16, for: .scrollContent)
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $page)
                .scrollClipDisabled()
                .padding(.horizontal, -16)
            }
            TopBar(left: .none, style: .clear)
            if seen {
                PrimaryButton("책 보러 가기", bold: true) { router.go(.publishReview) }
                    .transition(.opacity.combined(with: .offset(y: 24)))
            }
        }
        .onAppear { schedule() }
        .onDisappear { timer?.cancel() }
        .onChange(of: page) { _, p in
            if p == count - 1 { withAnimation(.easeOut(duration: 0.35)) { seen = true } }
            schedule()
        }
    }

    @ViewBuilder
    private func card(_ i: Int) -> some View {
        if i == 0 {
            VideoThumb(title: "해외 1인 가구를 위한\n명절 부엌", time: "01:34")
                .onTapGesture { advance() }
        } else {
            ContentCard(item: items[i - 1], withDesc: true) { advance() }
        }
    }

    private func advance() {
        guard let p = page, p < count - 1 else { return }
        withAnimation(.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.5)) { page = p + 1 }
    }

    /// auto-advance; any swipe or tap restarts the countdown
    private func schedule() {
        timer?.cancel()
        guard (page ?? 0) < count - 1 else { return }
        timer = Task {
            guard await wait(COMPLETE_INTERVAL) else { return }
            advance()
        }
    }
}

// MARK: - 흰색 헤더 띠 (6074:17565 등 — 제목 영역은 흰 배경, 아래 내용은 silver/10)

extension View {
    /// White band behind the page title that bleeds to the screen edges and past the top.
    func headerBand(bottom: CGFloat = 24) -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, bottom)
            .background(Rectangle().fill(.white).padding(.horizontal, -16).padding(.top, -1000))
    }
}

// MARK: - 최종 확인 (6074:17565, 6074:17642, 6074:17718, 6074:17794, 6074:17879, 6074:17964)

struct PublishReviewScreen: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var state: AppState
    @Environment(\.metrics) private var m
    @State private var editing = false
    @State private var draft = ""
    @State private var confirm: ConfirmRequest?
    @FocusState private var focused: Bool

    var body: some View {
        Screen(Color.silver10) {
            Page(bottom: 110) {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle("노하우를 모두 배웠어요.\n발행해도 될까요?", bottom: 12)
                    SubOrange("내용을 확인해 주세요.", bottom: 0)
                }
                .headerBand()
                SecLabel("제목")
                Text(state.bookTitle).pd(30, lh: 1.4).foregroundStyle(Color.dark50)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(width: 300, alignment: .leading)
                BlockButton(title: "제목 수정하기", kind: .soft) {
                    draft = state.bookTitle
                    withAnimation(.timingCurve(0.2, 0.9, 0.3, 1.1, duration: 0.25)) { editing = true }
                }
                .padding(.top, 16)
                SecLabel("요약 영상")
                Button { router.go(.videoEdit) } label: {
                    VideoThumb(title: state.bookTitle.replacingOccurrences(of: "위한 ", with: "위한\n"), time: "01:34")
                }
                .buttonStyle(.dim)
                SecLabel("노하우 목록")
                SubOrange("내용을 확인하고, 수정이 필요하면\n상세 화면의 [수정하기]를 눌러 주세요.").padding(.top, -6)
                VStack(spacing: 16) {
                    ForEach(PUBLISH_CONTENTS.indices, id: \.self) { i in
                        let c = PUBLISH_CONTENTS[i]
                        if let ch = c.challenge {
                            ChallengeCard(title: ch) { router.go(.recipe(tab: 1)) }
                        } else {
                            ContentCard(item: c) { router.go(.contentReview) }
                        }
                    }
                }
            }
            TopBar(style: .white)
            PrimaryButton("발행하기", bold: true) {
                confirm = ConfirmRequest(text: Text("“\(state.bookTitle)”\n노하우 발행해도 될까요?"), ok: "발행", close: true) {
                    router.go(.published, anim: .fade)
                }
            }
            if editing { titleModal }
            ConfirmModal(request: $confirm.animation(.easeOut(duration: 0.2)))
        }
    }

    /// 제목 수정 모달 (6074:17868 / 6074:17953): 361 × 527 card, 저장하기 is enabled once the title changes
    private var titleModal: some View {
        let t = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        let changed = !t.isEmpty && t != state.bookTitle
        // lift the card above the keyboard when it is up
        let top = m.y(197)
        let kbTop = m.height - m.keyboard
        let y = m.keyboard > 0 ? max(m.st + 8, min(top, kbTop - 527 - 12)) : top
        return ZStack(alignment: .topLeading) {
            Color.black.opacity(0.4)
                .onTapGesture { close() }
                .transition(.opacity)
            VStack(alignment: .leading, spacing: 0) {
                Button { close() } label: { Img("btn-modal-close").frame(width: 56, height: 56) }
                    .buttonStyle(.press(0.94))
                Text("제목 수정").pd(32, .semibold, lh: 1.3).foregroundStyle(Color.dark50).padding(.top, 18)
                EditField(text: $draft, rows: 2, size: 30, bg: .silver5, padV: 24, height: 279)
                    .focused($focused)
                    .padding(.top, 14)
                BlockButton(title: "저장하기", bg: changed ? .gray48 : .dark20) {
                    state.bookTitle = t
                    close()
                    router.showToast("제목을 수정했어요.", seconds: 1.4)
                }
                .disabled(!changed)
                .animation(.easeOut(duration: 0.2), value: changed)
                .padding(.top, 18)
            }
            .padding(16)
            .frame(width: 361)
            .background(RoundedRectangle(cornerRadius: 20).fill(.white).shadow(color: .black.opacity(0.15), radius: 10))
            .offset(x: 16, y: y)
            .animation(.easeOut(duration: 0.25), value: m.keyboard)
            .transition(.scale(scale: 0.92).combined(with: .opacity))
        }
        .frame(width: designWidth, height: m.height, alignment: .topLeading)
        .zIndex(20)
    }

    private func close() {
        focused = false
        withAnimation(.easeOut(duration: 0.2)) { editing = false }
    }
}

/// Bordered multi-line text field used on the edit screens (6074:18460, 6074:18472, 6074:18487).
struct EditField: View {
    @Binding var text: String
    var rows = 3
    var size: CGFloat = 28
    var lh: CGFloat = 1.4
    var tracking: CGFloat = 0
    var bg: Color = .white
    var radius: CGFloat = 20
    var padH: CGFloat = 20
    var padV: CGFloat = 23
    /// fixed box height (text stays top-aligned)
    var height: CGFloat?
    var flash = false
    @FocusState private var focused: Bool

    var body: some View {
        TextField("", text: $text, axis: .vertical)
            .lineLimit(rows...) // at least `rows` lines, grows with the content
            .focused($focused)
            .pd(size, lh: lh, tracking: tracking)
            .foregroundStyle(Color.dark50)
            .tint(.orange50)
            .padding(.vertical, padV)
            .padding(.horizontal, padH)
            .frame(maxWidth: .infinity, minHeight: height, maxHeight: height, alignment: .topLeading)
            .background(RoundedRectangle(cornerRadius: radius).fill(flash ? Color.orange10 : bg))
            .bordered(flash ? .orange50 : focused ? .orange30 : .silver40, radius: radius)
    }
}

/// white pill on top of a cover / step video (표지 수정 · 영상 수정, 6074:18467)
struct EditPill: View {
    let title: String
    let action: () -> Void

    init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title).pd(28, .semibold, lh: 1).foregroundStyle(Color.dark50)
                .padding(.vertical, 14).padding(.horizontal, 16)
                .background(RoundedRectangle(cornerRadius: 16).fill(.white).shadow(color: .black.opacity(0.05), radius: 5))
        }
        .buttonStyle(.press(0.96))
    }
}

// MARK: - Voice conversation bottom sheet (content / video edit)

struct VoiceStep {
    var say: String?
    var listen = false
    var work: String?
    var done = false
}

@MainActor
final class VoiceSession: ObservableObject {
    @Published var sheet = false
    @Published var index = -1
    @Published var line = ""
    @Published var work: String?

    var steps: [VoiceStep] = []
    var onWork: () async -> Void = {}
    private var task: Task<Void, Never>?

    var current: VoiceStep? { index >= 0 && index < steps.count ? steps[index] : nil }

    func start() { show(0) }

    func stop() {
        task?.cancel()
        sheet = false
        work = nil
    }

    func tap() {
        if current?.done == true {
            task?.cancel()
            withAnimation(.easeOut(duration: 0.3)) { sheet = false }
        } else {
            show(index + 1)
        }
    }

    private func show(_ n: Int) {
        guard n < steps.count else { return }
        task?.cancel()
        index = n
        let s = steps[n]
        if let w = s.work {
            withAnimation(.easeOut(duration: 0.3)) { sheet = false; work = w }
            task = Task {
                await onWork()
                guard await wait(1.6) else { return }
                withAnimation(.easeOut(duration: 0.25)) { work = nil }
                show(n + 1)
            }
            return
        }
        withAnimation(.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.35)) {
            sheet = true
            if let say = s.say { line = say }
        }
        task = Task {
            guard await wait(s.listen ? 5 : 2.2) else { return }
            if s.done {
                withAnimation(.easeOut(duration: 0.3)) { sheet = false }
            } else {
                show(n + 1)
            }
        }
    }
}

struct VoiceSheet: View {
    @ObservedObject var session: VoiceSession
    @Environment(\.metrics) private var m

    var body: some View {
        ZStack(alignment: .topLeading) {
            if session.sheet {
                let listening = session.current?.listen == true
                ZStack(alignment: .top) {
                    sheetBackground(radius: 30, glow: listening)
                        .shadow(color: .black.opacity(0.18), radius: 20, y: -10)
                    Rectangle().fill(Color.dark10).frame(width: 71, height: 4).padding(.top, 14)
                    if listening {
                        MotionView("wave", width: 118).padding(.top, 80)
                    } else {
                        Text(session.line).gradHeadline(size: 32).rise(on: session.line).padding(.top, 76)
                    }
                    Text(listening ? "도담이가 듣고 있어요." : "도담이가 말하고 있어요.")
                        .pd(24, .medium, lh: 1).foregroundStyle(Color.silver60).padding(.top, 214)
                    RoundButton(stop: true, bottom: m.sb + 14) { session.tap() }
                }
                .frame(width: designWidth, height: m.sb + 364)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .transition(.move(edge: .bottom))
            }
            if let w = session.work {
                // 작업 중 (6074:18454, 6074:19002): orange inner glow around the screen + short sheet
                Rectangle().fill(.clear)
                    .overlay(Rectangle().strokeBorder(Color.orange40, lineWidth: 40).blur(radius: 20))
                    .clipped()
                    .allowsHitTesting(false)
                    .transition(.opacity)
                ZStack(alignment: .top) {
                    sheetBackground(radius: 20, glow: true)
                        .shadow(color: .black.opacity(0.3), radius: 20, y: -20)
                    Rectangle().fill(Color.dark10).frame(width: 71, height: 4).padding(.top, 15)
                    Text(w).gradHeadline().rise(on: w).padding(.top, 50)
                }
                .frame(width: designWidth, height: m.sb + 166)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .transition(.move(edge: .bottom))
            }
        }
        .frame(width: designWidth, height: m.height)
        .zIndex(15)
    }

    /// white sheet with the soft orange glow rising from the bottom (Ellipse 8329)
    private func sheetBackground(radius: CGFloat, glow: Bool) -> some View {
        // the oversized glow is an overlay so it never grows the sheet beyond its frame
        Color.white
            .overlay(alignment: .top) {
                if glow {
                    Img("voice-glow").frame(width: 693, height: 693).offset(y: 53 - 150).allowsHitTesting(false)
                }
            }
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: radius, topTrailingRadius: radius))
    }
}

// MARK: - 최종 확인 - 상세 (6074:18057)

struct ContentReviewScreen: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var state: AppState
    @Environment(\.metrics) private var m
    @State private var n = 0

    var body: some View {
        Screen(Color.silver10) {
            Page(bottom: 110) {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle("완성한 노하우\n내용이에요.", bottom: 12)
                    SubOrange("내용을 확인하고 수정해 주세요.", bottom: 0)
                }
                .headerBand()
                SecLabel("제목")
                Text("현지 재료로\n잡채 1인분 만들기").pd(36, lh: 1.35).foregroundStyle(Color.dark50)
                SecLabel("재료 준비")
                VStack(spacing: 8) {
                    ForEach(ingredients(state.spinach), id: \.0) { a, b in
                        IngredientRow { Text("\(a) ") + Text(b).font(.pd(26, .bold)) }
                    }
                    SauceBox(sauce: recipeData("japchae").sauce ?? [])
                }
                SecLabel("조리 과정")
                let s = PUBLISH_STEPS[n]
                VStack(alignment: .leading, spacing: 12) {
                    Button { router.go(.videoEdit) } label: { StepVideo(step: s) }.buttonStyle(.dim).padding(.bottom, 12)
                    Text(s.title).pd(28, .semibold, lh: 1, tracking: -0.56)
                    ForEach(s.text, id: \.self) { Text($0).pd(24, lh: 1.4, tracking: -0.48).fixedSize(horizontal: false, vertical: true) }
                }
                .foregroundStyle(Color.dark50)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 28).padding(.horizontal, 20)
                .cardStyle()
                .id(n)
                .transition(.opacity)
                Pager(page: n + 1, total: PUBLISH_STEPS.count,
                      onPrev: { withAnimation(.easeOut(duration: 0.25)) { n -= 1 } },
                      onNext: { withAnimation(.easeOut(duration: 0.25)) { n += 1 } })
                    .padding(.horizontal, 6)
                    .frame(height: 68)
                    .background(Capsule().fill(.white).shadow(color: .black.opacity(0.05), radius: 5))
                    .padding(.top, 16)
            }
            TopBar(style: .white)
            BlockButton(title: "내용 수정하기", kind: .soft) { router.go(.contentEdit) }
                .padding(.horizontal, 16)
                .pinBottom(m.sb + 20)
        }
    }
}

// MARK: - 상세 - 음성 수정 / 텍스트 수정 (6074:18219 ~ 6074:18829, 6074:19108, 6207:7554)

struct ContentEditScreen: View {
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var state: AppState
    @StateObject private var voice = VoiceSession()
    @State private var title = "현지 재료로 잡채 1인분 만들기"
    @State private var ingr = ""
    @State private var sauce = SAUCE_TEXT
    @State private var stepTitles = PUBLISH_STEPS.map(\.title)
    @State private var stepTexts = PUBLISH_STEPS.map { $0.text.joined(separator: "\n") }
    @State private var dirty = false
    @State private var flash = false
    @State private var confirm: ConfirmRequest?

    var body: some View {
        Screen(Color.silver10) {
            ScrollViewReader { proxy in
                Page(bottom: 110) {
                    VStack(alignment: .leading, spacing: 0) {
                        PageTitle("어떻게\n수정할까요?", bottom: 12, color: .orange50)
                        SubOrange("내용을 확인하고 수정해 주세요.", bottom: 0)
                    }
                    .headerBand()
                    SecLabel("제목")
                    EditField(text: $title, rows: 2)
                    SecLabel("표지")
                    ZStack(alignment: .bottomTrailing) {
                        Img("c-japchae").scaledToFill().frame(width: 321, height: 181).clipShape(RoundedRectangle(cornerRadius: 14))
                        EditPill("표지 수정") { router.showToast("표지 수정은 준비 중이에요.") }.padding(14)
                    }
                    .padding(19)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 20).fill(.white))
                    .bordered(.silver40, radius: 20)
                    SecLabel("재료 준비")
                    EditField(text: $ingr, rows: 6, lh: 1.5, tracking: -0.56, radius: 14, padV: 24, flash: flash)
                        .id("ingr").padding(.bottom, 7)
                    EditField(text: $sauce, rows: 7, tracking: -0.56, radius: 14, padV: 24)
                    SecLabel("조리 과정")
                    VStack(spacing: 16) {
                        ForEach(PUBLISH_STEPS.indices, id: \.self) { i in editStep(i) }
                    }
                    // 음성으로 다시 수정하기 (6074:18502)
                    VStack(spacing: 20) {
                        Text("눌러서 대화하기").pd(24, .medium, lh: 1).foregroundStyle(Color.silver70)
                        Button { voice.start() } label: {
                            Img("ic-mic-white-lg").frame(width: 55.65, height: 55.65)
                                .frame(width: 100, height: 100)
                                .background(RoundedRectangle(cornerRadius: 44).fill(Color.dark50).shadow(color: .black.opacity(0.1), radius: 10))
                        }
                        .buttonStyle(.press(0.95))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 48)
                }
                .onChange(of: voice.work) { _, w in
                    if w != nil { withAnimation(.easeInOut(duration: 0.5)) { proxy.scrollTo("ingr", anchor: .center) } }
                }
            }
            TopBar(left: .custom(cancel), style: .white, peekTappable: false)
            PrimaryButton("저장하기", action: save)
            VoiceSheet(session: voice)
            ConfirmModal(request: $confirm.animation(.easeOut(duration: 0.2)))
        }
        .onAppear {
            ingr = ingredients(state.spinach).map { "\($0) \($1)" }.joined(separator: "\n")
            voice.steps = [
                VoiceStep(say: "안녕하세요 스승님!\n어떤 부분을 수정할까요?"),
                VoiceStep(listen: true),
                VoiceStep(say: "네! 지금\n내용을 수정할게요!"),
                VoiceStep(work: "재료 내용을\n수정하고 있어요."),
                VoiceStep(say: "스승님의 조언대로\n수정을 완료하였습니다.", done: true),
            ]
            voice.onWork = {
                guard await wait(0.5) else { return }
                if let r = ingr.range(of: #"시금치 \S+"#, options: .regularExpression) {
                    ingr.replaceSubrange(r, with: "시금치 30g")
                }
                dirty = true
                flash = true
                withAnimation(.easeOut(duration: 0.64).delay(0.96)) { flash = false }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { voice.start() }
        }
        .onDisappear { voice.stop() }
        .onChange(of: title) { _, _ in dirty = true }
        .onChange(of: sauce) { _, _ in dirty = true }
    }

    private func editStep(_ i: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                StepVideo(step: PUBLISH_STEPS[i], showTime: false)
                    .overlay { Img("ic-play-sm").frame(width: 55.54, height: 51.41).rotationEffect(.degrees(90)) }
                EditPill("영상 수정") { router.go(.videoEdit) }.padding(12)
            }
            .padding(.bottom, 12)
            EditField(text: $stepTitles[i], rows: 1, radius: 12, padV: 15)
            EditField(text: $stepTexts[i], rows: 3, size: 24, tracking: -0.48, bg: .silver5, radius: 12, padH: 18, padV: 20)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 28).padding(.horizontal, 20)
        .cardStyle()
    }

    private func save() {
        if let r = ingr.range(of: #"시금치 (\S+)"#, options: .regularExpression) {
            state.spinach = String(ingr[r].dropFirst("시금치 ".count))
        }
        router.back()
        router.showToast("수정 내용을 저장했어요.")
    }

    private func cancel() {
        guard dirty else { return router.back() }
        confirm = ConfirmRequest(text: Text("“현지 재료로 잡채 1인분 만들기”\n수정 사항이 취소됩니다."), ok: "확인") { router.back() }
    }
}

// MARK: - 영상 상세 / 자막 음성 수정 (6074:18906 ~ 6074:19074, VideoBox 6074:19229)

private struct VideoScene {
    let img: String
    var label: String?
    let text: String
    /// chapter title card (text centered at y194) vs. a subtitle scene (label on top, text at y359)
    var titleCard: Bool { label == nil }
}

/// Seconds each scene of the summary video plays.
private let SCENE_INTERVAL = 1.8

struct VideoEditScreen: View {
    @EnvironmentObject private var state: AppState
    @Environment(\.metrics) private var m
    @StateObject private var voice = VoiceSession()
    @State private var scene = 0
    @State private var playing = false
    @State private var flash = false
    @State private var timer: Task<Void, Never>?

    private var scenes: [VideoScene] {
        [
            VideoScene(img: "summary", text: "해외 1인 가구를 위한\n명절 부엌"),
            VideoScene(img: "scene-storage", text: "혼자 살면 꼭 알아야\n할 식재료 보관법"),
            VideoScene(img: "scene-storage", label: "[식재료 보관법]", text: "대파는\n꼭 키친타올로 보관!"),
            VideoScene(img: "scene-japchae", text: "현지 재료로\n잡채 1인분 만들기"),
            VideoScene(img: "spinach", label: "[잡채 1인분 만들기]",
                       text: state.fixedSubtitle ? "시금치는\n30초 데쳐야 해요!" : "시금치는\n3분 데쳐야 해요!"),
        ]
    }

    var body: some View {
        Screen {
            Button(action: toggle) { sceneView(scenes[scene]).id(scene).transition(.opacity) }
                .buttonStyle(.plain)
                .frame(width: 393, height: 524)
                .clipped()
                .overlay(Rectangle().strokeBorder(Color.silver40, lineWidth: 1))
                .at(0, m.y(146))
            TopBar(style: .white)
            RoundButton(bottom: m.sb + 12) {
                pause()
                voice.start()
            }
            VoiceSheet(session: voice)
        }
        .onAppear {
            voice.steps = [
                VoiceStep(say: "안녕하세요 스승님!\n어떤 부분을 수정할까요?"),
                VoiceStep(listen: true),
                VoiceStep(say: "네! 지금\n자막을 수정할게요!"),
                VoiceStep(work: "영상 자막을\n수정하고 있어요."),
                VoiceStep(say: "스승님의 조언대로\n수정을 완료하였습니다.", done: true),
            ]
            voice.onWork = {
                // jump to the spinach scene so the fix is visible
                withAnimation(.easeOut(duration: 0.3)) { scene = scenes.count - 1 }
                guard await wait(0.7) else { return }
                state.fixedSubtitle = true
                flash = true
                withAnimation(.easeOut(duration: 0.64).delay(0.96)) { flash = false }
            }
        }
        .onDisappear {
            timer?.cancel()
            voice.stop()
        }
    }

    private func sceneView(_ s: VideoScene) -> some View {
        ZStack(alignment: .top) {
            if s.img == "spinach" {
                Img("spinach").scaledToFill().frame(width: 395, height: 702).clipped().offset(x: -1, y: -104)
                    .frame(width: 393, height: 524, alignment: .top)
            } else {
                Img(s.img).scaledToFill().frame(width: 393, height: 524).clipped()
            }
            if !playing { Color.black.opacity(0.2) }
            if let label = s.label {
                subtitle(label, size: 32).padding(.top, 29)
                subtitle(s.text, size: 48)
                    .background(RoundedRectangle(cornerRadius: 16).fill(flash ? Color.orange10.opacity(0.6) : .clear))
                    .padding(.top, 359)
            } else {
                subtitle(s.text, size: 48).padding(.top, 194)
            }
            if !playing {
                Img("ic-play").frame(width: 63.36, height: 58.14).rotationEffect(.degrees(90))
                    .frame(maxHeight: .infinity)
                    .transition(.opacity)
            }
        }
        .frame(width: 393, height: 524)
    }

    private func subtitle(_ text: String, size: CGFloat) -> some View {
        Text(text).pd(size, .extrabold, lh: 1.4).multilineTextAlignment(.center).foregroundStyle(.white)
            .lineLimit(2).minimumScaleFactor(0.7)
            .shadow(color: .black, radius: 7.5)
            .frame(width: 377)
    }

    private func toggle() {
        if playing { return pause() }
        if scene == scenes.count - 1 { scene = 0 } // replay from the start
        withAnimation(.easeOut(duration: 0.2)) { playing = true }
        tick()
    }

    private func pause() {
        timer?.cancel()
        withAnimation(.easeOut(duration: 0.2)) { playing = false }
    }

    private func tick() {
        timer?.cancel()
        timer = Task {
            guard await wait(SCENE_INTERVAL) else { return }
            withAnimation(.easeInOut(duration: 0.4)) { scene += 1 }
            if scene == scenes.count - 1 {
                guard await wait(SCENE_INTERVAL) else { return }
                pause() // stops on the last scene (Variant7)
            } else {
                tick()
            }
        }
    }
}

// MARK: - 발행 완료 (6074:17520)

struct PublishedScreen: View {
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m

    var body: some View {
        Screen {
            TopBar(style: .white, peek: false)
            HStack(spacing: 10) {
                Check(size: 16, width: 4.5).frame(width: 26, height: 26).background(Circle().fill(LinearGradient.v([.orange50, .orange40])))
                Text("노하우 발행 완료!").pd(26, .semibold, lh: 1).foregroundStyle(Color.orange50)
            }
            .fixedSize()
            .centerX(m.y(142))
            Text("도담이가\n1권 더 성장했어요!").gradHeadline().centerX(m.y(184))
            MotionView("books", width: 300).centerX(m.y(257))
            PrimaryButton("도담이 성장 확인", bold: true) { router.reset(.dodamCare()) }
        }
    }
}

// MARK: - 수익 알림 (6128:14024 → 6128:14176)

struct MoneyNoticeScreen: View {
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m

    var body: some View {
        Screen {
            Text("“해외 1인 가구를 위한\n명절 부엌”\n후기를 확인해보세요!").gradHeadline().centerX(m.y(150))
            Img("glow-top").frame(width: 593, height: 593).opacity(0.55).allowsHitTesting(false).at(-100, m.y(290))
            MotionView("money", width: 192.56).centerX(m.y(335))
            PrimaryButton("확인하기", bold: true) { router.go(.reviewNotice) }
        }
    }
}

// MARK: - 첫 수익과 후기 (6074:19646)

struct ReviewNoticeScreen: View {
    @EnvironmentObject private var router: Router

    var body: some View {
        Screen(Color.silver5) {
            Page {
                PageTitle("첫 수익과 후기를\n확인해보세요!", bottom: 12)
                SubOrange("해외 1인 가구를 위한 명절 부엌")
                noticeCard(label: "첫 정산 금액", amount: "50,000원", color: .orange50) {
                    BlockButton(title: "수익 확인하기") { router.go(.revenue) }
                }
                noticeCard(label: "소비자들의 후기", amount: "45개", color: .blue) {
                    ZStack(alignment: .bottom) {
                        RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0xdde2e3)).frame(height: 40).padding(.horizontal, 16).offset(y: 20)
                        RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0xe6eaeb)).frame(height: 40).padding(.horizontal, 8).offset(y: 10)
                        VStack(alignment: .leading, spacing: 12) {
                            Text("해외연습생님의 후기").pd(26, .semibold, lh: 1).foregroundStyle(Color.dark50)
                            Text("해외에서는 한식 해 먹기가 어려웠는데, 최성혜님 덕분에 명절 잡채를 맛있게 만들었어요! 오랜만에 집밥 먹는 기분이었어요!")
                                .pd(26, lh: 1.4).foregroundStyle(Color(hex: 0x475254)).fixedSize(horizontal: false, vertical: true)
                            ChallengeBadge()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 22).padding(.horizontal, 20)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color.silver5))
                        .bordered(.line, radius: 16)
                    }
                    .padding(.bottom, 26)
                    BlockButton(title: "후기 더보기") { router.go(.reviewRead) }
                }
            }
            TopBar(left: .close)
        }
    }

    private func noticeCard<C: View>(label: String, amount: String, color: Color, @ViewBuilder content: () -> C) -> some View {
        VStack(spacing: 14) {
            Text(label).pd(28, .medium, lh: 1).foregroundStyle(Color.dark50)
            Text(amount).pd(44, .bold, lh: 1).foregroundStyle(color).padding(.bottom, 10)
            content()
        }
        .padding(.vertical, 28).padding(.horizontal, 20)
        .cardStyle()
        .padding(.bottom, 16)
    }
}

// MARK: - 후기를 읽어드릴게요 (6074:19679)

private let READ: [(name: String, text: String)] = [
    ("해외연습생님", "해외에서는 한식\n해 먹기가 어려웠는데,\n최성혜님 덕분에\n명절 잡채를 맛있게\n만들었어요!\n오랜만에 집밥 먹는\n기분이었어요!"),
    ("이하은님", "최성혜님의 레시피\n덕분에 혼자서도\n맛있는 명절 잡채를\n만들 수 있었어요!"),
    ("박유미님", "유럽에 살면서 처음으로\n잡채와 갈비찜을 혼자\n만들어봤는데,\n정말 맛있어서 자주\n해먹을 것 같아요!\n노하우 감사합니다!!"),
]

private let READ_INTERVAL = 3.5 // seconds each review card stays before auto-advancing

struct ReviewReadScreen: View {
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m
    @State private var n = 0
    @State private var drag: CGFloat = 0
    @State private var timer: Task<Void, Never>?

    var body: some View {
        Screen(LinearGradient(stops: [.init(color: .orange10, location: -0.07), .init(color: .silver5, location: 0.18)], startPoint: .top, endPoint: .bottom)) {
            Rectangle().fill(.clear)
                .overlay(Rectangle().strokeBorder(Color.orange20, lineWidth: 20).blur(radius: 12))
                .clipped()
                .allowsHitTesting(false)
            Img("read-head").frame(width: 159.07, height: 214).at(116.26, m.y(70))
            VStack(spacing: 0) {
                Text("후기를 읽어드릴게요!").pd(28, .semibold, lh: 1).foregroundStyle(Color.dark50).padding(.bottom, 12)
                Text("해외 1인 가구를 위한 명절 부엌").pd(24, lh: 1).foregroundStyle(Color.orange50).padding(.bottom, 20)
                carousel
                Spacer(minLength: 0)
            }
            .padding(.top, 32)
            .padding(.horizontal, 20)
            .frame(width: 361, height: 569)
            .cardStyle()
            .at(16, m.y(154))
            Img("read-hands").frame(width: 185, height: 39).allowsHitTesting(false).at(103, m.y(129))
            TopBar(style: .clear, peek: false)
            PrimaryButton("다 읽었어", bold: true, bg: .gray48, bottom: m.b(47)) { router.reset(.home) }
        }
        .onAppear { show(0) }
        .onDisappear {
            timer?.cancel()
            Speaker.shared.stop()
        }
    }

    private var carousel: some View {
        let w: CGFloat = 321
        return HStack(spacing: 0) {
            ForEach(READ.indices, id: \.self) { i in
                ZStack(alignment: .top) {
                    RoundedRectangle(cornerRadius: 20).fill(Color.silver5)
                    RoundedRectangle(cornerRadius: 20).strokeBorder(Color.line, lineWidth: 1)
                    Text(READ[i].name).pd(28, .semibold, lh: 1).foregroundStyle(Color.dark50)
                        .padding(.vertical, 9).padding(.horizontal, 15)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color.line))
                        .bordered(Color(hex: 0xc3cdcf), radius: 16)
                        .padding(.top, 23)
                    Text(READ[i].text).pd(30, lh: 1.5).multilineTextAlignment(.center).foregroundStyle(Color(hex: 0x475254))
                        .frame(width: 281).padding(.top, 81)
                }
                .frame(width: w, height: 421)
            }
        }
        .offset(x: -CGFloat(n) * w + drag)
        .frame(width: w, height: 421, alignment: .leading)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { g in
                    timer?.cancel()
                    let dx = g.translation.width
                    // resist past the first/last card
                    let edge = (n == 0 && dx > 0) || (n == READ.count - 1 && dx < 0)
                    drag = edge ? dx / 3 : dx
                }
                .onEnded { g in
                    let dx = g.translation.width
                    let fast = abs(g.predictedEndTranslation.width - dx) > 120
                    let far = abs(dx) > w * 0.2
                    if (fast || far) && dx < 0 && n < READ.count - 1 { show(n + 1) }
                    else if (fast || far) && dx > 0 && n > 0 { show(n - 1) }
                    else if abs(dx) < 5 { show(n + 1 < READ.count ? n + 1 : 0) } // a tap also advances
                    else { snap(); schedule() }
                }
        )
    }

    private func snap() {
        withAnimation(.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.35)) { drag = 0 }
    }

    private func show(_ i: Int) {
        withAnimation(.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.35)) {
            n = (i + READ.count) % READ.count
            drag = 0
        }
        Speaker.shared.speak(READ[n].text.replacingOccurrences(of: "\n", with: " "))
        schedule()
    }

    private func schedule() {
        timer?.cancel()
        timer = Task {
            guard await wait(READ_INTERVAL) else { return }
            show(n + 1)
        }
    }
}
