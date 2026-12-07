import AppKit
import CoreGraphics

/// Handcrafted Retina vector art for the Siberian Husky & Golden Retriever playing in the snow!
enum DogArt {
    static let cs = CGColorSpaceCreateDeviceRGB()

    // MARK: - Breed Palettes

    private struct DogPalette {
        let coatDark: (CGFloat, CGFloat, CGFloat)
        let coatMid: (CGFloat, CGFloat, CGFloat)
        let bellyLight: (CGFloat, CGFloat, CGFloat)
        let earColor: (CGFloat, CGFloat, CGFloat)
        let earInner: (CGFloat, CGFloat, CGFloat)
        let pawColor: (CGFloat, CGFloat, CGFloat)
        let eyeIris: (CGFloat, CGFloat, CGFloat)
        let accent: (CGFloat, CGFloat, CGFloat)
    }

    private static let huskyPalette = DogPalette(
        coatDark: (0.28, 0.34, 0.43),     // Rich slate-charcoal wolf mantle
        coatMid: (0.45, 0.53, 0.64),      // Silver-grey plush fur
        bellyLight: (0.96, 0.98, 1.00),   // Snow-white chest ruff, belly, muzzle
        earColor: (0.31, 0.37, 0.46),
        earInner: (0.90, 0.68, 0.72),     // Soft blush pink inside triangular ears
        pawColor: (0.97, 0.98, 1.00),
        eyeIris: (0.43, 0.84, 1.00),      // Signature Husky piercing ice-blue eyes!
        accent: (0.90, 0.67, 0.45)        // Oyetomi warm amber collar
    )

    private static let goldenPalette = DogPalette(
        coatDark: (0.72, 0.46, 0.17),     // Warm honey-caramel ears & shadow
        coatMid: (0.87, 0.64, 0.30),      // Lush Golden Retriever sunlit gold
        bellyLight: (0.97, 0.85, 0.58),   // Fluffy butter-cream chest & plume
        earColor: (0.69, 0.43, 0.15),     // Velvety floppy caramel ear
        earInner: (0.76, 0.52, 0.25),
        pawColor: (0.96, 0.85, 0.60),
        eyeIris: (0.22, 0.14, 0.08),      // Soulful warm dark-brown eyes
        accent: (0.84, 0.27, 0.23)        // Cozy crimson winter bandana
    )

    // MARK: - Main Entry Point

    static func drawDog(
        ctx: CGContext,
        dog: WinterDog,
        groundY: CGFloat,
        slopeAngle: CGFloat,
        scale: CGFloat,
        elapsed: CGFloat
    ) {
        let pal = dog.breed == .husky ? huskyPalette : goldenPalette

        ctx.saveGState()
        // Subtle shake jitter during wet-dog snow shake-off!
        let shakeJitterX: CGFloat = dog.activity == .shakeOff ? sin(elapsed * 55.0) * 1.9 : 0
        ctx.translateBy(x: dog.x + shakeJitterX, y: groundY + dog.jumpY)

        // Contact shadow cast onto snowbank below (fades when jumping high)
        let shadowScale = max(0.35, 1.0 - dog.jumpY / 42.0)
        ctx.saveGState()
        ctx.translateBy(x: 0, y: -dog.jumpY)
        ctx.setFillColor(red: 0.28, green: 0.41, blue: 0.58, alpha: 0.32 * shadowScale)
        ctx.fillEllipse(in: CGRect(x: -14 * scale * shadowScale, y: -2.2, width: 28 * scale * shadowScale, height: 4.5 * scale))
        ctx.restoreGState()

        // Follow hill slope gently while grounded
        if dog.jumpY < 2.0 && dog.activity != .snowDiveBuried {
            ctx.rotate(by: max(-0.22, min(0.22, slopeAngle * 0.75)))
        }
        ctx.scaleBy(x: dog.facing * scale, y: scale)

        switch dog.activity {
        case .snowDiveBuried:
            drawBuriedDivePose(ctx: ctx, dog: dog, pal: pal)
        case .cozyNap:
            drawCozyNapPose(ctx: ctx, dog: dog, pal: pal, elapsed: elapsed)
        case .sitWatch, .sniffSnowman, .howl:
            drawSeatedPose(ctx: ctx, dog: dog, pal: pal, elapsed: elapsed)
        case .playBow:
            drawPlayBowPose(ctx: ctx, dog: dog, pal: pal)
        default:
            drawStandingActivePose(ctx: ctx, dog: dog, pal: pal, elapsed: elapsed)
        }

        ctx.restoreGState()
    }

    // MARK: - Standing / Trotting / Zoomies / Digging / Leaping / Shake Pose

