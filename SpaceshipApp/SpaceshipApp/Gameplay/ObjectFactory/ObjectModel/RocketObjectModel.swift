//
//  Rocket.swift
//  spaceGame
//
//  Created by Игорь Ходжгоров on 22.11.2022.
//

import SpriteKit

struct RocketObjectModel: RocketObjectProtocol {
    var lastPosition: CGPoint?
    var physicsBody: SKPhysicsBody
    var imageName: String
    var position: CGPoint {
        get {
            node.position
        }
        set {
            node.position = newValue
        }
    }
    var node: SKNode
    var size: CGSize
    var mass: CGFloat
    
    private enum Constants {
        static let zPosition: CGFloat = 2
        static let gravitationalConstant: CGFloat = 100000
    }
    
    init(mass: CGFloat = 20, imageName: String = "astronaut", size: CGSize = CGSize(width: 66, height: 95), position: CGPoint = .zero) {
        let texture = SKTexture(imageNamed: imageName)
        let body = SKPhysicsBody(texture: texture, size: size)
        body.mass = mass
        body.allowsRotation = false
        body.affectedByGravity = false
        body.categoryBitMask = PhysicsBodyBitmask.spaceshipCategory.rawValue
        body.collisionBitMask = PhysicsBodyBitmask.planetCategory.rawValue
        body.contactTestBitMask = PhysicsBodyBitmask.planetCategory.rawValue
        
        let node = SKSpriteNode(texture: texture)
        node.physicsBody = body
        node.zPosition = Constants.zPosition
        node.size = size
        self.node = node
        self.size = size
        self.mass = mass
        self.imageName = imageName
        self.physicsBody = body
    }
        
    func applyGravitationalAttraction(to planet: PlanetObjectModel) {
        var forceVector = CGVector(from: planet.position, to: position)
        let length = forceVector.length()
        forceVector.normalize()
        let force = Constants.gravitationalConstant * ((planet.mass * mass) / (length * length))
        forceVector.multiplicate(on: force)
        
        node.physicsBody?.applyForce(forceVector)
        node.zRotation = -atan2(node.physicsBody?.velocity.dx ?? .zero, node.physicsBody?.velocity.dy ?? .zero)
    }
}
