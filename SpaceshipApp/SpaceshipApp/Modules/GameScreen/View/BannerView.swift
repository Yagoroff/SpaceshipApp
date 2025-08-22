//
//  FailBannerView.swift
//  SpaceshipApp
//
//  Created by Игорь Ходжгоров on 15.12.2022.
//

import SpriteKit
import UIKit

protocol BannerViewDelegate: AnyObject {
    func bannerViewRetryButtonDidTap(_ bannerView: BannerView)
    func bannerViewMenuButtonDidTap(_ bannerView: BannerView)
    func bannerViewNextLevelButtonDidTap(_ bannerView: BannerView)
}

final class BannerView: UIView {
    weak var viewDelegate: BannerViewDelegate?
    private lazy var cardView: UIImageView = {
        let image = UIImage(named: "backgroundBanner")
        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleToFill
        return imageView
    }()
    private lazy var levelLabel: UILabel = {
        let label = UILabel()
        label.textColor = .black
        label.font = .gilroy(weight: .extrabold, size: .medium)
        return label
    }()
    private lazy var resultLabel: UILabel = {
        let label = UILabel()
        label.textColor = .black
        label.font = .gilroy(weight: .extrabold, size: .xxxlarge)
        return label
    }()
    private lazy var objectImage: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleToFill
        return imageView
    }()
    private lazy var gameResultStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [starImage, counterStars])
        stackView.axis = .horizontal
        stackView.distribution = .equalSpacing
        return stackView
    }()
    private lazy var starImage: UIImageView = {
        let image = UIImage(named: "stars")
        let imageView = UIImageView(image: image)
        return imageView
    }()
    private lazy var counterStars: UILabel = {
        let label = UILabel()
        label.textColor = .black
        label.font = .gilroy(weight: .extrabold, size: .small)
        return label
    }()
    private lazy var buttonsStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [menuButton, retryButton])
        stackView.axis = .horizontal
        stackView.distribution = .equalSpacing
        return stackView
    }()
    private lazy var nextLevelButton: AppButton = {
        let button = AppButton(size: .small, theme: .light)
        button.contentHorizontalAlignment = .fill
        button.contentVerticalAlignment = .fill
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.bannerViewNextLevelButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    private lazy var retryButton: AppButton = {
        let button = AppButton(size: .medium, theme: .light)
        button.contentHorizontalAlignment = .fill
        button.contentVerticalAlignment = .fill
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.bannerViewRetryButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    private lazy var menuButton: AppButton = {
        let button = AppButton(size: .small, theme: .dark)
        let image = UIImage(named: "menu")
        button.setImage(image, for: .normal)
        button.contentHorizontalAlignment = .fill
        button.contentVerticalAlignment = .fill
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.bannerViewMenuButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    
    enum TypeBanner {
        case failBanner, winBanner
    }
    
    private enum Constants {
        static let indent: CGFloat = 10.heightAdapted
        static let margin: CGFloat = 50.heightAdapted
        static let padding: CGFloat = 35.widthAdapted
        static let widthCardView: CGFloat = 326.widthAdapted
        static let heightCardView: CGFloat = 449.heightAdapted
        static let widthObjectImage: CGFloat = 153.widthAdapted
        static let heightObjectImage: CGFloat = 144.heightAdapted
        static let widthResultsStackView: CGFloat = 45.widthAdapted
    }

    init(typeBanner: TypeBanner, countStars: Int) {
        super.init(frame: UIScreen.main.bounds)
        levelLabel.text = L10n.BannerView.Label.level(PreferencesStorage.selectedNumberLevel)
        switch typeBanner {
        case .failBanner:
            setupFailBanner()
        case .winBanner:
            setupWinBanner(countStars: countStars)
            buttonsStackView.addArrangedSubview(nextLevelButton)
        }
        addSubviews()
        makeConstraints()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func runAnimation() {
        transform = CGAffineTransform(scaleX: 0, y: 0)
        alpha = 0
        UIView.animate(
            withDuration: 0.6,
            delay: 0,
            usingSpringWithDamping: 0.7,
            initialSpringVelocity: 1,
            options: .curveEaseIn
        ) {
            self.transform = .identity
            self.alpha = 1
        }
    }
}

private extension BannerView {
    func setupFailBanner() {
        let image = UIImage(named: "retryFail")
        retryButton.setImage(image, for: .normal)
        resultLabel.text = L10n.BannerView.Label.failResult
        objectImage.image = UIImage(named: "failGhostImage")
        counterStars.text = "0"
    }
    
    func setupWinBanner(countStars: Int) {
        buttonsStackView.addArrangedSubview(nextLevelButton)
        retryButton.changeParamsTo(size: .small, theme: .dark)
        let imageRetry = UIImage(named: "retryWin")
        let imageNextLevel = UIImage(named: "nextLevel")
        retryButton.setImage(imageRetry, for: .normal)
        nextLevelButton.setImage(imageNextLevel, for: .normal)
        resultLabel.text = L10n.BannerView.Label.winResult
        objectImage.image = UIImage(named: "winAstronaut")
        counterStars.text = "\(countStars)"
    }
    
    func addSubviews() {
        addSubview(cardView)
        addSubview(levelLabel)
        addSubview(resultLabel)
        addSubview(objectImage)
        addSubview(gameResultStackView)
        addSubview(buttonsStackView)
    }
    
    func makeConstraints() {
        cardView.translatesAutoresizingMaskIntoConstraints = false
        levelLabel.translatesAutoresizingMaskIntoConstraints = false
        resultLabel.translatesAutoresizingMaskIntoConstraints = false
        objectImage.translatesAutoresizingMaskIntoConstraints = false
        gameResultStackView.translatesAutoresizingMaskIntoConstraints = false
        buttonsStackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            cardView.widthAnchor.constraint(equalToConstant: Constants.widthCardView),
            cardView.heightAnchor.constraint(equalToConstant: Constants.heightCardView),
            cardView.centerXAnchor.constraint(equalTo: centerXAnchor),
            cardView.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -Constants.margin),
            
            levelLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            levelLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: Constants.margin),
            
            resultLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            resultLabel.topAnchor.constraint(equalTo: levelLabel.bottomAnchor),
            
            objectImage.widthAnchor.constraint(equalToConstant: Constants.widthObjectImage),
            objectImage.heightAnchor.constraint(equalToConstant: Constants.heightObjectImage),
            objectImage.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            objectImage.topAnchor.constraint(equalTo: resultLabel.bottomAnchor),
            
            gameResultStackView.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            gameResultStackView.widthAnchor.constraint(equalToConstant: Constants.widthResultsStackView),
            gameResultStackView.topAnchor.constraint(equalTo: objectImage.bottomAnchor, constant: Constants.indent),
            
            buttonsStackView.topAnchor.constraint(equalTo: gameResultStackView.bottomAnchor),
            buttonsStackView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: Constants.padding),
            buttonsStackView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -Constants.padding),
            buttonsStackView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -Constants.margin)
        ])
    }
}
