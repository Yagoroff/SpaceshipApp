//
//  AppButton.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 19.12.2022.
//

import UIKit

enum AppButtonSize: String {
    case large
    case medium
    case small
}

enum AppButtonTheme: String {
    case light = "Light"
    case dark = "Dark"
}

final class AppButton: UIButton {
    
    private var size: AppButtonSize
    private var theme: AppButtonTheme
    
    private enum Constants {
        static let height: CGFloat = 75.widthAdapted
        static let widthSmall: CGFloat = 75.widthAdapted
        static let widthMedium: CGFloat = 160.widthAdapted
        static let widthLarge: CGFloat = 260.widthAdapted
    }
    
    init(size: AppButtonSize, theme: AppButtonTheme) {
        self.size = size
        self.theme = theme
        super.init(frame: .zero)
        configure()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override var intrinsicContentSize: CGSize {
        setSize(with: size)
    }
    
    func changeParamsTo(size: AppButtonSize, theme: AppButtonTheme) {
        self.size = size
        self.theme = theme
        configure()
    }
}

private extension AppButton {
    
    func configure() {
        titleLabel?.numberOfLines = 2
        titleLabel?.font = .gilroy(weight: .extrabold, size: .medium)
        setBackground(size: size, theme: theme)
        setForegroundColor(theme: theme)
    }
    
    func setBackground(size: AppButtonSize, theme: AppButtonTheme) {
        setBackgroundImage(UIImage(named: "\(size)" + "\(theme.rawValue)" + "AppButtonBackground"), for: .normal)
        setBackgroundImage(UIImage(named: "\(size)" + "SelectedAppButtonBackground"), for: .highlighted)
    }
    
    func setForegroundColor(theme: AppButtonTheme) {
        switch theme {
        case .light:
            setTitleColor(.black, for: .normal)
        case .dark:
            setTitleColor(.white, for: .normal)
        }
        
        setTitleColor(.white, for: .highlighted)
    }
    
    func setSize(with size: AppButtonSize) -> CGSize {
        switch size {
        case .large:
            return CGSize(width: Constants.widthLarge, height: Constants.height)
        case .medium:
            return CGSize(width: Constants.widthMedium, height: Constants.height)
        case .small:
            return CGSize(width: Constants.widthSmall, height: Constants.height)
        }
    }
}
