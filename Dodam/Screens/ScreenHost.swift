import SwiftUI

struct ScreenHost: View {
    let route: Route

    var body: some View {
        switch route {
        case .splash(let skip): SplashScreen(skip: skip)
        case .permissions: PermissionsScreen()
        case .devices: DevicesScreen()
        case .registering: RegisteringScreen()
        case .registered: RegisteredScreen()
        case .intro: IntroScreen()
        case .welcome: WelcomeScreen()

        case .home: HomeScreen()
        case .menu(let active): MenuScreen(active: active)
        case .alarms: AlarmsScreen()
        case .record(let ask): RecordScreen(ask: ask)
        case .camera: CameraScreen()

        case .myInfo: MyInfoScreen()
        case .profileEdit: ProfileEditScreen()
        case .myDevices: MyDevicesScreen()
        case .revenue: RevenueScreen()
        case .account: AccountScreen()
        case .revenueDetail: RevenueDetailScreen()

        case .reviews: ReviewsScreen()
        case .reviewDetail(let id): ReviewDetailScreen(id: id)

        case .library(let index): LibraryScreen(index: index)
        case .bookDetail(let id, let tab): BookDetailScreen(id: id, tab: tab)
        case .recipe(let tab): RecipeScreen(tab: tab)
        case .videoPlayer(let id, let step): VideoPlayerScreen(id: id, step: step)

        case .dodamCare(let tab): DodamCareScreen(tab: tab)
        case .dodamRank: DodamRankScreen()

        case .bookNotice: BookNoticeScreen()
        case .bookComplete: BookCompleteScreen()
        case .publishReview: PublishReviewScreen()
        case .contentReview: ContentReviewScreen()
        case .contentEdit: ContentEditScreen()
        case .videoEdit: VideoEditScreen()
        case .published: PublishedScreen()
        case .moneyNotice: MoneyNoticeScreen()
        case .reviewNotice: ReviewNoticeScreen()
        case .reviewRead: ReviewReadScreen()
        }
    }
}
