import SpriteKit

// swiftlint: disable file_length
protocol GameSceneDelegate: AnyObject {
    func gameSceneDidFinish(_ gameScene: GameScene, withResult win: Bool, withStars count: Int)
}

final class GameScene: SKScene {
    weak var sceneDelegate: GameSceneDelegate?
    private let gravitySystem: GravitySystemProtocol
    private var background: SKSpriteNode
    private var gasArrowNode = SKSpriteNode()
    private var gasScaleNode = SKSpriteNode()
    private var gasIconNode = SKSpriteNode()
    private lazy var numberOfHint = 0
    private lazy var hintNode: SKSpriteNode = {
        let node = SKSpriteNode(texture: Constants.cloudHintTexture)
        node.size = Constants.cloudSize
        node.run(SKAction.fadeOut(withDuration: .zero))
        return node
    }()
    private lazy var textInCloudHintNode: SKLabelNode = {
        let node = SKLabelNode()
        node.fontName = "Gilroy-Light"
        node.fontSize = 14.widthAdapted
        print(node.fontSize)
        node.fontColor = .black
        node.lineBreakMode = .byWordWrapping
        node.numberOfLines = 4
        node.preferredMaxLayoutWidth = Constants.cloudSize.width - Constants.indentForTextInCloud
        node.horizontalAlignmentMode = .center
        node.verticalAlignmentMode = .bottom
        node.text = L10n.GameScene.Labels.firstHint
        return node
    }()
    private let cameraNode = SKCameraNode()

    private var planetFactory = PlanetObjectFactory()
    private var hitObjectFactory = HitObjectFactory()
    private var blackHoleObjectFactory = BlackHoleObjectFactory()
    private var bonusObjectFactory = BonusObjectFactory()
    
    private var userHasSetAVector = false
    private var userSetStartSpeed = false
    private var isNecessaryToFollowTheRocket = false
    private var isReverseAnimation = false
    private var hasStartAnimation: Bool
    private var isAnimationToPlanetStart: Bool = false
    
