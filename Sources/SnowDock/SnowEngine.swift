import CoreGraphics
import Foundation

enum SnowIntensity: Int, CaseIterable {
    case light = 0
    case cozy = 1
    case heavy = 2
    case blizzard = 3

    var title: String {
        switch self {
        case .light: return "Light Flurry"
        case .cozy: return "Cozy Snow (Default)"
        case .heavy: return "Heavy Snowfall"
        case .blizzard: return "Blizzard"
        }
    }

    var stripFlakesPer1200px: CGFloat {
        switch self {
        case .light: return 36
        case .cozy: return 72
        case .heavy: return 118
        case .blizzard: return 180
        }
    }

    var speedScale: CGFloat {
        switch self {
        case .light: return 0.78
        case .cozy: return 1.00
        case .heavy: return 1.25
        case .blizzard: return 1.65
        }
    }

    var windScale: CGFloat {
        switch self {
        case .light: return 0.65
        case .cozy: return 1.00
        case .heavy: return 1.45
        case .blizzard: return 2.35
        }
    }
}

enum SnowZone: Int, CaseIterable {
    case bottomCompact = 0
    case bottomCozy = 1
    case bottomTall = 2

    var title: String {
        switch self {
        case .bottomCompact: return "Compact Bottom (105px)"
        case .bottomCozy: return "Cozy Bottom (136px — Default)"
        case .bottomTall: return "Tall Bottom (190px)"
        }
    }

    var stripHeight: CGFloat {
        switch self {
        case .bottomCompact: return 105.0
        case .bottomCozy: return 136.0
        case .bottomTall: return 190.0
        }
    }
}

enum SnowAppearance: Int {
    case auto = 0
    case darkCanvas = 1
    case lightCanvas = 2

    var title: String {
        switch self {
        case .auto: return "Auto (Match IDE / System)"
        case .darkCanvas: return "Crisp Winter Night (Dark)"
        case .lightCanvas: return "Frosted Daylight (Light)"
        }
    }
}

enum FlakeKind: Int {
    case powderFine = 0
    case powderFluffy = 1
    case crystalDendrite = 2
    case crystalStar = 3
    case crystalHex = 4
}

struct Snowflake {
    var x: CGFloat
    var y: CGFloat       // AppKit coordinates within strip: 0 = window bottom, height = strip top
    var vx: CGFloat
    var vy: CGFloat
    var size: CGFloat
    var baseAlpha: CGFloat
    var depth: CGFloat   // 0.0 (far) .. 1.0 (near)
    var kind: FlakeKind
    var rotation: CGFloat
    var spinSpeed: CGFloat
    var swayPhase: CGFloat
    var swaySpeed: CGFloat
    var swayAmp: CGFloat
    var flutterPhase: CGFloat
    var twinklePhase: CGFloat
    var twinkleSpeed: CGFloat
}

struct SurfaceGlint {
    var xNorm: CGFloat
    var yOffset: CGFloat
    var age: CGFloat
    var maxAge: CGFloat
    var peakSize: CGFloat
}

final class SnowEngine {
    private(set) var size: CGSize
    private(set) var flakes: [Snowflake] = []
    private(set) var glints: [SurfaceGlint] = []

    /// Multi-layered sculpted snowbanks (distant moonlit ridge + foreground hills + gentle dynamic dust)
    private(set) var frontDrift: [CGFloat] = []
    private(set) var backDrift: [CGFloat] = []
    private(set) var freshAccum: [CGFloat] = []
    private(set) var driftBucketWidth: CGFloat = 10.0

    /// Automatically adapts to the active IDE's bottom status bar height (27pt Zed, 22pt VS Code/Cursor, 0pt Terminals)
    var statusBarHeight: CGFloat = 27.0
    private(set) var elapsed: CGFloat = 0
    private(set) var currentWind: CGFloat = 6.0
    private var targetWind: CGFloat = 6.0
    private var nextWindChange: CGFloat = 4.5
    private var nextGlintTime: CGFloat = 0.4

    var intensity: SnowIntensity = .cozy {
        didSet { reconcileFlakeCount() }
    }
    var zone: SnowZone = .bottomCozy {
        didSet { reconcileFlakeCount() }
    }
    var sculpturesEnabled: Bool = true
    var cursorBreezeEnabled: Bool = true

    init(size: CGSize) {
        self.size = CGSize(width: max(size.width, 320), height: max(size.height, 90))
        rebuildSculptedDrifts(preserveAccum: false)
        seedInitialFlakes()
        seedInitialGlints()
    }

