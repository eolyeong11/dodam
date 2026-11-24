import SwiftUI

enum Route: Hashable {
    // onboarding
    case splash(skip: Bool = false), permissions, devices, registering, registered, intro, welcome
    // home
    case home, menu(active: MenuKey), alarms, record(ask: Bool = false), camera
    // my page
    case myInfo, profileEdit, myDevices, revenue, account, revenueDetail
    // reviews
    case reviews, reviewDetail(id: String)
    // library
    case library(index: Int = 0), bookDetail(id: String, tab: Int = 0), recipe(tab: Int = 0), videoPlayer(id: String = "kitchen", step: Int? = nil)
    // dodam
    case dodamCare(tab: Int = 0), dodamRank
    // publish flow
    case bookNotice, bookComplete, publishReview, contentReview, contentEdit, videoEdit, published, moneyNotice, reviewNotice, reviewRead

    /// light status bar text
    var dark: Bool {
        switch self {
        case .registering, .camera, .videoPlayer: true
        default: false
        }
    }
}

extension Route {
    static func named(_ name: String) -> Route? {
        let all: [String: Route] = [
            "splash": .splash(), "permissions": .permissions, "devices": .devices, "registering": .registering,
            "registered": .registered, "intro": .intro, "welcome": .welcome, "home": .home, "menu": .menu(active: .home),
            "alarms": .alarms, "record": .record(), "camera": .camera, "myInfo": .myInfo, "profileEdit": .profileEdit,
            "myDevices": .myDevices, "revenue": .revenue, "account": .account, "revenueDetail": .revenueDetail,
            "reviews": .reviews, "reviewDetail": .reviewDetail(id: "kitchen"), "library": .library(),
            "bookDetail": .bookDetail(id: "kitchen"), "recipe": .recipe(), "recipeSteps": .recipe(tab: 1),
            "videoPlayer": .videoPlayer(), "dodamCare": .dodamCare(), "dodamStats": .dodamCare(tab: 1), "dodamRank": .dodamRank,
            "bookNotice": .bookNotice, "bookComplete": .bookComplete, "publishReview": .publishReview,
            "contentReview": .contentReview, "contentEdit": .contentEdit, "videoEdit": .videoEdit, "published": .published,
            "moneyNotice": .moneyNotice, "reviewNotice": .reviewNotice, "reviewRead": .reviewRead,
        ]
        return all[name]
    }
}

enum Anim { case push, fade, none }

struct Entry: Identifiable {
    let id = UUID()
    let route: Route
    var anim: Anim
    var exit: Anim = .push
}

struct Banner: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let to: Route
}

/// Minimal stack navigator mirroring the prototype: push (slide), fade, reset.
@MainActor
final class Router: ObservableObject {
    static let shared = Router()

    @Published var stack: [Entry] = []
    @Published var toast: (id: UUID, text: String)?
    @Published var banner: Banner?

    static let slide = Animation.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.32)
    static let fade = Animation.easeInOut(duration: 0.35)

    var current: Route? { stack.last?.route }

    func go(_ route: Route, anim: Anim = .push, replace: Bool = false) {
        let prev = stack.last
        let entry = Entry(route: route, anim: stack.isEmpty ? .none : anim)
        if entry.anim == .none {
            stack.append(entry)
        } else {
            withAnimation(entry.anim == .fade ? Router.fade : Router.slide) { stack.append(entry) }
        }
        if replace, let prev {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                self.stack.removeAll { $0.id == prev.id }
            }
        }
    }

    func back() {
        guard stack.count > 1 else { return }
        withAnimation(Router.slide) { _ = stack.removeLast() }
    }

    /// Clear the whole stack and show `route` (e.g. after onboarding).
    func reset(_ route: Route) {
        guard !stack.isEmpty else { return go(route, anim: .none) }
        for i in stack.indices { stack[i].exit = .fade }
        DispatchQueue.main.async {
            withAnimation(Router.fade) { self.stack = [Entry(route: route, anim: .fade)] }
        }
    }

    func showToast(_ text: String, seconds: Double = 1.8) {
        let id = UUID()
        withAnimation(.easeOut(duration: 0.25)) { toast = (id, text) }
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
            if self.toast?.id == id { self.toast = nil }
        }
    }
}
