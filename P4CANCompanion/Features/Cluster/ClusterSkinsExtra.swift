import SwiftUI

// MARK: - 经典指针

/// 传统双圆表：左侧大表车速（0–240），右侧小表电量，下方挡位与续航 / 温度。
struct ClassicSkin: View {
    let ctx: ClusterSkinContext

    private let ivory = Color(red: 0.96, green: 0.93, blue: 0.85)
    private let needle = Color(red: 0.95, green: 0.22, blue: 0.13)

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.13, green: 0.11, blue: 0.10), Color(red: 0.04, green: 0.035, blue: 0.03)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            Group { if ctx.landscape { landscape } else { portrait } }
                .padding(.horizontal, ctx.inset)
                .padding(.top, 44)
                .padding(.bottom, 10)
        }
    }

    private var landscape: some View {
        let big = min((ctx.size.height - 54) * 0.98, ctx.contentWidth * 0.46)
        return HStack(spacing: ctx.contentWidth * 0.06) {
            speedDial(size: big)
            VStack(spacing: big * 0.06) {
                batteryDial(size: big * 0.62)
                info(size: max(14, big * 0.055))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var portrait: some View {
        let big = min(ctx.contentWidth * 0.94, ctx.size.height * 0.44)
        return VStack(spacing: 22) {
            Spacer(minLength: 0)
            speedDial(size: big)
            HStack(spacing: 18) {
                batteryDial(size: big * 0.5)
                info(size: 16)
            }
            Spacer(minLength: 0)
        }
    }

    private func speedDial(size: CGFloat) -> some View {
        NeedleDial(size: size, value: ctx.speed, range: 0...240, major: 20, minor: 10, redFrom: 200,
                   ink: ivory, needle: needle) {
            VStack(spacing: size * 0.01) {
                SkinOriginBadge(origin: ctx.reading.speedKph.origin)
                Text(ctx.speedText)
                    .font(.system(size: size * 0.15, weight: .semibold, design: .serif))
                    .monospacedDigit()
                    .foregroundStyle(ivory)
                Text("km/h").font(.system(size: size * 0.045, weight: .medium, design: .serif)).foregroundStyle(ivory.opacity(0.6))
            }
            .offset(y: size * 0.27)
        }
    }

    private func batteryDial(size: CGFloat) -> some View {
        NeedleDial(size: size, value: ctx.reading.socPct.value ?? 0, range: 0...100, major: 25, minor: 5, redFrom: nil,
                   ink: ivory, needle: needle) {
            Text(SkinText.pct(ctx.reading.socPct) + "%")
                .font(.system(size: size * 0.13, weight: .semibold, design: .serif))
                .monospacedDigit()
                .foregroundStyle(ivory)
                .offset(y: size * 0.30)
        }
        .accessibilityLabel(L10n.t("电量 ", "Battery ") + SkinText.pct(ctx.reading.socPct) + "%")
    }

    private func info(size: CGFloat) -> some View {
        VStack(spacing: 10) {
            SkinGearRow(gear: ctx.reading.gear.value, fontSize: size * 1.5, active: ivory)
            HStack(spacing: 20) {
                SkinStat(title: L10n.t("续航", "Range"), value: SkinText.km(ctx.reading.rangeKm), unit: "km", valueColor: ivory, size: size, align: .center)
                SkinStat(title: L10n.t("车外", "Outside"), value: SkinText.temp(ctx.reading.outsideC), unit: "°C", valueColor: ivory, size: size, align: .center)
            }
        }
    }
}

/// 270° 指针表盘：刻度、数字与指针；中间叠加 `center`。
private struct NeedleDial<Center: View>: View {
    let size: CGFloat
    let value: Double
    let range: ClosedRange<Double>
    let major: Double
    let minor: Double
    let redFrom: Double?
    let ink: Color
    let needle: Color
    @ViewBuilder let center: () -> Center

    private var fraction: Double {
        min(max((value - range.lowerBound) / (range.upperBound - range.lowerBound), 0), 1)
    }

    var body: some View {
        ZStack {
            Circle().fill(RadialGradient(colors: [Color(white: 0.12), Color(white: 0.03)], center: .center, startRadius: 0, endRadius: size / 2))
            Circle().strokeBorder(LinearGradient(colors: [Color(white: 0.85), Color(white: 0.25), Color(white: 0.6)],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: size * 0.018)
            Canvas { g, canvas in drawScale(&g, size: canvas) }
            center()
            // 指针
            Capsule()
                .fill(needle)
                .frame(width: size * 0.014, height: size * 0.42)
                .offset(y: -size * 0.15)
                .rotationEffect(.degrees(-135 + 270 * fraction))
                .shadow(color: .black.opacity(0.6), radius: 3, y: 2)
                .animation(.linear(duration: 0.25), value: fraction)
            Circle().fill(Color(white: 0.16)).frame(width: size * 0.09)
            Circle().strokeBorder(Color(white: 0.5), lineWidth: 1).frame(width: size * 0.09)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .combine)
    }

    private func drawScale(_ g: inout GraphicsContext, size canvas: CGSize) {
        let c = CGPoint(x: canvas.width / 2, y: canvas.height / 2)
        let r = canvas.width / 2
        let span = range.upperBound - range.lowerBound
        for step in 0...Int((span / minor).rounded()) {
            let v = range.lowerBound + Double(step) * minor
            let angle = (-225 + 270 * (v - range.lowerBound) / span) * .pi / 180
            let isMajor = v.truncatingRemainder(dividingBy: major) == 0
            let red = redFrom.map { v >= $0 } ?? false
            var tick = Path()
            tick.move(to: CGPoint(x: c.x + cos(angle) * r * 0.93, y: c.y + sin(angle) * r * 0.93))
            tick.addLine(to: CGPoint(x: c.x + cos(angle) * r * (isMajor ? 0.83 : 0.88), y: c.y + sin(angle) * r * (isMajor ? 0.83 : 0.88)))
            g.stroke(tick, with: .color(red ? needle : ink.opacity(isMajor ? 1 : 0.5)), lineWidth: isMajor ? r * 0.018 : r * 0.009)
            if isMajor {
                g.draw(Text(String(format: "%.0f", v))
                    .font(.system(size: r * 0.105, weight: .medium, design: .serif))
                    .foregroundColor(red ? needle : ink),
                       at: CGPoint(x: c.x + cos(angle) * r * 0.70, y: c.y + sin(angle) * r * 0.70))
            }
        }
    }
}

// MARK: - 复古数码

/// 80 年代数码仪表：七段数码管车速，上方一排逐级升高的光柱表示车速，下方分段条表示电量。
struct RetroSkin: View {
    let ctx: ClusterSkinContext

    private let cyan = Color(red: 0.25, green: 0.95, blue: 0.85)
    private let amber = Color(red: 1, green: 0.66, blue: 0.10)
    private let red = Color(red: 1, green: 0.25, blue: 0.18)

    var body: some View {
        ZStack {
            Color(red: 0.01, green: 0.03, blue: 0.035).ignoresSafeArea()
            VStack(spacing: ctx.landscape ? 10 : 26) {
                if !ctx.landscape { Spacer(minLength: 0) }
                speedBars.frame(height: ctx.size.height * (ctx.landscape ? 0.22 : 0.14))
                if ctx.landscape {
                    HStack(alignment: .center) {
                        leftColumn.frame(width: ctx.contentWidth * 0.2, alignment: .leading)
                        Spacer(minLength: 0)
                        digits(height: ctx.size.height * 0.36)
                        Spacer(minLength: 0)
                        rightColumn.frame(width: ctx.contentWidth * 0.2, alignment: .trailing)
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    digits(height: ctx.contentWidth * 0.42)
                    HStack { leftColumn; Spacer(); rightColumn }
                }
                batteryBar
                if !ctx.landscape { Spacer(minLength: 0) }
            }
            .padding(.horizontal, ctx.inset)
            .padding(.top, 50)
            .padding(.bottom, 12)
        }
    }

    private var speedBars: some View {
        Canvas { g, size in
            let count = 40
            let lit = Int((min(ctx.speed / 200, 1) * Double(count)).rounded(.up))
            let slot = size.width / CGFloat(count)
            for i in 0..<count {
                let p = Double(i) / Double(count - 1)
                let h = size.height * (0.22 + 0.78 * pow(p, 1.4))
                let rect = CGRect(x: CGFloat(i) * slot, y: size.height - h, width: slot * 0.68, height: h)
                let color = p > 0.8 ? red : (p > 0.6 ? amber : cyan)
                g.fill(Path(rect), with: .color(color.opacity(i < lit ? 1 : 0.13)))
            }
        }
        .accessibilityHidden(true)
    }

    private func digits(height: CGFloat) -> some View {
        VStack(spacing: 8) {
            SevenSegment(text: ctx.speedText, places: 3, color: cyan)
                .frame(width: height * 1.85, height: height)
                .shadow(color: cyan.opacity(0.55 + 0.4 * ctx.launch), radius: 12)
            HStack(spacing: 10) {
                Text("KM/H").font(.system(size: 15, weight: .bold, design: .monospaced)).foregroundStyle(cyan.opacity(0.7))
                SkinOriginBadge(origin: ctx.reading.speedKph.origin)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(L10n.t("车速 ", "Speed ") + ctx.speedText + " km/h")
    }

    private var leftColumn: some View {
        VStack(alignment: .leading, spacing: 14) {
            SkinGearRow(gear: ctx.reading.gear.value, fontSize: 24, active: cyan, boxed: false)
            HStack(spacing: 8) {
                lamp("AP", ctx.reading.apActive.value)
                lamp("NOA", ctx.reading.noaActive.value)
            }
        }
    }

    private var rightColumn: some View {
        VStack(alignment: .trailing, spacing: 14) {
            SkinStat(title: L10n.t("续航", "RANGE"), value: SkinText.km(ctx.reading.rangeKm), unit: "km", valueColor: amber, size: 22, align: .trailing)
            SkinStat(title: L10n.t("车外", "OUTSIDE"), value: SkinText.temp(ctx.reading.outsideC), unit: "°C", valueColor: amber, size: 18, align: .trailing)
        }
    }

    private func lamp(_ title: String, _ on: Bool?) -> some View {
        Text(title)
            .font(.system(size: 13, weight: .bold, design: .monospaced))
            .foregroundStyle(on == true ? Color.black : cyan.opacity(0.45))
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(on == true ? cyan : cyan.opacity(0.10), in: RoundedRectangle(cornerRadius: 3))
    }

    private var batteryBar: some View {
        let soc = ctx.reading.socPct.value
        let lit = Int(((soc ?? 0) / 5).rounded(.up))
        return HStack(spacing: 10) {
            Text("E").foregroundStyle(red)
            HStack(spacing: 3) {
                ForEach(0..<20, id: \.self) { i in
                    Rectangle().fill((i < 4 ? red : cyan).opacity(i < lit ? 1 : 0.13)).frame(height: 14)
                }
            }
            Text("F").foregroundStyle(cyan)
            Text(SkinText.pct(ctx.reading.socPct) + "%").monospacedDigit().foregroundStyle(cyan)
        }
        .font(.system(size: 15, weight: .bold, design: .monospaced))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(L10n.t("电量 ", "Battery ") + SkinText.pct(ctx.reading.socPct) + "%")
    }
}

/// 七段数码管；未点亮的段保留暗影。数字右对齐，其他字符显示为中间一横。
private struct SevenSegment: View {
    let text: String
    let places: Int
    let color: Color

    /// 段序：上、右上、右下、下、左下、左上、中。
    private static let map: [Character: [Bool]] = [
        "0": [true, true, true, true, true, true, false],
        "1": [false, true, true, false, false, false, false],
        "2": [true, true, false, true, true, false, true],
        "3": [true, true, true, true, false, false, true],
        "4": [false, true, true, false, false, true, true],
        "5": [true, false, true, true, false, true, true],
        "6": [true, false, true, true, true, true, true],
        "7": [true, true, true, false, false, false, false],
        "8": [true, true, true, true, true, true, true],
        "9": [true, true, true, true, false, true, true],
        "-": [false, false, false, false, false, false, true],
    ]

    var body: some View {
        Canvas { g, size in
            let chars = Array(text.suffix(places))
            let slot = size.width / CGFloat(places)
            let w = slot * 0.78, h = size.height, t = w * 0.17
            g.concatenate(CGAffineTransform(a: 1, b: 0, c: -0.08, d: 1, tx: h * 0.06, ty: 0))
            for place in 0..<places {
                let index = place - (places - chars.count)
                let on = index >= 0 ? Self.map[chars[index]] : nil
                let x = CGFloat(place) * slot + (slot - w) / 2
                for (i, path) in segments(x: x, w: w, h: h, t: t).enumerated() {
                    g.fill(path, with: .color(color.opacity(on?[i] == true ? 1 : 0.07)))
                }
            }
        }
    }

    private func segments(x: CGFloat, w: CGFloat, h: CGFloat, t: CGFloat) -> [Path] {
        let gap = t * 0.14, half = t / 2, mid = h / 2
        func horizontal(_ y: CGFloat) -> Path {
            polygon([(x + half + gap, y), (x + t + gap, y - half), (x + w - t - gap, y - half),
                     (x + w - half - gap, y), (x + w - t - gap, y + half), (x + t + gap, y + half)])
        }
        func vertical(_ cx: CGFloat, _ y0: CGFloat, _ y1: CGFloat) -> Path {
            polygon([(cx, y0 + gap), (cx + half, y0 + half + gap), (cx + half, y1 - half - gap),
                     (cx, y1 - gap), (cx - half, y1 - half - gap), (cx - half, y0 + half + gap)])
        }
        let left = x + half, right = x + w - half
        return [horizontal(half), vertical(right, half, mid), vertical(right, mid, h - half),
                horizontal(h - half), vertical(left, mid, h - half), vertical(left, half, mid), horizontal(mid)]
    }

    private func polygon(_ points: [(CGFloat, CGFloat)]) -> Path {
        var p = Path()
        p.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
        p.closeSubpath()
        return p
    }
}

// MARK: - 落日公路

/// 合成器浪潮风格：条纹落日、紫色天空，网格路面朝驾驶者流动，流速跟随车速；倒挡时反向流动。
struct SunsetSkin: View {
    let ctx: ClusterSkinContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var road = RoadScroll()

    private let pink = Color(red: 1, green: 0.25, blue: 0.65)
    private let gold = Color(red: 1, green: 0.80, blue: 0.30)

    var body: some View {
        ZStack {
            TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { tl in
                Canvas(opaque: true, rendersAsynchronously: true) { g, size in
                    let reverse = ctx.reading.gear.value == "R"
                    draw(&g, size: size, offset: road.offset(at: tl.date, speedKph: reverse ? -ctx.speed : ctx.speed))
                }
            }
            .ignoresSafeArea()
            foreground
                .padding(.horizontal, ctx.inset)
                .padding(.top, 44)
                .padding(.bottom, 12)
        }
    }

    private var horizon: Double { ctx.landscape ? 0.60 : 0.50 }

    private func draw(_ g: inout GraphicsContext, size: CGSize, offset: Double) {
        let hy = size.height * horizon
        g.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: hy)), with: .linearGradient(
            Gradient(colors: [Color(red: 0.06, green: 0.02, blue: 0.18), Color(red: 0.36, green: 0.06, blue: 0.42), Color(red: 0.85, green: 0.22, blue: 0.45)]),
            startPoint: .zero, endPoint: CGPoint(x: 0, y: hy)))

        // 落日：下半部分用天空色横条切开。
        let r = min(size.width, size.height) * 0.34
        let center = CGPoint(x: size.width / 2, y: hy - r * 0.35)
        var sun = g
        sun.clip(to: Path(CGRect(x: 0, y: 0, width: size.width, height: hy)))
        sun.fill(Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)), with: .linearGradient(
            Gradient(colors: [gold, pink]), startPoint: CGPoint(x: 0, y: center.y - r), endPoint: CGPoint(x: 0, y: hy)))
        for i in 0..<5 {
            let y = center.y + r * (-0.15 + 0.12 * Double(i))
            sun.fill(Path(CGRect(x: center.x - r, y: y, width: r * 2, height: 2 + Double(i) * 1.6)),
                     with: .color(Color(red: 0.55, green: 0.12, blue: 0.44)))
        }

        // 路面
        g.fill(Path(CGRect(x: 0, y: hy, width: size.width, height: size.height - hy)), with: .linearGradient(
            Gradient(colors: [Color(red: 0.20, green: 0.03, blue: 0.28), Color(red: 0.03, green: 0.01, blue: 0.09)]),
            startPoint: CGPoint(x: 0, y: hy), endPoint: CGPoint(x: 0, y: size.height)))
        let depth = size.height - hy
        var lines = Path()
        for i in -16...16 {
            lines.move(to: CGPoint(x: size.width / 2 + Double(i) * size.width * 0.02, y: hy))
            lines.addLine(to: CGPoint(x: size.width / 2 + Double(i) * size.width * 0.20, y: size.height))
        }
        // 横线按 1 / 距离透视；offset 为 0…1 的格内位移。
        for i in 0..<18 {
            let distance = Double(i) + 1 - offset
            guard distance > 0.05 else { continue }
            let y = hy + depth / (1 + (distance - 0.05) * 0.8)
            lines.move(to: CGPoint(x: 0, y: y)); lines.addLine(to: CGPoint(x: size.width, y: y))
        }
        g.stroke(lines, with: .color(pink.opacity(0.25)), lineWidth: 4)
        g.stroke(lines, with: .color(pink.opacity(0.9)), lineWidth: 1.2)
        g.fill(Path(CGRect(x: 0, y: hy - 1, width: size.width, height: 2)), with: .color(gold.opacity(0.9)))
    }

    private var foreground: some View {
        let speedSize = ctx.landscape ? ctx.size.height * 0.42 : ctx.contentWidth * 0.42
        return VStack(spacing: 0) {
            Spacer(minLength: 0)
            Text(ctx.speedText)
                .font(.system(size: speedSize, weight: .black).italic())
                .monospacedDigit()
                .foregroundStyle(.white)
                .shadow(color: Color(red: 0.2, green: 0, blue: 0.3), radius: 2, x: 3, y: 4)
                .shadow(color: pink.opacity(0.6 + 0.4 * ctx.launch), radius: 18)
                .lineLimit(1).minimumScaleFactor(0.5)
            HStack(spacing: 10) {
                Text("KM/H").font(.system(size: 16, weight: .heavy).italic()).foregroundStyle(gold)
                SkinOriginBadge(origin: ctx.reading.speedKph.origin)
            }
            .shadow(color: .black.opacity(0.7), radius: 4)
            Spacer(minLength: 0)
            if !ctx.landscape {
                SkinGearRow(gear: ctx.reading.gear.value, fontSize: 34, active: gold).padding(.bottom, 24)
            }
            HStack(alignment: .bottom) {
                SkinStat(title: L10n.t("电量", "Battery"), value: SkinText.pct(ctx.reading.socPct), unit: "%", size: 24)
                Spacer()
                if ctx.landscape {
                    SkinGearRow(gear: ctx.reading.gear.value, fontSize: 28, active: gold)
                    Spacer()
                }
                SkinStat(title: L10n.t("续航", "Range"), value: SkinText.km(ctx.reading.rangeKm), unit: "km", size: 24, align: .trailing)
            }
            .shadow(color: .black, radius: 5)
        }
    }
}

/// 路面位移：对车速积分，保证变速时不跳动。
private final class RoadScroll {
    private var position = 0.0
    private var lastAt: Date?

    func offset(at date: Date, speedKph: Double) -> Double {
        if let lastAt {
            let dt = min(max(date.timeIntervalSince(lastAt), 0), 0.1)
            position += speedKph / 3.6 * dt / 6
            position -= position.rounded(.down)
        }
        lastAt = date
        return position
    }
}

// MARK: - 抬头显示

/// 纯黑底、只留车速 / 挡位 / AP / 电量。开启镜像后把手机平放在仪表台上，前挡风玻璃里的倒影是正的。
struct HUDSkin: View {
    let ctx: ClusterSkinContext
    @AppStorage("p4can.cluster.hudMirror") private var mirrored = false

    private let green = Color(red: 0.35, green: 1, blue: 0.45)

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            content
                .scaleEffect(x: 1, y: mirrored ? -1 : 1)
                .padding(.horizontal, ctx.inset)
                .padding(.top, 44)
                .padding(.bottom, 56)
            VStack {
                Spacer()
                Button { mirrored.toggle(); Haptics.impact() } label: {
                    Label(mirrored ? L10n.t("取消镜像", "Unmirror") : L10n.t("镜像投影", "Mirror"),
                          systemImage: "arrow.up.and.down.righttriangle.up.righttriangle.down")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.55))
                        .frame(minHeight: 44)
                        .padding(.horizontal, 14)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 4)
        }
    }

    private var content: some View {
        let speedSize = ctx.landscape ? ctx.size.height * 0.56 : ctx.contentWidth * 0.5
        return VStack(spacing: ctx.landscape ? 0 : 20) {
            Spacer(minLength: 0)
            HStack(alignment: .center) {
                if ctx.landscape { gear(size: ctx.size.height * 0.24).frame(width: ctx.contentWidth * 0.18) }
                VStack(spacing: 0) {
                    Text(ctx.speedText)
                        .font(.system(size: speedSize, weight: .bold).width(.condensed))
                        .monospacedDigit()
                        .foregroundStyle(green)
                        .lineLimit(1).minimumScaleFactor(0.5)
                    HStack(spacing: 10) {
                        Text("km/h").font(.system(size: 18, weight: .semibold)).foregroundStyle(green.opacity(0.75))
                        SkinOriginBadge(origin: ctx.reading.speedKph.origin, fontSize: 14)
                    }
                }
                .frame(maxWidth: .infinity)
                if ctx.landscape { side.frame(width: ctx.contentWidth * 0.18) }
            }
            if !ctx.landscape {
                HStack { gear(size: 64); Spacer(); side }.padding(.horizontal, 24)
            }
            Spacer(minLength: 0)
        }
    }

    private func gear(size: CGFloat) -> some View {
        Text(ctx.reading.gear.value ?? "–")
            .font(.system(size: size, weight: .heavy))
            .foregroundStyle(ctx.reading.gear.value == "R" ? Color.p4Warn : green)
            .accessibilityLabel(L10n.t("挡位 ", "Gear ") + (ctx.reading.gear.value ?? L10n.t("无数据", "no data")))
    }

    private var side: some View {
        VStack(spacing: 10) {
            Text(SkinText.pct(ctx.reading.socPct) + "%")
                .font(.system(size: 30, weight: .bold)).monospacedDigit()
                .foregroundStyle(green)
            if ctx.reading.noaActive.value == true {
                assist("NOA")
            } else if ctx.reading.apActive.value == true {
                assist("AP")
            }
        }
    }

    private func assist(_ title: String) -> some View {
        Text(title).font(.system(size: 24, weight: .heavy)).foregroundStyle(Color(red: 0.45, green: 0.8, blue: 1))
    }
}
