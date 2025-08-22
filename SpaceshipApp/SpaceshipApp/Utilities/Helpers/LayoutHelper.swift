//
//  LayoutHelper.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 23.02.2023.
//

import UIKit

enum LayoutHelper {
    
    static func adapted(dimensionSize: CGFloat, to dimension: Dimension) -> CGFloat {
        let screenWidth  = UIScreen.main.bounds.size.width
        let screenHeight = UIScreen.main.bounds.size.height
        let baseScreenSize = CGSize(width: 390, height: 844)
        
        var ratio: CGFloat = 0.0
        var resultDimensionSize: CGFloat = 0.0
        
        switch dimension {
        case .width:
            ratio = dimensionSize / baseScreenSize.width
            resultDimensionSize = screenWidth * ratio
        case .height:
            ratio = dimensionSize / baseScreenSize.height
            resultDimensionSize = screenHeight * ratio
        }
        
        return resultDimensionSize
    }
    
    enum Dimension {
        case width
        case height
    }
}
