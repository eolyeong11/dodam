import SwiftUI

// views / revenue per book, ranked (6074:16710)
private let STATS: [(id: String, title: String, views: String, revenue: String)] = [
    ("kitchen", "해외 1인 가구를\n위한 명절 부엌", "2,000", "50,000"),
    ("apple", "좋은 사과\n고르는 방법", "1,900", "10,000"),
    ("scarf", "목도리 모양을\n바꾸는 실 조임 요령", "600", "2,500"),
    ("hwarang", "화랑대 숨은 맛집에\n담긴 이야기", "67", "5,000"),
]

// MARK: - 도담이 관리하기: 성장 (6074:14348) / 노하우 현황 (6074:16636)

struct DodamCareScreen: View {
    @State private var tab: Int
    @State private var dropped = false
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m

    init(tab: Int) { _tab = State(initialValue: tab) }

    private let stackBooks: [(String, CGFloat, CGFloat)] = [("book-brown", 58, 757), ("book-slate", 85, 719), ("book-orange", 64, 681), ("book-blue", 72, 643)]

    var body: some View {
        Screen(tab == 0
               ? AnyShapeStyle(LinearGradient(stops: [.init(color: .silver5, location: 0.8), .init(color: .orange30, location: 1.4)], startPoint: .top, endPoint: .bottom))
               : AnyShapeStyle(Color.silver5)) {
            if tab == 0 {
                growView
            } else {
                statView
            }
            TopBar(left: .menu(.dodam), style: .clear)
            SegTabs(labels: ["성장", "노하우 현황"], selected: $tab)
                .frame(width: 361)
                .at(16, m.y(140))
                .zIndex(6)
        }
    }

    private var growView: some View {
        AbsoluteLayout {
            Text("노하우를 만드실 때마다\n저는 더 성장해요!").gradHeadline().centerX(m.y(240))
            Text("\(SHELF.count)권").pd(32, .semibold, lh: 1).foregroundStyle(.white)
                .padding(.vertical, 14).padding(.horizontal, 18)
                .background(
                    RoundedRectangle(cornerRadius: 20).fill(LinearGradient.v([.orange20, .orange30]))
                        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Color.orange40.opacity(0.5), lineWidth: 2).blur(radius: 3))
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .shadow(color: .black.opacity(0.15), radius: 2)
                )
                .fixedSize()
                .centerX(m.y(445))
            ForEach(stackBooks.indices, id: \.self) { i in
                let (name, x, y) = stackBooks[i]
                Img(name).frame(width: 274.43, height: 71.19)
                    .opacity(dropped ? 1 : 0)
                    .offset(y: dropped ? 0 : -40)
                    .animation(.timingCurve(0.3, 1.3, 0.5, 1, duration: 0.5).delay(0.1 + Double(i) * 0.12), value: dropped)
                    .at(x - 15, m.y(y - 12.19))
            }
            Img("char-reading").frame(width: 223.83, height: 239.77).bob().at(93.17, m.y(474))
        }
        .onAppear { dropped = true }
    }

    private var statView: some View {
        let best = STATS[0]
        let book = shelfBook(best.id)
        return Page(top: 168) {
            // 내 노하우 소비 현황 (6074:16671)
            VStack(alignment: .leading, spacing: 20) {
                Text("내 노하우 소비 현황").pd(30, .semibold, lh: 1, tracking: -0.6)
                VStack(spacing: 12) {
                    statBox("총 조회수", "4,567", "회", color: .orange50, to: .orange5, stops: (0.031, 1.366))
                    statBox("총 수익", "67,500", "원", color: .blue, to: Color(hex: 0xf4f7fc), stops: (0.056, 1.322))
                }
                BlockButton(title: "더보기") { router.go(.dodamRank) }
            }
            .foregroundStyle(Color.dark50)
            .padding(.vertical, 28).padding(.horizontal, 20)
            .cardStyle()
            .padding(.bottom, 14)

            // 이번 주 인기 노하우 (6074:16652)
            VStack(spacing: 0) {
                Img("crown").frame(width: 35, height: 29)
                Text("이번 주 인기 노하우").pd(30, .semibold, lh: 1, tracking: -0.6).padding(.top, 10)
                Button { router.go(.bookDetail(id: best.id)) } label: {
                    ZStack(alignment: .topLeading) {
                        BookCover(colors: book.colors, spine: 16)
                        Text(book.title).pd(30, .semibold, lh: 1.4, tracking: -0.6).foregroundStyle(.white).fixedSize().at(30, 28)
                    }
                    .frame(width: 204, height: 246, alignment: .topLeading)
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: 6, bottomLeadingRadius: 6, bottomTrailingRadius: 16, topTrailingRadius: 16))
                    .shadow(color: .black.opacity(0.2), radius: 15, x: -10, y: 10)
                }
                .buttonStyle(.press)
                .padding(.top, 30)
                Text(book.full).pd(28, .semibold, lh: 1.3).multilineTextAlignment(.center).padding(.top, 30)
                HStack(spacing: 11) {
                    mini("조회수", "\(best.views)회", .orange40)
                    mini("수익", "\(best.revenue)원", .blue40)
                }
                .padding(.top, 13)
            }
            .foregroundStyle(Color.dark50)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28).padding(.horizontal, 20)
            .cardStyle()
            .padding(.bottom, 16)
        }
    }

    private func statBox(_ label: String, _ value: String, _ unit: String, color: Color, to: Color, stops: (CGFloat, CGFloat)) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(label).pd(26, .medium, lh: 1).foregroundStyle(Color.silver80)
            (Text(value).font(.pd(40, .bold)).foregroundColor(color) + Text(unit).font(.pd(28, .semibold)).foregroundColor(.dark50))
                .pd(40, .bold, lh: 1)
        }
        .padding(.leading, 26)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 144)
        .background(RoundedRectangle(cornerRadius: 20).fill(
            LinearGradient(stops: [.init(color: Color(hex: 0xf5f5f5), location: stops.0), .init(color: to, location: stops.1)],
                           startPoint: .leading, endPoint: .trailing)))
    }

    private func mini(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).pd(24, lh: 1).foregroundStyle(Color.silver70)
            Text(value).pd(24, .semibold, lh: 1).foregroundStyle(color)
        }
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.silver10))
    }
}