    func resize(to newSize: CGSize) {
        let clamped = CGSize(width: max(newSize.width, 320), height: max(newSize.height, 90))
        guard abs(clamped.width - size.width) > 1 || abs(clamped.height - size.height) > 1 else { return }
        let scaleX = clamped.width / max(size.width, 1)
        let oldAbove = max(size.height - statusBarHeight, 10)
        let newAbove = max(clamped.height - statusBarHeight, 10)
        size = clamped

        for i in flakes.indices {
            flakes[i].x *= scaleX
            let relY = (flakes[i].y - statusBarHeight) / oldAbove
            flakes[i].y = statusBarHeight + relY * newAbove
        }
        rebuildSculptedDrifts(preserveAccum: true)
        reconcileFlakeCount()
    }

    private func targetFlakeCount() -> Int {
        let widthScale = min(max(size.width / 1200.0, 0.45), 2.2)
        let heightScale = min(max((size.height - statusBarHeight) / 100.0, 0.55), 2.0)
        return max(24, Int(round(intensity.stripFlakesPer1200px * widthScale * sqrt(heightScale))))
    }

    private func seedInitialFlakes() {
        flakes.removeAll(keepingCapacity: true)
        for _ in 0..<targetFlakeCount() {
            flakes.append(makeFlake(spawnAtTop: false))
        }
    }

    private func seedInitialGlints() {
        glints.removeAll()
        for _ in 0..<8 {
            glints.append(SurfaceGlint(
                xNorm: CGFloat.random(in: 0.04...0.96),
                yOffset: CGFloat.random(in: 1.5...8.0),
                age: CGFloat.random(in: 0...1.2),
                maxAge: CGFloat.random(in: 1.0...2.0),
                peakSize: CGFloat.random(in: 2.0...3.8)
            ))
        }
    }

    private func reconcileFlakeCount() {
        let target = targetFlakeCount()
        if flakes.count < target {
            for _ in flakes.count..<target {
                flakes.append(makeFlake(spawnAtTop: false))
            }
        } else if flakes.count > target {
            flakes.removeLast(flakes.count - target)
        }
    }

    private func makeFlake(spawnAtTop: Bool) -> Snowflake {
        let r = CGFloat.random(in: 0...1)
        let depth: CGFloat
        let flakeSize: CGFloat
        let baseAlpha: CGFloat
        let fallSpeed: CGFloat
        let kind: FlakeKind

        if r < 0.40 {
            depth = CGFloat.random(in: 0.08...0.34)
            flakeSize = CGFloat.random(in: 0.8...1.35)
            baseAlpha = CGFloat.random(in: 0.35...0.62)
            fallSpeed = CGFloat.random(in: 11...19)
            kind = .powderFine
        } else if r < 0.72 {
            depth = CGFloat.random(in: 0.35...0.68)
            flakeSize = CGFloat.random(in: 1.5...2.3)
            baseAlpha = CGFloat.random(in: 0.62...0.88)
            fallSpeed = CGFloat.random(in: 19...31)
            kind = Bool.random() ? .powderFluffy : .crystalHex
        } else {
            depth = CGFloat.random(in: 0.69...1.0)
            flakeSize = CGFloat.random(in: 2.8...4.6)
            baseAlpha = CGFloat.random(in: 0.78...0.98)
            fallSpeed = CGFloat.random(in: 24...38)
            let crystalPick = Int.random(in: 0..<3)
            kind = crystalPick == 0 ? .crystalDendrite : (crystalPick == 1 ? .crystalStar : .crystalHex)
        }

        let x = CGFloat.random(in: -16...(size.width + 16))
        let minY = statusBarHeight + 4
        let maxY = max(minY + 12, size.height)
        let y = spawnAtTop
            ? size.height + CGFloat.random(in: 2...20)
            : CGFloat.random(in: minY...maxY)

        return Snowflake(
            x: x,
            y: y,
            vx: 0,
            vy: -fallSpeed,
            size: flakeSize,
            baseAlpha: baseAlpha,
            depth: depth,
            kind: kind,
            rotation: CGFloat.random(in: 0...(2 * .pi)),
            spinSpeed: CGFloat.random(in: -1.6...1.6) * (0.4 + 0.6 * depth),
            swayPhase: CGFloat.random(in: 0...(2 * .pi)),
            swaySpeed: CGFloat.random(in: 0.9...2.1),
            swayAmp: CGFloat.random(in: 7...22) * (0.45 + 0.55 * depth),
            flutterPhase: CGFloat.random(in: 0...(2 * .pi)),
            twinklePhase: CGFloat.random(in: 0...(2 * .pi)),
            twinkleSpeed: CGFloat.random(in: 1.5...3.4)
        )
    }

