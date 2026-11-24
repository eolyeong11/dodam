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
            VStack(alignment: .leading, spacing: 14) {
                Text("내 노하우 소비 현황").pd(28, .semibold, lh: 1).padding(.bottom, 8)
                statBox("총 조회수", "4,567", "회", color: .orange50, bg: [.orange5, Color(hex: 0xfff8f6)])
                statBox("총 수익", "67,500", "원", color: .blue, bg: [Color(hex: 0xeef2f8), Color(hex: 0xf5f7fa)])
                BlockButton(title: "더보기") { router.go(.dodamRank) }
            }
            .foregroundStyle(Color.dark50)
            .padding(.vertical, 28).padding(.horizontal, 18)
            .cardStyle()
            .padding(.bottom, 16)

            VStack(spacing: 14) {
                Img("crown").frame(width: 35, height: 29).padding(.top, 4)
                Text("이번 주 인기 노하우").pd(28, .semibold, lh: 1).padding(.bottom, 8)
                Button { router.go(.bookDetail(id: best.id)) } label: {
                    ZStack(alignment: .topLeading) {
                        BookCover(colors: book.colors, spine: 14)
                        Text(book.title).pd(25, .semibold, lh: 1.4).foregroundStyle(.white).fixedSize().at(26, 24)
                    }
                    .frame(width: 172, height: 206, alignment: .topLeading)
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: 6, bottomLeadingRadius: 6, bottomTrailingRadius: 12, topTrailingRadius: 12))
                    .shadow(color: .black.opacity(0.12), radius: 10, y: 10)
                }
                .buttonStyle(.press)
                .padding(.vertical, 10)
                Text(book.full).pd(24, .semibold, lh: 1.3).multilineTextAlignment(.center)
                HStack(spacing: 11) {
                    mini("조회수", "\(best.views)회", .orange40)
                    mini("수익", "\(best.revenue)원", Color(hex: 0x759ed0))
                }
            }
            .foregroundStyle(Color.dark50)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28).padding(.horizontal, 18)
            .cardStyle()
            .padding(.bottom, 16)
        }
    }

    private func statBox(_ label: String, _ value: String, _ unit: String, color: Color, bg: [Color]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(label).pd(22, lh: 1).foregroundStyle(Color.gray48)
            (Text(value).foregroundColor(color) + Text(unit).font(.pd(22)).foregroundColor(.dark50))
                .pd(36, .bold, lh: 1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 24).padding(.horizontal, 22)
        .background(RoundedRectangle(cornerRadius: 16).fill(LinearGradient(colors: bg, startPoint: .leading, endPoint: .trailing)))
    }

    private func mini(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).pd(20, lh: 1).foregroundStyle(Color.gray80)
            Text(value).pd(22, .medium, lh: 1).foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 14).padding(.horizontal, 16)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.silver10))
    }
}

// MARK: - 노하우 소비 현황 (6074:16710)

struct DodamRankScreen: View {
    @EnvironmentObject private var router: Router

    var body: some View {
        Screen(Color.silver5) {
            Page {
                PageTitle("노하우 소비 현황", bottom: 8)
                Text("조회수와 수익을 확인해보세요!").pd(22, lh: 1).foregroundStyle(Color.orange50).padding(.bottom, 24)
                VStack(spacing: 14) {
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
        ZStack(alignment: .bottomTrailing) {
            VStack(alignment: .leading, spacing: 10) {
                Text("\(i + 1)위").pd(36, .bold, lh: 1)
                    .foregroundStyle(i == 0 ? Color.orange50 : i == 1 ? .blue : .gray48)
                    .padding(.bottom, 6)
                Text(s.title).pd(24, .semibold, lh: 1.35).foregroundStyle(Color.dark50).multilineTextAlignment(.leading).padding(.bottom, 4)
                pill("조회수 \(s.views)회")
                pill("수익 \(s.revenue)원")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 28).padding(.horizontal, 20)
            BookCover(colors: shelfBook(s.id).colors, spine: 12)
                .frame(width: 86, height: 160)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 6))
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .cardStyle()
    }

    private func pill(_ t: String) -> some View {
        Text(t).pd(20, lh: 1).foregroundStyle(Color.gray80)
            .padding(.vertical, 8).padding(.horizontal, 14)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color.silver10))
    }
}
