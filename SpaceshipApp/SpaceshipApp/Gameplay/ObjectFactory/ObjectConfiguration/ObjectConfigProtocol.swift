//
//  ObjectConfigProtocol.swift
//  SpaceshipApp
//
//  Created by Кирилл Пигалкин on 09.12.2022.
//

import UIKit

protocol BasicObjectConfig {
    var size: CGSize { get set }
    var imageName: String { get set }
}

protocol HitObjectConfigProtocol: BasicObjectConfig {
    var path: CGPath { get set }
    var speed: CGFloat { get set }
}

protocol BlackHoleConfigProtocol: BasicObjectConfig {
    var position: CGPoint { get set }
    var isRandomTeleportAppearing: Bool { get }
}

protocol PlanetObjectConfigProtocol: BasicObjectConfig {
    var destinationSubObject: DestinationSubObject? { get set }
    var position: CGPoint { get set }
    var mass: CGFloat { get set }
}

protocol RocketObjectConfigProtocol: BasicObjectConfig {
    var position: CGPoint { get set }
    var mass: CGFloat { get set }
}

protocol BonusObjectConfigProtocol: BasicObjectConfig {
    var position: CGPoint { get set }
}
