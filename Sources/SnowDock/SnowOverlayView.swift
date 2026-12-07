import AppKit
import CoreGraphics

final class SnowOverlayView: NSView {
    private let engine: SnowEngine
    private let dogs: DogPackEngine
    var isLightTheme: Bool = false
    var masterOpacity: CGFloat = 1.0

    private let darkSprites: [FlakeKind: CGImage]
    private let lightSprites: [FlakeKind: CGImage]

    init(frame frameRect: NSRect, engine: SnowEngine, dogs: DogPackEngine) {
        self.engine = engine
        self.dogs = dogs
        self.darkSprites = WinterArt.makeFlakeSprites(isLight: false)
        self.lightSprites = WinterArt.makeFlakeSprites(isLight: true)
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        layer?.cornerRadius = 11.0
        layer?.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        layer?.masksToBounds = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) not supported")
    }

    override var isOpaque: Bool { false }

    override func hitTest(_ point: NSPoint) -> NSView? {
        return nil
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        guard masterOpacity > 0.01 else { return }
        renderScene(into: ctx, bounds: bounds)
    }

    func renderScene(into ctx: CGContext, bounds: CGRect) {
        let w = bounds.width
        let h = bounds.height

        ctx.saveGState()
        ctx.clear(bounds)
        ctx.setShouldAntialias(true)
        ctx.setAllowsAntialiasing(true)
        ctx.setAlpha(masterOpacity)

        // 1. Far distant snow powder drifting behind the alpine ridge & sculptures
        drawFlakePass(ctx: ctx, frontPass: false)

        // 2. Distant moonlit snowbank ridge
        WinterArt.drawBackSnowRidge(ctx: ctx, engine: engine, width: w, isLight: isLightTheme)

        let availAbove = max(60.0, h - engine.statusBarHeight)
        let sScale = min(1.08, max(0.76, availAbove / 108.0))

        // 3. Winter sculptures & frosted pine trees nestled into the snow hills
        if engine.sculpturesEnabled {
            let treeSway = sin(engine.elapsed * 1.4) * 1.1 + min(max(engine.currentWind * 0.04, -1.2), 1.6)

            let bgPines: [(u: CGFloat, height: CGFloat)] = w >= 760
                ? [(0.05, 33), (0.11, 24), (0.69, 34), (0.88, 38), (0.94, 27)]
                : [(0.06, 28), (0.90, 32)]
            for p in bgPines {
                let y = engine.backSurfaceY(atNorm: p.u) - 4.0
                WinterArt.drawFrostedPine(
                    ctx: ctx,
                    baseCenter: CGPoint(x: w * p.u, y: y),
                    height: p.height * sScale,
                    sway: treeSway,
                    isLight: isLightTheme,
                    isBackground: true
                )
            }

            if w >= 840 {
                let iglooU: CGFloat = 0.56
                let iglooY = engine.frontSurfaceY(atNorm: iglooU) + 1.5
                WinterArt.drawIgloo(
                    ctx: ctx,
                    baseCenter: CGPoint(x: w * iglooU, y: iglooY),
                    scale: 1.04 * sScale,
                    elapsed: engine.elapsed,
                    isLight: isLightTheme
                )
            }

            let castleU: CGFloat = w >= 760 ? 0.79 : 0.74
            let castleY = engine.frontSurfaceY(atNorm: castleU) - 1.5
            WinterArt.drawSnowCastle(
                ctx: ctx,
                baseCenter: CGPoint(x: w * castleU, y: castleY),
                scale: 1.00 * sScale,
                elapsed: engine.elapsed,
                wind: engine.currentWind,
                isLight: isLightTheme
            )

            if w >= 640 {
                let pineU: CGFloat = 0.27
                let pineY = engine.frontSurfaceY(atNorm: pineU) - 2.0
                WinterArt.drawFrostedPine(
                    ctx: ctx,
                    baseCenter: CGPoint(x: w * pineU, y: pineY),
                    height: 37 * sScale,
                    sway: treeSway * 1.15,
                    isLight: isLightTheme,
                    isBackground: false
                )
            }

            let snowmanU: CGFloat = w >= 760 ? 0.34 : 0.28
            let snowmanY = engine.frontSurfaceY(atNorm: snowmanU) - 1.5
            WinterArt.drawSnowman(
                ctx: ctx,
                baseCenter: CGPoint(x: w * snowmanU, y: snowmanY),
                scale: 1.05 * sScale,
                elapsed: engine.elapsed,
                wind: engine.currentWind,
                isLight: isLightTheme
            )
        }

        // 4. Foreground sculpted snowbank (nesting all sculpture bases cleanly into the snow)
        WinterArt.drawFrontSnowbank(ctx: ctx, engine: engine, width: w, isLight: isLightTheme)

        // 5. Diamond-dust glints on the snow hills
        WinterArt.drawSurfaceGlints(ctx: ctx, engine: engine, width: w, isLight: isLightTheme)

        // 6. Siberian Husky & Golden Retriever playing across the rolling snowbank!
        if dogs.enabled {
            let dogScale = min(1.06, max(0.80, availAbove / 106.0))
            // Draw paw prints + snowballs + puffs + dogs
            for dog in dogs.dogs {
                let u = max(0.01, min(0.99, dog.x / max(w, 1)))
                let yC = engine.frontSurfaceY(atNorm: u) - 2.8
                let eps: CGFloat = 0.012
                let yL = engine.frontSurfaceY(atNorm: max(0, u - eps))
                let yR = engine.frontSurfaceY(atNorm: min(1, u + eps))
                let dx = max(1.0, (min(1, u + eps) - max(0, u - eps)) * w)
                let slopeAngle = atan2(yR - yL, dx)

                DogArt.drawDog(
                    ctx: ctx,
                    dog: dog,
                    groundY: yC,
                    slopeAngle: slopeAngle,
                    scale: dogScale,
                    elapsed: engine.elapsed
                )
            }
            DogArt.drawDogEffects(ctx: ctx, pack: dogs, engine: engine, width: w, isLight: isLightTheme)
        }

        // 7. Midground powder + rotating foreground 6-point ice crystal snowflakes!
        drawFlakePass(ctx: ctx, frontPass: true)

        ctx.restoreGState()
    }

    private func drawFlakePass(ctx: CGContext, frontPass: Bool) {
        let sprites = isLightTheme ? lightSprites : darkSprites

        for f in engine.flakes {
            let isFront = f.depth >= 0.40
            if isFront != frontPass { continue }

            let alpha = engine.currentAlpha(for: f)
            guard alpha > 0.02, let sprite = sprites[f.kind] else { continue }

            let drawR = f.kind == .powderFine ? f.size * 1.45 : f.size * 1.55
            ctx.setAlpha(masterOpacity * alpha)

            if f.kind == .powderFine || f.kind == .powderFluffy {
                let rect = CGRect(x: f.x - drawR, y: f.y - drawR, width: drawR * 2, height: drawR * 2)
                ctx.draw(sprite, in: rect)
            } else {
                ctx.saveGState()
                ctx.translateBy(x: f.x, y: f.y)
                ctx.rotate(by: f.rotation)
                let rect = CGRect(x: -drawR, y: -drawR, width: drawR * 2, height: drawR * 2)
                ctx.draw(sprite, in: rect)
                ctx.restoreGState()
            }
        }
        ctx.setAlpha(masterOpacity)
    }
}
