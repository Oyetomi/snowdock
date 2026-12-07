import CoreGraphics
import Foundation

enum DogBreed {
    case husky
    case golden
}

enum DogActivity: Equatable {
    case trot
    case zoomies
    case playBow
    case snowDiveLeap
    case snowDiveBuried
    case digSnow
    case shakeOff
    case catchFlake
    case howl
    case sitWatch
    case sniffSnowman
    case fetchChase
    case fetchReturn
    case cozyNap
}

struct SnowPuff {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var radius: CGFloat
    var age: CGFloat
    var maxAge: CGFloat
}

struct BreathWisp {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var radius: CGFloat
    var age: CGFloat
    var maxAge: CGFloat
}

struct PawPrint {
    var xNorm: CGFloat
    var yOffset: CGFloat
    var age: CGFloat
    var maxAge: CGFloat
}

struct FloatingNote {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var symbol: String
    var age: CGFloat
    var maxAge: CGFloat
}

struct RollingSnowball {
    var active: Bool = false
    var x: CGFloat = 0
    var y: CGFloat = 0
    var vx: CGFloat = 0
    var vy: CGFloat = 0
    var radius: CGFloat = 3.8
    var carriedByIndex: Int? = nil
}

struct WinterDog {
    let breed: DogBreed
    let name: String

    var x: CGFloat
    var jumpY: CGFloat = 0       // Height above local snow surface
    var jumpVy: CGFloat = 0
    var vx: CGFloat = 0
    var facing: CGFloat = 1      // +1 right, -1 left
    var targetX: CGFloat = 200

    var activity: DogActivity = .trot
    var stateTimer: CGFloat = 3.0
    var stateElapsed: CGFloat = 0
    var gaitPhase: CGFloat = 0
    var tailPhase: CGFloat = 0
    var snowOnNose: CGFloat = 0  // 0..1 snow dust perched on nose after diving/digging!
    var pawCooldown: CGFloat = 0
    var breathCooldown: CGFloat = 1.5
    var digPuffCooldown: CGFloat = 0
    var noteCooldown: CGFloat = 0
    var carryingBall: Bool = false
}

final class DogPackEngine {
    private(set) var dogs: [WinterDog] = []
    private(set) var puffs: [SnowPuff] = []
    private(set) var breaths: [BreathWisp] = []
    private(set) var pawPrints: [PawPrint] = []
    private(set) var notes: [FloatingNote] = []
    private(set) var snowball = RollingSnowball()

    var enabled: Bool = true
    private var width: CGFloat = 1200
    private var groupEventCooldown: CGFloat = 7.0

    init(width: CGFloat) {
        self.width = max(width, 320)
        // Spawn the Siberian Husky on the left-mid snowy meadow & Golden Retriever in the center meadow!
        var husky = WinterDog(breed: .husky, name: "Koda", x: self.width * 0.21)
        husky.facing = 1
        husky.targetX = self.width * 0.44
        husky.activity = .trot
        husky.stateTimer = 4.0

        var golden = WinterDog(breed: .golden, name: "Sunny", x: self.width * 0.48)
        golden.facing = -1
        golden.targetX = self.width * 0.36
        golden.activity = .playBow
        golden.stateTimer = 2.6

        dogs = [husky, golden]
    }

    func resize(to newWidth: CGFloat) {
        let clamped = max(newWidth, 320)
        guard abs(clamped - width) > 1 else { return }
        let ratio = clamped / max(width, 1)
        width = clamped
        for i in dogs.indices {
            dogs[i].x = clampX(dogs[i].x * ratio)
            dogs[i].targetX = clampX(dogs[i].targetX * ratio)
        }
        if snowball.active {
            snowball.x = clampX(snowball.x * ratio)
        }
    }

    private func clampX(_ x: CGFloat) -> CGFloat {
        let margin: CGFloat = min(46, width * 0.06)
        return max(margin, min(width - margin, x))
    }

    // MARK: - Fun Menu Actions!

