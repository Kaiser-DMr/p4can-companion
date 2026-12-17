// App 图标：三条平行光轨（三路 CAN）弯成字母 P，末端亮点为指示头。
// 构建：xcrun swiftc -parse-as-library build/tools/make_icon.swift -o .derived/make-icon
// 运行（在仓库根目录）：./.derived/make-icon P4CANCompanion/Assets.xcassets/AppIcon.appiconset，输出 default / dark / tinted 三套 1024 px
import AppKit
import SwiftUI

enum Look: String, CaseIterable { case standard = "AppIcon", dark = "AppIcon-Dark", tinted = "AppIcon-Tinted" }

func heat(_ p: Double, _ look: Look) -> Color {
    if look == .tinted { return Color(white: 1 - 0.35 * p) }
    let stops: [(Double, Double, Double)] = [(0.10, 0.88, 1), (0.42, 0.42, 1), (1, 0.26, 0.62)]
    let x = min(max(p, 0), 1) * 2, i = min(Int(x), 1), f = x - Double(i), a = stops[i], b = stops[i + 1]
    return Color(red: a.0 + (b.0 - a.0) * f, green: a.1 + (b.1 - a.1) * f, blue: a.2 + (b.2 - a.2) * f)
}

struct Backdrop: View {
    let look: Look
    var body: some View {
        switch look {
        case .tinted: Color.black
        case .dark:
            RadialGradient(colors: [Color(red: 0.05, green: 0.07, blue: 0.16), Color(red: 0.01, green: 0.015, blue: 0.035)],
                           center: .init(x: 0.5, y: 0.4), startRadius: 0, endRadius: 760)
        case .standard:
            ZStack {
                LinearGradient(colors: [Color(red: 0.07, green: 0.10, blue: 0.27), Color(red: 0.02, green: 0.03, blue: 0.10)], startPoint: .top, endPoint: .bottom)
                RadialGradient(colors: [Color(red: 0.25, green: 0.35, blue: 1).opacity(0.34), .clear], center: .init(x: 0.58, y: 0.36), startRadius: 0, endRadius: 560)
            }
        }
    }
}

/// 一条光轨：竖笔向上，圆角转入弧形碗，回到竖笔旁。
func trace(_ d: CGFloat, tail: CGFloat) -> Path {
    let left: CGFloat = 262 + d, top: CGFloat = 196 + d, bottom: CGFloat = 836
    let radius: CGFloat = 222 - d, cx: CGFloat = 560, cy: CGFloat = 196 + 222, corner: CGFloat = 150 - d * 0.62
    var p = Path()
    p.move(to: CGPoint(x: left, y: bottom))
    p.addLine(to: CGPoint(x: left, y: top + corner))
    p.addQuadCurve(to: CGPoint(x: left + corner, y: top), control: CGPoint(x: left, y: top))
    p.addLine(to: CGPoint(x: cx, y: top))
    p.addArc(center: CGPoint(x: cx, y: cy), radius: radius, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
    p.addLine(to: CGPoint(x: tail, y: cy + radius))
    return p
}

struct TraceIcon: View {
    let look: Look
    var body: some View {
        ZStack {
            Backdrop(look: look)
            Canvas { g, _ in
                let width: CGFloat = 50, pitch: CGFloat = 80
                for k in 0..<3 {
                    let path = trace(CGFloat(k) * pitch, tail: 500 + CGFloat(k) * 8)
                    let shift = Double(k) * 0.10
                    let shading = GraphicsContext.Shading.linearGradient(
                        Gradient(colors: [heat(0 + shift, look), heat(0.38 + shift, look), heat(0.9 + shift, look)]),
                        startPoint: CGPoint(x: 250, y: 860), endPoint: CGPoint(x: 790, y: 330))
                    if look != .tinted {
                        var glow = g
                        glow.addFilter(.blur(radius: 26)); glow.opacity = 0.55
                        glow.stroke(path, with: shading, style: StrokeStyle(lineWidth: width, lineCap: .round))
                    }
                    g.stroke(path, with: shading, style: StrokeStyle(lineWidth: width, lineCap: .round))
                }
                // 指示头
                for k in 0..<3 {
                    let c = CGPoint(x: 500 + CGFloat(k) * 8, y: 196 + 444 - CGFloat(k) * pitch)
                    g.fill(Path(ellipseIn: CGRect(x: c.x - 17, y: c.y - 17, width: 34, height: 34)), with: .color(.white))
                }
            }
        }
        .frame(width: 1024, height: 1024)
    }
}

@main
struct MakeIcon {
    @MainActor static func main() throws {
        let out = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        for look in Look.allCases {
            let renderer = ImageRenderer(content: TraceIcon(look: look))
            renderer.isOpaque = true
            guard let image = renderer.cgImage,
                  // 图标不能带 alpha 通道
                  let ctx = CGContext(data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { exit(1) }
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
            let png = NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!
            try png.write(to: out.appendingPathComponent(look.rawValue + ".png"))
        }
    }
}
