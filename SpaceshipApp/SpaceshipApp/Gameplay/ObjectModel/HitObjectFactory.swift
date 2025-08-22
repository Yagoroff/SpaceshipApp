//
//  HitObjectFactory.swift
//  SpaceshipApp
//
//  Created by Кирилл Пигалкин on 05.12.2022.
//

import SpriteKit
import UIKit

struct HitObjectFactory: ObjectFactory {
    typealias ObjectConfiguration = HitObjectConfig
    typealias Object = HitObjectModel
    
    func createObject(using configuration: HitObjectConfig) -> HitObjectModel {
        let object = HitObjectModel(
            size: configuration.size,
            imageName: configuration.imageName,
            path: configuration.path,
            speed: configuration.speed
        )
        return object
    }
}