    func triggerThrowSnowball(surfaceY: (CGFloat) -> CGFloat) {
        guard dogs.count >= 2 else { return }
        // Toss a bouncy snowball across the winter playground!
        let fromLeft = Bool.random()
        let startX = fromLeft ? width * 0.14 : width * 0.86
        let startU = startX / max(width, 1)
        snowball.active = true
        snowball.carriedByIndex = nil
        snowball.x = startX
        snowball.y = surfaceY(startU) + 26
        snowball.vx = fromLeft ? CGFloat.random(in: 145...210) : -CGFloat.random(in: 145...210)
        snowball.vy = CGFloat.random(in: 55...85)

        for i in dogs.indices {
            dogs[i].carryingBall = false
            dogs[i].activity = .fetchChase
            dogs[i].stateElapsed = 0
            dogs[i].stateTimer = 9.0
        }
    }

    func triggerZoomies() {
        guard dogs.count >= 2 else { return }
        snowball.active = false
        let goingRight = dogs[0].x < width * 0.5
        let dest = goingRight ? width * 0.84 : width * 0.14
        for i in dogs.indices {
            dogs[i].carryingBall = false
            dogs[i].activity = .zoomies
            dogs[i].stateElapsed = 0
            dogs[i].stateTimer = CGFloat.random(in: 4.5...6.5)
            dogs[i].targetX = clampX(dest + (i == 1 ? (goingRight ? -48 : 48) : 0))
        }
    }

    func triggerSnowDive() {
        for i in dogs.indices {
            dogs[i].carryingBall = false
            dogs[i].activity = .snowDiveLeap
            dogs[i].stateElapsed = 0
            dogs[i].stateTimer = 0.85
            dogs[i].jumpY = 0
            dogs[i].jumpVy = 108 + CGFloat(i) * 14
            dogs[i].vx = dogs[i].facing * 42
        }
    }

    func triggerHuskyHowl() {
        guard !dogs.isEmpty else { return }
        dogs[0].carryingBall = false
        dogs[0].activity = .howl
        dogs[0].stateElapsed = 0
        dogs[0].stateTimer = 4.2
        dogs[0].vx = 0
        dogs[0].noteCooldown = 0.1
        if dogs.count > 1 {
            dogs[1].activity = .sitWatch
            dogs[1].stateElapsed = 0
            dogs[1].stateTimer = 4.0
            dogs[1].facing = dogs[0].x >= dogs[1].x ? 1 : -1
            dogs[1].vx = 0
        }
    }

    func triggerCozyNap() {
        for i in dogs.indices {
            dogs[i].carryingBall = false
            dogs[i].activity = .cozyNap
            dogs[i].stateElapsed = 0
            dogs[i].stateTimer = 10.0
            dogs[i].vx = 0
        }
    }

    // MARK: - Simulation Step

