//
//  CollectionViewCell.swift
//  SpaceshipApp
//
//  Created by Игорь Ходжгоров on 23.02.2023.
//

import Foundation
import UIKit

protocol LevelMapViewCellDelegate: AnyObject {
    func levelMapViewCellLevelButtonDidTap(button: LevelButton, _ levelMapViewCell: LevelMapViewCell)
}

final class LevelMapViewCell: UICollectionViewCell {
    weak var viewDelegate: LevelMapViewCellDelegate?
    static let reuseId = "LevelMapViewCell"
    private var levelButton = LevelButton(number: 0)
    private var shapeLayer = CAShapeLayer()
    private var frameWidth: CGFloat {
        contentView.frame.width
    }
    private var frameHeight: CGFloat {
        contentView.frame.height
    }
    
    enum DotsPosition {
        case leftSide, rightSide, topLeftToRightBottom, topRightToLeftBottom
    }
    
    enum DotPosition {
        case leftTop, rightTop, leftBottom, rightBottom
    }
    
    private enum Constants {
        static let indent: CGFloat = 10
        static let padding: CGFloat = 30
        static let secondPadding: CGFloat = 35
        static let indentForOneDot: CGFloat = 15
        static let radius: CGFloat = 3
        static let endAngle: CGFloat = 2 * .pi
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(levelButton)
        contentView.layer.addSublayer(shapeLayer)
        addActionForButton()
        makeConstraints()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        levelButton.updateStatus(status: .inaccessible)
        levelButton.updateNumber(number: 0)
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.sublayers?.removeAll()
    }
}

extension LevelMapViewCell {
    func configureCell(number: Int, at position: DotsPosition) {
        if number == PreferencesStorage.selectedNumberLevel {
            levelButton.updateStatus(status: .current)
        } else if number <= PreferencesStorage.completedLevelsCount {
            levelButton.updateStatus(status: .available)
        } else {
            levelButton.updateStatus(status: .inaccessible)
        }
        levelButton.updateNumber(number: number)
        switch position {
        case .leftSide:
            shapeLayer.addSublayer(createDot(centerPoint: CGPoint(x: Constants.padding, y: Constants.indent)))
            shapeLayer.addSublayer(createDot(centerPoint: CGPoint(x: Constants.padding, y: frameHeight - Constants.indent)))
        case .rightSide:
            shapeLayer.addSublayer(createDot(centerPoint: CGPoint(
                x: frameWidth - Constants.secondPadding, y: Constants.indent
            )))
            shapeLayer.addSublayer(createDot(centerPoint: CGPoint(
                x: frameWidth - Constants.padding,
                y: frameHeight - Constants.indent
            )))
        case .topLeftToRightBottom:
            shapeLayer.addSublayer(createDot(centerPoint: CGPoint(x: Constants.indent, y: Constants.padding)))
            shapeLayer.addSublayer(createDot(centerPoint: CGPoint(
                x: frameWidth - Constants.indent, y: frameHeight - Constants.padding
            )))
        case .topRightToLeftBottom:
            shapeLayer.addSublayer(createDot(centerPoint: CGPoint(x: frameWidth - Constants.indent, y: Constants.padding)))
            shapeLayer.addSublayer(createDot(centerPoint: CGPoint(x: Constants.indent, y: frameHeight - Constants.padding)))
        }
    }
    
    func changeStatus(status: LevelButtonStatus) {
        levelButton.updateStatus(status: status)
    }
}

private extension LevelMapViewCell {
    func makeConstraints() {
        levelButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            levelButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            levelButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    func addActionForButton() {
        levelButton.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.levelMapViewCellLevelButtonDidTap(button: self.levelButton, self)
            self.levelButton.updateStatus(status: .current)
        }
        }, for: .touchUpInside)
    }
    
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