    private func rebuildSculptedDrifts(preserveAccum: Bool) {
        let buckets = max(32, Int(ceil(size.width / driftBucketWidth)) + 1)
        var front = [CGFloat](repeating: 0, count: buckets)
        var back = [CGFloat](repeating: 0, count: buckets)

        func gauss(_ u: CGFloat, _ center: CGFloat, _ sigma: CGFloat, _ amp: CGFloat) -> CGFloat {
            let d = (u - center) / sigma
            return amp * exp(-0.5 * d * d)
        }

        for i in 0..<buckets {
            let u = CGFloat(i) / CGFloat(max(buckets - 1, 1))

            var fh: CGFloat = 6.5
            fh += 3.2 * sin(u * 9.2 + 0.4)
            fh += 1.8 * cos(u * 21.0 - 0.8)
            fh += 0.8 * sin(u * 41.0 + 1.2)
            fh += gauss(u, 0.08, 0.075, 7.5)
            fh += gauss(u, 0.34, 0.068, 9.5)
            fh += gauss(u, 0.56, 0.068, 7.5)
            fh += gauss(u, 0.79, 0.085, 11.5)
            fh += gauss(u, 0.95, 0.055, 7.0)

            let edge = min(1.0, min(u * 22.0, (1.0 - u) * 22.0))
            front[i] = max(4.0, fh * (0.45 + 0.55 * edge))

            var bh: CGFloat = 12.5
            bh += 5.2 * sin(u * 6.8 + 1.9)
            bh += 2.6 * cos(u * 15.5 + 0.3)
            bh += gauss(u, 0.20, 0.09, 9.5)
            bh += gauss(u, 0.46, 0.08, 8.5)
            bh += gauss(u, 0.73, 0.10, 11.5)
            bh += gauss(u, 0.90, 0.07, 9.0)
            back[i] = max(7.0, bh * (0.40 + 0.60 * edge))
        }

        frontDrift = front
        backDrift = back

        if preserveAccum && !freshAccum.isEmpty {
            var resampled = [CGFloat](repeating: 0, count: buckets)
            let oldN = freshAccum.count
            for i in 0..<buckets {
                let t = CGFloat(i) / CGFloat(max(buckets - 1, 1)) * CGFloat(max(oldN - 1, 1))
                let lo = Int(floor(t))
                let hi = min(lo + 1, oldN - 1)
                let f = t - CGFloat(lo)
                resampled[i] = freshAccum[lo] * (1 - f) + freshAccum[hi] * f
            }
            freshAccum = resampled
        } else {
            freshAccum = [CGFloat](repeating: 0, count: buckets)
        }
    }

    func frontSurfaceY(atNorm u: CGFloat) -> CGFloat {
        guard !frontDrift.isEmpty else { return statusBarHeight + 8 }
        let clampedU = max(0, min(1, u))
        let f = clampedU * CGFloat(frontDrift.count - 1)
        let lo = Int(floor(f))
        let hi = min(lo + 1, frontDrift.count - 1)
        let frac = f - CGFloat(lo)
        let baseH = frontDrift[lo] * (1 - frac) + frontDrift[hi] * frac
        let extraH = freshAccum[lo] * (1 - frac) + freshAccum[hi] * frac
        return statusBarHeight + baseH + extraH
    }

    func backSurfaceY(atNorm u: CGFloat) -> CGFloat {
        guard !backDrift.isEmpty else { return statusBarHeight + 14 }
        let clampedU = max(0, min(1, u))
        let f = clampedU * CGFloat(backDrift.count - 1)
        let lo = Int(floor(f))
        let hi = min(lo + 1, backDrift.count - 1)
        let frac = f - CGFloat(lo)
        return statusBarHeight + backDrift[lo] * (1 - frac) + backDrift[hi] * frac
    }

    func frontHeight(atIndex i: Int) -> CGFloat {
        guard i >= 0 && i < frontDrift.count else { return 6 }
        return frontDrift[i] + freshAccum[i]
    }

