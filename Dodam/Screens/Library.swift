import SwiftUI

struct ShelfBook {
    let id: String
    let title: String // spine-wide title on the open cover
    let full: String
    let colors: [Color]
    let w: CGFloat
    let rot: Double
}

// shelf order follows the Figma frames 6074:13920 → 6074:14040
let SHELF = [
    ShelfBook(id: "kitchen", title: "해외 1인\n가구를 위한\n명절 부엌", full: "해외 1인 가구를 위한\n명절 부엌",
              colors: [Color(hex: 0x4f7eb9), Color(hex: 0xa4c1e3), Color(hex: 0x759ed0)], w: 28, rot: 0),
    ShelfBook(id: "apple", title: "좋은 사과\n고르는 방법", full: "좋은 사과\n고르는 방법",
              colors: [Color(hex: 0xf77d61), Color(hex: 0xfaaf9d), Color(hex: 0xf77d61)], w: 28, rot: 4),
    ShelfBook(id: "scarf", title: "목도리 모양을\n바꾸는\n실 조임 요령", full: "목도리 모양을 바꾸는\n실 조임 요령",
              colors: [Color(hex: 0x93a1b2), Color(hex: 0xc8d0da), Color(hex: 0x93a1b2)], w: 36, rot: 0),
    ShelfBook(id: "hwarang", title: "화랑대\n숨은 맛집에\n담긴 이야기", full: "화랑대 숨은 맛집에\n담긴 이야기",
              colors: [Color(hex: 0xa88264), Color(hex: 0xcfb29a), Color(hex: 0xa88264)], w: 50, rot: -8),
]

func shelfBook(_ id: String) -> ShelfBook { SHELF.first { $0.id == id } ?? SHELF[0] }

/// book cover: gradient body + darker spine
struct BookCover: View {
    let colors: [Color]
    var spine: CGFloat = 16
    var spineOpacity: Double = 1

    var body: some View {
        ZStack(alignment: .leading) {
            LinearGradient.v([colors[0], colors[1]])
            LinearGradient.v([colors[0], colors[2]])
                .frame(width: spine)
                .overlay(Rectangle().strokeBorder(colors[0].opacity(0.6), lineWidth: 3).blur(radius: 3))
                .clipped()
                .opacity(spineOpacity)
        }
    }
}

// MARK: - 발행한 노하우 / 나의 서재 (6074:13920 ~ 6074:14040)

struct LibraryScreen: View {
    @State private var cur: Int
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m

    init(index: Int) { _cur = State(initialValue: index) }

    var body: some View {
        Screen(LinearGradient(stops: [.init(color: Color(hex: 0xfaf8f5), location: 0.6), .init(color: .white, location: 0.98)], startPoint: .top, endPoint: .bottom)) {
            Text("발행한 노하우").pd(36, .semibold, lh: 1).foregroundStyle(Color.dark50).at(16, m.y(150))
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text("\(SHELF.count)").font(.pd(44, .bold))
                Text("권").font(.pd(24))
            }
            .foregroundStyle(Color.orange50)
            .at(16, m.y(197) - 10)

            HStack(alignment: .bottom, spacing: 8) {
                ForEach(SHELF.indices, id: \.self) { i in book(i) }
            }
            .frame(width: 377, height: 250, alignment: .bottomLeading)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 20).onEnded { g in
                if g.translation.width < -40 && cur < SHELF.count - 1 { select(cur + 1) }
                else if g.translation.width > 40 && cur > 0 { select(cur - 1) }
            })
            .at(16, m.y(298))

            Img("shelf").frame(width: 393, height: 28).at(0, m.y(558))

            Pager(page: cur + 1, total: SHELF.count, onPrev: { select(cur - 1) }, onNext: { select(cur + 1) })
                .frame(width: 362)
                .at(16, m.y(610))

            PrimaryButton("책 보기", bold: true) { router.go(.bookDetail(id: SHELF[cur].id)) }
            TopBar(left: .menu(.library), style: .clear)
        }
    }

    private func select(_ i: Int) {
        withAnimation(.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.45)) { cur = i }
    }

    private func book(_ i: Int) -> some View {
        let b = SHELF[i], open = i == cur
        return Button {
            open ? router.go(.bookDetail(id: b.id)) : select(i)
        } label: {
            ZStack(alignment: .topLeading) {
                BookCover(colors: b.colors, spineOpacity: open ? 1 : 0)
                Text(b.title).pd(30, .semibold, lh: 1.4, tracking: -0.6).foregroundStyle(.white)
                    .fixedSize()
                    .opacity(open ? 1 : 0)
                    .animation(.easeOut(duration: 0.25).delay(open ? 0.2 : 0), value: open)
                    .at(30, 28)
            }
            .frame(width: open ? 204 : b.w, height: 246, alignment: .topLeading)
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: open ? 6 : 12, bottomLeadingRadius: open ? 6 : 12,
                                              bottomTrailingRadius: open ? 16 : 12, topTrailingRadius: open ? 16 : 12))
            .shadow(color: .black.opacity(0.1), radius: 5, y: 5)
            .rotationEffect(.degrees(open ? 0 : b.rot), anchor: .bottom)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 서재 - 상세 (6074:14080 요약 영상, 6074:14113 내용 목차)

