//
//  ObjectFactory.swift
//  SpaceshipApp
//
//  Created by Кирилл Пигалкин on 05.12.2022.
//

import SpriteKit

protocol ObjectFactory where Object: BasicObjectProtocol, ObjectConfiguration: BasicObjectConfig {
    associatedtype Object
    associatedtype ObjectConfiguration

    func createObject(using configuration: ObjectConfiguration) -> Object
}
