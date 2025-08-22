//
//  PlanetObjectConfigModel.swift
//  SpaceshipApp
//
//  Created by Кирилл Пигалкин on 16.01.2023.
//

import UIKit

struct PlanetObjectConfig: PlanetObjectConfigProtocol {
    var imageName: String
    var position: CGPoint
    var mass: CGFloat
    var size: CGSize
    var destinationSubObject: DestinationSubObject?
    
    init(imageName: String, position: CGPoint, mass: CGFloat, size: CGSize, destinationSubObject: DestinationSubObject? = nil) {
        self.imageName = imageName
        self.position = position
        self.mass = mass
        self.size = size
        self.destinationSubObject = destinationSubObject
    }
}
