//
//  BinaryFloatingPoint+Extension.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 27.03.2023.
//

import UIKit

extension BinaryFloatingPoint {
    var heightAdapted: CGFloat {
        LayoutHelper.adapted(dimensionSize: CGFloat(self), to: .height)
    }

    var widthAdapted: CGFloat {
        LayoutHelper.adapted(dimensionSize: CGFloat(self), to: .width)
    }
}