    func step(dt rawDt: CGFloat, surfaceY: (CGFloat) -> CGFloat) {
        guard enabled else { return }
        let dt = min(max(rawDt, 1.0 / 120.0), 1.0 / 20.0)

        // Step rolling snowball physics
        stepSnowball(dt: dt, surfaceY: surfaceY)

        // Occasional spontaneous coordinated play between both dogs!
        groupEventCooldown -= dt
        if groupEventCooldown <= 0 && !snowball.active {
            groupEventCooldown = CGFloat.random(in: 12.0...22.0)
            let bothIdle = dogs.allSatisfy { $0.activity == .trot || $0.activity == .sitWatch || $0.activity == .sniffSnowman }
            if bothIdle {
                let roll = Int.random(in: 0..<4)
                if roll == 0 {
                    triggerThrowSnowball(surfaceY: surfaceY)
                } else if roll == 1 {
                    triggerZoomies()
                } else if roll == 2 {
                    // Play-bow invite + chase!
                    dogs[0].activity = .playBow
                    dogs[0].stateElapsed = 0
                    dogs[0].stateTimer = 2.0
                    dogs[0].facing = dogs[1].x >= dogs[0].x ? 1 : -1
                    dogs[1].activity = .trot
                    dogs[1].targetX = clampX(dogs[0].x + (dogs[1].x >= dogs[0].x ? 44 : -44))
                    dogs[1].stateTimer = 2.5
                } else {
                    triggerHuskyHowl()
                }
            }
        }

        // Step each dog
        for i in dogs.indices {
            stepDog(index: i, dt: dt, surfaceY: surfaceY)
        }

        // Step snow puffs
        for i in puffs.indices.reversed() {
            puffs[i].age += dt
            puffs[i].x += puffs[i].vx * dt
            puffs[i].y += puffs[i].vy * dt
            puffs[i].vy -= 145.0 * dt
            puffs[i].vx *= pow(0.35, dt)
            if puffs[i].age >= puffs[i].maxAge {
                puffs.remove(at: i)
            }
        }

        // Step frosty breath wisps
        for i in breaths.indices.reversed() {
            breaths[i].age += dt
            breaths[i].x += breaths[i].vx * dt
            breaths[i].y += breaths[i].vy * dt
            breaths[i].radius += 3.2 * dt
            if breaths[i].age >= breaths[i].maxAge {
                breaths.remove(at: i)
            }
        }

        // Step paw prints (slowly fill back in with snow)
        for i in pawPrints.indices.reversed() {
            pawPrints[i].age += dt
            if pawPrints[i].age >= pawPrints[i].maxAge {
                pawPrints.remove(at: i)
            }
        }

        // Step floating howl/sleep notes
        for i in notes.indices.reversed() {
            notes[i].age += dt
            notes[i].x += notes[i].vx * dt
            notes[i].y += notes[i].vy * dt
            if notes[i].age >= notes[i].maxAge {
                notes.remove(at: i)
            }
        }
    }

    private func stepSnowball(dt: CGFloat, surfaceY: (CGFloat) -> CGFloat) {
        guard snowball.active else { return }
        if let carrierIdx = snowball.carriedByIndex, carrierIdx < dogs.count {
            let d = dogs[carrierIdx]
            let u = d.x / max(width, 1)
            snowball.x = d.x + d.facing * 15.0
            snowball.y = surfaceY(u) + d.jumpY + 11.0
            return
        }

        snowball.x += snowball.vx * dt
        snowball.y += snowball.vy * dt
        snowball.vy -= 260.0 * dt

        if snowball.x < 24 { snowball.x = 24; snowball.vx = abs(snowball.vx) * 0.65 }
        if snowball.x > width - 24 { snowball.x = width - 24; snowball.vx = -abs(snowball.vx) * 0.65 }

        let u = snowball.x / max(width, 1)
        let floorY = surfaceY(u) + 1.5
        if snowball.y <= floorY {
            snowball.y = floorY
            if abs(snowball.vy) > 26 {
                snowball.vy = -snowball.vy * 0.45
                snowball.vx *= 0.80
                spawnSnowBurst(x: snowball.x, y: floorY, count: 5, speed: 35)
            } else {
                snowball.vy = 0
                snowball.vx *= pow(0.22, dt)
            }
        }
    }

