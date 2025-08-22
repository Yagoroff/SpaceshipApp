//
//  UIApplication+Extension.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 06.12.2022.
//

import UIKit

extension UIApplication {
    var foregroundActiveScene: UIWindowScene? {
        connectedScenes
            .first { scene in scene.activationState == .foregroundActive } as? UIWindowScene
    }
}
