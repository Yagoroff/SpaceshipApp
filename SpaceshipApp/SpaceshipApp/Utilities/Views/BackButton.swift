//
//  BackButton.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 29.03.2023.
//

import UIKit

final class BackButton: UIButton {
    private enum Constants {
        static let height: CGFloat = 45.widthAdapted
        static let width: CGFloat = 45.widthAdapted
    }
    
    init() {
        super.init(frame: .zero)
        setImage()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setImage() {
        setImage(UIImage(named: "backToMainMenu"), for: .normal)
        contentHorizontalAlignment = .fill
        contentVerticalAlignment = .fill
    }
    
    override var intrinsicContentSize: CGSize {
        CGSize(width: Constants.height, height: Constants.width)
    }
}
