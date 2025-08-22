//
//  BlackHoleObjectConfigModel.swift
//  SpaceshipApp
//
//  Created by Кирилл Пигалкин on 02.01.2023.
//

import UIKit

struct BlackHoleObjectConfig: BlackHoleConfigProtocol {
    var position: CGPoint
    var size: CGSize
    var imageName: String
    var isRandomTeleportAppearing: Bool
    
    init(position: CGPoint, size: CGSize, imageName: String, isRandomTeleportAppearing: Bool) {
        self.position = position
        self.size = size
        self.imageName = imageName
        self.isRandomTeleportAppearing = isRandomTeleportAppearing
    }
}
