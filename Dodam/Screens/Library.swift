import SwiftUI
import AVKit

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
            if open {
                router.go(.bookDetail(id: b.id))
            } else {
                select(i)
            }
        } label: {
            ZStack(alignment: .topLeading) {
                BookCover(colors: b.colors, spineOpacity: open ? 1 : 0)
                Text(b.title).pd(30, .semibold, lh: 1.4, tracking: -0.6).foregroundStyle(.white)
                    .fixedSize()
                    .opacity(open ? 1 : 0)
                    .animation(.easeOut(duration: 0.25).delay(open ? 0.2 : 0), value: open)
                    .at(30, 28)
            }
            .frame(width: open ? 232 : b.w, height: 246, alignment: .topLeading)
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
    var id = ""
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
    var videoName: String = "요약영상"
    var height: CGFloat = 481

    var body: some View {
        Color.clear
            .frame(height: height)
            .overlay {
                Image("summary_thumb")
                    .resizable()
                    .scaledToFill()
            }
            .overlay {
                Color.black.opacity(0.2)
            }
            .overlay(alignment: .top) {
                Text(title).pd(44, .extrabold, lh: 1.4, tracking: -1).foregroundStyle(.white)
                    .multilineTextAlignment(.center).fixedSize()
                    .shadow(color: .black, radius: 7.5)
                    .padding(.top, height * 0.37)
            }
            .overlay {
                Img("ic-play").frame(width: 63.36, height: 58.14).rotationEffect(.degrees(90))
            }
            .overlay(alignment: .bottomTrailing) {
                TimePill(time: videoDuration(for: videoName, fallback: time)).padding(16)
            }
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

struct VideoThumbFromAsset: View {
    let videoName: String
    let fallback: String
    @State private var image: UIImage? = nil

    var body: some View {
        Group {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
            } else {
                Img(fallback)
            }
        }
        .onAppear {
            DispatchQueue.global(qos: .userInitiated).async {
                guard let path = Bundle.main.path(forResource: videoName, ofType: "mp4") ?? Bundle.main.path(forResource: videoName, ofType: "mov") else { return }
                let asset = AVAsset(url: URL(fileURLWithPath: path))
                let generator = AVAssetImageGenerator(asset: asset)
                generator.appliesPreferredTrackTransform = true
                generator.requestedTimeToleranceBefore = .zero
                generator.requestedTimeToleranceAfter = .zero
                
                let duration = asset.duration
                let time = CMTimeSubtract(duration, CMTime(value: 1, timescale: 600))
                let targetTime = duration.seconds > 0 ? time : .zero
                var actualTime = CMTime.zero
                if let cgImage = try? generator.copyCGImage(at: targetTime, actualTime: &actualTime) {
                    let uiImage = UIImage(cgImage: cgImage)
                    DispatchQueue.main.async {
                        self.image = uiImage
                    }
                }
            }
        }
    }
}

struct ContentCard: View {
    let item: ContentItem
    var withDesc = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                if item.id == "storage" {
                    VideoThumbFromAsset(videoName: "쪽파3", fallback: item.img)
                        .scaledToFill().frame(width: 321, height: 181).clipShape(RoundedRectangle(cornerRadius: 14))
                        .padding(.bottom, 18)
                } else {
                    Img(item.img).scaledToFill().frame(width: 321, height: 181).clipShape(RoundedRectangle(cornerRadius: 14))
                        .padding(.bottom, 18)
                }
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
    ContentItem(id: "storage", img: "c-storage", title: "혼자 살면 꼭 알아야 할\n쪽파 보관법"),
    ContentItem(id: "japchae", img: "c-japchae", title: "현지 재료로 잡채 1인분 만들기"),
    ContentItem(id: "challenge", challenge: "1인분 원팬 잡채\n만들기"),
    ContentItem(id: "galbi", img: "c-galbi", title: "배 대신 사과를 활용한\n갈비찜 1인분 만들기"),
]

private let LIB_CONTENTS_APPLE = [
    ContentItem(id: "apple-1", img: "apple_pick", title: "1. 꼭지와 껍질 색으로\n당도 구별하기"),
    ContentItem(id: "apple-2", img: "cooking", title: "2. 두드려 보고 무게감으로\n과즙 확인하기"),
    ContentItem(id: "apple-3", img: "c-galbi", title: "3. 아삭함을 오래 지키는\n사과 냉장 보관법"),
]

private let LIB_CONTENTS_SCARF = [
    ContentItem(id: "scarf-1", img: "c-storage", title: "콧수마다 균일한 텐션으로\n실 잡는 법"),
    ContentItem(id: "scarf-2", img: "cooking", title: "양 끝단이 말리지 않게\n코 조임 조절하기"),
    ContentItem(id: "scarf-3", img: "c-galbi", title: "겉뜨기·안뜨기 전환 시\n느슨함 방지 요령"),
]

private let LIB_CONTENTS_HWARANG = [
    ContentItem(id: "hwarang-1", img: "c-storage", title: "화랑대 철길 옆\n오래된 국수 노포"),
    ContentItem(id: "hwarang-2", img: "cooking", title: "골목 끝에서 만난\n수제 손만두 이야기"),
    ContentItem(id: "hwarang-3", img: "c-galbi", title: "옛 역사의 정취가 담긴\n로스터리 카페 산책"),
]

struct BookDetailScreen: View {
    let id: String
    @State private var tab: Int
    @EnvironmentObject private var router: Router

    init(id: String, tab: Int = 0) {
        self.id = id
        _tab = State(initialValue: tab)
    }

    var body: some View {
        let book = shelfBook(id)
        let contents = id == "apple" ? LIB_CONTENTS_APPLE : (id == "scarf" ? LIB_CONTENTS_SCARF : (id == "hwarang" ? LIB_CONTENTS_HWARANG : LIB_CONTENTS))
        Screen(Color.silver5) {
            Page {
                PageTitle(book.full, bottom: 12)
                SegTabs(labels: ["요약 영상", "내용 목차"], selected: $tab).padding(.bottom, 14)
                if tab == 0 {
                    Button { router.go(.videoPlayer(id: book.id)) } label: { VideoThumb(title: book.full, time: "01:34") }
                        .buttonStyle(.dim)
                } else {
                    VStack(spacing: 16) {
                        ForEach(contents.indices, id: \.self) { i in
                            let c = contents[i]
                            if let ch = c.challenge {
                                ChallengeCard(title: ch) {
                                    AppState.shared.selectedRecipeId = "japchae"
                                    router.go(.recipe(tab: 1))
                                }
                            } else {
                                ContentCard(item: c) {
                                    AppState.shared.selectedRecipeId = c.id
                                    router.go(.recipe())
                                }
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

struct RecipeContent {
    let category: String
    let title: String
    let ingredients: [String]
    let sauce: [String]?
    let steps: [RecipeStep]
}

let RECIPE_DATA: [String: RecipeContent] = [
    "storage": RecipeContent(
        category: "해외 1인 가구를 위한 명절 부엌",
        title: "혼자 살면 꼭 알아야 할\n쪽파 보관법",
        ingredients: ["쪽파", "칼", "도마", "밀폐용기", "키친타월"],
        sauce: nil,
        steps: [
            RecipeStep(img: "쪽파1", time: "00:06", title: "손질하기", text: [
                "생으로 무침이나 고명에 싱싱하게 쓰고 싶을 때 추천하는 1~2주 냉장 보관법입니다.",
                "시든 잎은 떼고 흙만 가볍게 털어냅니다.",
                "보관 기간을 늘리려면 씻지 않은 상태로 보관하는 것이 좋지만, 씻을 경우 물기를 완전히 말려야 오래 갑니다."
            ]),
            RecipeStep(img: "쪽파2", time: "00:04", title: "크기 맞추기", text: [
                "밀폐용기 길이에 맞춰 뿌리와 잎 부분을 적당한 크기로 썰어줍니다.",
                "통째로 넣어도 되지만, 미리 썰어두면 요리할 때 바로 꺼내 쓰기 편합니다."
            ]),
            RecipeStep(img: "쪽파3", time: "00:30", title: "키친타월 깔기", text: [
                "용기 바닥에 키친타월을 두툼하게 깔고 파를 나란히 넣은 뒤, 위에도 한 장 더 덮어 뚜껑을 닫습니다.",
                "💡 핵심 팁: 키친타월이 파의 습기를 흡수해 짓무르는 것을 막아줍니다."
            ]),
        ]
    ),
    "japchae": RecipeContent(
        category: "해외 1인 가구를 위한 명절 부엌",
        title: "현지 재료로\n잡채 1인분 만들기",
        ingredients: ["당면 100g", "얇게 썬 돼지고기/소고기 60g", "양송이버섯 40g", "시금치 30g", "양파 1/2개", "당근 1/4개"],
        sauce: ["일반 간장 약 3큰술", "설탕 1/4작은술", "참기름 1.5큰술", "다진 마늘 0.5큰술", "식용유 1큰술", "물 100ml", "참깨 약간"],
        steps: [
            RecipeStep(img: "잡채1+잡채1-2", time: "00:21", title: "재료 손질", text: ["양파·당근·양송이버섯과 고기는 가늘게 썰어요.", "시금치는 끓는 물에 약 30초 데친 뒤 찬물에 헹궈 물기를 짜요."]),
            RecipeStep(img: "잡채2", time: "00:18", title: "고기와 채소 볶기", text: ["팬에 식용유를 조금씩 나눠 두르고 양파·당근·버섯을 각각 볶아 꺼내요.", "고기는 다진 마늘과 함께 속까지 충분히 익혀요."]),
            RecipeStep(img: "잡채3", time: "00:14", title: "당면에 양념 졸이기", text: ["당면은 포장지에 적힌 시간대로 삶아 물기를 빼요.", "팬에 간장 2.5큰술, 굴소스 대체용 간장 1작은술과 설탕 ¼작은술, 물 100ml를 넣고 당면을 볶듯 졸여요."]),
            RecipeStep(img: "잡채4", time: "00:16", title: "함께 버무려 완성하기", text: ["국물이 거의 없어지면 볶아둔 고기와 채소, 시금치를 넣어 섞어요.", "불을 끄고 참기름 1.5큰술과 참깨를 넣어 마무리해요."]),
        ]
    ),
    "galbi": RecipeContent(
        category: "해외 1인 가구를 위한 명절 부엌",
        title: "배 대신 사과를 활용한\n갈비찜 1인분 만들기",
        ingredients: ["소갈비 300g", "사과 1/2개", "무 50g", "당근 1/3개", "표고버섯 2개", "대파 1/2대"],
        sauce: ["간장 4큰술", "사과즙(간 사과) 3큰술", "설탕 1.5큰술", "다진 마늘 1큰술", "맛술 1큰술", "참기름 1큰술", "후추 약간"],
        steps: [
            RecipeStep(img: "갈비1", time: "00:25", title: "핏물 제거 및 재료 손질", text: ["소갈비는 찬물에 30분 정도 담가 핏물을 빼고 끓는 물에 살짝 데쳐요.", "사과는 강판에 갈고 무와 당근은 한입 크기로 썰어 모서리를 둥글게 깎아요."]),
            RecipeStep(img: "c-galbi", time: "00:20", title: "양념에 재우기", text: ["간장, 갈아놓은 사과, 설탕, 마늘 등을 섞어 양념장을 만들어요.", "데친 갈비에 양념을 골고루 버무려 20분 정도 재워둡니다."]),
            RecipeStep(img: "c-galbi", time: "00:35", title: "고기와 채소 졸이기", text: ["냄비에 갈비와 물 200ml를 넣고 끓이다가 무, 당근을 넣고 중불에서 졸여요.", "국물이 자작해지면 대파를 넣고 참기름을 둘러 마무리해요."]),
        ]
    ),
    "apple-1": RecipeContent(
        category: "좋은 사과 고르는 방법",
        title: "꼭지와 껍질 색으로\n당도 구별하기",
        ingredients: ["싱싱한 사과 선별 기준표", "밝은 햇빛 또는 조명 아래 사과 관찰"],
        sauce: nil,
        steps: [
            RecipeStep(img: "apple_pick", time: "00:30", title: "꼭지 상태 확인하기", text: ["꼭지가 싱싱하고 푸른빛이 돌며 마르지 않은 것이 갓 수확한 사과입니다.", "꼭지 부분이 시들거나 빠져 있는 것은 피하는 것이 좋습니다."]),
            RecipeStep(img: "step1", time: "00:45", title: "껍질 색과 질감 살피기", text: ["전체적으로 붉은빛이 선명하게 돌며 꼭지 반대편(아랫부분)이 노르스름한 색을 띠는 것이 달고 맛있습니다.", "거칠거칠한 느낌(점박이 점이 선명한 것)이 있는 사과가 당도가 높습니다."]),
        ]
    ),
    "apple-2": RecipeContent(
        category: "좋은 사과 고르는 방법",
        title: "두드려 보고 무게감으로\n과즙 확인하기",
        ingredients: ["사과 1~2개"],
        sauce: nil,
        steps: [
            RecipeStep(img: "step2", time: "00:20", title: "손으로 가볍게 두드려 보기", text: ["손가락으로 사과를 튕겨 보았을 때 맑고 청명한 소리가 나는 것이 속이 꽉 찬 사과입니다.", "탁한 소리가 나는 것은 수분이 빠졌거나 푸석할 수 있습니다."]),
            RecipeStep(img: "cooking", time: "00:30", title: "크기에 비해 묵직한 무게감 느끼기", text: ["비슷한 크기의 사과를 양손에 들었을 때 더 묵직하게 느껴지는 것이 과즙이 풍부합니다."]),
        ]
    ),
    "apple-3": RecipeContent(
        category: "좋은 사과 고르는 방법",
        title: "아삭함을 오래 지키는\n사과 냉장 보관법",
        ingredients: ["식용랩 또는 위생 비닐백", "키친타월"],
        sauce: nil,
        steps: [
            RecipeStep(img: "step3", time: "00:30", title: "사과 개별 밀봉 포장하기", text: ["사과에서 나오는 에틸렌 가스가 다른 과일을 상하게 할 수 있으므로 개별로 랩이나 비닐에 밀봉합니다.", "공기가 통하지 않게 꽉 묶어주는 것이 핵심입니다."]),
            RecipeStep(img: "c-galbi", time: "00:45", title: "김치냉장고 또는 냉장실 단독 보관", text: ["온도 변화가 적은 김치냉장고나 냉장실 과일 채소 칸에 따로 보관하면 아삭함이 몇 주간 유지됩니다."]),
        ]
    ),
    "scarf-1": RecipeContent(
        category: "목도리 모양을 바꾸는 실 조임 요령",
        title: "콧수마다 균일한 텐션으로\n실 잡는 법",
        ingredients: ["뜨개실 (울 또는 면 혼방사)", "대바늘 (적정 호수)", "단수링"],
        sauce: nil,
        steps: [
            RecipeStep(img: "c-storage", time: "00:30", title: "실 감기 및 검지 손가락 걸치기", text: ["실의 끝을 여유 있게 남기고 검지 손가락에 가볍게 한 번 감아 텐션을 유지합니다.", "너무 강하게 당기면 코가 뻑뻑해지므로 손가락 힘을 빼고 일정한 간격을 유지하세요."]),
            RecipeStep(img: "step1", time: "00:45", title: "첫 코와 다음 코 간격 일정하게 유지하기", text: ["바늘에 코를 걸 때 손가락으로 실을 잡는 위치를 일정하게 유지하여 콧수마다 크기가 같도록 합니다.", "연습을 통해 일정한 장력을 몸에 익히는 것이 중요합니다."]),
        ]
    ),
    "scarf-2": RecipeContent(
        category: "목도리 모양을 바꾸는 실 조임 요령",
        title: "양 끝단이 말리지 않게\n코 조임 조절하기",
        ingredients: ["뜨개실", "대바늘", "돗바늘"],
        sauce: nil,
        steps: [
            RecipeStep(img: "step2", time: "00:25", title: "가장자리 코(테두리 코) 느슨하게 처리하기", text: ["시작과 끝의 1~2코는 일반 코보다 살짝 여유 있게(느슨하게) 떠서 말림 현상을 방지합니다.", "가장자리 실을 너무 팽팽하게 당기면 목도리 양쪽이 안으로 말려 들어갑니다."]),
            RecipeStep(img: "cooking", time: "00:35", title: "단 끝 처리 및 마무리 요령", text: ["마지막 단을 코막음할 때도 평소보다 바늘 하나 정도 굵은 느낌으로 여유 있게 코를 닫아줍니다."]),
        ]
    ),
    "scarf-3": RecipeContent(
        category: "목도리 모양을 바꾸는 실 조임 요령",
        title: "겉뜨기·안뜨기 전환 시\n느슨함 방지 요령",
        ingredients: ["뜨개실", "대바늘", "단수링"],
        sauce: nil,
        steps: [
            RecipeStep(img: "step3", time: "00:30", title: "실을 앞으로 넘길 때 장력 유지하기", text: ["겉뜨기에서 안뜨기로, 또는 안뜨기에서 겉뜨기로 넘어갈 때 실을 바늘 사이로 옮기면서 생기는 여유분을 살짝 잡아당겨 줍니다.", "이 전환 구간에서 실이 풀려 구멍이 생기거나 느슨해지는 것을 방지할 수 있습니다."]),
            RecipeStep(img: "c-galbi", time: "00:40", title: "전환 부위 코 모양 정돈하기", text: ["몇 코를 뜬 뒤 이전 전환 부위의 코를 손가락으로 가볍게 밀어 정돈하여 전체적인 폭이 일정하게 유지되도록 합니다."]),
        ]
    ),
    "hwarang-1": RecipeContent(
        category: "화랑대 숨은 맛집에 담긴 이야기",
        title: "화랑대 철길 옆\n오래된 국수 노포",
        ingredients: [
            "위치: 서울 노원구 공릉동 (화랑대역 구 역사 인근)",
            "대표 메뉴: 진한 멸치국수, 비빔국수",
            "영업 시간: 11:00 ~ 20:00 (브레이크타임 15:00 ~ 17:00)",
            "방문 팁: 경춘선숲길 산책과 함께 방문하기 좋으며, 주말 점심에는 대기가 있을 수 있습니다."
        ],
        sauce: nil,
        steps: [
            RecipeStep(img: "c-storage", time: "05분", title: "화랑대역 구 역사에서 출발하기", text: ["경춘선숲길 화랑대역 구 역사 전시관 구경 후 철길 산책로를 따라 도보 3분 이동합니다.", "옛 철길의 풍경을 즐기며 걷기 좋은 코스입니다."]),
            RecipeStep(img: "cooking", time: "30분", title: "담백한 멸치국수 맛보기", text: ["시간을 두고 우려낸 깊고 진한 육수의 국수와 직접 담근 김치를 맛보세요.", "창가 자리에 앉으면 철길 풍경이 한눈에 들어옵니다."]),
        ]
    ),
    "hwarang-2": RecipeContent(
        category: "화랑대 숨은 맛집에 담긴 이야기",
        title: "골목 끝에서 만난\n수제 손만두 이야기",
        ingredients: [
            "위치: 화랑대역 인근 주택가 골목 끝",
            "대표 메뉴: 고기 만두국, 찐만두, 칼만두",
            "특징: 매일 아침 직접 빚는 얇은 피와 풍부한 육즙",
            "방문 팁: 재료 소진 시 조기 마감되므로 이른 시간 방문을 추천합니다."
        ],
        sauce: nil,
        steps: [
            RecipeStep(img: "step1", time: "10분", title: "주택가 골목길 산책하기", text: ["한적한 주택가 골목 사이에 숨겨진 아기자기한 상점들을 구경하며 찾아갑니다.", "간판이 작으니 골목 입구의 안내판을 참고하세요."]),
            RecipeStep(img: "step2", time: "25분", title: "따뜻한 수제 만두 즐기기", text: ["얇은 만두피 속 가득 찬 소의 담백한 맛과 깔끔한 만두국의 조화를 즐겨보세요."]),
        ]
    ),
    "hwarang-3": RecipeContent(
        category: "화랑대 숨은 맛집에 담긴 이야기",
        title: "옛 역사의 정취가 담긴\n로스터리 카페 산책",
        ingredients: [
            "위치: 경춘선숲길 카페거리 내",
            "대표 메뉴: 하우스 블렌드 필터 커피, 수제 바닐라 라떼",
            "특징: 붉은 벽돌과 빈티지 가구로 꾸며진 아늑한 공간",
            "방문 팁: 야외 테라스석에서는 반려동물 동반이 가능합니다."
        ],
        sauce: nil,
        steps: [
            RecipeStep(img: "step3", time: "15분", title: "빈티지 공간 감상하기", text: ["오래된 건물을 리모델링하여 옛 정취와 현대적 감성이 어우러진 공간입니다.", "창밖으로 보이는 초록빛 나무들과 철길 산책로가 아름답습니다."]),
            RecipeStep(img: "c-galbi", time: "40분", title: "향긋한 커피와 여유 즐기기", text: ["직접 로스팅한 원두로 내린 향긋한 커피와 함께 산책의 피로를 녹여보세요."]),
        ]
    )
]

func recipeData(_ id: String) -> RecipeContent { RECIPE_DATA[id] ?? RECIPE_DATA["japchae"]! }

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
    let sauce: [String]
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("특제 양념 재료").pd(26, .medium, lh: 1.2).padding(.bottom, 14)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(sauce, id: \.self) { Text($0).pd(22, lh: 1.6).foregroundStyle(Color.gray48) }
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

// MARK: - Video Composition Helpers

private func videoAsset(for img: String) -> AVAsset? {
    let components = img.components(separatedBy: "+")
    if components.count > 1 {
        let composition = AVMutableComposition()
        guard let videoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid),
              let audioTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
            return nil
        }
        var currentTime = CMTime.zero
        for compName in components {
            let trimmed = compName.trimmingCharacters(in: .whitespaces)
            guard let url = Bundle.main.url(forResource: trimmed, withExtension: "mp4") ?? Bundle.main.url(forResource: trimmed, withExtension: "mov") else {
                continue
            }
            let asset = AVURLAsset(url: url)
            let duration = asset.duration
            let timeRange = CMTimeRange(start: .zero, duration: duration)
            do {
                if let assetVideoTrack = asset.tracks(withMediaType: .video).first {
                    try videoTrack.insertTimeRange(timeRange, of: assetVideoTrack, at: currentTime)
                }
                if let assetAudioTrack = asset.tracks(withMediaType: .audio).first {
                    try audioTrack.insertTimeRange(timeRange, of: assetAudioTrack, at: currentTime)
                }
            } catch {
                // Ignore insertion errors
            }
            currentTime = CMTimeAdd(currentTime, duration)
        }
        return composition.duration.seconds > 0 ? composition : nil
    } else {
        guard let url = Bundle.main.url(forResource: img, withExtension: "mp4") ?? Bundle.main.url(forResource: img, withExtension: "mov") else {
            return nil
        }
        return AVURLAsset(url: url)
    }
}

private func thumbnailImage(for img: String) -> UIImage? {
    let firstPart = img.components(separatedBy: "+").first?.trimmingCharacters(in: .whitespaces) ?? img
    guard let url = Bundle.main.url(forResource: firstPart, withExtension: "mp4") ?? Bundle.main.url(forResource: firstPart, withExtension: "mov") else {
        return nil
    }
    let asset = AVURLAsset(url: url)
    let generator = AVAssetImageGenerator(asset: asset)
    generator.appliesPreferredTrackTransform = true
    generator.requestedTimeToleranceBefore = CMTime(seconds: 0.05, preferredTimescale: 600)
    generator.requestedTimeToleranceAfter = CMTime(seconds: 0.5, preferredTimescale: 600)
    do {
        let cgImage = try generator.copyCGImage(at: CMTime(seconds: 0.1, preferredTimescale: 600), actualTime: nil)
        return UIImage(cgImage: cgImage)
    } catch {
        return nil
    }
}


private func resolvedVideoName(for step: RecipeStep) -> String {
    if step.title == "핏물 제거 및 재료 손질" { return "갈비1" }
    if step.title == "양념에 재우기" { return "갈비2" }
    if step.title == "고기와 채소 졸이기" { return "갈비3" }
    if step.title == "핏물 제거 및 재료 손질" { return "갈비1" }
    if step.title.contains("양념") || step.title.contains("재우기") || step.title.contains("익히기") {
        return "갈비2"
    }
    return step.img
}

private func resolvedVideoName(forStepIndex idx: Int?) -> String {
    guard let idx = idx else { return "요약영상" }
    let steps = recipeData(AppState.shared.selectedRecipeId).steps
    guard steps.indices.contains(idx) else { return "요약영상" }
    return resolvedVideoName(for: steps[idx])
}

private func videoDuration(for img: String, fallback: String) -> String {
    let sec = videoDurationSeconds(for: img, fallback: -1)
    if sec > 0 {
        let total = Int(sec.rounded())
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
    return fallback
}

private func videoDurationSeconds(for img: String, fallback: Double = 4.0) -> Double {
    if img == "요약영상" { return 50.0 }
    guard let url = Bundle.main.url(forResource: img, withExtension: "mp4") else { return fallback }
    let seconds = CMTimeGetSeconds(AVURLAsset(url: url).duration)
    return (seconds.isFinite && seconds > 0) ? seconds : fallback
}

/// step video thumb (321 × 180)
struct StepVideo: View {
    let step: RecipeStep
    var showTime = true

    private var videoThumbnail: UIImage? {
        thumbnailImage(for: resolvedVideoName(for: step))
    }

    private var videoDurationString: String {
        videoDuration(for: resolvedVideoName(for: step), fallback: step.time)
    }

    var body: some View {
        ZStack {
            if let uiImage = videoThumbnail {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 321, height: 180)
                    .clipped()
            } else {
                if let thumb = thumbnailImage(for: resolvedVideoName(for: step)) {
                    Image(uiImage: thumb).resizable().scaledToFill()
                } else {
                    Img(resolvedVideoName(for: step)).scaledToFill().frame(width: 321, height: 180).clipped()
                }
            }
            Color.black.opacity(0.2)
            if showTime {
                Img("ic-play-sm").frame(width: 55.54, height: 51.41).rotationEffect(.degrees(90))
                TimePill(time: videoDurationString, alpha: 0.4)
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
        let recipeId = AppState.shared.selectedRecipeId
        let data = recipeData(recipeId)
        Screen(Color.silver5) {
            Page {
                Text(data.category).pd(24, lh: 1).foregroundStyle(Color.orange50).padding(.bottom, 12)
                PageTitle(data.title, bottom: 12)
                let labels = recipeId.hasPrefix("hwarang") ? ["방문 팁", "탐방 코스"] : (["japchae", "galbi"].contains(recipeId) ? ["재료 준비", "조리 과정"] : (recipeId == "storage" ? ["준비물", "보관 단계"] : ["준비물", "진행 과정"]))
                SegTabs(labels: labels, selected: $tab).padding(.bottom, 14)
                if tab == 0 {
                    VStack(spacing: 8) {
                        ForEach(data.ingredients, id: \.self) { i in IngredientRow { Text(i) } }
                        if let sauce = data.sauce {
                            SauceBox(sauce: sauce)
                        }
                    }
                } else {
                    VStack(spacing: 18) {
                        ForEach(data.steps.indices, id: \.self) { i in
                            StepCard(index: i, step: data.steps[i]) { router.go(.videoPlayer(step: i)) }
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
    @State private var currentTime: Double = 0
    @State private var playing = false
    @State private var player: AVPlayer?
    @State private var timeObserverToken: Any?

    init(id: String, step: Int?) {
        self.id = id
        self.step = step
        let data = recipeData(AppState.shared.selectedRecipeId)
        let name = resolvedVideoName(forStepIndex: step)
        let asset = videoAsset(for: name)
        let item = asset.map { AVPlayerItem(asset: $0) }
        _player = State(initialValue: item.map { AVPlayer(playerItem: $0) })
    }

    private var totalDurationSeconds: Double {
        let targetName = resolvedVideoName(forStepIndex: step)
        return videoDurationSeconds(for: targetName, fallback: 50.0)
    }

    var body: some View {
        let book = shelfBook(id)
        let data = recipeData(AppState.shared.selectedRecipeId)
        let s = step.map { data.steps[$0] }
        let total = totalDurationSeconds
        Screen(Color.dark50) {
            if s == nil {
                // 요약 영상: 자동 가로 전체화면 모드 (852 x 393 회전 배치)
                ZStack {
                    Button {
                        playing.toggle()
                        if playing {
                            player?.play()
                        } else {
                            player?.pause()
                        }
                    } label: {
                        ZStack {
                            if let player = player {
                                VideoPlayer(player: player)
                                    .disabled(true)
                                    .frame(width: 852, height: 393)
                                if !playing && currentTime == 0 {
                                    Image("summary_thumb")
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 852, height: 393)
                                        .clipped()
                                }
                            } else {
                                Image("summary_thumb")
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 852, height: 393)
                                    .clipped()
                            }
                            if !playing {
                                Color.black.opacity(0.25)
                                Text(book.full).pd(40, .extrabold, lh: 1.3, tracking: -1).foregroundStyle(.white)
                                    .multilineTextAlignment(.center)
                                    .shadow(color: .black, radius: 7.5)
                                    .padding(.bottom, 120)
                                Img("ic-play").frame(width: 63.36, height: 58.14).rotationEffect(.degrees(90))
                            }
                        }
                        .frame(width: 852, height: 393)
                        .animation(.easeOut(duration: 0.2), value: playing)
                    }
                    .buttonStyle(.plain)

                    // 상단 뒤로가기 버튼 (가로 기준 좌측 상단)
                    VStack {
                        HStack {
                            Button {
                                player?.pause()
                                router.back()
                            } label: {
                                Img("ic-chevron-left-white")
                                    .frame(width: 48, height: 48)
                                    .background(Circle().fill(.black.opacity(0.45)))
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            Spacer()
                        }
                        .padding(.horizontal, 54)
                        .padding(.top, 20)

                        Spacer()

                        // 하단 재생 진행바 및 시간 (가로 기준 하단 전체)
                        VStack(spacing: 8) {
                            ZStack(alignment: .leading) {
                                Capsule().fill(.white.opacity(0.3))
                                Capsule().fill(Color.orange50).frame(width: 744 * CGFloat(min(1.0, currentTime / max(0.1, total))))
                            }
                            .frame(width: 744, height: 6)

                            HStack {
                                Text(fmt(currentTime))
                                Spacer()
                                Text(fmt(total))
                            }
                            .pd(20).foregroundStyle(.white).monospacedDigit()
                            .frame(width: 744)
                        }
                        .padding(.bottom, 22)
                        .background(
                            LinearGradient(colors: [.clear, .black.opacity(0.65)], startPoint: .top, endPoint: .bottom)
                        )
                    }
                    .frame(width: 852, height: 393)
                }
                .frame(width: 852, height: 393)
                .rotationEffect(.degrees(90))
                .frame(width: 393, height: 852)
                .at(0, 0)
            } else {
                Button { router.back() } label: {
                    Img("ic-chevron-left-white")
                        .frame(width: 48, height: 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .at(20, m.y(74))
                .zIndex(10)
                Button {
                    playing.toggle()
                    if playing {
                        player?.play()
                    } else {
                        player?.pause()
                    }
                } label: {
                    ZStack {
                        if let player = player {
                            VideoPlayer(player: player)
                                .disabled(true)
                                .frame(width: 393, height: 393)
                        } else {
                            if let uiImage = thumbnailImage(for: resolvedVideoName(forStepIndex: step)) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 393, height: 393)
                                    .clipped()
                            } else {
                                Img(s?.img ?? "요약영상").scaledToFill().frame(width: 393, height: 393).clipped()
                            }
                        }
                        if !(player != nil && playing) {
                            Img("ic-play").frame(width: 63.36, height: 58.14).rotationEffect(.degrees(90)).opacity(playing ? 0 : 1)
                        }
                    }
                    .frame(width: 393, height: 393)
                    .animation(.easeOut(duration: 0.2), value: playing)
                }
                .buttonStyle(.plain)
                .at(0, m.y(122))

                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.2))
                    Capsule().fill(Color.orange50).frame(width: 361 * CGFloat(min(1.0, currentTime / max(0.1, total))))
                }
                .frame(width: 361, height: 6)
                .at(16, m.y(560))

                HStack {
                    Text(fmt(currentTime))
                    Spacer()
                    Text(fmt(total))
                }
                .pd(22).foregroundStyle(Color.dark20).monospacedDigit()
                .frame(width: 361)
                .at(16, m.y(580))
            }

            if let s, let step {
                ScrollView(.vertical, showsIndicators: true) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("\(step + 1)단계 · \(s.title)").pd(28, .bold, lh: 1.5).foregroundStyle(.white)
                        ForEach(Array(s.text.enumerated()), id: \.offset) { _, paragraph in
                            Text(paragraph).pd(24, lh: 1.5).foregroundStyle(Color.dark10).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(width: 361, alignment: .leading)
                    .padding(.bottom, 40)
                }
                .frame(width: 361, height: max(120, UIScreen.main.bounds.height - m.y(640) - 20))
                .at(16, m.y(640))
            }
        }
        .onAppear {
            setupPlayerObserver()
        }
        .onDisappear {
            removePlayerObserver()
        }
        .onChange(of: step) { newStep in
            removePlayerObserver()
            let data = recipeData(AppState.shared.selectedRecipeId)
            let name = resolvedVideoName(forStepIndex: newStep)
            let asset = videoAsset(for: name)
            player = asset.map { AVPlayer(playerItem: AVPlayerItem(asset: $0)) }
            playing = false
            currentTime = 0
            setupPlayerObserver()
        }
    }

    private func setupPlayerObserver() {
        guard let player = player else { return }
        timeObserverToken = player.addPeriodicTimeObserver(forInterval: CMTime(seconds: 0.1, preferredTimescale: 600), queue: .main) { time in
            let secs = CMTimeGetSeconds(time)
            currentTime = secs.isNaN || !secs.isFinite ? 0 : secs
            let total = totalDurationSeconds
            if currentTime >= total && total > 0 {
                player.pause()
                player.seek(to: .zero)
                playing = false
                playing = false
                player.pause()
                player.seek(to: .zero)
                currentTime = 0
            }
        }
    }

    private func removePlayerObserver() {
        if let token = timeObserverToken {
            player?.removeTimeObserver(token)
            timeObserverToken = nil
        }
    }

    private func fmt(_ seconds: Double) -> String {
        let totalSecs = Int(max(0, seconds))
        let mins = totalSecs / 60
        let secs = totalSecs % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
