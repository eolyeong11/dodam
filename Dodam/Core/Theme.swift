import SwiftUI

// MARK: - Colors (Figma variables)

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xff) / 255,
                  green: Double((hex >> 8) & 0xff) / 255,
                  blue: Double(hex & 0xff) / 255,
                  opacity: alpha)
    }

    static let orange5 = Color(hex: 0xfef5f3)
    static let orange10 = Color(hex: 0xfdebe7)
    static let orange20 = Color(hex: 0xfcd7ce)
    static let orange30 = Color(hex: 0xfaaf9d)
    static let orange40 = Color(hex: 0xf77d61)
    static let orange50 = Color(hex: 0xf4502a)
    static let dark10 = Color(hex: 0xe0e0e0)
    static let dark20 = Color(hex: 0xb0b0b0)
    static let dark50 = Color(hex: 0x121212)
    static let gray48 = Color(hex: 0x484848)
    static let gray80 = Color(hex: 0x808080)
    static let silver5 = Color(hex: 0xf7f9f9)
    static let silver10 = Color(hex: 0xeff2f3)
    static let silver30 = Color(hex: 0xd1d9db)
    static let silver40 = Color(hex: 0xc3cdcf)
    static let silver80 = Color(hex: 0x475254)
    static let blue40 = Color(hex: 0x759ed0)
    static let silver60 = Color(hex: 0x8f9b9d)
    static let silver70 = Color(hex: 0x6a7678)
    static let silver90 = Color(hex: 0x283133)
    static let coolgray5 = Color(hex: 0xf8fafc)
    static let coolgray50 = Color(hex: 0x6b758b)
    static let coolgray60 = Color(hex: 0x525b6c)
    static let line = Color(hex: 0xdfe5e6)
    static let blue = Color(hex: 0x4f7eb9)
}

extension LinearGradient {
    static func v(_ colors: [Color]) -> LinearGradient {
        LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
    }
    static func v(_ stops: [Gradient.Stop]) -> LinearGradient {
        LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom)
    }
    /// 36 semibold headline gradient
    static let headline = v([.dark50, .coolgray50])
    /// app icon / splash orange (167.8deg)
    static let brand = LinearGradient(stops: [.init(color: .orange50, location: 0.04), .init(color: .orange40, location: 1.05)],
                                      startPoint: UnitPoint(x: 0.39, y: 0), endPoint: UnitPoint(x: 0.61, y: 1))
}

// MARK: - Typography (Pretendard)

enum PW: String {
    case regular = "Pretendard-Regular"
    case medium = "Pretendard-Medium"
    case semibold = "Pretendard-SemiBold"
    case bold = "Pretendard-Bold"
    case extrabold = "Pretendard-ExtraBold"
}

extension Font {
    static func pd(_ size: CGFloat, _ weight: PW = .regular) -> Font {
        .custom(weight.rawValue, fixedSize: size)
    }
}

/// Pretendard's natural line box (ascender + descender) is 1.1934em.
private let naturalLH: CGFloat = 1.1934

/// Applies font + CSS-like line-height: the frame matches the CSS line box.
struct TextStyle: ViewModifier {
    let size: CGFloat
    let weight: PW
    let lh: CGFloat
    let tracking: CGFloat

    func body(content: Content) -> some View {
        let extra = size * (lh - naturalLH)
        content
            .font(.pd(size, weight))
            .tracking(tracking)
            .lineSpacing(max(0, extra))
            .padding(.vertical, extra / 2)
    }
}

extension View {
    func pd(_ size: CGFloat, _ weight: PW = .regular, lh: CGFloat = 1.2, tracking: CGFloat = 0) -> some View {
        modifier(TextStyle(size: size, weight: weight, lh: lh, tracking: tracking))
    }

    /// 36 semibold gradient headline (.t-grad)
    func gradHeadline(size: CGFloat = 36) -> some View {
        pd(size, .semibold, lh: 1.4)
            .multilineTextAlignment(.center)
            .fixedSize()
            .foregroundStyle(LinearGradient.headline)
    }
}

// MARK: - Layout metrics

/// Design is drawn on 393pt-wide frames with a 54pt status bar and a 34pt home indicator.
struct Metrics {
    var st: CGFloat = 54
    var sb: CGFloat = 34
    var height: CGFloat = 852
    var keyboard: CGFloat = 0

    /// design top offset below the status bar
    func y(_ y: CGFloat) -> CGFloat { st + y - 54 }
    /// design bottom offset above the home indicator
    func b(_ b: CGFloat) -> CGFloat { sb + b - 34 }
}

private struct MetricsKey: EnvironmentKey {
    static let defaultValue = Metrics()
}

extension EnvironmentValues {
    var metrics: Metrics {
        get { self[MetricsKey.self] }
        set { self[MetricsKey.self] = newValue }
    }
}

let designWidth: CGFloat = 393

// MARK: - Positioning helpers

extension View {
    /// absolute position inside a top-leading ZStack
    func at(_ x: CGFloat, _ y: CGFloat) -> some View {
        offset(x: x, y: y)
    }

    /// horizontally centered on the 393 frame at a given top
    func centerX(_ y: CGFloat) -> some View {
        frame(width: designWidth).offset(y: y)
    }

    /// stretch to fill and pin to the bottom with a given inset
    func pinBottom(_ inset: CGFloat) -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, inset)
    }

    func cardStyle(radius: CGFloat = 20) -> some View {
        background(RoundedRectangle(cornerRadius: radius).fill(.white).shadow(color: .black.opacity(0.05), radius: 5))
    }

    func bordered(_ color: Color, radius: CGFloat, width: CGFloat = 1) -> some View {
        overlay(RoundedRectangle(cornerRadius: radius).strokeBorder(color, lineWidth: width))
    }
}

// MARK: - Images

/// Resizable asset image (SVGs are pre-rendered @3x)
func Img(_ name: String) -> some View {
    Image(name).resizable().interpolation(.high)
}

// MARK: - Press feedback

struct PressStyle: ButtonStyle {
    var scale: CGFloat = 0.98
    var dim: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !dim ? scale : 1)
            .brightness(configuration.isPressed && dim ? -0.03 : 0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PressStyle {
    static var press: PressStyle { PressStyle() }
    static func press(_ scale: CGFloat) -> PressStyle { PressStyle(scale: scale) }
    static var dim: PressStyle { PressStyle(dim: true) }
}
