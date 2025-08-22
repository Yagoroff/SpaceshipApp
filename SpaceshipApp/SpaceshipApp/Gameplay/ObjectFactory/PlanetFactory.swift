//
//  FactoryPlanets.swift
//  spaceGame
//
//  Created by Игорь Ходжгоров on 24.11.2022.
//

import SpriteKit
import UIKit

struct PlanetObjectFactory: ObjectFactory {
    typealias ObjectConfiguration = PlanetObjectConfig
    typealias Object = PlanetObjectModel
    
    func createObject(using configuration: PlanetObjectConfig) -> PlanetObjectModel {
        PlanetObjectModel(
            destinationSubObject: configuration.destinationSubObject,
            imageName: configuration.imageName,
            position: configuration.position,
            size: configuration.size,
            mass: configuration.mass
        )
    }
}