struct ContentItem {
    var img = ""
    var title = ""
    var date = "2026.09.01"
    var desc = ""
    var challenge: String?
    var go: Route?
}

/// video thumbnail with a centered title, duration pill and play icon
struct VideoThumb: View {
    let title: String
    let time: String
    var height: CGFloat = 481

    var body: some View {
        ZStack {
            Img("summary").scaledToFill().frame(maxWidth: .infinity).frame(height: height).clipped()
            Color.black.opacity(0.2)
            Text(title).pd(44, .extrabold, lh: 1.4, tracking: -1).foregroundStyle(.white)
                .multilineTextAlignment(.center).fixedSize()
                .shadow(color: .black, radius: 7.5)
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.top, height * 0.37)
            Img("ic-play").frame(width: 63.36, height: 58.14).rotationEffect(.degrees(90))
            TimePill(time: time).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing).padding(16)
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .bordered(Color(hex: 0x9aa3af), radius: 20)
        .background(RoundedRectangle(cornerRadius: 20).fill(.white).shadow(color: .black.opacity(0.1), radius: 5))
    }
}

struct TimePill: View {
    let time: String
    var alpha = 0.6
    var body: some View {
        Text(time).pd(24, lh: 1, tracking: -0.48).foregroundStyle(.white)
            .padding(.vertical, 6).padding(.horizontal, 12)
            .background(RoundedRectangle(cornerRadius: 10).fill(.black.opacity(alpha)))
    }
}

struct ContentCard: View {
    let item: ContentItem
    var withDesc = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                Img(item.img).scaledToFill().frame(width: 321, height: 181).clipShape(RoundedRectangle(cornerRadius: 14))
                    .padding(.bottom, 18)
                Text(item.title).pd(28, .semibold, lh: 1.4, tracking: -0.56).foregroundStyle(Color.dark50).multilineTextAlignment(.leading)
                Text(item.date).pd(22, lh: 1.4, tracking: -0.44).foregroundStyle(Color.silver60).padding(.top, 2)
                if withDesc {
                    // 6074:17478 — coolgray/10 box, 24 medium silver/70
                    Text(item.desc).pd(24, .medium, lh: 1.4).foregroundStyle(Color.silver70).multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(height: 108)
                        .padding(.horizontal, 18)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: 0xf1f3f5)))
                        .padding(.top, 12)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 24)
            .padding(.horizontal, 20)
            .cardStyle()
        }
        .buttonStyle(.dim)
    }
}

struct ChallengeCard: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("도전 과제").pd(24, lh: 1).foregroundStyle(Color.orange50)
                    Text(title).pd(28, .semibold, lh: 1.4).foregroundStyle(Color.dark50).multilineTextAlignment(.leading)
                }
                Spacer()
                Chevron()
            }
            .padding(.leading, 28)
            .padding(.trailing, 20)
            .frame(height: 165)
            .cardStyle()
        }
        .buttonStyle(.dim)
    }
}

private let LIB_CONTENTS = [
    ContentItem(img: "c-storage", title: "혼자 살면 꼭 알아야 할\n식재료 보관법"),
    ContentItem(img: "c-japchae", title: "현지 재료로 잡채 1인분 만들기"),
    ContentItem(challenge: "1인분 원팬 잡채\n만들기"),
    ContentItem(img: "c-galbi", title: "배 대신 사과를 활용한\n갈비찜 1인분 만들기"),
]

struct BookDetailScreen: View {
    let id: String
    @State private var tab: Int
    @EnvironmentObject private var router: Router

    init(id: String, tab: Int) {
        self.id = id
        _tab = State(initialValue: tab)
    }

