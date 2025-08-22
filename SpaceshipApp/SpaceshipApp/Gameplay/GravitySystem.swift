//
//  GravitySystem.swift
//  spaceGame
//
//  Created by Игорь Ходжгоров on 21.11.2022.
//

import SpriteKit

protocol GravitySystemDelegate: AnyObject {
    func levelPassed()
}

protocol GravitySystemProtocol: SKNode {
    var rocket: RocketObjectModel { get }
    var planets: [PlanetObjectModel] { get }
    var hitObjects: [HitObjectModel] { get }
    var blackHoleObjects: [BlackHoleObjectModel] { get }
    var destination: PlanetObjectModel? { get }
    var bonusObjects: [BonusObjectModel] { get }
    var rocketVector: CGVector { get }
    
    func addPlanet(planet: PlanetObjectModel)
    func addRocket(at point: CGPoint, with scale: CGFloat)
    func startRocket(vector: CGVector)
    func rotateRocket(vector: CGVector)
    func checkPositionRocket(centralPoint: CGPoint, widthView: Double) -> Bool
    func update(userHasSetVector: Bool)
    func addHitObject(object: HitObjectModel)
    func animateHitObject()
    func addBlackHoleObject(object: BlackHoleObjectModel)
    func addBonusObject(object: BonusObjectModel)
    func dissapearBonusObject(at touchedObject: SKNode)
    func teleportRocket(from touchedBlackHoleNode: SKNode, with lastVelocity: CGVector)
    func stopDrawingTrailSegment()
    func winCheck() -> Bool
    func winAnimation()
    func createGamingArea(sceneSize: CGSize)
    func addStartPlanet(size: CGSize, imageNamed: String) 
}

final class GravitySystem: SKNode, GravitySystemProtocol {
    weak var gravitySystemDelegate: GravitySystemDelegate?
    var rocket: RocketObjectModel
    var planets = [PlanetObjectModel]()
    var hitObjects = [HitObjectModel]()
    var blackHoleObjects = [BlackHoleObjectModel]()
    var destination: PlanetObjectModel?
    var bonusObjects = [BonusObjectModel]()
    var rocketVector: CGVector {
        rocket.physicsBody.velocity
    }

    private enum Constants {
        static let lineTrailFadeDuration: Double = 1.5
        static let lineWidth: Double = 5.0
        static let teleportDuration: TimeInterval = 2.4
        static let teleportMovingDuration: TimeInterval = 1
        static let winAnimationDuration: TimeInterval = 1.2
        static let rocketToPlanetRatio: CGFloat = 0.6
        static let dissapearingDuration: TimeInterval = 0.5
        static let startPlanetDiameter = 1.2
        static let startPlanetToRocketRatio = 0.4
        static let starSprayImageName = "stars-animation"
        static let starSprayAppearanceDuration: CGFloat = 0.1
        static let starSprayMovementDuration: CGFloat = 0.2
        static let starSprayScaleFactor: CGFloat = 1.4
    }
    private var scaleFactor: CGFloat {
        guard let destination = destination else { return 1.0 }
        return (Constants.rocketToPlanetRatio * destination.size.height) / rocket.size.height * rocket.node.yScale
    }
    private var destinationZeroVector: CGVector {
        guard let destination = destination else { return .zero }
        return CGVector(
            from: CGPoint(x: destination.position.x - 1, y: destination.position.y), to: destination.position
        )
    }
    
    init(rocket: RocketObjectModel = RocketObjectModel(), planets: [PlanetObjectModel] = []) {
        self.rocket = rocket
        self.planets = planets
        super.init()
    }
    
    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func addBlackHoleObject(object: BlackHoleObjectModel) {
        blackHoleObjects.append(object)
        addChild(object.node)
    }
    
    func addBonusObject(object: BonusObjectModel) {
        bonusObjects.append(object)
        addChild(object.node)
    }
    
    func dissapearBonusObject(at touchedObject: SKNode) {
        guard let star = bonusObjects.first(where: { $0.node == touchedObject }) else { return }
        let starSprayNode = SKSpriteNode(imageNamed: Constants.starSprayImageName)
        starSprayNode.position = CGPoint(
            x: star.node.position.x, y: star.node.position.y + star.size.height * 0.4
        )
        starSprayNode.size = CGSize(
            width: star.size.width * Constants.starSprayScaleFactor,
            height: star.size.height * Constants.starSprayScaleFactor
        )
        starSprayNode.zPosition = 3
        starSprayNode.alpha = .zero
        addChild(starSprayNode)
    
        let appearingAct = SKAction.sequence([
            SKAction.fadeAlpha(to: 1.0, duration: Constants.starSprayAppearanceDuration),
            SKAction.scale(
                to: Constants.starSprayScaleFactor, duration: Constants.starSprayMovementDuration
            )
        ])
        let dissapearingAct = SKAction.fadeOut(withDuration: Constants.dissapearingDuration)
        
        starSprayNode.run(appearingAct) {
            starSprayNode.run(dissapearingAct)
            star.node.run(dissapearingAct)
        }
    }
    
