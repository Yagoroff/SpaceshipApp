//
//  DotCell.swift
//  SpaceshipApp
//
//  Created by Игорь Ходжгоров on 03.03.2023.
//

import Foundation
import UIKit

final class DotCell: UICollectionViewCell {
    static let reuseId = "DotCell"
    private var shapeLayer = CAShapeLayer()
    private var frameWidth: CGFloat {
        contentView.frame.width
    }
    private var frameHeight: CGFloat {
        contentView.frame.height
    }
    
    enum DotPosition {
        case leftTop, rightTop, leftBottom, rightBottom
    }
    
    private enum Constants {
        static let indentForOneDot: CGFloat = 15
        static let radius: CGFloat = 3
        static let endAngle: CGFloat = 2 * .pi
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.layer.addSublayer(shapeLayer)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.sublayers?.removeAll()
    }
}

extension DotCell {
    func configureDotShape(at position: DotPosition) {
        switch position {
        case .leftTop:
            shapeLayer.addSublayer(createDot(centerPoint: CGPoint(
                x: Constants.indentForOneDot, y: Constants.indentForOneDot
            )))
        case .rightTop:
            shapeLayer.addSublayer(createDot(centerPoint: CGPoint(
                x: frameWidth - Constants.indentForOneDot, y: Constants.indentForOneDot
            )))
        case .leftBottom:
            shapeLayer.addSublayer(createDot(centerPoint: CGPoint(
                x: Constants.indentForOneDot, y: frameHeight - Constants.indentForOneDot
            )))
        case .rightBottom:
            shapeLayer.addSublayer(createDot(centerPoint: CGPoint(
                x: frameWidth - Constants.indentForOneDot, y: frameHeight - Constants.indentForOneDot
            )))
        }
    }
}

private extension DotCell {
    func createDot(centerPoint: CGPoint) -> CAShapeLayer {
        let dotShape = CAShapeLayer()
        dotShape.fillColor = UIColor.white.cgColor
        dotShape.path = UIBezierPath(
            arcCenter: centerPoint,
            radius: Constants.radius,
            startAngle: .zero,
            endAngle: Constants.endAngle
            ,
            clockwise: true
        ).cgPath
        return dotShape
    }
}
