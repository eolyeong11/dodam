import SwiftUI

/// Plays the Figma "motion" component sets (variants chained with After-delay → Smart Animate).
///   layers[i] = { si: image index, w0, h0: base size, a,b,c,d: base rotation baked into the export, dx,dy: render-bounds offset }
///   steps[k]  = { delay, dur, ease, s: per layer [a,b,c,d,e,f,w,h,opacity] | 0 (hidden) }
/// After step k is shown for `delay` seconds, the layers animate to step k+1 over `dur` with `ease`.
struct MotionData: Decodable {
    struct Layer: Decodable {
        let si: Int
        let w0, h0, a, b, c, d, dx, dy: Double
    }

    struct Step: Decodable {
        let delay, dur: Double
        let ease: String
        let s: [[Double]?]

        enum CodingKeys: String, CodingKey { case delay, dur, ease, s }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            delay = try c.decode(Double.self, forKey: .delay)
            dur = try c.decode(Double.self, forKey: .dur)
            ease = try c.decode(String.self, forKey: .ease)
            var arr = try c.nestedUnkeyedContainer(forKey: .s)
            var out: [[Double]?] = []
            while !arr.isAtEnd {
                if let v = try? arr.decode([Double].self) { out.append(v) } else { _ = try? arr.decode(Double.self); out.append(nil) }
            }
            s = out
        }
    }

    let w, h: Double
    let loopTo: Int
    let layers: [Layer]
    let steps: [Step]
    let sizes: [[Double]]

    private static var cache: [String: MotionData] = [:]

    static func load(_ name: String) -> MotionData? {
        if let d = cache[name] { return d }
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let d = try? JSONDecoder().decode(MotionData.self, from: data) else { return nil }
        cache[name] = d
        return d
    }
}

struct MotionView: View {
    let name: String
    let width: CGFloat
    @State private var start = Date()

    init(_ name: String, width: CGFloat) {
        self.name = name
        self.width = width
    }

    var body: some View {
        if let d = MotionData.load(name) {
            let height = width * d.h / d.w
            // layers may overflow the frame (glows, arms), so draw on a larger canvas
            let pad: CGFloat = 200
            TimelineView(.animation) { tl in
                let t = tl.date.timeIntervalSince(start)
                Canvas { ctx, _ in
                    ctx.translateBy(x: pad, y: pad)
                    ctx.scaleBy(x: width / d.w, y: width / d.w)
                    let frames = MotionPlayer.frames(d, at: t)
                    for (i, layer) in d.layers.enumerated() {
                        guard let f = frames[i], f.opacity > 0.001 else { continue }
                        var c = ctx
                        c.opacity = f.opacity
                        c.concatenate(f.matrix)
                        c.concatenate(CGAffineTransform(scaleX: f.w / layer.w0, y: f.h / layer.h0))
                        // undo the rotation baked into the exported image and shift by its effect padding
                        let det = layer.a * layer.d - layer.b * layer.c
                        c.concatenate(CGAffineTransform(a: layer.d / det, b: -layer.b / det, c: -layer.c / det, d: layer.a / det, tx: 0, ty: 0))
                        c.concatenate(CGAffineTransform(translationX: layer.dx, y: layer.dy))
                        let size = d.sizes[layer.si]
                        c.draw(Image("m-\(name)-\(layer.si)"), in: CGRect(x: 0, y: 0, width: size[0], height: size[1]))
                    }
                }
                .frame(width: width + pad * 2, height: height + pad * 2)
            }
            .frame(width: width, height: height)
            .allowsHitTesting(false)
            .onAppear { start = Date() }
        }
    }
}

enum MotionPlayer {
    struct Frame {
        var matrix: CGAffineTransform
        var w, h, opacity: Double
    }

    private static func frame(_ s: [Double]) -> Frame {
        Frame(matrix: CGAffineTransform(a: s[0], b: s[1], c: s[2], d: s[3], tx: s[4], ty: s[5]), w: s[6], h: s[7], opacity: s[8])
    }

    /// layer states at time t (seconds since start)
    static func frames(_ d: MotionData, at time: Double) -> [Frame?] {
        let n = d.steps.count
        let next = { (k: Int) in k + 1 < n ? k + 1 : d.loopTo }
        let seg = { (k: Int) in d.steps[k].delay + d.steps[k].dur }
        let prefix = (0..<d.loopTo).reduce(0) { $0 + seg($1) }
        let cycle = (d.loopTo..<n).reduce(0) { $0 + seg($1) }
        var t = time < prefix || cycle <= 0 ? time : prefix + (time - prefix).truncatingRemainder(dividingBy: cycle)

        var k = 0
        for _ in 0..<(n * 2 + 2) {
            let st = d.steps[k]
            if t < st.delay { return rest(d, k) }
            t -= st.delay
            if t < st.dur { return blend(d, from: k, to: next(k), p: ease(st.ease, t / st.dur)) }
            t -= st.dur
            k = next(k)
        }
        return rest(d, k)
    }

