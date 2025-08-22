//
//  UIFont+Extension.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 07.12.2022.
//

import UIKit

extension UIFont {
    static func gilroy(weight: FontWeight, size: FontSize) -> UIFont? {
        UIFont(name: "Gilroy\(weight.rawValue)", size: size.rawValue)
    }
    
    static func roboto(weight: FontWeight, size: FontSize) -> UIFont? {
        UIFont(name: "Roboto\(weight.rawValue)", size: size.rawValue)
    }
    
    enum FontWeight: String {
        case extrabold = "-ExtraBold"
        case light = "-Light"
    }

    enum FontSize {
        case xxxlarge
        case xxlarge
        case xlarge
        case large
        case medium
        case small
        case xsmall
        case xxsmall
        
        var rawValue: CGFloat {
            switch self {
            case .xxxlarge:
                return 46.widthAdapted
            case .xxlarge:
                return 36.widthAdapted
            case .xlarge:
                return 30.widthAdapted
            case .large:
                return 25.widthAdapted
            case .medium:
                return 20.widthAdapted
            case .small:
                return 18.widthAdapted
            case .xsmall:
                return 16.widthAdapted
            case .xxsmall:
                return 8.widthAdapted
            }
        }
    }
}
