import SwiftUI

// MARK: - Screen container

/// A 393 × height absolute-layout canvas with a background.
struct Screen<Content: View, Bg: ShapeStyle>: View {
    let bg: Bg
    @ViewBuilder let content: () -> Content
    @Environment(\.metrics) private var m

    init(_ bg: Bg, @ViewBuilder content: @escaping () -> Content) {
        self.bg = bg
        self.content = content
    }

    var body: some View {
        AbsoluteLayout {
            content()
        }
        .frame(width: designWidth, height: m.height, alignment: .topLeading)
        .background(Rectangle().fill(bg))
    }
}

/// Like a top-leading ZStack, but every child is offered the full canvas and oversized
/// decorations (glows, wide images) never grow the canvas — CSS `position: absolute`.
struct AbsoluteLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for s in subviews {
            s.place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(bounds.size))
        }
    }
}

extension Screen where Bg == Color {
    init(@ViewBuilder content: @escaping () -> Content) {
        self.init(Color.white, content: content)
    }
}

// MARK: - Buttons

/// 56pt round glass button (back / menu / bell / close)
struct GlassButton: View {
    enum Side { case left, right }
    let icon: String
    var size: CGFloat = 32
    var side: Side = .left
    let action: () -> Void
    @Environment(\.metrics) private var m

    var body: some View {
        Button(action: action) {
            Img(icon).frame(width: size, height: size)
                .frame(width: 56, height: 56)
                .background(
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay(Circle().fill(LinearGradient.v([.white.opacity(0.5), .white.opacity(0.9)])))
                        .shadow(color: .black.opacity(0.1), radius: 10, y: 4)
                )
        }
        .buttonStyle(.press(0.94))
        .at(side == .left ? 16 : designWidth - 16 - 56, m.st + 16)
    }
}

struct BackButton: View {
    var action: (() -> Void)?
    @EnvironmentObject private var router: Router

    var body: some View {
        GlassButton(icon: "ic-chevron-left", size: 48) { (action ?? { router.back() })() }
    }
}

/// 361 × 68 dark CTA pinned above the home indicator
struct PrimaryButton<Label: View>: View {
    var bold = false
    var bg: Color = .dark50
    var disabled = false
    var bottom: CGFloat?
    let action: () -> Void
    @ViewBuilder let label: () -> Label
    @Environment(\.metrics) private var m

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) { label() }
                .pd(28, bold ? .bold : .semibold, lh: 1)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 68)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(disabled ? Color.dark20 : bg)
                        .shadow(color: .black.opacity(disabled ? 0.05 : 0.07), radius: disabled ? 5 : 2.5)
                )
                .animation(.easeOut(duration: 0.2), value: disabled)
        }
        .buttonStyle(.press)
        .disabled(disabled)
        .padding(.horizontal, 16)
        .pinBottom(bottom ?? m.sb + 20)
    }
}

extension PrimaryButton where Label == Text {
    init(_ title: String, bold: Bool = false, bg: Color = .dark50, disabled: Bool = false, bottom: CGFloat? = nil, action: @escaping () -> Void) {
        self.init(bold: bold, bg: bg, disabled: disabled, bottom: bottom, action: action) { Text(title) }
    }
}

/// full-width 68pt buttons used inside pages
struct BlockButton: View {
    enum Kind { case dark, gray, soft }
    let title: String
    var kind: Kind = .dark
    var bg: Color?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .pd(28, .semibold, lh: 1)
                .foregroundStyle(kind == .dark ? .white : kind == .gray ? Color.gray48 : Color.orange40)
                .frame(maxWidth: .infinity)
                .frame(height: 68)
                .background(RoundedRectangle(cornerRadius: 16).fill(bg ?? (kind == .dark ? .dark50 : kind == .gray ? .dark10 : .orange10)))
                .overlay {
                    if kind != .dark {
                        RoundedRectangle(cornerRadius: 16).strokeBorder(kind == .gray ? Color.dark20 : .orange30, lineWidth: 1)
                    }
                }
        }
        .buttonStyle(.press)
    }
}