    private func stepDog(index i: Int, dt: CGFloat, surfaceY: (CGFloat) -> CGFloat) {
        var d = dogs[i]
        let other = dogs[(i + 1) % max(dogs.count, 1)]
        d.stateElapsed += dt
        d.stateTimer -= dt
        d.pawCooldown -= dt
        d.breathCooldown -= dt
        d.digPuffCooldown -= dt
        d.noteCooldown -= dt
        if d.snowOnNose > 0 {
            d.snowOnNose = max(0, d.snowOnNose - dt * 0.06)
        }

        let u = d.x / max(width, 1)
        let groundY = surfaceY(u)

        // Tail wag speed matches excitement!
        let wagRate: CGFloat
        switch d.activity {
        case .zoomies, .playBow, .fetchChase, .snowDiveBuried: wagRate = 16.0
        case .trot, .fetchReturn, .digSnow, .catchFlake: wagRate = 10.5
        case .sniffSnowman, .sitWatch, .howl: wagRate = 5.0
        case .shakeOff: wagRate = 24.0
        case .snowDiveLeap: wagRate = 12.0
        case .cozyNap: wagRate = 1.6
        }
        d.tailPhase += wagRate * dt

        // Occasional frosty winter breath cloud in the cold air!
        if d.breathCooldown <= 0 {
            let interval: CGFloat = (d.activity == .zoomies || d.activity == .fetchChase) ? 0.65 : 2.6
            d.breathCooldown = CGFloat.random(in: interval...(interval * 1.6))
            let snoutX = d.x + d.facing * (d.activity == .howl ? 7 : 15)
            let snoutY = groundY + d.jumpY + (d.activity == .howl ? 23 : (d.activity == .cozyNap ? 7 : 15))
            if d.activity != .snowDiveBuried && breaths.count < 20 {
                breaths.append(BreathWisp(
                    x: snoutX,
                    y: snoutY,
                    vx: d.facing * CGFloat.random(in: 6...14),
                    vy: CGFloat.random(in: 8...15),
                    radius: 1.8,
                    age: 0,
                    maxAge: CGFloat.random(in: 0.75...1.25)
                ))
            }
        }

        // Activity-specific motion & behavior
        switch d.activity {
        case .trot:
            let dx = d.targetX - d.x
            if abs(dx) < 10 {
                pickNextActivity(for: &d, other: other, surfaceY: surfaceY)
            } else {
                d.facing = dx >= 0 ? 1 : -1
                let speed: CGFloat = d.breed == .husky ? 54 : 48
                d.vx = d.facing * speed
                d.x = clampX(d.x + d.vx * dt)
                d.gaitPhase += dt * 9.5
                if d.pawCooldown <= 0 {
                    d.pawCooldown = 0.24
                    leavePawPrint(atX: d.x)
                    spawnSnowBurst(x: d.x - d.facing * 7, y: groundY + 1, count: 2, speed: 24)
                }
            }

        case .zoomies:
            let dx = d.targetX - d.x
            if abs(dx) < 18 {
                // Reverse direction for another joyful lap of snow zoomies!
                d.targetX = d.x > width * 0.5
                    ? clampX(CGFloat.random(in: width * 0.08...width * 0.30))
                    : clampX(CGFloat.random(in: width * 0.68...width * 0.92))
                spawnSnowBurst(x: d.x, y: groundY + 2, count: 7, speed: 46)
            }
            d.facing = (d.targetX >= d.x) ? 1 : -1
            let speed: CGFloat = d.breed == .husky ? 128 : 114
            d.vx = d.facing * speed
            d.x = clampX(d.x + d.vx * dt)
            d.gaitPhase += dt * 17.5
            // Bounding gallop hop
            d.jumpY = max(0, sin(d.gaitPhase) * 6.5)
            if d.pawCooldown <= 0 {
                d.pawCooldown = 0.11
                leavePawPrint(atX: d.x)
                spawnSnowBurst(x: d.x - d.facing * 9, y: groundY + 1, count: 3, speed: 42)
            }
            if d.stateTimer <= 0 {
                d.jumpY = 0
                d.activity = .shakeOff
                d.stateElapsed = 0
                d.stateTimer = 1.25
            }

        case .playBow:
            d.vx = 0
            d.jumpY = 0
            if d.stateTimer <= 0 {
                // Spring out of play bow into a happy trot or zoomies!
                d.activity = Bool.random() ? .zoomies : .trot
                d.stateElapsed = 0
                d.stateTimer = CGFloat.random(in: 3.0...4.8)
                d.targetX = clampX(other.x + (other.x > width * 0.5 ? -90 : 90))
            }

        case .snowDiveLeap:
            // Classic Husky / Golden high fox-pounce arc into the snow!
            d.x = clampX(d.x + d.vx * dt)
            d.jumpY += d.jumpVy * dt
            d.jumpVy -= 310.0 * dt
            if d.jumpY <= 0 && d.jumpVy < 0 {
                d.jumpY = 0
                d.jumpVy = 0
                d.vx = 0
                d.activity = .snowDiveBuried
                d.stateElapsed = 0
                d.stateTimer = CGFloat.random(in: 1.5...2.3)
                d.snowOnNose = 1.0
                // Big powdery explosion when nose dives into the snowbank!!
                spawnSnowBurst(x: d.x + d.facing * 6, y: groundY + 3, count: 14, speed: 68)
            }

        case .snowDiveBuried:
            d.vx = 0
            d.jumpY = 0
            // Wiggle kicking puffs while butt sticks up out of the snow!
            if d.digPuffCooldown <= 0 {
                d.digPuffCooldown = 0.22
                spawnSnowBurst(x: d.x + d.facing * 5, y: groundY + 2, count: 2, speed: 28)
            }
            if d.stateTimer <= 0 {
                // Pop back up triumphantly with snow on nose, then shake off!
                d.jumpY = 7.0
                d.jumpVy = 55.0
                spawnSnowBurst(x: d.x, y: groundY + 4, count: 8, speed: 44)
                d.activity = .shakeOff
                d.stateElapsed = 0
                d.stateTimer = 1.35
            }

        case .digSnow:
            d.vx = 0
            d.jumpY = 0
            d.gaitPhase += dt * 20.0
            if d.digPuffCooldown <= 0 {
                d.digPuffCooldown = 0.12
                // Fling snow arcs backward behind the digging dog!
                if puffs.count < 70 {
                    puffs.append(SnowPuff(
                        x: d.x + d.facing * 4,
                        y: groundY + 2,
                        vx: -d.facing * CGFloat.random(in: 35...72),
                        vy: CGFloat.random(in: 42...78),
                        radius: CGFloat.random(in: 1.6...3.0),
                        age: 0,
                        maxAge: CGFloat.random(in: 0.45...0.75)
                    ))
                }
            }
            if d.stateTimer <= 0 {
                d.snowOnNose = 0.85
                d.activity = .shakeOff
                d.stateElapsed = 0
                d.stateTimer = 1.15
            }

        case .shakeOff:
            d.vx = 0
            if d.jumpY > 0 || d.jumpVy != 0 {
                d.jumpY += d.jumpVy * dt
                d.jumpVy -= 280.0 * dt
                if d.jumpY < 0 { d.jumpY = 0; d.jumpVy = 0 }
            }
            if d.digPuffCooldown <= 0 {
                d.digPuffCooldown = 0.08
                let angle = CGFloat.random(in: 0.2...(.pi - 0.2))
                let spd = CGFloat.random(in: 35...62)
                if puffs.count < 70 {
                    puffs.append(SnowPuff(
                        x: d.x + CGFloat.random(in: -8...8),
                        y: groundY + CGFloat.random(in: 8...18),
                        vx: cos(angle) * spd,
                        vy: sin(angle) * spd * 0.85,
                        radius: CGFloat.random(in: 1.2...2.2),
                        age: 0,
                        maxAge: CGFloat.random(in: 0.35...0.58)
                    ))
                }
            }
            if d.stateTimer <= 0 {
                d.snowOnNose = 0.15
                pickNextActivity(for: &d, other: other, surfaceY: surfaceY)
            }

        case .catchFlake:
            if d.stateElapsed < 0.05 && d.jumpY == 0 {
                d.jumpVy = 92
            }
            d.jumpY += d.jumpVy * dt
            d.jumpVy -= 270.0 * dt
            if d.jumpY <= 0 {
                d.jumpY = 0
                d.jumpVy = 0
                spawnSnowBurst(x: d.x, y: groundY + 1, count: 5, speed: 30)
                if d.stateTimer <= 0 {
                    pickNextActivity(for: &d, other: other, surfaceY: surfaceY)
                } else if d.stateElapsed > 0.75 {
                    d.jumpVy = 80
                    d.stateElapsed = 0.06
                }
            }

        case .howl:
            d.vx = 0
            d.jumpY = 0
            if d.noteCooldown <= 0 {
                d.noteCooldown = 0.95
                if notes.count < 12 {
                    notes.append(FloatingNote(
                        x: d.x + d.facing * 9,
                        y: groundY + 26,
                        vx: d.facing * CGFloat.random(in: 6...14),
                        vy: CGFloat.random(in: 14...22),
                        symbol: Bool.random() ? "♪" : "♫",
                        age: 0,
                        maxAge: 1.4
                    ))
                }
            }
            if d.stateTimer <= 0 {
                pickNextActivity(for: &d, other: other, surfaceY: surfaceY)
            }

        case .sitWatch, .sniffSnowman:
            d.vx = 0
            d.jumpY = 0
            if d.stateTimer <= 0 {
                pickNextActivity(for: &d, other: other, surfaceY: surfaceY)
            }

        case .fetchChase:
            guard snowball.active else {
                pickNextActivity(for: &d, other: other, surfaceY: surfaceY)
                break
            }
            if snowball.carriedByIndex != nil && snowball.carriedByIndex != i {
                // Other dog got the snowball! Playfully chase alongside them!
                let dx = other.x - d.x
                d.facing = dx >= 0 ? 1 : -1
                if abs(dx) > 34 {
                    d.x = clampX(d.x + d.facing * 92 * dt)
                    d.gaitPhase += dt * 15.0
                    d.jumpY = max(0, sin(d.gaitPhase) * 4.5)
                } else {
                    d.jumpY = 0
                }
                if d.stateTimer <= 0 { pickNextActivity(for: &d, other: other, surfaceY: surfaceY) }
            } else {
                let dx = snowball.x - d.x
                d.facing = dx >= 0 ? 1 : -1
                let speed: CGFloat = d.breed == .golden ? 124 : 118
                d.x = clampX(d.x + d.facing * speed * dt)
                d.gaitPhase += dt * 17.0
                d.jumpY = max(0, sin(d.gaitPhase) * 5.5)
                if d.pawCooldown <= 0 {
                    d.pawCooldown = 0.12
                    spawnSnowBurst(x: d.x - d.facing * 8, y: groundY + 1, count: 3, speed: 36)
                }
                if abs(snowball.x - d.x) < 16 && snowball.y - groundY < 24 {
                    snowball.carriedByIndex = i
                    d.carryingBall = true
                    d.activity = .fetchReturn
                    d.targetX = clampX(width * 0.45)
                    d.stateElapsed = 0
                    d.stateTimer = 4.0
                    d.jumpY = 0
                    spawnSnowBurst(x: d.x, y: groundY + 2, count: 6, speed: 35)
                }
            }

        case .fetchReturn:
            let dx = d.targetX - d.x
            if abs(dx) < 16 || d.stateTimer <= 0 {
                // Drop snowball happily!
                d.carryingBall = false
                snowball.active = false
                snowball.carriedByIndex = nil
                spawnSnowBurst(x: d.x + d.facing * 10, y: groundY + 2, count: 6, speed: 32)
                d.activity = .playBow
                d.stateElapsed = 0
                d.stateTimer = 1.8
            } else {
                d.facing = dx >= 0 ? 1 : -1
                d.x = clampX(d.x + d.facing * 68 * dt)
                d.gaitPhase += dt * 12.0
                d.jumpY = 0
            }

        case .cozyNap:
            d.vx = 0
            d.jumpY = 0
            if d.noteCooldown <= 0 {
                d.noteCooldown = 1.6
                if notes.count < 12 {
                    notes.append(FloatingNote(
                        x: d.x + d.facing * 6,
                        y: groundY + 14,
                        vx: CGFloat.random(in: 3...8),
                        vy: CGFloat.random(in: 10...15),
                        symbol: "z",
                        age: 0,
                        maxAge: 1.8
                    ))
                }
            }
            if d.stateTimer <= 0 {
                // Stretch & wake up!
                d.activity = .playBow
                d.stateElapsed = 0
                d.stateTimer = 1.4
            }
        }

        dogs[i] = d
    }

