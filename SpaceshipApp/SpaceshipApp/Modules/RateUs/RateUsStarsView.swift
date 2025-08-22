//
//  RateUsStarsView.swift
//  BPMApp
//
//  Created by Игорь Пенкин on 28.09.2021.
//

import UIKit

protocol RateUsStarsViewDelegate: AnyObject {
    func rateUsStarsViewDidTap(_ rateUsStarsView: RateUsStarsView, with rating: Int, shouldScrollEmoji: Bool)
}

final class RateUsStarsView: UIView {
    weak var viewDelegate: RateUsStarsViewDelegate?
    private var stars = [UIButton]()
    private var rating: Int
    private enum Constants {
        static let starEdge: CGFloat = 32.widthAdapted
        static let numberOfStars: Int = 5
    }
        
    init(withPreRated rating: Int) {
        self.rating = rating
        super.init(
            frame: CGRect(
                x: .zero,
                y: .zero,
                width: Constants.starEdge * CGFloat(Constants.numberOfStars),
                height: Constants.starEdge
            )
        )
        addStars()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

extension RateUsStarsView {
    func updateRating(_ rating: Int, shouldScrollEmoji: Bool) {
        viewDelegate?.rateUsStarsViewDidTap(self, with: rating, shouldScrollEmoji: shouldScrollEmoji)
    }
    
    func updateStars(with rating: Int) {
        stars.forEach { star in
            star.isSelected = (star.tag <= rating)
            star.isSelected ? (star.setImage(UIImage(named: "rateUs.star.fill"), for: .normal)) :
                            (star.setImage(UIImage(named: "rateUs.star"), for: .normal))
        }
    }
}

private extension RateUsStarsView {
    func addStars() {
        for index in 0..<Constants.numberOfStars {
            let star = UIButton(frame: CGRect(
                x: CGFloat(index) * Constants.starEdge,
                y: .zero,
                width: Constants.starEdge,
                height: Constants.starEdge
                ))
            star.tag = index + 1
            star.imageView?.contentMode = .scaleAspectFit
            star.tintColor = .yellow
            star.addAction(UIAction { [weak self] _ in if let self {
                self.starDidTap(star)
            }
            }, for: .touchDown)
            star.isSelected = (index + 1 <= rating)
            star.isSelected ? (star.setImage(UIImage(named: "rateUs.star.fill"), for: .normal)) :
                              (star.setImage(UIImage(named: "rateUs.star"), for: .normal))
            stars.append(star)
            addSubview(star)
        }
    }
    
    func starDidTap(_ sender: UIButton) {
        updateRating(sender.tag, shouldScrollEmoji: true)
    }
}