/// 100pt round mic / stop button
struct RoundButton: View {
    var stop = false
    var bottom: CGFloat?
    let action: () -> Void
    @Environment(\.metrics) private var m

    var body: some View {
        Button(action: action) {
            ZStack {
                if stop {
                    RoundedRectangle(cornerRadius: 14).fill(Color.orange50).frame(width: 52, height: 52)
                } else {
                    Img("ic-mic-white-lg").frame(width: 55.65, height: 55.65)
                }
            }
            .frame(width: 100, height: 100)
            .background(RoundedRectangle(cornerRadius: 44).fill(stop ? .white : .dark50).shadow(color: .black.opacity(0.1), radius: 10))
            .animation(.easeOut(duration: 0.2), value: stop)
        }
        .buttonStyle(.press(0.95))
        .frame(width: designWidth)
        .pinBottom(bottom ?? m.sb + 20)
    }
}

/// 56pt silver circle with a right chevron
struct Chevron: View {
    var body: some View {
        Img("ic-chevron-left").frame(width: 48, height: 48).scaleEffect(x: -1)
            .frame(width: 56, height: 56)
            .background(Circle().fill(Color.silver5))
    }
}

// MARK: - Top bar

struct TopBar: View {
    enum Left { case back, menu(MenuKey), close, custom(() -> Void), none }
    enum Style { case silver, white, clear }
    var left: Left = .back
    var style: Style = .silver
    var peek = true
    var peekTappable = true
    @EnvironmentObject private var router: Router
    @Environment(\.metrics) private var m

    var body: some View {
        ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(fill)
                .frame(width: designWidth, height: m.st + 72)
                .allowsHitTesting(false)
            switch left {
            case .back: BackButton()
            case .menu(let key):
                GlassButton(icon: "ic-menu") { router.go(.menu(active: key), anim: .fade) }
            case .close:
                GlassButton(icon: "ic-close") { router.back() }
            case .custom(let action):
                BackButton(action: action)
            case .none:
                EmptyView()
            }
            if peek {
                Button { if peekTappable { router.reset(.home) } } label: {
                    Img("peek-head").frame(width: 104.52, height: 96)
                }
                .buttonStyle(.plain)
                .allowsHitTesting(peekTappable)
                .at(291.4, m.st - 4)
            }
        }
        .frame(width: designWidth, alignment: .topLeading)
        .zIndex(5)
    }

    private var fill: AnyShapeStyle {
        switch style {
        case .silver: AnyShapeStyle(LinearGradient(stops: [.init(color: .silver5, location: 0.4), .init(color: .silver5.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom))
        case .white: AnyShapeStyle(LinearGradient(stops: [.init(color: .white, location: 0.4), .init(color: .white.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom))
        case .clear: AnyShapeStyle(Color.clear)
        }
    }
}

// MARK: - Scrolling page under the top bar

struct Page<Content: View>: View {
    static var top: String { "page-top" }
    var bottom: CGFloat = 24
    var top: CGFloat = 96
    @ViewBuilder let content: () -> Content
    @Environment(\.metrics) private var m

    var body: some View {
        ScrollView(showsIndicators: false) {
            Color.clear.frame(height: 0).id(Page.top)
            VStack(alignment: .leading, spacing: 0) {
                content()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, m.st + top)
            .padding(.horizontal, 16)
            .padding(.bottom, m.sb + bottom + m.keyboard)
        }
        .frame(width: designWidth, height: m.height)
        .scrollDismissesKeyboard(.interactively)
    }
}

struct PageTitle: View {
    let text: String
    var bottom: CGFloat = 24
    var color: Color = .dark50

    init(_ text: String, bottom: CGFloat = 24, color: Color = .dark50) {
        self.text = text
        self.bottom = bottom
        self.color = color
    }

    var body: some View {
        Text(text).pd(36, .bold, lh: 1.3).foregroundStyle(color).fixedSize().padding(.bottom, bottom)
    }
}

/// 36 bold title used on onboarding screens (.t-title)
struct BigTitle: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text).pd(36, .bold, lh: 1.3, tracking: -0.72).foregroundStyle(Color.dark50).fixedSize()
    }
}

