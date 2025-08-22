//
//  UINavigationController+Extension.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 08.12.2022.
//

import UIKit

extension UINavigationController {
    func push(to screen: UIViewController, animated: Bool) {
        for latestScreen in viewControllers where type(of: latestScreen) == type(of: screen) {
                popToViewController(latestScreen, animated: animated)
                return
        }
        pushViewController(screen, animated: animated)
    }
}
