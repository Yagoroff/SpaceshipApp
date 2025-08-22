//
//  BlackHoleObjectFactory.swift
//  SpaceshipApp
//
//  Created by Кирилл Пигалкин on 02.01.2023.
//

import SpriteKit
import UIKit

struct BlackHoleObjectFactory: ObjectFactory {    
    typealias ObjectConfiguration = BlackHoleObjectConfig
    typealias Object = BlackHoleObjectModel
    
    func createObject(using configuration: BlackHoleObjectConfig) -> BlackHoleObjectModel {
        let object = BlackHoleObjectModel(
            size: configuration.size,
            imageName: configuration.imageName,
            position: configuration.position,
            isRandomTeleportAppearing: configuration.isRandomTeleportAppearing
        )
        return object
    }
}