struct SubOrange: View {
    let text: String
    var bottom: CGFloat = 24
    init(_ text: String, bottom: CGFloat = 24) { self.text = text; self.bottom = bottom }
    var body: some View {
        Text(text).pd(24, lh: 1.3).foregroundStyle(Color.orange50).fixedSize(horizontal: false, vertical: true).padding(.bottom, bottom)
    }
}

// MARK: - Small pieces

struct CheckMark: Shape {
    func path(in rect: CGRect) -> Path {
        let s = rect.width / 30
        var p = Path()
        p.move(to: CGPoint(x: 6.5 * s, y: 15.5 * s))
        p.addLine(to: CGPoint(x: 12 * s, y: 21 * s))
        p.addLine(to: CGPoint(x: 23.5 * s, y: 9.5 * s))
        return p
    }
}

struct Check: View {
    var size: CGFloat = 30
    var color: Color = .white
    var width: CGFloat = 4
    var body: some View {
        CheckMark().stroke(color, style: StrokeStyle(lineWidth: width * size / 30, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
    }
}

/// blinking red dot
struct RecDot: View {
    var blink = true
    @State private var dim = false
    var body: some View {
        Img("rec-dot").frame(width: 14, height: 14)
            .opacity(blink && dim ? 0.25 : 1)
            .onAppear {
                guard blink else { return }
                withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) { dim = true }
            }
    }
}

struct RecPill: View {
    var label = "기록 중"
    var body: some View {
        HStack(spacing: 10) {
            RecDot()
            Text(label).pd(24, .medium, lh: 1).foregroundStyle(Color.coolgray50)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 18)
        .background(RoundedRectangle(cornerRadius: 20).fill(.white))
        .fixedSize()
    }
}

struct Bob: ViewModifier {
    @State private var up = false
    func body(content: Content) -> some View {
        content
            .offset(y: up ? -8 : 0)
            .onAppear { withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { up = true } }
    }
}

struct Blink: ViewModifier {
    var period: Double = 1.4
    @State private var dim = false
    func body(content: Content) -> some View {
        content
            .opacity(dim ? 0.25 : 1)
            .onAppear { withAnimation(.easeInOut(duration: period / 2).repeatForever(autoreverses: true)) { dim = true } }
    }
}

/// opacity + 12pt rise whenever `key` changes (.sp-rise)
struct Rise<K: Equatable>: ViewModifier {
    let key: K
    var delay: Double = 0
    @State private var shown = false
    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 12)
            .onAppear { animate() }
            .onChange(of: key) { _, _ in
                var t = Transaction(); t.disablesAnimations = true
                withTransaction(t) { shown = false }
                DispatchQueue.main.async { animate() }
            }
    }
    private func animate() {
        withAnimation(.easeOut(duration: 0.4).delay(delay)) { shown = true }
    }
}

extension View {
    func bob() -> some View { modifier(Bob()) }
    func blink(_ period: Double = 1.4) -> some View { modifier(Blink(period: period)) }
    func rise<K: Equatable>(on key: K, delay: Double = 0) -> some View { modifier(Rise(key: key, delay: delay)) }
}

// MARK: - Pager (prev · n / total · next)

struct Pager: View {
    let page: Int // 1-based
    let total: Int
    let onPrev: () -> Void
    let onNext: () -> Void

