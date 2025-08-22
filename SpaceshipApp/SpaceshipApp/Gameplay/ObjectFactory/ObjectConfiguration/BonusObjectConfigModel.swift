//
//  BonusObjectConfiguration.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 19.01.2023.
//

import UIKit

struct BonusObjectConfig: BonusObjectConfigProtocol {
    var position: CGPoint
    var size: CGSize
    var imageName: String
    
    init(position: CGPoint, size: CGSize, imageName: String) {
        self.position = position
        self.size = size
        self.imageName = imageName
    }
}
