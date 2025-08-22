//
//  SplashViewController.swift
//  SpaceshipApp
//
//  Created by Игорь Ходжгоров on 11.12.2022.
//

import UIKit

final class SplashViewController: UIViewController {
    
    weak var coordinator: CoordinatorProtocol?
    private lazy var splashScreenView: SplashView = {
        let view = SplashView()
        return view
    }()
    
    override func loadView() {
        view = splashScreenView
        splashScreenView.splashViewDelegate = self
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        splashScreenView.startAnimations()
    }
}

extension SplashViewController: SplashViewDelegate {
    func splashViewDidFinishAnimation(_ splashView: SplashView) {
        coordinator?.changeRootController()
    }
}