    private static func drawStandingActivePose(ctx: CGContext, dog: WinterDog, pal: DogPalette, elapsed: CGFloat) {
        let isRunning = dog.activity == .zoomies || dog.activity == .fetchChase
        let isMoving = isRunning || dog.activity == .trot || dog.activity == .fetchReturn
        let isDigging = dog.activity == .digSnow
        let isLeaping = dog.activity == .snowDiveLeap || (dog.activity == .catchFlake && dog.jumpY > 2)

        // Leg angles
        let fl: CGFloat
        let fr: CGFloat
        let bl: CGFloat
        let br: CGFloat

        if isLeaping {
            if dog.activity == .snowDiveLeap && dog.jumpVy < 0 {
                // Nose-first dive toward the snow!!
                ctx.rotate(by: -0.58)
            } else {
                ctx.rotate(by: 0.28)
            }
            fl = 0.55; fr = 0.38; bl = -0.52; br = -0.35
        } else if isDigging {
            fl = 0.25 + sin(dog.gaitPhase) * 0.52
            fr = 0.25 - sin(dog.gaitPhase) * 0.52
            bl = -0.18; br = -0.12
        } else if isRunning {
            let s = sin(dog.gaitPhase)
            fl = s * 0.72
            fr = sin(dog.gaitPhase + 0.45) * 0.72
            bl = -s * 0.70
            br = -sin(dog.gaitPhase + 0.45) * 0.70
        } else if isMoving {
            let s = sin(dog.gaitPhase)
            fl = s * 0.46
            fr = -s * 0.46
            bl = -s * 0.46
            br = s * 0.46
        } else {
            fl = 0.04; fr = -0.04; bl = -0.04; br = 0.04
        }

        let bobY: CGFloat = isMoving ? abs(sin(dog.gaitPhase)) * (isRunning ? 2.2 : 1.1) : 0
        let pitch: CGFloat = isDigging ? -0.22 : (isRunning ? sin(dog.gaitPhase) * 0.09 : 0)

        ctx.saveGState()
        ctx.translateBy(x: 0, y: bobY)
        ctx.rotate(by: pitch)

        // 1. Far legs (slightly darker for 3D depth)
        drawLeg(ctx: ctx, hip: CGPoint(x: -7.5, y: 8.5), angle: br, length: 9.2, thickness: 3.1, color: darken(pal.coatMid, 0.80), paw: darken(pal.pawColor, 0.88))
        drawLeg(ctx: ctx, hip: CGPoint(x: 6.5, y: 8.5), angle: fr, length: 9.2, thickness: 3.0, color: darken(pal.coatMid, 0.82), paw: darken(pal.pawColor, 0.88))

        // 2. Fluffy animated tail!
        drawTail(ctx: ctx, root: CGPoint(x: -11.5, y: 12.2), breed: dog.breed, wag: sin(dog.tailPhase), pal: pal, raised: isRunning ? 0.25 : 0)

        // 3. Plump dog torso + chest ruff
        drawTorso(ctx: ctx, center: CGPoint(x: -1.0, y: 11.4), width: 21.5, height: 10.6, breed: dog.breed, pal: pal)

        // 4. Near legs
        let nearLegColor = dog.breed == .husky ? pal.bellyLight : pal.coatMid
        drawLeg(ctx: ctx, hip: CGPoint(x: -6.5, y: 8.6), angle: bl, length: 9.4, thickness: 3.3, color: nearLegColor, paw: pal.pawColor)
        drawLeg(ctx: ctx, hip: CGPoint(x: 7.4, y: 8.6), angle: fl, length: 9.4, thickness: 3.2, color: nearLegColor, paw: pal.pawColor)

        // 5. Collar / Bandana
        drawCollarOrBandana(ctx: ctx, neck: CGPoint(x: 8.2, y: 14.2), breed: dog.breed, pal: pal)

        // 6. Expressive Breed Head!
        let headTilt: CGFloat = isDigging ? -0.35 : (dog.activity == .catchFlake ? 0.35 : (isRunning ? -0.05 : sin(elapsed * 2.0) * 0.04))
        let panting = isRunning || isMoving || dog.activity == .catchFlake
        drawHead(
            ctx: ctx,
            center: CGPoint(x: 11.4, y: 18.0),
            tilt: headTilt,
            breed: dog.breed,
            pal: pal,
            panting: panting,
            happyClosedEyes: dog.activity == .shakeOff,
            howling: false,
            snowOnNose: dog.snowOnNose,
            carryingBall: dog.carryingBall,
            earBounce: isMoving ? abs(sin(dog.gaitPhase)) * 0.24 : 0
        )

        ctx.restoreGState()
    }

    // MARK: - Classic Dog Play Bow (Chest Low, Rump High, Fast Wagging Tail!)

    private static func drawPlayBowPose(ctx: CGContext, dog: WinterDog, pal: DogPalette) {
        // Back legs planted upright, front legs stretched flat forward into snow!
        drawLeg(ctx: ctx, hip: CGPoint(x: -8.0, y: 10.5), angle: -0.15, length: 10.5, thickness: 3.1, color: darken(pal.coatMid, 0.82), paw: darken(pal.pawColor, 0.88))
        drawTail(ctx: ctx, root: CGPoint(x: -11.5, y: 14.8), breed: dog.breed, wag: sin(dog.tailPhase) * 1.4, pal: pal, raised: 0.35)

        // Sloped torso (high rump -> low chest)
        ctx.saveGState()
        ctx.translateBy(x: -0.5, y: 10.2)
        ctx.rotate(by: -0.36)
        drawTorso(ctx: ctx, center: .zero, width: 21.5, height: 10.2, breed: dog.breed, pal: pal)
        ctx.restoreGState()

        let nearLegColor = dog.breed == .husky ? pal.bellyLight : pal.coatMid
        drawLeg(ctx: ctx, hip: CGPoint(x: -6.8, y: 10.6), angle: -0.08, length: 10.6, thickness: 3.3, color: nearLegColor, paw: pal.pawColor)
        // Stretched front paws flat forward on the snow!
        drawLeg(ctx: ctx, hip: CGPoint(x: 6.0, y: 5.5), angle: 1.25, length: 9.2, thickness: 3.0, color: darken(nearLegColor, 0.88), paw: pal.pawColor)
        drawLeg(ctx: ctx, hip: CGPoint(x: 7.2, y: 5.2), angle: 1.32, length: 9.4, thickness: 3.2, color: nearLegColor, paw: pal.pawColor)

        drawCollarOrBandana(ctx: ctx, neck: CGPoint(x: 8.4, y: 9.8), breed: dog.breed, pal: pal)
        drawHead(
            ctx: ctx,
            center: CGPoint(x: 12.2, y: 13.0),
            tilt: 0.14,
            breed: dog.breed,
            pal: pal,
            panting: true,
            happyClosedEyes: false,
            howling: false,
            snowOnNose: dog.snowOnNose,
            carryingBall: false,
            earBounce: 0.08
        )
    }