    func teleportRocket(from touchedBlackHoleNode: SKNode, with lastVelocity: CGVector) {
        let blackHoles = blackHoleObjects.filter { $0.node != touchedBlackHoleNode }
        guard
            let indexDepartureBlackHole = blackHoleObjects.firstIndex(where: { $0.node == touchedBlackHoleNode }),
            let departureBlackHole = blackHoleObjects.first(where: { $0.node == touchedBlackHoleNode }),
            let randomDestinationBlackHole = blackHoles.randomElement()
        else {
            return
        }
        var destinationBlackHole: BlackHoleObjectModel
        if indexDepartureBlackHole.isMultiple(of: 2) {
            destinationBlackHole = blackHoleObjects.getObject(at: indexDepartureBlackHole + 1) ?? randomDestinationBlackHole
        } else {
            destinationBlackHole = blackHoleObjects.getObject(at: indexDepartureBlackHole - 1) ?? randomDestinationBlackHole
        }
        let newVelocity = destinationBlackHole.isRandomTeleportAppearing ? lastVelocity.rotateToRandomAngle() : lastVelocity
        rocket.node.physicsBody?.isDynamic = false
        
        let moveToCenter = SKAction.move(to: departureBlackHole.position, duration: Constants.teleportMovingDuration)
        let rotate = SKAction.rotate(toAngle: .pi * CGFloat.random(in: 2...4), duration: Constants.teleportDuration)
        let teleport = SKAction.move(to: destinationBlackHole.position, duration: .zero)
        let dissapearing = SKAction.fadeOut(withDuration: Constants.teleportMovingDuration)
        let appearing = SKAction.fadeIn(withDuration: Constants.teleportMovingDuration)
        let wait = SKAction.wait(forDuration: Constants.teleportDuration - Constants.teleportMovingDuration * 2)
        
        rocket.node.run(SKAction.sequence([
            dissapearing, wait, appearing
        ]))
        rocket.node.run(SKAction.sequence([
            moveToCenter, teleport
        ]))
        rocket.node.run(rotate) {
            self.rocket.node.physicsBody?.isDynamic = true
            self.rocket.node.physicsBody?.velocity = newVelocity
        }
    }
    
    func stopDrawingTrailSegment() {
        rocket.lastPosition = nil
    }

    func addHitObject(object: HitObjectModel) {
        hitObjects.append(object)
        addChild(object.node)
    }
    
    func animateHitObject() {
        guard let object = hitObjects.last else {
            return
        }
        let pathAction = SKAction.follow(object.path, asOffset: false, orientToPath: true, speed: object.speed)
        let repeatPathAction = SKAction.repeatForever(pathAction)
        object.node.run(repeatPathAction)
    }
    
    func addPlanet(planet: PlanetObjectModel) {
        planets.append(planet)
        addChild(planet.node)
        
        if planet.destinationSubObject != nil {
            destination = planet
        }
    }
    
    func createGamingArea(sceneSize: CGSize) {
        guard let destination else { return }
        let padding = sceneSize.height * 0.25
        let maxY = destination.position.y + padding
        let minY = -padding
        let maxX = sceneSize.width * 2
        let minX = -sceneSize.width

        let gamingAreaShape = SKShapeNode()
        let rect = CGRect(
            x: minX,
            y: minY,
            width: maxX - minX,
            height: maxY - minY + padding
        )
        let body = SKPhysicsBody(edgeLoopFrom: rect)
        body.categoryBitMask = PhysicsBodyBitmask.planetCategory.rawValue
        body.collisionBitMask = PhysicsBodyBitmask.spaceshipCategory.rawValue
        body.contactTestBitMask = PhysicsBodyBitmask.spaceshipCategory.rawValue
        gamingAreaShape.physicsBody = body
        addChild(gamingAreaShape)
        
        let gradient = CAGradientLayer()
        let heightPadding = (sceneSize.height - padding) * 2
        let widthPadding = sceneSize.width * 1
        gradient.frame = CGRect(x: minX, y: minY, width: maxX - minX + widthPadding, height: maxY - minY + heightPadding)
        gradient.colors = [UIColor.black.cgColor, UIColor.clear.cgColor, UIColor.clear.cgColor, UIColor.black.cgColor]
        gradient.locations = [0, 0.35, 0.65, 1]
        gradient.startPoint = CGPoint(x: 0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1, y: 0.5)
        
        UIGraphicsBeginImageContext(gradient.bounds.size)
        defer { UIGraphicsEndImageContext() }
        guard let context = UIGraphicsGetCurrentContext() else { return }
        gradient.render(in: context)
        guard let image = UIGraphicsGetImageFromCurrentImageContext() else { return }
        let gradientNode = SKSpriteNode(texture: SKTexture(image: image))
        gradientNode.position = CGPoint(x: sceneSize.width / 2, y: sceneSize.height)
        addChild(gradientNode)
    }
    
