//
//  RateUsView.swift
//  SpaceshipApp
//
//  Created by Игорь Ходжгоров on 06.03.2023.
//

import Foundation
import UIKit

protocol RateUsViewDelegate: AnyObject {
    func rateUsViewSendButtonDidTap(_ rateUsView: RateUsView)
    func rateUsViewBackButtonDidTap(_ rateUsView: RateUsView)
    func rateUsViewStarButtonDidTap(_ rateUsView: RateUsView, with rating: Int, shouldScrollEmoji: Bool)
}

final class RateUsView: UIView {
    weak var viewDelegate: RateUsViewDelegate?
    private var ratedStarsState: RatedStars
    private let ratingStarsView: RateUsStarsView
    private let backgroundImage: UIImageView = {
        let image = UIImage(named: "background")
        let imageView = UIImageView(image: image)
        return imageView
    }()
    private lazy var backButton: BackButton = {
        let button = BackButton()
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.rateUsViewBackButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    private let header: UILabel = {
        let label = UILabel()
        label.text = L10n.RateUsView.Label.header
        label.textColor = .white
        label.font = UIFont.gilroy(weight: .extrabold, size: .xxlarge)
        label.numberOfLines = 2
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.5
        label.textAlignment = .center
        return label
    }()
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.isPagingEnabled = true
        return scrollView
    }()
    private lazy var sendRatingButton: UIButton = {
        let button = UIButton()
        button.setTitle(L10n.RateUsView.Buttons.sendRating, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.gilroy(weight: .extrabold, size: .medium)
        button.titleLabel?.textAlignment = .center
        button.backgroundColor = UIColor(hex: 0xad7afd)
        button.addAction(UIAction { [weak self] _ in if let self {
            self.viewDelegate?.rateUsViewSendButtonDidTap(self)
        }
        }, for: .touchUpInside)
        return button
    }()
    enum RatedStars: Int {
        case one = 1,
             two,
             three,
             four,
             five
        
        static var numberOfStars: Int {
            return Constants.numberOfStars
        }
    }
    private enum Constants {
        static let indent: CGFloat = 15.widthAdapted
        static let padding: CGFloat = 30.heightAdapted
        static let buttonSendWidth: CGFloat = 0.4.widthAdapted
        static let scrollViewHeight: CGFloat = 0.7.heightAdapted
        static let delay: TimeInterval = 0.39
        static let divider: CGFloat = 0.5.widthAdapted
        static let animationDuration: TimeInterval = 0.5
        static let numberOfStars: Int = 5
        static let ratingViewHeight: CGFloat = 32.heightAdapted
    }
    
    init(frame: CGRect, withPreRated stars: RatedStars) {
        self.ratedStarsState = stars
        self.ratingStarsView = RateUsStarsView(withPreRated: ratedStarsState.rawValue)
        super.init(frame: frame)
        ratingStarsView.viewDelegate = self
        addSubviews()
        makeConstraints()
        updateEmoji(true)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        ratingStarsView.center.x = center.x
        ratingStarsView.center.y = sendRatingButton.frame.minY - sendRatingButton.frame.height
        
        sendRatingButton.layer.cornerRadius = sendRatingButton.frame.height * Constants.divider
    }
}

extension RateUsView {
    func sendRatingButtonDidTouchDown() {
        perform(#selector(openAppStoreToReview), with: nil, afterDelay: Constants.delay)
    }
    
    func updateRatedStarsStateAndEmoji(with rating: Int, shouldScrollEmoji: Bool) {
        ratingStarsView.updateStars(with: rating)
        ratedStarsState = RatedStars(rawValue: rating) ?? .four
        updateEmoji(shouldScrollEmoji)
    }
}

private extension RateUsView {
    func addSubviews() {
        addSubview(backgroundImage)
        addSubview(backButton)
        addSubview(header)
        addSubview(scrollView)
        addSubview(ratingStarsView)
        addSubview(sendRatingButton)
        configureScrollView()
    }
    