    // MARK: - Seated Watch / Sniff Snowman / Classic Husky "AWOO~" Howl!

    private static func drawSeatedPose(ctx: CGContext, dog: WinterDog, pal: DogPalette, elapsed: CGFloat) {
        let isHowling = dog.activity == .howl
        let isSniffing = dog.activity == .sniffSnowman

        // Sweeping tail resting on the snow
        drawTail(ctx: ctx, root: CGPoint(x: -8.5, y: 5.0), breed: dog.breed, wag: sin(dog.tailPhase) * 0.75, pal: pal, raised: -0.25)

        // Angled seated torso
        ctx.saveGState()
        ctx.translateBy(x: -1.5, y: 10.2)
        ctx.rotate(by: 0.62)
        drawTorso(ctx: ctx, center: .zero, width: 19.0, height: 10.8, breed: dog.breed, pal: pal)
        ctx.restoreGState()

        // Tucked haunch + hind paw
        let nearCol = dog.breed == .husky ? pal.bellyLight : pal.coatMid
        ctx.setFillColor(red: nearCol.0, green: nearCol.1, blue: nearCol.2, alpha: 1.0)
        ctx.fillEllipse(in: CGRect(x: -10.5, y: 0.5, width: 10.5, height: 8.5))
        ctx.setFillColor(red: pal.pawColor.0, green: pal.pawColor.1, blue: pal.pawColor.2, alpha: 1.0)
        ctx.fillEllipse(in: CGRect(x: -2.5, y: -0.5, width: 5.5, height: 3.4))

        // Straight front legs planted neatly on the snow
        drawLeg(ctx: ctx, hip: CGPoint(x: 3.2, y: 11.2), angle: 0.08, length: 11.4, thickness: 3.0, color: darken(nearCol, 0.86), paw: pal.pawColor)
        drawLeg(ctx: ctx, hip: CGPoint(x: 4.8, y: 11.4), angle: 0.04, length: 11.6, thickness: 3.2, color: nearCol, paw: pal.pawColor)

        drawCollarOrBandana(ctx: ctx, neck: CGPoint(x: 4.5, y: 17.2), breed: dog.breed, pal: pal)

        let tilt: CGFloat = isHowling ? 0.68 : (isSniffing ? -0.14 + sin(elapsed * 8.0) * 0.05 : 0.08)
        drawHead(
            ctx: ctx,
            center: CGPoint(x: 5.8, y: 21.8),
            tilt: tilt,
            breed: dog.breed,
            pal: pal,
            panting: !isHowling && !isSniffing,
            happyClosedEyes: isHowling,
            howling: isHowling,
            snowOnNose: dog.snowOnNose,
            carryingBall: false,
            earBounce: 0
        )
    }

    // MARK: - Hilarious Snow-Dive Faceplant (Butt & Wagging Tail Sticking Out of the Snow!)

    private static func drawBuriedDivePose(ctx: CGContext, dog: WinterDog, pal: DogPalette) {
        let wiggle = sin(dog.tailPhase * 1.1) * 0.14

        // Cute fluffy rump tilted upside-down into the snowbank!
        ctx.saveGState()
        ctx.translateBy(x: 0, y: 3.5)
        ctx.rotate(by: -0.88 + wiggle)

        // Wagging plume tail sticking proudly skyward!
        drawTail(ctx: ctx, root: CGPoint(x: -8.5, y: 6.5), breed: dog.breed, wag: sin(dog.tailPhase) * 1.6, pal: pal, raised: 0.45)

        // Half-buried torso sticking out
        drawTorso(ctx: ctx, center: CGPoint(x: -1.5, y: 4.5), width: 17.0, height: 11.0, breed: dog.breed, pal: pal)

        // Kicking hind legs waving in the air!
        let nearCol = dog.breed == .husky ? pal.bellyLight : pal.coatMid
        drawLeg(ctx: ctx, hip: CGPoint(x: -7.5, y: 3.0), angle: -0.55 + sin(dog.tailPhase * 1.3) * 0.35, length: 9.0, thickness: 3.1, color: darken(nearCol, 0.85), paw: pal.pawColor)
        drawLeg(ctx: ctx, hip: CGPoint(x: -5.8, y: 4.0), angle: -0.35 - sin(dog.tailPhase * 1.3) * 0.35, length: 9.2, thickness: 3.2, color: nearCol, paw: pal.pawColor)
        ctx.restoreGState()

        // Fresh snow splash rim heaped right around where the dog's face plunged in!
        ctx.setFillColor(red: 0.96, green: 0.98, blue: 1.0, alpha: 0.96)
        ctx.fillEllipse(in: CGRect(x: -5.5, y: -2.0, width: 15.0, height: 6.2))
        ctx.fillEllipse(in: CGRect(x: 2.0, y: -1.5, width: 9.0, height: 5.0))
    }

