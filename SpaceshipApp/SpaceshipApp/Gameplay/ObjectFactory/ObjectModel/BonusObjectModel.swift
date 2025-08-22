//
//  BonusObjectModel.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 19.01.2023.
//

import SpriteKit

struct BonusObjectModel: BonusObjectProtocol {
    var node: SKNode
    var size: CGSize
    var position: CGPoint
    var imageName: String
    var physicsBody: SKPhysicsBody
    
    init(size: CGSize, imageName: String, position: CGPoint) {
        let body = SKPhysicsBody(circleOfRadius: size.width / 2)
        body.isDynamic = false
        body.affectedByGravity = false
        body.categoryBitMask = PhysicsBodyBitmask.bonusObjectCategory.rawValue
        body.collisionBitMask = PhysicsBodyBitmask.spaceshipCategory.rawValue
        body.contactTestBitMask = PhysicsBodyBitmask.spaceshipCategory.rawValue
        let node = SKSpriteNode(imageNamed: imageName)
        node.size = size
        node.position = position
        node.physicsBody = body
        node.zPosition = 3
        self.position = position
        self.node = node
        self.physicsBody = body
        self.imageName = imageName
        self.size = size
    }
}
