//
//  HitObjectModel.swift
//  SpaceshipApp
//
//  Created by Кирилл Пигалкин on 05.12.2022.
//

import SpriteKit

struct HitObjectModel: HitObjectProtocol {
    var size: CGSize
    var node: SKNode
    var imageName: String
    var physicsBody: SKPhysicsBody
    var path: CGPath
    var speed: CGFloat

    init(size: CGSize, imageName: String, path: CGPath, speed: CGFloat) {
        let body = SKPhysicsBody(texture: SKTexture(imageNamed: imageName), size: size)
        body.isDynamic = false
        body.affectedByGravity = false
        body.categoryBitMask = PhysicsBodyBitmask.planetCategory.rawValue
        body.collisionBitMask = PhysicsBodyBitmask.spaceshipCategory.rawValue
        body.contactTestBitMask = PhysicsBodyBitmask.spaceshipCategory.rawValue
        let spriteNode = SKSpriteNode(imageNamed: imageName)
        spriteNode.size = size
        spriteNode.physicsBody = body
        self.node = spriteNode
        self.size = spriteNode.size
        self.physicsBody = body
        self.imageName = imageName
        self.path = path
        self.speed = speed
    }
}