    // MARK: - Cozy Snow Curl (Husky Donut / Golden Resting Belly-Down!)

    private static func drawCozyNapPose(ctx: CGContext, dog: WinterDog, pal: DogPalette, elapsed: CGFloat) {
        let breathe = 1.0 + sin(elapsed * 2.1) * 0.035

        ctx.saveGState()
        ctx.scaleBy(x: 1.0, y: breathe)

        if dog.breed == .husky {
            // Iconic Husky Snow-Donut curled snugly with fluffy tail tucked over its nose!
            ctx.setFillColor(red: pal.coatDark.0, green: pal.coatDark.1, blue: pal.coatDark.2, alpha: 1.0)
            ctx.fillEllipse(in: CGRect(x: -13.0, y: 0.0, width: 25.0, height: 13.0))

            // Silver-grey curled back highlight
            ctx.setFillColor(red: pal.coatMid.0, green: pal.coatMid.1, blue: pal.coatMid.2, alpha: 0.92)
            ctx.fillEllipse(in: CGRect(x: -10.5, y: 2.8, width: 20.0, height: 9.0))

            // Curled sleepy head tucked in front
            drawHead(ctx: ctx, center: CGPoint(x: 7.5, y: 6.8), tilt: -0.25, breed: .husky, pal: pal, panting: false, happyClosedEyes: true, howling: false, snowOnNose: 0, carryingBall: false, earBounce: 0)

            // Thick fluffy white-and-grey plume tail curled warmly across its nose!
            let tailPath = CGMutablePath()
            tailPath.move(to: CGPoint(x: -11.5, y: 4.0))
            tailPath.addQuadCurve(to: CGPoint(x: 10.5, y: 3.2), control: CGPoint(x: -1.0, y: -1.5))
            tailPath.addQuadCurve(to: CGPoint(x: 8.5, y: 7.5), control: CGPoint(x: 12.5, y: 6.0))
            tailPath.addQuadCurve(to: CGPoint(x: -9.5, y: 7.0), control: CGPoint(x: -1.0, y: 4.5))
            tailPath.closeSubpath()
            ctx.addPath(tailPath)
            ctx.setFillColor(red: 0.95, green: 0.97, blue: 1.0, alpha: 0.98)
            ctx.fillPath()
        } else {
            // Golden Retriever cozy sphinx-rest on the snow!
            drawTail(ctx: ctx, root: CGPoint(x: -12.0, y: 4.0), breed: .golden, wag: sin(dog.tailPhase) * 0.35, pal: pal, raised: -0.35)
            drawTorso(ctx: ctx, center: CGPoint(x: -1.5, y: 5.5), width: 23.0, height: 10.5, breed: .golden, pal: pal)
            // Front paws tucked peacefully forward
            ctx.setFillColor(red: pal.pawColor.0, green: pal.pawColor.1, blue: pal.pawColor.2, alpha: 1.0)
            ctx.fillEllipse(in: CGRect(x: 6.0, y: 0.0, width: 9.0, height: 3.8))
            drawCollarOrBandana(ctx: ctx, neck: CGPoint(x: 8.0, y: 8.2), breed: .golden, pal: pal)
            drawHead(ctx: ctx, center: CGPoint(x: 11.2, y: 9.8), tilt: -0.18, breed: .golden, pal: pal, panting: false, happyClosedEyes: true, howling: false, snowOnNose: 0, carryingBall: false, earBounce: 0)
        }

        ctx.restoreGState()
    }

    // MARK: - Anatomical Parts

