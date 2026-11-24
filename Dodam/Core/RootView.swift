import SwiftUI

/// Scales the 393pt design to the device width and hosts the screen stack.
struct RootView: View {
    @StateObject private var router = Router.shared
    @StateObject private var state = AppState.shared
    @State private var keyboard: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let scale = geo.size.width / designWidth
            let full = CGSize(width: geo.size.width, height: geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom)
            let metrics = Metrics(st: max(geo.safeAreaInsets.top / scale, 54),
                                  sb: max(geo.safeAreaInsets.bottom / scale, 34),
                                  height: full.height / scale,
                                  keyboard: keyboard / scale)
            StackView()
                .frame(width: designWidth, height: metrics.height)
                .environment(\.metrics, metrics)
                .scaleEffect(scale, anchor: .topLeading)
                .frame(width: full.width, height: full.height, alignment: .topLeading)
                .ignoresSafeArea()
        }
        .ignoresSafeArea(.keyboard)
        .background(Color.white)
        .environmentObject(router)
        .environmentObject(state)
        .preferredColorScheme(router.current?.dark == true ? .dark : .light)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { n in
            guard let frame = n.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
            let screen = UIScreen.main.bounds.height
            withAnimation(.easeOut(duration: 0.25)) { keyboard = max(0, screen - frame.minY) }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            withAnimation(.easeOut(duration: 0.25)) { keyboard = 0 }
        }
        .onAppear {
            guard router.stack.isEmpty else { return }
            // `-screen home` launch argument jumps straight to a screen (handy while reviewing)
            let args = ProcessInfo.processInfo.arguments
            if let i = args.firstIndex(of: "-screen"), i + 1 < args.count, let r = Route.named(args[i + 1]) {
                router.go(r)
            } else {
                router.go(.splash())
            }
        }
    }
}

private struct StackView: View {
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m

    var body: some View {
        ZStack(alignment: .topLeading) {
            let stack = router.stack
            ForEach(Array(stack.enumerated()), id: \.element.id) { i, entry in
                let depth = stack.count - 1 - i
                let above = i + 1 < stack.count ? stack[i + 1].anim : .none
                ScreenHost(route: entry.route)
                    .frame(width: designWidth, height: m.height)
                    .clipped()
                    .offset(x: depth == 1 && above == .push ? -designWidth * 0.3 : 0)
                    .opacity(depth == 0 ? 1 : depth == 1 ? (above == .push ? 0.6 : 1) : 0)
                    .allowsHitTesting(depth == 0)
                    .zIndex(Double(i))
                    .transition(.asymmetric(insertion: transition(entry.anim), removal: transition(entry.exit)))
            }

            if let toast = router.toast {
                ToastView(text: toast.text)
                    .pinBottom(m.sb + 104)
                    .transition(.opacity)
                    .zIndex(1000)
                    .allowsHitTesting(false)
            }

            if let banner = router.banner {
                PushBanner(banner: banner)
                    .zIndex(1001)
            }
        }
        .frame(width: designWidth, height: m.height, alignment: .topLeading)
        .clipped()
    }

    private func transition(_ anim: Anim) -> AnyTransition {
        switch anim {
        case .push: .move(edge: .trailing)
        case .fade: .opacity
        case .none: .identity
        }
    }
}

private struct ToastView: View {
    let text: String

    var body: some View {
        Text(text)
            .pd(22, .medium, lh: 1.35)
            .multilineTextAlignment(.center)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .padding(.horizontal, 20)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.dark50.opacity(0.88)))
            .padding(.horizontal, 16)
    }
}

/// In-app stand-in for the lock-screen notification when system notifications are off.
private struct PushBanner: View {
    let banner: Banner
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m
    @State private var shown = false

    var body: some View {
        Button {
            router.banner = nil
            router.go(banner.to)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image("logo-dodam").renderingMode(.template).resizable().scaledToFit().frame(height: 19.5)
                    Spacer()
                    Text("지금").pd(18).opacity(0.9)
                }
                Text(banner.text).pd(23, .medium, lh: 1.3).multilineTextAlignment(.leading)
            }
            .foregroundStyle(.white)
            .padding(.vertical, 19)
            .padding(.horizontal, 23)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 23)
                    .fill(LinearGradient.v([Color.orange10.opacity(0.95), Color.orange50.opacity(0.85)]))
                    .shadow(color: .black.opacity(0.15), radius: 15, y: 10)
            )
        }
        .buttonStyle(.press)
        .padding(.horizontal, 20)
        .offset(y: shown ? m.st + 12 : -200)
        .onAppear {
            withAnimation(.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.5)) { shown = true }
            let id = banner.id
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.6) {
                withAnimation(.easeIn(duration: 0.4)) { shown = false }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    if router.banner?.id == id { router.banner = nil }
                }
            }
        }
    }
}