    var body: some View {
        let book = shelfBook(id)
        Screen(Color.silver5) {
            Page {
                PageTitle(book.full, bottom: 12)
                SegTabs(labels: ["요약 영상", "내용 목차"], selected: $tab).padding(.bottom, 14)
                if tab == 0 {
                    Button { router.go(.videoPlayer(id: book.id)) } label: { VideoThumb(title: book.full, time: "01:34") }
                        .buttonStyle(.dim)
                } else {
                    VStack(spacing: 16) {
                        ForEach(LIB_CONTENTS.indices, id: \.self) { i in
                            let c = LIB_CONTENTS[i]
                            if let ch = c.challenge {
                                ChallengeCard(title: ch) { router.go(.recipe(tab: 1)) }
                            } else {
                                ContentCard(item: c) { router.go(.recipe()) }
                            }
                        }
                    }
                }
            }
            TopBar()
        }
    }
}

// MARK: - 내용 목록 - 상세 (6074:14171 재료 준비, 6074:14230 조리 과정)

struct RecipeStep {
    let img: String
    let time: String
    let title: String
    let text: [String]
}

let INGREDIENTS = ["당면 100g", "얇게 썬 돼지고기/소고기 60g", "양송이버섯 40g", "시금치 30g", "양파 1/2개", "당근 1/4개"]
let SAUCE = ["일반 간장 약 3큰술", "설탕 1/4작은술", "참기름 1.5큰술", "다진 마늘 0.5큰술", "식용유 1큰술", "물 100ml", "참깨 약간"]
let STEPS = [
    RecipeStep(img: "step1", time: "00:21", title: "재료 손질", text: ["양파·당근·양송이버섯과 고기는 가늘게 썰어요.", "시금치는 끓는 물에 약 30초 데친 뒤 찬물에 헹궈 물기를 짜요."]),
    RecipeStep(img: "step2", time: "00:18", title: "고기와 채소 볶기", text: ["팬에 식용유를 조금씩 나눠 두르고 양파·당근·버섯을 각각 볶아 꺼내요.", "고기는 다진 마늘과 함께 속까지 충분히 익혀요."]),
    RecipeStep(img: "step3", time: "00:14", title: "당면에 양념 졸이기", text: ["당면은 포장지에 적힌 시간대로 삶아 물기를 빼요.", "팬에 간장 2.5큰술, 굴소스 대체용 간장 1작은술과 설탕 ¼작은술, 물 100ml를 넣고 당면을 볶듯 졸여요."]),
    RecipeStep(img: "step4", time: "00:16", title: "함께 버무려 완성하기", text: ["국물이 거의 없어지면 볶아둔 고기와 채소, 시금치를 넣어 섞어요.", "불을 끄고 참기름 1.5큰술과 참깨를 넣어 마무리해요."]),
]

struct IngredientRow<Label: View>: View {
    @ViewBuilder let label: () -> Label
    var body: some View {
        label()
            .pd(26, .medium, lh: 1.2)
            .foregroundStyle(Color.dark50)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(RoundedRectangle(cornerRadius: 16).fill(.white))
    }
}

struct SauceBox: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("특제 양념 재료").pd(26, .medium, lh: 1.2).padding(.bottom, 14)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(SAUCE, id: \.self) { Text($0).pd(22, lh: 1.6).foregroundStyle(Color.gray48) }
            }
            .padding(.leading, 4)
            Text("*1큰술 = 15ml, 1작은술 = 5ml").pd(18).foregroundStyle(Color.orange50).padding(.top, 12)
        }
        .foregroundStyle(Color.dark50)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 16).fill(.white))
    }
}

/// step video thumb (321 × 180)
struct StepVideo: View {
    let step: RecipeStep
    var showTime = true

    var body: some View {
        ZStack {
            Img(step.img).scaledToFill().frame(width: 321, height: 180).clipped()
            Color.black.opacity(0.2)
            if showTime {
                Img("ic-play-sm").frame(width: 55.54, height: 51.41).rotationEffect(.degrees(90))
                TimePill(time: step.time, alpha: 0.4)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .padding(.trailing, 20).padding(.bottom, 14)
            }
        }
        .frame(width: 321, height: 180)
        .background(Color(hex: 0xc5cbd3))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct StepNo: View {
    let n: Int
    var body: some View {
        Text("\(n)단계").pd(26, .medium, lh: 1, tracking: -0.52).foregroundStyle(Color.orange50)
            .padding(.vertical, 10).padding(.horizontal, 18)
            .background(RoundedRectangle(cornerRadius: 14).fill(Color.orange10))
    }
}

struct StepCard: View {
    let index: Int
    let step: RecipeStep
    let onVideo: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: onVideo) { StepVideo(step: step) }.buttonStyle(.dim).padding(.bottom, 12)
            StepNo(n: index + 1)
            Text(step.title).pd(28, .semibold, lh: 1, tracking: -0.56)
            ForEach(step.text, id: \.self) { Text($0).pd(24, lh: 1.4, tracking: -0.48).fixedSize(horizontal: false, vertical: true) }
        }
        .foregroundStyle(Color.dark50)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 28)
        .padding(.horizontal, 20)
        .cardStyle()
    }
}

