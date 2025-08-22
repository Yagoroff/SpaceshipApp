//
//  VectorMaths.swift
//  spaceGame
//
//  Created by Игорь Ходжгоров on 21.11.2022.
//

import CoreGraphics
import GLKit

public extension CGVector {
    init(from startPoint: CGPoint, to endPoint: CGPoint) {
        self.init(dx: startPoint.x - endPoint.x, dy: startPoint.y - endPoint.y)
    }

    mutating func multiplicate(on value: CGFloat) {
        dx *= value
        dy *= value
    }

    func angleBetweenVectors(secondVector: CGVector) -> Float {
        GLKMathRadiansToDegrees(Float(atan2(dx, dy) - atan2(secondVector.dx, secondVector.dy)))
    }

    func length() -> CGFloat {
        sqrt(CGFloat(dx * dx) + CGFloat(dy * dy))
    }
    
    mutating func normalize() {
        let l = length()
        dx /= l
        dy /= l
    }
    
    func rotateToRandomAngle() -> CGVector {
        let angle = CGFloat.random(in: -360...360)
        return CGVector(
            dx: dx * cos(angle) - dy * sin(angle),
            dy: dx * sin(angle) + dy * cos(angle)
        )
    }
//    
//    func angle(with secondVector: CGVector) -> CGFloat {
//        let cos = (dx * secondVector.dx + dy * secondVector.dy) / (self.length() * secondVector.length())
//        let radiansAngle = acos(cos)
//        let degreesAngle = radiansAngle / .pi * 180
//        return degreesAngle
//    }
}