    private static func drawTorso(ctx: CGContext, center: CGPoint, width: CGFloat, height: CGFloat, breed: DogBreed, pal: DogPalette) {
        let rect = CGRect(x: center.x - width * 0.5, y: center.y - height * 0.5, width: width, height: height)
        let bodyPath = CGPath(roundedRect: rect, cornerWidth: height * 0.48, cornerHeight: height * 0.48, transform: nil)

        ctx.saveGState()
        ctx.addPath(bodyPath)
        ctx.clip()

        if breed == .husky {
            // Crisp snow-white base coat
            ctx.setFillColor(red: pal.bellyLight.0, green: pal.bellyLight.1, blue: pal.bellyLight.2, alpha: 1.0)
            ctx.fill(rect)
            // Classic Husky dark slate-silver saddle sweeping smoothly across back & flanks!
            let saddle = CGMutablePath()
            saddle.move(to: CGPoint(x: rect.minX - 2, y: rect.maxY + 2))
            saddle.addLine(to: CGPoint(x: rect.maxX + 2, y: rect.maxY + 2))
            saddle.addLine(to: CGPoint(x: rect.maxX + 2, y: center.y + 1.0))
            saddle.addQuadCurve(
                to: CGPoint(x: center.x - 1.0, y: center.y - 0.8),
                control: CGPoint(x: center.x + 5.0, y: center.y - 1.5)
            )
            saddle.addQuadCurve(
                to: CGPoint(x: rect.minX - 2, y: center.y + 0.5),
                control: CGPoint(x: rect.minX + 3.0, y: center.y - 1.2)
            )
            saddle.closeSubpath()
            ctx.addPath(saddle)
            let gCols = [
                CGColor(colorSpace: cs, components: [pal.coatDark.0, pal.coatDark.1, pal.coatDark.2, 1.0])!,
                CGColor(colorSpace: cs, components: [pal.coatMid.0, pal.coatMid.1, pal.coatMid.2, 1.0])!
            ] as CFArray
            ctx.clip()
            if let g = CGGradient(colorsSpace: cs, colors: gCols, locations: [0.0, 1.0]) {
                ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: rect.maxY), end: CGPoint(x: 0, y: center.y - 2), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            }
        } else {
            // Golden Retriever warm sunlit honey-gold coat with creamy feathered underbelly
            let gCols = [
                CGColor(colorSpace: cs, components: [pal.coatDark.0, pal.coatDark.1, pal.coatDark.2, 1.0])!,
                CGColor(colorSpace: cs, components: [pal.coatMid.0, pal.coatMid.1, pal.coatMid.2, 1.0])!,
                CGColor(colorSpace: cs, components: [pal.bellyLight.0, pal.bellyLight.1, pal.bellyLight.2, 1.0])!
            ] as CFArray
            if let g = CGGradient(colorsSpace: cs, colors: gCols, locations: [0.0, 0.52, 1.0]) {
                ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: rect.maxY), end: CGPoint(x: 0, y: rect.minY), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            }
        }
        ctx.restoreGState()

        // Fluffy chest ruff!
        ctx.setFillColor(red: pal.bellyLight.0, green: pal.bellyLight.1, blue: pal.bellyLight.2, alpha: 0.98)
        ctx.fillEllipse(in: CGRect(x: center.x + width * 0.16, y: center.y - height * 0.42, width: 9.5, height: 8.6))
    }

    private static func drawLeg(ctx: CGContext, hip: CGPoint, angle: CGFloat, length: CGFloat, thickness: CGFloat, color: (CGFloat, CGFloat, CGFloat), paw: (CGFloat, CGFloat, CGFloat)) {
        ctx.saveGState()
        ctx.translateBy(x: hip.x, y: hip.y)
        ctx.rotate(by: angle)

        ctx.setStrokeColor(red: color.0, green: color.1, blue: color.2, alpha: 1.0)
        ctx.setLineWidth(thickness)
        ctx.setLineCap(.round)
        ctx.move(to: .zero)
        ctx.addLine(to: CGPoint(x: 0, y: -length + 1.2))
        ctx.strokePath()

        // Plump little snow-ready paw
        ctx.setFillColor(red: paw.0, green: paw.1, blue: paw.2, alpha: 1.0)
        ctx.fillEllipse(in: CGRect(x: -thickness * 0.45, y: -length - 0.8, width: thickness * 1.45, height: 2.8))
        ctx.restoreGState()
    }

    private static func drawTail(ctx: CGContext, root: CGPoint, breed: DogBreed, wag: CGFloat, pal: DogPalette, raised: CGFloat) {
        ctx.saveGState()
        ctx.translateBy(x: root.x, y: root.y)
        ctx.rotate(by: wag * 0.34 + raised)

        if breed == .husky {
            // Plush curled Husky sickle tail arcing gracefully forward over the back!
            let outer = CGMutablePath()
            outer.move(to: .zero)
            outer.addCurve(
                to: CGPoint(x: 1.5, y: 12.2),
                control1: CGPoint(x: -10.5, y: 2.5),
                control2: CGPoint(x: -9.0, y: 13.5)
            )
            outer.addQuadCurve(to: CGPoint(x: -3.2, y: 8.5), control: CGPoint(x: -1.5, y: 9.5))
            outer.addQuadCurve(to: CGPoint(x: 0, y: -2.0), control: CGPoint(x: -5.5, y: 2.5))
            outer.closeSubpath()

            ctx.addPath(outer)
            ctx.setFillColor(red: pal.coatDark.0, green: pal.coatDark.1, blue: pal.coatDark.2, alpha: 1.0)
            ctx.fillPath()

            // Fluffy snow-white inner plume of Husky tail
            ctx.setStrokeColor(red: 0.96, green: 0.98, blue: 1.0, alpha: 0.96)
            ctx.setLineWidth(2.6)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: -1.5, y: 0.5))
            ctx.addCurve(to: CGPoint(x: 0.2, y: 10.6), control1: CGPoint(x: -7.5, y: 2.8), control2: CGPoint(x: -6.5, y: 10.5))
            ctx.strokePath()
        } else {
            // Sweeping feathery Golden Retriever plume tail!
            let plume = CGMutablePath()
            plume.move(to: .zero)
            plume.addQuadCurve(to: CGPoint(x: -12.5, y: 7.5), control: CGPoint(x: -7.5, y: 7.0))
            plume.addQuadCurve(to: CGPoint(x: -6.5, y: 0.5), control: CGPoint(x: -10.5, y: 1.0))
            plume.addQuadCurve(to: CGPoint(x: 0.5, y: -2.2), control: CGPoint(x: -3.5, y: -2.0))
            plume.closeSubpath()

            ctx.addPath(plume)
            ctx.setFillColor(red: pal.bellyLight.0, green: pal.bellyLight.1, blue: pal.bellyLight.2, alpha: 1.0)
            ctx.fillPath()

            // Golden upper ridge along the tail
            ctx.setStrokeColor(red: pal.coatMid.0, green: pal.coatMid.1, blue: pal.coatMid.2, alpha: 1.0)
            ctx.setLineWidth(2.1)
            ctx.setLineCap(.round)
            ctx.move(to: .zero)
            ctx.addQuadCurve(to: CGPoint(x: -12.0, y: 7.2), control: CGPoint(x: -7.2, y: 6.4))
            ctx.strokePath()
        }
        ctx.restoreGState()
    }

    private static func drawCollarOrBandana(ctx: CGContext, neck: CGPoint, breed: DogBreed, pal: DogPalette) {
        ctx.saveGState()
        ctx.translateBy(x: neck.x, y: neck.y)
        if breed == .husky {
            // Sleek Oyetomi-amber collar + golden brass tag
            ctx.setStrokeColor(red: pal.accent.0, green: pal.accent.1, blue: pal.accent.2, alpha: 1.0)
            ctx.setLineWidth(2.3)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: -3.2, y: 1.8))
            ctx.addLine(to: CGPoint(x: 3.4, y: -1.4))
            ctx.strokePath()

            ctx.setFillColor(red: 1.0, green: 0.86, blue: 0.48, alpha: 1.0)
            ctx.fillEllipse(in: CGRect(x: 2.0, y: -3.6, width: 2.8, height: 2.8))
        } else {
            // Cozy crimson winter bandana triangle bib!
            let bib = CGMutablePath()
            bib.move(to: CGPoint(x: -3.2, y: 1.8))
            bib.addLine(to: CGPoint(x: 4.0, y: -1.2))
            bib.addLine(to: CGPoint(x: 2.4, y: -6.2))
            bib.addLine(to: CGPoint(x: -2.2, y: -1.6))
            bib.closeSubpath()
            ctx.addPath(bib)
            ctx.setFillColor(red: pal.accent.0, green: pal.accent.1, blue: pal.accent.2, alpha: 1.0)
            ctx.fillPath()
            // Tiny cream snow-stitch accent on bandana
            ctx.setStrokeColor(red: 1.0, green: 0.92, blue: 0.78, alpha: 0.75)
            ctx.setLineWidth(0.7)
            ctx.move(to: CGPoint(x: -1.8, y: 0.2))
            ctx.addLine(to: CGPoint(x: 2.6, y: -1.8))
            ctx.strokePath()
        }
        ctx.restoreGState()
    }

    private static func drawHead(
        ctx: CGContext,
        center: CGPoint,
        tilt: CGFloat,
        breed: DogBreed,
        pal: DogPalette,
        panting: Bool,
        happyClosedEyes: Bool,
        howling: Bool,
        snowOnNose: CGFloat,
        carryingBall: Bool,
        earBounce: CGFloat
    ) {
        ctx.saveGState()
        ctx.translateBy(x: center.x, y: center.y)
        ctx.rotate(by: tilt)

        if breed == .husky {
            // Far upright triangular Husky ear
            drawHuskyEar(ctx: ctx, base: CGPoint(x: 1.8, y: 4.5), lean: 0.14, scale: 0.92, pal: pal, isFar: true)

            // Fluffy white cheeks & cranium
            ctx.setFillColor(red: pal.bellyLight.0, green: pal.bellyLight.1, blue: pal.bellyLight.2, alpha: 1.0)
            ctx.fillEllipse(in: CGRect(x: -6.4, y: -5.4, width: 12.6, height: 11.4))

            // Iconic Husky charcoal-grey forehead cap & mask!
            ctx.saveGState()
            ctx.addEllipse(in: CGRect(x: -6.4, y: -5.4, width: 12.6, height: 11.4))
            ctx.clip()
            let mask = CGMutablePath()
            mask.move(to: CGPoint(x: -7.5, y: 7.0))
            mask.addLine(to: CGPoint(x: 7.0, y: 7.0))
            mask.addLine(to: CGPoint(x: 5.5, y: 1.5))
            mask.addQuadCurve(to: CGPoint(x: 1.2, y: 3.0), control: CGPoint(x: 3.5, y: 0.8))
            mask.addQuadCurve(to: CGPoint(x: -2.0, y: -2.2), control: CGPoint(x: -0.5, y: 1.0))
            mask.addLine(to: CGPoint(x: -7.5, y: -3.5))
            mask.closeSubpath()
            ctx.addPath(mask)
            ctx.setFillColor(red: pal.coatDark.0, green: pal.coatDark.1, blue: pal.coatDark.2, alpha: 1.0)
            ctx.fillPath()
            ctx.restoreGState()

            // Crisp white lupine snout
            ctx.setFillColor(red: pal.bellyLight.0, green: pal.bellyLight.1, blue: pal.bellyLight.2, alpha: 1.0)
            ctx.fillEllipse(in: CGRect(x: 2.2, y: -3.6, width: 8.6, height: 5.4))

            // Near upright triangular Husky ear
            drawHuskyEar(ctx: ctx, base: CGPoint(x: -2.6, y: 4.6), lean: -0.18, scale: 1.0, pal: pal, isFar: false)
        } else {
            // Golden Retriever broad warm golden cranium
            let headRect = CGRect(x: -6.8, y: -5.6, width: 13.4, height: 11.8)
            ctx.saveGState()
            ctx.addEllipse(in: headRect)
            ctx.clip()
            let gCols = [
                CGColor(colorSpace: cs, components: [pal.coatMid.0, pal.coatMid.1, pal.coatMid.2, 1.0])!,
                CGColor(colorSpace: cs, components: [pal.bellyLight.0, pal.bellyLight.1, pal.bellyLight.2, 1.0])!
            ] as CFArray
            if let g = CGGradient(colorsSpace: cs, colors: gCols, locations: [0.0, 1.0]) {
                ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: headRect.maxY), end: CGPoint(x: 0, y: headRect.minY), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            }
            ctx.restoreGState()

            // Soft golden-cream muzzle
            ctx.setFillColor(red: pal.bellyLight.0, green: pal.bellyLight.1, blue: pal.bellyLight.2, alpha: 1.0)
            ctx.fillEllipse(in: CGRect(x: 2.6, y: -3.9, width: 8.8, height: 5.8))
        }

        // Open mouth / panting happy pink tongue / howling "O" mouth / carrying snowball!
        if carryingBall {
            ctx.setFillColor(red: 0.98, green: 0.99, blue: 1.0, alpha: 1.0)
            ctx.fillEllipse(in: CGRect(x: 6.2, y: -5.4, width: 5.6, height: 5.6))
            ctx.setStrokeColor(red: 0.65, green: 0.78, blue: 0.92, alpha: 0.7)
            ctx.setLineWidth(0.6)
            ctx.strokeEllipse(in: CGRect(x: 6.2, y: -5.4, width: 5.6, height: 5.6))
        } else if howling {
            ctx.setFillColor(red: 0.20, green: 0.12, blue: 0.14, alpha: 0.95)
            ctx.fillEllipse(in: CGRect(x: 7.8, y: -3.2, width: 3.4, height: 2.8))
        } else if panting {
            // Happy smiling jaw + bouncing pink tongue!
            ctx.setStrokeColor(red: 0.18, green: 0.15, blue: 0.16, alpha: 0.9)
            ctx.setLineWidth(0.85)
            ctx.move(to: CGPoint(x: 4.5, y: -2.2))
            ctx.addQuadCurve(to: CGPoint(x: 9.8, y: -2.0), control: CGPoint(x: 7.2, y: -3.4))
            ctx.strokePath()

            ctx.setFillColor(red: 0.95, green: 0.45, blue: 0.54, alpha: 1.0)
            ctx.fillEllipse(in: CGRect(x: 6.6, y: -5.4, width: 2.8, height: 3.4))
        } else {
            // Gentle happy smile
            ctx.setStrokeColor(red: 0.18, green: 0.15, blue: 0.16, alpha: 0.85)
            ctx.setLineWidth(0.8)
            ctx.move(to: CGPoint(x: 4.8, y: -2.3))
            ctx.addQuadCurve(to: CGPoint(x: 9.5, y: -1.8), control: CGPoint(x: 7.4, y: -3.1))
            ctx.strokePath()
        }

        // Glossy button nose
        ctx.setFillColor(red: 0.10, green: 0.11, blue: 0.14, alpha: 1.0)
        ctx.fillEllipse(in: CGRect(x: 8.8, y: -1.0, width: 3.0, height: 2.3))
        ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.55)
        ctx.fillEllipse(in: CGRect(x: 9.4, y: 0.2, width: 1.1, height: 0.7))

        // Cute little snow dot perched right on the dog's nose after diving or digging!
        if snowOnNose > 0.1 {
            ctx.setFillColor(red: 0.99, green: 1.0, blue: 1.0, alpha: min(1.0, snowOnNose))
            ctx.fillEllipse(in: CGRect(x: 8.6, y: 0.5, width: 2.7, height: 2.1))
        }

        // Expressive eye!
        let eyePos = CGPoint(x: 2.5, y: 1.4)
        if happyClosedEyes {
            ctx.setStrokeColor(red: 0.12, green: 0.14, blue: 0.18, alpha: 0.95)
            ctx.setLineWidth(1.1)
            ctx.setLineCap(.round)
            ctx.move(to: CGPoint(x: eyePos.x - 1.5, y: eyePos.y))
            ctx.addQuadCurve(to: CGPoint(x: eyePos.x + 1.5, y: eyePos.y), control: CGPoint(x: eyePos.x, y: eyePos.y + 1.5))
            ctx.strokePath()
        } else {
            // Colored iris (piercing ice-blue for Husky, warm deep-brown for Golden!)
            ctx.setFillColor(red: pal.eyeIris.0, green: pal.eyeIris.1, blue: pal.eyeIris.2, alpha: 1.0)
            ctx.fillEllipse(in: CGRect(x: eyePos.x - 1.45, y: eyePos.y - 1.45, width: 2.9, height: 2.9))
            // Dark pupil
            ctx.setFillColor(red: 0.06, green: 0.08, blue: 0.11, alpha: 1.0)
            ctx.fillEllipse(in: CGRect(x: eyePos.x - 0.75, y: eyePos.y - 0.85, width: 1.6, height: 1.6))
            // Bright life catchlight
            ctx.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.95)
            ctx.fillEllipse(in: CGRect(x: eyePos.x - 0.25, y: eyePos.y + 0.15, width: 0.85, height: 0.85))
        }

        // Golden Retriever floppy velvety ear drawn over the side of the head (bounces when running!)
        if breed == .golden {
            ctx.saveGState()
            ctx.translateBy(x: -1.6, y: 3.4)
            ctx.rotate(by: -0.18 - earBounce)
            let ear = CGMutablePath()
            ear.move(to: CGPoint(x: 0, y: 0.8))
            ear.addCurve(to: CGPoint(x: -3.2, y: -8.2), control1: CGPoint(x: -4.2, y: -1.0), control2: CGPoint(x: -5.4, y: -6.5))
            ear.addQuadCurve(to: CGPoint(x: 1.4, y: -6.5), control: CGPoint(x: -0.8, y: -9.2))
            ear.addQuadCurve(to: CGPoint(x: 2.2, y: 0.5), control: CGPoint(x: 2.8, y: -3.2))
            ear.closeSubpath()
            ctx.addPath(ear)
            ctx.setFillColor(red: pal.earColor.0, green: pal.earColor.1, blue: pal.earColor.2, alpha: 1.0)
            ctx.fillPath()
            ctx.restoreGState()
        }

        ctx.restoreGState()
    }

    private static func drawHuskyEar(ctx: CGContext, base: CGPoint, lean: CGFloat, scale: CGFloat, pal: DogPalette, isFar: Bool) {
        ctx.saveGState()
        ctx.translateBy(x: base.x, y: base.y)
        ctx.rotate(by: lean)
        ctx.scaleBy(x: scale, y: scale)

        let outer = CGMutablePath()
        outer.move(to: CGPoint(x: -3.0, y: -0.8))
        outer.addLine(to: CGPoint(x: 0.2, y: 7.4))
        outer.addLine(to: CGPoint(x: 3.0, y: -0.6))
        outer.closeSubpath()
        ctx.addPath(outer)
        let c = isFar ? darken(pal.earColor, 0.82) : pal.earColor
        ctx.setFillColor(red: c.0, green: c.1, blue: c.2, alpha: 1.0)
        ctx.fillPath()

        if !isFar {
            let inner = CGMutablePath()
            inner.move(to: CGPoint(x: -1.5, y: 0.2))
            inner.addLine(to: CGPoint(x: 0.2, y: 5.2))
            inner.addLine(to: CGPoint(x: 1.6, y: 0.2))
            inner.closeSubpath()
            ctx.addPath(inner)
            ctx.setFillColor(red: pal.earInner.0, green: pal.earInner.1, blue: pal.earInner.2, alpha: 0.85)
            ctx.fillPath()
        }
        ctx.restoreGState()
    }

    // MARK: - Dog Snow Effects (Puffs, Breath, Paw Prints, Snowball, Floating Notes)

    static func drawDogEffects(ctx: CGContext, pack: DogPackEngine, engine: SnowEngine, width: CGFloat, isLight: Bool) {
        // 1. Subtle blue paw prints indented softly in the snowbank
        for p in pack.pawPrints {
            let t = p.age / p.maxAge
            let a = (1.0 - t) * (isLight ? 0.30 : 0.36)
            guard a > 0.02 else { continue }
            let px = p.xNorm * width
            let py = engine.frontSurfaceY(atNorm: p.xNorm) - p.yOffset
            ctx.setFillColor(red: 0.36, green: 0.50, blue: 0.68, alpha: a)
            ctx.fillEllipse(in: CGRect(x: px - 2.2, y: py - 1.1, width: 4.4, height: 2.2))
        }

        // 2. Bouncing / rolling snowball when playing fetch!
        if pack.snowball.active && pack.snowball.carriedByIndex == nil {
            let b = pack.snowball
            ctx.setFillColor(red: 0.98, green: 0.99, blue: 1.0, alpha: 0.98)
            ctx.fillEllipse(in: CGRect(x: b.x - b.radius, y: b.y - b.radius, width: b.radius * 2, height: b.radius * 2))
            ctx.setStrokeColor(red: 0.60, green: 0.74, blue: 0.90, alpha: 0.65)
            ctx.setLineWidth(0.7)
            ctx.strokeEllipse(in: CGRect(x: b.x - b.radius, y: b.y - b.radius, width: b.radius * 2, height: b.radius * 2))
        }

        // 3. Flying snow powder puffs from paws, digging, diving & shake-offs!
        for p in pack.puffs {
            let t = p.age / p.maxAge
            let a = (1.0 - t) * (isLight ? 0.75 : 0.92)
            guard a > 0.02 else { continue }
            let r = p.radius * (1.0 - 0.35 * t)
            ctx.setFillColor(red: 0.96, green: 0.98, blue: 1.0, alpha: a)
            ctx.fillEllipse(in: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2))
        }

        // 4. Delicate warm frosty breath clouds in the cold winter air
        for b in pack.breaths {
            let t = b.age / b.maxAge
            let a = sin(t * .pi) * (isLight ? 0.25 : 0.32)
            guard a > 0.02 else { continue }
            ctx.setFillColor(red: 0.90, green: 0.95, blue: 1.0, alpha: a)
            ctx.fillEllipse(in: CGRect(x: b.x - b.radius, y: b.y - b.radius, width: b.radius * 2, height: b.radius * 2))
        }

        // 5. Tiny floating musical notes (Husky howl) & sleep z's
        if !pack.notes.isEmpty {
            let nsCtx = NSGraphicsContext(cgContext: ctx, flipped: false)
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = nsCtx
            for n in pack.notes {
                let t = n.age / n.maxAge
                let a = sin(t * .pi) * 0.92
                guard a > 0.04 else { continue }
                let color = n.symbol == "z"
                    ? NSColor(calibratedRed: 0.76, green: 0.88, blue: 1.0, alpha: a)
                    : NSColor(calibratedRed: 0.96, green: 0.76, blue: 0.50, alpha: a)
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: NSFont.systemFont(ofSize: n.symbol == "z" ? 9.5 : 11.5, weight: .semibold),
                    .foregroundColor: color
                ]
                (n.symbol as NSString).draw(at: NSPoint(x: n.x, y: n.y), withAttributes: attrs)
            }
            NSGraphicsContext.restoreGraphicsState()
        }
    }

    private static func darken(_ c: (CGFloat, CGFloat, CGFloat), _ f: CGFloat) -> (CGFloat, CGFloat, CGFloat) {
        (c.0 * f, c.1 * f, c.2 * f)
    }
}