    func step(dt rawDt: CGFloat, cursorLocal: CGPoint?) {
        let dt = min(max(rawDt, 1.0 / 120.0), 1.0 / 20.0)
        elapsed += dt

        if elapsed >= nextWindChange {
            nextWindChange = elapsed + CGFloat.random(in: 3.5...8.5)
            targetWind = CGFloat.random(in: -14...22) * intensity.windScale
        }
        currentWind += (targetWind - currentWind) * min(1.0, dt * 0.55)

        let speedMul = intensity.speedScale

        for i in flakes.indices {
            var f = flakes[i]
            f.swayPhase += f.swaySpeed * dt
            f.flutterPhase += (f.swaySpeed * 1.9) * dt
            f.twinklePhase += f.twinkleSpeed * dt
            f.rotation += f.spinSpeed * dt

            let flutterLift = sin(f.flutterPhase) * (4.5 * f.depth)
            let swayVx = cos(f.swayPhase) * f.swayAmp + sin(f.flutterPhase * 0.7) * (f.swayAmp * 0.35)
            let windVx = currentWind * (0.35 + 0.65 * f.depth)

            if cursorBreezeEnabled, let cursor = cursorLocal {
                let dx = f.x - cursor.x
                let dy = f.y - cursor.y
                let distSq = dx * dx + dy * dy
                let influenceR: CGFloat = 90.0
                if distSq > 1.0 && distSq < influenceR * influenceR {
                    let dist = sqrt(distSq)
                    let strength = 1.0 - dist / influenceR
                    let push = strength * strength * 125.0 * (0.4 + 0.6 * f.depth)
                    f.vx += (dx / dist) * push * dt
                    f.vx += (-dy / dist) * push * 0.25 * dt
                }
            }

            f.vx *= pow(0.20, dt)
            f.x += (swayVx + windVx + f.vx) * dt
            f.y += (f.vy * speedMul + flutterLift) * dt

            if f.x < -18 { f.x = size.width + 14 }
            else if f.x > size.width + 18 { f.x = -14 }

            let u = f.x / max(size.width, 1)
            let landingY = frontSurfaceY(atNorm: u) - 1.5
            if f.y <= landingY {
                depositFreshSnow(atNorm: u, amount: 0.05 + 0.08 * f.depth)
                f = makeFlake(spawnAtTop: true)
            }

            flakes[i] = f
        }

        if freshAccum.count >= 3 {
            let maxExtra: CGFloat = 4.5
            for i in 1..<(freshAccum.count - 1) {
                let avg = (freshAccum[i - 1] + freshAccum[i + 1]) * 0.5
                var v = freshAccum[i] + (avg - freshAccum[i]) * min(0.08, dt * 0.6)
                if v > maxExtra * 0.82 {
                    v -= (v - maxExtra * 0.82) * dt * 0.25
                }
                freshAccum[i] = min(max(v, 0), maxExtra)
            }
        }

        if elapsed >= nextGlintTime {
            nextGlintTime = elapsed + CGFloat.random(in: 0.25...0.75)
            if glints.count < 16 {
                glints.append(SurfaceGlint(
                    xNorm: CGFloat.random(in: 0.03...0.97),
                    yOffset: CGFloat.random(in: 1.0...7.5),
                    age: 0,
                    maxAge: CGFloat.random(in: 0.8...1.8),
                    peakSize: CGFloat.random(in: 1.8...3.6)
                ))
            }
        }
        for i in glints.indices.reversed() {
            glints[i].age += dt
            if glints[i].age >= glints[i].maxAge {
                glints.remove(at: i)
            }
        }
    }

    private func depositFreshSnow(atNorm u: CGFloat, amount: CGFloat) {
        guard !freshAccum.isEmpty else { return }
        let idx = max(0, min(freshAccum.count - 1, Int(round(u * CGFloat(freshAccum.count - 1)))))
        freshAccum[idx] = min(4.5, freshAccum[idx] + amount)
        if idx > 0 { freshAccum[idx - 1] = min(4.5, freshAccum[idx - 1] + amount * 0.4) }
        if idx + 1 < freshAccum.count { freshAccum[idx + 1] = min(4.5, freshAccum[idx + 1] + amount * 0.4) }
    }

    func currentAlpha(for flake: Snowflake) -> CGFloat {
        let twinkle = 0.84 + 0.16 * sin(flake.twinklePhase)
        var alpha = flake.baseAlpha * twinkle

        let aboveBar = max(24.0, size.height - statusBarHeight)
        let fadeBand = min(aboveBar * 0.48, 56.0)
        if flake.y > size.height - fadeBand {
            let t = max(0, min(1, (size.height - flake.y) / fadeBand))
            alpha *= t * t * (3.0 - 2.0 * t)
        }
        return max(0, min(1, alpha))
    }
}