    private static func rest(_ d: MotionData, _ k: Int) -> [Frame?] {
        d.steps[k].s.map { $0.map(frame) }
    }

    private static func blend(_ d: MotionData, from: Int, to: Int, p: Double) -> [Frame?] {
        let a = d.steps[from].s, b = d.steps[to].s
        return a.indices.map { i in
            switch (a[i], b[i]) {
            case let (x?, y?):
                let fx = frame(x), fy = frame(y)
                return Frame(matrix: lerp(fx.matrix, fy.matrix, p),
                             w: fx.w + (fy.w - fx.w) * p, h: fx.h + (fy.h - fx.h) * p,
                             opacity: fx.opacity + (fy.opacity - fx.opacity) * p)
            case let (x?, nil): // disappearing: stays in place and fades out
                var f = frame(x); f.opacity *= (1 - p); return f
            case let (nil, y?): // appearing: jumps to its destination and fades in
                var f = frame(y); f.opacity *= p; return f
            default: return nil
            }
        }
    }

    // MARK: matrix interpolation (decompose → lerp → recompose, like CSS)

    private struct Parts { var tx, ty, angle, sx, sy, shear: Double }

    private static func decompose(_ m: CGAffineTransform) -> Parts {
        let angle = atan2(m.b, m.a)
        let cs = cos(angle), sn = sin(angle)
        let sx = cs * m.a + sn * m.b
        let shear = cs * m.c + sn * m.d
        let sy = -sn * m.c + cs * m.d
        return Parts(tx: m.tx, ty: m.ty, angle: angle, sx: sx, sy: sy, shear: shear)
    }

    private static func recompose(_ p: Parts) -> CGAffineTransform {
        let cs = cos(p.angle), sn = sin(p.angle)
        return CGAffineTransform(a: p.sx * cs, b: p.sx * sn,
                                 c: p.shear * cs - p.sy * sn, d: p.shear * sn + p.sy * cs,
                                 tx: p.tx, ty: p.ty)
    }

    private static func lerp(_ a: CGAffineTransform, _ b: CGAffineTransform, _ t: Double) -> CGAffineTransform {
        if a == b { return a }
        var pa = decompose(a), pb = decompose(b)
        if pa.angle == 0 { pa.angle = 2 * .pi }
        if pb.angle == 0 { pb.angle = 2 * .pi }
        if abs(pa.angle - pb.angle) > .pi {
            if pa.angle > pb.angle { pa.angle -= 2 * .pi } else { pb.angle -= 2 * .pi }
        }
        let l = { (x: Double, y: Double) in x + (y - x) * t }
        return recompose(Parts(tx: l(pa.tx, pb.tx), ty: l(pa.ty, pb.ty), angle: l(pa.angle, pb.angle),
                               sx: l(pa.sx, pb.sx), sy: l(pa.sy, pb.sy), shear: l(pa.shear, pb.shear)))
    }

    // MARK: Figma easing presets

    private static func ease(_ name: String, _ x: Double) -> Double {
        switch name {
        case "EASE_IN_AND_OUT": bezier(0.42, 0, 0.58, 1, x)
        case "EASE_IN": bezier(0.42, 0, 1, 1, x)
        case "EASE_OUT": bezier(0, 0, 0.58, 1, x)
        default: x
        }
    }

    private static func bezier(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x: Double) -> Double {
        let cx = 3 * x1, bx = 3 * (x2 - x1) - cx, ax = 1 - cx - bx
        let cy = 3 * y1, by = 3 * (y2 - y1) - cy, ay = 1 - cy - by
        func sx(_ t: Double) -> Double { ((ax * t + bx) * t + cx) * t }
        func sy(_ t: Double) -> Double { ((ay * t + by) * t + cy) * t }
        func dx(_ t: Double) -> Double { (3 * ax * t + 2 * bx) * t + cx }
        var t = x
        for _ in 0..<8 {
            let e = sx(t) - x
            if abs(e) < 1e-6 { break }
            let d = dx(t)
            if abs(d) < 1e-6 { break }
            t -= e / d
        }
        t = min(1, max(0, t))
        return sy(t)
    }
}
