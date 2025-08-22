//
//  DestinationSubObject.swift
//  SpaceshipApp
//
//  Created by Кирилл Пигалкин on 17.01.2023.
//

import Foundation

struct DestinationSubObject {
    var destinationSafeRadius: CGFloat
    var quarterPosition: Quarter
    var imageName: String
    
    enum Quarter {
        case first, second, third, fourth
        
        func range() -> ClosedRange<CGFloat> {
            switch self {
            case .first:
                return 1...90
            case .second:
                return 91...180
            case .third:
                return 181...270
            case .fourth:
                return 271...360
            }
        }
    }
}