    func makeConstraints() {
        backgroundImage.translatesAutoresizingMaskIntoConstraints = false
        backButton.translatesAutoresizingMaskIntoConstraints = false
        header.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        sendRatingButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            backgroundImage.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundImage.trailingAnchor.constraint(equalTo: trailingAnchor),
            backgroundImage.topAnchor.constraint(equalTo: topAnchor),
            backgroundImage.bottomAnchor.constraint(equalTo: bottomAnchor),
            backButton.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            backButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Constants.indent),
            header.centerXAnchor.constraint(equalTo: centerXAnchor),
            header.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: Constants.indent),
            scrollView.centerXAnchor.constraint(equalTo: centerXAnchor),
            scrollView.centerYAnchor.constraint(equalTo: centerYAnchor),
            scrollView.widthAnchor.constraint(equalTo: heightAnchor),
            scrollView.heightAnchor.constraint(equalTo: widthAnchor, multiplier: Constants.scrollViewHeight),
            sendRatingButton.widthAnchor.constraint(equalTo: widthAnchor, multiplier: Constants.buttonSendWidth),
            sendRatingButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            sendRatingButton.bottomAnchor.constraint(
                equalTo: safeAreaLayoutGuide.bottomAnchor,
                constant: -Constants.padding
            )
        ])
    }
    
    @objc
    func openAppStoreToReview() {
        guard let productURL = URL(string: "https://apps.apple.com/app/id1587900814") else {
            return
        }
        var components = URLComponents(url: productURL, resolvingAgainstBaseURL: false)
        components?.queryItems = [
          URLQueryItem(name: "action", value: "write-review")
        ]
        guard let writeReviewURL = components?.url else {
            return
        }
        UIApplication.shared.open(writeReviewURL, options: [:])
        AnalyticsManager.shared.log(.rating(.init(countStars: ratedStarsState.rawValue)))
    }
    
    func ensureFeedback() {
//        if MailSheetComposer.hasMailApp() {
//            MailSheetComposer(from: self).mailTemplate(for: .feedback)
//        }
    }
    
    func configureScrollView() {
        scrollView.delegate = self
        let size = frame.width * Constants.scrollViewHeight
        scrollView.contentSize = CGSize(
            width: frame.height * CGFloat(RatedStars.numberOfStars),
            height: size
        )
        for index in 1...RatedStars.numberOfStars {
            let emoji = UIImageView(
                frame: CGRect(
                    x: frame.height * CGFloat(index - 1),
                    y: .zero,
                    width: frame.height,
                    height: size
                )
            )
            emoji.contentMode = .scaleAspectFit
            emoji.image = UIImage(named: "rateUs.emoji.\(index).stars")
            scrollView.addSubview(emoji)
        }
    }
    
    func updateEmoji(_ shouldScrollEmoji: Bool) {
        if shouldScrollEmoji {
            UIView.animate(
                withDuration: Constants.animationDuration,
                delay: .zero,
                options: .curveEaseInOut
            ) {
                self.scrollView.contentOffset = CGPoint(
                    x: max(self.frame.width, self.frame.height) *
                    CGFloat(self.ratedStarsState.rawValue - 1),
                    y: .zero
                )
            }
        }
    }
}

extension RateUsView: RateUsStarsViewDelegate {
    func rateUsStarsViewDidTap(_ rateUsStarsView: RateUsStarsView, with rating: Int, shouldScrollEmoji: Bool) {
        self.viewDelegate?.rateUsViewStarButtonDidTap(self, with: rating, shouldScrollEmoji: shouldScrollEmoji)
    }
}

extension RateUsView: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offset = scrollView.contentOffset.x + frame.height * Constants.divider
        let sector = frame.height
        let delta: CGFloat = sector / 4
        if offset <= sector + delta {
            ratingStarsView.updateRating(RatedStars.one.rawValue, shouldScrollEmoji: false)
        } else if (offset > sector - delta) &&
                  (offset <= sector * 1.5 + delta) {
            ratingStarsView.updateRating(RatedStars.two.rawValue, shouldScrollEmoji: false)
        } else if (offset > sector * 1.5 - delta) &&
                  (offset <= sector * 2.5 + delta) {
            ratingStarsView.updateRating(RatedStars.three.rawValue, shouldScrollEmoji: false)
        } else if (offset > sector * 2.5 - delta) &&
                  (offset <= sector * 3.5 + delta) {
            ratingStarsView.updateRating(RatedStars.four.rawValue, shouldScrollEmoji: false)
        } else if offset > sector * 3.5 - delta {
            ratingStarsView.updateRating(RatedStars.five.rawValue, shouldScrollEmoji: false)
        }
    }
}