    private var starsCount = 0
    private var isContactBegin = false {
        didSet {
            resetTeleportStateTimer?.invalidate()
            resetTeleportStateTimer = Timer.scheduledTimer(withTimeInterval: 2.5, repeats: false) { [weak self] _ in
                self?.isContactBegin = false
            }
        }
    }
    var resetTeleportStateTimer: Timer?
    var isGamePaused: Bool = false {
        didSet {
            isPaused = isGamePaused
        }
    }
    private var bonusContactTimer: Timer?
    private var isBonusContactBegin = false {
        didSet {
            bonusContactTimer?.invalidate()
            bonusContactTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: false) { [weak self] _ in
                self?.isBonusContactBegin = false
            }
        }
    }
    private var launchPower: Double = .zero
    private var timeAtTouchDown = Date.timeIntervalSinceReferenceDate
    private var locationOfTouchDown = CGPoint()
    private var userTapped = false
    private lazy var hintTapGestureRecognizer: UITapGestureRecognizer = {
        let recognizer = UITapGestureRecognizer()
        recognizer.addTarget(self, action: #selector(handleHintTapGestureRecognizer(gesture:)))
        return recognizer
    }()
    private lazy var panGestureRecognizer: UIPanGestureRecognizer = {
        let recognizer = UIPanGestureRecognizer()
        recognizer.maximumNumberOfTouches = Constants.maximumNumberOfTouches
        recognizer.addTarget(self, action: #selector(handlePanGestureRecognizer(gesture:)))
        return recognizer
    }()
    private lazy var tapGestureRecognizer: UITapGestureRecognizer = {
        let recognizer = UITapGestureRecognizer()
        recognizer.addTarget(self, action: #selector(handleTapGestureRecognizer(gesture:)))
        return recognizer
    }()
    private var maxLaunchPower: Double {
        Constants.powerIncreaseStep * Constants.timeForMostPowerfulLaunch
    }
    private var centralPoint: CGPoint {
        CGPoint(x: size.width / 2, y: size.height / 2)
    }
    private var pointForIndicator: CGPoint {
        CGPoint(x: -size.width / 2.2, y: -size.height / 3.5)
    }
    private var lowerYPointIndicator: CGFloat {
        gasScaleNode.position.y -
        gasScaleNode.size.height.heightAdapted / Constants.divider
    }
    private var upperYPointIndicator: CGFloat {
        gasScaleNode.position.y +
        gasScaleNode.size.height.heightAdapted / Constants.divider
    }
    private lazy var planetHintPoint: CGPoint = .zero
    
    private enum Constants {
        static let indentCloudHintByX: CGFloat = 20.widthAdapted
        static let indentCloudHintByY: CGFloat = 110.heightAdapted
        static let indentForTextInCloud: CGFloat = 2.5.widthAdapted
        static let defaultPlanetSize = CGSize(width: 85, height: 85)
        static let defaultHitObjectSize = CGSize(width: 90, height: 90)
        static let defaultBlackHoleSize = CGSize(width: 90, height: 90)
        static let defaultStartPlanetSize = CGSize(width: 230, height: 230)
        static let defaultStarsSize = CGSize(width: 30, height: 30)
        static let powerIncreaseStep: Double = 100.0
        static let timeForMostPowerfulLaunch: TimeInterval = 5
        static let timeForTransition: TimeInterval = 2
        static let hintFadeInDuration: TimeInterval = 0.6
        static let hintScaleToZero: TimeInterval = 0.2
        static let maximumNumberOfTouches: Int = 1
        static let standartScale: Double = 1.0
        static let increaseScale: Double = 1.5
        static let multiplyForHintByX: CGFloat = 6.widthAdapted
        static let multiplyForHintByY: CGFloat = 1.3.heightAdapted
        static let cameraScale: Double = 0.6
        static let arrowSize = CGSize(width: 17.widthAdapted, height: 17.widthAdapted)
        static let indicatorSize = CGSize(width: 8.widthAdapted, height: 263.widthAdapted)
        static let cloudSize = CGSize(width: 177.widthAdapted, height: 140.widthAdapted)
        static let gasIcon: (size: CGSize, padding: CGFloat) = (CGSize(
            width: 25.widthAdapted,
            height: 25.widthAdapted
        ), 6.heightAdapted)
        static let timeForCameraTracking: TimeInterval = 0.05
        static let divider: Double = 2.heightAdapted
        static let zIndicatorPosition: CGFloat = 3
        static let indicatorStateTexture = SKTexture(imageNamed: "state")
        static let indicatorArrowTexture = SKTexture(imageNamed: "arrow")
        static let cloudHintTexture = SKTexture(imageNamed: "cloud")
        static let cloudIndicatorHintTexture = SKTexture(imageNamed: "cloudIndicator")
        static let animationDuration: TimeInterval = 1.0
        static let gasIconString = "gas-icon-"
        static let gasArrowString = "gas-arrow-"
        static let gasScaleString = "gas-scale-"
        static let targetLightWidthDivider: CGFloat = 4.5
        static let targetLightFadeDuration: (in: TimeInterval, out: TimeInterval) = (in: 2, out: 3)
        static let targetLightColor: UIColor = .white
    }

    init(gravitySystem: GravitySystemProtocol, size: CGSize, configuration: LevelValue, withStartAnimation: Bool) {
        background = SKSpriteNode(imageNamed: "background-\(configuration.themeColor.rawValue)")
        background.size = size
        self.gravitySystem = gravitySystem
        hasStartAnimation = withStartAnimation
        super.init(size: size)
        camera = cameraNode
        physicsWorld.contactDelegate = self
        addObjectsAtGravitySystem(with: configuration)
        gravitySystem.createGamingArea(sceneSize: size)
        guard PreferencesStorage.isFirstLaunchGame, let planet = configuration.planets.last else { return }
        planetHintPoint = CGPoint(
            x: size.width * planet.position.x,
            y: size.height * planet.position.y + Constants.indentCloudHintByY
        )
        addHintAtChilds(with: configuration.rocket.position)
        runStartHintAnimation()
    }
        
    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override var isPaused: Bool {
        didSet {
            if !isPaused && isGamePaused {
                isPaused = true
            }
        }
    }
    
    override func didMove(to view: SKView) {
        super.didMove(to: view)
        guard hasStartAnimation else {
            addRecognizer()
            return
        }
        animationToPlanet()
    }
    
    func repeatAnimationToPlanet() {
        guard !userHasSetAVector && !isAnimationToPlanetStart else { return }
        view?.removeGestureRecognizer(panGestureRecognizer)
        animationToPlanet()
    }
    
    override func update(_ currentTime: TimeInterval) {
        super.update(currentTime)
        if gravitySystem.winCheck() {
            gravitySystem.winAnimation()
            winCameraAnimation()
        }
        
        if isContactBegin {
            gravitySystem.stopDrawingTrailSegment()
        }
        gravitySystem.update(userHasSetVector: userHasSetAVector)
        
        if isNecessaryToFollowTheRocket {
            let actionMove = SKAction.move(to: gravitySystem.rocket.position, duration: Constants.timeForCameraTracking)
            runAction(action: actionMove)
        } else if gravitySystem.checkPositionRocket(centralPoint: centralPoint, widthView: size.width) {
            isNecessaryToFollowTheRocket = true
        }

        if userTapped && !gasArrowNode.hasActions() {
            isReverseAnimation.toggle()
            startNodesActions(isReversed: isReverseAnimation)
        }
    }
}

// MARK: - Work with Objects
private extension GameScene {
    func addChilds() {
        background.zPosition = .zero
        background.position = centralPoint
        gasScaleNode.position = pointForIndicator
        gasScaleNode.zPosition = Constants.zIndicatorPosition
        gasArrowNode.position.y = lowerYPointIndicator
        gasArrowNode.position.x = gasScaleNode.position.x + gasScaleNode.size.width
        gasArrowNode.zPosition = .zero
        gasIconNode.zPosition = gasScaleNode.zPosition
        gasIconNode.position.x = gasScaleNode.position.x
        gasIconNode.position.y = upperYPointIndicator + Constants.gasIcon.padding + Constants.gasIcon.size.width / 2
        cameraNode.position = centralPoint
        addChild(background)
        addChild(gravitySystem)
        addChild(cameraNode)
        camera?.addChild(gasScaleNode)
        camera?.addChild(gasArrowNode)
        camera?.addChild(gasIconNode)
        addTargetSegmentLights()
    }
    
    func addObjectsAtGravitySystem(with configuration: LevelValue) {
        addPlanetsToGravitySystem(with: configuration.planets)
        addHitObject(with: configuration.hitObjects ?? [])
        addBlackHoleObject(with: configuration.blackHoles ?? [])
        addRocket(with: configuration.rocket)
        addStartPlanet(with: configuration.startPlanet)
        addBonusObject(with: configuration.stars ?? [])
        addGasIndicator(with: configuration.themeColor)
        addChilds()
    }
    
    func addRocket(with configurationRocket: Rocket) {
        gravitySystem.addRocket(
            at: CGPoint(
                x: size.width * CGFloat(configurationRocket.position.x),
                y: size.height * CGFloat(configurationRocket.position.y)
            ),
            with: size.height / 2 * CGFloat(configurationRocket.scale)
        )
    }
    
    func addStartPlanet(with configurationStartPlanet: StartPlanet) {
        let coef = size.height / 2 * configurationStartPlanet.size
        let planetSize = CGSize(
            width: Constants.defaultStartPlanetSize.width * coef,
            height: Constants.defaultStartPlanetSize.height * coef
        )
        gravitySystem.addStartPlanet(size: planetSize, imageNamed: "start-planet-\(configurationStartPlanet.imageName)")
    }
    
    func addGasIndicator(with configurationThemeColor: ThemeColor) {
        let color = configurationThemeColor.rawValue
        
        let arrowImageName = Constants.gasArrowString + color
        let iconImageName = Constants.gasIconString + color
        let scaleImageName = Constants.gasScaleString + color
        
        let gasArrowTexture = SKTexture(imageNamed: arrowImageName)
        gasArrowNode = SKSpriteNode(texture: gasArrowTexture)
        gasArrowNode.size = Constants.arrowSize
        
        let gasScaleTexture = SKTexture(imageNamed: scaleImageName)
        gasScaleNode = SKSpriteNode(texture: gasScaleTexture)
        gasScaleNode.size = Constants.indicatorSize
        
        let gasIconTexture = SKTexture(imageNamed: iconImageName)
        gasIconNode = SKSpriteNode(texture: gasIconTexture)
        gasIconNode.size = Constants.gasIcon.size
    }
    
    func addPlanetsToGravitySystem(with configurationPlanets: [Planet]) {
        configurationPlanets.forEach { configuration in
            let coef = size.height / 2 * configuration.size
            let transformedConfig = PlanetObjectConfig(
                imageName: configuration.imageName,
                position: CGPoint(x: size.width * configuration.position.x, y: size.height * configuration.position.y),
                mass: CGFloat(configuration.mass),
                size: CGSize(
                    width: coef * Constants.defaultPlanetSize.width,
                    height: coef * Constants.defaultPlanetSize.height
                ),
                destinationSubObject: getTransformedDestinationSubObject(
                    modelDestinationSubObject: configuration.destinationSubObject
                )
            )
            let planet = planetFactory.createObject(using: transformedConfig)
            gravitySystem.addPlanet(planet: planet)
        }
     }
    
    func getTransformedDestinationSubObject(modelDestinationSubObject: ModelDestinationSubObject?) -> DestinationSubObject? {
        guard modelDestinationSubObject != nil else { return nil }
        var quarterPosition: DestinationSubObject.Quarter
        
        switch modelDestinationSubObject?.quarterPosition {
        case 1:
            quarterPosition = .first
        case 2:
            quarterPosition = .second
        case 3:
            quarterPosition = .third
        case 4:
            quarterPosition = .fourth
        default:
            return nil
        }
        
        let transformedDestinationSubObject = DestinationSubObject(
            destinationSafeRadius: CGFloat(modelDestinationSubObject?.destinationSafeRadius ?? .zero),
            quarterPosition: quarterPosition,
            imageName: modelDestinationSubObject?.imageName ?? ""
        )
        return transformedDestinationSubObject
    }
    
    func addBlackHoleObject(with configurationBlackHoles: [BlackHole]) {
        configurationBlackHoles.forEach { configuration in
            let coef = size.height / 2 * configuration.size
            let tranformedConfig = BlackHoleObjectConfig(
                position: CGPoint(x: size.width * configuration.position.x, y: size.height * configuration.position.y),
                size: CGSize(
                    width: coef * Constants.defaultBlackHoleSize.width,
                    height: coef * Constants.defaultBlackHoleSize.height
                ),
                imageName: configuration.imageName,
                isRandomTeleportAppearing: configuration.isRandomTeleportAppearing
            )
            let blackHole = blackHoleObjectFactory.createObject(using: tranformedConfig)
            gravitySystem.addBlackHoleObject(object: blackHole)
        }
    }
    
    func addBonusObject(with configurationStars: [Star]) {
        configurationStars.forEach { configuration in
            let config = BonusObjectConfig(
                position: CGPoint(x: size.width * configuration.position.x, y: size.height * configuration.position.y),
                size: Constants.defaultStarsSize,
                imageName: "stars"
            )
            let star = bonusObjectFactory.createObject(using: config)
            gravitySystem.addBonusObject(object: star)
        }
    }

    func addHitObject(with configurationHitObjects: [HitObject]) {
        configurationHitObjects.forEach { configuration in
            let coef = size.height / 2 * configuration.size
            let transformedConfig = HitObjectConfig(
                size: CGSize(
                    width: coef * Constants.defaultHitObjectSize.width,
                    height: configuration.imageName == "dynamicUFO" ?
                    coef * Constants.defaultHitObjectSize.height * 0.66 : coef * Constants.defaultHitObjectSize.height
                ),
                imageName: configuration.imageName,
                path: getPathHitObject(
                    x: size.width * CGFloat(configuration.path.x),
                    y: size.height * CGFloat(configuration.path.y),
                    width: size.width * CGFloat(configuration.path.width),
                    height: size.height * CGFloat(configuration.path.height)
                ).cgPath,
                speed: CGFloat(configuration.speed)
            )
            let object = hitObjectFactory.createObject(using: transformedConfig)
            gravitySystem.addHitObject(object: object)
            gravitySystem.animateHitObject()
        }
    }
    
    func addHintAtChilds(with rocketPosition: Position) {
        hintNode.position = CGPoint(
            x: size.width * rocketPosition.x + Constants.indentCloudHintByX,
            y: size.height * rocketPosition.y + Constants.indentCloudHintByY
        )
        textInCloudHintNode.position = CGPoint(x: .zero, y: -Constants.indentForTextInCloud)
        addChild(hintNode)
        hintNode.addChild(textInCloudHintNode)
    }
    
    func removeHint() {
        hintNode.removeFromParent()
        textInCloudHintNode.removeFromParent()
    }
    
    func getPathHitObject(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) -> UIBezierPath {
        UIBezierPath(
            ovalIn: CGRect(
                x: x,
                y: y,
                width: width,
                height: height
            )
        )
    }
}

// MARK: - Animations
private extension GameScene {
    func winCameraAnimation() {
        guard let destinationPosition = gravitySystem.destination?.position else { return }
        let move = SKAction.move(to: destinationPosition, duration: Constants.animationDuration)
        let scale = SKAction.scale(by: Constants.cameraScale, duration: Constants.animationDuration)
        cameraNode.removeAllActions()
        cameraNode.run(move)
        cameraNode.run(scale)
    }
    
    func animationToPlanet() {
        guard let destination = gravitySystem.destination, destination.position.y > size.height else {
            addRecognizer()
            return
        }
        isAnimationToPlanetStart = true
        let durationToTopAnimation: TimeInterval = destination.position.y / size.height
        let toTop = SKAction.moveTo(y: destination.position.y - size.height / 5, duration: durationToTopAnimation)
        let toRocket = SKAction.moveTo(y: size.height / 2, duration: Constants.animationDuration / 2)
        let pauseBetweenAnimation = SKAction.wait(forDuration: Constants.animationDuration)
        let addRecognizer = SKAction.run {
            self.addRecognizer()
            self.isAnimationToPlanetStart = false
        }
        let sequence = SKAction.sequence([pauseBetweenAnimation, toTop, pauseBetweenAnimation, toRocket, addRecognizer])
        runAction(action: sequence)
    }
    
    func startNodesActions(isReversed: Bool) {
        let indicatorMoveAction: SKAction
        let cameraScaleAction: SKAction
        /// for correct position when scaling
        guard var correctScalePoint = view?.center else { return }

        if isReversed {
            indicatorMoveAction = SKAction.moveTo(y: lowerYPointIndicator, duration: Constants.timeForMostPowerfulLaunch)
            cameraScaleAction = SKAction.scale(to: Constants.standartScale, duration: Constants.timeForMostPowerfulLaunch)
        } else {
            indicatorMoveAction = SKAction.moveTo(y: upperYPointIndicator, duration: Constants.timeForMostPowerfulLaunch)
            cameraScaleAction = SKAction.scale(to: Constants.increaseScale, duration: Constants.timeForMostPowerfulLaunch)
            correctScalePoint.y *= Constants.increaseScale
            correctScalePoint.y -= gravitySystem.rocket.size.height * gravitySystem.rocket.node.yScale / 2
        }
       
        let cameraMoveAction = SKAction.move(to: correctScalePoint, duration: Constants.timeForMostPowerfulLaunch)
        gasArrowNode.run(indicatorMoveAction)
        runAction(action: cameraScaleAction)
        runAction(action: cameraMoveAction)
    }
    
    func resetNodes() {
        gasArrowNode.removeAllActions()
        cameraNode.removeAllActions()
        cameraNode.run(SKAction.scale(to: Constants.standartScale, duration: Constants.timeForTransition))
        background.removeAllActions()
    }
    
    func runAction(action: SKAction) {
        background.run(action)
        cameraNode.run(action)
    }
    
    func runStartHintAnimation() {
        let action = SKAction.fadeIn(withDuration: Constants.hintFadeInDuration)
        hintNode.run(action)
        textInCloudHintNode.run(action)
    }
    
    func runBoostAnimation() {
        let indicatorMoveAction = SKAction.moveTo(y: upperYPointIndicator, duration: Constants.animationDuration)
        gasArrowNode.run(indicatorMoveAction)
    }
    
    func addTargetSegmentLights() {
        guard let planet = gravitySystem.destination,
              let range = planet.destinationSubObject?.quarterPosition.range()
        else { return }
        let center = convertPoint(toView: planet.position)
        let radius = planet.size.width / 2
        let startAngle = -range.lowerBound * .pi / 180
        let endAngle = -range.upperBound * .pi / 180
        
        let path = UIBezierPath(
            arcCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false
        )
        path.addLine(to: center)
        path.close()
        
        let lightNode = SKShapeNode(path: path.cgPath)
        lightNode.strokeColor = Constants.targetLightColor.withAlphaComponent(0.5)
        lightNode.fillColor = Constants.targetLightColor.withAlphaComponent(0.1)
        lightNode.position = planet.position
        lightNode.glowWidth = radius / Constants.targetLightWidthDivider
        lightNode.zPosition = 1
        addChild(lightNode)
    }
    
    func addRecognizer() {
        guard PreferencesStorage.isFirstLaunchGame else {
            view?.addGestureRecognizer(panGestureRecognizer)
            return
        }
        PreferencesStorage.isFirstLaunchGame = false
        view?.addGestureRecognizer(hintTapGestureRecognizer)
    }
    
    @objc
    func handlePanGestureRecognizer(gesture: UIPanGestureRecognizer) {
        let touchLocation = convertPoint(fromView: gesture.location(in: gesture.view))
        switch gesture.state {
        case .began:
            userTapped = true
            startNodesActions(isReversed: isReverseAnimation)
            timeAtTouchDown = Date.timeIntervalSinceReferenceDate
            locationOfTouchDown = touchLocation
        case .changed:
            let panVector = CGVector(from: locationOfTouchDown, to: touchLocation)
            gravitySystem.rotateRocket(vector: panVector)
        case .ended, .failed:
            userHasSetAVector = true
            userTapped = false
            if launchPower == .zero {
                let durationOfPress = Date.timeIntervalSinceReferenceDate - timeAtTouchDown
                launchPower = calculateLaunchPower(duration: durationOfPress)
            } else {
                userSetStartSpeed = true
            }
            var panVector = CGVector(from: locationOfTouchDown, to: touchLocation)
            panVector.normalize()
            panVector.multiplicate(on: CGFloat(launchPower))
            if !userSetStartSpeed {
                gravitySystem.startRocket(vector: panVector)
            }
            resetNodes()
            view?.removeGestureRecognizer(panGestureRecognizer)
            view?.addGestureRecognizer(tapGestureRecognizer)
        default:
            break
        }
    }
    
    @objc
    func handleTapGestureRecognizer(gesture: UITapGestureRecognizer) {
        switch gesture.state {
        case .ended:
            if launchPower < maxLaunchPower {
                var boostVector = gravitySystem.rocketVector
                boostVector.normalize()
                boostVector.multiplicate(on: maxLaunchPower)
                gravitySystem.startRocket(vector: boostVector)
            }
            runBoostAnimation()
            view?.removeGestureRecognizer(tapGestureRecognizer)
        default:
            break
        }
    }
    
    @objc
    func handleHintTapGestureRecognizer(gesture: UITapGestureRecognizer) {
        switch gesture.state {
        case .ended:
            let fadeOutAction = SKAction.fadeOut(withDuration: Constants.hintFadeInDuration)
            let fadeInAction = SKAction.fadeIn(withDuration: Constants.hintFadeInDuration)
            var point: CGPoint = .zero
            var textInCloud = ""
            var texture = Constants.cloudHintTexture
            if numberOfHint == 0 {
                point = CGPoint(
                    x: Constants.indentCloudHintByX * Constants.multiplyForHintByX,
                    y: abs(gasScaleNode.size.height) * Constants.multiplyForHintByY
                )
                textInCloud = L10n.GameScene.Labels.secondHint
                texture = Constants.cloudIndicatorHintTexture
            } else if numberOfHint == 1 {
                point = planetHintPoint
                textInCloud = L10n.GameScene.Labels.thirdHint
            } else if numberOfHint == 2 {
                let rocketPosition = gravitySystem.rocket.position
                point = CGPoint(
                    x: rocketPosition.x + Constants.indentCloudHintByX,
                    y: rocketPosition.y + Constants.indentCloudHintByY
                )
                textInCloud = L10n.GameScene.Labels.fourthHint
            } else {
                removeHint()
                view?.removeGestureRecognizer(hintTapGestureRecognizer)
                view?.addGestureRecognizer(panGestureRecognizer)
                AnalyticsManager.shared.log(.onboardingSeen)
                break
            }
            numberOfHint += 1
            let updateTextAndTexture = SKAction.run {
                self.hintNode.texture = texture
                self.textInCloudHintNode.text = textInCloud
            }
            let moveAction = SKAction.move(to: point, duration: .zero)
            let group = SKAction.sequence([fadeOutAction, moveAction, updateTextAndTexture, fadeInAction])
            hintNode.run(group)
        default:
            break
        }
    }
}

// MARK: - Calculations
extension GameScene {
    func calculateLaunchPower(duration: TimeInterval) -> Double {
        var levelLaunchPower = duration.truncatingRemainder(dividingBy: Constants.timeForMostPowerfulLaunch)
        if Int((duration / Constants.timeForMostPowerfulLaunch).truncatingRemainder(dividingBy: 2)) == 1 {
            levelLaunchPower = Constants.timeForMostPowerfulLaunch - levelLaunchPower
        }
        return levelLaunchPower * Constants.powerIncreaseStep
    }
}

extension GameScene: GravitySystemDelegate {
    func levelPassed() {
        sceneDelegate?.gameSceneDidFinish(self, withResult: true, withStars: starsCount)
    }
}

extension GameScene: SKPhysicsContactDelegate {
    func didBegin(_ contact: SKPhysicsContact) {
        guard !isContactBegin else { return }
        isContactBegin = true
        let collision = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask
        
        switch collision {
        case PhysicsBodyBitmask.spaceshipCategory.rawValue | PhysicsBodyBitmask.blackHoleCategory.rawValue:
            if let node = contact.bodyB.node {
                gravitySystem.teleportRocket(from: node, with: contact.bodyA.velocity)
            }
        case PhysicsBodyBitmask.spaceshipCategory.rawValue | PhysicsBodyBitmask.bonusObjectCategory.rawValue:
            isContactBegin = false
            guard !isBonusContactBegin else { return }
            isBonusContactBegin = true
            if let node = contact.bodyB.node {
                gravitySystem.dissapearBonusObject(at: node)
                starsCount += 1
            }
        default:
            sceneDelegate?.gameSceneDidFinish(self, withResult: false, withStars: .zero)
        }
    }
}
// swiftlint: enable file_length
