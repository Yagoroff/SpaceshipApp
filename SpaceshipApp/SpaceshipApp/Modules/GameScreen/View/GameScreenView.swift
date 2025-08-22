//
//  GameScreenView.swift
//  SpaceshipApp
//
//  Created by Игорь Ходжгоров on 08.12.2022.
//

import SpriteKit
import UIKit

protocol GameScreenViewDelegate: AnyObject {
    func gameScreenViewMenuButtonDidTap(_ gameScreenView: GameScreenView)
    func gameScreenViewRetryButtonDidTap(_ gameScreenView: GameScreenView)
    func gameScreenViewSettingsButtonDidTap(_ gameScreenView: GameScreenView)
    func gameScreenViewContinueButtonDidTap(_ gameScreenView: GameScreenView)
    func gameScreenViewNextLevelButtonDidTap(_ gameScreenView: GameScreenView)
    func gameScreenViewAnimationButtonDidTap(_ gameScreenView: GameScreenView)
}

final class GameScreenView: SKView {
    weak var viewDelegate: GameScreenViewDelegate?
    private var bannerView: BannerView?
    private var pauseScreenView: PauseView?
    
    private lazy var settingsButton: UIButton = {
        let button = UIButton()
        let image = UIImage(named: "settings")
        button.setImage(image, for: .normal)
        button.contentHorizontalAlignment = .fill
        button.contentVerticalAlignment = .fill
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.gameScreenViewSettingsButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    private lazy var animationButton: UIButton = {
        let button = UIButton()
        let image = UIImage(named: "upArrow")
        button.setImage(image, for: .normal)
        button.contentHorizontalAlignment = .fill
        button.contentVerticalAlignment = .fill
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.gameScreenViewAnimationButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    
    private let starImageView = UIImageView(image: UIImage(named: "stars"))
    
    lazy var starsCounter: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = .gilroy(weight: .extrabold, size: .small)
        label.text = String(PreferencesStorage.starsCount)
        return label
    }()
    
    private enum Constants {
        static let padding: CGFloat = 25.heightAdapted
        static let widthSettingsButton: CGFloat = 45.widthAdapted
        static let heightSettingsButton: CGFloat = 45.widthAdapted
        static let widthCounter: CGFloat = 24.widthAdapted
        static let heightCounter: CGFloat = 24.widthAdapted
        static let starImagePadding: CGFloat = 10.widthAdapted
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubviews()
        makeConstraints()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private extension GameScreenView {
    func addSubviews() {
        addSubview(settingsButton)
        addSubview(starImageView)
        addSubview(starsCounter)
        addSubview(animationButton)
    }
    
    func makeConstraints() {
        settingsButton.translatesAutoresizingMaskIntoConstraints = false
        starImageView.translatesAutoresizingMaskIntoConstraints = false
        starsCounter.translatesAutoresizingMaskIntoConstraints = false
        animationButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            settingsButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Constants.padding),
            settingsButton.topAnchor.constraint(equalTo: topAnchor, constant: Constants.padding / 2),
            settingsButton.widthAnchor.constraint(equalToConstant: Constants.widthSettingsButton),
            settingsButton.heightAnchor.constraint(equalToConstant: Constants.heightSettingsButton),
            starsCounter.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Constants.padding),
            starsCounter.centerYAnchor.constraint(equalTo: settingsButton.centerYAnchor),
            starImageView.trailingAnchor.constraint(
                equalTo: starsCounter.leadingAnchor,
                constant: -Constants.starImagePadding
            ),
            starImageView.centerYAnchor.constraint(equalTo: starsCounter.centerYAnchor),
            starImageView.widthAnchor.constraint(equalToConstant: Constants.widthCounter),
            starImageView.heightAnchor.constraint(equalToConstant: Constants.heightCounter),
            animationButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Constants.padding),
            animationButton.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Constants.padding)
        ])
    }
}

// MARK: - Result banner
extension GameScreenView {
    func setBanner(withResult win: Bool, countStars: Int) {
        let bannerView = BannerView(
            typeBanner: win ? .winBanner : .failBanner,
            countStars: countStars
        )
        self.bannerView = bannerView
        bannerView.viewDelegate = self
        addSubview(bannerView)
    }
    
    func removeBanner() {
        bannerView?.removeFromSuperview()
        bannerView = nil
    }
    
    func runBannerAnmation() {
        bannerView?.runAnimation()
    }
}

extension GameScreenView: BannerViewDelegate {
    func bannerViewRetryButtonDidTap(_ bannerView: BannerView) {
        viewDelegate?.gameScreenViewRetryButtonDidTap(self)
    }
    
    func bannerViewMenuButtonDidTap(_ bannerView: BannerView) {
        viewDelegate?.gameScreenViewMenuButtonDidTap(self)
    }
    
    func bannerViewNextLevelButtonDidTap(_ bannerView: BannerView) {
        viewDelegate?.gameScreenViewNextLevelButtonDidTap(self)
    }
}

// MARK: - PauseScreenView
extension GameScreenView {
    func setPauseScreen() {
        let pauseScreenView = PauseView(frame: frame)
        self.pauseScreenView = pauseScreenView
        pauseScreenView.viewDelegate = self
        addSubview(pauseScreenView)
    }
    
    func removePauseScreenView() {
        pauseScreenView?.removeFromSuperview()
        pauseScreenView = nil
    }
    
    func runPauseAnmation() {
        pauseScreenView?.runAnimation()
    }
}

extension GameScreenView: PauseViewDelegate {
    func pauseScreenViewContinueButtonDidTap(_ pauseView: PauseView) {
        removePauseScreenView()
        viewDelegate?.gameScreenViewContinueButtonDidTap(self)
    }
    
    func pauseScreenViewRetryButtonDidTap(_ pauseView: PauseView) {
        removePauseScreenView()
        viewDelegate?.gameScreenViewRetryButtonDidTap(self)
    }
    
    func pauseScreenViewMenuButtonDidTap(_ pauseView: PauseView) {
        removePauseScreenView()
        viewDelegate?.gameScreenViewMenuButtonDidTap(self)
    }
}
