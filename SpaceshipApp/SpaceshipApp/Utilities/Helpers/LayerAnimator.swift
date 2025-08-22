//
//  SplashAnimator.swift
//  SpaceshipApp
//
//  Created by Игорь Ходжгоров on 13.12.2022.
//

import Foundation
import UIKit

protocol AnimatorDelegate: AnyObject {
    func layerAnimatorDidFinishAnimation(_ layerAnimator: LayerAnimator)
}

final class LayerAnimator {
    weak var animatorDelegate: AnimatorDelegate?
    func animate(layer: CALayer, from firstValue: CGPath, to secondValue: CGPath, with duration: CFTimeInterval) {
        CATransaction.begin()
        CATransaction.setCompletionBlock {
            self.animatorDelegate?.layerAnimatorDidFinishAnimation(self)
        }
        let widthAnimation = CABasicAnimation(keyPath: "path")
        widthAnimation.duration = duration
        widthAnimation.fromValue = firstValue
        widthAnimation.toValue = secondValue
        widthAnimation.beginTime = 0
        layer.add(widthAnimation, forKey: nil)
        CATransaction.commit()
    }
    
    func animate(image: UIImageView, from firstPoint: CGPoint, to secondPoint: CGPoint, with duration: CFTimeInterval) {
        let movement = CABasicAnimation(keyPath: "position")
        movement.fromValue = firstPoint
        movement.toValue = secondPoint
        movement.duration = duration
        movement.beginTime = 0
        image.layer.add(movement, forKey: nil)
    }
}
