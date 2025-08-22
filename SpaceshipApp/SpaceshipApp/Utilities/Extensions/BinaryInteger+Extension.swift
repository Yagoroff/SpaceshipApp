//
//  Double+Extension.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 23.02.2023.
//

import UIKit

extension BinaryInteger {
    var heightAdapted: CGFloat {
        LayoutHelper.adapted(dimensionSize: CGFloat(self), to: .height)
    }

    var widthAdapted: CGFloat {
        LayoutHelper.adapted(dimensionSize: CGFloat(self), to: .width)
    }
}
