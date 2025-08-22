//
//  PlanetObjectModel.swift
//  spaceGame
//
//  Created by Игорь Ходжгоров on 24.11.2022.
//

import SpriteKit

struct PlanetObjectModel: PlanetObjectProtocol {
    var destinationSubObject: DestinationSubObject?
    var physicsBody: SKPhysicsBody
    var imageName: String
    var position: CGPoint
    var node: SKNode
    var size: CGSize
    var mass: CGFloat
    
    private enum Constants {
        static let zPosition: CGFloat = 2
        static let heightMultiplier = 0.45
        static let heightDivider = 0.25
        static let destinationObjectSize = CGSize(width: 30, height: 50)
    }
    
    init(destinationSubObject: DestinationSubObject?, imageName: String, position: CGPoint, size: CGSize, mass: CGFloat) {
        let texture = SKTexture(imageNamed: imageName)
        let body = SKPhysicsBody(texture: texture, size: size)
        body.mass = mass
        body.isDynamic = false
        body.affectedByGravity = false
        body.allowsRotation = false
        body.categoryBitMask = PhysicsBodyBitmask.planetCategory.rawValue
        body.collisionBitMask = PhysicsBodyBitmask.spaceshipCategory.rawValue
        body.contactTestBitMask = PhysicsBodyBitmask.spaceshipCategory.rawValue
        let node = SKSpriteNode(texture: texture)
        node.size = size
        node.physicsBody = body
        node.zPosition = Constants.zPosition
        node.position = position
        self.node = node
        self.physicsBody = body
        self.destinationSubObject = destinationSubObject
        self.imageName = imageName
        self.position = position
        self.size = size
        self.mass = mass
        node.addChild(createDestinationSprite(config: destinationSubObject))
    }
    
    private func createDestinationSprite(config: DestinationSubObject?) -> SKSpriteNode {
        guard let config = config else { return SKSpriteNode() }
        let node = SKSpriteNode(imageNamed: config.imageName)
        node.size = Constants.destinationObjectSize
        let scale = (Constants.heightMultiplier * size.height) / node.size.height
        node.setScale(scale)
        
        let delta = size.height * Constants.heightDivider
        switch config.quarterPosition {
        case .first:
            node.position = CGPoint(x: delta, y: -delta)
        case .second:
            node.position = CGPoint(x: -delta, y: -delta)
        case .third:
            node.position = CGPoint(x: -delta, y: delta)
        case .fourth:
            node.position = CGPoint(x: delta, y: delta)
        }
        return node
    }
}
