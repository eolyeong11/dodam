import SwiftUI

struct ReviewBook {
    let id: String
    let title: String
    let reviews: Int
}

let REVIEW_BOOKS = [
    ReviewBook(id: "kitchen", title: "해외 1인 가구를\n위한 명절 부엌", reviews: 45),
    ReviewBook(id: "hwarang", title: "화랑대 숨은 맛집에\n담긴 이야기", reviews: 37),
    ReviewBook(id: "scarf", title: "목도리 모양을\n바꾸는 실 조임 요령", reviews: 30),
    ReviewBook(id: "apple", title: "좋은 사과\n고르는 방법", reviews: 19),
]

// [name, stars, text, challenge done]
private let REVIEWS: [(name: String, stars: Int, text: String, done: Bool)] = [
    ("해외연습생님", 5, "해외에서는 한식 해 먹기가 어려웠는데, 최성혜님 덕분에 명절 잡채를 맛있게 만들었어요! 오랜만에 집밥 먹는 기분이었어요!", true),
    ("한식러버님", 4, "오랜만에 한식 차려 먹어서 좋았어요! 그런데 근처 마트에서는 얇게 썬 소고기를 구하기 힘들었어요. 잡채에 다른 부위를 넣어도 괜찮나요?", true),
    ("이하은님", 4, "최성혜님의 레시피 덕분에 혼자서도 맛있는 명절 잡채를 만들 수 있었어요!", false),
    ("박유미님", 5, "유럽에 살면서 처음으로 갈비찜을 만들어봤는데, 자주 해먹을 것 같아요! 노하우 감사합니다!!", false),
    ("타지의집밥님", 5, "해외에서 배를 구하기 어려워 갈비찜은 엄두도 못 냈는데, 사과로도 맛있게 만들었어요! 덕분에 명절 기분 냈어요.", true),
]

struct ChallengeBadge: View {
    var body: some View {
        Text("도전 과제 참여 완료").pd(24, .medium, lh: 1).foregroundStyle(Color.orange40)
            .padding(.vertical, 10).padding(.horizontal, 16)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.orange5))
            .bordered(.orange30, radius: 16)
    }
}

// MARK: - 후기 확인 (6034:11833)

struct ReviewsScreen: View {
    @EnvironmentObject private var router: Router

    var body: some View {
        Screen(Color.silver5) {
            Page {
                PageTitle("후기 확인")
                VStack(spacing: 16) {
                    ForEach(REVIEW_BOOKS, id: \.id) { b in
                        Button { router.go(.reviewDetail(id: b.id)) } label: {
                            ZStack(alignment: .topLeading) {
                                Text(b.title).pd(28, .semibold, lh: 1.3).foregroundStyle(Color.dark50)
                                    .multilineTextAlignment(.leading).at(20, 28)
                                (Text("후기 ") + Text("\(b.reviews)개").font(.pd(28, .semibold)).foregroundColor(.orange50))
                                    .pd(28, lh: 1).foregroundStyle(Color.dark50)
                                    .padding(.vertical, 14).padding(.horizontal, 20)
                                    .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0xf5f5f5)))
                                    .at(20, 114)
                                Chevron().at(361 - 20 - 56, 71)
                            }
                            .frame(width: 361, height: 198, alignment: .topLeading)
                            .cardStyle()
                        }
                        .buttonStyle(.dim)
                    }
                }
            }
            TopBar(left: .menu(.reviews))
        }
    }
}

// MARK: - 후기 확인 - 상세 (6034:11903, 6034:11994)

struct ReviewDetailScreen: View {
    let id: String
    @State private var page = 1

    var body: some View {
        let book = REVIEW_BOOKS.first { $0.id == id } ?? REVIEW_BOOKS[0]
        let pages = Int(ceil(Double(book.reviews) / 5))
        Screen(Color.silver5) {
            ScrollViewReader { proxy in
                Page {
                    Text(book.title.replacingOccurrences(of: "\n", with: " ")).pd(24, lh: 1).foregroundStyle(Color.orange50)
                        .padding(.bottom, 12)
                    PageTitle("후기 목록")
                    VStack(spacing: 14) {
                        // rotate the sample reviews so each page looks different
                        ForEach(0..<REVIEWS.count, id: \.self) { i in
                            let r = REVIEWS[(i + (page - 1) * 2) % REVIEWS.count]
                            VStack(alignment: .leading, spacing: 14) {
                                Text(r.name).pd(26, .semibold, lh: 1).foregroundStyle(Color.dark50)
                                Img("stars-\(r.stars)").frame(width: 176, height: 32)
                                Text(r.text).pd(26, lh: 1.4).foregroundStyle(Color(hex: 0x475254)).fixedSize(horizontal: false, vertical: true)
                                if r.done { ChallengeBadge() }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 28)
                            .padding(.horizontal, 22)
                            .background(RoundedRectangle(cornerRadius: 20).fill(.white))
                            .bordered(.line, radius: 20)
                        }
                    }
                    .id(page)
                    .transition(.opacity)
                    Pager(page: page, total: pages,
                          onPrev: { turn(page - 1, proxy) },
                          onNext: { turn(page + 1, proxy) })
                        .padding(.top, 24)
                }
            }
            TopBar()
        }
    }

    private func turn(_ p: Int, _ proxy: ScrollViewProxy) {
        withAnimation(.easeOut(duration: 0.3)) {
            page = p
            proxy.scrollTo(Page<EmptyView>.top, anchor: .top)
        }
    }
}
