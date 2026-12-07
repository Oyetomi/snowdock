import AppKit
import CoreGraphics

/// Handcrafted procedural winter diorama artwork:
/// Realistic 3D-shaded snowdrifts, crystalline snowflakes, Snowman, Fairytale Snow Castle, Igloo, and Frosted Pines.
enum WinterArt {
    static let cs = CGColorSpaceCreateDeviceRGB()

    // MARK: - Pre-rendered Crisp Retina Snowflake Sprites

    static func makeFlakeSprites(isLight: Bool) -> [FlakeKind: CGImage] {
        var out: [FlakeKind: CGImage] = [:]
        out[.powderFine] = makePowderSprite(px: 16, fluffy: false, isLight: isLight)
        out[.powderFluffy] = makePowderSprite(px: 24, fluffy: true, isLight: isLight)
        out[.crystalDendrite] = makeCrystalSprite(px: 48, style: 0, isLight: isLight)
        out[.crystalStar] = makeCrystalSprite(px: 48, style: 1, isLight: isLight)
        out[.crystalHex] = makeCrystalSprite(px: 40, style: 2, isLight: isLight)
        return out
    }

    private static func makePowderSprite(px: Int, fluffy: Bool, isLight: Bool) -> CGImage? {
        guard let ctx = makeBitmap(px: px) else { return nil }
        let c = CGFloat(px) * 0.5
        let r = c * (fluffy ? 0.92 : 0.80)
        let col: (CGFloat, CGFloat, CGFloat) = isLight ? (0.48, 0.60, 0.74) : (0.97, 0.99, 1.00)

        let colors = [
            CGColor(colorSpace: cs, components: [col.0, col.1, col.2, 1.0])!,
            CGColor(colorSpace: cs, components: [col.0, col.1, col.2, fluffy ? 0.92 : 0.85])!,
            CGColor(colorSpace: cs, components: [col.0, col.1, col.2, fluffy ? 0.35 : 0.15])!,
            CGColor(colorSpace: cs, components: [col.0, col.1, col.2, 0.0])!
        ] as CFArray
        if let g = CGGradient(colorsSpace: cs, colors: colors, locations: [0.0, 0.45, 0.74, 1.0]) {
            ctx.drawRadialGradient(g, startCenter: CGPoint(x: c, y: c), startRadius: 0, endCenter: CGPoint(x: c, y: c), endRadius: r, options: [])
        }
        return ctx.makeImage()
    }

    /// Draws authentic 6-fold symmetrical ice crystal snowflakes at Retina resolution.
    private static func makeCrystalSprite(px: Int, style: Int, isLight: Bool) -> CGImage? {
        guard let ctx = makeBitmap(px: px) else { return nil }
        let c = CGFloat(px) * 0.5
        let R = c * 0.82

        // Soft ice aura behind crystal
        let glowCol: (CGFloat, CGFloat, CGFloat) = isLight ? (0.46, 0.58, 0.72) : (0.86, 0.95, 1.00)
        let glowColors = [
            CGColor(colorSpace: cs, components: [glowCol.0, glowCol.1, glowCol.2, isLight ? 0.22 : 0.30])!,
            CGColor(colorSpace: cs, components: [glowCol.0, glowCol.1, glowCol.2, 0.0])!
        ] as CFArray
        if let g = CGGradient(colorsSpace: cs, colors: glowColors, locations: [0.0, 1.0]) {
            ctx.drawRadialGradient(g, startCenter: CGPoint(x: c, y: c), startRadius: 0, endCenter: CGPoint(x: c, y: c), endRadius: c * 0.95, options: [])
        }

        ctx.translateBy(x: c, y: c)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)

        if isLight {
            ctx.setStrokeColor(red: 0.38, green: 0.50, blue: 0.65, alpha: 0.95)
            ctx.setFillColor(red: 0.45, green: 0.57, blue: 0.72, alpha: 0.95)
        } else {
            ctx.setStrokeColor(red: 0.96, green: 0.99, blue: 1.00, alpha: 0.98)
            ctx.setFillColor(red: 0.98, green: 0.99, blue: 1.00, alpha: 0.98)
        }

        for arm in 0..<6 {
            ctx.saveGState()
            ctx.rotate(by: CGFloat(arm) * (.pi / 3.0))

            if style == 0 {
                // Classic dendrite with dual chevron branches
                ctx.setLineWidth(max(1.5, CGFloat(px) * 0.045))
                ctx.move(to: .zero)
                ctx.addLine(to: CGPoint(x: 0, y: R))
                ctx.strokePath()

                ctx.setLineWidth(max(1.2, CGFloat(px) * 0.036))
                for (pos, len) in [(0.42, 0.26), (0.70, 0.22)] {
                    let y0 = R * CGFloat(pos)
                    let bLen = R * CGFloat(len)
                    ctx.move(to: CGPoint(x: 0, y: y0))
                    ctx.addLine(to: CGPoint(x: -bLen * 0.78, y: y0 + bLen * 0.62))
                    ctx.move(to: CGPoint(x: 0, y: y0))
                    ctx.addLine(to: CGPoint(x: bLen * 0.78, y: y0 + bLen * 0.62))
                    ctx.strokePath()
                }
            } else if style == 1 {
                // Crisp starry crystal with diamond tip
                ctx.setLineWidth(max(1.5, CGFloat(px) * 0.048))
                ctx.move(to: .zero)
                ctx.addLine(to: CGPoint(x: 0, y: R * 0.96))
                ctx.strokePath()

                let y1 = R * 0.52
                let b1 = R * 0.28
                ctx.setLineWidth(max(1.2, CGFloat(px) * 0.035))
                ctx.move(to: CGPoint(x: -b1 * 0.7, y: y1 + b1 * 0.5))
                ctx.addLine(to: CGPoint(x: 0, y: y1))
                ctx.addLine(to: CGPoint(x: b1 * 0.7, y: y1 + b1 * 0.5))
                ctx.strokePath()

                ctx.fillEllipse(in: CGRect(x: -1.6, y: R * 0.88, width: 3.2, height: 3.2))
            } else {
                // Hex plate + short crystal needles
                ctx.setLineWidth(max(1.4, CGFloat(px) * 0.048))
                ctx.move(to: .zero)
                ctx.addLine(to: CGPoint(x: 0, y: R * 0.86))
                ctx.strokePath()

                let hexR = R * 0.42
                ctx.setLineWidth(max(1.2, CGFloat(px) * 0.038))
                ctx.move(to: CGPoint(x: 0, y: hexR))
                ctx.addLine(to: CGPoint(x: hexR * sin(.pi / 3.0), y: hexR * cos(.pi / 3.0)))
                ctx.strokePath()
            }

            ctx.restoreGState()
        }

