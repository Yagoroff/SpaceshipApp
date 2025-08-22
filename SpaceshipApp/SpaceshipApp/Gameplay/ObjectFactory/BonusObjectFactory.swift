//
//  BonusObjectFactory.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 19.01.2023.
//

import SpriteKit
import UIKit

struct BonusObjectFactory: ObjectFactory {
    typealias ObjectConfiguration = BonusObjectConfig
    typealias Object = BonusObjectModel
    
    func createObject(using configuration: BonusObjectConfig) -> BonusObjectModel {
        let object = BonusObjectModel(
            size: configuration.size,
            imageName: configuration.imageName,
            position: configuration.position
        )
        return object
    }
}
