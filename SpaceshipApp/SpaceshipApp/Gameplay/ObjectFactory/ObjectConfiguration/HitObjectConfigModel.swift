//
//  HitObjectConfigModel.swift
//  SpaceshipApp
//
//  Created by Кирилл Пигалкин on 09.12.2022.
//

import UIKit

struct HitObjectConfig: HitObjectConfigProtocol {
    var size: CGSize
    var imageName: String
    var path: CGPath
    var speed: CGFloat
    
    init(size: CGSize, imageName: String, path: CGPath, speed: CGFloat) {
        self.size = size
        self.imageName = imageName
        self.path = path
        self.speed = speed
    }
}