        // Tiny bright crystal core
        let coreR = R * 0.14
        ctx.fillEllipse(in: CGRect(x: -coreR, y: -coreR, width: coreR * 2, height: coreR * 2))
        return ctx.makeImage()
    }

    private static func makeBitmap(px: Int) -> CGContext? {
        CGContext(
            data: nil,
            width: px,
            height: px,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: cs,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
    }

    // MARK: - Helper: 3D Shaded Snowball

    private static func drawSnowball(ctx: CGContext, center: CGPoint, radius: CGFloat, isLight: Bool) {
        ctx.saveGState()
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        ctx.addEllipse(in: rect)
        ctx.clip()

        let hi = isLight
            ? CGColor(colorSpace: cs, components: [1.00, 1.00, 1.00, 1.0])!
            : CGColor(colorSpace: cs, components: [0.99, 1.00, 1.00, 1.0])!
        let mid = isLight
            ? CGColor(colorSpace: cs, components: [0.89, 0.93, 0.97, 1.0])!
            : CGColor(colorSpace: cs, components: [0.85, 0.91, 0.97, 1.0])!
        let shadow = isLight
            ? CGColor(colorSpace: cs, components: [0.64, 0.74, 0.85, 1.0])!
            : CGColor(colorSpace: cs, components: [0.55, 0.68, 0.83, 1.0])!

        let lightSpot = CGPoint(x: center.x - radius * 0.34, y: center.y + radius * 0.36)
        let colors = [hi, mid, shadow] as CFArray
        if let g = CGGradient(colorsSpace: cs, colors: colors, locations: [0.0, 0.56, 1.0]) {
            ctx.drawRadialGradient(g, startCenter: lightSpot, startRadius: 0, endCenter: center, endRadius: radius * 1.15, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        }
        ctx.restoreGState()

        // Crisp subtle rim contour so the snowball reads cleanly against snowbanks
        ctx.saveGState()
        ctx.setLineWidth(0.75)
        ctx.setStrokeColor(red: 0.42, green: 0.55, blue: 0.72, alpha: isLight ? 0.42 : 0.35)
        ctx.strokeEllipse(in: rect)
        ctx.restoreGState()
    }

    // MARK: - Far Moonlit Snow Ridge

    static func drawBackSnowRidge(ctx: CGContext, engine: SnowEngine, width: CGFloat, isLight: Bool) {
        let heights = engine.backDrift
        guard heights.count >= 4 else { return }
        let baseY = engine.statusBarHeight
        let (path, crest) = smoothRidgePath(heights: heights, baseY: baseY, width: width, dropBelow: 0)

        ctx.saveGState()
        ctx.addPath(path)
        ctx.clip()

        let colors = isLight
            ? [
                CGColor(colorSpace: cs, components: [0.80, 0.87, 0.94, 0.88])!,
                CGColor(colorSpace: cs, components: [0.65, 0.75, 0.86, 0.82])!
            ] as CFArray
            : [
                CGColor(colorSpace: cs, components: [0.62, 0.73, 0.86, 0.58])!,
                CGColor(colorSpace: cs, components: [0.27, 0.36, 0.49, 0.45])!
            ] as CFArray

        if let g = CGGradient(colorsSpace: cs, colors: colors, locations: [0.0, 1.0]) {
            ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: baseY + 42), end: CGPoint(x: 0, y: baseY), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        }
        ctx.restoreGState()

        // Soft moonlit crest line on distant ridge
        ctx.saveGState()
        ctx.addPath(crest)
        ctx.setLineWidth(1.0)
        ctx.setStrokeColor(red: 0.86, green: 0.93, blue: 1.0, alpha: isLight ? 0.40 : 0.36)
        ctx.strokePath()
        ctx.restoreGState()
    }

    // MARK: - Realistic Foreground Snowbank + Draped Overhang on Status Bar

    static func drawFrontSnowbank(ctx: CGContext, engine: SnowEngine, width: CGFloat, isLight: Bool) {
        let count = engine.frontDrift.count
        guard count >= 4 else { return }
        var combined = [CGFloat](repeating: 0, count: count)
        for i in 0..<count {
            combined[i] = engine.frontHeight(atIndex: i)
        }

        let baseY = engine.statusBarHeight
        let (path, crest) = smoothRidgePath(heights: combined, baseY: baseY, width: width, dropBelow: 0.5, scallopedBottom: true)

        // 1. Soft grounding shadow cast subtly onto Zed's status bar rim
        ctx.saveGState()
        let shadowColors = [
            CGColor(colorSpace: cs, components: [0.02, 0.04, 0.08, 0.42])!,
            CGColor(colorSpace: cs, components: [0.02, 0.04, 0.08, 0.0])!
        ] as CFArray
        if let g = CGGradient(colorsSpace: cs, colors: shadowColors, locations: [0.0, 1.0]) {
            ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: baseY - 1.0), end: CGPoint(x: 0, y: baseY - 7.0), options: [])
        }
        ctx.restoreGState()

        // 2. Main 3D-shaded realistic powdery snowbank fill (bright sunlit white -> alpine glacial blue valleys)
        ctx.saveGState()
        ctx.addPath(path)
        ctx.clip()

        let snowColors = isLight
            ? [
                CGColor(colorSpace: cs, components: [1.00, 1.00, 1.00, 0.99])!,
                CGColor(colorSpace: cs, components: [0.91, 0.95, 0.99, 0.97])!,
                CGColor(colorSpace: cs, components: [0.76, 0.84, 0.92, 0.96])!
            ] as CFArray
            : [
                CGColor(colorSpace: cs, components: [0.98, 0.99, 1.00, 0.98])!,
                CGColor(colorSpace: cs, components: [0.85, 0.91, 0.97, 0.96])!,
                CGColor(colorSpace: cs, components: [0.60, 0.72, 0.85, 0.95])!
            ] as CFArray

        if let g = CGGradient(colorsSpace: cs, colors: snowColors, locations: [0.0, 0.52, 1.0]) {
            ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: baseY + 28), end: CGPoint(x: 0, y: baseY - 3), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        }

        // 3. Soft organic wind-swept snowdrift swales (curved shadows across the hills, never flat)
        let swalePath = CGMutablePath()
        let stepX = width / CGFloat(count - 1)
        swalePath.move(to: CGPoint(x: 0, y: baseY - 4))
        for i in 0..<count {
            let x = CGFloat(i) * stepX
            let u = CGFloat(i) / CGFloat(count - 1)
            let h = combined[i] * (0.42 + 0.24 * sin(u * 14.5 + 0.9))
            swalePath.addLine(to: CGPoint(x: x, y: baseY + h))
        }
        swalePath.addLine(to: CGPoint(x: width, y: baseY - 4))
        swalePath.closeSubpath()

        ctx.addPath(swalePath)
        ctx.setFillColor(red: 0.45, green: 0.60, blue: 0.78, alpha: isLight ? 0.22 : 0.24)
        ctx.fillPath()

        // 4. Warm golden glow reflection on the snowbank right in front of the Castle gate & Igloo entrance!
        if engine.sculpturesEnabled {
            drawWarmSnowBounce(ctx: ctx, x: width * 0.79, y: baseY + engine.frontHeight(atIndex: Int(CGFloat(count - 1) * 0.79)) * 0.85, radius: 28.0, alpha: 0.34)
            if width >= 840 {
                drawWarmSnowBounce(ctx: ctx, x: width * 0.56 + 5.0, y: baseY + engine.frontHeight(atIndex: Int(CGFloat(count - 1) * 0.56)) * 0.85, radius: 22.0, alpha: 0.32)
            }
        }
        ctx.restoreGState()

        // 5. Crisp bright moonlit snow ridge highlight
        ctx.saveGState()
        ctx.addPath(crest)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        ctx.setLineWidth(1.4)
        ctx.setStrokeColor(red: 1.0, green: 1.0, blue: 1.0, alpha: isLight ? 0.95 : 0.90)
        ctx.strokePath()
        ctx.restoreGState()
    }

    private static func drawWarmSnowBounce(ctx: CGContext, x: CGFloat, y: CGFloat, radius: CGFloat, alpha: CGFloat) {
        let colors = [
            CGColor(colorSpace: cs, components: [0.97, 0.76, 0.48, alpha])!,
            CGColor(colorSpace: cs, components: [0.97, 0.76, 0.48, 0.0])!
        ] as CFArray
        if let g = CGGradient(colorsSpace: cs, colors: colors, locations: [0.0, 1.0]) {
            ctx.drawRadialGradient(g, startCenter: CGPoint(x: x, y: y), startRadius: 0, endCenter: CGPoint(x: x, y: y), endRadius: radius, options: [.drawsBeforeStartLocation])
        }
    }

    // MARK: - Frosted Alpine Pine Tree

    static func drawFrostedPine(ctx: CGContext, baseCenter: CGPoint, height: CGFloat, sway: CGFloat, isLight: Bool, isBackground: Bool) {
        ctx.saveGState()
        ctx.translateBy(x: baseCenter.x, y: baseCenter.y)

        // Tiny trunk
        let trunkW = height * 0.11
        let trunkH = height * 0.16
        ctx.setFillColor(red: 0.22, green: 0.16, blue: 0.13, alpha: isBackground ? 0.75 : 0.95)
        ctx.fill(CGRect(x: -trunkW * 0.5, y: -2, width: trunkW, height: trunkH + 2))

        // 3 stacked evergreen bough tiers with thick pillowy snow caps
        let tiers: [(yRatio: CGFloat, wRatio: CGFloat, hRatio: CGFloat)] = [
            (0.12, 0.64, 0.42),
            (0.36, 0.52, 0.38),
            (0.60, 0.36, 0.38)
        ]

        let pineDark = isBackground
            ? CGColor(colorSpace: cs, components: [0.10, 0.18, 0.24, 0.88])!
            : CGColor(colorSpace: cs, components: [0.09, 0.21, 0.24, 0.98])!
        let pineLit = isBackground
            ? CGColor(colorSpace: cs, components: [0.16, 0.27, 0.33, 0.88])!
            : CGColor(colorSpace: cs, components: [0.16, 0.33, 0.35, 0.98])!

        for (idx, tier) in tiers.enumerated() {
            let y0 = height * tier.yRatio
            let halfW = height * tier.wRatio * 0.5
            let th = height * tier.hRatio
            let tierSway = sway * CGFloat(idx + 1) * 0.45

            // Foliage triangle with softly curved bough bottom
            let foliage = CGMutablePath()
            foliage.move(to: CGPoint(x: tierSway, y: y0 + th))
            foliage.addLine(to: CGPoint(x: -halfW + tierSway * 0.3, y: y0 + 2))
            foliage.addQuadCurve(to: CGPoint(x: halfW + tierSway * 0.3, y: y0 + 2), control: CGPoint(x: tierSway * 0.3, y: y0 - 3))
            foliage.closeSubpath()

            ctx.saveGState()
            ctx.addPath(foliage)
            ctx.clip()
            if let g = CGGradient(colorsSpace: cs, colors: [pineLit, pineDark] as CFArray, locations: [0.0, 1.0]) {
                ctx.drawLinearGradient(g, start: CGPoint(x: -halfW, y: y0 + th), end: CGPoint(x: halfW, y: y0), options: [])
            }
            ctx.restoreGState()

            // Thick draped snow cap blanketing the top & tips of each tier
            let snowCap = CGMutablePath()
            snowCap.move(to: CGPoint(x: tierSway, y: y0 + th + 0.8))
            snowCap.addLine(to: CGPoint(x: -halfW * 0.84 + tierSway * 0.45, y: y0 + th * 0.28))
            snowCap.addQuadCurve(
                to: CGPoint(x: -halfW * 0.25 + tierSway * 0.5, y: y0 + th * 0.36),
                control: CGPoint(x: -halfW * 0.55 + tierSway * 0.45, y: y0 + th * 0.16)
            )
            snowCap.addQuadCurve(
                to: CGPoint(x: halfW * 0.28 + tierSway * 0.5, y: y0 + th * 0.34),
                control: CGPoint(x: tierSway * 0.5, y: y0 + th * 0.20)
            )
            snowCap.addQuadCurve(
                to: CGPoint(x: halfW * 0.82 + tierSway * 0.45, y: y0 + th * 0.30),
                control: CGPoint(x: halfW * 0.56 + tierSway * 0.45, y: y0 + th * 0.18)
            )
            snowCap.closeSubpath()

            ctx.saveGState()
            ctx.addPath(snowCap)
            ctx.clip()
            let capTop = CGColor(colorSpace: cs, components: [0.99, 1.00, 1.00, isBackground ? 0.86 : 0.98])!
            let capBot = CGColor(colorSpace: cs, components: [0.72, 0.83, 0.95, isBackground ? 0.82 : 0.95])!
            if let g = CGGradient(colorsSpace: cs, colors: [capTop, capBot] as CFArray, locations: [0.0, 1.0]) {
                ctx.drawLinearGradient(g, start: CGPoint(x: -halfW * 0.5, y: y0 + th), end: CGPoint(x: halfW * 0.5, y: y0 + th * 0.18), options: [])
            }
            ctx.restoreGState()
        }

        ctx.restoreGState()
    }

    // MARK: - Cozy Hand-Packed Snowman (with Top Hat, Carrot Nose, Animated Scarf & Waving Twig Arm!)

    static func drawSnowman(ctx: CGContext, baseCenter: CGPoint, scale: CGFloat, elapsed: CGFloat, wind: CGFloat, isLight: Bool) {
        ctx.saveGState()
        ctx.translateBy(x: baseCenter.x, y: baseCenter.y)
        ctx.scaleBy(x: scale, y: scale)

        // Subtle shadow anchored into the snow mound
        ctx.setFillColor(red: 0.34, green: 0.47, blue: 0.64, alpha: 0.32)
        ctx.fillEllipse(in: CGRect(x: -14, y: -3.5, width: 28, height: 6.5))

        // 1. Twig arms (behind torso slightly)
        let waveAngle = sin(elapsed * 2.2) * 0.14
        ctx.setStrokeColor(red: 0.36, green: 0.24, blue: 0.16, alpha: 0.96)
        ctx.setLineCap(.round)
        ctx.setLineWidth(1.5)

        // Left twig arm
        ctx.move(to: CGPoint(x: -7.0, y: 18.5))
        ctx.addLine(to: CGPoint(x: -16.5, y: 23.0))
        ctx.move(to: CGPoint(x: -13.5, y: 21.6))
        ctx.addLine(to: CGPoint(x: -15.8, y: 25.4))
        ctx.move(to: CGPoint(x: -14.2, y: 21.9))
        ctx.addLine(to: CGPoint(x: -18.0, y: 21.2))
        ctx.strokePath()

        // Right waving twig arm
        ctx.saveGState()
        ctx.translateBy(x: 7.0, y: 18.5)
        ctx.rotate(by: waveAngle)
        ctx.move(to: .zero)
        ctx.addLine(to: CGPoint(x: 10.2, y: 6.8))
        ctx.move(to: CGPoint(x: 7.2, y: 4.8))
        ctx.addLine(to: CGPoint(x: 7.6, y: 8.6))
        ctx.move(to: CGPoint(x: 7.8, y: 5.2))
        ctx.addLine(to: CGPoint(x: 11.4, y: 5.2))
        ctx.strokePath()
        ctx.restoreGState()

        // 2. Three stacked 3D-shaded snowballs
        drawSnowball(ctx: ctx, center: CGPoint(x: 0, y: 7.5), radius: 10.6, isLight: isLight)
        drawSnowball(ctx: ctx, center: CGPoint(x: 0.2, y: 19.2), radius: 7.7, isLight: isLight)
        drawSnowball(ctx: ctx, center: CGPoint(x: 0.3, y: 29.2), radius: 5.8, isLight: isLight)

        // 3. Three coal belly buttons
        ctx.setFillColor(red: 0.11, green: 0.13, blue: 0.17, alpha: 0.95)
        for by in [15.6, 18.8, 22.0] {
            ctx.fillEllipse(in: CGRect(x: -0.9, y: by - 1.0, width: 2.0, height: 2.0))
        }

        // 4. Cozy fluttering knit scarf (crimson + Oyetomi-amber stripe!)
        let flutter = sin(elapsed * 3.4) * 1.4 + min(max(wind * 0.14, -2.5), 3.8)
        let scarfTail = CGMutablePath()
        scarfTail.move(to: CGPoint(x: 3.2, y: 24.4))
        scarfTail.addQuadCurve(
            to: CGPoint(x: 10.5 + flutter, y: 18.2 + abs(flutter) * 0.35),
            control: CGPoint(x: 7.8 + flutter * 0.5, y: 22.5)
        )
        scarfTail.addLine(to: CGPoint(x: 8.0 + flutter * 0.9, y: 16.5 + abs(flutter) * 0.35))
        scarfTail.addQuadCurve(
            to: CGPoint(x: 1.5, y: 22.8),
            control: CGPoint(x: 5.5 + flutter * 0.4, y: 20.5)
        )
        scarfTail.closeSubpath()

        ctx.addPath(scarfTail)
        ctx.setFillColor(red: 0.84, green: 0.28, blue: 0.24, alpha: 0.98)
        ctx.fillPath()

        // Amber stripe on scarf tail
        ctx.setStrokeColor(red: 0.95, green: 0.72, blue: 0.44, alpha: 0.95)
        ctx.setLineWidth(1.3)
        ctx.move(to: CGPoint(x: 6.4 + flutter * 0.55, y: 20.8 + abs(flutter) * 0.2))
        ctx.addLine(to: CGPoint(x: 8.2 + flutter * 0.65, y: 19.3 + abs(flutter) * 0.2))
        ctx.strokePath()

        // Scarf neck wrap
        let wrapRect = CGRect(x: -5.8, y: 23.2, width: 12.2, height: 3.1)
        let wrapPath = CGPath(roundedRect: wrapRect, cornerWidth: 1.5, cornerHeight: 1.5, transform: nil)
        ctx.addPath(wrapPath)
        ctx.setFillColor(red: 0.87, green: 0.30, blue: 0.25, alpha: 1.0)
        ctx.fillPath()
        // Amber scarf knot
        ctx.setFillColor(red: 0.93, green: 0.68, blue: 0.42, alpha: 0.95)
        ctx.fillEllipse(in: CGRect(x: 1.8, y: 23.2, width: 3.0, height: 3.0))

        // 5. Face: coal eyes with catchlights + carrot nose + happy coal smile
        ctx.setFillColor(red: 0.10, green: 0.12, blue: 0.16, alpha: 1.0)
        ctx.fillEllipse(in: CGRect(x: -2.6, y: 30.2, width: 1.9, height: 1.9))
        ctx.fillEllipse(in: CGRect(x: 1.5, y: 30.2, width: 1.9, height: 1.9))
        // Tiny eye sparkles
        ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.85)
        ctx.fillEllipse(in: CGRect(x: -2.2, y: 31.1, width: 0.65, height: 0.65))
        ctx.fillEllipse(in: CGRect(x: 1.9, y: 31.1, width: 0.65, height: 0.65))

        // Rosy winter cheeks
        ctx.setFillColor(red: 0.95, green: 0.56, blue: 0.58, alpha: 0.36)
        ctx.fillEllipse(in: CGRect(x: -4.2, y: 28.4, width: 2.3, height: 1.5))
        ctx.fillEllipse(in: CGRect(x: 2.4, y: 28.4, width: 2.3, height: 1.5))

        // Smiling coal pebbles
        ctx.setFillColor(red: 0.14, green: 0.16, blue: 0.21, alpha: 0.92)
        for (sx, sy) in [(-2.0, 27.6), (-0.8, 26.9), (0.6, 26.9), (1.9, 27.5)] {
            ctx.fillEllipse(in: CGRect(x: sx - 0.5, y: sy - 0.5, width: 1.05, height: 1.05))
        }

        // 3D Carrot nose pointing cheerfully right
        let nose = CGMutablePath()
        nose.move(to: CGPoint(x: 0.4, y: 29.9))
        nose.addLine(to: CGPoint(x: 6.4, y: 28.9))
        nose.addLine(to: CGPoint(x: 0.3, y: 28.1))
        nose.closeSubpath()
        ctx.addPath(nose)
        ctx.setFillColor(red: 0.96, green: 0.50, blue: 0.16, alpha: 1.0)
        ctx.fillPath()
        // Carrot highlight
        ctx.setStrokeColor(red: 1.0, green: 0.76, blue: 0.42, alpha: 0.85)
        ctx.setLineWidth(0.6)
        ctx.move(to: CGPoint(x: 0.8, y: 29.5))
        ctx.addLine(to: CGPoint(x: 5.0, y: 29.0))
        ctx.strokePath()

        // 6. Dapper tilted charcoal top hat + Oyetomi-amber ribbon + fresh snow cap on top!
        ctx.saveGState()
        ctx.translateBy(x: 0.0, y: 34.0)
        ctx.rotate(by: 0.09)

        // Brim
        let brim = CGPath(roundedRect: CGRect(x: -7.2, y: -0.4, width: 14.4, height: 2.2), cornerWidth: 1.0, cornerHeight: 1.0, transform: nil)
        ctx.addPath(brim)
        ctx.setFillColor(red: 0.13, green: 0.15, blue: 0.20, alpha: 1.0)
        ctx.fillPath()

        // Crown
        let crown = CGMutablePath()
        crown.move(to: CGPoint(x: -4.6, y: 1.5))
        crown.addLine(to: CGPoint(x: -5.3, y: 9.2))
        crown.addLine(to: CGPoint(x: 5.3, y: 9.2))
        crown.addLine(to: CGPoint(x: 4.6, y: 1.5))
        crown.closeSubpath()
        ctx.addPath(crown)
        ctx.setFillColor(red: 0.16, green: 0.19, blue: 0.25, alpha: 1.0)
        ctx.fillPath()

        // Oyetomi warm amber hatband
        ctx.setFillColor(red: 0.90, green: 0.67, blue: 0.45, alpha: 1.0)
        ctx.fill(CGRect(x: -4.7, y: 1.6, width: 9.4, height: 1.9))

        // Fresh pillow of snow resting on top of the top hat!
        let hatSnow = CGMutablePath()
        hatSnow.move(to: CGPoint(x: -5.4, y: 9.0))
        hatSnow.addQuadCurve(to: CGPoint(x: 0.2, y: 11.4), control: CGPoint(x: -3.2, y: 11.6))
        hatSnow.addQuadCurve(to: CGPoint(x: 5.5, y: 9.0), control: CGPoint(x: 3.4, y: 11.2))
        hatSnow.addQuadCurve(to: CGPoint(x: -5.4, y: 9.0), control: CGPoint(x: 0.0, y: 8.3))
        hatSnow.closeSubpath()
        ctx.addPath(hatSnow)
        ctx.setFillColor(red: 0.98, green: 0.99, blue: 1.0, alpha: 0.98)
        ctx.fillPath()

        ctx.restoreGState()

        // 7. Tiny snowball pile waiting next to the snowman!
        drawSnowball(ctx: ctx, center: CGPoint(x: 18.5, y: 3.2), radius: 2.8, isLight: isLight)
        drawSnowball(ctx: ctx, center: CGPoint(x: 23.0, y: 3.0), radius: 2.6, isLight: isLight)
        drawSnowball(ctx: ctx, center: CGPoint(x: 20.8, y: 6.4), radius: 2.5, isLight: isLight)

        ctx.restoreGState()
    }

    // MARK: - Fairytale Snow Castle (3 Towers, Battlements, Glowing Oyetomi-Amber Gate, Fluttering Pennants!)

    static func drawSnowCastle(ctx: CGContext, baseCenter: CGPoint, scale: CGFloat, elapsed: CGFloat, wind: CGFloat, isLight: Bool) {
        ctx.saveGState()
        ctx.translateBy(x: baseCenter.x, y: baseCenter.y)
        ctx.scaleBy(x: scale, y: scale)

        let wallLit = isLight
            ? CGColor(colorSpace: cs, components: [0.99, 1.00, 1.00, 0.99])!
            : CGColor(colorSpace: cs, components: [0.96, 0.98, 1.00, 0.98])!
        let wallMid = isLight
            ? CGColor(colorSpace: cs, components: [0.85, 0.91, 0.96, 0.98])!
            : CGColor(colorSpace: cs, components: [0.78, 0.87, 0.96, 0.97])!
        let wallShade = isLight
            ? CGColor(colorSpace: cs, components: [0.64, 0.74, 0.86, 0.96])!
            : CGColor(colorSpace: cs, components: [0.49, 0.62, 0.78, 0.96])!

        func fillSnowBlock(_ rect: CGRect, radius: CGFloat = 1.5) {
            ctx.saveGState()
            let p = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
            ctx.addPath(p)
            ctx.clip()
            if let g = CGGradient(colorsSpace: cs, colors: [wallLit, wallMid, wallShade] as CFArray, locations: [0.0, 0.55, 1.0]) {
                ctx.drawLinearGradient(g, start: CGPoint(x: rect.minX, y: rect.maxY), end: CGPoint(x: rect.maxX, y: rect.minY), options: [])
            }
            ctx.restoreGState()

            // Crisp packed-snow outline
            ctx.saveGState()
            ctx.addPath(p)
            ctx.setLineWidth(0.75)
            ctx.setStrokeColor(red: 0.36, green: 0.49, blue: 0.66, alpha: isLight ? 0.45 : 0.40)
            ctx.strokePath()
            ctx.restoreGState()
        }

        func drawBattlements(x0: CGFloat, x1: CGFloat, y: CGFloat, count: Int, h: CGFloat = 4.2) {
            let totalW = x1 - x0
            let slotW = totalW / CGFloat(count * 2 - 1)
            for i in 0..<count {
                let mx = x0 + CGFloat(i * 2) * slotW
                let mRect = CGRect(x: mx, y: y - 0.5, width: slotW + 0.6, height: h)
                fillSnowBlock(mRect, radius: 1.1)
                // Little plump fresh snow pillow atop each merlon
                ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.96)
                ctx.fillEllipse(in: CGRect(x: mx - 0.4, y: y + h - 1.6, width: slotW + 1.4, height: 2.3))
            }
        }

        func drawIceConeRoof(cx: CGFloat, baseY: CGFloat, halfW: CGFloat, height: CGFloat, flagColor: (CGFloat, CGFloat, CGFloat)) {
            let cone = CGMutablePath()
            cone.move(to: CGPoint(x: cx, y: baseY + height))
            cone.addLine(to: CGPoint(x: cx - halfW, y: baseY))
            cone.addQuadCurve(to: CGPoint(x: cx + halfW, y: baseY), control: CGPoint(x: cx, y: baseY - 2.2))
            cone.closeSubpath()

            ctx.saveGState()
            ctx.addPath(cone)
            ctx.clip()
            let roofLit = CGColor(colorSpace: cs, components: [0.76, 0.89, 0.99, 0.98])!
            let roofMid = CGColor(colorSpace: cs, components: [0.49, 0.68, 0.87, 0.98])!
            let roofDark = CGColor(colorSpace: cs, components: [0.29, 0.46, 0.66, 0.98])!
            if let g = CGGradient(colorsSpace: cs, colors: [roofLit, roofMid, roofDark] as CFArray, locations: [0.0, 0.52, 1.0]) {
                ctx.drawLinearGradient(g, start: CGPoint(x: cx - halfW, y: baseY + height), end: CGPoint(x: cx + halfW, y: baseY), options: [])
            }
            ctx.restoreGState()

            // Soft scalloped fresh snow hood blanketing the peak & eaves of the castle turret roof
            let frost = CGMutablePath()
            frost.move(to: CGPoint(x: cx, y: baseY + height + 0.8))
            frost.addLine(to: CGPoint(x: cx - halfW * 0.78, y: baseY + height * 0.24))
            frost.addQuadCurve(to: CGPoint(x: cx - halfW * 0.22, y: baseY + height * 0.38), control: CGPoint(x: cx - halfW * 0.48, y: baseY + height * 0.16))
            frost.addQuadCurve(to: CGPoint(x: cx + halfW * 0.28, y: baseY + height * 0.36), control: CGPoint(x: cx + halfW * 0.04, y: baseY + height * 0.24))
            frost.addQuadCurve(to: CGPoint(x: cx + halfW * 0.62, y: baseY + height * 0.34), control: CGPoint(x: cx + halfW * 0.48, y: baseY + height * 0.22))
            frost.closeSubpath()
            ctx.addPath(frost)
            ctx.setFillColor(red: 0.98, green: 0.99, blue: 1.0, alpha: 0.95)
            ctx.fillPath()

            // Tiny flagpole + wind-fluttering pennant!
            let poleTop = baseY + height + 7.5
            ctx.setStrokeColor(red: 0.78, green: 0.87, blue: 0.96, alpha: 0.95)
            ctx.setLineWidth(0.9)
            ctx.move(to: CGPoint(x: cx, y: baseY + height))
            ctx.addLine(to: CGPoint(x: cx, y: poleTop))
            ctx.strokePath()

            let wave = sin(elapsed * 4.2 + cx * 0.1) * 1.1 + min(max(wind * 0.08, -1.2), 2.2)
            let flag = CGMutablePath()
            flag.move(to: CGPoint(x: cx, y: poleTop))
            flag.addQuadCurve(to: CGPoint(x: cx + 7.5 + wave * 0.4, y: poleTop - 1.8 + wave * 0.35), control: CGPoint(x: cx + 3.8, y: poleTop + 0.8 - wave * 0.3))
            flag.addLine(to: CGPoint(x: cx, y: poleTop - 3.8))
            flag.closeSubpath()
            ctx.addPath(flag)
            ctx.setFillColor(red: flagColor.0, green: flagColor.1, blue: flagColor.2, alpha: 0.98)
            ctx.fillPath()
        }

        func drawGlowingArchWindow(cx: CGFloat, bottomY: CGFloat, w: CGFloat, h: CGFloat, flicker: CGFloat) {
            let r = w * 0.5
            let path = CGMutablePath()
            path.move(to: CGPoint(x: cx - r, y: bottomY))
            path.addLine(to: CGPoint(x: cx - r, y: bottomY + h - r))
            path.addArc(center: CGPoint(x: cx, y: bottomY + h - r), radius: r, startAngle: .pi, endAngle: 0, clockwise: true)
            path.addLine(to: CGPoint(x: cx + r, y: bottomY))
            path.closeSubpath()

            // Soft warm halo around window
            let glowCols = [
                CGColor(colorSpace: cs, components: [0.98, 0.76, 0.44, 0.42 * flicker])!,
                CGColor(colorSpace: cs, components: [0.98, 0.76, 0.44, 0.0])!
            ] as CFArray
            if let g = CGGradient(colorsSpace: cs, colors: glowCols, locations: [0.0, 1.0]) {
                let ctr = CGPoint(x: cx, y: bottomY + h * 0.5)
                ctx.drawRadialGradient(g, startCenter: ctr, startRadius: 0.5, endCenter: ctr, endRadius: max(w, h) * 1.4, options: [])
            }

            ctx.saveGState()
            ctx.addPath(path)
            ctx.clip()
            let winCols = [
                CGColor(colorSpace: cs, components: [1.00, 0.92, 0.70, 0.98])!,
                CGColor(colorSpace: cs, components: [0.91, 0.64, 0.34, 0.98])!
            ] as CFArray
            if let g = CGGradient(colorsSpace: cs, colors: winCols, locations: [0.0, 1.0]) {
                ctx.drawLinearGradient(g, start: CGPoint(x: cx, y: bottomY), end: CGPoint(x: cx, y: bottomY + h), options: [])
            }
            ctx.restoreGState()

            ctx.addPath(path)
            ctx.setLineWidth(0.7)
            ctx.setStrokeColor(red: 0.38, green: 0.49, blue: 0.64, alpha: 0.7)
            ctx.strokePath()
        }

        let flicker = 0.92 + 0.08 * sin(elapsed * 5.3)

        // 1. Curtain Walls connecting left & right towers
        fillSnowBlock(CGRect(x: -29, y: 0, width: 58, height: 17.5), radius: 1.5)
        drawBattlements(x0: -20, x1: 20, y: 17.5, count: 6, h: 3.4)

        // Subtle horizontal packed-snow brick lines on curtain wall
        ctx.setStrokeColor(red: 0.50, green: 0.64, blue: 0.80, alpha: 0.30)
        ctx.setLineWidth(0.6)
        for rowY in [6.0, 11.5] {
            ctx.move(to: CGPoint(x: -27, y: rowY))
            ctx.addLine(to: CGPoint(x: 27, y: rowY))
        }
        ctx.strokePath()

        // 2. Left & Right Flanking Snow Turrets
        fillSnowBlock(CGRect(x: -34, y: 0, width: 14.5, height: 27.5), radius: 2.0)
        drawBattlements(x0: -34.6, x1: -18.9, y: 27.5, count: 3, h: 3.6)
        drawIceConeRoof(cx: -26.75, baseY: 30.8, halfW: 8.8, height: 13.5, flagColor: (0.90, 0.67, 0.45))

        fillSnowBlock(CGRect(x: 19.5, y: 0, width: 14.5, height: 27.5), radius: 2.0)
        drawBattlements(x0: 18.9, x1: 34.6, y: 27.5, count: 3, h: 3.6)
        drawIceConeRoof(cx: 26.75, baseY: 30.8, halfW: 8.8, height: 13.5, flagColor: (0.90, 0.67, 0.45))

        // 3. Tall Central Keep
        fillSnowBlock(CGRect(x: -11.5, y: 0, width: 23.0, height: 37.5), radius: 2.2)
        // Subtle snow brick seams on central keep
        ctx.setStrokeColor(red: 0.50, green: 0.64, blue: 0.80, alpha: 0.28)
        ctx.setLineWidth(0.6)
        for rowY in [20.5, 26.5, 32.0] {
            ctx.move(to: CGPoint(x: -10.5, y: rowY))
            ctx.addLine(to: CGPoint(x: 10.5, y: rowY))
        }
        ctx.strokePath()
        drawBattlements(x0: -12.4, x1: 12.4, y: 37.5, count: 4, h: 4.2)
        drawIceConeRoof(cx: 0, baseY: 41.2, halfW: 11.2, height: 17.5, flagColor: (0.87, 0.34, 0.28))

        // 4. Warm Oyetomi-amber glowing arched gatehouse & tower windows!
        drawGlowingArchWindow(cx: 0, bottomY: 0.5, w: 9.2, h: 12.6, flicker: flicker)
        drawGlowingArchWindow(cx: 0, bottomY: 23.5, w: 4.6, h: 7.2, flicker: flicker)
        drawGlowingArchWindow(cx: -26.75, bottomY: 16.5, w: 3.8, h: 6.2, flicker: flicker)
        drawGlowingArchWindow(cx: 26.75, bottomY: 16.5, w: 3.8, h: 6.2, flicker: flicker)

        // Subtle arched wood/ice portcullis mullions over the main gate
        ctx.setStrokeColor(red: 0.44, green: 0.29, blue: 0.16, alpha: 0.55)
        ctx.setLineWidth(0.75)
        ctx.move(to: CGPoint(x: 0, y: 0.5))
        ctx.addLine(to: CGPoint(x: 0, y: 12.6))
        ctx.move(to: CGPoint(x: -4.2, y: 6.5))
        ctx.addLine(to: CGPoint(x: 4.2, y: 6.5))
        ctx.strokePath()

        ctx.restoreGState()
    }

    // MARK: - Cozy Ice-Block Igloo (with Warm Lantern Glow!)

    static func drawIgloo(ctx: CGContext, baseCenter: CGPoint, scale: CGFloat, elapsed: CGFloat, isLight: Bool) {
        ctx.saveGState()
        ctx.translateBy(x: baseCenter.x, y: baseCenter.y)
        ctx.scaleBy(x: scale, y: scale)

        // Dome path
        let domeR: CGFloat = 17.0
        let dome = CGMutablePath()
        dome.addArc(center: CGPoint(x: 0, y: 0), radius: domeR, startAngle: 0, endAngle: .pi, clockwise: false)
        dome.closeSubpath()

        ctx.saveGState()
        ctx.addPath(dome)
        ctx.clip()

        let hi = CGColor(colorSpace: cs, components: [0.99, 1.00, 1.00, 0.99])!
        let mid = CGColor(colorSpace: cs, components: [0.83, 0.90, 0.97, 0.98])!
        let shade = CGColor(colorSpace: cs, components: [0.52, 0.65, 0.81, 0.96])!
        if let g = CGGradient(colorsSpace: cs, colors: [hi, mid, shade] as CFArray, locations: [0.0, 0.52, 1.0]) {
            ctx.drawRadialGradient(g, startCenter: CGPoint(x: -6, y: 11), startRadius: 0, endCenter: CGPoint(x: 2, y: 3), endRadius: 21, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        }

        // Authentic curved ice-block masonry seams
        ctx.setStrokeColor(red: 0.48, green: 0.63, blue: 0.80, alpha: 0.42)
        ctx.setLineWidth(0.75)
        for rowY in [4.5, 9.2, 13.4] as [CGFloat] {
            ctx.move(to: CGPoint(x: -domeR, y: rowY))
            ctx.addQuadCurve(to: CGPoint(x: domeR, y: rowY), control: CGPoint(x: 0, y: rowY + 1.8))
        }
        // Staggered vertical ice-block dividers
        for (x, y0, y1) in [(-9.5, 0.0, 4.8), (1.0, 0.0, 5.2), (10.5, 0.0, 4.8),
                            (-5.0, 4.8, 9.6), (6.0, 4.8, 9.6),
                            (-1.5, 9.6, 13.8), (5.5, 9.6, 13.6)] {
            ctx.move(to: CGPoint(x: x, y: y0))
            ctx.addLine(to: CGPoint(x: x * 0.92, y: y1))
        }
        ctx.strokePath()
        ctx.restoreGState()

        // Dome outline
        ctx.addPath(dome)
        ctx.setLineWidth(0.8)
        ctx.setStrokeColor(red: 0.42, green: 0.56, blue: 0.74, alpha: 0.42)
        ctx.strokePath()

        // Protruding arched snow tunnel entrance (slightly right of center)
        let tunnelOuter = CGMutablePath()
        tunnelOuter.addArc(center: CGPoint(x: 5.5, y: 0), radius: 7.4, startAngle: 0, endAngle: .pi, clockwise: false)
        tunnelOuter.closeSubpath()
        ctx.saveGState()
        ctx.addPath(tunnelOuter)
        ctx.clip()
        if let g = CGGradient(colorsSpace: cs, colors: [hi, mid, shade] as CFArray, locations: [0.0, 0.55, 1.0]) {
            ctx.drawLinearGradient(g, start: CGPoint(x: -1, y: 8), end: CGPoint(x: 13, y: 0), options: [])
        }
        ctx.restoreGState()

        // Cozy amber lantern glow inside the igloo doorway!
        let flicker = 0.90 + 0.10 * sin(elapsed * 4.7 + 1.1)
        let door = CGMutablePath()
        door.addArc(center: CGPoint(x: 5.5, y: 0), radius: 4.6, startAngle: 0, endAngle: .pi, clockwise: false)
        door.closeSubpath()

        ctx.saveGState()
        ctx.addPath(door)
        ctx.clip()
        let doorCols = [
            CGColor(colorSpace: cs, components: [1.00, 0.88, 0.62, 0.98 * flicker])!,
            CGColor(colorSpace: cs, components: [0.85, 0.54, 0.25, 0.96])!,
            CGColor(colorSpace: cs, components: [0.22, 0.16, 0.14, 0.96])!
        ] as CFArray
        if let g = CGGradient(colorsSpace: cs, colors: doorCols, locations: [0.0, 0.55, 1.0]) {
            ctx.drawRadialGradient(g, startCenter: CGPoint(x: 5.5, y: 1.5), startRadius: 0, endCenter: CGPoint(x: 5.5, y: 2.0), endRadius: 5.5, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        }
        ctx.restoreGState()

        ctx.addPath(tunnelOuter)
        ctx.setLineWidth(0.75)
        ctx.setStrokeColor(red: 0.44, green: 0.58, blue: 0.76, alpha: 0.45)
        ctx.strokePath()

        ctx.restoreGState()
    }

    // MARK: - Surface Diamond-Dust Glints

    static func drawSurfaceGlints(ctx: CGContext, engine: SnowEngine, width: CGFloat, isLight: Bool) {
        for g in engine.glints {
            let t = g.age / g.maxAge
            let env = sin(t * .pi)
            let alpha = env * env * (isLight ? 0.72 : 0.92)
            guard alpha > 0.05 else { continue }

            let x = g.xNorm * width
            let y = engine.frontSurfaceY(atNorm: g.xNorm) - g.yOffset
            let r = g.peakSize * (0.5 + 0.5 * env)

            ctx.saveGState()
            ctx.translateBy(x: x, y: y)
            // Delicate concave 4-point diamond star crystal glint (looks like real sparkling snow, not a + sign!)
            let inner = r * 0.22
            let star = CGMutablePath()
            star.move(to: CGPoint(x: 0, y: r))
            star.addQuadCurve(to: CGPoint(x: r, y: 0), control: CGPoint(x: inner, y: inner))
            star.addQuadCurve(to: CGPoint(x: 0, y: -r), control: CGPoint(x: inner, y: -inner))
            star.addQuadCurve(to: CGPoint(x: -r, y: 0), control: CGPoint(x: -inner, y: -inner))
            star.addQuadCurve(to: CGPoint(x: 0, y: r), control: CGPoint(x: -inner, y: inner))
            star.closeSubpath()
            ctx.addPath(star)
            ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: alpha)
            ctx.fillPath()
            ctx.restoreGState()
        }
    }

    // MARK: - Shared Ridge Path Helper

    private static func smoothRidgePath(heights: [CGFloat], baseY: CGFloat, width: CGFloat, dropBelow: CGFloat, scallopedBottom: Bool = false) -> (CGPath, CGPath) {
        let count = heights.count
        let stepX = width / CGFloat(count - 1)
        var pts: [CGPoint] = []
        pts.reserveCapacity(count)
        for i in 0..<count {
            pts.append(CGPoint(x: CGFloat(i) * stepX, y: baseY + heights[i]))
        }

        let ridge = CGMutablePath()
        ridge.move(to: CGPoint(x: 0, y: baseY - dropBelow))
        ridge.addLine(to: pts[0])
        for i in 0..<(pts.count - 1) {
            let mid = CGPoint(x: (pts[i].x + pts[i + 1].x) * 0.5, y: (pts[i].y + pts[i + 1].y) * 0.5)
            ridge.addQuadCurve(to: mid, control: pts[i])
        }
        ridge.addLine(to: pts[pts.count - 1])

        if scallopedBottom {
            // Seamless organic snow-drift bottom edge softly draping 1-3pt onto the status bar seam (zero seams!)
            ridge.addLine(to: CGPoint(x: width, y: baseY))
            let segs = max(28, Int(width / 22.0))
            for i in stride(from: segs, through: 0, by: -1) {
                let u = CGFloat(i) / CGFloat(segs)
                let x = u * width
                let edgeTaper = min(1.0, min(u * 25.0, (1.0 - u) * 25.0))
                let drape = (0.8 + 1.4 * abs(sin(u * 23.0 + 0.6)) + 0.7 * max(0, cos(u * 47.0))) * edgeTaper
                ridge.addLine(to: CGPoint(x: x, y: baseY - drape))
            }
        } else {
            ridge.addLine(to: CGPoint(x: width, y: baseY - dropBelow))
        }
        ridge.closeSubpath()

        let crest = CGMutablePath()
        crest.move(to: pts[0])
        for i in 0..<(pts.count - 1) {
            let mid = CGPoint(x: (pts[i].x + pts[i + 1].x) * 0.5, y: (pts[i].y + pts[i + 1].y) * 0.5)
            crest.addQuadCurve(to: mid, control: pts[i])
        }
        crest.addLine(to: pts[pts.count - 1])

        return (ridge, crest)
    }
}
