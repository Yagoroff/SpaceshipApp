//
//  BlackHoleObjectModel.swift
//  SpaceshipApp
//
//  Created by Кирилл Пигалкин on 02.01.2023.
//

import SpriteKit

struct BlackHoleObjectModel: BlackHoleObjectProtocol {
    var node: SKNode
    var size: CGSize
    var position: CGPoint
    var imageName: String
    var isRandomTeleportAppearing: Bool
    var physicsBody: SKPhysicsBody
    
    init(size: CGSize, imageName: String, position: CGPoint, isRandomTeleportAppearing: Bool) {
        let body = SKPhysicsBody(circleOfRadius: size.width / 2)
        body.isDynamic = false
        body.affectedByGravity = false
        body.categoryBitMask = PhysicsBodyBitmask.blackHoleCategory.rawValue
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
        self.isRandomTeleportAppearing = isRandomTeleportAppearing
    }
}
