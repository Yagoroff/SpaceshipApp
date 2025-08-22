//
//  RateUsViewController.swift
//  BPMApp
//
//  Created by Игорь Пенкин on 28.09.2021.
//

import UIKit

final class RateUsViewController: UIViewController {
    weak var coordinator: CoordinatorProtocol?
    private var ratingView: RateUsView
    
    init(presentation mode: UIModalPresentationStyle) {
        ratingView = RateUsView(frame: UIScreen.main.bounds, withPreRated: .five)
        super.init(nibName: nil, bundle: nil)
        self.modalPresentationStyle = mode
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func loadView() {
        view = ratingView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        ratingView.viewDelegate = self
    }
}

extension RateUsViewController: RateUsViewDelegate {
    func rateUsViewStarButtonDidTap(_ rateUsView: RateUsView, with rating: Int, shouldScrollEmoji: Bool) {
        rateUsView.updateRatedStarsStateAndEmoji(with: rating, shouldScrollEmoji: shouldScrollEmoji)
    }
    
    func rateUsViewBackButtonDidTap(_ rateUsView: RateUsView) {
        coordinator?.start()
    }
    
    func rateUsViewSendButtonDidTap(_ rateUsView: RateUsView) {
        rateUsView.sendRatingButtonDidTouchDown()
    }
}
