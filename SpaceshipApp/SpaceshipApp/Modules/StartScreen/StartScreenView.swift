//
//  SettingsView.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 04.12.2022.
//

import UIKit

protocol StartScreenViewDelegate: AnyObject {
    func startScreenViewPlayButtonDidTap(_ startScreenView: StartScreenView)
    func startScreenViewLevelsButtonDidTap(_ startScreenView: StartScreenView)
    func startScreenViewRateUsButtonDidTap(_ startScreenView: StartScreenView)
    func startScreenViewMoreAppsButtonDidTap(_ startScreenView: StartScreenView)
    func startScreenViewShareButtonDidTap(_ startScreenView: StartScreenView)
    func startScreenViewRemoveAdsButtonDidTap(_ startScreenView: StartScreenView)
    func startScreenViewDelegateLinkDidTap(_ startScreenView: StartScreenView, url: URL)
    func startScreenViewRestoreButtonDidTap(_ startScreenView: StartScreenView)
}

final class StartScreenView: UIView {
    
    weak var viewDelegate: StartScreenViewDelegate?
    
    private enum Constants {
        static let padding: CGFloat = 10.heightAdapted
        static let rocketX: CGFloat = 250.widthAdapted
        static let rocketY: CGFloat = 130.heightAdapted
        static let hideDuration: TimeInterval = 0.5
    }
    
    // MARK: - SubViews
    private let backgroundImageView: UIImageView = {
        let imageView = UIImageView(frame: .zero)
        imageView.image = UIImage(named: "startScreenBackground")
        imageView.contentMode = .scaleToFill
        return imageView
    }()
    
    private let rocketImageView: UIImageView = {
        let imageView = UIImageView(frame: .zero)
        imageView.image = UIImage(named: "startScreenRocket")
        imageView.contentMode = .scaleToFill
        return imageView
    }()
    