    var body: some View {
        HStack {
            Button(action: onPrev) {
                Img(page > 1 ? "pg-next" : "pg-prev-off").frame(width: 56, height: 56).scaleEffect(x: page > 1 ? -1 : 1)
            }.disabled(page <= 1).buttonStyle(.press(0.94))
            Spacer()
            HStack(spacing: 10) {
                Text("\(page)").font(.pd(32, .semibold)).foregroundStyle(Color.dark50)
                Text("/").font(.pd(32)).foregroundStyle(Color.silver60)
                Text("\(total)").font(.pd(32)).foregroundStyle(Color(hex: 0xb5bfc1))
            }
            .tracking(-0.64)
            Spacer()
            Button(action: onNext) {
                Img(page < total ? "pg-next" : "pg-prev-off").frame(width: 56, height: 56).scaleEffect(x: page < total ? 1 : -1)
            }.disabled(page >= total).buttonStyle(.press(0.94))
        }
    }
}

// MARK: - Segmented tabs

struct SegTabs: View {
    let labels: [String]
    @Binding var selected: Int

    var body: some View {
        HStack(spacing: 5) {
            ForEach(labels.indices, id: \.self) { i in
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { selected = i }
                } label: {
                    Text(labels[i])
                        .pd(26, i == selected ? .semibold : .regular, lh: 1, tracking: -0.52)
                        .foregroundStyle(i == selected ? .white : Color.silver70)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Capsule().fill(i == selected ? Color.dark50 : .coolgray5))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(6)
        .frame(height: 68)
        .background(Capsule().fill(.white).shadow(color: .black.opacity(0.05), radius: 5))
    }
}

// MARK: - Modals

struct ConfirmRequest: Identifiable {
    let id = UUID()
    let text: Text
    let ok: String
    var cancel = "뒤로"
    var close = false
    let onOK: () -> Void
}

/// Confirm dialog (logout / withdraw / delete / publish).
struct ConfirmModal: View {
    @Binding var request: ConfirmRequest?
    @State private var pop = false

    var body: some View {
        if let r = request {
            ZStack {
                Color.black.opacity(0.4).ignoresSafeArea()
                    .onTapGesture { request = nil }
                VStack(spacing: 0) {
                    if r.close {
                        HStack {
                            Button { request = nil } label: { Img("btn-modal-close").frame(width: 56, height: 56) }
                            Spacer()
                        }
                        .padding(.top, -28)
                        .padding(.bottom, 28)
                    }
                    r.text
                        .pd(28, .medium, lh: 1.4)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.dark50)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 32)
                    ModalButtons(cancel: r.cancel, ok: r.ok,
                                 onCancel: { request = nil },
                                 onOK: { request = nil; r.onOK() })
                }
                .padding(.top, 44)
                .padding([.horizontal, .bottom], 16)
                .frame(width: 361)
                .background(RoundedRectangle(cornerRadius: 20).fill(.white).shadow(color: .black.opacity(0.15), radius: 10))
                .scaleEffect(pop ? 1 : 0.92)
                .opacity(pop ? 1 : 0)
                .onAppear { withAnimation(.timingCurve(0.2, 0.9, 0.3, 1.2, duration: 0.25)) { pop = true } }
                .onDisappear { pop = false }
            }
            .frame(width: designWidth)
            .frame(maxHeight: .infinity)
            .transition(.opacity)
            .zIndex(20)
        }
    }
}

struct ModalButtons: View {
    let cancel: String
    let ok: String
    let onCancel: () -> Void
    let onOK: () -> Void

    var body: some View {
        HStack(spacing: 13) {
            Button(action: onCancel) {
                Text(cancel).pd(28, .semibold, lh: 1).foregroundStyle(Color.gray48)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.dark10))
                    .bordered(.dark20, radius: 16)
            }
            Button(action: onOK) {
                Text(ok).pd(28, .bold, lh: 1).foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.dark50))
            }
        }
        .buttonStyle(.press)
        .frame(height: 68)
    }
}

/// a run of styled text pieces, e.g. "<b>최성혜</b>님"
func rich(_ parts: [(String, Font, Color?)]) -> Text {
    parts.reduce(Text("")) { acc, p in
        var t = Text(p.0).font(p.1)
        if let c = p.2 { t = t.foregroundColor(c) }
        return Text("\(acc)\(t)")
    }
}