    func addRocket(at point: CGPoint, with scale: CGFloat) {
        rocket.node.position = point
        rocket.node.setScale(scale)
        addChild(rocket.node)
    }
    
    func startRocket(vector: CGVector) {
        rocket.node.physicsBody?.velocity = CGVector(dx: vector.dx, dy: vector.dy)
    }
    
    func rotateRocket(vector: CGVector) {
        rocket.node.zRotation = -atan2(vector.dx, vector.dy)
    }
    
    func checkPositionRocket(centralPoint: CGPoint, widthView: Double) -> Bool {
        rocket.position.y >= centralPoint.y ||
            rocket.position.x < .zero ||
            rocket.position.x > widthView ||
            rocket.position.y < .zero
    }
        
    func update(userHasSetVector: Bool) {
        guard userHasSetVector else { return }
        addTrailSegment()
        planets.forEach { planet in
            rocket.applyGravitationalAttraction(to: planet)
        }
    }
    
    func winCheck() -> Bool {
        /// Distance check
        guard
            let destination,
            let safeRadius = destination.destinationSubObject?.destinationSafeRadius,
            CGVector(from: rocket.position, to: destination.position).length() < safeRadius
        else {
            return false
        }
        /// Accuracy check (destinationAccuracyRadius <=> planet's radius)
        /// 1. Straight by vector(p,q)[rocket's vector] and point(x1,y1)[rocket's position] = (x-x1)/p = (y-y1)/q
        /// 2. Distance between straight (ax+by+c=0)[line above] and point (x0,y0)[destination's position] = | a*x0 + b*y0 + C | / sqrt(a^2+b^2)
        /// - In our our case, the distance takes the following form -
        /// d = | q * x0 - p * y0 - x1 * q + y1 * p | / sqrt(p^2 + q^2)
        guard let rocketVector = rocket.node.physicsBody?.velocity else { return false }
        let x1 = rocket.position.x; let y1 = rocket.position.y
        let p = rocketVector.dx; let q = rocketVector.dy
        let x0 = destination.position.x; let y0 = destination.position.y
        
        let distance = abs(q * x0 - p * y0 - x1 * q + y1 * p) / rocketVector.length()
        let destinationAccuracyRadius = destination.size.width / 2
        guard distance < destinationAccuracyRadius else {
            return false
        }
        /// Angle check
        let angle = rocketVector.angleBetweenVectors(secondVector: destinationZeroVector)
        guard let object = destination.destinationSubObject,
              object.quarterPosition.range().contains(CGFloat(angle))
        else { return false }
        return true
    }
    
    func winAnimation() {
        rocket.node.physicsBody?.isDynamic = false
        guard let destination else { return }
        let move = SKAction.move(to: destination.position, duration: Constants.winAnimationDuration)
        let rotate = SKAction.rotate(toAngle: .pi * 2, duration: Constants.winAnimationDuration)
        let scale = SKAction.scale(by: scaleFactor, duration: Constants.winAnimationDuration)
        rocket.node.run(move)
        rocket.node.run(scale)
        rocket.node.run(rotate) {
            self.gravitySystemDelegate?.levelPassed()
        }
    }
    
    func addStartPlanet(size: CGSize, imageNamed: String) {
        let planetNode = SKSpriteNode(imageNamed: imageNamed)
        planetNode.size = size
        planetNode.position = CGPoint(
            x: rocket.position.x,
            y: rocket.position.y * rocket.node.yScale - size.height * Constants.startPlanetToRocketRatio
        )
        addChild(planetNode)
    }
    
    private func addTrailSegment() {
        if let lastPosition = rocket.lastPosition {
            let path = CGMutablePath()
            path.move(to: lastPosition)
            path.addLine(to: rocket.position)

            let lineSeg = SKShapeNode(path: path)
            lineSeg.lineCap = .butt
            lineSeg.lineWidth = Constants.lineWidth
            lineSeg.strokeColor = .white
            lineSeg.fillColor = .white
            addChild(lineSeg)

            lineSeg.run(SKAction.sequence([
                SKAction.fadeOut(withDuration: Constants.lineTrailFadeDuration),
                SKAction.removeFromParent()
            ]))
        }
        rocket.lastPosition = rocket.position
    }
}