    private lazy var removeAdsButton: UIButton = {
        let button = UIButton()
        button.setTitle(L10n.StartScreen.Buttons.removeAds, for: .normal)
        button.setBackgroundImage(UIImage(named: "removeAdsButtonBackground"), for: .normal)
        button.sizeThatFits(CGSize(width: 120.widthAdapted, height: 60.heightAdapted))
        button.titleLabel?.font = .gilroy(weight: .extrabold, size: .xsmall)
        button.titleLabel?.numberOfLines = 2
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.startScreenViewRemoveAdsButtonDidTap(self)
        }
        }, for: .touchUpInside)
        button.isHidden = PreferencesStorage.isSubPurchased ? true : false
        return button
    }()
    
    private lazy var restoreButton: UIButton = {
        let button = UIButton()
        let font = UIFont.roboto(weight: .light, size: .xxsmall)
        let attributedstring = NSMutableAttributedString(
            string: L10n.StartScreen.Buttons.restore,
            attributes: [
                .font: font ?? UIFont.systemFont(ofSize: 8.widthAdapted),
                .foregroundColor: UIColor.white
            ]
        )
        button.contentHorizontalAlignment = .leading
        button.setAttributedTitle(attributedstring, for: .normal)
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.startScreenViewRestoreButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    
    private lazy var playButton: AppButton = {
        let button = AppButton(size: .large, theme: .light)
        button.setTitle(L10n.StartScreen.Buttons.game, for: .normal)
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.startScreenViewPlayButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    
    private lazy var levelsButton: AppButton = {
        let button = AppButton(size: .large, theme: .light)
        button.setTitle(L10n.StartScreen.Buttons.levels, for: .normal)
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.startScreenViewLevelsButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    
    private lazy var aboutButton: AppButton = {
        let button = AppButton(size: .large, theme: .light)
        button.setTitle(L10n.StartScreen.Buttons.about, for: .normal)
        button.addAction(UIAction { [weak self] _ in if let self {
            guard let url = WebDetailsURLSEnum.aboutUs else { return }
            self.viewDelegate?.startScreenViewDelegateLinkDidTap(self, url: url)
        }
        }, for: .touchUpInside)
        return button
    }()
    
    private lazy var moreAppsButton: AppButton = {
        let button = AppButton(size: .small, theme: .light)
        button.setTitle(L10n.StartScreen.Buttons.moreApps, for: .normal)
        button.titleLabel?.font = .gilroy(weight: .extrabold, size: .xsmall)
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.startScreenViewMoreAppsButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    
    private lazy var rateUsButton: AppButton = {
        let button = AppButton(size: .small, theme: .light)
        button.setImage(UIImage(named: "rateUsButton"), for: .normal)
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.startScreenViewRateUsButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    
    private lazy var shareButton: AppButton = {
        let button = AppButton(size: .small, theme: .light)
        button.setImage(UIImage(named: "shareButton"), for: .normal)
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.startScreenViewShareButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    
    private lazy var linksView: UITextView = {
        let textView = UITextView()
        textView.attributedText = createLinksAttributedString()
        textView.delegate = self
        textView.isScrollEnabled = false
        textView.isEditable = false
        textView.font = .roboto(weight: .light, size: .xsmall)
        textView.backgroundColor = .clear
        textView.textColor = .white
        textView.alpha = 0.6
        textView.textAlignment = .center
        textView.linkTextAttributes = [.underlineStyle: NSUnderlineStyle.single.rawValue]
        return textView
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
    
    override func layoutSubviews() {
        super.layoutSubviews()
        rocketImageView.frame = CGRect(x: Constants.rocketX, y: Constants.rocketY, width: 100, height: 100)
    }
}

// MARK: - Private methods
private extension StartScreenView {
    
    func createLinksAttributedString() -> NSMutableAttributedString {
        let attributedString = NSMutableAttributedString(
            string: "\(L10n.StartScreen.Text.privacyPolicy) \(L10n.StartScreen.Text.and) \(L10n.StartScreen.Text.termsOfUse)"
        )
        attributedString.addAttribute(
            .link,
            value: WebDetailsURLSEnum.privacyPolicy ?? 0,
            range: NSRange(
                location: attributedString.string.distance(
                    from: attributedString.string.startIndex,
                    to: attributedString.string.firstIndex(
                        of: L10n.StartScreen.Text.privacyPolicy.first ?? " "
                    ) ?? String.Index(utf16Offset: 0, in: "")
                ),
                length: L10n.StartScreen.Text.privacyPolicy.count
            )
        )
        attributedString.addAttribute(
            .link,
            value: WebDetailsURLSEnum.termsOfUse ?? 0,
            range: NSRange(
                location: attributedString.string.distance(
                    from: attributedString.string.startIndex,
                    to: attributedString.string.firstIndex(
                        of: L10n.StartScreen.Text.termsOfUse.first ?? " "
                    ) ?? String.Index(utf16Offset: 0, in: "")
                ),
                length: L10n.StartScreen.Text.termsOfUse.count
            )
        )
        return attributedString
    }
    
    func addSubviews() {
        addSubview(backgroundImageView)
        addSubview(rocketImageView)
        addSubview(removeAdsButton)
        addSubview(playButton)
        addSubview(levelsButton)
        addSubview(aboutButton)
        addSubview(moreAppsButton)
        addSubview(rateUsButton)
        addSubview(shareButton)
        addSubview(linksView)
        addSubview(restoreButton)
    }
    
    func makeConstraints() {
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        removeAdsButton.translatesAutoresizingMaskIntoConstraints = false
        playButton.translatesAutoresizingMaskIntoConstraints = false
        levelsButton.translatesAutoresizingMaskIntoConstraints = false
        aboutButton.translatesAutoresizingMaskIntoConstraints = false
        moreAppsButton.translatesAutoresizingMaskIntoConstraints = false
        rateUsButton.translatesAutoresizingMaskIntoConstraints = false
        shareButton.translatesAutoresizingMaskIntoConstraints = false
        linksView.translatesAutoresizingMaskIntoConstraints = false
        restoreButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: topAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            removeAdsButton.topAnchor.constraint(equalTo: topAnchor, constant: 8 * Constants.padding),
            removeAdsButton.leadingAnchor.constraint(equalTo: leadingAnchor),
            
            restoreButton.bottomAnchor.constraint(equalTo: removeAdsButton.topAnchor),
            restoreButton.leadingAnchor.constraint(equalTo: removeAdsButton.leadingAnchor, constant: Constants.padding / 2),
            
            playButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            playButton.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -10 * Constants.padding),
            
            levelsButton.topAnchor.constraint(equalTo: playButton.bottomAnchor, constant: Constants.padding),
            levelsButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            
            aboutButton.topAnchor.constraint(equalTo: levelsButton.bottomAnchor, constant: Constants.padding),
            aboutButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            
            moreAppsButton.topAnchor.constraint(equalTo: aboutButton.bottomAnchor, constant: Constants.padding),
            moreAppsButton.leadingAnchor.constraint(equalTo: aboutButton.leadingAnchor),
            
            rateUsButton.topAnchor.constraint(equalTo: aboutButton.bottomAnchor, constant: Constants.padding),
            rateUsButton.leadingAnchor.constraint(equalTo: moreAppsButton.trailingAnchor, constant: 2 * Constants.padding),
            
            shareButton.topAnchor.constraint(equalTo: aboutButton.bottomAnchor, constant: Constants.padding),
            shareButton.trailingAnchor.constraint(equalTo: aboutButton.trailingAnchor),
            
            linksView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Constants.padding),
            linksView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Constants.padding),
            linksView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -3 * Constants.padding)
        ])
    }
}

extension StartScreenView: UITextViewDelegate {
    func textView(
        _ textView: UITextView,
        shouldInteractWith URL: URL,
        in characterRange: NSRange,
        interaction: UITextItemInteraction
    ) -> Bool {
        self.viewDelegate?.startScreenViewDelegateLinkDidTap(self, url: URL)
        return false
    }
}

extension StartScreenView {
    func startRocketAnimation() {
        UIView.animateKeyframes(
            withDuration: 3,
            delay: 0.0,
            animations: {
                self.rocketImageView.frame.origin.x = Constants.rocketX * -1
                self.rocketImageView.frame.origin.y = Constants.rocketY * -1
            }, completion: nil
        )
    }
    
    func hideRemoveAdsButton() {
        UIView.animate(withDuration: Constants.hideDuration) {
            self.removeAdsButton.alpha = .zero
        }
    }
}
