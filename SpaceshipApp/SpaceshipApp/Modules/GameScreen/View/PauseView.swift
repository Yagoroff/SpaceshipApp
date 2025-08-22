//
//  PauseScreenView.swift
//  SpaceshipApp
//
//  Created by Кирилл Пигалкин on 13.12.2022.
//

import UIKit

protocol PauseViewDelegate: AnyObject {
    func pauseScreenViewContinueButtonDidTap(_ pauseView: PauseView)
    func pauseScreenViewRetryButtonDidTap(_ pauseView: PauseView)
    func pauseScreenViewMenuButtonDidTap(_ pauseView: PauseView)
}

final class PauseView: UIView {
    weak var viewDelegate: PauseViewDelegate?
    
    private enum Constants {
        static let spacing: CGFloat = 8.heightAdapted
        static let bannerWidthFactor: CGFloat = 0.82.widthAdapted
        static let bannerHeightFactor: CGFloat = 0.86.heightAdapted
        static let stackWidthFactor: CGFloat = 0.79
        static let stackHeightFactor: CGFloat = 0.68
        static let titleSpacing: CGFloat = 16.widthAdapted
        static let buttonContentSpacing: CGFloat = 27.widthAdapted
    }
    
    // MARK: - Subviews
    
    private lazy var buttonGroundImageView: UIImageView = {
        let image = UIImage(named: "banner")
        return UIImageView(image: image)
    }()
    
    private lazy var buttonStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.distribution = .fillEqually
        stack.alignment = .fill
        stack.spacing = Constants.spacing
        return stack
    }()

    private lazy var continueButton: UIButton = {
        let button = AppButton(size: .large, theme: .dark)
        button.setImage(UIImage(named: "continue-button"), for: .normal)
        button.setTitle(L10n.PauseScreen.Buttons.continue, for: .normal)
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.pauseScreenViewContinueButtonDidTap(self)
        }
        }, for: .touchUpInside)
        button.contentHorizontalAlignment = .left
        button.contentEdgeInsets = UIEdgeInsets(top: 0, left: Constants.buttonContentSpacing, bottom: 0, right: 0)
        button.titleEdgeInsets = UIEdgeInsets(top: 0, left: Constants.titleSpacing, bottom: 0, right: 0)
        return button
    }()
    
    private lazy var retryButton: UIButton = {
        let button = AppButton(size: .large, theme: .dark)
        button.setImage(UIImage(named: "retry-button"), for: .normal)
        button.setTitle(L10n.PauseScreen.Buttons.retry, for: .normal)
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.pauseScreenViewRetryButtonDidTap(self)
        }
        }, for: .touchUpInside)
        button.contentHorizontalAlignment = .left
        button.contentEdgeInsets = UIEdgeInsets(top: 0, left: Constants.buttonContentSpacing, bottom: 0, right: 0)
        button.titleEdgeInsets = UIEdgeInsets(top: 0, left: Constants.titleSpacing, bottom: 0, right: 0)
        return button
    }()
    
    // FIXME: Replace with custom AppButton
    private lazy var menuButton: UIButton = {
        let button = AppButton(size: .large, theme: .dark)
        button.setTitle(L10n.PauseScreen.Buttons.menu, for: .normal)
        button.setImage(UIImage(named: "menu-button"), for: .normal)
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.pauseScreenViewMenuButtonDidTap(self)
        }
        }, for: .touchUpInside)
        button.contentHorizontalAlignment = .left
        button.contentEdgeInsets = UIEdgeInsets(top: 0, left: Constants.buttonContentSpacing, bottom: 0, right: 0)
        button.titleEdgeInsets = UIEdgeInsets(top: 0, left: Constants.titleSpacing, bottom: 0, right: 0)
        return button
    }()
    
    // MARK: - Initializers
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubviews()
        makeConstraints()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func runAnimation() {
        transform = CGAffineTransform(translationX: 0, y: UIScreen.main.bounds.height)
        alpha = 0
        UIView.animate(
            withDuration: 0.7,
            delay: 0,
            usingSpringWithDamping: 0.7,
            initialSpringVelocity: 0.5,
            options: .curveEaseIn
        ) {
            self.transform = .identity
            self.alpha = 1
        }
    }
}

private extension PauseView {
    func addSubviews() {
        addSubview(buttonGroundImageView)
        addSubview(buttonStackView)
        buttonStackView.addArrangedSubview(continueButton)
        buttonStackView.addArrangedSubview(retryButton)
        buttonStackView.addArrangedSubview(menuButton)
    }
    
    func makeConstraints() {
        buttonGroundImageView.translatesAutoresizingMaskIntoConstraints = false
        buttonStackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            buttonGroundImageView.heightAnchor.constraint(equalTo: widthAnchor, multiplier: Constants.bannerHeightFactor),
            buttonGroundImageView.widthAnchor.constraint(equalTo: widthAnchor, multiplier: Constants.bannerWidthFactor),
            buttonGroundImageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            buttonGroundImageView.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -Constants.spacing * 13),
            
            buttonStackView.centerXAnchor.constraint(equalTo: buttonGroundImageView.centerXAnchor),
            buttonStackView.centerYAnchor.constraint(equalTo: buttonGroundImageView.centerYAnchor),
            buttonStackView.heightAnchor.constraint(
                equalTo: buttonGroundImageView.heightAnchor, multiplier: Constants.stackHeightFactor
            ),
            buttonStackView.widthAnchor.constraint(
                equalTo: buttonGroundImageView.widthAnchor, multiplier: Constants.stackWidthFactor
            )
        ])
    }
}