struct RecipeScreen: View {
    @State private var tab: Int
    @EnvironmentObject private var router: Router

    init(tab: Int) { _tab = State(initialValue: tab) }

    var body: some View {
        Screen(Color.silver5) {
            Page {
                Text("해외 1인 가구를 위한 명절 부엌").pd(24, lh: 1).foregroundStyle(Color.orange50).padding(.bottom, 12)
                PageTitle("현지 재료로\n잡채 1인분 만들기", bottom: 12)
                SegTabs(labels: ["재료 준비", "조리 과정"], selected: $tab).padding(.bottom, 14)
                if tab == 0 {
                    VStack(spacing: 8) {
                        ForEach(INGREDIENTS, id: \.self) { i in IngredientRow { Text(i) } }
                        SauceBox()
                    }
                } else {
                    VStack(spacing: 18) {
                        ForEach(STEPS.indices, id: \.self) { i in
                            StepCard(index: i, step: STEPS[i]) { router.go(.videoPlayer(step: i)) }
                        }
                    }
                }
            }
            TopBar()
        }
    }
}

// MARK: - 서재 - 상세(요약 영상) 재생 (6074:16228)

struct VideoPlayerScreen: View {
    let id: String
    let step: Int?
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m
    @State private var t = 0
    @State private var playing = false

    private let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        let book = shelfBook(id)
        let s = step.map { STEPS[$0] }
        let total = s.map { Int($0.time.suffix(2)) ?? 20 } ?? 94
        Screen(Color.dark50) {
            Button { router.back() } label: { Img("ic-chevron-left-white").frame(width: 48, height: 48) }
                .at(20, m.y(74))
            Button { playing.toggle() } label: {
                ZStack {
                    Img(s?.img ?? "summary").scaledToFill().frame(width: 393, height: 393).clipped()
                    if s == nil {
                        Text(book.full).pd(44, .extrabold, lh: 1.4, tracking: -1).foregroundStyle(.white)
                            .multilineTextAlignment(.center).fixedSize()
                            .shadow(color: .black, radius: 7.5)
                            .frame(maxHeight: .infinity, alignment: .top).padding(.top, 393 * 0.32)
                            .opacity(playing ? 0 : 1)
                    }
                    Img("ic-play").frame(width: 63.36, height: 58.14).rotationEffect(.degrees(90)).opacity(playing ? 0 : 1)
                }
                .frame(width: 393, height: 393)
                .animation(.easeOut(duration: 0.2), value: playing)
            }
            .buttonStyle(.plain)
            .at(0, m.y(122))

            ZStack(alignment: .leading) {
                Capsule().fill(.white.opacity(0.2))
                Capsule().fill(Color.orange50).frame(width: 361 * CGFloat(t) / CGFloat(total))
                    .animation(.linear(duration: 1), value: t)
            }
            .frame(width: 361, height: 6)
            .at(16, m.y(560))

            HStack {
                Text(fmt(t))
                Spacer()
                Text(s?.time ?? "01:34")
            }
            .pd(22).foregroundStyle(Color.dark20).monospacedDigit()
            .frame(width: 361)
            .at(16, m.y(580))

            if let s, let step {
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(step + 1)단계 · \(s.title)").pd(28, .bold, lh: 1.5).foregroundStyle(.white)
                    Text(s.text[0]).pd(24, lh: 1.5).foregroundStyle(Color.dark10).fixedSize(horizontal: false, vertical: true)
                }
                .frame(width: 361, alignment: .leading)
                .at(16, m.y(640))
            }
        }
        .onReceive(tick) { _ in
            guard playing else { return }
            t = min(total, t + 1)
            if t == total {
                playing = false
                t = 0
            }
        }
    }

    private func fmt(_ x: Int) -> String { String(format: "%02d:%02d", x / 60, x % 60) }
}
