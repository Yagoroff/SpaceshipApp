//
//  LevelMapViewController.swift
//  SpaceshipApp
//
//  Created by Игорь Ходжгоров on 23.12.2022.
//

import Foundation
import UIKit

final class LevelMapViewController: UIViewController {
    weak var coordinator: CoordinatorProtocol?
    private lazy var levelMapView = LevelMapView()
    
    override func loadView() {
        view = levelMapView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        levelMapView.viewDelegate = self
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        let itemIndex = IndexPath(
            row: (LevelNumber.numberOfLevels - PreferencesStorage.completedLevelsCount) * 3,
            section: 0
        )
        levelMapView.collectionView.scrollToItem(at: itemIndex, at: .top, animated: true)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    override var prefersStatusBarHidden: Bool {
        return true
    }
}

extension LevelMapViewController: LevelMapViewDelegate {
    func levelMapViewCellDidTap(button: LevelButton, _ levelMapView: LevelMapView) {
        levelMapView.changeStatesButtons()
        PreferencesStorage.selectedNumberLevel = button.number
        coordinator?.moveToGameScreen()
    }
    
    func levelMapViewBackToMainMenuButtonDidTap(_ levelMapView: LevelMapView) {
        coordinator?.start()
    }
    
    func levelMapViewQuestionMarkButtonDidTap(_ levelMapView: LevelMapView) {
        PreferencesStorage.selectedNumberLevel = 1
        PreferencesStorage.isFirstLaunchGame = true
        coordinator?.moveToGameScreen()
    }
}