// MARK: - 노하우 소비 현황 (6074:16710)

struct DodamRankScreen: View {
    @EnvironmentObject private var router: Router

    var body: some View {
        Screen(Color.silver5) {
            Page {
                PageTitle("노하우 소비 현황", bottom: 12)
                Text("조회수와 수익을 확인해보세요!").pd(24, lh: 1).foregroundStyle(Color.orange50).padding(.bottom, 24)
                VStack(spacing: 16) {
                    ForEach(STATS.indices, id: \.self) { i in
                        let s = STATS[i]
                        Button { router.go(.bookDetail(id: s.id)) } label: { rankCard(i, s) }
                            .buttonStyle(.dim)
                    }
                }
            }
            TopBar()
        }
    }

    private func rankCard(_ i: Int, _ s: (id: String, title: String, views: String, revenue: String)) -> some View {
        ZStack(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: 0) {
                Text("\(i + 1)위").pd(40, .bold, lh: 1)
                    .foregroundStyle(i == 0 ? Color.orange50 : i == 1 ? .blue : .gray48)
                Text(s.title).pd(28, .semibold, lh: 1.3).foregroundStyle(Color.dark50).multilineTextAlignment(.leading)
                    .fixedSize().padding(.top, 14)
                VStack(alignment: .leading, spacing: 8) {
                    pill("조회수 ", "\(s.views)회")
                    pill("수익 ", "\(s.revenue)원")
                }
                .padding(.top, 13)
            }
            .padding(.top, 28).padding(.leading, 22)
            // cover peeking from the right edge, clipped by the card
            BookCover(colors: shelfBook(s.id).colors, spine: 16)
                .frame(width: 204, height: 246)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 6, bottomLeadingRadius: 6, bottomTrailingRadius: 16, topTrailingRadius: 16))
                .shadow(color: .black.opacity(0.15), radius: 15, x: -10, y: 10)
                .offset(x: 260, y: 100)
        }
        .frame(width: 361, height: 292, alignment: .topLeading)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .cardStyle()
    }

    private func pill(_ label: String, _ value: String) -> some View {
        (Text(label) + Text(value).foregroundColor(.gray48))
            .pd(24, lh: 1).foregroundStyle(Color.gray80)
            .padding(.horizontal, 16)
            .frame(height: 44)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.silver10))
    }
}
