//
//  GameProtocols.swift
//  SpaceshipApp
//
//  Created by Кирилл Пигалкин on 05.12.2022.
//

import SpriteKit

protocol BasicObjectProtocol {
    var node: SKNode { get set }
    var size: CGSize { get set }
    var imageName: String { get set }
    var physicsBody: SKPhysicsBody { get set }
}

protocol HitObjectProtocol: BasicObjectProtocol, HitObjectConfigProtocol {}

protocol BlackHoleObjectProtocol: BasicObjectProtocol, BlackHoleConfigProtocol {}

protocol PlanetObjectProtocol: BasicObjectProtocol, PlanetObjectConfigProtocol {}

protocol RocketObjectProtocol: BasicObjectProtocol, RocketObjectConfigProtocol {
    var lastPosition: CGPoint? { get set }
    func applyGravitationalAttraction(to planet: PlanetObjectModel)
}

protocol BonusObjectProtocol: BasicObjectProtocol, BonusObjectConfigProtocol {}