    private func pickNextActivity(for d: inout WinterDog, other: WinterDog, surfaceY: (CGFloat) -> CGFloat) {
        d.stateElapsed = 0
        d.jumpY = 0
        d.jumpVy = 0
        d.vx = 0

        let r = Int.random(in: 0..<100)
        if r < 30 {
            // Happy trot to a fresh spot along the snowbank
            d.activity = .trot
            d.targetX = clampX(CGFloat.random(in: width * 0.08...width * 0.90))
            d.stateTimer = CGFloat.random(in: 3.5...6.5)
        } else if r < 44 {
            // Snow-dive fox pounce!! (Husky loves this extra!)
            d.activity = .snowDiveLeap
            d.jumpVy = CGFloat.random(in: 102...122)
            d.vx = d.facing * CGFloat.random(in: 34...52)
            d.stateTimer = 1.0
        } else if r < 56 {
            // Enthusiastic snow digging!
            d.activity = .digSnow
            d.stateTimer = CGFloat.random(in: 2.0...3.4)
        } else if r < 66 {
            // Leap to catch falling snowflakes!
            d.activity = .catchFlake
            d.jumpVy = 92
            d.stateTimer = CGFloat.random(in: 1.2...1.9)
        } else if r < 76 {
            // Play bow facing the other dog!
            d.activity = .playBow
            d.facing = other.x >= d.x ? 1 : -1
            d.stateTimer = CGFloat.random(in: 1.5...2.4)
        } else if r < 84 {
            // Go sniff the Snowman (~34%)!
            let snowmanX = width * 0.34
            if abs(d.x - snowmanX) > 36 {
                d.activity = .trot
                d.targetX = clampX(snowmanX + (d.x < snowmanX ? -24 : 28))
                d.stateTimer = 5.0
            } else {
                d.activity = .sniffSnowman
                d.facing = snowmanX >= d.x ? 1 : -1
                d.stateTimer = CGFloat.random(in: 2.2...3.5)
            }
        } else if r < 91 {
            // Husky classic howl (Golden sits and watches!)
            if d.breed == .husky {
                d.activity = .howl
                d.stateTimer = CGFloat.random(in: 2.8...4.0)
                d.noteCooldown = 0.15
            } else {
                d.activity = .sitWatch
                d.facing = other.x >= d.x ? 1 : -1
                d.stateTimer = CGFloat.random(in: 2.2...3.8)
            }
        } else {
            // Cozy snow curl nap!
            d.activity = .cozyNap
            d.stateTimer = CGFloat.random(in: 5.5...9.0)
            d.noteCooldown = 0.8
        }
    }

    private func leavePawPrint(atX x: CGFloat) {
        guard pawPrints.count < 28 else { return }
        pawPrints.append(PawPrint(
            xNorm: max(0.02, min(0.98, x / max(width, 1))),
            yOffset: CGFloat.random(in: 1.5...4.5),
            age: 0,
            maxAge: 6.5
        ))
    }

    private func spawnSnowBurst(x: CGFloat, y: CGFloat, count: Int, speed: CGFloat) {
        for _ in 0..<count {
            guard puffs.count < 80 else { break }
            let angle = CGFloat.random(in: 0.25...(.pi - 0.25))
            let spd = CGFloat.random(in: (speed * 0.45)...speed)
            puffs.append(SnowPuff(
                x: x + CGFloat.random(in: -5...5),
                y: y + CGFloat.random(in: 0...3),
                vx: cos(angle) * spd,
                vy: sin(angle) * spd + 14,
                radius: CGFloat.random(in: 1.4...3.2),
                age: 0,
                maxAge: CGFloat.random(in: 0.35...0.68)
            ))
        }
    }
}
